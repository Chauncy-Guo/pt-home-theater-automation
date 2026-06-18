#!/usr/bin/env bash
# ============================================================
# 一键备份: 全部配置 / 数据库 / 站点数据
# 建议加 cron: 0 2 * * * bash /opt/scripts/backup.sh
# ============================================================
set -euo pipefail

BASE="/mnt/data"
BACKUP_DIR="/mnt/data/backup"
DATE=$(date +%Y%m%d_%H%M%S)
DEST="$BACKUP_DIR/$DATE"
LOG="/mnt/data/logs/backup-$DATE.log"

mkdir -p "$DEST" "$(dirname "$LOG")"

log() { echo "[$(date +%H:%M:%S)] $*" | tee -a "$LOG"; }

log "开始备份 → $DEST"

# 1. 容器配置
tar -czf "$DEST/docker-configs.tar.gz" \
  -C "$BASE/docker" \
  portainer qbittorrent/config transmission/config \
  moviepilot/config jellyfin/config iyuu/data v2ray wg-easy \
  2>>"$LOG" || log "部分配置打包失败"

# 2. MoviePilot 数据库 (单文件)
[[ -f "$BASE/docker/moviepilot/config/user.db" ]] && \
  cp "$BASE/docker/moviepilot/config/user.db" "$DEST/moviepilot-user.db"

# 3. 环境变量 (不含敏感)
grep -v -E "PASSWORD|SECRET|TOKEN|KEY" "$BASE/.env" > "$DEST/env.sanitized" 2>/dev/null || true

# 4. 容器快照
docker ps --format '{{.Names}} {{.Image}}' > "$DEST/containers.txt"
docker compose -f "$BASE/docker-compose.yml" config > "$DEST/compose-resolved.yml" 2>/dev/null || true

# 5. 系统信息
{
  echo "=== 系统信息 ==="
  uname -a
  cat /etc/os-release | head -5
  echo "=== Docker ==="
  docker --version
  docker compose version
  echo "=== 磁盘 ==="
  df -h
} > "$DEST/system.txt"

# 6. 清理 30 天前的旧备份
find "$BACKUP_DIR" -mindepth 1 -maxdepth 1 -mtime +30 -exec rm -rf {} \;

# 7. 同步到云端 (可选, 取消注释并配置 rclone)
# rclone sync "$BACKUP_DIR" remote:pt-backup --exclude "*.torrent"

log "✅ 备份完成, 大小: $(du -sh $DEST | cut -f1)"
