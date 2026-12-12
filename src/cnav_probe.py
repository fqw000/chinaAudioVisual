#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
中国视听 API 探针 / 游客 token 自助申请

背景（2026-12-11 实证，见报告 3.11）：
    POST /web/user/getVisitor   空请求体 → 新建一个游客账号，响应 data.token 即会话 token
    token 与账号态权限一致，长期有效；App 重装后也是走这条路径重新拿 token

sign 明文（直解 HAR 得到）：
    {"params":"<字母序 query>","time":<13位毫秒数字>,"url":"https:\\/\\/api..."}

用法：
    python3 cnav_probe.py visitor            # 申请游客 token 并落盘到 ~/.cnav_token.json
    python3 cnav_probe.py visitor --no-save  # 只看不存
    python3 cnav_probe.py call /column/getAllList pid=0&section=1 --token <tok>
    python3 cnav_probe.py sign /path 'a=1&b=2'
"""
import base64
import json
import os
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

from Crypto.Cipher import AES
from Crypto.Util.Padding import pad

KEY = b"01234567890123450123456789012345"
BASE = "https://api.chinaaudiovisual.cn"
STORE = os.path.expanduser("~/.cnav_token.json")


def make_sign(url, params="", ts=None):
    ts = int(time.time() * 1000) if ts is None else int(ts)
    pt = '{"params":%s,"time":%d,"url":%s}' % (
        json.dumps(params, ensure_ascii=False),
        ts,
        json.dumps(url, ensure_ascii=False).replace("/", "\\/"),
    )
    ct = AES.new(KEY, AES.MODE_ECB).encrypt(pad(pt.encode(), 16))
    return base64.b64encode(ct).decode(), pt


def call(path, params="", token=None, timeout=20):
    """POST 一个接口，params 自动按字母序拼接（服务端要求）。"""
    if token:
        params = (params + "&" if params else "") + "token=" + token
    pairs = [p.split("=", 1) for p in params.split("&") if p]
    pairs.sort(key=lambda kv: kv[0])
    body = "&".join("%s=%s" % (k, urllib.parse.quote_plus(v)) for k, v in pairs)
    url = BASE + path
    sign, _ = make_sign(url, body)
    req = urllib.request.Request(url, data=body.encode(), method="POST", headers={
        "Content-Type": "application/x-www-form-urlencoded; charset=utf-8",
        "Accept": "*/*",
        "headers": "1.1.3",
        "sign": sign,
    })
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            return r.status, r.read().decode("utf-8", "replace")
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8", "replace")
    except Exception as e:
        return None, "%s: %s" % (type(e).__name__, e)


def fetch_visitor(retries=6, base_delay=3.0, verbose=True):
    """申请游客账号。服务端有创建限流，失败要退避重试。"""
    delay = base_delay
    for i in range(1, retries + 1):
        st, out = call("/web/user/getVisitor", "")
        try:
            j = json.loads(out)
        except Exception:
            j = {}
        d = j.get("data")
        if isinstance(d, dict) and d.get("token"):
            if verbose:
                print("第 %d 次成功：id=%s token=%s" % (i, d.get("id"), d["token"]))
            return d["token"], d.get("id")
        if verbose:
            print("第 %d 次失败（%s），%.0fs 后重试" % (i, (out or "")[:60], delay))
        time.sleep(delay)
        delay = min(delay * 1.6, 20)
    return None, None


def save_store(tok, uid):
    d = {}
    if os.path.exists(STORE):
        try:
            d = json.load(open(STORE, encoding="utf-8"))
        except Exception:
            d = {}
    d.update({"token": tok, "source": "getVisitor", "saved_at": time.time(),
              "device_id": "", "app_version": "1.1.3", "last_ok": time.time(),
              "fails": 0, "note": "visitor id=%s" % uid})
    d["saved_at_h"] = time.strftime("%Y-%m-%d %H:%M:%S", time.localtime())
    tmp = STORE + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(d, f, ensure_ascii=False, indent=2)
    os.chmod(tmp, 0o600)
    os.replace(tmp, STORE)
    return STORE


def main(argv):
    cmd = argv[0] if argv else "visitor"
    if cmd == "sign":
        s, pt = make_sign(argv[1], argv[2] if len(argv) > 2 else "")
        print(pt)
        print(s)
        return 0

    if cmd == "visitor":
        tok, uid = fetch_visitor()
        if not tok:
            print("申请失败，请换网络或稍后再试")
            return 1
        st, out = call("/column/getAllList", "pid=0&section=1", token=tok)
        print("探活 /column/getAllList →", out[:120])
        if "--no-save" not in argv:
            print("已写入", save_store(tok, uid))
        return 0

    if cmd == "call" and len(argv) > 1:
        tok = None
        params = ""
        rest = argv[1:]
        for i, a in enumerate(rest):
            if a == "--token":
                tok = rest[i + 1]
            elif i == 0 or not a.startswith("--"):
                if i > 0 and rest[i - 1] != "--token":
                    params = a
        st, out = call(rest[0], params, token=tok)
        print(st, out[:2000])
        return 0

    print(__doc__)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
