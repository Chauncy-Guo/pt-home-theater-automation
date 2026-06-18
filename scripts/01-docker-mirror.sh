# ============================================================
# Docker 镜像源加速 (国内服务器必装)
# ============================================================
mkdir -p /etc/docker
cat > /etc/docker/daemon.json <<'EOF'
{
  "registry-mirrors": [
    "https://docker.1ms.run",
    "https://docker.xuanyuan.me",
    "https://docker.m.daocloud.io",
    "https://mirror.ghproxy.com"
  ],
  "log-driver": "json-file",
  "log-opts": {"max-size": "50m", "max-file": "3"}
}
EOF
systemctl restart docker
docker info | grep -A 5 "Registry Mirrors" || true
echo "✅ Docker 镜像源已切换"
