#!/usr/bin/env node
/**
 * build-catalog.js — 从 out/ 产物构建 Stremio 目录 catalog.json
 *
 * 用法：
 *   node stremio/build-catalog.js                       # 只用 out/*.m3u8（离线，直播无 code）
 *   node stremio/build-catalog.js --token <t> --fetch-codes
 *                                                       # 另调 API 拉频道 code（直播可现取新地址）
 *   node stremio/build-catalog.js --probe out.json       # 从探针 JSON 里抽 code（等价）
 *
 * catalog.json 结构：
 * {
 *   generatedAt, counts,
 *   live:  [{ id, name, code, group, fallbackUrl }],   // code 存在 → 可现取；否则只用 fallbackUrl
 *   vod:   [{ id, name, type:'movie'|'series', group, baseUrl }]  // baseUrl 无 sign → addon 现签
 * }
 *
 * 直播 code 为什么重要：out/live.m3u8 里存的是「带 auth_key 的 CDN 直链」，会过期；
 * 有 code 后 addon 能在用户点播时现调 /storage/geHuaLive?code=X 拿新 auth_key。
 */
'use strict';
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const core = require('./lib/cnav-core.js');

const ROOT = path.resolve(__dirname, '..');
const OUT = path.join(ROOT, 'out');
const TARGET = path.join(__dirname, 'catalog.json');

function arg(name, def = '') {
  const i = process.argv.indexOf(name);
  return i >= 0 && process.argv[i + 1] && !process.argv[i + 1].startsWith('--') ? process.argv[i + 1] : def;
}
const has = (f) => process.argv.includes(f);
const hid = (s) => crypto.createHash('sha1').update(String(s)).digest('hex').slice(0, 12);

/** 解析 m3u8：#EXTGRP: / #EXTINF:-1,标题 / URL 三元组 */
function parseM3u8(file) {
  const txt = fs.existsSync(file) ? fs.readFileSync(file, 'utf8') : '';
  const out = [];
  let group = '', title = '';
  for (const raw of txt.split(/\r?\n/)) {
    const line = raw.trim();
    if (line.startsWith('#EXTGRP:')) { group = line.slice(8).trim(); continue; }
    if (line.startsWith('#EXTINF:')) { title = line.replace(/^#EXTINF:[^,]*,/, '').trim(); continue; }
    if (/^https?:\/\//i.test(line)) { out.push({ title, group, url: line }); title = ''; }
  }
  return out;
}

async function fetchCodes(token) {
  // 复用探针同款接口：栏目树(type=1 电视台) → 子栏目 → 分页取频道 → mediaAsset.url 里的 code=
  const codemap = new Map();
  const treeR = await core.apiCall(token, '/column/getAllList', { pid: 0, section: 1 });
  const tvCols = (treeR.json?.data || []).filter((c) => c.type === 1);
  const kids = [];
  for (const c of tvCols) {
    for (const sec of [1, 2, 3]) {
      const r = await core.apiCall(token, '/column/getAllList', { pid: c.id, section: sec });
      (r.json?.data || []).forEach((k) => kids.push({ ...k, parent: c.title }));
    }
  }
  const seen = new Set();
  for (const k of kids) {
    if (seen.has(k.id)) continue;
    seen.add(k.id);
    let cursor = 0, page = 0;
    for (;;) {
      const r = await core.apiCall(token, '/column/getColumnAllPager',
        { columnId: k.id, cursor, size: 18 });
      const data = r.json?.data || [];
      for (const it of data) {
        const m = it.mediaAsset || {};
        const code = String(m.url || '').match(/[?&]code=([^&?]+)/)?.[1];
        const name = m.title || it.title || '';
        if (code && name) codemap.set(name.trim(), { code, group: k.parent || k.title || '' });
      }
      page++;
      const next = r.json?.nextCursor;
      if (!next || String(next) === '0' || String(next) === String(cursor) || !data.length || page >= 60) break;
      cursor = next;
    }
  }
  return codemap;
}

function codesFromProbe(file) {
  const codemap = new Map();
  if (!fs.existsSync(file)) return codemap;
  const j = JSON.parse(fs.readFileSync(file, 'utf8'));
  for (const rec of (j.records || [])) {
    const note = String(rec.note || '');
    const code = note.match(/code=(\d+)/)?.[1];
    if (code && rec.title) codemap.set(String(rec.title).trim(), { code, group: rec.board || '' });
    for (const a of (rec.addrs || [])) {
      const n = String(Array.isArray(a.note) ? a.note[0] : (a.note || ''));
      const c = n.match(/code=(\d+)/)?.[1];
      if (c && a.label) codemap.set(String(a.label).replace(/…$/, '').trim(), { code: c, group: rec.purpose || '' });
    }
  }
  return codemap;
}

async function main() {
  const liveRaw = parseM3u8(path.join(OUT, 'live.m3u8'));
  const vodRaw = parseM3u8(path.join(OUT, 'vod.m3u8'));
  if (!liveRaw.length && !vodRaw.length) {
    console.error('out/ 下没有 live.m3u8 / vod.m3u8，请先跑 node src/cnav-probe.js --export out');
    process.exit(1);
  }

  let codemap = new Map();
  const probeFile = arg('--probe');
  const token = arg('--token', process.env.CNAV_TOKEN || '');
  if (probeFile) codemap = codesFromProbe(probeFile);
  else if (has('--fetch-codes')) {
    if (!token) {
      console.error('--fetch-codes 需要 --token <t> 或环境变量 CNAV_TOKEN');
      process.exit(1);
    }
    console.error('正在从 API 拉取频道 code（用于直播现取）…');
    codemap = await fetchCodes(token);
  }

  // ── 直播 ──
  const live = liveRaw.map((x) => {
    const cleanTitle = x.title.split('·').pop().trim() || x.title;
    const hit = codemap.get(cleanTitle) || codemap.get(x.title);
    return {
      id: 'live:' + hid(x.url.split('?')[0]),
      name: cleanTitle,
      group: x.group || '直播',
      code: hit ? hit.code : '',
      fallbackUrl: x.url,       // 带 auth_key 的旧直链，code 现取失败时的降级
    };
  });

  // ── 影视 ──（baseUrl 去掉 ?sign=，addon 现签）
  const vod = vodRaw.map((x) => {
    const baseUrl = x.url.split('?')[0];
    const g = String(x.group || '');
    const type = g.startsWith('电视剧') ? 'series' : 'movie';
    return {
      id: 'vod:' + hid(baseUrl),
      name: x.title || hid(baseUrl),
      type,
      group: g.replace(/^(电视剧|电影|栏目)\//, '') || (type === 'series' ? '电视剧' : '电影'),
      baseUrl,
    };
  });

  const catalog = {
    generatedAt: new Date().toISOString(),
    source: 'out/*.m3u8' + (codemap.size ? ' + codes' : ''),
    counts: {
      live: live.length,
      liveWithCode: live.filter((x) => x.code).length,
      vod: vod.length,
      movie: vod.filter((x) => x.type === 'movie').length,
      series: vod.filter((x) => x.type === 'series').length,
    },
    live, vod,
  };
  fs.writeFileSync(TARGET, JSON.stringify(catalog, null, 2));
  console.log(`catalog.json 已生成：直播 ${catalog.counts.live}（有 code ${catalog.counts.liveWithCode}）` +
    ` · 影视 ${catalog.counts.vod}（电影 ${catalog.counts.movie} / 电视剧 ${catalog.counts.series}）`);
  console.log('→ ' + TARGET);
  if (!catalog.counts.liveWithCode) {
    console.warn('提示：直播条目无 code，/stream 将回退到带 auth_key 的旧直链（会过期）。');
    console.warn('     用 --token <t> --fetch-codes 或 --probe out.json 补齐 code 后可无限现取。');
  }
}
main().catch((e) => { console.error(e); process.exit(1); });
