#!/usr/bin/env node
/** 离线自检：不依赖网络，验证签名/现签/目录结构。node stremio/selftest.js */
'use strict';
const crypto = require('crypto');
const path = require('path');
const fs = require('fs');
const core = require('./lib/cnav-core.js');

let pass = 0, fail = 0;
const ok = (name, cond, detail = '') => {
  (cond ? pass++ : fail++);
  console.log(`${cond ? '✔' : '✘'} ${name}${detail ? '  ' + detail : ''}`);
};

// 1) signFile 结构：time 是字符串
const sf = core.signFile('geHuaLive', 1796981091234);
const KEY = Buffer.from('01234567890123450123456789012345', 'ascii');
function dec(b64) {
  const d = crypto.createDecipheriv('aes-256-ecb', KEY, null);
  d.setAutoPadding(true);
  return Buffer.concat([d.update(Buffer.from(b64, 'base64')), d.final()]).toString('utf8');
}
ok('signFile 明文 time 为字符串', dec(sf) === '{"time":"1796981091234","file":"geHuaLive"}', dec(sf));

// 2) signVod 明文含 time/ip/vodFile
const sv = core.signVod('x-hd.mp4', '', 1796981091234);
ok('signVod 明文三字段', dec(sv) === '{"time":"1796981091234","ip":"","vodFile":"x-hd.mp4"}', dec(sv));

// 3) VOD 现签：两次不同 time → 不同 sign，且可解密
const base = 'https://vod.chinaaudiovisual.cn/abc/def-hd.mp4';
const u1 = core.vodStreamUrl(base, 1000);
const u2 = core.vodStreamUrl(base, 2000);
ok('VOD 现签每次不同', u1 !== u2);
ok('VOD 现签去除了旧 sign', (u1.match(/sign=/g) || []).length === 1);
ok('VOD 现签明文含新 time', /"time":"2000"/.test(dec(new URL(u2).searchParams.get('sign'))));

// 4) 双 ? 规范化
ok('双问号地址规范化',
  core.normalizeUrl('http://h/live/x.m3u8?code=1?txSecret=y') === 'http://h/live/x.m3u8?code=1&txSecret=y');

// 5) 到期解析
ok('auth_key 到期解析', core.expiryOf('http://h/x.m3u8?auth_key=1797063590-0-0-abc') === 1797063590000);

// 6) catalog 结构（若存在）
const catPath = path.join(__dirname, 'catalog.json');
if (fs.existsSync(catPath)) {
  const c = JSON.parse(fs.readFileSync(catPath, 'utf8'));
  ok('catalog 含 live/vod', Array.isArray(c.live) && Array.isArray(c.vod));
  ok('catalog 计数一致', c.counts.live === c.live.length && c.counts.vod === c.vod.length,
    `${c.counts.live}/${c.counts.vod}`);
  ok('VOD baseUrl 不带 sign', c.vod.every((x) => !x.baseUrl.includes('?sign=')));
  ok('直播有 code（可现取）', c.live.some((x) => x.code), `${c.counts.liveWithCode} 条`);
} else {
  console.log('· catalog.json 不存在，跳过目录自检（先跑 build-catalog.js）');
}
console.log(`\n自检 ${pass}/${pass + fail} 通过`);
process.exit(fail ? 1 : 0);
