#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""token_forensics.py —— 分析 App 本地存储里的 token 形态

输入：cnav_token.py 存下来的 prefs dump（~/.cnav_prefs/*.xml），
      或任意文本/二进制文件（MMKV、SQLite 页、自定义 blob 都行）。

做什么：
  1. 把 XML 里的键值拆开，逐个判定编码（base64 / hex / URL-encode / 明文）；
  2. 对可疑长串尝试解码、解密（AES-ECB/CBC，密钥可传）；
  3. 全文件扫 44 位 base64 与 32 字节高熵块；
  4. 给出"哪个键最可能是 token 密文、下一步该怎么解"。

用法：
  python3 token_forensics.py ~/.cnav_prefs/prefs_20261211_143000.xml
  python3 token_forensics.py dump.xml --key 01234567890123450123456789012345
  python3 token_forensics.py dump.xml --json
"""

from __future__ import annotations

import argparse
import base64
import binascii
import json
import math
import os
import re
import sys
from collections import Counter
from typing import List, Optional, Tuple

DEFAULT_KEY = b"01234567890123450123456789012345"
TOKEN44 = re.compile(r"[A-Za-z0-9+/]{43}=")

# <string name="k">v</string> / <int name="k" value="1" /> / <boolean ... />
RE_STR = re.compile(r'<string\s+name="([^"]+)"[^>]*>(.*?)</string>', re.S)
RE_ATTR = re.compile(r'<(\w+)\s+name="([^"]+)"[^>]*value="([^"]*)"', re.S)


# ---------------------------------------------------------------- 基础度量

def entropy(b: bytes) -> float:
    if not b:
        return 0.0
    c = Counter(b)
    n = len(b)
    return -sum(v / n * math.log2(v / n) for v in c.values())


def printable_ratio(b: bytes) -> float:
    if not b:
        return 0.0
    ok = sum(1 for x in b if 32 <= x < 127 or x in (9, 10, 13))
    return ok / len(b)


def looks_utf8(b: bytes) -> bool:
    try:
        s = b.decode("utf-8")
        return bool(s.strip()) and all(ord(ch) >= 32 or ch in "\n\r\t" for ch in s)
    except Exception:
        return False


def b64_try(s: str) -> Tuple[Optional[bytes], str]:
    """宽容 base64 解码：补 padding、URL-safe 转换"""
    t = s.strip().replace("-", "+").replace("_", "/")
    t = re.sub(r"\s+", "", t)
    if len(t) < 8:
        return None, ""
    try:
        raw = base64.b64decode(t + "=" * (-len(t) % 4), validate=False)
        return raw, "base64"
    except Exception:
        return None, ""


def hex_try(s: str) -> Optional[bytes]:
    t = re.sub(r"\s+", "", s)
    if len(t) < 16 or len(t) % 2 or not re.fullmatch(r"[0-9a-fA-F]+", t):
        return None
    try:
        return bytes.fromhex(t)
    except Exception:
        return None


def classify(v: str) -> str:
    v = v.strip()
    if not v:
        return "空"
    if re.fullmatch(r"\d+", v):
        return "整数"
    if v in ("true", "false"):
        return "布尔"
    if TOKEN44.fullmatch(v):
        return "**44位base64(token形态)**"
    if re.fullmatch(r"[0-9a-fA-F]{32,}", v):
        return f"hex({len(v) // 2}B)"
    if re.fullmatch(r"[A-Za-z0-9+/=_-]{24,}", v):
        n = len(v.rstrip("="))
        return f"base64(≈{n * 3 // 4}B)"
    if "%" in v and re.search(r"%[0-9A-Fa-f]{2}", v):
        return "URL编码"
    return "文本"


# ---------------------------------------------------------------- 解密尝试

def aes_try(raw: bytes, key: bytes) -> List[Tuple[str, bytes]]:
    out = []
    if len(raw) < 16 or len(raw) % 16:
        return out
    try:
        from Crypto.Cipher import AES
    except Exception:
        return out
    for mode, name in ((AES.MODE_ECB, "AES-ECB"),
                       (AES.MODE_CBC, "AES-CBC(zeroIV)")):
        try:
            k = key if len(key) in (16, 24, 32) else key[:32].ljust(32, b"\0")
            c = AES.new(k, mode) if mode == AES.MODE_ECB else AES.new(k, mode, bytes(16))
            pt = c.decrypt(raw)
            if pt:
                out.append((name, pt))
        except Exception:
            pass
    return out


def pkcs7_strip(b: bytes) -> bytes:
    if b and 1 <= b[-1] <= 16 and b.endswith(bytes([b[-1]]) * b[-1]):
        return b[:-b[-1]]
    return b


def readable(b: bytes) -> bool:
    if not b:
        return False
    p = pkcs7_strip(b)
    return printable_ratio(p) > 0.85 or looks_utf8(p)


# ---------------------------------------------------------------- 分析主体

def parse_values(text: str) -> List[Tuple[str, str]]:
    rows = []
    for m in RE_STR.finditer(text):
        k, v = m.group(1), m.group(2)
        v = (v.replace("&amp;", "&").replace("&lt;", "<").replace("&gt;", ">")
              .replace("&quot;", '"').replace("&#39;", "'"))
        rows.append((k, v))
    for m in RE_ATTR.finditer(text):
        rows.append((m.group(2), m.group(3)))
    return rows


def analyze(text: str, key: bytes) -> dict:
    vals = parse_values(text)
    findings = []
    for k, v in vals:
        item = {"key": k, "len": len(v), "form": classify(v), "notes": []}
        vv = v.strip()

        # URL 解码后再看
        from urllib.parse import unquote
        dec = unquote(vv)
        if dec != vv:
            item["notes"].append("url解码后: " + classify(dec))
            vv = dec

        raw, how = None, ""
        if (item["form"] not in ("整数", "布尔", "文本", "空")
                and not item["form"].startswith("hex(")):
            raw, how = b64_try(vv)
            if raw is None:
                raw = hex_try(vv)
                how = "hex" if raw else ""

        if raw:
            item.update({"bytes": len(raw), "熵": round(entropy(raw), 2),
                         "可打印": round(printable_ratio(raw), 2),
                         "解码方式": how})
            # 解码后本身就是 token
            if len(raw) == 32:
                item["notes"].append(f"**解出 32 字节: {raw.hex()}**")
                b64t = base64.b64encode(raw).decode()
                if TOKEN44.fullmatch(b64t):
                    item["notes"].append(f"→ 直接就是 token: {b64t[:10]}...{b64t[-4:]}")
            # 解码后是文本
            if looks_utf8(raw):
                s = raw.decode("utf-8", "replace")
                if printable_ratio(raw) > 0.9:
                    item["notes"].append("解码为文本: " + s[:60].replace("\n", " "))
            # 解密尝试
            for name, pt in aes_try(raw, key):
                if readable(pt):
                    s = pkcs7_strip(pt)
                    txt = s.decode("utf-8", "replace")
                    item["notes"].append(f"**{name} 解密成功**: {txt[:80]}")
                    if TOKEN44.search(txt):
                        item["notes"].append("→ 内含 44 位 token")
                    break
        findings.append(item)

    # 全文扫 44 位
    loose = []
    for m in TOKEN44.finditer(text):
        loose.append(m.group())

    # 全文扫 32 字节高熵块（base64 形式）
    blobs = []
    for m in re.finditer(r"[A-Za-z0-9+/]{40,}={0,2}", text):
        raw, _ = b64_try(m.group())
        if raw and 24 <= len(raw) <= 64 and entropy(raw) > 4.5:
            blobs.append({"b64": m.group()[:24] + "...", "bytes": len(raw),
                          "熵": round(entropy(raw), 2)})

    return {"values": findings, "tokens_in_text": loose, "high_entropy_blobs": blobs[:10]}


# ---------------------------------------------------------------- 输出

def render(rep: dict) -> None:
    vs = rep["values"]
    print(f"解析到 {len(vs)} 个键值\n")
    if vs:
        w = max((len(x["key"]) for x in vs), default=4)
        w = min(max(w, 12), 34)
        print(f"{'键名':<{w}}  {'长度':>5}  {'形态':<24} {'解码':<8} {'说明'}")
        print("-" * (w + 8 + 24 + 10 + 40))
        for x in vs:
            note = "；".join(x["notes"])[:80]
            form = x["form"][:24]
            print(f"{x['key']:<{w}}  {x['len']:>5}  {form:<24} "
                  f"{x.get('解码方式', '-'):<8} {note}")

    if rep["tokens_in_text"]:
        print("\n=== 原文里的 44 位 base64（可能是明文 token）")
        for t in rep["tokens_in_text"][:5]:
            print("  " + t[:12] + "..." + t[-4:] + f"  (len={len(t)})")

    if rep["high_entropy_blobs"]:
        print("\n=== 高熵块（疑似密文/密钥）")
        for b in rep["high_entropy_blobs"]:
            print(f"  {b['b64']:<28} {b['bytes']:>3}B  熵={b['熵']}")

    print("\n=== 下一步")
    solved = [x for x in rep["values"]
              if any("解密成功" in n or "直接就是 token" in n for n in x["notes"])]
    if solved:
        enc = [x for x in solved if any("解密成功" in n for n in x["notes"])]
        if enc:
            print(f"  键 {enc[0]['key']} 能解出 token → 本地是「加密存储、用时解密」")
            print("  算法与接口 sign 同源（AES-ECB + 同一把 key），客户端可自行还原")
        else:
            print(f"  键 {solved[0]['key']} 里就是明文 token（仅 URL 编码/XML 转义）")
            print("  → 客户端只负责存储与注入，没有本地生成逻辑")
    elif rep["tokens_in_text"]:
        print("  原文里出现了 44 位 base64，但**不能确认它就是服务端认的 token**"
              "（32 字节随机数也是这个形态）：")
        print("    python3 test_play.py --token <该串> --whoami   # 先验一下")
        print("  若无效，说明它只是本地随机盐/缓存键，真正的 token 在别处")
    else:
        print("  没有明文也没有解开。说明不是「AES+已知key」或「base64」这两条路，")
        print("  接着做运行时观察：frida -U -f com.prc.chinaaudiovisual.app -l token_probe.js")
        print("  看 [SP:read] 的返回值——解密后的明文一定会在那一刻出现。")


def main(argv: List[str]) -> int:
    ap = argparse.ArgumentParser(description="分析 token 在本地存储里的形态")
    ap.add_argument("path", help="prefs dump / 任意文件")
    ap.add_argument("--key", default="", help="AES 密钥（ASCII 或 hex）")
    ap.add_argument("--json", action="store_true")
    a = ap.parse_args(argv)

    p = os.path.expanduser(a.path)
    if not os.path.exists(p):
        print("文件不存在:", p)
        return 1
    raw = open(p, "rb").read()
    try:
        text = raw.decode("utf-8")
    except UnicodeDecodeError:
        text = raw.decode("latin-1")

    key = DEFAULT_KEY
    if a.key:
        k = a.key
        key = bytes.fromhex(k) if re.fullmatch(r"[0-9a-fA-F]{32,64}", k) else k.encode()

    rep = analyze(text, key)
    rep["file"] = p
    rep["size"] = len(raw)

    if a.json:
        print(json.dumps(rep, ensure_ascii=False, indent=2))
        return 0

    print(f"文件 {p}  ({len(raw)} 字节)")
    print(f"密钥 {key[:8].decode('latin-1')}...（长度 {len(key)}）\n")
    render(rep)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
