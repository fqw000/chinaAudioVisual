#!/usr/bin/env node
'use strict';
/**
 * 直播频道注册表 + 缺失诊断 + 可选补回
 *
 * 背景（docs/13）：exportPlaylists 只导出 phase=play 且 ok=true 的直播记录。
 * 45 个 geHuaLive?code= 频道（CCTV/卫视/教育台）需经 API 现取 302 才能拿到
 * 带 auth_key 的 gehua CDN 直链；GitHub Actions 的美国云机房 IP 被 WAF 403，
 * 现取失败 → play.ok=false → 这些频道被静默丢弃，且导出不与历史合并导致单调衰减。
 *
 * 本脚本从探针原始数据重建「完整频道注册表」，把丢失变得可见，并可选补回 m3u8。
 *
 * 用法：
 *   node src/live-channel-registry.js                    # 诊断 + 写 out/live-channels.json
 *   node src/live-channel-registry.js --merge           # 另外把缺失频道按 IPTV 规范补进 out/live.m3u8
 *   node src/live-channel-registry.js --probe <json>    # 指定探针数据文件
 *
 * 注意：补回的 geHuaLive 频道是「现取地址」，需播放端支持 sign 头 + 大陆家宽 IP 现取。
 * 要拿到可直接播放的直链，必须在能访问 /storage/geHuaLive 的网络跑 `--export`。
 */
const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '..');
const argv = process.argv.slice(2);
const arg = (k, d) => { const i = argv.indexOf(k); return i >= 0 && argv[i + 1] ? argv[i + 1] : d; };
const has = (k) => argv.includes(k);
const PROBE = path.resolve(arg('--probe', path.join(ROOT, '..', 'cnav-probe-full.json')));
const OUT = path.resolve(arg('--out', path.join(ROOT, 'out')));

const normName = (s) => String(s || '').replace(/[\s·•\-—_（）()]/g, '').replace(/超高清|4K/gi, '').toLowerCase();
const attr = (s) => String(s == null ? '' : s).replace(/\\/g, '\\\\').replace(/"/g, '\\"').replace(/[\r\n]+/g, ' ').trim();
const esc = (s) => String(s || '').replace(/[\r\n#]+/g, ' ').trim();

function boardOf(purpose) {
  const p = String(purpose || '');
  const m = p.match(/›\s*([^›]+?)\s*(?:第\s*\d+\s*页|清单|$)/);
  return m ? m[1].trim() : '';
}

function main() {
  if (!fs.existsSync(PROBE)) {
    console.error('探针数据不存在:', PROBE, '\n用 --probe <json> 指定');
    process.exit(2);
  }
  const probe = JSON.parse(fs.readFileSync(PROBE, 'utf8'));
  const records = Array.isArray(probe) ? probe : (probe.records || []);

  // 1) 从 api 阶段 addrs[kind=live] 构建完整频道注册表（按频道名去重）
  const reg = new Map();
  for (const r of records) {
    if (r.phase && r.phase !== 'api') continue;
    const board = boardOf(r.purpose);
    for (const a of (r.addrs || [])) {
      if (!a || a.kind !== 'live' || !a.label || !a.url) continue;
      const name = String(a.label).trim();
      const url = String(a.url);
      const note = Array.isArray(a.note) ? a.note.join(' ') : String(a.note || '');
      const code = (note.match(/code=(\d+)/) || url.match(/[?&]code=(\d+)/) || [])[1] || '';
      const logo = (note.match(/(https?:\/\/[^\s]+?\.(?:jpe?g|png))/i) || [])[1] || '';
      const key = normName(name);
      const form = /geHuaLive/i.test(url) ? 'geHuaLive' : 'direct';
      const prev = reg.get(key);
      // 优先保留信息更全（有 code / logo / board）的一条
      if (!prev || ((code || logo) && (!prev.code || !prev.logo))) {
        reg.set(key, { name, board: prev && prev.board ? prev.board : board, code: code || (prev && prev.code) || '',
          logo: logo || (prev && prev.logo) || '', url, form });
      }
    }
  }

  // 2) 读当前 out/live.m3u8，标记哪些频道已导出
  const m3u8Path = path.join(OUT, 'live.m3u8');
  const lines = fs.existsSync(m3u8Path) ? fs.readFileSync(m3u8Path, 'utf8').split(/\r?\n/) : [];
  const exported = new Map(); // norm(short) -> url
  for (let i = 0; i < lines.length; i++) {
    if (!lines[i].startsWith('#EXTINF')) continue;
    const display = lines[i].split(',').pop().trim();
    // 旧格式 display 带 board 前缀（超高清频道 · 江苏卫视4K超高清），新格式为纯名
    const short = display.includes('·') ? display.split('·').pop().trim() : display;
    const url = lines[i + 1] && /^https?:\/\//.test(lines[i + 1]) ? lines[i + 1] : '';
    if (url) exported.set(normName(short), url);
  }
  for (const c of reg.values()) {
    const u = exported.get(normName(c.name)) || '';
    // geHuaLive 频道的「已导出」必须看 URL 是否已是现取后的 gehua CDN 直链：
    // 否则「江苏卫视」(geHuaLive) 会被同名的「江苏卫视4K超高清」直链误判为已含。
    c.inM3u8 = c.form === 'geHuaLive' ? /gehua\.net\.cn/i.test(u) : !!u;
    c.exportedUrl = u;
  }

  const channels = [...reg.values()].sort((a, b) => a.board.localeCompare(b.board, 'zh') || a.name.localeCompare(b.name, 'zh'));
  const gh = channels.filter((c) => c.form === 'geHuaLive');
  const missing = channels.filter((c) => !c.inM3u8);
  const missingGh = missing.filter((c) => c.form === 'geHuaLive');

  const out = {
    meta: {
      source: '探针 api 阶段 addrs[kind=live]（/column/getColumnAllPager 频道列表）',
      probe: path.basename(PROBE),
      generated: new Date().toISOString(),
      totalChannels: channels.length,
      geHuaLiveChannels: gh.length,
      directChannels: channels.length - gh.length,
      inCurrentM3u8: channels.length - missing.length,
      missing: missing.length,
      missingGeHuaLive: missingGh.length,
      note: 'form=geHuaLive 的频道需经 /storage/geHuaLive?code= 现取 302 才得到带 auth_key 的 CDN 直链；'
        + 'GitHub Actions 美国云机房 IP 被 WAF 403，exportPlaylists 又只导出 play.ok=true 的记录，故被静默丢弃。',
    },
    channels,
  };
  fs.writeFileSync(path.join(OUT, 'live-channels.json'), JSON.stringify(out, null, 2) + '\n');

  // 3) 诊断输出
  console.log('=== 直播频道注册表诊断 ===');
  console.log(`完整频道数: ${channels.length}  (geHuaLive ${gh.length} / 直链 ${channels.length - gh.length})`);
  console.log(`当前 live.m3u8 已含: ${channels.length - missing.length}`);
  console.log(`缺失: ${missing.length}  其中 geHuaLive(现取失败被丢弃): ${missingGh.length}`);
  console.log('\n--- 缺失的 geHuaLive 频道（含 CCTV）---');
  for (const c of missingGh.slice(0, 50)) {
    console.log(`  ${c.board.padEnd(8)} | ${c.name.padEnd(24)} | code=${c.code.padEnd(7)} | logo=${c.logo ? 'Y' : 'N'}`);
  }
  if (missingGh.length > 50) console.log(`  ... 其余 ${missingGh.length - 50} 个见 out/live-channels.json`);
  console.log('\n已写 out/live-channels.json（完整频道注册表）');

  // 4) 可选补回：按 IPTV 规范把缺失频道补进 m3u8
  if (has('--merge')) {
    if (!lines.length) { console.error('无 live.m3u8，无法补回'); process.exit(3); }
    const add = [];
    let lastBoard = '';
    for (const c of missingGh) {
      if (c.board !== lastBoard) { add.push(`#EXTGRP:${esc(c.board)}`); lastBoard = c.board; }
      const id = c.code || normName(c.name);
      add.push(`#EXTINF:-1 tvg-id="${attr(id)}" tvg-name="${attr(c.name)}" tvg-logo="${attr(c.logo)}" group-title="${attr(c.board)}",${esc(c.name)}`);
      add.push(c.url);
    }
    // 插入位置：最后一个 URL 行之后（保持头部注释完整）
    let at = lines.length - 1;
    while (at >= 0 && !lines[at].trim()) at--;
    const merged = [...lines.slice(0, at + 1), ...add, ''];
    fs.writeFileSync(m3u8Path, merged.join('\n'));
    console.log(`\n已补回 ${missingGh.length} 个 geHuaLive 频道到 live.m3u8`);
    console.log('⚠ 这些是「现取地址」：播放端需支持 sign 请求头 + 大陆家宽 IP 才能 302 到可播直链。');
    console.log('  要得到直接可播地址，请在能访问 /storage/geHuaLive 的网络运行：node src/cnav-probe.js --export out');
  }
}

main();
