#!/usr/bin/env node
/**
 * build-catalog.js v2 — 从 out/*.m3u8 构建「分层」Stremio 目录 catalog.json
 *
 * 设计（见 docs/08）：
 *   · 侧边栏只有 9 个固定 catalog（栏目），不随影片数膨胀——这是 Stremio 的硬约束；
 *   · 每个「列表 / 剧名 / 板块」是一个 series meta，其成员是 videos(episodes)；
 *   · 电视剧列表 → 多集 series；单集列表 → N 个各 1 集的影片；电影 → 1 集 series。
 *
 * 用法：
 *   node stremio/build-catalog.js                          # 只用 out/*.m3u8（离线）
 *   node stremio/build-catalog.js --probe /workspace/cnav-probe-full.json
 *                                                          # 附：从探针 JSON 补 dur/size/eps
 *   node stremio/build-catalog.js --token <t> --fetch-codes
 *                                                          # 附：调 API 拉直播频道 code（可现取）
 *
 * 输出 catalog.json：
 *   { version:2, generatedAt, counts, catalogs:[{id,name,type,genres}], items:[seriesMeta...] }
 *   seriesMeta = { id, type:'series', catalog, genre, name, description, videos:[
 *       { id, title, season, episode, baseUrl|code|fallbackUrl, dur, size } ] }
 *   · baseUrl 无 sign → addon 现签；· code 存在 → addon 现取直播新地址。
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
const hid = (s, n = 12) => crypto.createHash('sha1').update(String(s)).digest('hex').slice(0, n);

// ── 栏目目录（固定 9 个 catalog，匹配用户要求的栏目划分）──
const COLUMNS = [
  { id: 'cnav.live', name: '电视直播', match: (g) => g === '__LIVE__' },
  { id: 'cnav.cartoon', name: '动画片', match: (g) => g === '电影/动画片' },
  { id: 'cnav.tvseries', name: '影视剧', match: (g) => g.startsWith('电视剧/') || g === '电影/影视剧' },
  { id: 'cnav.documentary', name: '纪录片', match: (g) => g === '电影/纪录片' },
  { id: 'cnav.culture', name: '文化', match: (g) => g === '电影/文化' },
  { id: 'cnav.history', name: '历史', match: (g) => g === '电影/历史' },
  { id: 'cnav.sports', name: '体育', match: (g) => g === '电影/体育' },
  { id: 'cnav.liujin', name: '流金岁月', match: (g) => g === '电影/流金岁月' },
  { id: 'cnav.guangying', name: '光影岁月', match: (g) => /^电影\/(儿时记忆|英雄儿女|烽火岁月|光影留声|其他)/.test(g) },
];
function columnOf(group) {
  for (const c of COLUMNS) if (c.match(group)) return c;
  return COLUMNS[COLUMNS.length - 1]; // 未识别组归入光影岁月，绝不丢条目
}

// ── 解析 m3u8 ──
function parseM3u8(file) {
  const txt = fs.existsSync(file) ? fs.readFileSync(file, 'utf8') : '';
  const out = [];
  let group = '', title = '';
  for (const raw of txt.split(/\r?\n/)) {
    const line = raw.trim();
    if (line.startsWith('#EXTGRP:')) { group = line.slice(8).trim(); continue; }
    if (line.startsWith('#EXTINF:')) { title = line.replace(/^#EXTINF:[^,]*,/, '').trim(); continue; }
    if (/^https?:\/\//i.test(line)) { out.push({ group, title, url: line }); title = ''; }
  }
  return out;
}

/** 从探针 JSON 构建 name → {dur,size,eps} 增强表（可选，缺失不影响结构） */
function buildEnrich(file) {
  const map = new Map();
  if (!file || !fs.existsSync(file)) return map;
  try {
    const j = JSON.parse(fs.readFileSync(file, 'utf8'));
    for (const r of (j.records || [])) {
      for (const it of (r.list || [])) {
        const n = String(it.name || it.title || '').replace(/…$/, '').trim();
        if (!n) continue;
        const prev = map.get(n) || {};
        map.set(n, {
          dur: it.dur || prev.dur || '',
          size: it.size || prev.size || '',
          eps: it.eps || prev.eps || '',
          kind: it.kind || prev.kind || '',
        });
      }
    }
  } catch (e) { console.warn('[enrich] 探针 JSON 解析失败：' + e.message); }
  return map;
}

/** 直播 code：优先 --probe 从探针 records 抽，其次 --fetch-codes 调 API */
function codesFromProbe(file) {
  const m = new Map();
  if (!file || !fs.existsSync(file)) return m;
  try {
    const j = JSON.parse(fs.readFileSync(file, 'utf8'));
    for (const r of (j.records || [])) {
      const note = String(r.note || '');
      const code = note.match(/code=(\d+)/)?.[1];
      if (code && r.title) m.set(String(r.title).trim(), code);
      for (const a of (r.addrs || [])) {
        const n = String(Array.isArray(a.note) ? a.note[0] : (a.note || ''));
        const c = n.match(/code=(\d+)/)?.[1];
        if (c && a.label) m.set(String(a.label).replace(/…$/, '').trim(), c);
      }
    }
  } catch (_) {}
  return m;
}
async function fetchCodes(token) {
  const m = new Map();
  const tree = await core.apiCall(token, '/column/getAllList', { pid: 0, section: 1 });
  const tvCols = (tree.json?.data || []).filter((c) => c.type === 1);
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
      const r = await core.apiCall(token, '/column/getColumnAllPager', { columnId: k.id, cursor, size: 18 });
      const data = r.json?.data || [];
      for (const it of data) {
        const media = it.mediaAsset || {};
        const code = String(media.url || '').match(/[?&]code=([^&?]+)/)?.[1];
        const name = media.title || it.title || '';
        if (code && name) m.set(String(name).trim(), code);
      }
      if (++page >= 60) break;
      const next = r.json?.nextCursor;
      if (!next || String(next) === '0' || String(next) === String(cursor) || !data.length) break;
      cursor = next;
    }
  }
  return m;
}

function descriptionOf(col, name, videos, isLive) {
  if (isLive) return `中国视听 · ${col.name} · 共 ${videos.length} 个频道。点播时现取新鉴权地址（见 docs/05 UA 说明）。`;
  const tv = videos.length > 1;
  return `中国视听 · ${col.name}「${name}」· ${tv ? `共 ${videos.length} 集` : '单集'}。` +
    `播放地址在您点播时现签生成，规避静态链接过期（见 docs/07）。`;
}

async function main() {
  const liveRaw = parseM3u8(path.join(OUT, 'live.m3u8'));
  const vodRaw = parseM3u8(path.join(OUT, 'vod.m3u8'));
  if (!liveRaw.length && !vodRaw.length) {
    console.error('out/ 下无 live.m3u8 / vod.m3u8，先跑 node src/cnav-probe.js --export out');
    process.exit(1);
  }
  const enrich = buildEnrich(arg('--probe', ''));

  let codeMap = codesFromProbe(arg('--probe', ''));
  const token = arg('--token', process.env.CNAV_TOKEN || '');
  if (has('--fetch-codes')) {
    if (!token) { console.error('--fetch-codes 需 --token 或 CNAV_TOKEN'); process.exit(1); }
    console.error('从 API 拉取直播频道 code…');
    codeMap = await fetchCodes(token);
  }

  const items = [];
  const byGroup = new Map();

  // ── 直播：从 EXTINF 前缀「板块 · 频道」恢复 5 个板块 series ──
  const liveBoards = new Map();
  for (const x of liveRaw) {
    const parts = String(x.title || '').split('·').map((s) => s.trim());
    const board = parts.length > 1 ? parts[0] : '其他频道';
    const name = parts.length > 1 ? parts.slice(1).join('·') : parts[0];
    if (!liveBoards.has(board)) liveBoards.set(board, []);
    const clean = name || '未命名频道';
    liveBoards.get(board).push({
      id: 'chl:' + hid(x.url.split('?')[0]),
      title: clean,
      season: 1,
      episode: liveBoards.get(board).length + 1,
      board,
      code: codeMap.get(clean) || codeMap.get(x.title) || '',
      fallbackUrl: x.url,
    });
  }
  for (const [board, videos] of liveBoards) {
    const col = COLUMNS[0];
    items.push({
      id: 'ser:live_' + hid(board),
      type: 'series',
      catalog: col.id,
      genre: board,
      name: board,
      description: descriptionOf(col, board, videos, true),
      videos,
    });
  }

  // ── 影视：按 EXTGRP「类别/名称」聚合成 series ──
  for (const x of vodRaw) {
    const group = String(x.group || '').trim() || '电影/其他';
    const slash = group.indexOf('/');
    const kind = slash >= 0 ? group.slice(0, slash) : '电影';
    const rawName = slash >= 0 ? group.slice(slash + 1) : group;
    const key = group;
    if (!byGroup.has(key)) byGroup.set(key, []);
    // 电视剧条目：EXTINF 形如「剧名 · 第N集 xxx」；电影条目：形如「片名」
    let title = String(x.title || '').trim();
    const base = title.replace(new RegExp('^' + rawName.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') + '\\s*·\\s*'), '');
    const baseUrl = x.url.split('?')[0];
    const e = enrich.get(base) || enrich.get(title) || {};
    byGroup.get(key).push({
      id: 'vod:' + hid(baseUrl),
      title: base || title || rawName,
      season: 1,
      episode: byGroup.get(key).length + 1,
      baseUrl,
      dur: e.dur || '',
      size: e.size || '',
    });
  }
  for (const [group, videos] of byGroup) {
    const col = columnOf(group);
    const slash = group.indexOf('/');
    const name = slash >= 0 ? group.slice(slash + 1) : group;
    items.push({
      id: 'ser:' + hid(col.id + '|' + group),
      type: 'series',
      catalog: col.id,
      genre: col.name,
      name: name || col.name,
      description: descriptionOf(col, name, videos, false),
      videos,
    });
  }

  const catalogs = COLUMNS.map((c) => {
    const genres = [...new Set(items.filter((x) => x.catalog === c.id).map((x) => x.genre))].sort((a, b) => a.localeCompare(b, 'zh'));
    return { id: c.id, type: 'series', name: c.name, genres };
  });
  const counts = {
    catalogs: catalogs.length,
    items: items.length,
    liveBoards: liveBoards.size,
    liveChannels: liveRaw.length,
    liveWithCode: items.filter((x) => x.catalog === 'cnav.live').reduce((s, x) => s + x.videos.filter((v) => v.code).length, 0),
    vodSeries: items.length - liveBoards.size,
    videos: items.reduce((s, x) => s + x.videos.length, 0),
  };
  const catalog = {
    version: 2,
    generatedAt: new Date().toISOString(),
    source: 'out/*.m3u8' + (enrich.size ? ' + probe-enrich' : '') + (codeMap.size ? ' + codes' : ''),
    counts, catalogs, items,
  };
  fs.writeFileSync(TARGET, JSON.stringify(catalog));

  console.log(`catalog.json v2 已生成：` +
    `${catalogs.length} 栏目 · ${items.length} series（直播板块 ${liveBoards.size} / 影视系列 ${counts.vodSeries}） · ${counts.videos} 视频`);
  console.log('→ ' + TARGET + '  (' + (fs.statSync(TARGET).size / 1048576).toFixed(2) + ' MB)');
  if (!counts.liveWithCode) console.warn('提示：直播无 code，/stream 回退到带 auth_key 的旧直链（会过期）。用 --token --fetch-codes 或 --probe 补齐。');
}
main().catch((e) => { console.error(e); process.exit(1); });
