#!/usr/bin/env bash
set -euo pipefail

log()  { echo "[$(date +%H:%M:%S)] $*"; }

log "使用阿里云镜像源安装 Docker Engine"

# 安装基础依赖
sudo apt-get update -y
sudo apt-get install -y apt-transport-https ca-certificates curl gnupg lsb-release software-properties-common

# 下载阿里云 Docker 安装脚本
curl -fsSL https://get.docker.com | bash -s docker --mirror Aliyun

# 启动并加入开机启动
sudo systemctl enable --now docker

# 配置国内镜像加速源
log "配置 Docker 镜像加速源..."
sudo mkdir -p /etc/docker
sudo tee /etc/docker/daemon.json > /dev/null <<'JSON'
{
  "registry-mirrors": [
    "https://docker.m.daocloud.io",
    "https://docker.1ms.run",
    "https://docker.xuanyuan.me"
  ],
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "50m",
    "max-file": "3"
  }
}
JSON
sudo systemctl restart docker

# 安装 docker compose 插件
log "安装 Docker Compose 插件..."
sudo apt-get install -y docker-compose-plugin || \
  sudo apt-get install -y docker-compose

# 把用户加入 docker 组
sudo usermod -aG docker $USER || true

log "Docker 安装完成: $(docker --version)"
if command -v docker compose &>/dev/null; then
  log "Docker Compose 版本: $(docker compose version)"
else
  log "Docker Compose 版本: $(docker-compose --version)"
fi
