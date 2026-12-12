#!/usr/bin/env python3
"""从探针原始响应 respBody 提取 片名->cover 原生封面映射，作为 meta 兜底图（无需 TMDB key）"""
import json, re, sys, os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))  # 项目根目录
PROBE = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(ROOT), 'cnav-probe-full.json')
OUT = sys.argv[2] if len(sys.argv) > 2 else os.path.join(ROOT, 'stremio', 'native-covers.json')

d = json.load(open(PROBE, encoding='utf-8'))
recs = d.get('records', [])
mapping = {}
cover_re = re.compile(r'"cover"\s*:\s*"(https://api\.chinaaudiovisual\.cn/storage/[^"]+)"')
title_re = re.compile(r'"title"\s*:\s*"([^"]*)"')

for r in recs:
    b = r.get('respBody') or ''
    if not isinstance(b, str) or '"cover"' not in b:
        continue
    for m in cover_re.finditer(b):
        seg = b[m.end():m.end()+900]
        tm = title_re.search(seg)
        if not tm or not tm.group(1).strip():
            continue
        title = tm.group(1).strip()
        url = m.group(1)
        dims = url.split('/')[-1].split('*')
        try:
            w = int(dims[0])
        except ValueError:
            w = 0
        if w >= 600:  # 影片/频道横图，排除 178x178 频道小图标
            mapping.setdefault(title, url)

json.dump({'source': 'chinaaudiovisual /storage cover (原生封面)',
           'extractedAt': __import__('datetime').datetime.now().isoformat(),
           'count': len(mapping), 'map': mapping},
          open(OUT, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
print(f'提取原生封面 {len(mapping)} 条 -> {OUT}')
