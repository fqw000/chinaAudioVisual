#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
unpack_app.py —— 中国视听 App 一键脱壳（宿主侧驱动）

两条路线，都不需要你在手机上点任何东西：

  A. mem   （默认，推荐）纯 adb + root，读 /proc/<pid>/mem 抓内存里的 dex
      —— 不注入 frida，不触发任何反调试，App 卡不卡开屏都无所谓
  B. frida （兜底）attach 到已运行的进程，用 dex_dump_v3.js 扫内存
      —— 需要 frida-server 在跑，且宿主 frida 版本与设备一致

用法:
    python3 unpack_app.py                 # 自动：先 mem，失败再 frida
    python3 unpack_app.py --mode mem
    python3 unpack_app.py --mode frida
    python3 unpack_app.py --pid 12345
    python3 unpack_app.py --carve-only ./cnav_mem     # 只对已拉回的原始块做 carve
    python3 unpack_app.py --report-only ./cnav_dex    # 只分析已有 dex

产出:
    cnav_mem/   原始内存块（可删）
    cnav_dex/   carve 出来的 dex（按 classes 数排序）
    cnav_report.txt  每个 dex 的构成 + token 关键词命中
"""
import argparse
import hashlib
import os
import re
import shutil
import struct
import subprocess
import sys
import time

ADB = os.environ.get("ADB", "adb")
DEFAULT_PKG = "com.prc.chinaaudiovisual.app"
MAX_DEX = 200 * 1024 * 1024

TOKEN_KW = [
    b"token", b"Token", b"TOKEN", b"getToken", b"setToken", b"tokenManager",
    b"guest", b"visitor", b"tourist", b"/user/login", b"/user/register",
    b"/user/checkToken", b"0123456789012345", b"deviceToken", b"accessToken",
]


# ------------------------------------------------------------------ 基础
def run(args, timeout=120, binary=False):
    p = subprocess.run(args, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=timeout)
    out = p.stdout if binary else p.stdout.decode("utf-8", "replace")
    return p.returncode, out


def adb(*args, timeout=120, binary=False):
    return run([ADB, *args], timeout=timeout, binary=binary)


def sh(cmd, timeout=120, binary=False):
    """在设备上执行一条 shell 命令（整条作为单个参数传给 adb shell）"""
    return adb("shell", cmd, timeout=timeout, binary=binary)


def need_ok(rc, out, what):
    if rc != 0:
        print(f"[!] {what} 失败 (rc={rc})\n{out.strip()[:500]}")
        return False
    return True


# ------------------------------------------------------------------ 设备
def check_device():
    rc, out = adb("get-state", timeout=20)
    if rc != 0 or "device" not in out:
        print("[!] 没有找到设备，先确认 adb devices 能看到手机")
        return False
    rc, out = sh('su -c "id"', timeout=20)
    if "uid=0" not in out:
        print("[!] 没有 root。mem 路线需要 su，请先在手机上授权")
        print("    输出:", out.strip()[:200])
        return False
    print("[+] root 可用")
    return True


def find_pid(pkg):
    rc, out = sh(f"pidof {pkg}", timeout=20)
    pid = out.strip().split()[0] if out.strip() else ""
    if not pid.isdigit():
        rc, out = sh(f"ps | grep {pkg}", timeout=20)
        for line in out.splitlines():
            parts = line.split()
            if len(parts) > 1 and pkg in line and parts[-1] == pkg:
                pid = parts[1]
                break
    if not pid.isdigit():
        print(f"[!] 进程没在跑。先执行: adb shell am start -n {pkg}/.activity.WelcomeActivity")
        return None
    return int(pid)


def start_app(pkg):
    sh(f"monkey -p {pkg} -c android.intent.category.LAUNCHER 1", timeout=30)
    for _ in range(20):
        pid = find_pid(pkg)
        if pid:
            return pid
        time.sleep(1)
    return None


# ------------------------------------------------------------------ mem 路线
def parse_maps(text):
    regions = []
    for line in text.splitlines():
        m = re.match(r"^([0-9a-f]+)-([0-9a-f]+)\s+(\S{4})\s+([0-9a-f]+)\s+\S+\s+\d+\s*(.*)$", line)
        if not m:
            continue
        start, end, perms, _off, path = m.groups()
        start, end = int(start, 16), int(end, 16)
        regions.append({"start": start, "end": end, "size": end - start,
                        "perms": perms, "path": path.strip()})
    return regions


SYSTEM_PREFIX = ("/system/", "/vendor/", "/apex/", "/product/", "/data/dalvik-cache/")


def pick_regions(regions, cap=700 * 1024 * 1024):
    out, seen = [], set()
    total = 0
    for r in regions:
        if "r" not in r["perms"][0]:
            continue
        if r["size"] < 0x1000:
            continue
        p = r["path"]
        if p.startswith("/dev/") or p in ("[vvar]", "[vsyscall]", "[vectors]"):
            continue
        if p.startswith(SYSTEM_PREFIX) or p.endswith("boot.oat"):
            continue
        # 大块只在名字像 dex 容器时才抓，避免拉几百 MB 垃圾
        if r["size"] > 192 * 1024 * 1024:
            if not re.search(r"dex|jiagu|dalvik|\.apk|\.oat|\.vdex", p):
                continue
        if total + r["size"] > cap:
            continue
        key = (r["start"], r["size"])
        if key in seen:
            continue
        seen.add(key)
        total += r["size"]
        out.append(r)
    return out


def mem_dump(pid, rawdir):
    rc, out = sh(f'su -c "cat /proc/{pid}/maps"', timeout=40)
    if not need_ok(rc, out, "读 /proc/%d/maps" % pid):
        return False
    regions = pick_regions(parse_maps(out))
    total = sum(r["size"] for r in regions)
    print(f"[+] 候选映射 {len(regions)} 个，合计 {total/1024/1024:.0f} MB")

    remote = "/data/local/tmp/cnavmem"
    sh(f"rm -rf {remote}; mkdir -p {remote}", timeout=30)

    lines = ["#!/system/bin/sh", f"P={pid}", f"D={remote}", "i=0"]
    for r in regions:
        skip = r["start"] // 4096
        count = r["size"] // 4096
        lines.append(f'dd if=/proc/$P/mem of=$D/r$i.bin bs=4096 skip={skip} count={count} 2>/dev/null')
        lines.append("i=$((i+1))")
    lines.append('echo DUMP_DONE')
    script = "\n".join(lines) + "\n"

    local_script = os.path.join(rawdir, "_dump.sh")
    os.makedirs(rawdir, exist_ok=True)
    open(local_script, "w").write(script)

    rc, out = adb("push", local_script, f"{remote}/dump.sh", timeout=60)
    if not need_ok(rc, out, "push dump.sh"):
        return False

    print("[*] 开始读内存（可能 30~120 秒，手机上不会有任何反应，正常）")
    t0 = time.time()
    rc, out = sh(f'su -c "sh {remote}/dump.sh"', timeout=900)
    print(f"[*] 读取结束，用时 {time.time()-t0:.0f}s")

    rc, out = sh(f"ls -l {remote} | head -5; du -sh {remote}", timeout=30)
    print(out.strip())

    rc, out = sh(f'su -c "chmod -R 755 {remote}"', timeout=30)
    print("[*] 拉回本地 ...")
    rc, out = adb("pull", remote, rawdir, timeout=900)
    print(out.strip()[-300:])
    return rc == 0


# ------------------------------------------------------------------ frida 路线
def frida_dump(pkg, rawdir):
    try:
        import frida
    except ImportError:
        print("[!] 没装 frida: pip3 install \"frida==15.2.2\"")
        return False

    js_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "dex_dump_v3.js")
    if not os.path.exists(js_path):
        print("[!] 找不到 dex_dump_v3.js")
        return False
    src = open(js_path, "r", encoding="utf-8").read()

    dev = frida.get_usb_device(timeout=5)
    pid = find_pid(pkg)
    if not pid:
        return False
    print(f"[+] attach pid={pid}")
    session = dev.attach(pid)
    script = session.create_script(src)

    done = {"ok": False, "n": 0}

    def on_msg(msg, data):
        if msg.get("type") == "send":
            p = msg.get("payload", {})
            if p.get("t") == "log":
                print("    " + str(p.get("m")))
            elif p.get("t") == "done":
                done["ok"] = True
                done["n"] = p.get("n", 0)
        elif msg.get("type") == "error":
            print("[!] 脚本错误:", msg.get("description"))

    script.on("message", on_msg)
    script.load()

    t0 = time.time()
    while not done["ok"] and time.time() - t0 < 300:
        time.sleep(1)
    print(f"[*] frida 扫描结束，命中 {done['n']} 个 dex")

    remote = f"/data/data/{pkg}/files/cnavdex"
    os.makedirs(rawdir, exist_ok=True)
    rc, out = sh(f'su -c "chmod -R 755 {remote}"', timeout=30)
    rc, out = adb("pull", remote, rawdir, timeout=300)
    print(out.strip()[-300:])
    try:
        session.detach()
    except Exception:
        pass
    return rc == 0


# ------------------------------------------------------------------ carve
def carve(rawdir, dexdir):
    os.makedirs(dexdir, exist_ok=True)
    blobs = []
    for root, _dirs, files in os.walk(rawdir):
        for f in files:
            if f.endswith((".bin", ".dex", ".mem")):
                blobs.append(os.path.join(root, f))
    blobs.sort()
    print(f"[*] carve: {len(blobs)} 个原始文件")

    seen, saved = set(), []
    for b in blobs:
        try:
            data = open(b, "rb").read()
        except OSError:
            continue
        for m in re.finditer(rb"dex\n03[0-9]\x00", data):
            off = m.start()
            if off + 0x70 > len(data):
                continue
            try:
                fs, = struct.unpack_from("<I", data, off + 0x20)
                hs, = struct.unpack_from("<I", data, off + 0x24)
                et, = struct.unpack_from("<I", data, off + 0x28)
                mapoff, = struct.unpack_from("<I", data, off + 0x34)
                cls, = struct.unpack_from("<I", data, off + 0x60)
            except struct.error:
                continue
            if hs != 0x70 or et != 0x12345678:
                continue
            if not (0x70 <= fs <= MAX_DEX) or mapoff == 0 or mapoff >= fs or cls == 0:
                continue
            if off + fs > len(data):
                continue
            blob = data[off:off + fs]
            sha = hashlib.sha1(blob).hexdigest()
            if sha in seen:
                continue
            seen.add(sha)
            name = f"dex_{cls:05d}_{fs}_{sha[:10]}.dex"
            path = os.path.join(dexdir, name)
            with open(path, "wb") as fp:
                fp.write(blob)
            saved.append((cls, fs, path, os.path.basename(b), off))
    saved.sort(reverse=True)
    print(f"[+] carve 出 {len(saved)} 个不重复 dex")
    for cls, fs, path, src, off in saved:
        print(f"    classes={cls:5d}  {fs/1024/1024:6.1f}MB  {os.path.basename(path)}  <- {src}@{off:#x}")
    return saved


# ------------------------------------------------------------------ 报告
def report(dexdir, out_txt=None):
    lines = []
    files = [f for f in os.listdir(dexdir) if f.endswith(".dex")]
    if not files:
        print("[!] 目录里没有 dex")
        return []
    rows = []
    for f in files:
        p = os.path.join(dexdir, f)
        d = open(p, "rb").read()
        n_str, = struct.unpack_from("<I", d, 0x38)
        n_cls, = struct.unpack_from("<I", d, 0x60)
        biz = d.count(b"Lcom/zhongguoshiting")
        base = d.count(b"Lcom/base/")
        rows.append({"file": f, "size": len(d), "strs": n_str, "classes": n_cls,
                     "biz": biz, "base": base, "path": p, "data": d})
    rows.sort(key=lambda r: (r["biz"] + r["base"], r["classes"]), reverse=True)

    lines.append("文件                                 classes  strings  业务类  com/base")
    lines.append("=" * 88)
    for r in rows:
        lines.append(f"{r['file']:<36} {r['classes']:7d} {r['strs']:8d} {r['biz']:7d} {r['base']:8d}")
    print("\n".join(lines))

    # 业务 dex 至少有几百个 com/zhongguoshiting 或 com/base 类；库 dex 只有 1~2 个
    hit_any = [r for r in rows if r["biz"] >= 20 or r["base"] >= 20]
    if not hit_any:
        print("\n[!] 没有业务 dex（com/zhongguoshiting 或 com/base）——脱壳没抓全")
        return rows

    print(f"\n[+] 命中业务 dex {len(hit_any)} 个，提取 token 关键词 ...")
    out = []
    for r in hit_any:
        d = r["data"]
        out.append(f"\n### {r['file']}   classes={r['classes']}  业务类={r['biz']}  com/base={r['base']}")
        for kw in TOKEN_KW:
            cnt = d.count(kw)
            if cnt:
                out.append(f"  {kw.decode('latin1'):<20} x{cnt}")
    txt = "\n".join(lines) + "\n" + "\n".join(out)
    target = out_txt or os.path.join(dexdir, "cnav_report.txt")
    open(target, "w", encoding="utf-8").write(txt + "\n")
    print("\n".join(out))
    print(f"\n[+] 报告: {target}")
    return rows


# ------------------------------------------------------------------ main
def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--pkg", default=DEFAULT_PKG)
    ap.add_argument("--pid", type=int)
    ap.add_argument("--mode", choices=["auto", "mem", "frida"], default="auto")
    ap.add_argument("--out", default="./cnav_dump")
    ap.add_argument("--carve-only")
    ap.add_argument("--report-only")
    args = ap.parse_args()

    rawdir = os.path.join(args.out, "cnav_mem")
    dexdir = os.path.join(args.out, "cnav_dex")

    if args.report_only:
        report(args.report_only)
        return
    if args.carve_only:
        carve(args.carve_only, dexdir)
        report(dexdir)
        return

    if not check_device():
        sys.exit(2)

    pid = args.pid or find_pid(args.pkg)
    if not pid:
        print("[*] 尝试启动 App ...")
        pid = start_app(args.pkg)
    if not pid:
        sys.exit(3)
    print(f"[+] pid={pid}")

    ok = False
    if args.mode in ("auto", "mem"):
        ok = mem_dump(pid, rawdir)
    if not ok and args.mode in ("auto", "frida"):
        print("[*] mem 路线不可用，转 frida")
        ok = frida_dump(args.pkg, rawdir)

    if not ok:
        print("[!] 两条路线都没拿到数据")
        sys.exit(4)

    total_bytes = 0
    for root, _d, files in os.walk(rawdir):
        for f in files:
            if f.endswith(".bin"):
                total_bytes += os.path.getsize(os.path.join(root, f))
    print(f"[*] 原始数据合计 {total_bytes/1024/1024:.0f} MB")
    if total_bytes < 5 * 1024 * 1024:
        print("[!] 拉回来的数据太少，多半是 SELinux 拦了 /proc/pid/mem 读取，请改用 --mode frida")

    rows = carve(rawdir, dexdir)
    if rows:
        report(dexdir)
    print("\n完成。把 cnav_dex 目录（或报告里标出业务类的那些 dex）发我，我继续定位 token 生成逻辑。")


if __name__ == "__main__":
    main()
