/**
 * cf-worker.js — Cloudflare Workers 版 Stremio addon（ES module）
 *
 * 与 Vercel 版等价；区别：Workers 无 node:crypto，签名用纯 JS AES（lib/aes-js.js）。
 * 部署：
 *   1) 把本文件复制为 worker.js，把 lib/aes-js.js 内联（或 wrangler 的 esbuild bundle）：
 *        npx wrangler deploy cf-worker.js --name cnav-addon
 *   2) catalog.json 作为模块导入（wrangler 支持 JSON 模块 / 或改成 KV 读取）。
 *
 * 推荐用 wrangler + bundle：新建 wrangler.toml，main = "cf-worker.js"，
 * bundling 会自动把 import 的 aes-js.js 和 catalog.json 打进单文件。
 */
import { aesEcbBase64 } from './lib/aes-js.js';
import catalog from './catalog.json';

const KEY = Uint8Array.from('01234567890123450123456789012345'.split('').map((c) => c.charCodeAt(0)));
const API = 'https://api.chinaaudiovisual.cn';
const SAFE_UA = 'VLC/3.0.20 LibVLC/3.0.20';

const signFile = (file, ts = Date.now()) =>
  aesEcbBase64(`{"time":"${ts}","file":${JSON.stringify(file)}}`, KEY);
const signVod = (file, ts = Date.now()) =>
  aesEcbBase64(`{"time":"${ts}","ip":"","vodFile":${JSON.stringify(file)}}`, KEY);
const baseName = (u) => String(u || '').split('?')[0].split('/').pop() || 'x';
const vodUrl = (base, ts = Date.now()) => base.split('?')[0] + '?sign=' + encodeURIComponent(signVod(baseName(base), ts));
const expiryOf = (url) => {
  try { const ak = new URL(url).searchParams.get('auth_key'); if (ak) { const t = Number(ak.split('-')[0]); if (t > 1e9) return t * 1000; } } catch (_) {}
  return 0;
};

const MANIFEST = {
  id: 'org.chinaaudiovisual.stremio', version: '1.0.0',
  name: '中国视听 (CNTV)',
  description: 'stream 请求时现签鉴权地址，规避静态列表过期',
  resources: ['catalog', 'stream'], types: ['tv', 'movie', 'series'],
  catalogs: [
    { type: 'tv', id: 'cnav_live', name: '电视台直播' },
    { type: 'movie', id: 'cnav_movie', name: '电影' },
    { type: 'series', id: 'cnav_series', name: '电视剧' },
  ],
};

async function liveUrl(code) {
  const url = `${API}/storage/geHuaLive?code=${encodeURIComponent(code)}`;
  const r = await fetch(url, { headers: { 'User-Agent': SAFE_UA, sign: signFile('geHuaLive'), version: '1.1.4' }, redirect: 'follow' });
  const body = await r.text();
  return (r.ok && /#EXTM3U/.test(body)) ? { url: r.url, status: r.status } : { status: r.status, error: body.slice(0, 100) };
}

const J = (obj, status = 200) => new Response(JSON.stringify(obj), {
  status, headers: { 'Content-Type': 'application/json; charset=utf-8', 'Access-Control-Allow-Origin': '*', 'Cache-Control': 'no-store' },
});

export default {
  async fetch(request) {
    try {
      const u = new URL(request.url);
      const p = decodeURIComponent(u.pathname);
      if (p === '/manifest.json') return J(MANIFEST);
      if (p === '/health') {
        let ip = {};
        try { ip = await (await fetch('https://ipinfo.io/json')).json(); } catch (_) {}
        return J({ ok: true, exitIp: ip, counts: catalog.counts });
      }
      let m;
      if ((m = p.match(/^\/catalog\/(tv|movie|series)\/[^/]+\.json$/))) {
        const t = m[1];
        const list = t === 'tv' ? catalog.live : catalog.vod.filter((x) => x.type === t);
        return J({ metas: list.map((x) => ({ id: x.id, type: t, name: x.name, description: `${x.group} · 中国视听` })) });
      }
      if ((m = p.match(/^\/stream\/(tv|movie|series)\/([^/]+)\.json$/))) {
        const t = m[1], id = m[2], now = Date.now();
        if (t === 'tv') {
          const x = catalog.live.find((v) => v.id === id);
          if (!x) return J({ streams: [] });
          if (x.code) {
            const r = await liveUrl(x.code);
            if (r.url) {
              const exp = expiryOf(r.url);
              return J({ streams: [{ url: r.url, title: '中国视听·现取',
                name: `code=${x.code}${exp ? ' · ' + new Date(exp).toLocaleTimeString('zh-CN') + ' 到期' : ''}` }] });
            }
          }
          return J({ streams: x.fallbackUrl ? [{ url: x.fallbackUrl, title: '中国视听·静态回退', name: '现取失败或缺 code，可能过期' }] : [] });
        }
        const x = catalog.vod.find((v) => v.id === id);
        if (!x) return J({ streams: [] });
        return J({ streams: [{ url: vodUrl(x.baseUrl, now), title: '中国视听·现签', name: '即时生成的 VOD 直链' }] });
      }
      if (p === '/') return new Response('<h2>中国视听 Stremio Addon</h2><p>安装：<code>' + u.origin + '/manifest.json</code></p>', {
        headers: { 'Content-Type': 'text/html; charset=utf-8' },
      });
      return J({ error: 'Not found' }, 404);
    } catch (e) {
      return J({ error: e.message }, 500);
    }
  },
};
