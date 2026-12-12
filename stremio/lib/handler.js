/**
 * handler.js — Stremio addon 共享核心（catalog / meta / stream / search 四模块）
 *
 * 零依赖，Node 18+ / Vercel / Cloudflare Workers 通用。
 * 设计：目录是静态的（catalog.json），但签名函数由宿主注入——因为
 *   · Node/Vercel 用 node:crypto（core.js）；
 *   · CF Workers 无 node:crypto，用纯 JS AES（aes-js.js）。
 * 这样三个入口共用同一套路由与元数据构建逻辑，不会彼此漂移。
 *
 * 用法：
 *   const route = createHandler({ catalog, signVod, signFile, liveStreamUrl, expiryOf, exitIp });
 *   const { status, body } = await route(pathname);   // body 已是可 JSON.stringify 的对象
 */
'use strict';

const VOD_TTL_MS = 6 * 3600 * 1000;

/** 稳定的小写哈希（用于占位封面配色），避免依赖 crypto */
function hash(s) {
  let h = 2166136261;
  for (let i = 0; i < String(s).length; i++) { h ^= String(s).charCodeAt(i); h = Math.imul(h, 16777619); }
  return (h >>> 0);
}
/** 数据源无真实海报 → 生成 SVG 占位封面（data URI，Stremio 可直接显示） */
function posterFor(name, sub) {
  const hue = hash(name || 'x') % 360;
  const label = String(name || '视听').replace(/[&<>"']/g, '').slice(0, 6);
  const sub2 = String(sub || '中国视听').replace(/[&<>"']/g, '').slice(0, 10);
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="400" height="600" viewBox="0 0 400 600">` +
    `<defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1">` +
    `<stop offset="0" stop-color="hsl(${hue},58%,32%)"/><stop offset="1" stop-color="hsl(${(hue + 42) % 360},62%,14%)"/>` +
    `</linearGradient></defs><rect width="400" height="600" fill="url(#g)"/>` +
    `<circle cx="200" cy="230" r="92" fill="rgba(255,255,255,.08)"/>` +
    `<text x="200" y="250" font-size="72" text-anchor="middle" fill="#fff" font-family="sans-serif" font-weight="bold">${label}</text>` +
    `<text x="200" y="520" font-size="26" text-anchor="middle" fill="rgba(255,255,255,.82)" font-family="sans-serif">${sub2}</text>` +
    `</svg>`;
  // btoa 在 Node 18+ 与 Workers 均可用；SVG 为 ASCII（中文已转义? 否）——用 encodeURIComponent 形式更安全
  return 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(svg);
}

const esc = (s) => String(s == null ? '' : s);

function createHandler(deps) {
  const {
    catalog, signVod, signFile, liveStreamUrl, expiryOf, exitIp,
    name = '中国视听 (CNTV)', version = '2.0.0',
  } = deps;

  // ── 索引：O(1) 查找 ──
  const itemById = new Map();
  const videoById = new Map();     // 播放 id / catalog 原始 id -> { item, video }
  for (const item of (catalog.items || [])) {
    itemById.set(item.id, item);
    for (const v of (item.videos || [])) {
      const hit = { item, video: v };
      const playId = `${item.id}__s${v.season || 1}e${v.episode}`;
      videoById.set(playId, hit);
      // 同时接受 catalog 里的原始 id（chl:/vod:），便于直接定位与调试
      if (v.id && !videoById.has(v.id)) videoById.set(v.id, hit);
    }
  }

  function manifest() {
    return {
      id: 'org.chinaaudiovisual.stremio',
      version,
      name,
      description: '国家广播电视总局「中国视听」直播与影视；点播时现签鉴权地址，规避静态链接过期。',
      resources: ['catalog', 'meta', 'stream'],
      types: ['movie', 'series'],
      catalogs: (catalog.catalogs || []).map((c) => ({
        type: c.type || 'series',
        id: c.id,
        name: c.name,
        extra: [
          { name: 'search', isRequired: false },
          { name: 'genre', isRequired: false, options: c.genres || [] },
        ],
      })),
      behaviorHints: { configurable: false },
    };
  }

  /** meta preview（catalog 列表项）；直播 item.type='movie'，影视 item.type='series' */
  function metaPreview(item) {
    const t = item.type === 'movie' ? 'movie' : 'series';
    return {
      id: item.id,
      type: t,
      name: item.name,
      poster: posterFor(item.name, item.genre),
      background: posterFor(item.name, item.genre),
      description: item.description || '',
      releaseInfo: item.genre || '',
      links: [{ name: item.genre || '中国视听', category: 'Genres', url: `stremio:///discover/${t}/${item.catalog}/genre=${encodeURIComponent(item.genre || '')}` }],
    };
  }

  /** 完整 meta（含 videos = episodes） */
  function metaDetail(item) {
    const videos = (item.videos || []).map((v) => ({
      id: `${item.id}__s${v.season || 1}e${v.episode}`,
      title: v.title || `${item.name} 第${v.episode}集`,
      season: v.season || 1,
      episode: v.episode,
      overview: [v.dur ? '时长 ' + v.dur : '', v.size ? '大小 ' + v.size : ''].filter(Boolean).join(' · '),
      thumbnail: null, // 数据源无逐集缩略图
    }));
    return {
      meta: {
        ...metaPreview(item),
        videos,
      },
    };
  }

  /**
   * catalog 处理：支持 search= 与 genre= extras
   * extraStr 形如 'search=西游记' 或 'genre=体育'，多项以 / 分隔
   */
  function catalogHandler(catalogId, extraStr) {
    const extras = {};
    if (extraStr) {
      for (const part of String(extraStr).split('/')) {
        const i = part.indexOf('=');
        if (i > 0) extras[decodeURIComponent(part.slice(0, i))] = decodeURIComponent(part.slice(i + 1));
      }
    }
    let list = (catalog.items || []).filter((x) => x.catalog === catalogId);
    if (extras.genre) list = list.filter((x) => (x.genre || '') === extras.genre);
    if (extras.search) {
      const q = String(extras.search).toLowerCase();
      list = list.filter((x) =>
        String(x.name).toLowerCase().includes(q) ||
        String(x.description || '').toLowerCase().includes(q) ||
        (x.videos || []).some((v) => String(v.title || '').toLowerCase().includes(q)));
    }
    return { metas: list.map(metaPreview) };
  }

  /** stream 处理：影视现签 / 直播现取，返回完整字段 */
  async function streamHandler(type, id, season, episode) {
    let item = null, video = null;
    // 路径形式 /stream/series/{seriesId}/{season}/{episode}.json
    if (season != null && episode != null) {
      const hit = videoById.get(`${id}__s${season}e${episode}`) || videoById.get(`${id}__s1e${episode}`);
      if (hit) { item = hit.item; video = hit.video; }
    }
    // 路径形式 /stream/series/{videoId}.json
    if (!item) {
      const hit = videoById.get(id);
      if (hit) { item = hit.item; video = hit.video; }
      else item = itemById.get(id);
    }
    if (!item) return { streams: [] };

    const now = Date.now();
    const isLive = item.catalog === 'cnav.live';
    const epLabel = video ? `第${video.episode}集${video.title ? ' · ' + video.title : ''}` : '';

    if (isLive) {
      const ch = video || (item.videos || [])[0];
      if (ch && ch.code) {
        const r = await liveStreamUrl(ch.code);
        if (r && r.url && r.status >= 200 && r.status < 400) {
          const exp = expiryOf ? expiryOf(r.url) : 0;
          return { streams: [{
            url: r.url,
            title: '中国视听 · 直播（现取）',
            name: `${ch.title || item.name}${exp ? ' · ' + fmtClock(exp) + ' 到期' : ''}`,
            description: `${item.name} · code=${ch.code} · 点播时现取新鉴权地址`,
            behaviorHints: { notWebReady: false },
          }] };
        }
      }
      if (ch && ch.fallbackUrl) {
        return { streams: [{
          url: ch.fallbackUrl,
          title: '中国视听 · 直播（静态回退）',
          name: `${ch.title || item.name} · 现取失败或缺 code，地址可能已过期`,
          description: '建议在 build-catalog 时用 --fetch-codes 补齐 code 以启用现取',
          behaviorHints: { notWebReady: false },
        }] };
      }
      return { streams: [] };
    }

    // 影视：纯签名，零网络
    const base = video ? video.baseUrl : (item.videos || [])[0]?.baseUrl;
    if (!base) return { streams: [] };
    const url = signVod(base, now);
    const exp = now + VOD_TTL_MS;
    return { streams: [{
      url,
      title: '中国视听 · 现签',
      name: epLabel ? `${epLabel} · 现签` : `${item.name} · 现签`,
      description: `${item.genre || ''} · ${[video && video.dur ? '时长 ' + video.dur : '', video && video.size ? '大小 ' + video.size : ''].filter(Boolean).join(' · ')}`.trim(),
      behaviorHints: { notWebReady: false },
    }] };
  }

  function fmtClock(ms) {
    try { return new Date(ms).toLocaleTimeString('zh-CN', { hour12: false }); } catch (_) { return ''; }
  }

  /** 主路由：返回 { status, body } | null(未匹配) */
  async function route(pathname) {
    const p = decodeURIComponent(String(pathname || '/'));
    if (p === '/manifest.json' || p.endsWith('/manifest.json')) return { status: 200, body: manifest() };
    if (p === '/health' || p.endsWith('/health')) {
      let ip = '{}';
      if (exitIp) { try { ip = await exitIp(); } catch (_) {} }
      return { status: 200, body: { ok: true, time: new Date().toISOString(), exitIp: ip, counts: catalog.counts } };
    }
    let m;
    if ((m = p.match(/^\/catalog\/([^/]+)\/([^/]+?)(?:\/(.+))?\.json$/))) {
      return { status: 200, body: catalogHandler(decodeURIComponent(m[2]), m[3] ? decodeURIComponent(m[3]) : '') };
    }
    if ((m = p.match(/^\/meta\/([^/]+)\/([^/]+)\.json$/))) {
      const item = itemById.get(decodeURIComponent(m[2]));
      return { status: 200, body: item ? metaDetail(item) : { meta: null } };
    }
    if ((m = p.match(/^\/stream\/([^/]+)\/([^/]+)\/(\d+)\/(\d+)\.json$/))) {
      return { status: 200, body: await streamHandler(decodeURIComponent(m[1]), decodeURIComponent(m[2]), Number(m[3]), Number(m[4])) };
    }
    if ((m = p.match(/^\/stream\/([^/]+)\/([^/]+)\.json$/))) {
      return { status: 200, body: await streamHandler(decodeURIComponent(m[1]), decodeURIComponent(m[2])) };
    }
    return null;
  }

  return { route, manifest, catalogHandler, metaDetail, streamHandler, posterFor, itemById, videoById };
}

module.exports = { createHandler, posterFor };
