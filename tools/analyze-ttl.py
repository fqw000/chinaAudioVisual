#!/usr/bin/env python3
"""
离线分析播放列表里每条地址的「鉴权形态 / 签发时刻 / 到期时刻」。
零网络请求，只解析 URL 与解密 AES sign；用于复核 docs/15 的有效期结论。

  python3 tools/analyze-ttl.py out/live.m3u8 out/vod.m3u8
  python3 tools/analyze-ttl.py /tmp/cnav-out/live.m3u8        # 也可只给一个文件

依赖：pycryptodome（与 src/cn_sign.py 相同，已装）
输出：
  · 参数形态分类（无参数 / auth_key / txSecret+txTime / k&t / ?sign= …）
  · VOD ?sign= 解密出的 {"time","ip","vodFile"} 及其时间分布
  · gehua auth_key 首字段、腾讯云 txTime（hex 到期）、其它秒级字段
  · 与文件头「生成时间 / 预计失效时间」的偏差提示

注意：本项目所有时效均指 CDN 鉴权参数，与 token / API sign 无关（见 docs/06、docs/15）。
"""
import base64
import collections
import datetime
import os
import re
import sys
from urllib.parse import parse_qs, unquote, urlparse

KEY = b'01234567890123450123456789012345'
GEHUA_TTL = 2 * 3600          # docs/06 旧口径：gehua auth_key 签发 +2h（本次实测见 docs/15 §3.3）
VOD_ASSUMED_TTL = 6 * 3600    # 说明.txt 的保守估计（docs/15 实测：sign 不校验时效）


def decipher(sign):
    try:
        from Crypto.Cipher import AES
        raw = base64.b64decode(unquote(sign) + '===')
        p = AES.new(KEY, AES.MODE_ECB).decrypt(raw)
        return p[:-p[-1]].decode('utf8', 'replace') if 0 < p[-1] <= 16 else p.decode('utf8', 'replace')
    except Exception as e:
        return 'ERR:' + str(e)


def fmt(ts):
    return datetime.datetime.fromtimestamp(ts, datetime.timezone.utc).strftime('%Y-%m-%d %H:%M:%S UTC')


def header_times(text):
    gen = exp = None
    for line in text.splitlines()[:30]:
        m = re.search(r'生成时间[:：]\s*(\d{4}-\d\d-\d\d \d\d:\d\d:\d\d)', line)
        if m:
            gen = datetime.datetime.strptime(m.group(1), '%Y-%m-%d %H:%M:%S').replace(
                tzinfo=datetime.timezone.utc).timestamp()
        m = re.search(r'预计失效时间[:：]\s*(\d{4}-\d\d-\d\d \d\d:\d\d:\d\d)', line)
        if m:
            exp = datetime.datetime.strptime(m.group(1), '%Y-%m-%d %H:%M:%S').replace(
                tzinfo=datetime.timezone.utc).timestamp()
    return gen, exp


def analyze(path):
    text = open(path, encoding='utf8').read()
    urls = [l.strip() for l in text.splitlines() if l.startswith('http')]
    gen, exp = header_times(text)
    print('=' * 78)
    print('文件:', path, ' 条数:', len(urls))
    if gen:
        print('文件头生成:', fmt(gen), ' 预计失效:', fmt(exp) if exp else '-',
              ' (生成后 %+.1f 分钟)' % ((exp - gen) / 60) if exp else '')
    print('=' * 78)

    shapes = collections.Counter()
    sign_times = collections.Counter()
    aks = []
    txt = []
    secs = []
    no_sign = 0
    for u in urls:
        q = parse_qs(urlparse(u).query)
        shapes['+'.join(sorted(q.keys())) or '(无参数)'] += 1
        if 'sign' in q and urlparse(u).netloc.endswith('vod.chinaaudiovisual.cn'):
            p = decipher(q['sign'][0])
            m = re.search(r'"time":"?(\d+)"?', p)
            if m:
                ms = int(m.group(1))
                sign_times[ms / 1000 if ms > 1e12 else ms] += 1
            else:
                no_sign += 1
        if 'auth_key' in q:
            try:
                aks.append((urlparse(u).netloc, int(q['auth_key'][0].split('-')[0])))
            except ValueError:
                pass
        if 'txTime' in q:
            try:
                txt.append((urlparse(u).netloc, int(q['txTime'][0], 16)))
            except ValueError:
                pass
        for k in ('t', 'expire', 'expires', 'ts'):
            if k in q:
                try:
                    v = float(q[k][0])
                    if 1e9 < v < 4e9:
                        secs.append((k, v))
                except ValueError:
                    pass

    print('① 参数形态')
    for k, n in shapes.most_common():
        print('   %-46s %5d' % (k, n))

    if sign_times:
        print('\n② VOD ?sign= 解密（AES-256-ECB，明文 {"time","ip","vodFile"}）')
        print('   条数 %d · 不同签发时刻 %d 种 · 解密失败 %d' % (
            sum(sign_times.values()), len(sign_times), no_sign))
        lo, hi = min(sign_times), max(sign_times)
        print('   最早 %s · 最晚 %s · 跨度 %.1f 分钟' % (fmt(lo), fmt(hi), (hi - lo) / 60))
        if gen:
            print('   相对生成时刻：最早 %+.1f / 最晚 %+.1f 分钟 → 采集阶段逐页现签' % (
                (lo - gen) / 60, (hi - gen) / 60))
        print('   ⚠ 该 time 字段经实测【不校验时效】（-365d/+365d/time=0 现签均 206），')
        print('     说明.txt 的「生成 +%dh 保守估计」只是标注，不是真实有效期。' % (VOD_ASSUMED_TTL // 3600))

    if txt:
        print('\n③ 腾讯云 CSS txTime（十六进制到期时刻）')
        for (host, ts), n in sorted(collections.Counter(txt).items(), key=lambda x: x[0][1]):
            print('   %-42s 到期 %s%s  条数 %d' % (
                host[:42], fmt(ts),
                '  相对生成 %+.1f 分钟' % ((ts - gen) / 60) if gen else '', n))
        if gen:
            issued = [ts - 3600 for _, ts in txt]
            print('   反推签发时刻 ≈ %s ~ %s（txTime = 签发 + 3600s）' % (fmt(min(issued)), fmt(max(issued))))

    if aks:
        print('\n④ auth_key 首字段（按 host 区分，语义各不相同）')
        for (host, ts), n in sorted(collections.Counter(aks).items(), key=lambda x: x[0][1]):
            is_gehua = 'gehua' in host
            print('   %-42s %s  %s%s  条数 %d' % (
                host[:42], ts, fmt(ts) if 1e9 < ts < 4e9 else '(非秒级时间戳)',
                '  [gehua口径 +2h → %s]' % fmt(ts + GEHUA_TTL) if is_gehua and 1e9 < ts < 4e9 else '', n))
        print('   ⚠ 只有 audiovisual.vsd.gehua.net.cn 适用「+2h」口径；')
        print('     第三方 CDN 的 auth_key 首字段可能是随机数/过期串，不要套用（见 docs/15 §3.4）。')

    if secs:
        print('\n⑤ 其它秒级字段')
        for (k, v), n in collections.Counter(secs).items():
            print('   %s=%d → %s  条数 %d' % (k, v, fmt(v), n))

    if exp and gen:
        print('\n⑥ 标注偏差')
        print('   文件头「预计失效」= 生成 %+.1f 分钟；' % ((exp - gen) / 60))
        if txt:
            print('   该值取所有可解析时效字段中的「最早到期者」，比多数条目早约一个采集窗口；')
        if sign_times and not txt:
            print('   该值无实际可解析字段支撑，是「生成 +6h」保守估计，非真实有效期；')
        print('   一律以实际遇 403 为准，标注只是提示。')


if __name__ == '__main__':
    files = sys.argv[1:] or ['out/live.m3u8', 'out/vod.m3u8']
    for f in files:
        if not os.path.isfile(f):
            print('跳过（不存在）:', f)
            continue
        analyze(f)
        print()
