#!/usr/bin/env node
/**
 * diagnose-live.js — 直播链路一键自检（在你部署 addon 的那台机器上跑）
 *
 *   node stremio/diagnose-live.js [code]      # code 默认 92430（天津卫视）
 *
 * 分三跳诊断，直接告诉你卡在哪一层、该改什么：
 *   ① 出口 IP + API 域名可达性
 *   ② geHuaLive 现取（带 sign 头 → 302 到新 auth_key m3u8）
 *   ③ CDN 拉流 UA 黑名单对照
 *
 * 零外部依赖，复用 lib/cnav-core.js 的签名与现取实现。
 */
'use strict';

const core = require('./lib/cnav-core.js');
const CODE = process.argv[2] || '92430';
const CDN_TEST = 'http://audiovisual.vsd.gehua.net.cn/live/TianJinHD_1200.m3u8?sign=test&auth_key=1797062618-0-0-d5c97cb06e4a06a131c76e973ada69bd';

const line = (s = '') => console.log(s);
const head = (s) => { line(); line('══ ' + s + ' ══'); };

async function getText(url, opt = {}) {
  const ac = new AbortController();
  const t = setTimeout(() => ac.abort(), opt.timeout || 12000);
  try {
    const r = await fetch(url, { signal: ac.signal, headers: opt.headers || {} });
    const txt = await r.text();
    let j = null; try { j = JSON.parse(txt); } catch (_) {}
    return { status: r.status, txt, j };
  } catch (e) {
    return { status: 0, txt: '', j: null, err: e.name === 'AbortError' ? 'timeout' : (e.cause && e.cause.code || e.message) };
  } finally { clearTimeout(t); }
}

(async () => {
  head('① 出口 IP 与 API 域名可达性');
  const ipInfo = await getText('https://ipinfo.io/json');
  if (ipInfo.j) {
    line(`出口 IP：${ipInfo.j.ip} · ${ipInfo.j.country} · ${ipInfo.j.org || ''}`);
    const org = ipInfo.j.org || '';
    const cloud = /tencent|aliyun|alibaba|huawei|cloud|数据中心|IDC/i.test(org);
    line(cloud ? '  → 大陆云机房 IP（腾讯云/阿里云等）：实测 geHuaLive 仍可能被 WAF 挡，见 ②' :
      (/^CN$/i.test(ipInfo.j.country || '') ? '  → 大陆 IP，geHuaLive 现取通常可达（家宽/移动网络最佳）' : '  → 非大陆 IP，geHuaLive 现取多半被 WAF 挡，见 ②'));
  } else {
    line('  出口 IP 查询失败（不影响后续诊断）');
  }
  const alive = await getText('https://api.chinaaudiovisual.cn/web/user/getVisitor');
  line(`API 域名 getVisitor：HTTP ${alive.status} ${alive.status === 200 ? '（域名整体可达）' : '（域名不可达/被挡）'}`);

  head(`② geHuaLive 现取（code=${CODE}，点击播放时 addon 真正做的事）`);
  const live = await core.liveStreamUrl(CODE);
  if (live.status >= 200 && live.status < 400 && live.url) {
    line('  ✅ 现取成功，拿到带新 auth_key 的 m3u8');
    line('  URL: ' + live.url.slice(0, 180));
    const exp = core.expiryOf(live.url);
    if (exp) line('  到期：' + new Date(exp).toLocaleString('zh-CN'));
    line('  → ① 层没问题。若播放器仍失败，看 ③ 层 UA。');
  } else {
    line(`  ✗ 现取失败：${live.reason || ('HTTP ' + live.status)}`);
    if (live.hint) line('  原因：' + live.hint);
    line('  原始：' + (live.error || '无响应'));
    line('  → addon 会回退到构建期静态快照（其 auth_key 多半已过期），这就是你看到的「现取失败/过期」。');
  }

  head('③ CDN 拉流 UA / Referer 对照（优先用 ② 现取的实时地址）');
  const liveOk = live.status >= 200 && live.status < 400 && live.url;
  const testUrl = liveOk ? live.url : CDN_TEST;
  const APP_REFERER = 'https://api.chinaaudiovisual.cn/';
  if (!liveOk) line('  ⚠ ② 现取失败，回退到构建期旧地址（auth_key 多半已过期，对照仅供参考）');
  for (const [label, ua, ref] of [
    ['VLC+官方Referer', core.SAFE_UA, APP_REFERER],
    ['aliplayer+官方Referer', 'aliplayer(appv=1.1.3(1)&av=7.2.0&os=iOS)', APP_REFERER],
    ['Chrome+官方Referer', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/120.0', APP_REFERER],
    ['白名单UA+无Referer', core.SAFE_UA, ''],
  ]) {
    const h = { 'User-Agent': ua };
    if (ref) h['Referer'] = ref;
    const r = await getText(testUrl, { headers: h });
    const acl = /UA ACL|blacklist/i.test(r.txt);
    const tag = acl ? '← 命中 UA 黑名单'
      : (r.status === 403 ? '← 403（缺官方 Referer / 防盗链 / auth_key 过期）' : '');
    line(`  ${label.padEnd(24)} HTTP ${String(r.status).padEnd(4)} ${tag}`);
  }
  line('  说明：4K/地方台 CDN 的 m3u8 与分片都要带官方 Referer（见 docs/20）；UA 黑名单只影响 gehua 系最后一跳。');

  head('结论');
  line('· 点播正常 = VOD 纯本地签名、零网络，任何出口都可用。');
  line('· 直播要跨三跳：① 现取(WAF/IP) → ② 返回地址 → ③ 拉流(UA 黑名单)。');
  line('· 现取失败(②=403 且非 UA 字样) → 换大陆家宽/移动原生 IP，或用大陆家宽出口代理；云机房 IP(腾讯云/阿里云)也算"机房 IP"会被挡。');
  line('· 拉流 403 且命中 UA 黑名单 → 播放器设 VLC/aliplayer 白名单 UA；Stremio 内嵌浏览器改不了 UA，直播受限属架构硬限制。');
  line();
})().catch((e) => { console.error('诊断脚本异常:', e); process.exit(1); });
