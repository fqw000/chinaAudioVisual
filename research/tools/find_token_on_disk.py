#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
find_token_on_disk.py —— 拿一个**已确认有效**的 token，在 App 数据目录里精确搜它的落盘痕迹。

为什么需要它：
  之前的 --adb-scan 是"猜"——扫所有 44 位 base64，结果被 STS 凭证、推送 deviceId
  干扰，误报一堆。而现在已经从 TLS 明文里拿到了确定的值，反过来搜就变成"精确匹配"，
  三种形态一起搜：base64 文本 / hex 文本 / 32 字节原始数据。

用法：
  # 1) 把 App 数据目录整个拉下来（手机需 root）
  adb shell "su -c 'cd /data/data/com.prc.chinaaudiovisual.app && tar -cf - .'" > appdata.tar

  # 2) 搜
  python3 find_token_on_disk.py --token '3mzhEoED8mty9Blc6iSduATjppWbYAeUY0nZErlWAAs=' --tar appdata.tar

  # 也支持已解包的目录
  python3 find_token_on_disk.py --token '...' --dir ./appdata_extracted

  # 顺手把整个 tar 里的 SQLite / MMKV / 小文件列出来，避免漏掉候选
  python3 find_token_on_disk.py --token '...' --tar appdata.tar --list-candidates
"""

import argparse
import base64
import binascii
import io
import os
import sys
import tarfile
import urllib.parse

MAX_FILE = 64 * 1024 * 1024          # 单文件上限 64MB，视频缓存跳过
SKIP_EXT = {'.mp4', '.mp3', '.m4a', '.png', '.jpg', '.jpeg', '.webp', '.gif',
            '.ttf', '.otf', '.so', '.dex', '.zip', '.apk', '.db-wal', '.db-shm'}


def variants(token: str):
    """把 token 展开成各种可能的落盘形态"""
    out = []

    t = token.strip()
    # 去掉可能被 URL 编码的尾部
    if t.endswith('%3D') or t.endswith('%3d'):
        t = urllib.parse.unquote(t)
    try:
        raw = base64.b64decode(t, validate=True)
    except Exception:
        raw = None

    out.append(('b64', t.encode()))
    out.append(('b64-urlenc', urllib.parse.quote(t, safe='').encode()))
    out.append(('b64-urlenc-lower', urllib.parse.quote(t, safe='').replace('%3D', '%3d').encode()))

    if raw:
        hx = binascii.hexlify(raw).decode()
        out.append(('raw32', raw))
        out.append(('hex-lower', hx.encode()))
        out.append(('hex-upper', hx.upper().encode()))
        # 有些库会按 8 字节分组加分隔符
        out.append(('hex-dash', '-'.join(hx[i:i + 2] for i in range(0, len(hx), 2)).encode()))
        # 前 16 / 后 16 字节单独出现（token 被拆开存的情况）
        out.append(('raw-first16', raw[:16]))
        out.append(('raw-last16', raw[16:]))

    # 去重，保持顺序
    seen = set()
    uniq = []
    for name, pat in out:
        if pat in seen:
            continue
        seen.add(pat)
        uniq.append((name, pat))
    return uniq, raw


def show_context(data: bytes, off: int, pat_len: int, width: int = 60) -> str:
    lo = max(0, off - width)
    hi = min(len(data), off + pat_len + width)
    seg = data[lo:hi]
    txt = ''.join(chr(c) if 32 <= c < 127 else '.' for c in seg)
    return f"...{txt}..."


def scan_blob(name: str, data: bytes, pats, hits: list):
    for pname, pat in pats:
        start = 0
        while True:
            i = data.find(pat, start)
            if i < 0:
                break
            hits.append((name, i, pname, show_context(data, i, len(pat))))
            start = i + 1
            if len(hits) > 400:
                return


def walk_dir(root: str, pats, hits: list, candidates: list, list_candidates: bool):
    for dp, dn, fn in os.walk(root):
        for f in fn:
            p = os.path.join(dp, f)
            ext = os.path.splitext(f)[1].lower()
            if ext in SKIP_EXT:
                continue
            try:
                sz = os.path.getsize(p)
            except OSError:
                continue
            if sz > MAX_FILE:
                continue
            if list_candidates and (ext in ('.db', '.sqlite', '.xml', '.json', '.dat', '.bin', '')
                                    or 'mmkv' in p.lower() or sz < 4096):
                candidates.append((p, sz))
            try:
                with open(p, 'rb') as fh:
                    data = fh.read()
            except OSError:
                continue
            scan_blob(p, data, pats, hits)


def walk_tar(path: str, pats, hits: list, candidates: list, list_candidates: bool):
    with tarfile.open(path, 'r:*') as tf:
        for m in tf:
            if not m.isfile():
                continue
            name = m.name
            ext = os.path.splitext(name)[1].lower()
            if ext in SKIP_EXT:
                continue
            if m.size > MAX_FILE:
                continue
            if list_candidates and (ext in ('.db', '.sqlite', '.xml', '.json', '.dat', '.bin', '')
                                    or 'mmkv' in name.lower() or m.size < 4096):
                candidates.append((name, m.size))
            try:
                fh = tf.extractfile(m)
                if fh is None:
                    continue
                data = fh.read()
            except Exception:
                continue
            scan_blob(name, data, pats, hits)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--token', required=True, help='已确认有效的 token（44 字符 base64）')
    ap.add_argument('--dir', help='已解包的 App 数据目录')
    ap.add_argument('--tar', help='adb 拉下来的 appdata.tar')
    ap.add_argument('--list-candidates', action='store_true', help='额外列出 SQLite/MMKV/小文件')
    args = ap.parse_args()

    pats, raw = variants(args.token)
    print(f"[*] token      : {args.token[:12]}...{args.token[-4:]}  (len={len(args.token)})")
    if raw:
        print(f"[*] 解码       : {binascii.hexlify(raw).decode()}")
    print(f"[*] 搜索形态   : {', '.join(n for n, _ in pats)}")
    print()

    hits, candidates = [], []

    if args.dir:
        if not os.path.isdir(args.dir):
            sys.exit(f"目录不存在: {args.dir}")
        walk_dir(args.dir, pats, hits, candidates, args.list_candidates)
    elif args.tar:
        if not os.path.isfile(args.tar):
            sys.exit(f"tar 不存在: {args.tar}")
        walk_tar(args.tar, pats, hits, candidates, args.list_candidates)
    else:
        sys.exit("必须给 --dir 或 --tar")

    if hits:
        print(f"[+] 命中 {len(hits)} 处：")
        for name, off, pname, ctx in hits:
            print(f"    {name}  @0x{off:x}  [{pname}]")
            print(f"      {ctx}")
        print()
        files = sorted({h[0] for h in hits})
        print(f"[+] 涉及 {len(files)} 个文件：")
        for f in files:
            print(f"    {f}")
    else:
        print("[!] 全盘未命中。结论：token 不落盘（或存储时又做了一层本地加密）。")
        print("    下一步：清数据冷启动对比，看首个请求是否仍带同一 token。")

    if candidates:
        print()
        print(f"[*] 候选存储文件 {len(candidates)} 个（前 40）：")
        for name, sz in candidates[:40]:
            print(f"    {sz:>9}  {name}")


if __name__ == '__main__':
    main()
