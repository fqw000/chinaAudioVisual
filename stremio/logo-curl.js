#!/usr/bin/env node
'use strict';
/**
 * 生成「直播台标接口」的完整请求 curl（当前时间现签，可直接执行）。
 * 台标来源：/column/getColumnAllPager (columnId=36 电视台栏目) 的 item.mediaAsset.cover
 *
 * 用法：
 *   node stremio/logo-curl.js              # 打印完整 curl + 获取 token 的 curl
 *   node stremio/logo-curl.js --exec        # 打印并实测执行台标接口，输出本页台标
 *   node stremio/logo-curl.js --page 2       # 指定 cursor 页码（size=18）
 *
 * 说明：sign / token 均为短时效，静态 curl 会过期；需要时用本脚本重新生成。
 */
const core = require('./lib/cnav-core.js');
const API = core.API;
const APP_VER = core.APP_VER;
const COLUMN_ID = '36';
const SIZE = '18';

const argv = process.argv.slice(2);
const EXEC = argv.includes('--exec');
const pIdx = argv.indexOf('--page');
const PAGE = pIdx >= 0 ? (parseInt(argv[pIdx + 1], 10) || 1) : 1;
const CURSOR = String((PAGE - 1) * parseInt(SIZE, 10));

const shq = (s) => String(s).replace(/'/g, "'\\''");

(async () => {
  // ① 获取 token（游客）
  const visitorUrl = API + '/web/user/getVisitor';
  const visitorBody = core.canon(Object.entries({}));
  const visitorSign = core.signApi(visitorUrl, visitorBody);
  console.log('=== ① 获取 token（游客，POST，空 body）===');
  console.log(`curl -sS -X POST '${visitorUrl}' \\`);
  console.log(`  -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' \\`);
  console.log(`  -H 'Accept: */*' \\`);
  console.log(`  -H 'User-Agent: cnav-addon/1.0' \\`);
  console.log(`  -H 'headers: ${APP_VER}' \\`);
  console.log(`  -H 'sign: ${visitorSign}'`);

  // 取新 token 用于 ②（getVisitor 偶发 code:0/success:false，重试）
  let token = '';
  for (let i = 0; i < 5; i++) {
    const vt = await core.apiCall('', '/web/user/getVisitor', {}, { noToken: true });
    if (vt.json && vt.json.data && typeof vt.json.data === 'object' && vt.json.data.token) {
      token = vt.json.data.token; break;
    }
    await new Promise((r) => setTimeout(r, 300));
  }
  if (!token) { console.error('获取 token 失败（重试 5 次）'); process.exit(2); }


  // ② 台标接口（带 token + 当前时间 sign）
  const url = API + '/column/getColumnAllPager';
  const params = { columnId: COLUMN_ID, cursor: CURSOR, size: SIZE, token };
  const body = core.canon(Object.entries(params));
  const sign = core.signApi(url, body);
  console.log('');
  console.log(`=== ② 台标接口 /column/getColumnAllPager (columnId=${COLUMN_ID}, 第 ${PAGE} 页, cursor=${CURSOR}) ===`);
  console.log(`curl -sS -X POST '${url}' \\`);
  console.log(`  -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' \\`);
  console.log(`  -H 'Accept: */*' \\`);
  console.log(`  -H 'User-Agent: cnav-addon/1.0' \\`);
  console.log(`  -H 'headers: ${APP_VER}' \\`);
  console.log(`  -H 'sign: ${sign}' \\`);
  console.log(`  --data-raw '${shq(body)}'`);
  console.log('');
  console.log('注：sign/token 短时效，过期后用本脚本重新生成；台标取 data[].mediaAsset.cover。');

  if (EXEC) {
    console.log('');
    console.log('=== 实测执行 ===');
    const r = await core.apiCall(token, '/column/getColumnAllPager', { columnId: COLUMN_ID, cursor: CURSOR, size: SIZE });
    console.log('HTTP', r.status, 'success', r.json && r.json.success);
    const arr = (r.json && r.json.data) || [];
    let n = 0;
    for (const it of arr) {
      const m = it.mediaAsset || {};
      if (m.cover) { console.log('  台标', m.title, '->', m.cover); n++; }
    }
    console.log('  本页频道:', arr.length, '| 含 cover:', n);
  }
})().catch((e) => { console.error(e); process.exit(1); });
