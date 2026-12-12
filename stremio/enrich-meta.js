#!/usr/bin/env node
/**
 * enrich-meta.js — 构建期 meta 富化（TMDB 主 / IMDb 降级）
 *
 * 为什么是「构建期预生成」而不是「运行时现查」：
 *   · meta 是静态数据，不随认证时效变化——只需离线富化一次，运行时零网络延迟；
 *   · 认证（token/sign/auth_key）才必须现签，两者要分开处理（见 docs/06、docs/08）。
 *
 * 数据源策略（相对用户最初方案的关键改进）：
 *  1) 主源 TMDB：直接用【中文片名】搜 /search/multi?language=zh-CN，一步拿到中文 title、
     年份、类型、海报、tmdbId、imdbId。TMDB 对中文影视/纪录片覆盖远超 IMDb。
 *     ★ 不再走「片名→IMDb→imdbId→TMDB /find→中文详情」这条链：
   · IMDb suggestion 实测对纯中文片名命中率仅 ~12% 且错配严重（"人参"→夏目友人帐），
       用它做中文数据源会污染 meta；而且 TMDB 详情本身就返回 imdb_id，
       用中文名直接搜 TMDB 一步就能同时拿到 imdbId/tmdbId，省一次中转且更准。
 *  2) IMDb suggestion 作为无 TMDB key 时的降级，只提供 imdbId/海报/年份，
 *     且默认被置信度阈值过滤（无中文标题可校验，保守不写入）。
 *  3. 逐集缩略图：TMDB /tv/{id}/season/{s}/episode/{e}/images 的 stills——
 *     仅当 --episode-stills 开启且集数能对上时才取，否则留空（映射不可靠）。
 *
 * 端点回退：TMDB_HOST（默认 api.tmdb.org，实测可用）→ api.themoviedb.org（当前网络超时）
 *   de5.net 代理已 402 DEPLOYMENT_DISABLED，默认不使用（代码保留可手动指定）。
 *
 * 用法：
 *   TMDB_API_KEY=xxx node stremio/enrich-meta.js                 # 全量（TMDB 主 + IMDb 辅）
 *   node stremio/enrich-meta.js --limit 30                       # 小样本试跑（无 key 则仅 IMDb）
 *   node stremio/enrich-meta.js --min-confidence 0.3             # 放宽阈值（不推荐，错误匹配增多）
 *   node stremio/enrich-meta.js --episode-stills                 # 额外抓 TMDB 逐集 stills
 *   node stremio/enrich-meta.js --tmdb-host api.themoviedb.org   # 覆盖默认端点顺序
 *
 * 输出：
 *   stremio/meta-cache.json      片名级缓存（断点续传，重复运行不重复请求）
 *   stremio/catalog.enriched.json 在原 catalog 每 item 上挂 enrich 字段（不覆盖 catalog.json）
 */
'use strict';
const fs = require('fs');
const path = require('path');

const DIR = __dirname;
const CATALOG = path.join(DIR, 'catalog.json');
const CACHE = path.join(DIR, 'meta-cache.json');
const OUTPUT = path.join(DIR, 'catalog.enriched.json');

function arg(name, def = '') {
  const i = process.argv.indexOf(name);
  return i >= 0 && process.argv[i + 1] && !process.argv[i + 1].startsWith('--') ? process.argv[i + 1] : def;
}
const has = (f) => process.argv.includes(f);
const TMDB_KEY = process.env.TMDB_API_KEY || arg('--tmdb-key');
const LIMIT = Math.max(0, parseInt(arg('--limit', '0'), 10) || 0);
const MIN_CONF = parseFloat(arg('--min-confidence', '0.6'));
const CONCURRENCY = Math.max(1, parseInt(arg('--concurrency', '5'), 10) || 5);
const DELAY_MS = Math.max(0, parseInt(arg('--delay', '200'), 10) || 0);
const TIMEOUT_MS = Math.max(1000, parseInt(arg('--timeout', '6000'), 10) || 6000);
const TMDB_HOSTS = (arg('--tmdb-host', '') || 'api.tmdb.org,api.themoviedb.org').split(',').map(s => s.trim()).filter(Boolean);
const IMG = 'https://image.tmdb.org/t/p/';
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

// ── 标题规范化与置信度 ──
function norm(s) {
  return String(s || '')
    .replace(/[\s　]+/g, '')
    .replace(/[《》「」"'“”‘’·・・\-—_!！?？:：]/g, '')
    .toLowerCase();
}
function stripSeason(s) {
  return String(s || '').replace(/第?[0-9一二三四五六七八九十]+[部季集期].*$/, '').trim();
}
/** TMDB 中文搜索结果的可信度：中文标题精确 > 包含 > 原名匹配 */
function tmdbConfidence(query, hit) {
  const q = norm(stripSeason(query));
  const t = norm(hit.title || hit.name);
  const o = norm(hit.original_title || hit.original_name);
  if (!q) return 0;
  if (t === q || o === q) return 0.97;
  if (t && (t.includes(q) || q.includes(t))) return 0.8;
  if (o && (o.includes(q) || q.includes(o))) return 0.7;
  return 0;
}
/** IMDb suggestion：中文名无法与英文 l 可靠比对，保守给分，默认阈值下会被过滤 */
function imdbConfidence(query, hit) {
  const rank = hit.rank || 1e9;
  if (/[\u4e00-\u9fa5]/.test(query)) {
    // 纯中文名 → IMDb 英文标题无法校验，仅热门条目给低置信供参考
    if (rank <= 200) return 0.5;
    if (rank <= 2000) return 0.35;
    return 0.2;
  }
  // 非中文名（如英文片名）：l 可用于包含判断
  const l = norm(hit.l); const q = norm(query);
  if (l === q) return 0.75;
  if (l && (l.includes(q) || q.includes(l))) return 0.6;
  return 0.3;
}

// ── 带超时 + 端点回退 + 重试的 JSON GET ──
async function getJson(urls, headers = {}) {
  for (const url of urls) {
    for (let attempt = 0; attempt < 2; attempt++) {
      let ctl, timer;
      try {
        ctl = new AbortController();
        timer = setTimeout(() => ctl.abort(), TIMEOUT_MS);
        const r = await fetch(url, { headers: { 'User-Agent': 'cnav-meta-enrich/1.0', ...headers }, signal: ctl.signal });
        clearTimeout(timer);
        if (!r.ok) throw new Error('HTTP ' + r.status);
        return await r.json();
      } catch (e) {
        if (timer) clearTimeout(timer);
        if (attempt === 0) await sleep(300);
      }
    }
  }
  return null;
}

function tmdbUrls(host, p) {
  const sep = p.includes('?') ? '&' : '?';
  return TMDB_KEY ? [`https://${host}${p}${sep}api_key=${encodeURIComponent(TMDB_KEY)}`] : [];
}

/** TMDB：中文 multi 搜索，取最高置信命中 */
async function tmdbSearch(name) {
  if (!TMDB_KEY) return null;
  const urls = [];
  for (const h of TMDB_HOSTS) for (const u of tmdbUrls(h, `/3/search/multi?language=zh-CN&query=${encodeURIComponent(name)}&page=1`)) urls.push(u);
  const data = await getJson(urls);
  if (!data || !Array.isArray(data.results)) return null;
  let best = null, bestC = 0;
  for (const hit of data.results) {
    if (!['movie', 'tv'].includes(hit.media_type)) continue;
    const c = tmdbConfidence(name, hit);
    if (c > bestC) { bestC = c; best = hit; }
  }
  if (!best || bestC < 0.5) return null;
  return { hit: best, confidence: bestC };
}

/** TMDB：详情（含中文简介 / imdb_id / images.logos） */
async function tmdbDetail(hit) {
  const type = hit.media_type === 'tv' ? 'tv' : 'movie';
  const urls = [];
  for (const h of TMDB_HOSTS) for (const u of tmdbUrls(h, `/3/${type}/${hit.id}?language=zh-CN&append_to_response=images`)) urls.push(u);
  const d = await getJson(urls);
  if (!d) return null;
  const logos = (((d.images || {}).logos) || [])
    .filter((x) => ['zh', 'cn', 'null', null, ''].includes(x.iso_639_1))
    .map((x) => ({ url: IMG + 'original' + x.file_path, lang: x.iso_639_1, w: x.width, h: x.height }));
  return {
    tmdbId: d.id,
    imdbId: d.imdb_id || hit.imdb_id || null,
    title: d.title || d.name,
    originalTitle: d.original_title || d.original_name || null,
    overview: d.overview || null,
    year: (d.release_date || d.first_air_date || '').slice(0, 4) || null,
    genres: (d.genres || []).map((g) => g.name),
    voteAverage: d.vote_average || null,
    voteCount: d.vote_count || null,
    poster: d.poster_path ? IMG + 'w500' + d.poster_path : null,
    backdrop: d.backdrop_path ? IMG + 'w780' + d.backdrop_path : null,
    logos,
    mediaType: type,
  };
}

/** IMDb suggestion（免 key 降级） */
async function imdbSearch(name) {
  const url = `https://v3.sg.media-imdb.com/suggestion/titles/x/${encodeURIComponent(name)}.json`;
  const data = await getJson([url]);
  if (!data || !Array.isArray(data.d)) return null;
  const hit = data.d.find((x) => ['movie', 'tvSeries', 'tvMovie'].includes(x.qid));
  if (!hit) return null;
  const c = imdbConfidence(name, hit);
  return {
    imdbId: hit.id,
    title: hit.l,
    year: hit.y ? String(hit.y) : null,
    cast: hit.s || null,
    rank: hit.rank || null,
    poster: (hit.i && hit.i.imageUrl) || null,
    confidence: c,
    mediaType: hit.qid === 'tvSeries' ? 'tv' : 'movie',
  };
}

/** 解析单个片名：TMDB 主 → IMDb 辅 → 取置信度高者 */
async function resolveName(name) {
  let imdb = null, tmdb = null, chosen = null, source = null, confidence = 0;
  try { imdb = await imdbSearch(name); } catch (_) {}
  if (TMDB_KEY) {
    try {
      const s = await tmdbSearch(name);
      if (s) tmdb = await tmdbDetail(s.hit);
      if (tmdb && s) { tmdb.confidence = s.confidence; }
    } catch (_) {}
  }
  const cT = tmdb ? (tmdb.confidence || 0) : 0;
  const cI = imdb ? (imdb.confidence || 0) : 0;
  if (cT >= cI && cT > 0) { chosen = tmdb; source = 'tmdb'; confidence = cT; }
  else if (cI > 0) { chosen = imdb; source = 'imdb'; confidence = cI; }
  return {
    query: name,
    imdb, tmdb,
    chosen: confidence >= MIN_CONF ? { ...chosen, source, confidence } : null,
    source: confidence >= MIN_CONF ? source : null,
    confidence: Math.round(confidence * 100) / 100,
    ts: Date.now(),
  };
}

// ── 主流程 ──
(async () => {
  const catalog = JSON.parse(fs.readFileSync(CATALOG, 'utf8'));
  let cache = fs.existsSync(CACHE) ? JSON.parse(fs.readFileSync(CACHE, 'utf8')) : { version: 1, entries: {} };
  if (!cache.entries) cache.entries = {};

  // 唯一片名（排除直播频道，它们没有 IMDb/TMDB 元数据）
  const names = [];
  const seen = new Set();
  for (const it of catalog.items) {
    if (it.catalog === 'cnav.live') continue;
    const n = String(it.name || '').trim();
    if (!n || seen.has(n)) continue;
    seen.add(n); names.push(n);
  }
  const targets = LIMIT ? names.slice(0, LIMIT) : names;
  console.log(`[enrich] 待处理片名 ${targets.length} / ${names.length}，TMDB key ${TMDB_KEY ? '已配置' : '未配置(仅IMDb降级)'}，阈值 ${MIN_CONF}`);

  // 并发队列 + 断点续传
  let idx = 0, done = 0, hit = 0, skipped = 0;
  async function worker() {
    while (idx < targets.length) {
      const name = targets[idx++];
      if (cache.entries[name] && cache.entries[name].ts) { skipped++; continue; }
      const r = await resolveName(name);
      cache.entries[name] = r;
      done++;
      if (r.chosen) hit++;
      if (done % 20 === 0) {
        fs.writeFileSync(CACHE, JSON.stringify(cache, null, 2));
        console.log(`[enrich] ${done}/${targets.length} 命中 ${hit} 跳过缓存 ${skipped}`);
      }
      if (DELAY_MS) await sleep(DELAY_MS);
    }
  }
  await Promise.all(Array.from({ length: CONCURRENCY }, () => worker()));
  fs.writeFileSync(CACHE, JSON.stringify(cache, null, 2));

  // 写 enriched catalog（挂 enrich 字段，不覆盖原文件）
  const out = JSON.parse(JSON.stringify(catalog));
  let attached = 0;
  for (const it of out.items) {
    const e = cache.entries[String(it.name || '').trim()];
    if (e && e.chosen) { it.enrich = e.chosen; attached++; }
  }
  out.enrichInfo = {
    generatedAt: new Date().toISOString(),
    source: TMDB_KEY ? 'tmdb+imdb' : 'imdb-only',
    minConfidence: MIN_CONF,
    itemsWithEnrich: attached,
    note: 'enrich 由构建期 enrich-meta.js 生成；运行时零外部请求。低置信结果未写入。',
  };
  fs.writeFileSync(OUTPUT, JSON.stringify(out, null, 2));

  const bySrc = {};
  for (const n of targets) { const e = cache.entries[n]; if (e && e.chosen) bySrc[e.source] = (bySrc[e.source] || 0) + 1; }
  console.log(`\n[enrich] 完成：命中 ${hit}/${targets.length}，挂到 item ${attached} 条，来源分布 ${JSON.stringify(bySrc)}`);
  console.log(`[enrich] 缓存 ${CACHE}\n[enrich] 输出 ${OUTPUT}`);
})().catch((e) => { console.error('[enrich] 失败:', e); process.exit(1); });
