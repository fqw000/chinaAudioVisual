#!/usr/bin/env node
/**
 * addon.js — 中国视听 Stremio Addon（零依赖，Node 18+）
 *
 * 核心思路（应对认证短时效，见 docs/07）：
 *   Stremio 在用户点播时才请求 /stream/<type>/<id>.json；addon 在这一刻：
 *     · 影视：拿 baseUrl 现算 ?sign= —— 纯 AES，零网络，永不"过期"；
 *     · 直播：拿 code 现调 /storage/geHuaLive 取带新 auth_key 的 CDN m3u8 ——
 *             只访问 api.chinaaudiovisual.cn（云端出口可达），拉流由客户端自己完成。
 *   于是 addon 交付给播放器的永远是新地址，静态列表的过期问题从根上消失。
 *
 * 路由（Stremio addon 协议）
 *   GET /manifest.json
 *   GET /catalog/<type>/<id>.json           -> { metas: [...] }
 *   GET /stream/<type>/<id>.json            -> { streams: [{url,title,...}] }
 *   GET /health                              -> 运行健康 + 出口 IP + 自测
 *   GET /                                    -> 安装说明页
 *
 * 运行： node stremio/addon.js [port]
 *   PORT 环境变量或第一个参数，默认 7000
 *   CATALOG 环境变量可指定 catalog.json 路径
 */
'use strict';
const http = require('http');
const fs = require('fs');
const path = require('path');
const core = require('./lib/cnav-core.js');

const PORT = Number(process.argv[2] || process.env.PORT || 7000);
const ROOT = __dirname;
const catalogPath = process.env.CATALOG || path.join(ROOT, 'catalog.json');

let catalog = { live: [], vod: [], counts: {} };
function loadCatalog() {
  try {
    const j = JSON.parse(fs.readFileSync(catalogPath, 'utf8'));
    // 大列表：转 Map 供 O(1) 查；metas 仍全量返回（Stremio 一次拉一页即可）
    catalog = j;
    catalog._liveMap = new Map(j.live.map((x) => [x.id, x]));
    catalog._vodMap = new Map(j.vod.map((x) => [x.id, x]));
    console.log(`[catalog] 载入 ${j.counts.live} 直播 / ${j.counts.vod} 影视（生成于 ${j.generatedAt}）`);
  } catch (e) {
    console.error(`[catalog] 载入失败 ${catalogPath}: ${e.message}；请先跑 build-catalog.js`);
  }
}
loadCatalog();

// ── 出口 IP 自检（云端部署后验证用）──
let _ipCache = null;
async function exitIp() {
  if (_ipCache) return _ipCache;
  for (const u of ['https://ipinfo.io/json', 'https://api.ipify.org?format=json']) {
    try {
      const ac = new AbortController();
      const t = setTimeout(() => ac.abort(), 6000);
      const r = await fetch(u, { signal: ac.signal });
      clearTimeout(t);
      if (r.ok) { _ipCache = await r.text(); return _ipCache; }
    } catch (_) { /* 下一个 */ }
  }
  return '{"ip":"(unavailable)"}';
}

function manifest() {
  return {
    id: 'org.chinaaudiovisual.stremio',
    version: '1.0.0',
    name: '中国视听 (CNTV)',
    description: '国家广播电视总局「中国视听」直播与影视。stream 请求时现签鉴权地址，规避静态列表过期。',
    resources: ['catalog', 'stream', 'configuration'],
    types: ['tv', 'movie', 'series'],
    catalogs: [
      { type: 'tv', id: 'cnav_live', name: '电视台直播' },
      { type: 'movie', id: 'cnav_movie', name: '电影' },
      { type: 'series', id: 'cnav_series', name: '电视剧' },
    ],
    config: [
      { key: 'token', type: 'text', title: '可选：中国视听 token（仅在需要 addon 代拉频道 code 时用；留空则直播回退到静态地址）' },
    ],
    behaviorHints: { configurable: true, configurationRequired: false },
  };
}

const esc = (s) => String(s == null ? '' : s);
function metaOf(x, type) {
  const m = {
    id: x.id,
    type,
    name: x.name,
    description: type === 'tv' ? `${x.group} · 直播（点播时现取新鉴权地址）` : `${x.group} · 中国视听`,
  };
  if (type !== 'tv') m.releaseInfo = '';
  return m;
}

async function catalogHandler(type, id) {
  let metas = [];
  if (type === 'tv') metas = (catalog.live || []).map((x) => metaOf(x, 'tv'));
  else if (type === 'movie') metas = (catalog.vod || []).filter((x) => x.type === 'movie').map((x) => metaOf(x, 'movie'));
  else if (type === 'series') metas = (catalog.vod || []).filter((x) => x.type === 'series').map((x) => metaOf(x, 'series'));
  return { metas };
}

/** stream 核心：这一刻生成新鉴权地址（影视纯签名 / 直播现取） */
async function genVodStream(x, now) {
  const url = core.vodStreamUrl(x.baseUrl, now);
  return {
    url,
    title: '中国视听 · 现签',
    name: `${core.expiryOf(url) ? '有效期 ' + new Date(core.expiryOf(url)).toLocaleString('zh-CN') : '高清'} · 即时生成`,
    behaviorHints: { notWebReady: false },
  };
}
async function genLiveStream(x, now, cfgToken) {
  // 优先：有 code → 现取新 auth_key（正解）
  if (x.code) {
    const r = await core.liveStreamUrl(x.code);
    if (r.url && r.status >= 200 && r.status < 400) {
      const exp = core.expiryOf(r.url);
      return {
        url: r.url,
        title: '中国视听 · 现取',
        name: `新鉴权地址（code=${x.code}${exp ? ' · ' + new Date(exp).toLocaleTimeString('zh-CN') + ' 到期' : ''}）`,
        behaviorHints: { notWebReady: false, notWebReadyReason: '直播源 gehua CDN 有 UA 黑名单，播放器需配置可用 UA（见 docs/05）' },
      };
    }
    // 现取失败：回退静态地址并如实标注
    if (x.fallbackUrl) {
      return {
        url: x.fallbackUrl,
        title: '中国视听 · 静态回退',
        name: `现取失败(${r.error || r.status})，用缓存地址（可能已过期）`,
      };
    }
  }
  // 无 code：只能用带 auth_key 的静态地址
  if (x.fallbackUrl) {
    return {
      url: x.fallbackUrl,
      title: '中国视听 · 静态地址',
      name: '未配置 code（build-catalog --fetch-codes），地址会过期；见 docs/07',
    };
  }
  return null;
}

function sendJson(res, obj, status = 200) {
  const body = JSON.stringify(obj);
  res.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Content-Length': Buffer.byteLength(body),
    'Access-Control-Allow-Origin': '*',
    'Cache-Control': 'no-store',
  });
  res.end(body);
}

const server = http.createServer(async (req, res) => {
  try {
    const u = new URL(req.url, 'http://localhost');
    const p = decodeURIComponent(u.pathname);
    // 配置以 base64 JSON 放进 URL（Stremio 标准：/<b64>/manifest.json）
    let cfg = {};
    const seg = u.pathname.split('/').filter(Boolean);
    let cfgIdx = -1;
    seg.forEach((s, i) => { if (s.startsWith('ey') && s.length > 20) cfgIdx = i; });
    if (cfgIdx >= 0) {
      try { cfg = JSON.parse(Buffer.from(seg[cfgIdx], 'base64').toString('utf8')); } catch (_) { /* ignore */ }
    }

    if (p === '/manifest.json' || p.endsWith('/manifest.json')) return sendJson(res, manifest());
    if (p === '/health' || p.endsWith('/health')) {
      return sendJson(res, {
        ok: true,
        time: new Date().toISOString(),
        exitIp: await exitIp(),
        counts: catalog.counts,
        note: '把本服务部署到 CF/Vercel 后访问 /health，看 exitIp 是否为海外出口，再对照 docs/07 的出口 IP 结论。',
      });
    }
    let m;
    if ((m = p.match(/^\/catalog\/([^/]+)\/([^/]+)\.json$/))) {
      return sendJson(res, await catalogHandler(decodeURIComponent(m[1]), decodeURIComponent(m[2])));
    }
    if ((m = p.match(/^\/stream\/([^/]+)\/([^/]+)\.json$/))) {
      const type = decodeURIComponent(m[1]);
      const id = decodeURIComponent(m[2]);
      const cfgToken = cfg.token || process.env.CNAV_TOKEN || '';
      let stream = null;
      if (type === 'movie' || type === 'series') {
        const x = catalog._vodMap?.get(id);
        if (x) stream = await genVodStream(x, Date.now());
      } else if (type === 'tv') {
        const x = catalog._liveMap?.get(id);
        if (x) stream = await genLiveStream(x, Date.now(), cfgToken);
      }
      return sendJson(res, { streams: stream ? [stream] : [] });
    }
    if (p === '/' || p === '/index.html') {
      res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
      return res.end(`<!doctype html><meta charset="utf-8"><title>中国视听 Stremio Addon</title>
        <h2>中国视听 Stremio Addon</install>
        <p>安装地址：<code>${req.headers.host}/manifest.json</code></p>
        <p>点播时现签：影视现算 ?sign=，直播现调 /storage/geHuaLive 取新 auth_key。</p>
        <p><a href="/manifest.json">manifest.json</a> · <a href="/health">/health</a></p>`);
    }
    sendJson(res, { error: 'not found', path: p }, 404);
  } catch (e) {
    sendJson(res, { error: e.message }, 500);
  }
});

server.listen(PORT, () => {
  console.log(`中国视听 Stremio Addon 运行于 http://localhost:${PORT}`);
  console.log(`manifest: http://localhost:${PORT}/manifest.json`);
  console.log(`health:   http://localhost:${PORT}/health`);
});
