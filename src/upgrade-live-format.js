#!/usr/bin/env node
'use strict';
/**
 * 把现有 out/live.m3u8 就地升级为 IPTV M3U8 规范格式（无需重新探测，秒级）。
 * 保留文件里最新的流地址/认证参数，只重写头部与 #EXTINF 行：
 *   #EXTM3U x-tvg-url="<EPG>"
 *   #EXTVLCOPT:http-user-agent=<白名单UA>       ← 请求头要求随流注入
 *   #EXTGRP:<分组>
 *   #EXTINF:-1 tvg-id="" tvg-name="" tvg-logo="" group-title="",显示名
 *   <流地址>
 *
 * 用法：node src/upgrade-live-format.js [out/live.m3u8]
 *   EPG / UA 可用环境变量 CNAV_EPG_URL / CNAV_PLAYER_UA 覆盖。
 * 新导出的播放列表本身已由 cnav-probe.js --export 按此规范生成；本脚本用于
 * 升级「已导出但未带属性」的历史文件，避免为改格式重跑 20 分钟探测。
 */
const fs = require('fs');
const path = require('path');

const EPG_URL = process.env.CNAV_EPG_URL || 'https://epg.112114.xyz/pp.xml';
const PLAYER_UA = process.env.CNAV_PLAYER_UA || 'VLC/3.0.20 LibVLC/3.0.20';
const FILE = process.argv[2] || path.join(__dirname, '..', 'out', 'live.m3u8');

const attr = (s) => String(s == null ? '' : s)
  .replace(/\\/g, '\\\\').replace(/"/g, '\\"').replace(/[\r\n]+/g, ' ').trim();
const esc = (s) => String(s || '').replace(/[\r\n#]+/g, ' ').trim();
const normName = (s) => String(s || '')
  .replace(/[\s·•\-—_（）()]/g, '').replace(/超高清|4K/gi, '').toLowerCase();

function loadLogos() {
  const p = path.join(__dirname, '..', 'stremio', 'live-logos.json');
  if (!fs.existsSync(p)) return {};
  const d = JSON.parse(fs.readFileSync(p, 'utf8'));
  const m = {};
  for (const x of (d.logos || [])) m[normName(x.channel)] = x.url;
  return m;
}

// 解析旧文件里的头部元信息（生成时间/失效时间/说明注释），保留便于追溯
function parseOld(text) {
  const lines = text.split(/\r?\n/);
  const meta = { comments: [], entries: [] };
  for (let i = 0; i < lines.length; i++) {
    const l = lines[i];
    if (l.startsWith('#EXTINF')) {
      let name = l.replace(/^#EXTINF:[^,]*,/, '').trim();
      // 向下找紧邻的 URL（跳过 EXTVLCOPT/EXTGRP 等标签）
      let url = '';
      for (let j = i + 1; j < lines.length && j <= i + 6; j++) {
        if (/^https?:\/\//i.test(lines[j])) { url = lines[j].trim(); i = j; break; }
        if (lines[j].startsWith('#EXTINF')) break;
      }
      if (url) meta.entries.push({ name, url });
    } else if (l.startsWith('#') && !l.startsWith('#EXT')) {
      meta.comments.push(l);
    }
  }
  return meta;
}

function main() {
  if (!fs.existsSync(FILE)) { console.error('文件不存在:', FILE); process.exit(2); }
  const meta = parseOld(fs.readFileSync(FILE, 'utf8'));
  const logos = loadLogos();
  const out = [];
  out.push(`#EXTM3U x-tvg-url="${attr(EPG_URL)}"`);
  // 保留原有说明注释（生成时间/失效/UA 说明等），去掉旧的分行提示
  for (const c of meta.comments) {
    if (/分组用标准|频道行遵循|^\s*$/.test(c)) continue;
    out.push(c);
  }
  out.push('# ── 请求头要求（重要）────────────────────────────');
  out.push(`# 每条直播流已随附 #EXTVLCOPT:http-user-agent=${PLAYER_UA}，`);
  out.push('# 播放器据此自动带白名单 UA 过 gehua CDN 的 Tengine UA ACL；');
  out.push('# ❌ UA 含 mozilla/chrome/lavf/go-http-client/tivimate 任一子串会被 403。');
  out.push('# 鉴权：流地址内嵌 sign/auth_key（短时效），过期表现为 403，重跑 --export 或本脚本刷新。');
  out.push('# 频道行遵循 IPTV M3U8 规范：tvg-id/tvg-name/tvg-logo/group-title。');
  out.push('#');

  let lastG = null;
  let withLogo = 0;
  for (const e of meta.entries) {
    const parts = e.name.split('·').map((s) => s.trim()).filter(Boolean);
    const group = parts.length > 1 ? parts[0] : '直播';
    const display = parts.length > 1 ? parts.slice(1).join(' · ') : e.name;
    if (group !== lastG) { out.push(`#EXTGRP:${esc(group)}`); lastG = group; }
    const logo = logos[normName(display)] || '';
    if (logo) withLogo++;
    const id = logo ? normName(display) : normName(display);
    out.push(`#EXTVLCOPT:http-user-agent=${PLAYER_UA}`);
    out.push(`#EXTINF:-1 tvg-id="${attr(id)}" tvg-name="${attr(display)}" tvg-logo="${attr(logo)}" group-title="${attr(group)}",${esc(display)}`);
    out.push(e.url);
  }
  fs.writeFileSync(FILE, out.join('\n') + '\n');
  console.log(`已升级 ${FILE}：${meta.entries.length} 条直播，${withLogo} 条带台标，EPG=${EPG_URL}`);
}
main();
