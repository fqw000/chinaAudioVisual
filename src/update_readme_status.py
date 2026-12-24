#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""从 out/ 播放列表文件头解析状态，更新 README.md 的 STATUS 区块。

由 .github/workflows/update-playlists.yml 在每次 --export 后调用；也可本地手动运行：
    python3 src/update_readme_status.py

只替换 README 中 <!-- STATUS:START ... --> 与 <!-- STATUS:END --> 之间的内容，
不改动 README 其他部分。区块标记务必保留。
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "out")
README = os.path.join(ROOT, "README.md")

START = "<!-- STATUS:START"
END = "<!-- STATUS:END -->"


def parse_head(path):
    """从 m3u8 文件头解析：条数 / 生成时间 / 预计失效时间。"""
    info = {"count": None, "generated": "", "expiry": ""}
    if not os.path.exists(path):
        return info
    with open(path, encoding="utf-8") as f:
        head = []
        for line in f:
            if line.startswith("#EXTINF") or line.startswith("http"):
                break
            head.append(line.rstrip("\n"))
    text = "\n".join(head)
    m = re.search(r"·\s*(\d+)\s*条", text)
    if m:
        info["count"] = int(m.group(1))
    m = re.search(r"生成时间:\s*([0-9\-: ]+)", text)
    if m:
        info["generated"] = m.group(1).strip()
    m = re.search(r"预计失效时间:\s*([0-9\-: ]+)", text)
    if m:
        info["expiry"] = m.group(1).strip()
    return info


def build_block(live, vod):
    def cell(info, label, unit="条"):
        n = info["count"]
        count = f"{n} {unit}" if n is not None else "—"
        gen = info["generated"] or "—"
        exp = info["expiry"] or "—"
        return f"| `{label}` | {count} | {gen} | {exp} | ⏳ 见文件头时效，过期重导 |"

    return "\n".join([
        "<!-- STATUS:START — 由 .github/workflows/update-playlists.yml 每次导出后自动更新，请勿手动改本区块 -->",
        "### 📊 当前产物状态（自动生成）",
        "",
        "| 文件 | 条目数 | 更新时间 | 预计失效 | 可用状态 |",
        "| --- | --- | --- | --- | --- |",
        cell(live, "out/live.m3u8", "条直播"),
        cell(vod, "out/vod.m3u8", "条（含分组）"),
        "",
        "> 直播最短有效期为腾讯云 CSS 约 1 小时（`txTime`，签发 +1h）、gehua 约 2 小时；文件头的 6 小时只是保守标注。"
        " 上表由 workflow 更新：**每小时 11/41 分两次错峰跑轻量认证刷新**（`--auth-refresh`，只换 URL 的 `auth_key`，几分钟），"
        "**每周日 03:23 UTC 跑一次全量 `--export` 重采**；分类实测见 [docs/15](docs/15-播放地址真实有效期与刷新机制.md)。"
        " ⚠️ **2026-12-24 起**：点播 CDN 强制 `auth_key`（`x-tengine-error: no url arg auth_key`），裸 `?sign=` 一律 403；"
        "B.9 `/storage/video/<vid>.mp4` 现取 302 换服务端现签 `auth_key`（TTL 4h）已内建在 `--export` 与 `--auth-refresh` 两条路径，"
        "高频刷新无需额外步骤；`--no-refresh-vod` 才回退到过滤模式。"
        " 判定用 `tools/diagnose-vod-auth.py`，独立批量工具 `tools/refresh-vod-auth.py`；"
        "详见 [docs/16](docs/16-点播403根因与CDN鉴权变更.md)、[docs/18](docs/18-点播auth_key现取302修复路径.md)、"
        "[docs/19](docs/19-刷新分层与轻量认证刷新.md)。",
        "<!-- STATUS:END -->",
    ])


def main():
    if not os.path.exists(README):
        print("README.md 不存在", file=sys.stderr)
        return 1
    with open(README, encoding="utf-8") as f:
        content = f.read()
    i = content.find(START)
    j = content.find(END)
    if i < 0 or j < 0 or j < i:
        print("README 中未找到 STATUS 区块标记，跳过更新", file=sys.stderr)
        return 2
    j += len(END)
    live = parse_head(os.path.join(OUT, "live.m3u8"))
    vod = parse_head(os.path.join(OUT, "vod.m3u8"))
    new_block = build_block(live, vod)
    new_content = content[:i] + new_block + content[j:]
    if new_content == content:
        print("状态无变化，README 未修改")
        return 0
    with open(README, "w", encoding="utf-8") as f:
        f.write(new_content)
    print(f"README 状态已更新：live={live['count']} vod={vod['count']} 生成={live['generated']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
