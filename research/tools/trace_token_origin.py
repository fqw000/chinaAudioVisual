#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
trace_token_origin.py —— 从 HAR 离线判定 token 到底是「先收到」还是「先发出」

为什么用 HAR：
  iOS 端没有 360 加固，App 能正常跑，Charles 可以直接看明文。把 iOS 的完整
  抓包导出成 HAR，按时间排序后看每个 token 的「首次出现方向」，就能定论：
    首次出现在**响应**里 → 服务端下发
    首次出现在**请求**里 → 发请求前本地就有了（持久化或本地生成）
  这比在 Android 上跟加固壳周旋省事得多。

用法：
  python3 trace_token_origin.py --har charles.har
  python3 trace_token_origin.py --har charles.har --token '3mzhEoED8mty9Blc6iSduATjppWbYAeUY0nZErlWAAs='
  python3 trace_token_origin.py --har charles.har --json      # 机器可读输出
"""

import argparse
import base64
import json
import re
import sys
import zlib

TOKEN_PARAM = re.compile(r'token=([A-Za-z0-9%+/=_\-\.]{20,})', re.I)
B64_44 = re.compile(r'(?<![A-Za-z0-9+/])[A-Za-z0-9+/]{43}=(?![A-Za-z0-9+/])')

# 这些域名的请求不是业务接口，token 命中多半是 SDK 设备 ID
NOISE_HOST = re.compile(r'mpush|agoo|accs|bugly|umeng|amap|aliyun\.com/|tbs|smtt', re.I)


def unquote(s):
    try:
        from urllib.parse import unquote as _u
        return _u(s)
    except Exception:
        return s


def resp_text(entry):
    """把响应体还原成可读文本（处理 base64 / gzip）"""
    content = (entry.get('response') or {}).get('content') or {}
    text = content.get('text') or ''
    if not text:
        return ''
    if content.get('encoding') == 'base64':
        try:
            raw = base64.b64decode(text, validate=False)
        except Exception:
            return ''
        # Charles 可能把 gzip 原样 base64 了
        try:
            raw = zlib.decompress(raw, 16 + zlib.MAX_WBITS)
        except Exception:
            try:
                raw = zlib.decompress(raw)
            except Exception:
                pass
        return raw.decode('utf-8', 'ignore')
    return text


def req_tokens(entry):
    """请求里携带的 token"""
    req = entry.get('request') or {}
    url = req.get('url') or ''
    out = []

    for m in TOKEN_PARAM.finditer(url):
        out.append((unquote(m.group(1)), 'query'))

    pd = req.get('postData') or {}
    body = pd.get('text') or ''
    for m in TOKEN_PARAM.finditer(body):
        out.append((unquote(m.group(1)), 'body'))
    for p in (pd.get('params') or []):
        if (p.get('name') or '').lower() == 'token' and p.get('value'):
            out.append((p['value'], 'form-param'))

    # Header 里极少，但也扫一下
    for h in (req.get('headers') or []):
        if (h.get('name') or '').lower() in ('token', 'authorization', 'x-token'):
            v = (h.get('value') or '').strip()
            if len(v) >= 20:
                out.append((v.split()[-1], 'header'))

    return out


def resp_tokens(entry):
    text = resp_text(entry)
    if not text:
        return []
    out = []
    for m in TOKEN_PARAM.finditer(text):
        out.append((unquote(m.group(1)), 'resp-body'))
    for m in B64_44.finditer(text):
        out.append((m.group(0), 'resp-b64'))
    return out


def short(t, n=12):
    return t if len(t) <= n + 6 else f"{t[:n]}...{t[-4:]}"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--har', required=True)
    ap.add_argument('--token', help='只关注这个 token')
    ap.add_argument('--json', action='store_true')
    args = ap.parse_args()

    with open(args.har, 'r', encoding='utf-8', errors='ignore') as f:
        har = json.load(f)

    entries = har['log']['entries']
    # 按开始时间排序（HAR 一般已有序，保险起见）
    entries.sort(key=lambda e: e.get('startedDateTime', ''))

    focus = args.token.strip() if args.token else None
    first = {}          # token -> (idx, dir, url, time, method, status)
    order = []
    timeline = []

    for idx, e in enumerate(entries):
        req = e.get('request') or {}
        url = req.get('url') or ''
        method = (req.get('method') or 'GET').upper()
        status = (e.get('response') or {}).get('status', 0)
        ts = e.get('startedDateTime', '')[11:23]
        host = re.sub(r'^https?://([^/]+).*$', r'\1', url)

        w = req_tokens(e)
        r = resp_tokens(e)

        # 记录首次出现
        for tok, where in w:
            if focus and tok != focus:
                continue
            if tok not in first:
                first[tok] = (idx, 'W', url, ts, method, where)
                order.append(tok)
        for tok, where in r:
            if focus and tok != focus:
                continue
            if tok not in first:
                first[tok] = (idx, 'R', url, ts, method, where)
                order.append(tok)

        if focus and any(t == focus for t, _ in w + r):
            timeline.append((ts, idx, method, status, url, 'W' if any(t == focus for t, _ in w) else '-',
                             'R' if any(t == focus for t, _ in r) else '-', host))

    if args.json:
        print(json.dumps({
            'entries': len(entries),
            'tokens': [{'token': t, 'first_dir': first[t][1], 'first_url': first[t][2],
                        'first_time': first[t][3], 'where': first[t][5]} for t in order]
        }, ensure_ascii=False, indent=2))
        return

    print(f"[*] HAR 共 {len(entries)} 条请求")
    print(f"[*] 发现 token 候选 {len(order)} 个")
    print()

    if not order:
        print("[!] 一个 token 都没在 HAR 里出现。")
        print("    可能原因：HAR 只录了部分域名；或 token 走的是 WebSocket/QUIC。")
        return

    # 逐个 token 给结论
    print("=" * 96)
    print(f"{'方向':<4}{'首次出现':<14}{'token':<26}{'来源':<14}URL")
    print("=" * 96)
    for t in order:
        idx, d, url, ts, method, where = first[t]
        host = re.sub(r'^https?://([^/]+).*$', r'\1', url)
        path = re.sub(r'^https?://[^/]+', '', url)[:48]
        print(f"{d:<4}{ts:<14}{short(t):<26}{where:<14}{host}{path}")

    print()
    # 结论
    wins = [t for t in order if first[t][1] == 'W']
    rins = [t for t in order if first[t][1] == 'R']

    if focus:
        f = first.get(focus)
        if not f:
            print(f"[!] 指定的 token 未在 HAR 中出现")
        elif f[1] == 'R':
            print(f"[结论] 该 token 首次出现在**响应**（{f[3]}，{f[2][:80]}）")
            print(f"       → 服务端下发。去这条响应体里找签发接口和字段名。")
        else:
            print(f"[结论] 该 token 首次出现在**请求**（{f[3]}，{f[2][:80]}）")
            print(f"       → 发请求前本地已有。它是持久化还是本地生成，看这条请求之前")
            print(f"         有没有任何响应体包含它；没有则指向本地生成或更早的持久化。")
        print()

    if wins and rins:
        print(f"[提示] 两类都出现了：{len(rins)} 个先收到、{len(wins)} 个先发出。")
        print("       先收到的多半是真正的业务 token（如 44 位）；先发出的可能是")
        print("       上一次会话遗留、或 SDK 自带的设备凭证，逐个核对 URL 域名。")

    # 如果有 focus，打印它前后 6 条上下文
    if focus and timeline:
        print()
        print("=" * 96)
        print("该 token 相关请求的时间线（前后各 3 条）")
        print("=" * 96)
        idxs = [x[1] for x in timeline]
        lo, hi = max(0, min(idxs) - 3), min(len(entries) - 1, max(idxs) + 3)
        for idx in range(lo, hi + 1):
            e = entries[idx]
            req = e.get('request') or {}
            url = req.get('url') or ''
            host = re.sub(r'^https?://([^/]+).*$', r'\1', url)
            path = re.sub(r'^https?://[^/]+', '', url)[:56]
            w = 'W' if any(t == focus for t, _ in req_tokens(e)) else ' '
            r = 'R' if any(t == focus for t, _ in resp_tokens(e)) else ' '
            mark = '>>>' if idx in idxs else '   '
            print(f"{mark} {e.get('startedDateTime','')[11:23]}  {w}{r}  "
                  f"{(req.get('method') or 'GET'):<5}{(e.get('response') or {}).get('status',0):<4} "
                  f"{host}{path}")


if __name__ == '__main__':
    main()
