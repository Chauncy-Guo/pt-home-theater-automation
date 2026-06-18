# ============================================================
# Portainer CE 初始接入
# ============================================================

1. 访问  http://121.36.199.168:9000
2. 创建管理员账号 (12 字符以上, 牢记!)
3. 选 "Get Started" (本地 Docker)
4. 进入 "local" → "Stacks" → "Add stack"
   - Name: pt-station
   - Build method: 选 "Upload"
   - 上传本目录的 docker-compose.yml
   - 下方 Environment variables 粘贴 .env 内容
   - Deploy the stack

或者直接在服务器用命令行: cd /mnt/data && docker compose up -d
