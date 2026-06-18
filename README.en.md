# PT Home Theater Automation

> A complete, automated Docker-based deployment solution for building your own Private Tracker (PT) home theater station on Ubuntu.

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Ubuntu](https://img.shields.io/badge/Ubuntu-20.04%2F22.04-orange.svg)
![Docker](https://img.shields.io/badge/Docker-Required-blue.svg)
![Stars](https://img.shields.io/github/stars/your-username/pt-home-theater-automation?style=social)

## 📖 Table of Contents

- [Features](#-features)
- [Architecture](#-architecture)
- [Prerequisites](#-prerequisites)
- [Quick Start](#-quick-start)
- [Configuration](#-configuration)
- [Services](#-services)
- [Usage](#-usage)
- [Backup & Recovery](#-backup--recovery)
- [Troubleshooting](#-troubleshooting)
- [FAQ](#-faq)
- [Contributing](#-contributing)

## ✨ Features

- 🚀 **One-Click Deployment**: Complete server setup with a single command
- 🔄 **Automated Management**: Docker Compose orchestration with auto-update
- 🎬 **Media Management**: Integrated MoviePilot for automatic downloads and organization
- 📺 **Media Streaming**: Jellyfin for cross-device streaming
- 🔒 **Secure by Default**: Pre-configured firewall and security best practices
- 📦 **Portainer Integration**: Visual Docker management interface
- 🌐 **Remote Access**: Optional WireGuard VPN for secure remote access
- 🤖 **PT Station Automation**: IYUU cross-station seeding and automatic ratio maintenance
- 💾 **Backup System**: Automated configuration and data backup

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    Your Server                           │
├─────────────────────────────────────────────────────────┤
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │  Portainer   │  │  Watchtower  │  │  Firewall    │  │
│  │  (Docker UI) │  │  (Auto-update)│  │  (UFW)       │  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
│                                                         │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │ qBittorrent  │  │  Transmission │  │  IYUU+       │  │
│  │  (Download)  │  │  (Seeding)    │  │  (Cross-seed)│  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
│                                                         │
│  ┌──────────────┐  ┌──────────────┐                    │
│  │ MoviePilot   │  │  Jellyfin    │                    │
│  │  (Automation)│  │  (Media UI)  │                    │
│  └──────────────┘  └──────────────┘                    │
│                                                         │
│  ┌──────────────┐  ┌──────────────┐                    │
│  │   v2ray      │  │  WireGuard   │                    │
│  │  (Proxy)     │  │  (VPN)       │                    │
│  └──────────────┘  └──────────────┘                    │
└─────────────────────────────────────────────────────────┘
```

## 📋 Prerequisites

- **Operating System**: Ubuntu 20.04 LTS or 22.04 LTS (x86_64)
- **Minimum Resources**: 2GB RAM, 50GB free disk space, 2 CPU cores
- **Network**: Stable internet connection, ability to receive incoming connections
- **Access**: Root or sudo access to the server
- **Domain** (Optional): Domain name pointing to your server's IP
- **PT Station Accounts**: Registered accounts on your preferred Private Trackers

## 🚀 Quick Start

### 1. Clone the Repository

```bash
git clone https://github.com/your-username/pt-home-theater-automation.git
cd pt-home-theater-automation
```

### 2. Configure Settings

```bash
# Copy and edit configuration
cp .env.example .env
nano .env
```

Edit the `.env` file with your settings:

```env
# Required settings
SERVER_DOMAIN=your-server-ip-or-domain
QB_PASSWORD=your_secure_password
MP_PASSWORD=your_secure_password
# ... other settings
```

### 3. Install Everything

```bash
# Make script executable
chmod +x install.sh

# Run full installation
sudo ./install.sh --install
```

### 4. Complete Manual Setup

After installation, visit the configured URLs and complete the initial setup:

1. **Portainer** (`http://your-domain:9000`) - Create admin account
2. **qBittorrent** (`http://your-domain:8889`) - Change default password
3. **MoviePilot** (`http://your-domain:3000`) - Configure your PT stations
4. **Jellyfin** (`http://your-domain:8096`) - Setup media libraries

## ⚙️ Configuration

### Environment Variables

All configuration is managed through the `.env` file:

| Variable | Description | Required | Default |
|----------|-------------|----------|---------|
| `SERVER_DOMAIN` | Server IP or domain name | ✅ | - |
| `QB_PASSWORD` | qBittorrent password | ✅ | - |
| `MP_PASSWORD` | MoviePilot password | ✅ | - |
| `JELLYFIN_API_KEY` | Jellyfin API key | ❌ | - |
| `TMDB_API_KEY` | TMDB API key | ❌ | - |
| `PROXY_HOST` | Proxy server URL | ❌ | - |

> ⚠️ **Security Warning**: Never commit your `.env` file to version control. Always use the `.env.example` template.

### Directory Structure

```
/mnt/data/
├── docker/
│   ├── portainer/      # Portainer data
│   ├── qbittorrent/    # qBittorrent config
│   ├── moviepilot/     # MoviePilot data
│   ├── jellyfin/      # Jellyfin data
│   └── transmission/   # Transmission config
├── media/
│   ├── movies/         # Movie library
│   ├── tv/             # TV shows library
│   ├── anime/          # Anime library
│   └── downloads/      # Download staging
└── backup/             # Configuration backups
```

## 🎯 Services

| Port | Service | Description | Access URL |
|------|---------|-------------|------------|
| 9000 | Portainer | Docker management UI | `http://host:9000` |
| 8889 | qBittorrent | Torrent client | `http://host:8889` |
| 3000 | MoviePilot | Media automation | `http://host:3000` |
| 3001 | MoviePilot API | API endpoint | `http://host:3001` |
| 8096 | Jellyfin | Media server | `http://host:8096` |
| 8920 | Jellyfin HTTPS | Secure streaming | `https://host:8920` |
| 9091 | Transmission | BT seeding | `http://host:9091` |
| 8787 | IYUU+ | Cross-station seeding | `http://host:8787` |
| 10809 | v2ray | HTTP proxy (optional) | `http://host:10809` |
| 51820 | WireGuard | VPN server (optional) | UDP only |

## 📘 Usage

### Installation Script Options

```bash
# Full installation (Docker + all services)
sudo ./install.sh --install

# Deploy services only (Docker already installed)
sudo ./install.sh --deploy

# Update all services to latest versions
sudo ./install.sh --update

# Stop all services
sudo ./install.sh --stop

# Restart all services
sudo ./install.sh --restart

# Create backup of all configurations
sudo ./install.sh --backup

# Check system requirements
sudo ./install.sh --check
```

### Docker Compose Commands

```bash
# Start/stop services
docker compose up -d          # Start all
docker compose down           # Stop all
docker compose restart        # Restart all

# Individual service management
docker compose up -d qbittorrent    # Start single service
docker compose logs -f moviepilot  # View service logs
docker compose exec jellyfin bash   # Enter container
```

### Portainer Management

1. Access `http://your-domain:9000`
2. Login with your admin credentials
3. View container status, logs, and resources
4. Create custom networks and volumes
5. Deploy additional stacks

## 💾 Backup & Recovery

### Manual Backup

```bash
# Backup all configurations
sudo ./install.sh --backup

# Or manually
tar -czf backup.tar.gz /mnt/data/docker/*/config/
```

### Automated Backup

Cron job is configured for daily automatic backups:

```cron
# Located at /etc/cron.d/pt-station
0 3 * * * root /opt/scripts/backup.sh
```

### Restore

```bash
# Restore from backup
cp -r /mnt/data/backup/YYYYMMDD_HHMMSS/* /mnt/data/docker/
docker compose restart
```

## 🔧 Troubleshooting

| Issue | Solution |
|-------|----------|
| Containers not starting | Check logs: `docker compose logs <service>` |
| Port conflicts | Stop conflicting services or change ports in `.env` |
| Network issues | Check firewall: `sudo ufw status` |
| Permission denied | Run as root or check directory permissions |
| Service not accessible | Verify container is running: `docker ps` |

### Common Commands

```bash
# Check container status
docker ps -a

# View resource usage
docker stats

# Check service logs
docker logs --tail 100 <container-name>

# Test port connectivity
netstat -tlnp | grep <port>

# Restart Docker
sudo systemctl restart docker
```

## ❓ FAQ

### What is a PT Station?

A Private Tracker (PT) station is a community-driven file-sharing system where members share and seed content like movies, TV shows, and anime. This automation tool helps you build and manage your own PT station.

### Is this legal?

This tool provides the technical infrastructure for media management and automation. Users are responsible for ensuring they comply with their local laws and the rules of the private trackers they participate in.

### Can I use this on Windows or macOS?

This project is designed for Linux (Ubuntu). For Windows or macOS, we recommend using Docker Desktop and manually running the `docker-compose.yml` file.

### How do I secure my installation?

1. Use strong passwords
2. Enable WireGuard VPN for remote access
3. Configure firewall rules
4. Keep your system and containers updated
5. Use HTTPS for all web services

### What resources do I need?

Minimum 2GB RAM, 50GB disk space, and 2 CPU cores. For a better experience with 4K media, we recommend 4GB+ RAM and a modern CPU.

## 🤝 Contributing

Contributions are welcome! Please read our contributing guidelines before submitting pull requests.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [Docker](https://www.docker.com/) - Container platform
- [Portainer](https://www.portainer.io/) - Docker management
- [MoviePilot](https://github.com/jxxghp/MoviePilot) - Media automation
- [Jellyfin](https://jellyfin.org/) - Media server
- [qBittorrent](https://www.qbittorrent.org/) - Torrent client
- [IYUU](https://iyuu.cn/) - PT station management

## 📞 Support

If you find this project helpful, please give it a star ⭐ on GitHub. For issues and discussions, visit our [GitHub Issues](https://github.com/your-username/pt-home-theater-automation/issues) page.
