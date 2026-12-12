/**
 * Vercel Serverless / Edge handler — Stremio addon 入口。
 * 复用 addon.js 的路由逻辑，改写成无状态 (req,res) 形式。
 * 部署：把整个 stremio/ 目录作为 Vercel 项目根（vercel.json 同级）。
 */
'use strict';
const fs = require('fs');
const path = require('path');
const core = require('../lib/cnav-core.js');

const ROOT = path.resolve(__dirname, '..');
let catalog = null;
function cat() {
  if (catalog) return catalog;
  try {
    catalog = JSON.parse(fs.readFileSync(path.join(ROOT, 'catalog.json'), 'utf8'));
    catalog._liveMap = new Map(catalog.live.map((x) => [x.id, x]));
    catalog._vodMap = new Map(catalog.vod.map((x) => [x.id, x]));
  } catch (e) { catalog = { live: [], vod: [], _liveMap: new Map(), _vodMap: new Map() }; }
  return catalog;
}

const MANIFEST = {
  id: 'org.chinaaudiovisual.stremio', version: '1.0.0',
  name: '中国视听 (CNTV)',
  description: 'stream 请求时现签鉴权地址，规避静态列表过期',
  resources: ['catalog', 'stream'],
  types: ['tv', 'movie', 'series'],
  catalogs: [
    { type: 'tv', id: 'cnav_live', name: '电视台直播' },
    { type: 'movie', id: 'cnav_movie', name: '电影' },
    { type: 'series', id: 'cnav_series', name: '电视剧' },
  ],
};

function json(res, obj, status = 200) {
  res.statusCode = status;
  res.setHeader('Content-Type', 'application/json; charset=utf-8');
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Cache-Control', 'no-store');
  res.end(JSON.stringify(obj));
}
const meta = (x, type) => ({ id: x.id, type, name: x.name, description: `${x.group} · 中国视听` });

async function handle(req, res) {
  const u = new URL(req.url, 'http://x');
  const p = decodeURIComponent(u.pathname);
  const c = cat();
  try {
    if (p === '/manifest.json') return json(res, MANIFEST);
    if (p === '/health') {
      let ip = '{}';
      try { const r = await fetch('https://ipinfo.io/json'); if (r.ok) ip = await r.text(); } catch (_) {}
      return json(res, { ok: true, exitIp: JSON.parse(ip), counts: c.counts });
    }
    let m;
    if ((m = p.match(/^\/catalog\/(tv|movie|series)\/[^/]+\.json$/))) {
      const t = m[1];
      let list = t === 'tv' ? c.live : c.vod.filter((x) => x.type === t);
      return json(res, { metas: list.map((x) => meta(x, t)) });
    }
    if ((m = p.match(/^\/stream\/(tv|movie|series)\/([^/]+)\.json$/))) {
      const t = m[1], id = m[2], now = Date.now();
      if (t === 'tv') {
        const x = c._liveMap.get(id);
        if (!x) return json(res, { streams: [] });
        if (x.code) {
          const r = await core.liveStreamUrl(x.code);
          if (r.url && r.status < 400) {
            const exp = core.expiryOf(r.url);
            return json(res, { streams: [{ url: r.url, title: '中国视听·现取',
              name: `code=${x.code}${exp ? ' · ' + new Date(exp).toLocaleTimeString('zh-CN') + ' 到期' : ''}` }] });
          }
        }
        return json(res, { streams: x.fallbackUrl
          ? [{ url: x.fallbackUrl, title: '中国视听·静态回退', name: '现取失败或缺少 code，地址可能过期' }] : [] });
      }
      const x = c._vodMap.get(id);
      if (!x) return json(res, { streams: [] });
      const url = core.vodStreamUrl(x.baseUrl, now);
      return json(res, { streams: [{ url, title: '中国视听·现签', name: '即时生成的 VOD 直链' }] });
    }
    if (p === '/') {
      res.statusCode = 200;
      res.setHeader('Content-Type', 'text/html; charset=utf-8');
      res.end('<h2>中国视听 Stremio Addon</h2><p>安装地址：<code>' +
        (u.origin || '') + '/manifest.json</code></p>');
      return;
    }
    return json(res, { error: 'Not found' }, 404);
  } catch (e) {
    return json(res, { error: e.message }, 500);
  }
}

module.exports = (req, res) => handle(req, res);
