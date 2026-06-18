#!/usr/bin/env bash
# ============================================================
# 通用工具集: 查看/重启/更新/日志
# ============================================================
set -e
BASE="/mnt/data"
cd "$BASE"

case "${1:-help}" in
  status)
    echo "=== 容器状态 ==="
    docker compose ps
    echo "=== 资源占用 ==="
    docker stats --no-stream
    ;;
  restart)
    SVC="${2:-}"
    [[ -z "$SVC" ]] && { echo "用法: $0 restart <service>"; exit 1; }
    docker compose restart "$SVC"
    ;;
  update)
    echo "=== 拉取最新镜像 ==="
    docker compose pull
    echo "=== 滚动重启 ==="
    docker compose up -d
    echo "=== 清理旧镜像 ==="
    docker image prune -f
    ;;
  logs)
    SVC="${2:-}"
    if [[ -z "$SVC" ]]; then
      docker compose logs --tail=200 -f
    else
      docker compose logs --tail=200 -f "$SVC"
    fi
    ;;
  shell)
    SVC="${2:-}"
    [[ -z "$SVC" ]] && { echo "用法: $0 shell <service>"; exit 1; }
    docker compose exec "$SVC" /bin/bash 2>/dev/null \
      || docker compose exec "$SVC" /bin/sh
    ;;
  clean)
    echo "=== 清理: 停止容器 / 旧镜像 / 孤儿卷 ==="
    docker system prune -f --volumes
    ;;
  proxy)
    docker compose --profile proxy up -d v2ray
    ;;
  vpn)
    docker compose --profile vpn up -d wg-easy
    ;;
  help|*)
    cat <<EOF
用法: $0 <command> [args]

  status                  查看容器/资源状态
  restart <service>       重启指定服务
  update                  拉取最新镜像并滚动重启
  logs [service]          跟踪日志
  shell <service>         进入容器 shell
  clean                   清理旧镜像与孤儿卷
  proxy                   启动 v2ray 代理
  vpn                     启动 WireGuard VPN
EOF
    ;;
esac
