#!/usr/bin/env python3
# ============================================================
# 自动清理: 媒体库低做种量种子 (调用 MoviePilot API)
# 阈值: 上传 < 5GB 且 做种 > 7天 且 分享率 < 1.0
# ============================================================
import json, urllib.request, urllib.parse, sys

API = "http://localhost:3000/api/v1"
USER = "admin"
PWD  = "ChangeMe_2026"   # 与 .env 中 MP_PASSWORD 一致

# 阈值
MIN_UPLOADED   = 5  * 1024**3   # 5GB
MIN_SEED_TIME  = 7  * 86400     # 7 天
MIN_RATIO      = 1.0

def http(method, path, body=None, token=None):
    data = None
    headers = {}
    if body is not None:
        data = json.dumps(body).encode()
        headers["Content-Type"] = "application/json"
    if token: headers["Authorization"] = f"Bearer {token}"
    req = urllib.request.Request(API + path, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            return json.loads(r.read().decode())
    except urllib.error.HTTPError as e:
        return {"success": False, "code": e.code, "body": e.read().decode()}

# 1. 登录
print("==> 登录 MoviePilot")
login = http("POST", "/login/access-token",
             body=urllib.parse.urlencode({"username": USER, "password": PWD}).encode(),
             token=None)
# 上面 urlencoded 走错, 改用 application/x-www-form-urlencoded
import urllib.request as ur
data = urllib.parse.urlencode({"username": USER, "password": PWD}).encode()
req = ur.Request(API + "/login/access-token", data=data,
                 headers={"Content-Type": "application/x-www-form-urlencoded"})
with ur.urlopen(req, timeout=15) as r:
    login = json.loads(r.read().decode())

token = login.get("access_token")
if not token:
    print("登录失败:", login); sys.exit(1)
print("   token OK")

# 2. 触发辅种
print("==> 启动辅种 (所有站点)")
print(http("POST", "/seed/start", body={"source": "all"}, token=token))

# 3. 清理低做种量种子
print("==> 清理低做种量种子")
print(http("POST", "/seed/remove", body={
    "min_uploaded":    MIN_UPLOADED,
    "min_seeding_time": MIN_SEED_TIME,
    "min_ratio":       MIN_RATIO,
    "keep_rare":       True,
}, token=token))

# 4. 报告磁盘
print("==> 磁盘信息")
print(http("GET", "/system/env", token=token))
