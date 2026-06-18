#!/usr/bin/env python3
# ============================================================
# 健康巡检: 容器/磁盘/PT 服务状态
# 建议加 cron: */30 * * * * python3 /opt/scripts/healthcheck.py
# ============================================================
import json, subprocess, urllib.request, urllib.error, sys
from datetime import datetime

CONTAINERS = ["portainer", "qbittorrent", "transmission", "moviepilot",
              "jellyfin", "iyuu", "watchtower"]
PORTS = {
    "portainer":    9000,
    "qbittorrent":  8889,
    "transmission": 9091,
    "moviepilot":   3000,
    "jellyfin":     8096,
    "iyuu":         8787,
}
WARN_DISK_PCT = 80
CRIT_DISK_PCT = 90

def run(cmd):
    return subprocess.run(cmd, shell=True, capture_output=True, text=True).stdout

def check_container(name):
    s = run(f"docker inspect -f '{{{{.State.Status}}}}' {name} 2>/dev/null").strip()
    return (s == "running"), s or "not-found"

def check_port(host, port):
    try:
        with urllib.request.urlopen(f"http://{host}:{port}", timeout=5) as r:
            return r.status == 200
    except Exception:
        return False

def check_disk():
    out = run("df / | tail -1")
    parts = out.split()
    used = int(parts[4].rstrip("%"))
    return used, used > CRIT_DISK_PCT, used > WARN_DISK_PCT

def main():
    lines = [f"==== PT Station HealthCheck @ {datetime.now():%Y-%m-%d %H:%M:%S} ===="]
    fail = []

    for c in CONTAINERS:
        ok, status = check_container(c)
        flag = "✅" if ok else "❌"
        lines.append(f"{flag} container {c:15s} {status}")
        if not ok: fail.append(c)

    for name, port in PORTS.items():
        ok = check_port("127.0.0.1", port)
        flag = "✅" if ok else "❌"
        lines.append(f"{flag} port {name:15s} :{port}")
        if not ok and name in [c for c in CONTAINERS]:
            fail.append(f"port-{name}")

    pct, crit, warn = check_disk()
    flag = "❌" if crit else ("⚠️ " if warn else "✅")
    lines.append(f"{flag} disk usage: {pct}% (warn>{WARN_DISK_PCT}% crit>{CRIT_DISK_PCT}%)")
    if crit: fail.append("disk")

    text = "\n".join(lines)
    print(text)

    log = "/mnt/data/logs/healthcheck.log"
    try:
        with open(log, "a") as f: f.write(text + "\n\n")
    except Exception: pass

    sys.exit(1 if fail else 0)

if __name__ == "__main__":
    main()
