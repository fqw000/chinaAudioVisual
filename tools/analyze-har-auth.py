#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""HAR 鉴权形态分析器：递归统计响应里的 aliVodInfo / playInfos / playURL / auth_key。

用途：判断服务端在哪些接口、哪些资源上直接下发 CDN 的 auth_key，以及存量资源
是否仍是裸地址。零依赖（仅标准库），不发起任何网络请求。

    python3 tools/analyze-har-auth.py <file.har>               # 汇总
    python3 tools/analyze-har-auth.py <file.har> --urls        # 列出带 auth_key 的地址
    python3 tools/analyze-har-auth.py <file.har> --json        # 机器可读输出

判定口径（2026-12-24 实测，见 docs/16、docs/17）：
    x-tengine-error: denied by req auth: no url arg auth_key  → 裸地址必 403
    x-tengine-error: denied by req auth: invalid md5hash       → auth_key 格式对但签名错
    x-oss-cdn-auth: success                                   → 合法 auth_key，206
"""
import argparse
import collections
import json
import re
import sys
import urllib.parse

VOD = "vod.chinaaudiovisual.cn"
AUTH_KEY_RE = re.compile(r"auth_key=(\d+)-([0-9a-zA-Z]+)-([0-9a-zA-Z]+)-([0-9a-fA-F]+)")


def response_text(entry):
    return ((entry.get("response", {}) or {}).get("content", {}) or {}).get("text", "") or ""


def walk_ali_vod(node, path, sink):
    """递归收集所有含 aliVodInfo 的节点（含 guessLikes / subject / mediaAssets 等嵌套）。"""
    if isinstance(node, dict):
        ai = node.get("aliVodInfo")
        if isinstance(ai, dict):
            sink.append((path, node, ai))
        for k, v in node.items():
            walk_ali_vod(v, path + "/" + k, sink)
    elif isinstance(node, list):
        for i, v in enumerate(node):
            walk_ali_vod(v, "%s[%d]" % (path, i), sink)


def analyze(path):
    with open(path, encoding="utf-8", errors="replace") as f:
        har = json.load(f)
    entries = har["log"]["entries"]

    hosts = collections.Counter()
    paths = collections.Counter()
    for e in entries:
        u = urllib.parse.urlparse(e["request"]["url"])
        hosts[u.netloc] += 1
        paths[(e["request"]["method"], u.path)] += 1

    shape = collections.Counter()
    play_urls = set()
    signed = []          # (entry_index, path, id, title, ctime, videoId, url)
    nodes = []           # (entry_index, path, id, ctime, code, n_play, n_signed)
    req_sign_plain = []

    for idx, e in enumerate(entries):
        text = response_text(e)
        if not text or not text.lstrip().startswith(("{", "[")):
            continue
        try:
            doc = json.loads(text)
        except (ValueError, TypeError):
            continue
        sink = []
        walk_ali_vod(doc, "", sink)
        for p, owner, ai in sink:
            pis = ai.get("playInfos") or []
            n_signed = 0
            for pi in pis:
                u = pi.get("playURL") or ""
                if not u:
                    continue
                play_urls.add(u)
                k = "auth_key" if "auth_key=" in u else ("sign" if "sign=" in u else "no-query")
                shape[k] += 1
                if k == "auth_key":
                    n_signed += 1
                    signed.append((idx, p, owner.get("id"), owner.get("title"),
                                   ai.get("ctime"), ai.get("videoId"), u))
            mz = ai.get("mezzanine") or {}
            fu = mz.get("fileURL") or ""
            if fu:
                k = "auth_key" if "auth_key=" in fu else ("sign" if "sign=" in fu else "no-query")
                shape["fileURL:" + k] += 1
                if "auth_key=" in fu:
                    signed.append((idx, p + "/mezzanine.fileURL", owner.get("id"),
                                   owner.get("title"), ai.get("ctime"), ai.get("videoId"), fu))
            nodes.append((idx, p, owner.get("id"), ai.get("ctime"), ai.get("code"), len(pis), n_signed))

    # 请求头 sign 的明文形态（AES key 见 src/cn_sign.py；此处只统计出现次数，不解密）
    for e in entries:
        for h in e["request"]["headers"]:
            if h["name"].lower() == "sign":
                req_sign_plain.append(h["value"])
                break

    # auth_key 首字段与 aliVodInfo.ctime 的对应关系
    ctime_links = []
    for idx, p, _id, title, ctime, vid, u in signed:
        m = AUTH_KEY_RE.search(u)
        if m and ctime:
            ctime_links.append((int(m.group(1)), int(ctime) // 1000, int(m.group(1)) == int(ctime) // 1000, u))

    return {
        "har": path,
        "creator": har["log"].get("creator"),
        "entries": len(entries),
        "hosts": hosts.most_common(),
        "paths": [(m, p, c) for (m, p), c in paths.most_common() if not p.startswith("/storage/")],
        "sign_headers": len(req_sign_plain),
        "aliVodInfo_nodes": len(nodes),
        "nodes_with_signed_play": sum(1 for n in nodes if n[6]),
        "unique_playURL": len(play_urls),
        "playURL_shapes": dict(shape),
        "signed": signed,
        "ctime_links": ctime_links,
    }


def main():
    ap = argparse.ArgumentParser(description="HAR 鉴权形态分析（零依赖、离线）")
    ap.add_argument("har", help="HAR 文件路径")
    ap.add_argument("--urls", action="store_true", help="列出所有带 auth_key 的地址")
    ap.add_argument("--json", action="store_true", help="输出 JSON")
    a = ap.parse_args()
    r = analyze(a.har)
    if a.json:
        print(json.dumps(r, ensure_ascii=False, indent=2))
        return 0

    print("HAR      :", r["har"], " creator=", r["creator"])
    print("请求总数 :", r["entries"], " sign 头=", r["sign_headers"])
    print("=== 域名分布 ===")
    for host, c in r["hosts"]:
        print("  %4d  %s" % (c, host))
    print("=== 非 /storage/ 接口 ===")
    for m, p, c in r["paths"]:
        print("  %4d  %-6s %s" % (c, m, p))
    print("=== aliVodInfo / playURL 统计 ===")
    print("  aliVodInfo 节点        :", r["aliVodInfo_nodes"])
    print("  含带签名 playURL 的节点:", r["nodes_with_signed_play"])
    print("  去重 playURL           :", r["unique_playURL"])
    for k, v in sorted(r["playURL_shapes"].items()):
        print("  %-24s: %d" % (k, v))
    print("  带 auth_key 的 URL     :", len(r["signed"]))
    print("=== auth_key 首字段 vs aliVodInfo.ctime（秒）===")
    for ts, ct, same, u in r["ctime_links"]:
        print("  auth_key=%d  ctime/1000=%d  %s" % (ts, ct, "一致" if same else "不一致"))
    if a.urls:
        print("=== 带 auth_key 的地址 ===")
        for idx, p, _id, title, ctime, vid, u in r["signed"]:
            print("  entry#%d id=%s title=%s" % (idx, _id, str(title)[:40]))
            print("    path:", p[:110])
            print("    url :", u)
    if not r["signed"]:
        print("\n结论：整份 HAR 未出现任何带 auth_key 的 VOD 地址（全部为裸 playURL）。")
    else:
        owners = {(x[2], str(x[3])[:40]) for x in r["signed"]}
        print("\n结论：带 auth_key 的地址共 %d 条，归属 %d 个资源：%s"
              % (len(r["signed"]), len(owners), owners))
        print("      → 只有这些资源的 playURL 能过 CDN 鉴权；其余裸地址一律 403 no url arg auth_key。")
    return 0


if __name__ == "__main__":
    sys.exit(main())
