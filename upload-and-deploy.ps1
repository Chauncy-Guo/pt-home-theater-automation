@echo off
REM ============================================================
REM  Windows PowerShell 一键上传部署包到 Ubuntu 20.04 服务器
REM  使用: .\upload-and-deploy.ps1
REM ============================================================

$ErrorActionPreference = "Stop"

$SERVER   = "121.36.199.168"
$PORT     = 1232
$USER     = "skysys"
$PASS     = "skysys"
$REMOTEDIR = "~/pt-deploy"

$LOCAL_DIR = $PSScriptRoot
if (-not $LOCAL_DIR) { $LOCAL_DIR = "d:\mac-file\Downloads\06_Media\折腾 PT\文档\PT家庭影院自动化指南\deploy" }

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PT 家庭影院 - 部署包上传与安装" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "服务器: $USER@$SERVER`:$PORT"
Write-Host "本地:   $LOCAL_DIR"
Write-Host "远端:   $REMOTEDIR"

# 检查 ssh / scp 是否可用
foreach ($tool in "ssh","scp") {
  $p = Get-Command $tool -ErrorAction SilentlyContinue
  if (-not $p) {
    Write-Host "❌ 缺少 $tool，请先安装 OpenSSH 客户端或 Git for Windows" -ForegroundColor Red
    exit 1
  }
}

# 1. 上传整个 deploy 目录
Write-Host "`n[1/3] 上传 deploy 目录..." -ForegroundColor Yellow
$remote = "${USER}@${SERVER}:${REMOTEDIR}"
ssh -p $PORT $USER@$SERVER "mkdir -p $REMOTEDIR"
scp -P $PORT -r "$LOCAL_DIR\*" $remote
if ($LASTEXITCODE -ne 0) { Write-Host "❌ 上传失败" -ForegroundColor Red; exit 1 }

# 2. 远程执行安装
Write-Host "`n[2/3] 远程执行 install.sh ..." -ForegroundColor Yellow
$cmd = "cd $REMOTEDIR && cp .env.example .env && chmod +x install.sh scripts/*.sh && sudo bash install.sh"
ssh -p $PORT $USER@$SERVER $cmd
if ($LASTEXITCODE -ne 0) { Write-Host "❌ 安装失败" -ForegroundColor Red; exit 1 }

# 3. 安装自动化维护
Write-Host "`n[3/3] 安装自动化脚本 + 定时任务..." -ForegroundColor Yellow
$post = @"
sudo mkdir -p /opt/scripts /mnt/data/logs
sudo cp $REMOTEDIR/scripts/*.sh /opt/scripts/ 2>/dev/null || true
sudo cp $REMOTEDIR/scripts/*.py /opt/scripts/ 2>/dev/null || true
sudo chmod +x /opt/scripts/*.sh /opt/scripts/*.py
sudo cp $REMOTEDIR/scripts/06-cron.txt /etc/cron.d/pt-station
sudo chmod 644 /etc/cron.d/pt-station
sudo systemctl restart cron
echo '✅ 自动化脚本已就绪'
"@
ssh -p $PORT $USER@$SERVER $post

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  ✅ 部署完成!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host "请按以下地址登录并完成手动配置:"
Write-Host "  Portainer   : http://${SERVER}:9000"
Write-Host "  qBittorrent : http://${SERVER}:8889"
Write-Host "  MoviePilot  : http://${SERVER}:3000"
Write-Host "  Jellyfin    : http://${SERVER}:8096"
Write-Host "  IYUU        : http://${SERVER}:8787"
Write-Host ""
Write-Host "  默认账号: admin / adminadmin (qB) 或 admin / ChangeMe_2026"
Write-Host "  ⚠️  务必修改默认密码!"
Write-Host ""
Write-Host "  维护命令: ssh -p $PORT $USER@$SERVER 'ptctl status|update|logs|...'"
