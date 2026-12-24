#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""点播 auth_key 现取：把 m3u8 里失效的 ?sign= 裸地址换成 API 现签的可播地址。

2026-12-24 起该功能已内建进 src/cnav-probe.js 的 --export 主流程（默认开启，
--refresh-definition/-workers/-limit 可调，--no-refresh-vod 关闭）；本工具保留作
独立批量刷新/单条调试通道，例如对已有的 out/*.m3u8 就地换签。

2026-12-24 起 vod.chinaaudiovisual.cn 启用阿里云 CDN/OSS 的 auth_key URL 鉴权，
本地 AES 现签的 ?sign= 一律 403 no url arg auth_key。但服务端提供了现取通道：

    GET https://api.chinaaudiovisual.cn/storage/video/<videoId>.mp4
    sign: Base64(AES-256-ECB({"time":"<ms>","file":"<videoId>.mp4"}))
    → 302 Location: https://vod.chinaaudiovisual.cn/...-sd.mp4?auth_key=<过期时刻>-0-0-<md5>

即 docs/01 B.9「点播镜像」在 12-24 后由 206 改为 302 现签（TTL 实测 4 小时），
sign 头必需、X-Device-ID/version 非必需，可用 ?definition=LD|SD|HD 选档位。
证据链见 docs/18-点播auth_key现取302修复路径.md。

用法：
    python3 tools/refresh-vod-auth.py --playlist out/vod.m3u8 --out out/vod-auth.m3u8
    python3 tools/refresh-vod-auth.py --playlist out/vod.m3u8 --limit 20 --definition HD
    python3 tools/refresh-vod-auth.py --url '<裸 vod 地址>'       # 单条调试

依赖：pycryptodome（与 src/cn_sign.py 相同），其余仅标准库，不请求任何第三方。
"""
import argparse
import base64
import concurrent.futures
import datetime
import json
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

try:
    from Crypto.Cipher import AES
    from Crypto.Util.Padding import pad
except ImportError:
    sys.exit("需要 pycryptodome：sudo pip3 install pycryptodome（src/cn_sign.py 同款依赖）")

KEY = b"01234567890123450123456789012345"          # 与 src/cnav-probe.js / cn_sign.py 一致
API = "https://api.chinaaudiovisual.cn"
DEVICE_ID = "edaf387a73794d978fa712cf233899a6"      # 实测非必需，保留与 App 一致
UA = "aliplayer(appv=1.1.3(1)&av=7.2.0&av2=7.2.0_44961375&os=iOS&ov=16.2&dm=iPhone15,3)"
VOD = "vod.chinaaudiovisual.cn"
VID_RE = re.compile(r"https?://vod\.chinaaudiovisual\.cn/([0-9a-f]{32})/")
AK_RE = re.compile(r"auth_key=(\d+)-0-0-([0-9a-f]+)")


class NoRedirect(urllib.request.HTTPRedirectHandler):
    """只要 302 的 Location，不跟随（避免真去下载视频）。"""

    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


OPENER = urllib.request.build_opener(NoRedirect)


def sign_file(filename, ts=None):
    """自家 sign 头：{"time":"<ms 字符串>","file":"<文件名>"}，AES-256-ECB + PKCS7。"""
    ts = ts if ts is not None else int(time.time() * 1000)
    plain = '{"time":"%d","file":%s}' % (ts, json.dumps(filename, ensure_ascii=False))
    return base64.b64encode(AES.new(KEY, AES.MODE_ECB).encrypt(pad(plain.encode(), 16))).decode()


def resolve(video_id, definition="HD", timeout=15, retries=2):
    """经 /storage/video/<vid>.mp4 换取带 auth_key 的 302 Location。"""
    url = "%s/storage/video/%s.mp4" % (API, video_id)
    if definition:
        url += "?definition=" + urllib.parse.quote(definition)
    hdr = {
        "User-Agent": UA, "X-Device-ID": DEVICE_ID, "version": "1.1.3",
        "Referer": API + "/", "Range": "bytes=0-1023",
        "sign": sign_file(video_id + ".mp4"),
    }
    last = ""
    for attempt in range(retries + 1):
        try:
            with OPENER.open(urllib.request.Request(url, headers=hdr), timeout=timeout) as r:
                loc = (r.headers.get("Location") or r.headers.get("location") or "")
                if loc:
                    return loc, ""
                last = "HTTP %s 无 Location" % r.status
        except urllib.error.HTTPError as e:
            loc = e.headers.get("Location") or e.headers.get("location") or ""
            if loc:
                return loc, ""
            last = "HTTP %s" % e.code
        except Exception as e:  # noqa: BLE001 - 网络类错误统一重试
            last = "%s: %s" % (type(e).__name__, e)
        if attempt < retries:
            time.sleep(0.3 * (attempt + 1))
    return "", last


def video_id_of(url):
    m = VID_RE.search(url)
    return m.group(1) if m else ""


def expire_of(loc):
    m = AK_RE.search(loc)
    return int(m.group(1)) if m else 0


def main():
    ap = argparse.ArgumentParser(description="点播 auth_key 现取（/storage/video 302 → 可播地址）")
    ap.add_argument("--playlist", help="输入 m3u8/文本，保留非 URL 行，只替换点播地址")
    ap.add_argument("--url", help="单条裸地址调试")
    ap.add_argument("--out", help="输出文件（默认 <playlist>.refreshed.m3u8）")
    ap.add_argument("--definition", default="HD", choices=["LD", "SD", "HD"],
                    help="清晰度档位，默认 HD（与 cnav-probe.js --export 默认一致；全量 HD 实测 10088/10088）")
    ap.add_argument("--limit", type=int, default=0, help="只处理前 N 条（0=全部）")
    ap.add_argument("--workers", type=int, default=8, help="并发数（默认 8）")
    ap.add_argument("--timeout", type=int, default=15)
    ap.add_argument("--retries", type=int, default=2)
    ap.add_argument("--playlist-only-vod", action="store_true",
                    help="只输出成功换取的点播行（丢弃原裸地址）")
    a = ap.parse_args()

    if a.url:
        vid = video_id_of(a.url)
        if not vid:
            sys.exit("不是 vod.chinaaudiovisual.cn/<videoId>/... 形态的地址")
        loc, err = resolve(vid, a.definition, a.timeout, a.retries)
        print("videoId :", vid)
        print("Location:", loc or "-")
        print("错误    :", err or "-")
        if loc:
            exp = expire_of(loc)
            print("过期时刻:", datetime.datetime.utcfromtimestamp(exp).strftime("%Y-%m-%d %H:%M:%S UTC"),
                  "/ +8", datetime.datetime.utcfromtimestamp(exp + 8 * 3600).strftime("%Y-%m-%d %H:%M:%S"))
        return 0 if loc else 1

    if not a.playlist:
        ap.error("请给出 --playlist <m3u8> 或 --url <地址>")

    with open(a.playlist, encoding="utf-8", errors="replace") as f:
        lines = f.read().splitlines()
    targets = []   # (行号, 原 URL, videoId)
    for i, line in enumerate(lines):
        s = line.strip()
        if s.startswith("http://") or s.startswith("https://"):
            vid = video_id_of(s)
            if vid and VOD in s:
                targets.append((i, s, vid))
    if a.limit:
        targets = targets[:a.limit]

    print("读取 %s：%d 行，其中点播 %d 条；现取 %s 档，并发 %d"
          % (a.playlist, len(lines), len(targets), a.definition, a.workers))
    t0 = time.time()

    def work(item):
        idx, url, vid = item
        loc, err = resolve(vid, a.definition, a.timeout, a.retries)
        return idx, url, vid, loc, err

    results = {}
    with concurrent.futures.ThreadPoolExecutor(max_workers=a.workers) as ex:
        for idx, url, vid, loc, err in ex.map(work, targets):
            results[idx] = (url, vid, loc, err)

    ok = sum(1 for v in results.values() if v[2])
    expires = [expire_of(v[2]) for v in results.values() if v[2] and expire_of(v[2])]
    print("现取完成：成功 %d / %d，耗时 %.1fs" % (ok, len(results), time.time() - t0))
    if expires:
        exp = min(expires)
        print("最早过期：%s UTC（+8 %s），TTL 约 4 小时，需每 <4h 刷新一次"
              % (datetime.datetime.utcfromtimestamp(exp).strftime("%Y-%m-%d %H:%M:%S"),
                 datetime.datetime.utcfromtimestamp(exp + 8 * 3600).strftime("%Y-%m-%d %H:%M:%S")))
    errs = {}
    for url, vid, loc, err in results.values():
        if err:
            errs[err] = errs.get(err, 0) + 1
    if errs:
        print("失败原因：", ", ".join("%s×%d" % (k, v) for k, v in errs.items()))

    out_lines = []
    for i, line in enumerate(lines):
        if i in results:
            url, vid, loc, err = results[i]
            if loc:
                out_lines.append(loc)
            elif a.playlist_only_vod:
                continue
            else:
                out_lines.append(line)     # 失败保留原地址，便于下次重试
        else:
            out_lines.append(line)
    # 头部加一行说明（放在 #EXTM3U 之后）
    stamp = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    note = "# auth_key 现取刷新 %s · 成功 %d/%d · definition=%s · TTL≈4h · 工具 tools/refresh-vod-auth.py · 见 docs/18" % (
        stamp, ok, len(results), a.definition)
    ins = 1 if out_lines and out_lines[0].startswith("#EXTM3U") else 0
    out_lines.insert(ins, note)

    out = a.out or (a.playlist + ".refreshed.m3u8")
    with open(out, "w", encoding="utf-8") as f:
        f.write("\n".join(out_lines) + "\n")
    print("已写入", out, "共", len(out_lines), "行")
    return 0 if ok == len(results) else 1


if __name__ == "__main__":
    sys.exit(main())
