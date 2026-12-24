#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
点播 403 一键判定：读 CDN 响应头，区分「CDN 鉴权形态」与「UA / 时效 / 出口 IP」。

背景（2026-12-24 实测）：
  vod.chinaaudiovisual.cn 边缘启用阿里云 CDN/OSS 的 auth_key URL 鉴权后，
  403 页面（238B Tengine HTML）本身看不出原因，但响应头会直说：
      x-tengine-error: denied by req auth: no url arg auth_key
  只要看到这一行，就不是 UA 黑名单、不是 auth_key 过期、不是出口 IP 被拦，
  而是 URL 里根本没有 CDN 要求的 auth_key 参数；本地 AES 现签的 ?sign= 无效。

修复（2026-12-24 起）：探针 --export 默认经 /storage/video/<vid>.mp4 现取 302
  换服务端现签 auth_key（见 docs/18）；本工具用于判定单条/抽样地址的拒绝原因。

用法：
  python3 tools/diagnose-vod-auth.py <URL>
  python3 tools/diagnose-vod-auth.py --playlist out/vod.m3u8 --sample 5
  python3 tools/diagnose-vod-auth.py <URL> --auth-key <ts-rand-uid-md5>
  python3 tools/diagnose-vod-auth.py --playlist out/vod.m3u8            # 默认抽 3 条

零第三方依赖，只发 Range: bytes=0-1（每条最多 2 字节媒体数据）。
"""
import argparse
import collections
import random
import sys
import urllib.error
import urllib.parse
import urllib.request

UA = "cnav-probe/2.0 (+node)"


def probe(url, auth_key=None, timeout=12):
    if auth_key:
        sep = "&" if "?" in url else "?"
        url = f"{url}{sep}auth_key={auth_key}"
    req = urllib.request.Request(url, headers={
        "User-Agent": UA,
        "Range": "bytes=0-1",
        "Accept": "*/*",
        # 与官方播放器一致：点播带此 Referer 无害（实测 206 不变），
        # 直播 4K/地方台 CDN 缺它必 403（见 docs/20），故默认一并注入。
        "Referer": "https://api.chinaaudiovisual.cn/",
    })
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            return r.status, {k.lower(): v for k, v in r.headers.items()}, url
    except urllib.error.HTTPError as e:
        # HTTP/1.1 下头名是首字母大写（X-Tengine-Error），统一小写后再判读
        return e.code, {k.lower(): v for k, v in e.headers.items()}, url
    except Exception as e:  # noqa: BLE001 - 诊断工具需如实回报网络异常
        return 0, {"error": f"{type(e).__name__}: {e}"}, url


def classify(status, h):
    te = h.get("x-tengine-error", "") or ""
    ca = h.get("x-oss-cdn-auth", "") or ""
    if status in (200, 206):
        return "OK", "可播；CDN 鉴权通过（x-oss-cdn-auth: %s）" % (ca or "无此头")
    if "no url arg auth_key" in te:
        return "NEED_AUTH_KEY", "CDN 已启用 auth_key URL 鉴权，URL 缺 auth_key；?sign= 本地现签不被认可"
    if "invalid md5hash" in te:
        return "BAD_MD5", "auth_key 格式合法但 md5 签名错误；A 型 md5 依赖 CDN 私钥，本地无法补签，需服务端重新签发"
    if "invalid url arg auth_key" in te:
        return "BAD_AUTH_KEY", "auth_key 存在但格式/签名不合法，需服务端重新签发"
    if "expired" in te.lower() or "out of date" in te.lower():
        return "EXPIRED", "auth_key 已过期，需重新现取"
    if "UA ACL" in te or "denied by UA" in te:
        return "UA_ACL", "命中 Tengine UA 子串黑名单（gehua 直播 CDN 的情形），换白名单 UA"
    if status == 403:
        return "403_OTHER", "403 但未给出鉴权原因；若 server 为 MC_VCLOUD_LIVE 等直播 CDN，先确认已带官方 Referer: https://api.chinaaudiovisual.cn/（见 docs/20），再看防盗链 / 出口 IP / 时效"
    return "OTHER", "非鉴权类失败（网络/路径/流下线）"


def show(url, status, h, tag, reason, verbose=False):
    print("─" * 78)
    print("URL      ", url[:200])
    print("HTTP     ", status, " server=", h.get("server", "-"),
          " content-type=", h.get("content-type", "-"))
    print("x-tengine-error :", h.get("x-tengine-error", "-"))
    print("x-oss-cdn-auth  :", h.get("x-oss-cdn-auth", "-"))
    print("判定     ", tag, "·", reason)
    if verbose:
        for k in ("via", "eagleid", "x-oss-request-id", "content-length", "date"):
            if k in h:
                print("  %-18s %s" % (k + ":", h[k]))


def from_playlist(path):
    urls = []
    with open(path, encoding="utf-8", errors="replace") as f:
        for line in f:
            line = line.strip()
            if line.startswith("http://") or line.startswith("https://"):
                urls.append(line)
    return urls


def main():
    ap = argparse.ArgumentParser(description="点播 403 / CDN auth_key 鉴权判定")
    ap.add_argument("url", nargs="?", help="单条播放地址")
    ap.add_argument("--playlist", help="从 m3u8/文本里读取地址并抽样")
    ap.add_argument("--sample", type=int, default=3, help="抽样条数（默认 3）")
    ap.add_argument("--auth-key", help="附加一个 auth_key 做对照实验")
    ap.add_argument("--timeout", type=int, default=12)
    ap.add_argument("-v", "--verbose", action="store_true")
    a = ap.parse_args()

    targets = []
    if a.url:
        targets.append(a.url)
    if a.playlist:
        all_urls = from_playlist(a.playlist)
        # 本工具只判点播 CDN 鉴权；镜像/geHuaLive/第三方直播源各有自己的 403 规则，不混进汇总
        pool = [u for u in all_urls if urllib.parse.urlparse(u).netloc.endswith("vod.chinaaudiovisual.cn")]
        skipped = len(all_urls) - len(pool)
        print(f"读取 {a.playlist}：{len(all_urls)} 条地址，其中点播 {len(pool)} 条"
              + (f"（跳过 {skipped} 条非点播地址）" if skipped else "") + f"，抽样 {min(a.sample, len(pool))} 条")
        k = min(a.sample, len(pool))
        targets += random.Random(42).sample(pool, k) if k else []
    if not targets:
        ap.error("请给出 URL 或 --playlist <m3u8>")

    tally = collections.Counter()
    for u in targets:
        status, h, final = probe(u, a.auth_key, a.timeout)
        tag, reason = classify(status, h)
        tally[tag] += 1
        show(final, status, h, tag, reason, a.verbose)

    print("─" * 78)
    print("汇总：", ", ".join(f"{k}={v}" for k, v in tally.most_common()))
    if tally.get("NEED_AUTH_KEY"):
        print("""
结论：CDN 强制 auth_key URL 鉴权。
  · 不是 UA 黑名单、不是 auth_key 过期、不是出口 IP 白名单、不是 ?sign= 时效；
  · 本地 AES 现签的 ?sign= 与 sign 请求头都不是 CDN 认可的凭证；
  · 服务端现签地址可播（响应头 x-oss-cdn-auth: success），A 型 <到期>-0-0-<md5>，TTL 4h；
  · 修复/排障见 docs/16-点播403根因与CDN鉴权变更.md、docs/18-点播auth_key现取302修复路径.md；
  · 探针 --export 默认已经 B.9 /storage/video/<vid>.mp4 现取 302 换取现签地址（无需 CDN 私钥），
    重跑 --export 即可恢复全量可播；--no-refresh-vod 才回退到只过滤裸地址。
""")
        return 2
    if tally.get("BAD_MD5") or tally.get("BAD_AUTH_KEY"):
        print("""
结论：auth_key 存在但签名/格式不合法（invalid md5hash / invalid url arg auth_key）。
  · A 型 md5 依赖 CDN 私钥，本地无法伪造；但服务端 B.9 现取通道不依赖私钥；
  · 重跑 --export 会重新现签；单条复核 tools/refresh-vod-auth.py --url <裸地址>，见 docs/18。
""")
        return 3
    if tally.get("OK"):
        print("结论：抽样地址可播，CDN 未强制 auth_key（或已带合法 auth_key）。")
    return 0


if __name__ == "__main__":
    sys.exit(main())
