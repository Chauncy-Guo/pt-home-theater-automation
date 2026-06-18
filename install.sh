#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# PT Home Theater Automation - Installer Script
# Usage: sudo bash install.sh [options]
# ============================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log()  { echo -e "${GREEN}[INFO]${NC} $*"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
err()  { echo -e "${RED}[ERROR]${NC} $*"; }
step() { echo -e "\n${BLUE}=== $* ===${NC}"; }

usage() {
    cat <<EOF
Usage: $0 [OPTIONS]

Options:
  -i, --install        Full installation (Docker + Services)
  -d, --deploy         Deploy services only (Docker must be installed)
  -u, --update         Update all services
  -s, --stop           Stop all services
  -r, --restart        Restart all services
  -c, --check          Check system requirements
  -b, --backup         Backup all configurations
  -h, --help           Show this help message

Examples:
  $0 -i              # Full installation
  $0 -d              # Deploy services
  $0 -u              # Update services
  $0 -b              # Create backup

Configuration:
  1. Copy .env.example to .env
  2. Edit .env with your settings
  3. Run this script
EOF
    exit 0
}

check_root() {
    if [ "$EUID" -ne 0 ]; then
        err "This script must be run as root (use sudo)"
        exit 1
    fi
}

check_os() {
    step "Checking system environment"
    
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        log "Detected: $PRETTY_NAME"
    else
        err "Cannot detect operating system"
        exit 1
    fi
    
    if [[ "$ID" != "ubuntu" && "$ID" != "debian" ]]; then
        warn "This script is primarily designed for Ubuntu/Debian"
        warn "Continuing anyway..."
    fi
    
    step "Checking system resources"
    
    local total_mem=$(free -m | awk '/Mem:/{print $2}')
    local total_disk=$(df -h / | awk 'NR==2{print $4}' | sed 's/G//')
    local cpu_cores=$(nproc)
    
    log "CPU Cores: $cpu_cores"
    log "Memory: ${total_mem}MB"
    log "Disk: ${total_disk:-0}GB available"
    
    if [ "$total_mem" -lt 2048 ]; then
        warn "Recommended minimum 2GB RAM, currently ${total_mem}MB"
        warn "Some services may not work properly with less memory"
    fi
    
    log "System requirements check passed"
}

install_docker() {
    step "Installing Docker Engine"
    
    if command -v docker &> /dev/null; then
        log "Docker is already installed: $(docker --version)"
        return 0
    fi
    
    log "Installing Docker using official script..."
    
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -y
    apt-get install -y ca-certificates curl gnupg lsb-release
    
    curl -fsSL https://get.docker.com | bash -s docker --mirror Aliyun
    
    systemctl enable --now docker
    
    mkdir -p /etc/docker
    tee /etc/docker/daemon.json > /dev/null << 'DOCKER_CONFIG'
{
  "registry-mirrors": [
    "https://docker.m.daocloud.io",
    "https://docker.1ms.run",
    "https://docker.nju.edu.cn"
  ],
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "50m",
    "max-file": "3"
  }
}
DOCKER_CONFIG
    systemctl restart docker
    
    usermod -aG docker "${SUDO_USER:-root}" || true
    
    log "Docker installed: $(docker --version)"
    if command -v docker compose &>/dev/null; then
        log "Docker Compose: $(docker compose version)"
    fi
}

load_env() {
    step "Loading configuration"
    
    local env_file="${1:-.env}"
    
    if [ ! -f "$env_file" ]; then
        err "Configuration file not found: $env_file"
        echo ""
        echo "Please create .env file from template:"
        echo "  cp .env.example .env"
        echo "  nano .env  # edit with your settings"
        echo ""
        exit 1
    fi
    
    log "Loading environment from $env_file"
    
    set -a
    source "$env_file"
    set +a
    
    local required_vars=(
        "SERVER_DOMAIN"
        "QB_PASSWORD"
        "MP_PASSWORD"
    )
    
    local missing=0
    for var in "${required_vars[@]}"; do
        if [ -z "${!var:-}" ]; then
            err "Required variable not set: $var"
            missing=1
        elif echo "${!var}" | grep -qE "ChangeMe|your_"; then
            warn "Please set a real value for: $var (currently using default placeholder)"
        fi
    done
    
    if [ "$missing" -eq 1 ]; then
        err "Please configure all required variables in .env"
        exit 1
    fi
    
    log "Configuration loaded successfully"
    log "Server: $SERVER_DOMAIN"
}

setup_directories() {
    step "Creating directory structure"
    
    local base_dir="${BASE:-/mnt/data}"
    
    mkdir -p \
        "$base_dir/docker/portainer" \
        "$base_dir/docker/qbittorrent/config" \
        "$base_dir/docker/moviepilot/config" \
        "$base_dir/docker/moviepilot/cache" \
        "$base_dir/docker/jellyfin/config" \
        "$base_dir/docker/jellyfin/cache" \
        "$base_dir/docker/transmission" \
        "$base_dir/docker/iyuu" \
        "$base_dir/docker/v2ray" \
        "$base_dir/media/movies" \
        "$base_dir/media/tv" \
        "$base_dir/media/anime" \
        "$base_dir/media/downloads" \
        "$base_dir/bt-backup" \
        "$base_dir/logs"
    
    chown -R "${SUDO_USER:-root}:${SUDO_USER:-root}" "$base_dir" 2>/dev/null || true
    
    log "Directory structure created at $base_dir"
}

configure_firewall() {
    step "Configuring firewall"
    
    if ! command -v ufw &> /dev/null; then
        log "UFW not installed, skipping firewall configuration"
        return 0
    fi
    
    ufw --force reset
    ufw default deny incoming
    ufw default allow outgoing
    ufw allow 22/tcp comment "SSH"
    
    local ports=(
        "${PORTAINER_PORT:-9000}/tcp"
        "${PORTAINER_AGENT_PORT:-8000}/tcp"
        "${QB_WEBUI_PORT:-8889}/tcp"
        "${QB_TORRENT_PORT:-6881}/tcp"
        "${QB_TORRENT_PORT:-6881}/udp"
        "${MP_PORT:-3000}/tcp"
        "${MP_PORT_SECONDARY:-3001}/tcp"
        "${JELLYFIN_PORT:-8096}/tcp"
        "${JELLYFIN_HTTPS_PORT:-8920}/tcp"
        "1234/udp"
        "${TR_PORT:-9091}/tcp"
        "${TR_BT_PORT:-51413}/tcp"
        "${TR_BT_PORT:-51413}/udp"
        "${IYUU_PORT:-8787}/tcp"
    )
    
    for port in "${ports[@]}"; do
        ufw allow "$port" 2>/dev/null || true
    done
    
    yes | ufw enable 2>/dev/null || true
    log "Firewall configured"
}

deploy_services() {
    step "Deploying services"
    
    local compose_file="${1:-docker-compose.yml}"
    
    if [ ! -f "$compose_file" ]; then
        err "Compose file not found: $compose_file"
        exit 1
    fi
    
    log "Pulling latest images..."
    docker compose -f "$compose_file" pull
    
    log "Starting services..."
    docker compose -f "$compose_file" up -d
    
    log "Waiting for services to start..."
    sleep 15
    
    show_status
}

update_services() {
    step "Updating services"
    
    local compose_file="${1:-docker-compose.yml}"
    
    docker compose -f "$compose_file" pull
    docker compose -f "$compose_file" up -d --remove-orphans
    
    log "Services updated successfully"
    show_status
}

stop_services() {
    step "Stopping all services"
    
    local compose_file="${1:-docker-compose.yml}"
    
    docker compose -f "$compose_file" down
    
    log "All services stopped"
}

restart_services() {
    step "Restarting all services"
    
    local compose_file="${1:-docker-compose.yml}"
    
    docker compose -f "$compose_file" restart
    
    log "All services restarted"
    show_status
}

backup_config() {
    step "Creating backup"
    
    local backup_dir="${BASE:-/mnt/data}/backup/$(date +%Y%m%d_%H%M%S)"
    
    mkdir -p "$backup_dir"
    
    local services=("qbittorrent" "moviepilot" "jellyfin" "transmission" "portainer")
    
    for service in "${services[@]}"; do
        local service_dir="${BASE:-/mnt/data}/docker/$service"
        if [ -d "$service_dir" ] && [ "$(ls -A "$service_dir" 2>/dev/null)" ]; then
            log "Backing up $service..."
            cp -r "$service_dir" "$backup_dir/" 2>/dev/null || true
        fi
    done
    
    if [ -f ".env" ]; then
        cp ".env" "$backup_dir/"
    fi
    if [ -f "docker-compose.yml" ]; then
        cp "docker-compose.yml" "$backup_dir/"
    fi
    
    local backups=$(find "${BASE:-/mnt/data}/backup" -maxdepth 1 -mindepth 1 -type d | wc -l)
    if [ "$backups" -gt 30 ]; then
        warn "More than 30 backups exist, consider cleaning old ones"
    fi
    
    log "Backup created: $backup_dir"
    log "To restore: cp -r $backup_dir/* ${BASE:-/mnt/data}/docker/"
}

show_status() {
    step "Service Status"
    
    if ! command -v docker &> /dev/null; then
        err "Docker is not running"
        exit 1
    fi
    
    docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}' 2>/dev/null
    
    echo ""
    step "Access URLs"
    
    local domain="${SERVER_DOMAIN:-localhost}"
    
    log "Portainer:     http://$domain:${PORTAINER_PORT:-9000}"
    log "qBittorrent:   http://$domain:${QB_WEBUI_PORT:-8889}"
    log "MoviePilot:    http://$domain:${MP_PORT:-3000}"
    log "MoviePilot API: http://$domain:${MP_PORT_SECONDARY:-3001}"
    log "Jellyfin:      http://$domain:${JELLYFIN_PORT:-8096}"
    log "Transmission:  http://$domain:${TR_PORT:-9091}"
    log "IYUU:          http://$domain:${IYUU_PORT:-8787}"
    
    echo ""
    warn "After first deployment, please complete manual configuration:"
    echo "  1. Visit Portainer and create admin account"
    echo "  2. Visit each service and change default passwords"
    echo "  3. Configure MoviePilot with your PT station credentials"
    echo "  4. Configure Jellyfin media library paths"
}

main() {
    local action="${1:-}"
    local compose_file="${2:-docker-compose.yml}"
    local env_file="${3:-.env}"
    
    case "$action" in
        -h|--help)
            usage
            ;;
        -c|--check)
            check_os
            check_resources
            log "System ready for PT Home Theater deployment"
            ;;
        -i|--install)
            check_root
            check_os
            install_docker
            load_env "$env_file"
            setup_directories
            configure_firewall
            deploy_services "$compose_file"
            ;;
        -d|--deploy)
            check_root
            load_env "$env_file"
            setup_directories
            deploy_services "$compose_file"
            ;;
        -u|--update)
            check_root
            load_env "$env_file"
            update_services "$compose_file"
            ;;
        -s|--stop)
            check_root
            stop_services "$compose_file"
            ;;
        -r|--restart)
            check_root
            restart_services "$compose_file"
            ;;
        -b|--backup)
            check_root
            load_env "$env_file"
            backup_config
            ;;
        *)
            err "Unknown option: $action"
            usage
            ;;
    esac
}

main "$@"
