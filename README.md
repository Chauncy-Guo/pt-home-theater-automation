# PT 家庭影院自动化部署

> 一套完整的、基于 Docker 的自动化部署方案，用于在 Ubuntu 上搭建属于你的私人 PT 家庭影院站点。

[![许可证](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Ubuntu](https://img.shields.io/badge/Ubuntu-20.04%2F22.04-orange.svg)](https://ubuntu.com/)
[![Docker](https://img.shields.io/badge/Docker-Required-blue.svg)](https://www.docker.com/)
[![Stars](https://img.shields.io/github/stars/Chauncy-Guo/pt-home-theater-automation?style=social)](https://github.com/Chauncy-Guo/pt-home-theater-automation)

[English Version](README.en.md)

## 📖 目录

- [功能特性](#-功能特性)
- [架构概览](#-架构概览)
- [前置要求](#-前置要求)
- [快速开始](#-快速开始)
- [配置说明](#-配置说明)
- [服务列表](#-服务列表)
- [使用指南](#-使用指南)
- [备份与恢复](#-备份与恢复)
- [故障排除](#-故障排除)
- [常见问题](#-常见问题)
- [贡献指南](#-贡献指南)

## ✨ 功能特性

- 🚀 **一键部署**：单命令完成服务器全部服务部署
- 🔄 **自动管理**：Docker Compose 编排，支持自动更新
- 🎬 **媒体管理**：集成 MoviePilot 自动下载和整理影视
- 📺 **媒体播放**：Jellyfin 跨设备流媒体播放
- 🔒 **安全默认**：预配置防火墙和安全最佳实践
- 📦 **Portainer 集成**：可视化 Docker 管理界面
- 🌐 **远程访问**：可选 WireGuard VPN 安全远程访问
- 🤖 **PT 站自动化**：IYUU 跨站辅种，自动保种维护
- 💾 **备份系统**：自动化配置和数据备份

## 🏗️ 架构概览

```
┌─────────────────────────────────────────────────────────┐
│                    你的服务器                            │
├─────────────────────────────────────────────────────────┤
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │   Portainer  │  │  Watchtower  │  │   防火墙     │  │
│  │  (Docker UI) │  │  (自动更新)  │  │    (UFW)     │  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
│                                                         │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │ qBittorrent  │  │  Transmission │  │    IYUU+     │  │
│  │   (下载)     │  │   (保种)     │  │  (跨站辅种)  │  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
│                                                         │
│  ┌──────────────┐  ┌──────────────┐                    │
│  │  MoviePilot  │  │   Jellyfin   │                    │
│  │  (自动化)    │  │   (媒体UI)   │                    │
│  └──────────────┘  └──────────────┘                    │
│                                                         │
│  ┌──────────────┐  ┌──────────────┐                    │
│  │    v2ray     │  │  WireGuard   │                    │
│  │   (代理)     │  │    (VPN)     │                    │
│  └──────────────┘  └──────────────┘                    │
└─────────────────────────────────────────────────────────┘
```

## 📋 前置要求

- **操作系统**：Ubuntu 20.04 LTS 或 22.04 LTS (x86_64)
- **最低配置**：2GB 内存，50GB 可用磁盘，2 核 CPU
- **网络**：稳定的互联网连接，能够接收外部连接
- **权限**：服务器的 root 或 sudo 权限
- **域名**（可选）：指向服务器 IP 的域名
- **PT 站账号**：你已注册的私人追踪器账号

## 🚀 快速开始

### 第一步：克隆仓库

```bash
git clone https://github.com/Chauncy-Guo/pt-home-theater-automation.git
cd pt-home-theater-automation
```

### 第二步：配置参数

```bash
# 复制配置模板
cp .env.example .env

# 编辑配置文件
nano .env
```

在 `.env` 文件中设置你的参数：

```env
# 必需配置
SERVER_DOMAIN=你的服务器IP或域名
QB_PASSWORD=你的安全密码
MP_PASSWORD=你的安全密码
# ... 其他配置
```

### 第三步：一键安装

```bash
# 设置脚本可执行权限
chmod +x install.sh

# 执行完整安装
sudo ./install.sh --install
```

### 第四步：完成手动配置

安装完成后，访问配置的地址完成初始设置：

1. **Portainer**（`http://你的域名:9000`）- 创建管理员账号
2. **qBittorrent**（`http://你的域名:8889`）- 修改默认密码
3. **MoviePilot**（`http://你的域名:3000`）- 配置你的 PT 站点
4. **Jellyfin**（`http://你的域名:8096`）- 设置媒体库

## ⚙️ 配置说明

### 环境变量

所有配置都通过 `.env` 文件管理：

| 变量 | 说明 | 是否必需 | 默认值 |
|------|------|----------|--------|
| `SERVER_DOMAIN` | 服务器 IP 或域名 | ✅ | - |
| `QB_PASSWORD` | qBittorrent 密码 | ✅ | - |
| `MP_PASSWORD` | MoviePilot 密码 | ✅ | - |
| `JELLYFIN_API_KEY` | Jellyfin API 密钥 | ❌ | - |
| `TMDB_API_KEY` | TMDB API 密钥 | ❌ | - |
| `PROXY_HOST` | 代理服务器地址 | ❌ | - |

> ⚠️ **安全警告**：切勿将 `.env` 文件提交到版本控制。请始终使用 `.env.example` 模板。

### 目录结构

```
/mnt/data/
├── docker/
│   ├── portainer/      # Portainer 数据
│   ├── qbittorrent/    # qBittorrent 配置
│   ├── moviepilot/     # MoviePilot 数据
│   ├── jellyfin/       # Jellyfin 数据
│   └── transmission/   # Transmission 配置
├── media/
│   ├── movies/         # 电影库
│   ├── tv/             # 电视剧库
│   ├── anime/          # 动漫库
│   └── downloads/      # 下载暂存
└── backup/             # 配置备份
```

## 🎯 服务列表

| 端口 | 服务 | 说明 | 访问地址 |
|------|------|------|----------|
| 9000 | Portainer | Docker 管理界面 | `http://主机:9000` |
| 8889 | qBittorrent | BT 下载客户端 | `http://主机:8889` |
| 3000 | MoviePilot | 媒体自动化 | `http://主机:3000` |
| 3001 | MoviePilot API | API 接口 | `http://主机:3001` |
| 8096 | Jellyfin | 媒体服务器 | `http://主机:8096` |
| 8920 | Jellyfin HTTPS | 安全流媒体 | `https://主机:8920` |
| 9091 | Transmission | BT 保种 | `http://主机:9091` |
| 8787 | IYUU+ | 跨站辅种 | `http://主机:8787` |
| 10809 | v2ray | HTTP 代理（可选） | `http://主机:10809` |
| 51820 | WireGuard | VPN 服务器（可选） | 仅 UDP |

## 📘 使用指南

### 安装脚本参数

```bash
# 完整安装（Docker + 全部服务）
sudo ./install.sh --install

# 仅部署服务（Docker 已安装）
sudo ./install.sh --deploy

# 更新所有服务到最新版本
sudo ./install.sh --update

# 停止所有服务
sudo ./install.sh --stop

# 重启所有服务
sudo ./install.sh --restart

# 备份所有配置
sudo ./install.sh --backup

# 检查系统要求
sudo ./install.sh --check
```

### Docker Compose 命令

```bash
# 启停服务
docker compose up -d          # 启动所有
docker compose down           # 停止所有
docker compose restart        # 重启所有

# 单个服务管理
docker compose up -d qbittorrent    # 启动单个服务
docker compose logs -f moviepilot   # 查看服务日志
docker compose exec jellyfin bash   # 进入容器
```

### Portainer 管理

1. 访问 `http://你的域名:9000`
2. 使用管理员密码登录
3. 查看容器状态、日志和资源使用
4. 创建自定义网络和卷
5. 部署额外的服务栈

## 💾 备份与恢复

### 手动备份

```bash
# 备份所有配置
sudo ./install.sh --backup

# 或手动备份
tar -czf backup.tar.gz /mnt/data/docker/*/config/
```

### 自动备份

系统已配置定时任务，每日自动备份：

```cron
# 位于 /etc/cron.d/pt-station
0 3 * * * root /opt/scripts/backup.sh
```

### 恢复备份

```bash
# 从备份恢复
cp -r /mnt/data/backup/日期时间戳/* /mnt/data/docker/
docker compose restart
```

## 🔧 故障排除

| 问题 | 解决方案 |
|------|----------|
| 容器无法启动 | 查看日志：`docker compose logs <服务名>` |
| 端口冲突 | 停止冲突服务或在 `.env` 中修改端口 |
| 网络问题 | 检查防火墙：`sudo ufw status` |
| 权限被拒绝 | 以 root 运行或检查目录权限 |
| 服务无法访问 | 确认容器正在运行：`docker ps` |

### 常用命令

```bash
# 检查容器状态
docker ps -a

# 查看资源使用
docker stats

# 查看服务日志
docker logs --tail 100 <容器名>

# 测试端口连通性
netstat -tlnp | grep <端口>

# 重启 Docker
sudo systemctl restart docker
```

## ❓ 常见问题

### 什么是 PT 站？

私人追踪器（PT）站是社区驱动的文件分享系统，成员之间分享和保种电影、电视剧、动漫等内容。本工具帮助你搭建和管理自己的 PT 站。

### 这合法吗？

本工具仅提供媒体管理和自动化的技术基础设施。用户需确保遵守当地法律法规以及所参与的私人追踪器的规则。

### 可以在 Windows 或 macOS 上使用吗？

本项目专为 Linux（Ubuntu）设计。对于 Windows 或 macOS 用户，建议使用 Docker Desktop 并手动运行 `docker-compose.yml` 文件。

### 如何保护我的安装？

1. 使用强密码
2. 启用 WireGuard VPN 进行远程访问
3. 配置防火墙规则
4. 保持系统和容器更新
5. 所有 Web 服务使用 HTTPS

### 需要什么硬件资源？

最低 2GB 内存、50GB 磁盘空间和 2 核 CPU。对于 4K 媒体的更佳体验，建议 4GB+ 内存和现代 CPU。

## 🤝 贡献指南

欢迎贡献代码！请在提交 Pull Request 前阅读贡献指南。

1. Fork 本仓库
2. 创建功能分支（`git checkout -b feature/amazing-feature`）
3. 提交更改（`git commit -m '添加精彩功能'`）
4. 推送到分支（`git push origin feature/amazing-feature`）
5. 创建 Pull Request

## 📝 许可证

本项目基于 MIT 许可证开源 - 详见 [LICENSE](LICENSE) 文件。

## 🙏 致谢

- [Docker](https://www.docker.com/) - 容器平台
- [Portainer](https://www.portainer.io/) - Docker 管理工具
- [MoviePilot](https://github.com/jxxghp/MoviePilot) - 媒体自动化
- [Jellyfin](https://jellyfin.org/) - 媒体服务器
- [qBittorrent](https://www.qbittorrent.org/) - BT 客户端
- [IYUU](https://iyuu.cn/) - PT 站管理

## 📞 联系方式

如果你觉得本项目有帮助，请给个 ⭐ Star 支持！有问题或建议，请访问我们的 [GitHub Issues](https://github.com/Chauncy-Guo/pt-home-theater-automation/issues) 页面。
