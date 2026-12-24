/**
 * cnav-core.js — 中国视听认证核心（零依赖，Node 18+ / Vercel / CF Workers 通用）
 *
 * 从 src/cnav-probe.js 抽出「签名 + 调度」最小子集，供 Stremio addon 在请求时
 * 现签播放地址。不读写文件、不依赖 process.env（环境差异由调用方注入）。
 *
 * 关键事实（2026-12-24 更新，见 docs/18）：
 *   - 点播：12-24 起 vod.chinaaudiovisual.cn 强制 auth_key URL 鉴权，本地 AES 现签的
 *     ?sign= 一律 403。需经 /storage/video/<videoId>.mp4 带 signFile 头现取 302，
 *     换服务端现签 A 型 auth_key=<到期>-0-0-<md5>（TTL 4h）；见 resolveVodAuthKey()。
 *   - 直播：/storage/geHuaLive?code=X 现取 302 → 带新 auth_key 的 CDN m3u8，
 *     addon 只需访问 api.chinaaudiovisual.cn（云端出口可达），真正拉流由 Stremio
 *     客户端从其自身 IP 完成，不经 addon。
 */
'use strict';

const API = 'https://api.chinaaudiovisual.cn';
const KEY = Buffer.from('01234567890123450123456789012345', 'ascii');
const APP_VER = '1.1.3';

// gehua CDN 的 UA 子串黑名单（见 docs/05）：含这些子串即 403。用一个能过的 UA。
const SAFE_UA = 'VLC/3.0.20 LibVLC/3.0.20';

// ── AES-256-ECB / PKCS7 ──
function aesSign(plain) {
  const c = require('crypto').createCipheriv('aes-256-ecb', KEY, null);
  c.setAutoPadding(true);
  return Buffer.concat([c.update(Buffer.from(plain, 'utf8')), c.final()]).toString('base64');
}
const signApi = (url, params, ts = Date.now()) =>
  aesSign('{"params":' + JSON.stringify(params) + ',"time":' + ts +
    ',"url":' + JSON.stringify(url).replace(/\//g, '\\/') + '}');
const signFile = (file, ts = Date.now()) =>
  aesSign(`{"time":"${ts}","file":${JSON.stringify(file)}}`);
const signVod = (file, ip = '', ts = Date.now()) =>
  aesSign(`{"time":"${ts}","ip":${JSON.stringify(ip)},"vodFile":${JSON.stringify(file)}}`);

const canon = (pairs) => pairs
  .filter(([k]) => k)
  .map(([k, v]) => [k, encodeURIComponent(v == null ? '' : String(v))])
  .sort((a, b) => (a[0] < b[0] ? -1 : a[0] > b[0] ? 1 : 0))
  .map(([k, v]) => `${k}=${v}`)
  .join('&');

const baseName = (u) => String(u || '').split('?')[0].split('/').pop() || 'x';
/** 服务端下发的带双 ? 的地址：第 2 个起改 &，否则网关 500 */
function normalizeUrl(u) {
  const s = String(u || '');
  const i = s.indexOf('?');
  if (i < 0) return s;
  const rest = s.slice(i + 1);
  return rest.includes('?') ? s.slice(0, i + 1) + rest.replace(/\?/g, '&') : s;
}

/** VOD 现签：base playURL（无 sign）+ 当前毫秒 → 全新 ?sign=（纯计算，零网络）。
 *  ⚠️ 12-24 起该形态已不被 CDN 认可，仅作为现取失败时的回退与离线自检基线；
 *  正式播放地址请用 resolveVodAuthKey()（docs/18）。 */
function vodStreamUrl(baseUrl, ts = Date.now()) {
  const clean = String(baseUrl || '').split('?')[0];
  return clean + '?sign=' + encodeURIComponent(signVod(baseName(clean), '', ts));
}

/**
 * 点播 auth_key 现取（B.9，12-24 起唯一可播路径，见 docs/18 §3/§5）：
 *   GET /storage/video/<videoId>.mp4?definition=HD  sign: signFile('<videoId>.mp4')
 *   → 302 Location: https://vod.chinaaudiovisual.cn/...-hd.mp4?auth_key=<到期>-0-0-<md5>
 * 只取 Location 不跟随（redirect:'manual'），不下载视频；项目本地现签即可，无需 CDN 私钥。
 * 返回 {url,status} 或 {status,error}，由调用方决定回退策略。
 */
async function resolveVodAuthKey(baseUrl, opt = {}) {
  const clean = String(baseUrl || '').split('?')[0];
  const m = /vod\.chinaaudiovisual\.cn\/([0-9a-f]{32})\//i.exec(clean);
  if (!m) return { status: 0, error: '非 vod 点播地址（无法提取 videoId）' };
  const definition = opt.definition || 'HD';
  const url = `${API}/storage/video/${m[1]}.mp4?definition=${encodeURIComponent(definition)}`;
  try {
    const r = await fetch(url, {
      method: 'GET', redirect: 'manual',
      headers: {
        'User-Agent': 'aliplayer(appv=1.1.3(1)&av=7.2.0&av2=7.2.0_44961375&os=iOS&ov=16.2&dm=iPhone15,3)',
        'X-Device-ID': 'edaf387a73794d978fa712cf233899a6',
        version: APP_VER, Referer: `${API}/`, Range: 'bytes=0-1023',
        sign: signFile(`${m[1]}.mp4`),
      },
      ...(typeof AbortSignal !== 'undefined' && AbortSignal.timeout
        ? { signal: AbortSignal.timeout(opt.timeout || 12000) } : {}),
    });
    const loc = (r.headers && r.headers.get('location')) || '';
    if (/^https?:\/\/vod\.chinaaudiovisual\.cn\//i.test(loc) && /[?&]auth_key=/.test(loc)) {
      return { url: loc, status: r.status };
    }
    return { status: r.status, error: `B.9 未返回带 auth_key 的 Location（HTTP ${r.status}）` };
  } catch (e) { return { status: 0, error: e.message }; }
}

/** 带 token 的业务接口调用（sign + token 自动注入） */
async function apiCall(token, path, params = {}, opt = {}) {
  const { retries = 3, method = 'POST', noToken = false, timeout = 15000 } = opt;
  const pairs = Object.entries(params);
  if (!noToken && token && !('token' in params)) pairs.push(['token', token]);
  const body = canon(pairs);
  const url = API + path;
  let last;
  for (let attempt = 1; attempt <= retries; attempt++) {
    const headers = {
      'Content-Type': 'application/x-www-form-urlencoded; charset=utf-8',
      Accept: '*/*', 'User-Agent': 'cnav-addon/1.0', headers: APP_VER,
      sign: signApi(url, body),
    };
    const ac = new AbortController();
    const timer = setTimeout(() => ac.abort(), timeout);
    try {
      const res = await fetch(url, {
        method, headers, signal: ac.signal,
        ...(body ? { body } : {}),
      });
      const text = await res.text();
      let json = null;
      try { json = JSON.parse(text); } catch (_) { /* 非 JSON */ }
      const ok = res.status === 200 && json && json.code === 0 && json.success !== false;
      if (ok) return { json, text, status: res.status };
      last = { status: res.status, text, json, error: `HTTP ${res.status} / ${json ? json.msg : 'no-json'}` };
      // token 失效 → 立即放弃，调用方决定是否换 token
      if (json && json.code === 400 && /重新登录/.test(json.msg || '')) break;
    } catch (e) {
      last = { status: 0, error: e.name === 'AbortError' ? 'timeout' : (e.cause?.code || e.message) };
    } finally {
      clearTimeout(timer);
    }
    if (attempt < retries) await new Promise((r) => setTimeout(r, 300 * attempt));
  }
  return last || { status: 0, error: 'unknown' };
}

/**
 * 现取直播地址：/storage/geHuaLive?code=X 带 signFile 头 → 跟随 302 →
 * 返回最终带新 auth_key 的 CDN m3u8 直链。此接口只要 sign，不要 token。
 */
async function liveStreamUrl(code, opt = {}) {
  const { ua = SAFE_UA, timeout = 15000, retries = 2 } = opt;
  const url = API + '/storage/geHuaLive?code=' + encodeURIComponent(String(code));
  let last;
  for (let attempt = 1; attempt <= retries; attempt++) {
    const ac = new AbortController();
    const timer = setTimeout(() => ac.abort(), timeout);
    try {
      const res = await fetch(url, {
        method: 'GET', redirect: 'follow', signal: ac.signal,
        headers: { 'User-Agent': ua, 'sign': signFile('geHuaLive'), 'version': '1.1.4' },
      });
      const finalUrl = res.url || url;
      const body = await res.text();
      const ok = (res.status === 200 || res.status === 206) && /#EXTM3U/.test(body);
      if (ok) return { url: finalUrl, status: res.status, from: 'geHuaLive', fresh: true };
      // 结构化失败原因：区分 WAF/IP 拦截(403)、UA 黑名单、其它 HTTP、非 m3u8
      let reason = `HTTP ${res.status}`;
      let hint = '';
      if (res.status === 403) {
        if (/UA ACL|blacklist/i.test(body)) {
          reason = 'CDN UA 黑名单(403)'; hint = '拉流端换 VLC/aliplayer UA';
        } else {
          reason = 'API/WAF 拒绝(403)';
          hint = '出口 IP 被挡：需大陆家宽/移动原生 IP 或家宽出口代理；云机房 IP(腾讯云/阿里云)与海外 IP 常被 WAF 拦';
        }
      } else if (res.status === 302 && !/#EXTM3U/.test(body)) {
        reason = '重定向后非 m3u8'; hint = 'sign 可能失效';
      }
      last = { status: res.status, from: 'geHuaLive', reason, hint, error: `HTTP ${res.status} · ${body.slice(0, 120)}` };
    } catch (e) {
      last = { status: 0, from: 'geHuaLive', error: e.name === 'AbortError' ? 'timeout' : (e.cause?.code || e.message) };
    } finally {
      clearTimeout(timer);
    }
    if (attempt < retries) await new Promise((r) => setTimeout(r, 400 * attempt));
  }
  return last || { status: 0, from: 'geHuaLive', error: 'unknown' };
}

/** gehua B 型 auth_key 首字段是【签发时刻】，有效期 ≈ +2h；
 *  B.9 现签 A 型 <到期>-0-0-<md5> 首字段【就是到期时刻】，TTL 4h（见 docs/18 §2） */
const GEHUA_AUTH_TTL_SEC = 2 * 3600;
const VOD_AUTH_TTL_SEC = 4 * 3600;
const isVodAuthKey = (ak) => {
  const p = String(ak || '').split('-');
  return p.length === 4 && p[1] === '0' && p[2] === '0';
};

/** 解析播放地址到期时刻（用于 /stream 返回里附带 TTL 提示），按形态分别折算 */
function expiryOf(url) {
  let q;
  try { q = new URL(String(url)).searchParams; } catch (_) { return 0; }
  const ak = q.get('auth_key');
  if (ak) {
    const ts = Number(String(ak).split('-')[0]);
    if (ts > 1e9) return (isVodAuthKey(ak) ? ts : ts + GEHUA_AUTH_TTL_SEC) * 1000;
  }
  // 腾讯云 txTime 是十六进制到期时刻（标准语义，勿套 +2h）
  const tx = q.get('txTime');
  if (tx) { const ts = parseInt(tx, 16); if (ts > 1e9) return ts * 1000; }
  return 0;
}

/** /stream 的 UI 提示值：B.9 现签 A 型 TTL 4h（旧的 6h 是 ?sign= 时代的保守标注） */
const VOD_TTL_MS = VOD_AUTH_TTL_SEC * 1000;

module.exports = {
  API, APP_VER, SAFE_UA, VOD_TTL_MS, GEHUA_AUTH_TTL_SEC, VOD_AUTH_TTL_SEC,
  aesSign, signApi, signFile, signVod, canon, baseName, normalizeUrl,
  vodStreamUrl, resolveVodAuthKey, isVodAuthKey,
  apiCall, liveStreamUrl, expiryOf,
};
