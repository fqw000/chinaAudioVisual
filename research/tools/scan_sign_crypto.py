#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
scan_sign_crypto.py —— 中国视听 App 脱壳后 sign/AES 密钥定位脚本

用法:
  python3 scan_sign_crypto.py <目标>            # 目标可以是: dex文件 / dex目录 / jadx反编译目录 / apk
  python3 scan_sign_crypto.py dump/ --java      # 强制按 java 源码目录扫描
  python3 scan_sign_crypto.py dump/ --dex       # 强制按 dex 二进制扫描

输出:
  1) AES/ECB、Cipher.getInstance、SecretKeySpec、sign 相关代码片段
  2) 16/24/32 字节的疑似密钥常量(含 hex/base64/ASCII)
  3) 密钥候选与 sign 相关类/方法的对应关系

依赖: 无强制依赖。有 androguard 时 dex 解析更精确(可选)。
"""
import os
import re
import sys
import base64
import binascii

# ---------- 关键词 ----------
KW_HIGH = [
    "AES/ECB", "AES/CBC", "Cipher.getInstance", "SecretKeySpec",
    "IvParameterSpec", "getSignatureFromApk", "MessageDigest",
    "doFinal", "PKCS5Padding", "PKCS7Padding",
]
KW_SIGN = [
    "sign", "Sign", "SIGN", "createSign", "getSign", "addSign",
    "signMap", "requestSign", "X-Device-ID", "deviceId",
]
NOISE = [
    "androidx/", "com/google/", "com/tencent/", "com/alibaba/",
    "com/amap/", "com/bytedance/", "okhttp3", "retrofit2",
    "com/facebook/", "org/json/",
]

# 16/24/32 字节密钥候选（ASCII 或 hex）
RE_HEX32 = re.compile(rb"\b[0-9a-fA-F]{32}\b")
RE_HEX64 = re.compile(rb"\b[0-9a-fA-F]{64}\b")
RE_B64_16 = re.compile(rb"[A-Za-z0-9+/]{22}==")   # 16字节的base64
RE_B64_24 = re.compile(rb"[A-Za-z0-9+/]{32}")     # 24字节
RE_B64_32 = re.compile(rb"[A-Za-z0-9+/]{43}=")    # 32字节
RE_ASCII_KEY = re.compile(rb"[ -~]{16}")


def is_noise(s):
    if isinstance(s, bytes):
        try:
            s = s.decode("utf-8", "ignore")
        except Exception:
            return True
    return any(n in s for n in NOISE)


def scan_java_dir(root):
    hits_high, hits_sign, key_cands = [], [], set()
    for dirpath, _, files in os.walk(root):
        for fn in files:
            if not fn.endswith(".java"):
                continue
            p = os.path.join(dirpath, fn)
            try:
                txt = open(p, encoding="utf-8", errors="ignore").read()
            except Exception:
                continue
            if is_noise(p):
                continue
            lines = txt.splitlines()
            for i, ln in enumerate(lines):
                for kw in KW_HIGH:
                    if kw in ln:
                        ctx = "\n".join(lines[max(0, i - 2): i + 3])
                        hits_high.append((p, i + 1, kw, ctx))
                        break
                else:
                    for kw in KW_SIGN:
                        if kw in ln and ("public" in ln or "private" in ln or "static" in ln
                                         or "get" in ln or "set" in ln):
                            hits_sign.append((p, i + 1, kw, ln.strip()[:160]))
                            break
            # 源码里的字符串常量做密钥候选
            for m in re.finditer(r'"([^"\\]{16}|[^"\\]{24}|[^"\\]{32})"', txt):
                v = m.group(1)
                if re.fullmatch(r"[0-9a-fA-F]{32}", v) or re.fullmatch(r"[0-9a-fA-F]{64}", v):
                    key_cands.add(("hex", v, p))
                elif re.fullmatch(r"[A-Za-z0-9+/=]{16,44}", v) and any(c.isalpha() for c in v):
                    key_cands.add(("ascii/b64", v, p))
    return hits_high, hits_sign, key_cands


def extract_dex_strings(path):
    """纯 Python 解析 dex 字符串表（不依赖 lib）"""
    data = open(path, "rb").read()
    if not data.startswith(b"dex\n"):
        return []
    import struct
    try:
        n = struct.unpack("<I", data[56:60])[0]
        off = struct.unpack("<I", data[60:64])[0]
    except Exception:
        return []
    if n <= 0 or n > 2_000_000 or off <= 0 or off >= len(data):
        return []
    out = []
    for i in range(n):
        try:
            so = struct.unpack("<I", data[off + i * 4: off + i * 4 + 4])[0]
        except Exception:
            break
        if so <= 0 or so >= len(data):
            continue
        p = so
        shift = 0
        ln = 0
        ok = True
        while True:
            if p >= len(data):
                ok = False
                break
            b = data[p]
            p += 1
            ln |= (b & 0x7F) << shift
            if not (b & 0x80):
                break
            shift += 7
            if shift > 35:
                ok = False
                break
        if not ok or ln <= 0 or ln > 4096 or p + ln > len(data):
            continue
        out.append(data[p:p + ln])
    return out


def scan_dex(path):
    strs = extract_dex_strings(path)
    hits_high, hits_sign = [], []
    key_cands = set()
    for s in strs:
        try:
            t = s.decode("utf-8")
        except Exception:
            continue
        if is_noise(t):
            continue
        for kw in KW_HIGH:
            if kw in t:
                hits_high.append((path, 0, kw, t[:200]))
        if len(t) < 120 and any(k in t for k in ("sign", "Sign", "getSignature")):
            hits_sign.append((path, 0, "sign", t[:160]))
        # 密钥候选
        if RE_HEX32.fullmatch(s) or RE_HEX64.fullmatch(s):
            key_cands.add(("hex", t, path))
        elif RE_B64_32.fullmatch(s) or RE_B64_16.fullmatch(s) or RE_B64_24.fullmatch(s):
            key_cands.add(("b64", t, path))
        elif RE_ASCII_KEY.fullmatch(s) and 16 <= len(t) <= 32:
            # 过滤明显是人话的
            if sum(c.isalpha() for c in t) < len(t) * 0.9:
                continue
            if t.islower() and " " not in t:
                key_cands.add(("ascii", t, path))
    return hits_high, hits_sign, key_cands


def gather(target):
    java_roots, dex_files = [], []
    if os.path.isdir(target):
        # 判断是 jadx 源码目录还是 dex 目录
        has_java = False
        for dp, _, fs in os.walk(target):
            if any(f.endswith(".java") for f in fs):
                has_java = True
                break
        if has_java:
            java_roots.append(target)
        else:
            for dp, _, fs in os.walk(target):
                for f in fs:
                    if f.endswith(".dex"):
                        dex_files.append(os.path.join(dp, f))
    else:
        low = target.lower()
        if low.endswith(".dex"):
            dex_files.append(target)
        elif low.endswith(".apk") or low.endswith(".zip"):
            import zipfile
            zdir = target + "_dex"
            os.makedirs(zdir, exist_ok=True)
            with zipfile.ZipFile(target) as z:
                for n in z.namelist():
                    if n.endswith(".dex"):
                        z.extract(n, zdir)
                        dex_files.append(os.path.join(zdir, n))
        elif low.endswith(".java"):
            java_roots.append(os.path.dirname(target))
    return java_roots, dex_files


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(1)
    target = sys.argv[1]
    if not os.path.exists(target):
        print("路径不存在:", target)
        sys.exit(1)

    java_roots, dex_files = gather(target)
    HIGH, SIGN, KEYS = [], [], set()

    for jr in java_roots:
        h, s, k = scan_java_dir(jr)
        HIGH += h
        SIGN += s
        KEYS |= k
    for d in dex_files:
        h, s, k = scan_dex(d)
        HIGH += h
        SIGN += s
        KEYS |= k

    print("=" * 78)
    print("扫描目标:", target)
    print("java 目录:", len(java_roots), " dex 文件:", len(dex_files))
    print("=" * 78)

    print("\n【一】加密调用点 (AES/Cipher/SecretKeySpec)  共 %d 处" % len(HIGH))
    print("-" * 78)
    seen = set()
    for p, ln, kw, ctx in HIGH[:40]:
        sig = (p, ln, kw)
        if sig in seen:
            continue
        seen.add(sig)
        name = os.path.basename(p)
        print("\n[%s:%s] 命中 %s" % (name, ln, kw))
        for line in ctx.splitlines():
            print("    " + line.strip()[:150])

    print("\n【二】sign 相关类/方法  共 %d 处" % len(SIGN))
    print("-" * 78)
    seen2 = set()
    for p, ln, kw, ctx in SIGN[:40]:
        if (p, ln) in seen2:
            continue
        seen2.add((p, ln))
        print("  %-40s %s" % (os.path.basename(p)[:40], ctx[:110]))

    print("\n【三】密钥候选常量  共 %d 个" % len(KEYS))
    print("-" * 78)
    for kind, v, p in list(KEYS)[:60]:
        print("  [%-9s] %-44s  <- %s" % (kind, v[:44], os.path.basename(p)[:36]))

    print("\n" + "=" * 78)
    print("结论提示:")
    print("  1. 优先看【一】里 AES/ECB 的 Cipher.getInstance 附近，密钥通常在上下 10 行内;")
    print("  2. 若命中 SecretKeySpec，其第一个参数就是 key 的 byte[];")
    print("  3. 若 key 是 String.getBytes() 且来自常量，回【三】对照 16/24/32 字节候选;")
    print("  4. 把命中片段发我，可直接还原明文拼接规则。")
    print("=" * 78)


if __name__ == "__main__":
    main()
