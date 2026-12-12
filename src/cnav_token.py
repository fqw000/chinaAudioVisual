#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""中国视听 token 本地管理器（零依赖）

设计目标
--------
1. 不在代码里硬编码任何 token，全部从「外部来源」读取；
2. 多个来源按优先级自动回退，并记录每个 token 的来源与时间；
3. 落盘时 0600，日志里一律脱敏；
4. 能直接读 App 在设备上的私有存储（adb + root），这是最接近
   「App 自己的 token 管理」的方式；
5. 校验通过才写入，失效自动清理。

来源优先级
----------
    --token / 环境变量 CNAV_TOKEN
    --token-file
    剪贴板（可粘整条请求 URL）
    抓包文件 .har / .chlsj / .saz / 目录 / 通配符
    adb 直读 App 私有 shared_prefs（需 root）
    本地缓存 ~/.cnav_token.json

CLI
---
    python3 cnav_token.py show                 # 看当前缓存（脱敏）
    python3 cnav_token.py inspect <token>      # 结构体检
    python3 cnav_token.py import --har x.har   # 从抓包导入并落盘
    python3 cnav_token.py import --adb         # 从设备私有存储导入
    python3 cnav_token.py clear
"""

from __future__ import annotations

import base64
import glob
import gzip
import json
import os
import re
import subprocess
import sys
import time
import zipfile
from dataclasses import asdict, dataclass, field
from typing import Iterable, List, Optional, Tuple

PKG = "com.prc.chinaaudiovisual.app"
DEFAULT_STORE = os.path.expanduser("~/.cnav_token.json")

# token 在抓包/URL/XML 里可能出现的 5 种形态:
#   token=xxx   token%3Dxxx   token\u003dxxx   token: xxx   <string name="token">xxx</string>
_PATTERNS = [
    r"token(?:=|%3D|%3d|\\u003d|\\u003D)([A-Za-z0-9%+/_\-.]{16,200})",
    r'"token"\s*:\s*"([A-Za-z0-9%+/_\-.]{16,200})"',
    r'name="[^"]*token[^"]*"[^>]*>\s*([A-Za-z0-9%+/_\-.]{16,200})\s*<',
    r'token[^A-Za-z0-9]{1,4}([A-Za-z0-9+/]{43}=)',
]
TOKEN_RE = re.compile("|".join(f"(?:{p})" for p in _PATTERNS), re.I)


# ---------------------------------------------------------------- 基础工具

def redact(tok: str, keep: int = 6) -> str:
    """日志里永不打印完整 token"""
    if not tok:
        return "(无)"
    if len(tok) <= keep * 2:
        return tok[:2] + "*" * max(0, len(tok) - 2)
    return f"{tok[:keep]}...{tok[-4:]}(len={len(tok)})"


def _unquote_all(s: str) -> str:
    """Charles 有时把 % 再编码一次，最多解三层"""
    from urllib.parse import unquote
    for _ in range(3):
        n = unquote(s)
        if n == s:
            break
        s = n
    return s


def sanitize(text: str) -> str:
    """从任意文本里抽出裸 token；抽不到就返回清理后的原文"""
    if not text:
        return ""
    text = text.strip().strip('"').strip("'")
    m = TOKEN_RE.search(text)
    if m:
        raw = next((g for g in m.groups() if g), "")
        return _clean(raw)
    # 已经是裸 token
    if re.fullmatch(r"[A-Za-z0-9+/_\-]{20,200}={0,2}", text):
        return text
    return ""


def _clean(raw: str) -> str:
    v = _unquote_all(raw)
    if v.startswith("token=") or v.startswith("token:"):
        v = v.split("=", 1)[-1] if "=" in v else v.split(":", 1)[-1]
    # 剥掉尾部粘上的其它参数
    v = re.split(r"[&\s\"'<>]", v, maxsplit=1)[0]
    return v.strip()


def token_ok(tok: str) -> bool:
    if not tok or len(tok) < 20 or len(tok) > 200:
        return False
    if not re.fullmatch(r"[A-Za-z0-9+/_\-]+={0,2}", tok):
        return False
    # 该 App 的 token: 32 字节 -> base64, 44 字符, 末位 '='
    try:
        raw = base64.b64decode(tok + "=" * (-len(tok) % 4), validate=False)
    except Exception:
        return False
    return len(raw) >= 16


def candidates(text: str) -> List[str]:
    """返回文本中所有候选 token（去重、保序）"""
    out, seen = [], set()
    for m in TOKEN_RE.finditer(text or ""):
        raw = next((g for g in m.groups() if g), "")
        v = _clean(raw)
        if token_ok(v) and v not in seen:
            seen.add(v)
            out.append(v)
    return out


def inspect(tok: str) -> dict:
    """结构体检：长度、前后半段、熵、是否可读"""
    tok = sanitize(tok) or tok
    info = {"token": redact(tok), "valid_form": token_ok(tok)}
    try:
        raw = base64.b64decode(tok + "=" * (-len(tok) % 4))
    except Exception as e:
        info["error"] = str(e)
        return info
    info["bytes"] = len(raw)
    info["hex"] = raw.hex()
    if len(raw) == 32:
        info["前半16"] = raw[:16].hex()
        info["后半16"] = raw[16:].hex()
    # 香农熵（每字节），随机数据接近 8.0
    import math
    from collections import Counter
    c = Counter(raw)
    n = len(raw)
    info["熵"] = round(-sum(v / n * math.log2(v / n) for v in c.values()), 2)
    readable = re.findall(rb"[ -~]{4,}", raw)
    info["可读片段"] = [x.decode("ascii", "replace") for x in readable]
    return info


# ---------------------------------------------------------------- 数据模型

@dataclass
class Token:
    value: str
    source: str = "unknown"
    saved_at: float = field(default_factory=time.time)
    device_id: str = ""
    app_version: str = ""
    last_ok: float = 0.0
    fails: int = 0
    note: str = ""

    @property
    def saved_at_h(self) -> str:
        return time.strftime("%Y-%m-%d %H:%M:%S", time.localtime(self.saved_at))

    @property
    def age_h(self) -> float:
        return (time.time() - self.saved_at) / 3600.0

    def as_dict(self) -> dict:
        d = asdict(self)
        d["token"] = d.pop("value")     # 与旧版 ~/.cnav_token.json 键名保持一致
        d["saved_at_h"] = self.saved_at_h
        return d


# ---------------------------------------------------------------- 存储

class TokenStore:
    """本地 token 仓库：原子写入、0600、失效计数"""

    def __init__(self, path: str = DEFAULT_STORE):
        self.path = os.path.expanduser(path)

    # -- 基本读写
    def raw(self) -> dict:
        try:
            with open(self.path, encoding="utf-8") as f:
                d = json.load(f)
            return d if isinstance(d, dict) else {}
        except Exception:
            return {}

    def load(self) -> Optional[Token]:
        d = self.raw()
        val = d.get("token") or d.get("value") or ""
        if not val:
            return None
        t = Token(
            value=val,
            source=d.get("source", "cache"),
            saved_at=float(d.get("saved_at") or 0),
            device_id=d.get("device_id", ""),
            app_version=d.get("app_version", ""),
            last_ok=float(d.get("last_ok") or 0),
            fails=int(d.get("fails") or 0),
            note=d.get("note", ""),
        )
        return t if token_ok(t.value) else None

    def save(self, tok: Token) -> bool:
        try:
            d = os.path.dirname(self.path)
            if d:
                os.makedirs(d, exist_ok=True)
            tmp = self.path + ".tmp"
            with open(tmp, "w", encoding="utf-8") as f:
                json.dump(tok.as_dict(), f, ensure_ascii=False, indent=2)
            os.chmod(tmp, 0o600)
            os.replace(tmp, self.path)       # 原子替换，避免写一半被读到
            return True
        except Exception:
            return False

    def store(self, value: str, source: str, **kw) -> Token:
        old = self.load()
        t = Token(value=value, source=source, **kw)
        if old and old.value == value:
            t.saved_at, t.last_ok, t.fails = old.saved_at, old.last_ok, old.fails
            t.source = old.source if old.source != "cache" else source
        self.save(t)
        return t

    def clear(self) -> bool:
        try:
            os.remove(self.path)
            return True
        except FileNotFoundError:
            return False
        except Exception:
            return False

    # -- 校验结果回写
    def mark_ok(self, value: str) -> None:
        t = self.load()
        if t and t.value == value:
            t.last_ok = time.time()
            t.fails = 0
            self.save(t)

    def mark_bad(self, value: str) -> None:
        t = self.load()
        if t and t.value == value:
            t.fails += 1
            self.save(t)

    # -- 来源：抓包
    @staticmethod
    def _text_from(path: str) -> str:
        raw = open(path, "rb").read()
        if path.lower().endswith(".saz"):
            chunks = []
            with zipfile.ZipFile(path) as z:
                for n in z.namelist():
                    if n.endswith("_c.txt") or n.endswith("_s.txt"):
                        chunks.append(z.read(n).decode("utf-8", "replace"))
            return "\n".join(chunks)
        try:
            return gzip.decompress(raw).decode("utf-8", "replace")
        except Exception:
            return raw.decode("utf-8", "replace")

    def from_har(self, path: str) -> Tuple[str, str]:
        """返回 (token, 说明)。path 可以是文件/目录/通配符"""
        p = os.path.expanduser(path)
        if not os.path.exists(p) and any(ch in p for ch in "*?["):
            hits = sorted(glob.glob(p), key=os.path.getmtime, reverse=True)
            p = hits[0] if hits else ""
        if os.path.isdir(p):
            files = []
            for pat in ("*.har", "*.chlsj", "*.saz"):
                files += glob.glob(os.path.join(p, pat))
            files.sort(key=os.path.getmtime, reverse=True)
            p = files[0] if files else ""
        if not p or not os.path.exists(p):
            return "", "找不到抓包文件"
        text = self._text_from(p)
        cands = candidates(text)
        if not cands:
            return "", f"{os.path.basename(p)} 里没有 token 参数"
        # 出现次数最多的优先
        from collections import Counter
        cnt = Counter()
        for m in TOKEN_RE.finditer(text):
            v = _clean(next((g for g in m.groups() if g), ""))
            if token_ok(v):
                cnt[v] += 1
        best = max(cands, key=lambda t: (cnt[t], t.endswith("=")))
        return best, f"{os.path.basename(p)}: {len(cands)} 个候选, 取出现 {cnt[best]} 次的"

    # -- 来源：设备私有存储
    @staticmethod
    def _adb_serial(adb: str, serial: str = "") -> Tuple[str, str]:
        if serial:
            return serial, ""
        try:
            out = subprocess.run([adb, "devices"], capture_output=True,
                                 text=True, timeout=10).stdout
            lines = [l.split()[0] for l in out.splitlines()[1:] if "\tdevice" in l]
            if not lines:
                return "", "没有已授权的设备 (adb devices 为空)"
            return lines[0], ""
        except Exception as e:
            return "", f"adb devices 失败: {e}"

    def _adb_run(self, adb: str, serial: str, cmd: str, timeout: int = 30):
        """跑一条 adb 命令，优先 exec-out（不分配 pty，不会因为分页/交互挂住）。"""
        last = ""
        for mode in ("exec-out", "shell"):
            try:
                r = subprocess.run([adb, "-s", serial, mode, cmd],
                                   capture_output=True, timeout=timeout)
                out = r.stdout.decode("utf-8", "replace")
                if out.strip():
                    return out, ""
                err = r.stderr.decode("utf-8", "replace").strip()
                last = err or f"{mode} 无输出"
            except subprocess.TimeoutExpired:
                last = f"{mode} 超时 {timeout}s"
            except Exception as e:
                last = f"{mode} 失败: {e}"
        return "", last

    def adb_list_prefs(self, serial: str = "", pkg: str = PKG):
        """先只列文件名。比一次性 cat 全部快得多，也不会被某个大文件拖死。"""
        adb = _which("adb")
        if not adb:
            return [], "未找到 adb"
        serial, err = self._adb_serial(adb, serial)
        if err:
            return [], err
        base = f"/data/data/{pkg}/shared_prefs"
        out, err = self._adb_run(adb, serial, f'su -c "ls {base}"', timeout=15)
        if not out.strip():
            out, err = self._adb_run(
                adb, serial, f"run-as {pkg} ls shared_prefs", timeout=15)
        if not out.strip():
            return [], err or "读不到 shared_prefs（需 root 或 debuggable 包）"
        names = [x.strip() for x in out.split() if x.strip().endswith(".xml")]
        return names, ""

    def adb_cat_prefs(self, serial: str = "", pkg: str = PKG) -> Tuple[str, str]:
        """把 shared_prefs/*.xml 带文件名标记地读出来。
        逐个文件读而不是一条 for 循环：无线 adb 上单条长命令极易超时。"""
        adb = _which("adb")
        if not adb:
            return "", "未找到 adb"
        serial, err = self._adb_serial(adb, serial)
        if err:
            return "", err
        names, err = self.adb_list_prefs(serial, pkg)
        if not names:
            return "", err or "shared_prefs 为空"
        base = f"/data/data/{pkg}/shared_prefs"
        chunks, failed = [], []
        for n in names:
            out, e = self._adb_run(adb, serial, f'su -c "cat {base}/{n}"', timeout=20)
            if out.strip():
                chunks.append(f"@@FILE:{base}/{n}\n{out}")
            else:
                failed.append(f"{n}({e})")
        if not chunks:
            return "", f"读到 {len(names)} 个文件但全失败: " + ", ".join(failed[:3])
        note = ""
        if failed:
            note = f"（{len(failed)} 个读取失败: {', '.join(failed[:2])}）"
        return "\n".join(chunks) + ("\n" + note if note else ""), ""

    def save_prefs_dump(self, text: str, tag: str = "prefs") -> str:
        """把 prefs 原文落到本地，供 token_forensics.py 分析（0600）"""
        d = os.path.join(os.path.expanduser("~"), ".cnav_prefs")
        try:
            os.makedirs(d, exist_ok=True)
            p = os.path.join(d, f"{tag}_{time.strftime('%Y%m%d_%H%M%S')}.xml")
            with open(p, "w", encoding="utf-8") as f:
                f.write(text)
            os.chmod(p, 0o600)
            return p
        except Exception:
            return ""

    def latest_dump(self) -> str:
        d = os.path.join(os.path.expanduser("~"), ".cnav_prefs")
        files = glob.glob(os.path.join(d, "*.xml"))
        return max(files, key=os.path.getmtime) if files else ""

    def from_adb(self, serial: str = "", pkg: str = PKG,
                 keep_dump: bool = True) -> Tuple[str, str]:
        """adb 直读 shared_prefs。需设备 root（或 debuggable 包 run-as）"""
        out, err = self.adb_cat_prefs(serial, pkg)
        if err:
            return "", err
        dump = self.save_prefs_dump(out) if keep_dump else ""
        cands = candidates(out)
        if cands:
            extra = f"，原文已存 {dump}" if dump else ""
            return cands[0], f"adb:shared_prefs {len(cands)} 个候选{extra}"
        # 没有明文 → 给出可执行的下一步，而不是一句"失败"
        nfile = out.count("@@FILE:")
        note = (f"shared_prefs 里没有明文 token（{nfile} 个文件 / {len(out)} 字节，"
                f"应为本地加密或转义存储）")
        if dump:
            note += f"\n        原文已存: {dump}"
            note += "\n        分析: python3 token_forensics.py " + dump
            note += "\n        全盘找: python3 test_play.py --adb-scan"
        return "", note

    # SDK 会往 SP 里塞形态与 token 完全一致的串，必须能区分，否则全是误报
    SDK_KEY_HINTS = (
        ("deviceId", "阿里 AGOO/ACCS 推送设备ID（不是接口 token）"),
        ("mps_deviceId", "阿里移动推送设备ID（不是接口 token）"),
        ("UTDID", "阿里 UTDID 设备标识（不是接口 token）"),
        ("utdid", "阿里 UTDID 设备标识（不是接口 token）"),
        ("K_", "UTDID 的加密缓存（不是接口 token）"),
        ("umeng", "友盟设备标识（不是接口 token）"),
        ("oaid", "OAID 广告标识（不是接口 token）"),
        ("imei", "设备标识（不是接口 token）"),
    )

    @classmethod
    def sdk_hint(cls, key: str) -> str:
        for k, note in cls.SDK_KEY_HINTS:
            if k.lower() in key.lower():
                return note
        return ""

    def scan_adb_all(self, serial: str = "", pkg: str = PKG):
        """全盘搜 44 位 base64，返回 [(文件, 值, 来源键, 备注)]。
        备注里会标出 SDK 设备ID，避免把 deviceId 当成接口 token。"""
        adb = _which("adb")
        if not adb:
            return [], "未找到 adb"
        serial, err = self._adb_serial(adb, serial)
        if err:
            return [], err
        dirs = " ".join(f"/data/data/{pkg}/{d}" for d in
                        ("shared_prefs", "files", "databases", "no_backup", "cache"))
        cmd = f'su -c "grep -rIlE \'[A-Za-z0-9+/]{{43}}=\' {dirs} 2>/dev/null"'
        out, err = self._adb_run(adb, serial, cmd, timeout=90)
        files = [l.strip() for l in out.splitlines() if l.strip().startswith("/")]
        if not files:
            return [], ("私有目录里没找到 44 位 base64（可能被加密成别的形态）。"
                        "下一步: 用 token_probe.js 在运行时观察 SP 读写")
        hits = []
        for f in files[:10]:
            body, _ = self._adb_run(adb, serial, f'su -c "cat {f}"', timeout=25)
            if not body:
                continue
            # 先按 XML 键值对提取，拿到"这个 44 位值挂在哪个 key 下"
            base = os.path.basename(f)
            filehint = ""
            if re.search(r'(sts|config|player|cache)', base, re.I):
                filehint = "SDK 配置文件（阿里播放器/缓存），通常不是接口 token"
            before = len(hits)
            for m in re.finditer(r'name="([^"]{1,60})"[^>]*>([^<]{20,120})<', body):
                key, val = m.group(1), m.group(2).strip()
                for c in candidates(val):
                    hits.append((f, c, key, self.sdk_hint(key) or filehint))
            if len(hits) > before:
                continue
            # 非 XML（txt/json/二进制）没有 name="" 结构，用独立串兜底。
            # 必须带前后边界，否则会把 STS 长 token 从中间截一段出来当候选。
            for m in re.finditer(r'(?<![A-Za-z0-9+/])[A-Za-z0-9+/]{43}=(?![A-Za-z0-9+/=])', body):
                hits.append((f, m.group(), "(裸串)", filehint or "文件里的独立 44 位串"))
        if not hits:
            return [], (f"命中 {len(files)} 个文件但抽不出 token: "
                        + ", ".join(os.path.basename(x) for x in files[:5]))
        return hits, ""

    def scan_adb(self, serial: str = "", pkg: str = PKG) -> Tuple[str, str]:
        """兼容旧调用：返回第一个"不像 SDK 设备ID"的候选"""
        hits, err = self.scan_adb_all(serial, pkg)
        if not hits:
            return "", err
        real = [h for h in hits if not h[3]]
        if real:
            f, c, key, _ = real[0]
            return c, f"adb:scan 命中 {os.path.basename(f)} key={key}（共 {len(real)} 处）"
        f, c, key, note = hits[0]
        return "", (f"只找到 {len(hits)} 个 44 位串，但都是 SDK 设备ID："
                    f"{key} → {note}。接口 token 不在这些文件里")

    # -- 来源：剪贴板
    @staticmethod
    def from_clipboard() -> Tuple[str, str]:
        cmds = [["pbpaste"], ["wl-paste"], ["xclip", "-selection", "clipboard", "-o"],
                ["xsel", "-b"], ["powershell", "-NoProfile", "Get-Clipboard"]]
        for c in cmds:
            if not _which(c[0]):
                continue
            try:
                out = subprocess.run(c, capture_output=True, text=True,
                                     timeout=5).stdout
            except Exception:
                continue
            v = sanitize(out)
            if v:
                return v, f"clipboard:{c[0]}"
        return "", "剪贴板里没有可识别的 token"


def _which(name: str) -> str:
    from shutil import which
    return which(name) or ""


# ---------------------------------------------------------------- 解析优先级

def resolve(token: str = "", token_file: str = "", har: str = "",
            clipboard: bool = False, adb: bool = False,
            use_cache: bool = True, store: Optional[TokenStore] = None,
            verbose: bool = True) -> Token:
    """按优先级解析 token；返回 Token(value 为空表示没找到)"""
    store = store or TokenStore()
    log = print if verbose else (lambda *a, **k: None)

    # 1. 显式传入
    if token:
        v = sanitize(token)
        if v:
            return store.store(v, "cli")
        log(f"[token] !! 显式传入的值不像 token: {token[:24]!r}")

    # 2. 环境变量
    env = os.environ.get("CNAV_TOKEN", "")
    if env:
        v = sanitize(env)
        if v:
            log(f"[token] 来自环境变量 CNAV_TOKEN: {redact(v)}")
            return store.store(v, "env")

    # 3. 文件
    if token_file:
        try:
            v = sanitize(open(token_file, encoding="utf-8").read())
            if v:
                log(f"[token] 来自文件 {token_file}: {redact(v)}")
                return store.store(v, f"file:{os.path.basename(token_file)}")
            log(f"[token] !! 文件 {token_file} 里没有 token")
        except OSError as e:
            log(f"[token] !! 读文件失败: {e}")

    # 4. 剪贴板
    if clipboard:
        v, note = store.from_clipboard()
        if v:
            log(f"[token] 来自{note}: {redact(v)}")
            return store.store(v, note)
        log(f"[token] !! {note}")

    # 5. 抓包
    if har:
        v, note = store.from_har(har)
        if v:
            log(f"[token] 来自抓包({note}): {redact(v)}")
            return store.store(v, f"har:{os.path.basename(har)}")
        log(f"[token] !! {note}")

    # 6. 设备私有存储
    if adb:
        v, note = store.from_adb()
        if v:
            log(f"[token] 来自设备({note}): {redact(v)}")
            return store.store(v, "adb")
        log(f"[token] !! {note}")

    # 7. 缓存
    if use_cache:
        t = store.load()
        if t:
            log(f"[token] 复用缓存 {t.saved_at_h} ({t.source}): {redact(t.value)}"
                f"，已存 {t.age_h:.1f} 小时")
            return t

    return Token(value="")


# ---------------------------------------------------------------- CLI

def _main(argv: List[str]) -> int:
    import argparse
    ap = argparse.ArgumentParser(description="中国视听 token 本地管理")
    sub = ap.add_subparsers(dest="cmd")

    p_show = sub.add_parser("show", help="查看缓存（脱敏）")
    p_show.add_argument("--full", action="store_true", help="显示完整 token（慎用）")

    p_in = sub.add_parser("inspect", help="结构体检")
    p_in.add_argument("token", nargs="?", default="")

    p_imp = sub.add_parser("import", help="导入并落盘")
    p_imp.add_argument("--token", default="")
    p_imp.add_argument("--file", default="")
    p_imp.add_argument("--har", default="")
    p_imp.add_argument("--clipboard", action="store_true")
    p_imp.add_argument("--adb", action="store_true")

    sub.add_parser("clear", help="清空缓存")

    a = ap.parse_args(argv)
    store = TokenStore()

    if a.cmd == "show":
        t = store.load()
        if not t:
            print(f"无缓存 ({store.path})")
            return 1
        print(json.dumps({**t.as_dict(), "token": t.value if a.full else redact(t.value)},
                         ensure_ascii=False, indent=2))
        return 0

    if a.cmd == "inspect":
        tok = sanitize(a.token) or a.token
        if not tok:
            t = store.load()
            tok = t.value if t else ""
        if not tok:
            print("没有可体检的 token")
            return 1
        info = inspect(tok)
        for k, v in info.items():
            print(f"{k:<8} {v}")
        if info.get("bytes") == 32:
            print("\n32 字节 = 2 个 AES 块。实测该服务端："
                  "改前 16 字节 -> 400 请重新登录；改后 16 字节 -> 500")
        return 0

    if a.cmd == "import":
        t = resolve(a.token, a.file, a.har, a.clipboard, a.adb,
                    use_cache=False, store=store)
        if not t.value:
            print("未导入: 没找到 token")
            return 1
        print(f"已写入 {store.path}: {redact(t.value)}")
        return 0

    if a.cmd == "clear":
        print("已清除" if store.clear() else "无缓存")
        return 0

    ap.print_help()
    return 0


if __name__ == "__main__":
    sys.exit(_main(sys.argv[1:]))
