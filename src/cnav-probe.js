#!/usr/bin/env node
'use strict';
/**
 * 中国视听 App · 接口 & 播放链路自检脚本（零依赖，Node 18+）
 * ─────────────────────────────────────────────────────────────────────────────
 * 自检目标（脚本跑完给出「自检结论」清单）
 *   1. 认证：token 来源与有效性、sign 生成、必要请求头；复用历史 token 时
 *      仍探测 getVisitor 的「签发兜底」是否可用
 *   2. 接口：每个请求完整回显 —— 完整 URL、完整请求头（含 sign 原文）、
 *      完整参数、响应状态/耗时/首字节/字节数、响应头、业务码
 *   3. 数据：栏目列表 / 影视列表（名称、类型、剧集数、时长）、
 *      资产详情（影片名、简介、剧集清单）、完整播放地址（带认证 query）
 *   4. 播放：m3u8 → 逐跳展开 → 首片；mp4 → Range 0-1023；失败给完整现场与归因
 *   5. 汇总：请求总账（按用途分账）、成功率、流量、时延分位、各板块通过率、失败归类
 *
 * 三条硬约束（改代码前先看）
 *   · 一个网络出口：所有 fetch 必须走 netFetch()，否则 curl 与计数会漏账
 *   · 一条 curl 一行：任何模式（audit / brief）都要打印，可直接粘进 shell 复跑
 *   · 一次请求一次登记：NET 台账是「网络请求总计」的唯一来源，重试/跳转/分片都算
 *
 * 输出分层
 *   默认（审计模式）  每个请求一个 ┏━/┃/┗━ 块：请求全量 + curl + 响应摘要 + 列表/地址
 *   --debug           再加：sign 明文、响应头全量、响应体原文、TTFB 分解、重试历史
 *   --brief           单行摘要 + CURL 行（curl 依然一条不少）
 *   --quiet           只打错误与汇总
 *
 * 用法（均在项目根目录执行；完整参数见 `--help`、README-cnav-probe.md、docs/14）
 *   --全量 / 分批 / 单频道--
 *   node src/cnav-probe.js --all --json out.json --curl-out reqs.sh  # 全量巡检 + 完整审计
 *   node src/cnav-probe.js --boards 纪录片,体育 --limit 10 -d      # 只跑指定板块 + 深度日志
 *   node src/cnav-probe.js --boards 总台频道 --channel CCTV-1综合  # 单频道最小集（名称或 code）
 *   --单功能自检--
 *   node src/cnav-probe.js --verify-only                          # 只做认证链路自检
 *   node src/cnav-probe.js --selftest                            # 离线签名自检（零网络）
 *   --采集 / 日志--
 *   node src/cnav-probe.js --all --no-play --brief               # 只跑接口，输出精简
 *   node src/cnav-probe.js --play-ua app --boards 总台频道        # 复现真实 WebView 的 403
 *   --导出（测试一律写 /tmp，勿覆盖 out/）--
 *   node src/cnav-probe.js --export out --quiet                   # 与 Actions 一致，默认 6 产物
 *   node src/cnav-probe.js --auth-refresh out --quiet             # 轻量认证刷新（高频，几分钟）
 *   node src/cnav-probe.js --all --no-play --export-only vod --export /tmp/vod    # 只导点播，跳过拉流
 *   node src/cnav-probe.js --boards 总台频道,卫视频道 --export-only live --export /tmp/live
 *
 * 参数速查（详见 --help）
 *   --channel <名称|code>        精确指定单频道，仅直播域，须 --limit 0（精确优先/子串回退）
 *   --export-only <all|live|vod> 只写一类产物，不改变采集与播放校验范围
 *   --refresh-vod（默认开）       导出前把裸 ?sign= 地址经 B.9 现取 302 换成服务端现签 auth_key
 *   --no-refresh-vod            关闭现取，回退到只保留 API 自带 auth_key 的过滤模式
 *   --refresh-definition/-workers/-limit  现取档位(HD)/并发(8)/上限(0=全部)
 *   --keep-unsigned-vod          现取关闭或失败时仍保留裸地址（调试用，默认过滤）
 *   --auth-refresh [dir]        轻量认证刷新：以现有 out/ 为模板只换点播 URL 的 auth_key，
 *                               不采集/不播放校验/不需 token，几分钟完成；与每周一次 --export 配合
 *   --auth-refresh-timeout <ms>  轻量刷新单次现取超时（默认 15000）
 *   --no-play / --live-sample <n> / --play-ua <preset> / --boards <name,...>
 *   CNAV_EPG_URL / CNAV_PLAYER_UA  覆盖导出头部的 EPG 与 UA（--help 与 README-cnav-probe.md §8.1）
 *
 * 逆向结论（2026-12-11 实测）
 *   sign  = Base64(AES-256-ECB/PKCS7(key, {"params":"<key 升序 query>","time":<ms 数字>,"url":"https:\/\/…"}))
 *   token = POST /web/user/getVisitor 下发的 44 字符 Base64（解码 32B 随机串），作为 token= 参与签名
 *   直播   = /storage/geHuaLive?code=<频道号>   头 sign={"time":"<ms 字符串>","file":"geHuaLive"}
 *   镜像   = /storage/video/<videoId>.mp4       头 sign 同上（time 为字符串，与接口 sign 的数字不同）
 *   点播   = vod.chinaaudiovisual.cn/…-ld.mp4   ?sign={"time":"<ms 字符串>","ip":"","vodFile":"<末段>"}
 *   CDN 认证四套：auth_key=<签发时刻>-…（gehua B 型，首字段 +2h 到期，不是到期时刻）、
 *                 auth_key=<到期时刻>-0-0-<md5>（B.9 现签 A 型，TTL 4h，首字段就是到期）、
 *                 txSecret&txTime（腾讯云 CSS，txTime 为 hex 到期秒）、sign=<AES>（自家）
 *   2026-12-24 变更：vod.chinaaudiovisual.cn 边缘启用阿里云 CDN/OSS 的 auth_key URL 鉴权，
 *                 x-tengine-error: denied by req auth: no url arg auth_key → 本地 ?sign= 现签不再被认可，
 *                 API 下发的 playURL 绝大多数也是裸地址；根因证据链见 docs/16。
 *   修复路径（已接入 --export 主流程，默认开启）：GET /storage/video/<videoId>.mp4 带
 *                 sign=signFile('<videoId>.mp4') 头 → 302 到服务端现签 auth_key 地址（TTL 4h），
 *                 项目本地现签即可、无需 CDN 私钥；按 videoId 去重并发换取后重写导出 URL，
 *                 于是 --export 直接产出全量可播列表。见 docs/18；独立工具 tools/refresh-vod-auth.py。
 *   刷新分层（2026-12-24）：全量 --export 实测约 100 分钟采集 + 数十分钟现取，远追不上 4h TTL；
 *                 故高频刷新改走 --auth-refresh（只给现有 out/ 换 auth_key，几分钟），
 *                 每周一次 --export 负责补齐新增频道、剧集元数据与直播第三方 CDN 认证。见 docs/19。
 *
 * 直播 403 的根因（2026-12-11 修正）
 *   geHuaLive 返回的 m3u8 里，分片路径本身带逗号：ipcdn,CCTV1SD_1200K/299/499/857.ts
 *   早期版本用 /^[^,]+,/ 去「剥标签」，把 ipcdn, 当成标签剥掉 → 分片必 403。
 *   正确做法：按 m3u8 原文拼接（resolveHlsUri 只剥「逗号 + http(s)://」形态的前缀）；
 *   分片认证靠 URL 里的 auth_key，不需要 sign 请求头，也不需要再拼 sign。
 *   另两类 403 别混为一谈：①API/WAF 按路径 + 出口 IP 拦 geHuaLive 现取（云机房/海外 IP 常见）；
 *   ②gehua CDN Tengine 的 UA「子串黑名单」（含 mozilla/chrome/lavf/go-http-client/tivimate 即拒）。
 *   三层判读见 docs/10、docs/13；单 code 诊断用 stremio/diagnose-live.js <code>。
 */

const crypto = require('crypto');
const fs = require('fs');
const os = require('os');
const path = require('path');
const zlib = require('zlib');

// ───────────────────────────── 常量 ─────────────────────────────
const KEY = Buffer.from('01234567890123450123456789012345', 'ascii');
const API = 'https://api.chinaaudiovisual.cn';
const APP_VER = '1.1.3';
const UA = 'cnav-probe/2.0 (+node)';
// 官方客户端播放器的防盗链 Referer（2026-12-24 抓包 + 实测确认）：
// 4K / 地方台 CDN（东方/深圳/重庆/宁夏…）m3u8 与 ts 分片都只认这个 Referer，
// 不带必 403（与 UA、出口 IP、txTime 是否过期都无关）。少数 CDN（如奥点云
// hlsplay.aodianyun.com）带 Referer 反被拒，故按 host 做一次对照记忆。
const APP_REFERER = 'https://api.chinaaudiovisual.cn/';

// IPTV M3U8 导出：EPG 源与播放器请求头（可用环境变量覆盖，便于换 EPG / UA）
// x-tvg-url 指向标准 XMLTV 节目单；置空则头部省略该属性。
const EPG_URL = process.env.CNAV_EPG_URL ||
  'https://epg.112114.xyz/pp.xml';
// 直播流必须带白名单 UA 才能过 gehua CDN 的 Tengine UA ACL；用 VLC 可识别的
// #EXTVLCOPT:http-user-agent= 标签随每条流注入，IPTVChecker/aptv/VLC 均支持。
const PLAYER_UA = process.env.CNAV_PLAYER_UA ||
  'VLC/3.0.20 LibVLC/3.0.20';

/**
 * 播放探测可用的 UA 预设。
 * 2026-12-11 起实测并修正：gehua CDN（Tengine）是 UA「子串黑名单」、大小写不敏感——
 * UA 含 mozilla/chrome/lavf/go-http-client/tivimate 任一子串（在中间也拒）即 403，
 * 错误页原文 "denied by UA ACL = blacklist"；curl / VLC / aliplayer / cnav-probe /
 * 不带 UA 都正常。所以「脚本测通」不等于「App 能播」。见 docs/05、docs/10。
 */
const PLAY_UA = {
  probe: UA,
  app: 'Mozilla/5.0 (Linux; Android 13; V2227A Build/TP1A.220624.014; wv) ' +
       'AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/116.0.0.0 Mobile Safari/537.36',
  browser: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 ' +
           '(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36',
  curl: 'curl/8.5.0',
  vlc: 'VLC/3.0.20 LibVLC/3.0.20',
  bare: '',
};
const TOKEN_CACHE = path.join(os.homedir(), '.cnav_token.json');


// ───────────────────────────── 终端输出基元 ─────────────────────────────
const TTY = process.stdout.isTTY;
const C = {
  reset: '\x1b[0m', dim: '\x1b[2m', bold: '\x1b[1m', under: '\x1b[4m',
  red: '\x1b[31m', green: '\x1b[32m', yellow: '\x1b[33m',
  blue: '\x1b[36m', gray: '\x1b[90m', magenta: '\x1b[35m', white: '\x1b[37m',
};
const paint = (s, c) => (TTY ? c + s + C.reset : String(s));
const now = () => {
  const d = new Date();
  return `${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}:` +
    `${String(d.getSeconds()).padStart(2, '0')}.${String(d.getMilliseconds()).padStart(3, '0')}`;
};
const fmtBytes = (n) => {
  if (!n && n !== 0) return '-';
  if (n < 1024) return n + 'B';
  if (n < 1024 * 1024) return (n / 1024).toFixed(1) + 'K';
  if (n < 1024 * 1024 * 1024) return (n / 1024 / 1024).toFixed(2) + 'M';
  return (n / 1024 / 1024 / 1024).toFixed(2) + 'G';
};
const fmtMs = (n) => (n < 1000 ? Math.round(n) + 'ms' : (n / 1000).toFixed(2) + 's');
const fmtDur = (s) => {
  const n = Number(s);
  if (!n || Number.isNaN(n)) return '-';
  const h = Math.floor(n / 3600), m = Math.floor((n % 3600) / 60), sec = Math.floor(n % 60);
  return (h ? `${h}:` : '') + `${String(m).padStart(h ? 2 : 1, '0')}:${String(sec).padStart(2, '0')}`;
};
// 中文按 2 列宽对齐
const dispW = (s) => [...String(s)].reduce((w, ch) => w + (/[\u1100-\uFFFD]/.test(ch) ? 2 : 1), 0);
const padE = (s, w) => String(s) + ' '.repeat(Math.max(0, w - dispW(s)));
const padS = (s, w) => ' '.repeat(Math.max(0, w - dispW(s))) + String(s);
const trunc = (s, n) => {
  s = String(s == null ? '' : s).replace(/\s+/g, ' ').trim();
  return dispW(s) <= n ? s : [...s].slice(0, n - 1).join('') + '…';
};
/** 按显示宽度折行（不破坏原有字符，超长 URL 也按字符切） */
function wrap(text, width) {
  const out = [];
  let cur = '', w = 0;
  for (const ch of String(text)) {
    const cw = /[\u1100-\uFFFD]/.test(ch) ? 2 : 1;
    if (w + cw > width && cur) { out.push(cur); cur = ''; w = 0; }
    cur += ch; w += cw;
  }
  out.push(cur);
  return out.length ? out : [''];
}

// ───────────────────────────── 日志系统 ─────────────────────────────
/**
 * 三种模式
 *   audit   审计：每个请求一个块（默认）—— 完整 URL / 完整头（含 sign 原文）/ 完整参数 /
 *           响应摘要 / 响应头 / 业务码 / 数据字段 / 列表表格 / 播放地址清单
 *   debug   在 audit 之上再加 sign 明文、响应头全量、响应体、TTFB 分解、重试历史
 *   brief   只要单行摘要
 *
 * 块结构
 *   20:13:02.391 ┏━ REQ  #03 栏目树  POST /column/getAllList
 *                ┃  URL   https://…
 *                ┃  Head  Content-Type: …
 *                ┗━ ✔ 200 · 378ms · 5.2K · code:0
 * 续行不带时间戳，保持视觉连续性；长值自动折行并缩进到字段列。
 */
const TS = 12;                 // HH:MM:SS.mmm
const GUT = TS + 2;            // 前缀 + 空格 + ┃
const COLS = Math.max(90, Math.min(process.stdout.columns || 100, 130));
const BODY_W = Math.max(58, COLS - GUT - 8);   // 块内正文最大宽度

const LOG = {
  level: 2,
  audit: true,
  debugMode: false,
  curl: true,
  full: false,
  records: [],
  t0: Date.now(),
  n: { req: 0, ok: 0, fail: 0, bytes: 0, seq: 0, play: 0, playOk: 0 },
  get blockOn() { return this.audit || this.debugMode; },

  // ── 普通行 ──
  row(kind, text, color) {
    if (this.level < 2) return;
    console.log(`${paint(now(), C.dim)} ${paint(padE(kind, 5), color || C.gray)} ${text}`);
  },
  info(t) { this.row('INFO', t, C.gray); },
  ok(t) { this.row('OK', paint(t, C.green), C.green); },
  warn(t) { if (this.level >= 1) console.log(`${paint(now(), C.dim)} ${paint(padE('WARN', 5), C.yellow)} ${paint(t, C.yellow)}`); },
  err(t) { console.log(`${paint(now(), C.dim)} ${paint(padE('ERR', 5), C.red)} ${paint(t, C.red)}`); },
  step(t) {
    if (!this.debugMode || this.level < 2) return;
    console.log(`${paint(now(), C.dim)} ${paint(padE('STEP', 5), C.gray)} ${paint(t, C.gray)}`);
  },

  // ── 块 ──
  head(kind, title, color) {
    if (!this.blockOn) return;
    console.log(`${paint(now(), C.dim)} ${paint('┏━ ' + padE(kind, 5), color || C.blue)} ${paint(title, C.white)}`);
  },
  /** 字段行：label 右留 7 列，值按 \n 分段并自动折行（续行缩进到值列） */
  part(label, value, color) {
    if (!this.blockOn) return;
    const ind = ' '.repeat(GUT);
    const lines = String(value == null ? '' : value)
      .split('\n')
      .flatMap((seg) => wrap(seg, BODY_W));
    lines.forEach((l, i) => {
      const lab = i ? ' '.repeat(7) : paint(padE(label, 7), color || C.blue);
      console.log(`${ind}${paint('┃ ', C.gray)}${lab}${l}`);
    });
  },
  /** 原样输出（内容已自带颜色，避免二次包裹） */
  text(t) {
    if (!this.blockOn) return;
    console.log(`${' '.repeat(GUT)}${paint('┃ ', C.gray)}${t}`);
  },
  line(text, color) {
    if (!this.blockOn) return;
    console.log(`${' '.repeat(GUT)}${paint('┃ ', C.gray)}${paint(text, color || C.gray)}`);
  },
  /** 不折行的字段行：凭证类（token / sign）与请求头，保证可直接复制 */
  raw(label, value, color) {
    if (!this.blockOn) return;
    const lab = label ? paint(padE(label, 7), color || C.blue) : ' '.repeat(7);
    console.log(`${' '.repeat(GUT)}${paint('┃ ', C.gray)}${lab}${value}`);
  },
  /** 请求头逐条一行（签名字段原样、不截断） */
  headers(hdrs) {
    if (!this.blockOn) return;
    Object.entries(hdrs).forEach(([k, v], i) => this.raw(i === 0 ? 'Head' : '', `${k}: ${v}`));
  },
  end(text, color) {
    if (!this.blockOn) return;
    console.log(`${' '.repeat(GUT)}${paint('┗━ ', C.gray)}${paint(text, color || C.gray)}`);
  },
  /** 调试专属块内行（audit 下不出现） */
  dbg(label, value) {
    if (!this.debugMode) return;
    this.part(label, value, C.gray);
  },
  /** 表格：cols=[{k,label,w,right}] */
  table(cols, rows) {
    if (!this.blockOn || !rows.length) return;
    const width = () => cols.reduce((a, c) => a + c.w, 0) + (cols.length - 1);
    // 超宽时压缩标题列
    if (width() > BODY_W) {
      const t = cols.find((c) => c.k === 'title');
      if (t) t.w = Math.max(10, t.w - (width() - BODY_W));
    }
    const cell = (s, c, last) => {
      const t = trunc(s, c.w);
      if (last) return String(t);
      return c.right ? padS(t, c.w) : padE(t, c.w);
    };
    const render = (get) => cols.map((c, i) => cell(get(c), c, i === cols.length - 1)).join('  ');
    this.line(paint(render((c) => c.label), C.gray));
    this.line(paint(cols.map((c) => '─'.repeat(c.w)).join('  '), C.gray));
    rows.forEach((r) => this.line(render((c) => r[c.k])));
  },
  /** 播放地址清单：编号 类型 名称 完整 URL */
  addrs(items) {
    if (!this.blockOn) return;
    items.forEach((it, i) => {
      const tag = `${padS(i + 1, 2)}  ${padE(it.kind || '', 7)}`;
      this.line(paint(tag, C.magenta) + '  ' + paint(padE(trunc(it.label || '', 16), 18), C.white) +
        '  ' + paint(it.url, C.white));
      const notes = Array.isArray(it.note) ? it.note : it.note ? [it.note] : [];
      notes.forEach((n) => this.line(' '.repeat(14) + paint(n, C.gray)));
    });
  },
  title(t) {
    console.log('\n' + paint('═'.repeat(98), C.gray));
    console.log(paint(' ' + t, C.bold));
    console.log(paint('═'.repeat(98), C.gray));
  },
  subtitle(t) {
    console.log('\n' + paint(`── ${t} ` + '─'.repeat(Math.max(0, 92 - dispW(t))), C.gray));
  },
  record(r) { this.records.push({ ts: new Date().toISOString(), ...r }); },
};

// ─────────────────────── 网络请求台账（每一次 fetch 都在此登记） ───────────────────────
/**
 * 台账的目的只有一个：不漏账。
 *   任何一次真实发出的 HTTP 请求（接口 / token / m3u8 / 分片 / mp4 / 修复探测）
 *   都必须经过 netFetch()，由它统一做三件事：
 *     ① 生成完整 curl（日志回显 + 汇总导出）
 *     ② 计时、计字节、计状态码
 *     ③ 登记到 NET（结尾「网络请求总计」按用途分账）
 *   cat 是粗分类（面向「这请求是干什么的」），purpose 是细化标签。
 */
const CAT = {
  token: { name: '① token 签发', hint: 'POST /web/user/getVisitor' },
  verify: { name: '② token 校验', hint: 'POST /version/getNewsVersion' },
  tree: { name: '③ 栏目树', hint: 'POST /column/getAllList' },
  page: { name: '④ 列表分页', hint: 'POST /column/getColumnAllPager · /subject/getSubjectPager' },
  subject: { name: '⑤ 专题发现', hint: 'POST /column/getColumnAllPager（光影岁月）' },
  asset: { name: '⑥ 剧集清单', hint: 'POST /mediaasset/load' },
  hls: { name: '⑦ 播放 · HLS', hint: 'GET m3u8 / 分片' },
  media: { name: '⑧ 播放 · 直连', hint: 'GET mp4 / 镜像' },
  repair: { name: '⑨ 地址变体探测', hint: 'GET 分片路径改写实验' },
};
const NET = {
  n: 0,
  list: [],          // 全量流水（含 headers / curl）
  byCat: {},
  byPurpose: {},
  add(r) {
    const seq = ++this.n;
    const rec = { seq, ...r };
    this.list.push(rec);
    const c = this.byCat[r.cat] || (this.byCat[r.cat] = { n: 0, ok: 0, fail: 0, bytes: 0, ms: [] });
    c.n++; r.ok ? c.ok++ : c.fail++; c.bytes += r.bytes || 0; c.ms.push(r.ms || 0);
    const p = this.byPurpose[r.purpose || r.cat] ||
      (this.byPurpose[r.purpose || r.cat] = { n: 0, ok: 0, fail: 0, cat: r.cat });
    p.n++; r.ok ? p.ok++ : p.fail++;
    return rec;
  },
  /** 汇总：总计 + 按分类 */
  totals() {
    let n = 0, ok = 0, fail = 0, bytes = 0;
    Object.values(this.byCat).forEach((c) => { n += c.n; ok += c.ok; fail += c.fail; bytes += c.bytes; });
    return { n, ok, fail, bytes };
  },
};
/** 全量 curl 收集（--curl-out 导出用；与日志回显同源，不会漏） */
const CURLS = [];

// ───────────────────────────── 签名 ─────────────────────────────
const b64 = (buf) => buf.toString('base64');

/** 明文：{"params":"<query>","time":<ms 数字>,"url":"https:\/\/…"} */
function plainApi(url, params, ts) {
  return '{"params":' + JSON.stringify(params) + ',"time":' + ts +
    ',"url":' + JSON.stringify(url).replace(/\//g, '\\/') + '}';
}
function aesSign(plain) {
  const c = crypto.createCipheriv('aes-256-ecb', KEY, null);
  c.setAutoPadding(true);                       // PKCS7 == Java 的 PKCS5Padding(16)
  return b64(Buffer.concat([c.update(Buffer.from(plain, 'utf8')), c.final()]));
}
const signApi = (url, params, ts = Date.now()) => aesSign(plainApi(url, params, ts));
/** 媒体防盗链：{"time":"<ms 字符串>","file":"<文件名>"} */
const signFile = (file, ts = Date.now()) => aesSign(`{"time":"${ts}","file":${JSON.stringify(file)}}`);
/** VOD CDN：{"time":"<ms 字符串>","ip":"","vodFile":"<末段>"} */
const signVod = (file, ip = '', ts = Date.now()) =>
  aesSign(`{"time":"${ts}","ip":${JSON.stringify(ip)},"vodFile":${JSON.stringify(file)}}`);

/** 参数按 key 升序 + 百分号编码（服务端要求） */
function canon(pairs) {
  return pairs
    .filter(([k]) => k)
    .map(([k, v]) => [k, encodeURIComponent(v == null ? '' : String(v))])
    .sort((a, b) => (a[0] < b[0] ? -1 : a[0] > b[0] ? 1 : 0))
    .map(([k, v]) => `${k}=${v}`)
    .join('&');
}

// ───────────────────────────── 统计 ─────────────────────────────
class Stats {
  constructor() {
    this.req = { total: 0, ok: 0, fail: 0, bytes: 0, ms: [], ttfb: [], byCode: {}, byPath: {} };
    this.auth = { total: 0, ok: 0, fail: 0, bytes: 0, ms: [], ttfb: [] };
    this.play = {
      total: 0, ok: 0, fail: 0, bytes: 0, ms: [], byKind: {}, fails: [],
      // 同类抽样的账：候选地址多少、归了几类、实发了几个、多少个按同类继承
      cohort: { total: 0, groups: 0, tested: 0, inherited: 0 },
    };
    this.items = 0;
    this.assets = 0;
    this.boards = [];
    this.checks = [];          // 自检项 {name, ok, detail}
  }
  addReq({ path, ok, bytes, ms, code, ttfb, group = 'biz' }) {
    const r = this.req;
    const g = group === 'auth' ? this.auth : r;
    g.total++; ok ? g.ok++ : g.fail++;
    g.bytes += bytes || 0; g.ms.push(ms); g.ttfb.push(ttfb || 0);
    const k = String(code);
    if (group !== 'auth') r.byCode[k] = (r.byCode[k] || 0) + 1;
    const p = r.byPath[path] || (r.byPath[path] = { n: 0, ok: 0, ms: [], ttfb: [], bytes: 0, codes: {} });
    p.n++; ok && p.ok++; p.ms.push(ms); p.ttfb.push(ttfb || 0); p.bytes += bytes || 0;
    p.codes[k] = (p.codes[k] || 0) + 1;
  }
  addPlay({ kind, ok, bytes, ms, info }) {
    const p = this.play;
    p.total++; ok ? p.ok++ : p.fail++;
    p.bytes += bytes || 0; p.ms.push(ms);
    const b = p.byKind[kind] || (p.byKind[kind] = { n: 0, ok: 0 });
    b.n++; ok && b.ok++;
    if (!ok) p.fails.push(info);
  }
  check(name, ok, detail, skip = false) { this.checks.push({ name, ok, detail, skip }); return ok; }
  static pct(arr, q) {
    if (!arr.length) return 0;
    const s = [...arr].sort((a, b) => a - b);
    return s[Math.min(s.length - 1, Math.floor(q * s.length))];
  }
  static avg(arr) { return arr.length ? arr.reduce((a, b) => a + b, 0) / arr.length : 0; }
}

// ───────────────────────────── HTTP ─────────────────────────────
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

/** 单引号安全转义，保证生成的 curl 可直接粘进 sh/bash */
const shq = (s) => String(s).replace(/'/g, `'\\''`);

/** 生成可直接在 shell 执行的等价 curl（单行，便于复制；GET/POST 通用） */
function curlCmd(method, url, headers = {}, body = null, noFollow = false) {
  const hs = Object.entries(headers).map(([k, v]) => ` -H '${k}: ${shq(v)}'`).join('');
  const b = body == null || body === '' ? '' : ` --data-raw '${shq(body)}'`;
  // 拉流会 302 到 CDN，curl 必须带 -L 才等价（接口 POST 不跳转，保持原样）；
  // 但 redirect:'manual' 的现取请求只取 Location，不能带 -L，否则 curl 与真实请求不等价。
  const L = method === 'GET' && !noFollow ? ' -L' : '';
  return `curl -sS${L} -X ${method} '${url}'${hs}${b}`;
}
/** 兼容旧调用（selftest 用） */
const curlLine = (url, headers, body) => curlCmd('POST', url, headers, body);

/** block 模式 → ┃ Curl ；brief 模式 → 单行 CURL（保证任何模式都不丢 curl） */
LOG.curlEcho = function (cmd) {
  if (!LOG.curl || !cmd) return;
  if (this.level < 1) return;
  if (this.blockOn) this.raw('Curl', cmd, C.gray);
  else console.log(`${paint(now(), C.dim)} ${paint(padE('CURL', 5), C.gray)} ${paint(cmd, C.gray)}`);
};

/**
 * 唯一的网络出口：所有请求都必须走这里
 *  - 先回显 curl（在请求发出前，日志顺序与真实时序一致）
 *  - 再计时/取体/登记台账
 * opt: {timeout, redirect, maxBytes, cat, purpose, echo, silent}
 */
async function netFetch(method, url, headers = {}, body = null, opt = {}) {
  const {
    timeout = 20000, redirect = 'follow', maxBytes = 0,
    cat = 'page', purpose = '', echo = true,
  } = opt;
  const cmd = curlCmd(method, url, headers, body, redirect === 'manual');
  if (echo) LOG.curlEcho(cmd);
  const t0 = Date.now();
  let status = 0, buf = Buffer.alloc(0), ttfb = 0, hdrs = new Headers(), err = '', finalUrl = url;
  const ac = new AbortController();
  const timer = setTimeout(() => ac.abort(), timeout);
  try {
    const res = await fetch(url, {
      method, redirect, headers, signal: ac.signal,
      ...(body == null ? {} : { body }),
    });
    ttfb = Date.now() - t0;
    status = res.status; hdrs = res.headers; finalUrl = res.url || url;
    if (maxBytes && res.body && res.body.getReader) {
      // CDN 可能忽略 Range 返回整段，这里硬截断，保住「只探 1KB」的流量承诺
      const reader = res.body.getReader();
      const chunks = [];
      let n = 0;
      for (;;) {
        const { done, value } = await reader.read();
        if (done) break;
        chunks.push(Buffer.from(value));
        n += value.length;
        if (n >= maxBytes) { try { await reader.cancel(); } catch (_) { /* 忽略 */ } break; }
      }
      buf = Buffer.concat(chunks).subarray(0, maxBytes);
    } else {
      buf = Buffer.from(await res.arrayBuffer());
    }
  } catch (e) {
    err = e.name === 'AbortError' ? 'timeout' : (e.cause?.code || e.message);
  } finally {
    clearTimeout(timer);
  }
  const ms = Date.now() - t0;
  const rec = NET.add({
    cat, purpose: purpose || url, method, url, status,
    ok: status >= 200 && status < 300, ms, bytes: buf.length, err, curl: cmd,
    reqHeaders: headers, reqBody: body == null ? '' : body,
  });
  if (LOG.curl) CURLS.push({ label: `[${(CAT[cat] && CAT[cat].name) || cat}] ${purpose || url}`, cmd, url, method });
  return {
    ...rec, body: buf, headers: hdrs, text: buf.toString('utf8'), ttfb,
    error: err, finalUrl, curl: cmd,
  };
}

/** 媒体/CDN 拉流（GET + Range 截断），形状沿用旧 httpGet */
async function httpGet(url, headers = {}, opt = {}) {
  const hdr = {
    'User-Agent': UA,
    ...(opt.range ? { Range: `bytes=${opt.range}` } : {}),
    ...headers,
  };
  const r = await netFetch('GET', url, hdr, null, {
    timeout: opt.timeout || 20000,
    redirect: opt.redirect || 'follow',
    maxBytes: opt.maxBytes === undefined ? 262144 : opt.maxBytes,
    cat: opt.cat || 'hls',
    purpose: opt.purpose || '播放校验',
    echo: opt.echo !== false,
  });
  return {
    status: r.status, headers: r.headers, body: r.body, ms: r.ms, ttfb: r.ttfb,
    url: r.finalUrl, finalUrl: r.finalUrl, reqHeaders: hdr, error: r.error, curl: r.curl,
  };
}

/** 时钟 / 有效期判读（给 auth_key、txTime 用） */
const fmtClock = (sec) => {
  const d = new Date(Number(sec) * 1000);
  if (Number.isNaN(d.getTime())) return '?';
  return `${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}` +
    `:${String(d.getSeconds()).padStart(2, '0')}`;
};
const ttlNote = (sec) => {
  const s = Number(sec);
  if (!s) return '';
  const d = s * 1000 - Date.now();
  const m = Math.round(Math.abs(d) / 60000);
  if (Math.abs(d) > 7 * 86400000) {
    return d >= 0 ? '（有效期很长，非常规直播时效）' : `（已过期 ${Math.round(m / 1440)} 天）`;
  }
  return d >= 0 ? `（剩 ${m}m）` : `（已过期 ${m}m）`;
};

/**
 * 解析播放地址里的认证参数 —— 三类 CDN 三套机制，回显时必须说清是哪套
 *   auth_key=<ts>-<rand>-<uid>-<md5>   两种形态必须分开判读（见 docs/18 §2）：
 *       A 型 B.9 现签 <到期时刻>-0-0-<md5>：首字段就是【到期时刻】，TTL 实测 14400s（4h）
 *       B 型 gehua/落库 <签发时刻>-<32hex rand>-<uid>-<md5>：首字段是【签发时刻】，有效期 ≈ +2h
 *         ⚠ 实测：key=1797060308(签发15:25) 在17:27仍Alive、17:33→403；key=1797062604(签发16:03) 17:33仍200
 *         故真实到期=ts+2h。旧版把 B 型当到期时刻，文件头失效时间提前约 2h；更不能拿 B 型口径算 A 型。
 *   txSecret=<md5>&txTime=<hex秒>      腾讯云 CSS：txTime 十六进制到期时间（标准语义，仍是到期时刻）
 *   sign=<AES>                          自家媒体防盗链（查询参数形态，如 sign=test）
 */
const GEHUA_AUTH_TTL_SEC = 2 * 3600; // gehua(B 型) auth_key 量级 ≈ 2h；首字段实测为「请求+1800s」，见 docs/15 §3.3
const VOD_AUTH_TTL_SEC = 4 * 3600;   // B.9 现签(A 型) TTL 实测 14400s，见 docs/18 §3
/** A 型 B.9 现签：<到期>-0-0-<md5>（rand/uid 均为 0），首字段是到期时刻 */
const isVodAuthKey = (ak) => {
  const p = String(ak || '').split('-');
  return p.length === 4 && p[1] === '0' && p[2] === '0' && Number(p[0]) > 1e9;
};
function authOf(url) {
  let q;
  try { q = new URL(String(url)).searchParams; } catch (_) { return '无（非标准 URL）'; }
  const out = [];
  const ak = q.get('auth_key');
  if (ak) {
    const ts = Number(String(ak).split('-')[0]);
    if (isVodAuthKey(ak)) {
      out.push(`auth_key B.9现签(A型) 到期 ${fmtClock(ts)}${ttlNote(ts)} · TTL 4h`);
    } else if (ts > 1e9) {
      out.push(`auth_key gehua(B型) 签发 ${fmtClock(ts)} · 约到期 ${fmtClock(ts + GEHUA_AUTH_TTL_SEC)}${ttlNote(ts + GEHUA_AUTH_TTL_SEC)}`);
    } else out.push('auth_key（格式未知）');
  }
  const tx = q.get('txTime');
  if (tx) {
    const ts = parseInt(tx, 16);
    out.push(`txSecret/txTime 到期 ${fmtClock(ts)}${ttlNote(ts)}`);
  }
  const sg = q.get('sign');
  if (sg) out.push(`sign 查询参数=${trunc(sg, 14)}`);
  const tok = q.get('token');
  if (tok) out.push(`token=${trunc(tok, 10)}…`);
  return out.length ? out.join(' · ') : '无认证参数（公开地址或已内嵌路径）';
}

/** 换路径重写（保留 query） */
function withPath(u, segs) {
  const x = new URL(u);
  x.pathname = '/' + segs.join('/');
  return x.toString();
}

/**
 * 地址变体：/live/<dir>/… 与 /live/ipcdn,<dir>/… 是同一路流的两种写法。
 * 抓包实测：m3u8 里给的是带 ipcdn, 的形式；若解析时被截掉前缀，分片必 403。
 * 这里只「生成候选」，是否真的去试由调用方决定（避免请求爆炸）。
 */
function urlVariants(u) {
  const out = [];
  try {
    const x = new URL(u);
    const segs = x.pathname.split('/').filter(Boolean);
    if (segs[0] === 'live' && segs[1]) {
      if (segs[1].includes(',')) {
        const alt = segs.slice(); alt[1] = alt[1].split(',').pop();
        out.push({ why: `去掉 ${alt[1] !== segs[1] ? segs[1].split(',')[0] + ',' : ''}前缀`, url: withPath(u, alt) });
      } else {
        const alt = segs.slice(); alt[1] = 'ipcdn,' + alt[1];
        out.push({ why: '补 ipcdn, 前缀', url: withPath(u, alt) });
      }
    }
  } catch (_) { /* 非标准 URL 不生成变体 */ }
  return out;
}


const peekBody = (s, n = 400) => {
  const t = String(s == null ? '' : s);
  if (!t) return '(空)';
  if (LOG.full) return t.replace(/\s+/g, ' ');
  return trunc(t, n);
};

/**
 * 调一个业务接口：自动签名 / 注入 token / 失败重试 / 完整审计日志 / 指标记录
 *
 * opt
 *   purpose   中文用途（日志块标题）
 *   tag       短标签（[tree] / [col28] / [item#1]）
 *   retries   重试次数
 *   silent    完全静默（调用方自行渲染，如认证自检）
 *   view      (json) => { title, cols, rows, addrs, lines, summaryLine }
 *   summary   (json) => string   常规行摘要
 */
async function apiCall(ctx, p, params = {}, opt = {}) {
  const {
    retries = 3, tag = '', purpose = '', summary = null, view = null,
    allowRetryCode = true, silent = false, method = 'POST', cat = 'page', noToken = false,
  } = opt;
  const t0 = Date.now();
  const pathName = p;
  let lastErr = '', last = null, lastReq = {};
  const retryLog = [];

  for (let attempt = 1; attempt <= retries; attempt++) {
    const pairs = Object.entries(params);
    if (!noToken && ctx.token && !('token' in params)) pairs.push(['token', ctx.token]);
    const body = canon(pairs);
    const url = API + pathName;
    const ts = Date.now();
    const plain = plainApi(url, body, ts);
    const sign = aesSign(plain);
    const headers = {
      'Content-Type': 'application/x-www-form-urlencoded; charset=utf-8',
      Accept: '*/*',
      'User-Agent': UA,
      headers: APP_VER,
      sign,
    };
    const tokVal = 'token' in params ? params.token : (ctx.token || '');
    lastReq = { url, headers, body, sign, plain, tokVal };
    const seq = (LOG.n.seq += 1);
    let json = null, txt = '', ttfb = 0, respHdrs = {};

    // ── 请求块 ──
    if (!silent) {
      LOG.head('REQ', `#${String(seq).padStart(3, '0')}  ${purpose || pathName}  ${method} ${pathName}` +
        (tag ? `  [${tag}]` : '') + (attempt > 1 ? `  ↻${attempt}/${retries}` : ''));
      LOG.raw('URL', url);
      LOG.raw('Auth', tokVal
        ? `token=${tokVal}    ${paint(`（${String(tokVal).length} 字符 · 参与签名）`, C.gray)}`
        : paint('无 token（该接口免认证，或尚未签发）', C.gray));
      LOG.headers(headers);
      LOG.raw('Body', body || paint('(空)  0B · 0 个参数', C.gray));
      if (body) LOG.line(paint(`       ${Buffer.byteLength(body)}B · ${pairs.length} 个参数（key 升序）：${pairs.map(([k]) => k).join(', ')}`, C.gray));
      if (LOG.debugMode) LOG.raw('Plain', plain, C.gray);
    }

    // 唯一网络出口：内部会先回显 curl，再发请求、登记台账
    const nr = await netFetch(method, url, headers, body, {
      timeout: ctx.timeout, cat, purpose: purpose || pathName, echo: !silent,
    });
    ttfb = nr.ttfb;
    txt = nr.text;
    respHdrs = Object.fromEntries(nr.headers);
    const res = {
      status: nr.status, bytes: Buffer.byteLength(txt), ms: nr.ms, ttfb: nr.ttfb,
      ctype: nr.headers.get('content-type') || '-',
      len: nr.headers.get('content-length') || '-',
      server: nr.headers.get('server') || '-',
      rid: nr.headers.get('x-request-id') || nr.headers.get('x-trace-id') || '',
      finalUrl: nr.finalUrl,
      error: nr.error || '',
    };
    const curl = nr.curl;
    lastReq = { url, headers, body, sign, plain, tokVal, curl };
    try { json = JSON.parse(txt); } catch (_) { /* 非 JSON */ }
    const code = json ? (json.code !== undefined ? json.code : (json.success ? 0 : -1)) : null;
    const ok = res.status === 200 && json && code === 0 && json.success !== false;
    const msg = json ? (json.msg || (json.success === false ? 'success:false' : '')) : '';
    const why = !ok ? guessReason(res, json, code, msg) : '';
    const v = ok && view && json ? view(json) : null;

    // ── 响应块 ──
    if (!silent) {
      LOG.part('Resp', `${res.status ? res.status + ' ' + httpText(res.status) : 'ERR'} · ${fmtMs(res.ms)}` +
        `（首字节 ${fmtMs(ttfb)} / 传输 ${fmtMs(Math.max(0, res.ms - ttfb))}）· ${fmtBytes(res.bytes)}` +
        ` · ${String(res.ctype || '-').split(';')[0]}`);
      LOG.part('RHdr', `content-type: ${res.ctype || '-'} · content-length: ${res.len ?? '-'}` +
        `${res.server && res.server !== '-' ? ' · server: ' + res.server : ''}` +
        `${res.rid ? ' · request-id: ' + res.rid : ''}` +
        `${res.finalUrl && res.finalUrl !== url ? ' · 最终地址 ' + res.finalUrl : ''}`);
      if (LOG.debugMode) {
        const all = Object.entries(respHdrs).map(([k, x]) => `${k}: ${x}`).join('\n');
        if (all) LOG.dbg('RHdr*', all);
      }
      if (res.error) LOG.part('Error', res.error, C.red);
      if (json) {
        const biz1 = `code=${code === null ? '-' : code}` +
          ` · success=${json.success === undefined ? '(无字段)' : json.success}` +
          ` · msg=${JSON.stringify(String(msg || ''))}`;
        const pg = [
          json.count !== undefined ? `count=${json.count}` : '',
          json.totalCount !== undefined ? `totalCount=${json.totalCount}` : '',
          json.nextCursor !== undefined ? `nextCursor=${trunc(json.nextCursor, 18)}` : '',
          json.hasnext !== undefined ? `hasnext=${json.hasnext}` : '',
        ].filter(Boolean).join(' · ');
        LOG.part('Biz', biz1 + (pg ? '\n' + pg : ''), ok ? C.green : C.red);
        summarizeData(json, !!v);
      } else {
        LOG.part('Body', peekBody(txt, 300), C.yellow);
      }
      if (v) {
        if (v.summaryLine) LOG.part('Data', v.summaryLine);
        if (v.lines && v.lines.length) v.lines.forEach((l) => LOG.text(l));
        if (v.cols && v.rows && v.rows.length) {
          LOG.part('List', `${v.title || '列表'} · 共 ${v.total || v.rows.length} 条` +
            `${v.more ? `（显示前 ${v.rows.length} 条，--debug-full 展开全部）` : ''}`);
          LOG.table(v.cols, v.rows);
          if (v.more) LOG.line(paint(`…另有 ${v.more} 条未显示（--debug-full 展开全部）`, C.gray));
        }
        if (v.addrs && v.addrs.length) {
          LOG.part('Addr', `${v.addrsTitle || '播放地址'} · ${v.addrs.length} 个（完整 URL 可直接复核）`);
          LOG.addrs(v.addrs);
          if (v.addrsNote) LOG.line(paint(`      ${v.addrsNote}`, C.gray));
        }
      }
      if (!ok) {
        LOG.part('Fail', why, C.red);
        if (LOG.debugMode && txt) LOG.dbg('Raw', peekBody(txt, 600));
      }
      LOG.end(`${ok ? '✔' : '✘'} ${res.status || 'ERR'} · ${fmtMs(res.ms)} · ${fmtBytes(res.bytes)} · ` +
        (json ? (ok ? `code:${code}` : (json.success === false ? 'success:false' : `code:${code}`)) : 'no-json') +
        (!ok ? ` · ${trunc(why, 40)}` : ''), ok ? C.green : C.red);
    }

    // ── 单行摘要（brief / quiet 模式） ──
    if (!LOG.blockOn && !silent) {
      const tagTxt = tag ? paint(`[${tag}] `, C.gray) : '';
      const line = `${tagTxt}${padE('POST ' + pathName, 34)} ${ok ? paint(String(res.status), C.green) : paint(String(res.status || '-'), C.red)}` +
        ` ${padS(fmtMs(res.ms), 7)} ${padS(fmtBytes(res.bytes), 7)}` +
        ` ${json ? (ok ? paint('code:0', C.green) : paint(json.success === false ? 'success:false' : `code:${code}`, C.red)) : paint('no-json', C.yellow)}` +
        (summary ? `  ${paint(summary(json), C.gray)}` : '') + (ok ? '' : paint('  ' + trunc(msg || res.error || '', 40), C.red));
      if (ok) LOG.row('REQ', line, C.blue); else LOG.err(line);
    }

    LOG.record({
      phase: 'api', seq, purpose, tag, path: pathName, url, method,
      reqHeaders: headers, reqBody: body, curl,
      status: res.status, ms: res.ms, ttfb, bytes: res.bytes, ctype: res.ctype || '',
      code, success: json ? json.success : null, msg: String(msg || ''),
      verdict: why, attempt,
      respHeaders: respHdrs, respBody: txt.slice(0, 4000),
      list: v && v.rows ? v.rows : null,
      addrs: v && v.addrs ? v.addrs : null,
      dataKeys: json && json.data ? (Array.isArray(json.data) ? `array(${json.data.length})` : 'object') : '-',
    });
    ctx.stats.addReq({
      path: pathName, ok, bytes: res.bytes, ms: res.ms, ttfb: res.ttfb,
      code: json ? (json.success === false ? 'success:false' : code) : `http:${res.status}`,
      group: tag === 'auth' ? 'auth' : 'biz',
    });
    LOG.n.req++; ok ? LOG.n.ok++ : LOG.n.fail++; LOG.n.bytes += res.bytes;

    if (ok) {
      return {
        json, txt, ms: Date.now() - t0, attempt, status: res.status,
        bytes: res.bytes, ttfb: res.ttfb, ctype: res.ctype, code,
        sign, plain, url, reqHeaders: headers, reqBody: body, respHeaders: respHdrs, view: v, curl,
      };
    }

    retryLog.push(`${attempt}/${retries} ${res.status || 'ERR'} ${fmtMs(res.ms)} ${trunc(why, 30)}`);

    // token 失效 → 换一个再试
    if (json && code === 400 && /重新登录/.test(msg) && attempt === 1) {
      LOG.warn('token 失效（code:400 重新登录），重新申请游客 token…');
      const t = await ctx.refreshToken({ silent });
      if (t) continue;
    }
    lastErr = why || msg || res.error || `HTTP ${res.status}`;
    if (!allowRetryCode) break;
    // 确定性的业务拒绝（参数错误 / 无权限）重试也不会变，直接停
    const fatal = /无权限|不存在|已下架|已删除/.test(msg || '');
    if (fatal) { if (!silent) LOG.warn(`  ↳ ${pathName} 业务拒绝「${msg}」，不重试`); break; }
    if (attempt < retries) {
      const back = Math.round(300 * attempt + Math.random() * 300);
      if (!silent) LOG.row('RETRY', `${pathName} 第 ${attempt}/${retries} 次失败（${trunc(lastErr, 34)}），${back}ms 后重试`, C.yellow);
      await sleep(back);
    }
    last = { json, txt, status: res.status, code, msg: String(msg || ''), why: lastErr, ttfb: res.ttfb, bytes: res.bytes, respHdrs };
  }
  return {
    json: last ? last.json : null, txt: last ? last.txt : '', status: last ? last.status : 0,
    code: last ? last.code : null, msg: last ? last.msg : '', reason: lastErr,
    error: lastErr, ms: Date.now() - t0, attempt: retries, failed: true, retryLog,
    bytes: last ? last.bytes : 0, ttfb: last ? last.ttfb : 0,
    url: lastReq.url || '', reqHeaders: lastReq.headers || {}, reqBody: lastReq.body || '',
    sign: lastReq.sign || '', plain: lastReq.plain || '', curl: lastReq.curl || '',
    respHeaders: last ? last.respHdrs || {} : {},
  };
}

const httpText = (s) => ({
  200: 'OK', 201: 'Created', 204: 'No Content', 206: 'Partial Content',
  301: 'Moved', 302: 'Found', 304: 'Not Modified',
  400: 'Bad Request', 401: 'Unauthorized', 403: 'Forbidden', 404: 'Not Found',
  405: 'Method Not Allowed', 429: 'Too Many Requests', 500: 'Server Error',
  502: 'Bad Gateway', 503: 'Unavailable', 504: 'Gateway Timeout',
}[s] || '');

/** 把 data 里的标量字段摊平打印，避免只看到 "object" */
function summarizeData(json, hasView = false) {
  const d = json.data;
  if (d === null || d === undefined) { LOG.line(paint('      data: null', C.gray)); return; }
  if (Array.isArray(d)) {
    if (!hasView) LOG.part('Data', `数组 ${d.length} 条`);
    return;
  }
  if (typeof d !== 'object') { LOG.part('Data', `${typeof d}: ${JSON.stringify(d)}`, C.yellow); return; }
  const flat = [];
  const nested = [];
  for (const [k, val] of Object.entries(d)) {
    if (val === null || val === '') continue;
    if (typeof val === 'object') {
      nested.push(`${k}${Array.isArray(val) ? `[${val.length}]` : '{}'}`);
    } else if (flat.length < 12 && !hasView) {
      flat.push(`${k}=${trunc(val, 24)}`);
    }
  }
  if (flat.length) {
    for (let i = 0; i < flat.length; i += 4) {
      const chunk = flat.slice(i, i + 4).join('  ');
      i === 0 ? LOG.part('Data', chunk) : LOG.line(' '.repeat(7) + chunk);
    }
  }
  if (nested.length) {
    LOG.line(paint(padE('Fields', 7) + nested.slice(0, 12).join('  '), C.gray));
  }
}

/** 失败归因：把「HTTP 失败」与「业务拒绝」分开 */
function guessReason(res, json, code, msg) {
  if (res.status === 0) {
    if (/timeout|ETIMEDOUT|UND_ERR/i.test(res.error || '')) return `连接超时/无响应（${res.error}）`;
    return `网络不可达（${res.error || 'unknown'}）`;
  }
  if (res.status !== 200) {
    if (res.status === 403) return 'HTTP 403 被拒（WAF / 出口 IP 风控）';
    if (res.status === 429) return 'HTTP 429 触发限流';
    if (res.status >= 500) return `HTTP ${res.status} 服务端错误`;
    return `HTTP ${res.status} ${httpText(res.status)}`.trim();
  }
  if (!json) return `响应非 JSON（网关/错误页，${res.bytes}B）`;
  if (code === 400) return `业务拒绝 code:400 ${msg || ''}`.trim();
  if (code === 500) return `业务异常 code:500 ${msg || ''}`.trim();
  if (json.success === false) return `业务拒绝 success:false ${msg || ''}`.trim();
  return `code:${code} ${msg || ''}`.trim();
}

// ───────────────────────────── token ─────────────────────────────
function loadCachedToken(maxAgeDays = 7) {
  try {
    const j = JSON.parse(fs.readFileSync(TOKEN_CACHE, 'utf8'));
    if (!j.token) return null;
    const ageDays = (Date.now() / 1000 - (j.saved_at || 0)) / 86400;
    if (ageDays > maxAgeDays) return null;
    return { token: j.token, ageDays, savedAt: j.saved_at_h || new Date((j.saved_at || 0) * 1000).toLocaleString('zh-CN', { hour12: false }) };
  } catch { return null; }
}
function saveCachedToken(t) {
  try {
    fs.writeFileSync(TOKEN_CACHE, JSON.stringify({
      token: t, saved_at: Date.now() / 1000,
      saved_at_h: new Date().toLocaleString('zh-CN', { hour12: false }),
    }, null, 2), { mode: 0o600 });
  } catch (_) { /* 落盘失败不影响主流程 */ }
}

/** 最小 ZIP 读取（stored / deflate），用于直接吃 .har.zip */
function unzipFirst(buf, re) {
  const sig = Buffer.from('PK\x03\x04', 'latin1');
  let i = 0;
  while ((i = buf.indexOf(sig, i)) >= 0) {
    const method = buf.readUInt16LE(i + 8);
    const csize = buf.readUInt32LE(i + 18);
    const nlen = buf.readUInt16LE(i + 26), elen = buf.readUInt16LE(i + 28);
    const name = buf.slice(i + 30, i + 30 + nlen).toString('utf8');
    const dstart = i + 30 + nlen + elen;
    const data = buf.slice(dstart, dstart + csize);
    if (re.test(name)) {
      try {
        if (method === 0) return data;
        if (method === 8) return zlib.inflateRawSync(data);
      } catch (_) { /* 坏条目继续找下一条 */ }
    }
    i = dstart + csize;
  }
  return null;
}

/** 从 HAR / HAR.zip 里取现成 token：重装后建号受限时最快的救急方式 */
function tokenFromHar(file) {
  let buf = fs.readFileSync(file);
  if (buf.slice(0, 2).toString('latin1') === 'PK') {
    const inner = unzipFirst(buf, /\.har$/i) || unzipFirst(buf, /./);
    if (!inner) throw new Error('zip 内未找到 .har 文件');
    buf = inner;
  }
  const j = JSON.parse(buf.toString('utf8'));
  const cnt = new Map();
  for (const e of (j.log && j.log.entries) || []) {
    const txt = (e.request && e.request.postData && e.request.postData.text) || '';
    const url = (e.request && e.request.url) || '';
    const m = txt.match(/(?:^|&)token=([^&]+)/) || url.match(/[?&]token=([^&]+)/);
    if (!m) continue;
    let t = m[1];
    try { t = decodeURIComponent(t); } catch (_) { /* 原样 */ }
    if (t.length >= 40) cnt.set(t, (cnt.get(t) || 0) + 1);
  }
  const best = [...cnt.entries()].sort((a, b) => b[1] - a[1])[0];
  return best ? { token: best[0], used: best[1], total: cnt.size } : null;
}

/** 申请游客账号：失败退避重试；每次尝试都完整回显请求与响应 */
async function fetchVisitor(ctx, tries = 8, { silentHead = true } = {}) {
  let delay = 2000;
  const fails = [];
  if (tries > 1) LOG.subtitle(`申请游客 token（最多 ${tries} 次，退避 2s→20s）`);
  for (let i = 1; i <= tries; i++) {
    const seq = (LOG.n.seq += 1);
    const url = API + '/web/user/getVisitor';
    const ts = Date.now();
    const sign = aesSign(plainApi(url, '', ts));
    const headers = {
      'Content-Type': 'application/x-www-form-urlencoded; charset=utf-8',
      Accept: '*/*', 'User-Agent': UA, headers: APP_VER, sign,
    };
    const plain = plainApi(url, '', ts);
    // 完整审计块（先出请求，再出响应；curl 由 netFetch 在发出前回显）
    LOG.head('TOKEN', `#${String(seq).padStart(3, '0')}  签发游客账号  POST /web/user/getVisitor` +
      `${tries > 1 ? `  第 ${i}/${tries} 次` : ''}`);
    LOG.raw('URL', url);
    LOG.part('Auth', '无 token · 该接口即为 token 签发源（空 body、无 Cookie、无设备头）');
    LOG.headers(headers);
    LOG.part('Body', '(空)  0B');
    if (LOG.debugMode) LOG.raw('Plain', plain, C.gray);

    const nr = await netFetch('POST', url, headers, '', {
      timeout: ctx.timeout, cat: 'token', purpose: `token 签发 · getVisitor 第 ${i} 次`,
    });
    const status = nr.status, txt = nr.text, respHdrs = Object.fromEntries(nr.headers);
    const ttfb = nr.ttfb, ms = nr.ms, err = nr.error;
    let j = null;
    try { j = JSON.parse(txt); } catch (_) { /* 非 JSON */ }
    const d = j && j.data;
    const okToken = !!(d && typeof d === 'object' && d.token);

    LOG.part('Resp', `${status || 'ERR'} · ${fmtMs(ms)}（首字节 ${fmtMs(ttfb)}）· ${fmtBytes(Buffer.byteLength(txt))}` +
      ` · ${(respHdrs['content-type'] || '-').split(';')[0]}`);
    LOG.part('RHdr', Object.entries(respHdrs).slice(0, 4).map(([k, v]) => `${k}: ${v}`).join(' · ') || '-');
    if (LOG.debugMode) {
      LOG.dbg('RHdr*', Object.entries(respHdrs).map(([k, v]) => `${k}: ${v}`).join('\n'));
    }
    if (err) LOG.part('Error', err, C.red);
    LOG.part('Raw', txt ? peekBody(txt, 300) : '(空响应体)', okToken ? C.white : C.yellow);
    if (j) {
      LOG.part('Biz', `code=${j.code} · success=${j.success} · msg=${JSON.stringify(String(j.msg || ''))}` +
        ` · data=${typeof d === 'object' ? 'object' : JSON.stringify(d)}`, okToken ? C.green : C.red);
    }
    if (okToken) {
      LOG.end(`✔ 签发成功  id=${d.id}  token=${d.token}  （${String(d.token).length} 字符）`, C.green);
      LOG.record({
        phase: 'token', seq, path: '/web/user/getVisitor', url, reqHeaders: headers, reqBody: '',
        status, ms, ttfb, bytes: Buffer.byteLength(txt), respBody: txt.slice(0, 2000),
        respHeaders: respHdrs, token: d.token, userId: d.id, ok: true, curl: nr.curl,
      });
      ctx.stats.addReq({ path: '/web/user/getVisitor', ok: true, bytes: Buffer.byteLength(txt), ms, ttfb, code: j.code, group: 'auth' });
      return d.token;
    }

    const why = (j && (j.msg || (typeof d === 'string' ? d : ''))) || err || '未知';
    fails.push({ i, why, ms, status, code: j && j.code, body: txt });
    LOG.end(`✘ 未签发  HTTP ${status || 'ERR'} · code=${j ? j.code : '-'} · ${trunc(why, 30)}` +
      `  →  ${tries > 1 && i < tries ? Math.round(delay / 1000) + 's 后重试' : '不再重试'}`, C.red);
    LOG.record({
      phase: 'token', seq, path: '/web/user/getVisitor', url, reqHeaders: headers, reqBody: '',
      status, ms, ttfb, bytes: Buffer.byteLength(txt), respBody: txt.slice(0, 2000),
      respHeaders: respHdrs, code: j ? j.code : null, msg: String(why), verdict: '未签发', ok: false,
      curl: nr.curl,
    });
    ctx.stats.addReq({ path: '/web/user/getVisitor', ok: false, bytes: Buffer.byteLength(txt), ms, ttfb, code: j ? 'success:false' : `http:${status}`, group: 'auth' });

    if (i < tries) { await sleep(delay); delay = Math.min(delay * 1.7, 20000); }
  }

  // 彻底失败：给出可执行的诊断
  LOG.err(`连续 ${tries} 次未取到 token`);
  const bucket = {};
  fails.forEach((f) => { bucket[f.why] = (bucket[f.why] || 0) + 1; });
  Object.entries(bucket).forEach(([k, v]) => LOG.err(`  ${padS(v, 3)}× ${k}`));
  LOG.err('  ── 判读与处置 ──');
  LOG.err('  · 响应 HTTP 200 + code:0 但 success:false、data="错误" → 服务端按出口 IP 计数建号，已触发限流');
  LOG.err('  · 处置 1：换 4G / 换 Wi-Fi 重跑（最有效）');
  LOG.err('  · 处置 2：--token "<值>"  直接用现有 token，绕开建号');
  LOG.err('  · 处置 3：--token-from-har <har 或 har.zip>  从抓包取现成 token');
  return null;
}

/**
 * 认证链路自检
 *   ① 现有 token 是否可用（轻量接口 /version/getNewsVersion 校验）
 *   ② getVisitor 是否还能签发（兜底能力）—— 复用缓存 token 时同样探测
 */
async function verifyAuth(ctx, opt = {}) {
  const { probeIssue = true } = opt;
  const rec = { source: ctx.tokenSource, token: ctx.token, valid: null, validMs: 0, issue: null };
  const brief = !LOG.blockOn;
  if (!brief) LOG.title('认证链路自检');

  // ① 现有 token
  if (ctx.token) {
    const r = await apiCall(ctx, '/version/getNewsVersion', { type: 2, version: APP_VER }, {
      retries: 1, silent: true, tag: 'auth', purpose: 'token 有效性校验', cat: 'verify',
    });
    const ok = !!(r.json && r.code === 0 && r.json.success !== false);
    rec.valid = ok; rec.validMs = r.ms || 0;
    const seq = LOG.n.seq;
    LOG.head('AUTH', `#${String(seq).padStart(3, '0')}  ① 现有 token 有效性  POST /version/getNewsVersion`, ok ? C.green : C.red);
    LOG.raw('URL', r.url || API + '/version/getNewsVersion');
    LOG.raw('Auth', `token=${ctx.token}    ${paint(`（${String(ctx.token).length} 字符 · 来源：${ctx.tokenSource}）`, C.gray)}`);
    LOG.headers(r.reqHeaders || {});
    LOG.part('Body', r.reqBody || '(空)');
    LOG.curlEcho(r.curl);
    if (LOG.debugMode) LOG.raw('Plain', r.plain || '-', C.gray);
    LOG.part('Resp', `${r.status || 'ERR'} · ${fmtMs(r.ms || 0)} · ${fmtBytes(r.bytes || 0)} · code=${r.code}`);
    LOG.part('Raw', peekBody(r.txt || '', 200));
    LOG.end(`${ok ? '✔ token 可用' : '✘ token 失效'} · ${fmtMs(r.ms || 0)}`, ok ? C.green : C.red);
    ctx.stats.check('token 复用', ok, ok ? `缓存 token 有效（${fmtMs(r.ms || 0)}）` : '缓存 token 已失效');
    if (brief) LOG.info(`① 现有 token ${ok ? '可用' : '失效'} · POST /version/getNewsVersion · ${r.status} · ${fmtMs(r.ms || 0)}`);
  } else {
    LOG.info('① 现有 token：无（首次运行或已指定 --no-cache）');
    ctx.stats.check('token 复用', false, '无缓存 token 可复用');
  }

  // ② 签发兜底
  if (!probeIssue) { LOG.info('② 签发兜底：已按 --no-probe 跳过'); return rec; }
  const g = await apiCall(ctx, '/web/user/getVisitor', {}, {
    retries: 1, silent: true, tag: 'auth', purpose: '签发兜底探测', cat: 'token', noToken: true,
  });
  const d = g.json && g.json.data;
  const canIssue = !!(d && typeof d === 'object' && d.token);
  rec.issue = { ok: canIssue, ms: g.ms || 0, id: canIssue ? d.id : null, token: canIssue ? d.token : null, raw: g.txt };
  const seq2 = LOG.n.seq;
  LOG.head('AUTH', `#${String(seq2).padStart(3, '0')}  ② 签发兜底能力  POST /web/user/getVisitor`, canIssue ? C.green : C.red);
  LOG.raw('URL', g.url || API + '/web/user/getVisitor');
  LOG.part('Auth', '无 token · 该接口为签发源（空 body / 无 Cookie / 无设备头）');
  LOG.headers(g.reqHeaders || {});
  LOG.part('Body', '(空)  0B');
  LOG.curlEcho(g.curl);
  if (LOG.debugMode) LOG.raw('Plain', g.plain || '-', C.gray);
  LOG.part('Resp', `${g.status || 'ERR'} · ${fmtMs(g.ms || 0)} · ${fmtBytes(g.bytes || 0)}`);
  LOG.part('Raw', peekBody(g.txt || '', 200), canIssue ? C.white : C.yellow);
  if (g.json) {
    LOG.part('Biz', `code=${g.json.code} · success=${g.json.success} · msg=${JSON.stringify(String(g.json.msg || ''))}`,
      canIssue ? C.green : C.red);
  }
  if (canIssue) {
    LOG.end(`✔ 可签发 · 新游客号 id=${d.id} · 本次${rec.valid ? '不切换（沿用缓存）' : '已切换'}`, C.green);
    ctx.stats.check('签发兜底', true, `getVisitor 可用（id=${d.id}，${fmtMs(g.ms || 0)}）`);
    if (!rec.valid) { ctx.token = d.token; rec.token = d.token; ctx.tokenSource = 'getVisitor 现签'; saveCachedToken(d.token); }
  } else {
    LOG.end(`✘ 不可签发 · ${trunc(g.reason || '未知', 40)}  →  兜底链路依赖换网络`, C.red);
    ctx.stats.check('签发兜底', false, `getVisitor 拒绝：${trunc(g.reason || '', 30)}`);
  }
  if (brief) {
    LOG.info(`② 签发兜底 ${canIssue ? '可签发 id=' + d.id : '不可用：' + trunc(g.reason || '', 30)}` +
      ` · POST /web/user/getVisitor · ${g.status} · ${fmtMs(g.ms || 0)}`);
  }
  return rec;
}


// ═══════════════════════════ 视图层（响应 → 面向内容的表格/清单） ═══════════════════════════
const arr = (x) => (Array.isArray(x) ? x : x ? [x] : []);
const baseName = (u) => String(u || '').split('?')[0].split('/').pop() || 'x';
const nmOf = (x) => (typeof x === 'string' ? x : (x && (x.name || x.title)) || '');
const tagsOf = (m) => arr(m && m.tags).map(nmOf).filter(Boolean);
const DEF_RANK = { OD: 5, HD: 4, SD: 3, LD: 2 };

/** 取最高清的一档点播地址 */
const pickBestVod = (av) => {
  const infos = arr(av && av.playInfos).filter((p) => p && p.playURL);
  if (!infos.length) return null;
  return infos.slice().sort((a, b) =>
    (DEF_RANK[b.definition] || 0) - (DEF_RANK[a.definition] || 0) ||
    (Number(b.bitrate) || 0) - (Number(a.bitrate) || 0))[0];
};
const vodUrl = (pi) =>
  pi.playURL + (pi.playURL.includes('?') ? '&' : '?') + 'sign=' + encodeURIComponent(signVod(baseName(pi.playURL)));
/** 年份：优先源片 creationTime，其次 ctime */
const yearOf = (m) => {
  const mz = m && m.aliVodInfo && m.aliVodInfo.mezzanine;
  const t = (mz && mz.creationTime) || '';
  if (t) return String(t).slice(0, 4);
  const c = Number(m && m.ctime);
  return c > 1e11 ? new Date(c).getFullYear() : '-';
};
/** 影片类型判定：type=2 → 多集（电视剧/动画剧集），其余按单集（电影/短片） */
const kindOf = (m) => (Number(m && m.type) === 2 ? '电视剧' : '电影');

/** 栏目树 → 表格 */
const viewColumns = (pid, section) => (j) => {
  const rows = arr(j.data).map((c, i) => ({
    i: i + 1, id: c.id, title: c.title || '(无标题)', type: c.type ?? '-',
    kind: c.type === 1 ? '电视台' : c.type === 2 ? '电台' : '内容栏目',
    count: c.count ?? 0, total: c.typeSubjectCount ?? c.num ?? 0,
  }));
  return {
    summaryLine: `栏目 ${rows.length} 个（pid=${pid} · section=${section}）· 电视台 ${rows.filter((r) => r.type === 1).length}` +
      ` / 电台 ${rows.filter((r) => r.type === 2).length} / 内容 ${rows.filter((r) => r.type === 0).length}`,
    title: `栏目列表（pid=${pid} · section=${section}）`,
    cols: [
      { k: 'i', label: '#', w: 3, right: true },
      { k: 'id', label: 'id', w: 5, right: true },
      { k: 'title', label: '栏目', w: 18 },
      { k: 'type', label: 'type', w: 4, right: true },
      { k: 'kind', label: '形态', w: 8 },
      { k: 'count', label: '子项', w: 5, right: true },
      { k: 'total', label: '条目数', w: 7, right: true },
    ],
    rows,
  };
};

/**
 * 直播频道列表 → 表格 + 频道地址
 * 数据源：/column/getColumnAllPager 的 item.mediaAsset（频道本身就是一个 mediaAsset，type=5）
 */
const viewChannels = (board) => (j) => {
  const rows = [], channels = [], addrs = [];
  arr(j.data).forEach((it, i) => {
    const m = it.mediaAsset || it.subject || {};
    const url = String(m.url || '');
    const code = (url.match(/[?&]code=([^&?]+)/) || [])[1] || '';
    const form = /geHuaLive/i.test(url) ? 'geHuaLive' : /\.m3u8(\?|$)/i.test(url) ? 'm3u8' : url ? '直链' : '—';
    rows.push({
      i: i + 1, id: m.id ?? it.typeId ?? '-', title: m.title || it.title || '(无标题)',
      code: code || '-', form, cover: m.cover ? trunc(baseName(m.cover), 22) : '—',
    });
    if (url) {
      channels.push({ id: m.id, title: m.title || `频道${i + 1}`, url, cover: m.cover || '', code, form });
      addrs.push({
        kind: 'live', label: m.title || `频道${i + 1}`, url,
        note: `code=${code || '-'}  · 封面 ${m.cover || '—'}`,
      });
    }
  });
  return {
    summaryLine: `频道 ${rows.length} 个 · 有播放地址 ${addrs.length} 个` +
      ` · 形态 ${[...new Set(rows.map((r) => r.form))].join('/') || '—'}`,
    title: `频道列表（${board.title}）`,
    cols: [
      { k: 'i', label: '#', w: 3, right: true },
      { k: 'id', label: 'id', w: 6, right: true },
      { k: 'title', label: '频道名称', w: 22 },
      { k: 'code', label: '编码', w: 8 },
      { k: 'form', label: '地址形态', w: 10 },
      { k: 'cover', label: '封面图', w: 24 },
    ],
    rows,
    channels,
    addrs: addrs.length ? addrs : null,
    addrsTitle: '频道播放地址（完整 URL，可直接复核）',
  };
};

/** 列表条目展开：type=2 是「专题/播放列表」，影片在 subject.mediaAssets 里 */
function expandList(data) {
  const out = [];
  for (const it of arr(data)) {
    const m = it.mediaAsset;
    if (m && m.id) { out.push({ a: m, group: '' , from: 'mediaAsset' }); continue; }
    const s = it.subject;
    if (!s) continue;
    const eps = arr(s.mediaAssets);
    if (eps.length) eps.forEach((x) => out.push({ a: x, group: s.title || '', from: 'subject' }));
    else out.push({ a: { ...s, __noAsset: true }, group: '', from: 'subject' });
  }
  return out;
}

/**
 * 影视列表 → 表格（电影 / 电视剧分开计数）+ 每个影片的最优地址
 * 数据源：/column/getColumnAllPager 或 /subject/getSubjectPager
 */
const EP_NAME = /^第\s*\d+\s*[集话期篇]|^\d+$/;
const viewVodList = (board) => (j) => {
  const rows = [], addrs = [], assets = [];
  const groups = new Set();
  expandList(j.data).forEach(({ a, group }, i) => {
    const isSeries = Number(a.type) === 2;
    const inGroup = !!group && group !== a.title;
    const isEp = inGroup && EP_NAME.test(String(a.title || '').trim());
    const kind = isSeries ? '电视剧' : isEp ? '剧集' : '电影';
    const eps = isSeries ? (arr(a.items).length || Number(a.itemCount) || '?') : 1;
    const best = pickBestVod(a.aliVodInfo);
    if (inGroup) groups.add(group);
    rows.push({
      i: i + 1, name: a.title || '(无标题)', kind,
      eps: isSeries ? eps : isEp ? '-' : 1,
      dur: fmtDur(a.duration || (a.aliVodInfo && a.aliVodInfo.mezzanine && a.aliVodInfo.mezzanine.duration)),
      size: a.aliVodInfo && a.aliVodInfo.mezzanine ? fmtBytes(a.aliVodInfo.mezzanine.size) : '—',
      group: inGroup ? trunc(group, 12) : '—',
    });
    if (!a.__noAsset) assets.push({ a, group, kind, eps });
    // 单片：直接给最优地址；多集：地址在剧集里，这里只标注
    const mz = a.aliVodInfo && a.aliVodInfo.mezzanine;
    const srcLine = mz
      ? `源片 ${trunc(mz.fileName || '-', 34)} · videoId=${a.aliVodInfo.videoId || '-'}` +
        ` · ${mz.creationTime || '-'} · ${mz.width}×${mz.height} · ${mz.fps || '-'}fps · ${fmtBytes(mz.size)}`
      : '';
    if (best) {
      addrs.push({
        kind: 'vod', label: trunc(a.title || '', 22), url: vodUrl(best),
        // 分组元数据（服务端原生）：kind=电影/电视剧/剧集，group=所属专题/剧名，board=栏目名
        // 供 --export 生成按剧名/栏目分组的播放列表；截断只影响展示，这里用原文。
        vk: kind, vg: inGroup ? group : '', vb: board.title || '',
        note: [`${kind} · ${best.definition || '-'} ${best.format || ''} ` +
          `${best.width || '?'}×${best.height || '?'} · ${Number(best.bitrate || 0).toFixed(0)}kbps · sign= 已附加`,
        srcLine].filter(Boolean),
      });
    } else if (a.url && !isSeries) {
      addrs.push({
        kind: 'mirror', label: trunc(a.title || '', 22), url: a.url,
        note: `镜像 ${baseName(a.url)} · 需请求头 sign=${signFile(baseName(a.url))}`,
      });
    } else if (isSeries) {
      addrs.push({
        kind: 'series', label: trunc(a.title || '', 22), url: `（${eps} 集，逐集地址见剧集清单 id=${a.id}）`,
        note: `${kind} · 顶层无点播地址，需 /mediaasset/load?id=${a.id} 取 items[]`,
      });
    }
  });
  const cnt = (k) => rows.filter((r) => r.kind === k).length;
  return {
    summaryLine: `影片 ${rows.length} 条 · 电影 ${cnt('电影')} · 电视剧 ${cnt('电视剧')}` +
      ` · 专题内剧集 ${cnt('剧集')}` + (groups.size ? ` · 专题 ${groups.size} 个` : '') +
      ` · 有地址 ${addrs.filter((x) => x.kind !== 'series').length} 个`,
    title: `影视列表（${board.parent ? board.parent + ' › ' : ''}${board.title}）`,
    cols: [
      { k: 'i', label: '#', w: 3, right: true },
      { k: 'name', label: '影片名称', w: 22 },
      { k: 'kind', label: '类型', w: 6 },
      { k: 'eps', label: '集数', w: 4, right: true },
      { k: 'dur', label: '时长', w: 7, right: true },
      { k: 'group', label: '所属专题', w: 14 },
      { k: 'size', label: '体积', w: 9, right: true },
    ],
    rows,
    assets,
    addrs: addrs.length ? addrs : null,
    addrsTitle: '影片播放地址（完整 URL + 认证参数）',
  };
};

/**
 * 影片详情
 *   电影（type=1）：源片信息 + 全部码率档位地址
 *   电视剧（type=2）：剧集清单（每集标题/时长/id）+ 每集最优地址
 */
const viewVodAsset = (meta) => (j) => {
  const d = (j && j.data) || {};
  const isSeries = Number(d.type) === 2 || arr(d.items).length > 1;
  const eps = arr(d.items);
  const mz = d.aliVodInfo && d.aliVodInfo.mezzanine;
  const lines = [], addrs = [];
  const region = [d.province, d.city].map(nmOf).filter(Boolean).join('/');

  lines.push(paint(`影片  ${d.title || '(无标题)'}`, C.bold) +
    `   ${isSeries ? paint('电视剧', C.magenta) : paint('电影', C.blue)}` +
    `   id=${d.id}  type=${d.type ?? '-'}${d.subid ? '  subid=' + d.subid : ''}` +
    `${eps.length ? '  剧集 ' + eps.length + ' 集' : ''}` +
    `  时长 ${fmtDur(d.duration)}` +
    `${region ? '  ' + region : ''}`);
  if (meta && meta.group) lines.push(paint(`专题  ${meta.group}   （栏目列表里的播放列表）`, C.gray));
  if (d.desc) lines.push(paint(`简介  ${trunc(d.desc, 76)}`, C.gray));
  const tg = tagsOf(d);
  if (tg.length) lines.push(paint(`标签  ${tg.join(' / ')}`, C.gray));
  if (d.aliVodInfo) {
    lines.push(paint(`视频  videoId=${d.aliVodInfo.videoId || '-'}` +
      `${mz ? `  源片 ${mz.fileName || '-'}` : ''}` +
      `${mz ? `  ${mz.width}×${mz.height} · ${mz.fps || '-'}fps · ${fmtBytes(mz.size)}` : ''}` +
      `${mz && mz.creationTime ? '  ' + mz.creationTime : ''}`, C.gray));
    if (mz && mz.fileURL) lines.push(paint(`源址  ${mz.fileURL}`, C.gray));
  }

  if (isSeries) {
    // 剧集清单（表格）
    const cap = LOG.full ? eps.length : EP_CAP;
    const rows = eps.slice(0, cap).map((e, i) => {
      const b = pickBestVod(e.aliVodInfo);
      return {
        i: e.indexNum || i + 1, title: e.title || e.titleFull || `第${i + 1}集`,
        dur: fmtDur(e.duration), id: e.id ?? '-',
        def: b ? b.definition || '-' : e.url ? '镜像' : '—',
      };
    });
    // 地址：每集取最优（与表格同批，超出部分 --debug-full 展开）
    eps.slice(0, cap).forEach((e, i) => {
      const b = pickBestVod(e.aliVodInfo);
      const label = `第${e.indexNum || i + 1}集 ${trunc(e.title || '', 14)}`;
      if (b) {
        const emz = e.aliVodInfo && e.aliVodInfo.mezzanine;
        addrs.push({
          kind: 'vod', label, url: vodUrl(b),
          // 分组元数据：电视剧按剧名 d.title 归组
          vk: '电视剧', vg: d.title || '', vb: (meta && meta.group) || '',
          note: `${b.definition || '-'} ${b.width || '?'}×${b.height || '?'} · ${Number(b.bitrate || 0).toFixed(0)}kbps` +
            ` · ${fmtDur(e.duration)}` +
            (emz ? ` · 源片 ${trunc(emz.fileName || '-', 30)} · ${emz.creationTime || '-'}` : '') +
            ` · sign= 已附加`,
        });
      }
      else if (e.url) addrs.push({ kind: 'mirror', label, url: e.url, note: `镜像 · 需头 sign=${signFile(baseName(e.url))}` });
    });
    return {
      summaryLine: `电视剧 · ${eps.length} 集 · 可播地址 ${addrs.length} 个`,
      lines,
      cols: [
        { k: 'i', label: '集', w: 4, right: true },
        { k: 'title', label: '剧集标题', w: 34 },
        { k: 'dur', label: '时长', w: 8, right: true },
        { k: 'def', label: '清晰', w: 6 },
        { k: 'id', label: 'id', w: 9, right: true },
      ],
      rows,
      more: eps.length > cap ? eps.length - cap : 0,
      title: `剧集清单（${eps.length} 集）`,
      total: eps.length,
      addrs: addrs.length ? addrs : null,
      addrsTitle: '每集播放地址（完整 URL + sign=）',
      addrsNote: eps.length > cap ? `另有 ${eps.length - cap} 集地址未列（--debug-full 展开）` : '',
    };
  }

  // 电影：全部码率档位
  arr(d.aliVodInfo && d.aliVodInfo.playInfos).forEach((pi) => {
    if (!pi.playURL) return;
    addrs.push({
      kind: 'vod', label: `${pi.definition || '-'} ${pi.format || ''}`,
      url: vodUrl(pi),
      note: `${pi.width || '?'}×${pi.height || '?'} · ${Number(pi.bitrate || 0).toFixed(0)}kbps · ` +
        `${fmtBytes(pi.size)} · ${fmtDur(pi.duration)} · ${pi.creationTime || ''}`,
    });
  });
  if (d.url) {
    addrs.push({ kind: 'mirror', label: 'storage 镜像', url: d.url, note: `需请求头 sign=${signFile(baseName(d.url))}` });
  }
  return {
    summaryLine: `电影 · ${addrs.length} 个播放地址` +
      (addrs.length ? '（' + arr(d.aliVodInfo && d.aliVodInfo.playInfos).map((x) => x.definition).join('/') + '）' : ''),
    lines,
    addrs: addrs.length ? addrs : null,
    addrsTitle: '全部码率档位（完整 URL + sign=）',
  };
};
// 剧集表格一次最多展示多少行（默认 30，--debug-full 全展开）
let EP_CAP = 30;

// ═══════════════════════════ 探索 & 分页 ═══════════════════════════
const PAGE_SIZE = 18;          // 服务端单页上限（实测 18 可用，更大也接受）
const HARD_MAX_PAGES = 200;    // 单板块硬上限，防止 nextCursor 异常导致死循环

async function getColumns(ctx, pid, section) {
  const r = await apiCall(ctx, '/column/getAllList', { pid, section }, {
    tag: 'tree', cat: 'tree', purpose: `栏目树 pid=${pid} section=${section}`,
    view: viewColumns(pid, section),
    summary: (j) => {
      const d = arr(j.data);
      return d.length + ' 个栏目：' + d.slice(0, 5).map((c) => c.title).join(' / ') + (d.length > 5 ? ' …' : '');
    },
  });
  return arr(r.json && r.json.data);
}

/** 专题列表（光影岁月一类栏目下的「播放列表」）→ 只列专题名，不展开影片 */
const viewSubjects = (parent) => (j) => {
  const rows = arr(j.data)
    .filter((it) => it.subject && it.subject.id)
    .map((it, i) => ({
      i: i + 1, title: it.subject.title || '(无标题)', sid: it.subject.id,
      n: arr(it.subject.mediaAssets).length, count: it.subject.count ?? 0,
      url: it.subject.url || '—', hid: it.subject.hideSub ?? '-',
    }));
  return {
    summaryLine: `专题 ${rows.length} 个 · 首屏影片 ${rows.reduce((a, r) => a + r.n, 0)} 部`,
    title: `专题列表（${parent}）`,
    cols: [
      { k: 'i', label: '#', w: 3, right: true },
      { k: 'title', label: '专题名称', w: 20 },
      { k: 'sid', label: 'subjectId', w: 10, right: true },
      { k: 'n', label: '首屏影片', w: 8, right: true },
      { k: 'count', label: 'count', w: 6, right: true },
      { k: 'hid', label: 'hideSub', w: 8, right: true },
    ],
    rows,
  };
};

/**
 * 板块分页全量采集
 *   board = { domain:'live'|'vod', kind:'column'|'subject', id, title, parent }
 * 返回 { items, channels, assets, pages }
 */
async function collectPages(ctx, board) {
  const isSubject = board.kind === 'subject';
  const p = isSubject ? '/subject/getSubjectPager' : '/column/getColumnAllPager';
  const key = isSubject ? 'subjectId' : 'columnId';
  const items = [], channels = [], assets = [];
  let cursor = 0, page = 0;

  for (;;) {
    page += 1;
    const size = ctx.limit ? Math.min(PAGE_SIZE, Math.max(1, ctx.limit - items.length)) : PAGE_SIZE;
    const r = await apiCall(ctx, p, { [key]: board.id, cursor, size }, {
      tag: `${isSubject ? 'sub' : 'col'}${board.id}`, cat: 'page',
      purpose: `${board.domain === 'live' ? '频道列表' : '影视列表'} · ` +
        `${board.parent ? board.parent + ' › ' : ''}${board.title}  第 ${page} 页`,
      view: board.domain === 'live' ? viewChannels(board) : viewVodList(board),
      summary: (j) => `${arr(j.data).length} 条  next=${trunc(j.nextCursor, 14)}`,
    });
    if (!r.json || !r.json.data) {
      if (r.failed) LOG.warn(`第 ${page} 页采集失败（${trunc(r.reason || '-', 40)}），本板块提前结束`);
      break;
    }

    const d = arr(r.json.data);
    items.push(...d);
    if (r.view) {
      if (r.view.channels) channels.push(...r.view.channels);
      if (r.view.assets) assets.push(...r.view.assets);
    }

    const next = r.json.nextCursor;
    const hasnext = r.json.hasnext;
    const stop = !next || String(next) === '0' || String(next) === String(cursor) || !d.length ||
      hasnext === false;
    if (stop) break;
    if (ctx.maxPages && page >= ctx.maxPages) {
      LOG.info(`已达 --max-pages ${ctx.maxPages} 上限，停止翻页（本板块已取 ${items.length} 条）`);
      break;
    }
    if (ctx.limit && items.length >= ctx.limit) {
      LOG.info(`已达 --limit ${ctx.limit} 上限，停止翻页`);
      break;
    }
    if (page >= HARD_MAX_PAGES) {
      LOG.warn(`已达硬上限 ${HARD_MAX_PAGES} 页（${items.length} 条），停止翻页；如需更深请调大 --max-pages`);
      break;
    }
    if (page % 5 === 0) {
      LOG.info(`  ↻ 已翻 ${page} 页 · ${items.length} 条 · 累计 ${fmtBytes(LOG.n.bytes)}`);
    }
    cursor = next;
  }

  if (ctx.limit && items.length > ctx.limit) {
    items.length = ctx.limit;
    // limit 生效后按剩余条目重算（列表与资产保持一致）
    const v = board.domain === 'live' ? viewChannels(board)({ data: items }) : viewVodList(board)({ data: items });
    return { items, channels: v.channels || [], assets: v.assets || [], pages: page };
  }
  return { items, channels, assets, pages: page };
}

// ═══════════════════════════ 播放校验 ═══════════════════════════
function sniff(buf) {
  if (!buf || buf.length < 12) return 'too-short';
  const head = buf.slice(0, 3).toString('latin1');
  if (head === 'ID3') return 'mp3';
  if (buf[0] === 0x47) return 'mpeg-ts';
  const box = buf.slice(4, 8).toString('latin1');
  // fMP4：普通文件以 ftyp 开头，HLS/DASH 分片以 styp/moof/sidx 开头
  if (box === 'ftyp' || box === 'styp' || box === 'moof' || box === 'sidx' || box === 'moov') {
    return 'mp4/' + (box === 'ftyp' ? buf.slice(8, 12).toString('latin1') : box);
  }
  if (buf.slice(0, 4).toString('latin1') === 'fLaC') return 'flac';
  if (buf.slice(0, 4).toString('latin1') === 'OggS') return 'ogg';
  if (buf.length > 0 && buf.slice(0, 64).every((b) => b === 9 || b === 10 || b === 13 || (b >= 32 && b < 127))) return 'text';
  return 'unknown';
}

/**
 * 少数频道服务端下发的是 "…geHuaLive?code=27744?txSecret=…&txTime=…"，
 * 两个「?」会让网关直接 500。这里把第 2 个起的 ? 改成 & 并留下修正说明。
 */
function normalizeUrl(u) {
  const s = String(u || '');
  const i = s.indexOf('?');
  if (i < 0) return { url: s, fix: '' };
  const rest = s.slice(i + 1);
  if (!rest.includes('?')) return { url: s, fix: '' };
  return {
    url: s.slice(0, i + 1) + rest.replace(/\?/g, '&'),
    fix: '服务端地址含两个「?」（?code=x?tx=y），已把第 2 个起的 ? 修正为 &（未修正必 500）',
  };
}

/** 直播地址 → 校验目标 */
const liveTarget = (ch) => {
  const n = normalizeUrl(ch.url);
  return {
    kind: 'live',
    url: n.url,
    rawUrl: ch.url,
    fix: n.fix,
    headerSign: /geHuaLive/i.test(n.url) ? signFile('geHuaLive') : null,
    label: ch.form || 'live',
    nonHttp: /^(rtmp|rtsp|rtp|udp|mms):/i.test(n.url) ? n.url.split(':')[0].toUpperCase() : '',
  };
};
/** 单集/单片 → 校验目标（点播优先，其次镜像） */
function assetTarget(ep) {
  const b = pickBestVod(ep.aliVodInfo);
  if (b) {
    const n = normalizeUrl(vodUrl(b));
    return { kind: 'vod', url: n.url, fix: n.fix, label: `VOD ${b.definition || ''} ${b.format || ''}`.trim() };
  }
  if (ep.url) {
    const n = normalizeUrl(ep.url);
    const nonHttp = /^(rtmp|rtsp|rtp|udp|mms):/i.test(n.url)
      ? n.url.split(':')[0].toUpperCase() : '';
    return {
      kind: 'mirror', url: n.url, fix: n.fix, nonHttp,
      headerSign: nonHttp ? null : signFile(baseName(n.url)),
      label: nonHttp ? '第三方直播源（非 HTTP）' : 'storage 镜像',
    };
  }
  return null;
}

/** 均匀抽样：把 n 个名额均布到整个列表，避免只测前 n 个 */
function sampleList(list, n) {
  if (!n || n >= list.length) return list;
  if (n <= 1) return [list[0]];
  const out = [];
  const step = (list.length - 1) / (n - 1);
  for (let i = 0; i < n; i++) out.push(list[Math.round(i * step)]);
  return [...new Set(out)];
}

/** 剧集抽样：首集 + 末集 + 均布中间（--ep-sample 控制） */
function sampleEps(eps, n) {
  if (!eps.length) return [];
  if (n <= 0 || eps.length <= n) return eps;
  if (n === 1) return [eps[0]];
  const idx = new Set([0, eps.length - 1]);
  const step = Math.max(1, Math.floor((eps.length - 1) / (n - 1)));
  for (let i = step; idx.size < n && i < eps.length - 1; i += step) idx.add(i);
  for (let i = 1; idx.size < n && i < eps.length - 1; i += 1) idx.add(i);
  return [...idx].sort((a, b) => a - b).map((i) => eps[i]);
}

/**
 * 同类判定：什么样的两个播放地址，测一个就足以代表另一个
 *   直播 —— 同一板块 + 同一地址形态（geHuaLive / m3u8 / 直链）
 *           同一板块的频道由同一网关下发，转码模板与鉴权密钥是同一套；
 *           不同板块（总台/卫视/地面）常走不同网关，必须分开测
 *   点播 —— 同一域名 + 同一清晰度档（蓝光/超清/高清）
 *           同域的 /…-ld.mp4 是同一份转码产物，sign 只随文件名变、算法不变
 *   镜像 —— 同一域名；storage 的签名规则全局一致
 * 不参与抽样的因素：频道名、影片名、集号 —— 它们只改 URL 不改变「怎么放」
 */
function cohortKey(t, meta = {}) {
  if (t.kind === 'live') return `直播 · ${meta.board || '-'} · ${t.label || 'live'}`;
  let host = '-';
  try { host = new URL(t.url).host.toLowerCase(); } catch (_) { /* 忽略 */ }
  const grade = String(t.label || '').replace(/^VOD\s*/i, '').trim() || '-';
  return `${t.kind === 'mirror' ? '镜像' : '点播'} · ${host} · ${grade}`;
}

/**
 * 按类分组并挑代表：每类首尾各取若干（均匀），其余留作复核样本。
 * 返回 [{ key, all, picked, rest }]
 */
function planCohorts(jobs, per) {
  const g = new Map();
  for (const j of jobs) {
    const k = cohortKey(j.t, j.meta);
    if (!g.has(k)) g.set(k, []);
    g.get(k).push(j);
  }
  return [...g.entries()].map(([key, all]) => {
    const n = Math.max(1, Math.min(per, all.length));
    const picked = sampleList(all, n);
    const rest = all.filter((x) => !picked.includes(x));
    return { key, all, picked, rest };
  });
}

/** 单个探测步骤的即时回显：结果 + URL + 认证构成 + 等价 curl（brief 模式只留 curl 行） */
function emitStep(st) {
  if (!LOG.blockOn) { if (st.curl) LOG.curlEcho(st.curl); return; }
  const good = st.status === 200 || st.status === 206;
  const cx = `${padS(st.status || 'ERR', 4)} ${padS(fmtMs(st.ms), 7)} ${padS(fmtBytes(st.size), 7)} ` +
    `${(st.ctype || '-').split(';')[0]}${st.range ? ' · ' + st.range : ''}` +
    `${st.extra ? ' · ' + trunc(st.extra, 54) : ''}`;
  LOG.raw(st.id, `${paint(padE(st.label, 6), good ? C.green : C.red)} ${cx}`, good ? C.green : C.red);
  if (st.url) LOG.line(`         ${paint('URL  ', C.blue)}${st.url === st.base ? '（同块首地址，见 Curl）' : st.url}`);
  if (st.final && st.final !== st.url) LOG.line(`         ${paint('跳转 ', C.blue)}${paint('302 → ' + st.final, C.gray)}`);
  if (st.auth) LOG.line(`         ${paint('Auth ', C.blue)}${paint(st.auth, C.gray)}`);
  if (st.curl) LOG.line(`         ${paint('Curl ', C.blue)}${paint(st.curl, C.gray)}`);
}

/**
 * m3u8 里的 URI 解析
 * ⚠ 这里曾经按逗号截断（/^[^,]+,/），把 "ipcdn,CCTV1SD_1200K/299/499/857.ts"
 *   改成了 "CCTV1SD_1200K/…"，CDN 直接 403 —— 分片路径里的逗号是路径的一部分，
 *   不是标签分隔符。只有真正跟着 http(s):// 的逗号前缀才当作标签剥掉。
 */
function resolveHlsUri(raw, base) {
  let u = String(raw || '').trim();
  if (!/^https?:\/\//i.test(u)) {
    const m = u.match(/^[^,]{0,40},\s*(https?:\/\/\S+)$/);
    if (m) u = m[1];
  }
  try { return new URL(u, base).toString(); } catch (_) { return u; }
}

async function checkPlay(ctx, t, ctxItem, tries = 2) {
  const t0 = Date.now();
  const tag = `${ctxItem.board} / ${trunc(ctxItem.title, 22)}`;
  const seq = (LOG.n.play += 1);
  let ok = false, note = '', bytes = 0, status = 0, kind = t.kind;
  let failHop = -1;                 // 失败发生在第几跳：0=m3u8 本身，>0=分片
  let segUrls = [];                 // 首个 m3u8 里的全部分片绝对 URL（诊断用，--export 已不再用它）
  let masterUrl = '';               // 第一跳 m3u8 跟随 302 后的最终直链（完整 m3u8，认证内嵌 URL）→ --export 用它
  const steps = [];
  const hd = (r, k) => (r && r.headers ? (r.headers.get(k) || '') : '');
  // 媒体签名只对自家域名（api/storage/vod.chinaaudiovisual.cn）有意义；
  // CDN（gehua / btime / netapitest / hcmm…）认证全在 URL query（auth_key / txSecret），不需要 sign 头
  const signOf = (u) => (/chinaaudiovisual\.cn/i.test(String(u)) ? signFile(baseName(u)) : '');
  const hdrFor = (u) => {
    const s = signOf(u);
    let host = '-';
    try { host = new URL(u).host; } catch (_) { /* 忽略 */ }
    // 默认带官方播放器 Referer（放行 4K/地方台防盗链）；仅对实测「带 Referer 反被拒」的 host 省略
    return {
      ...(s ? { sign: s } : {}),
      'User-Agent': ctx.playUA,
      ...(ctx.noRefererHosts.has(host) ? {} : { Referer: APP_REFERER }),
    };
  };
  const pushStep = (st) => { st.id = 'S' + (steps.length + 1); steps.push(st); emitStep(st); };

  if (LOG.blockOn) {
    LOG.head('PLAY', `${paint(padE(t.kind === 'live' ? 'live' : t.kind, 6), C.magenta)}` +
      ` #${String(seq).padStart(3, '0')}  ${padE(trunc(tag, 44), 46)} ${paint(t.label || '', C.gray)}`, C.blue);
    LOG.raw('URL', t.url);
    if (t.fix) LOG.part('Fix', t.fix, C.yellow);
    LOG.part('Auth', `${authOf(t.url)}${signOf(t.url) ? ' · 另需请求头 sign' : ''}`);
  }

  // rtmp/rtsp 等非 HTTP 协议：node fetch 无法探测，如实标注不误判
  if (t.nonHttp) {
    ctx.stats.play.skipped = (ctx.stats.play.skipped || 0) + 1;
    const why = `${t.nonHttp} 协议，HTTP 探测不适用（需 ffmpeg / 播放器验证）`;
    if (LOG.blockOn) LOG.end(`– 跳过校验（${t.nonHttp} 非 HTTP）· 不计入通过率`, C.yellow);
    else {
      LOG.row('PLAY', `${paint('–', C.yellow)} ${padE('live', 7)}${padS('—', 7)} ${padS('—', 7)} ` +
        `${padE(trunc(tag, 42), 44)} ${paint(why, C.yellow)}`, C.yellow);
    }
    LOG.record({ phase: 'play', seq, kind: 'live', item: tag, board: ctxItem.board, title: ctxItem.title,
      url: t.url, status: 0, ok: false, skipped: true, note: why, bytes: 0, ms: Date.now() - t0, steps: [], segUrls: [] });
    return false;
  }

  try {
    for (let attempt = 1; attempt <= tries && !ok; attempt++) {
      bytes = 0;
      if (attempt > 1 && LOG.blockOn) LOG.line(paint(`      ↳ 第 ${attempt} 次尝试（上一次失败，重新拉流）`, C.yellow));
      if (/\.m3u8(\?|$)|geHuaLive/i.test(t.url)) {
        let curUrl = t.url, hop = 0, finished = false, lastFailUrl = '';
        while (hop < 3 && !finished) {
          const r = await httpGet(curUrl, hdrFor(curUrl), {
            timeout: ctx.timeout, range: hop ? '0-2047' : '', echo: false, maxBytes: 65536,
            cat: 'hls', purpose: `${t.kind === 'live' ? '直播' : '点播'} HLS 第 ${hop + 1} 跳`,
          });
          status = r.status;
          bytes += r.body.length;
          const text = r.body.toString('utf8', 0, Math.min(r.body.length, 65536));
          const isList = /#EXTM3U/.test(text);
          const magic = sniff(r.body);
          const segs = text.split(/\r?\n/).filter((l) => l && !l.startsWith('#'));
          const firstSeg = segs[0] || '';
          pushStep({
            label: hop === 0 ? 'm3u8' : isList ? `列表L${hop + 1}` : '分片',
            url: curUrl, base: t.url, final: r.finalUrl, status: r.status, ms: r.ms, size: r.body.length,
            ctype: hd(r, 'content-type'), ttfb: r.ttfb, range: hd(r, 'content-range'),
            curl: r.curl, auth: authOf(curUrl), sign: hdrFor(curUrl).sign || '',
            tengine: hd(r, 'x-tengine-error'), cdnAuth: hd(r, 'x-oss-cdn-auth'),
            extra: isList
              ? `#EXTM3U · ${segs.length} 片 · 首片${/^[^/]*,[^/]*\//.test(firstSeg) ? '带 ipcdn, 前缀' : '无前缀'}`
              : `${magic}${magic === 'text' && /<(!doctype|html|head|body)/i.test(text) ? '（HTML 错误页）' : ''}`,
          });
          if (isList) {
            if (!segs.length) { ok = true; note = 'm3u8 无分片（空列表）'; finished = true; break; }
            // 记录第一跳 m3u8 跟随 302 后的最终直链（= 完整 m3u8，认证在 URL query）。
            // 这是 --export 应导出的地址：播放器拉它会自己取最新分片，可持续播放；
            // 而不该导出 segUrls 里的某个 ts 分片（几分钟即滚动过期）。
            if (hop === 0) {
              masterUrl = r.finalUrl || curUrl;
              if (segUrls.length === 0) {
                segUrls = segs.map((s) => resolveHlsUri(s, r.url || curUrl)).filter((u) => /^https?:\/\//i.test(u));
              }
            }
            curUrl = resolveHlsUri(firstSeg, r.url || curUrl);
            hop += 1;
            continue;
          }
          const isMedia = magic === 'mpeg-ts' || magic.startsWith('mp4') || magic === 'mp3';
          ok = (r.status === 200 || r.status === 206) && isMedia;
          if (ok) note = `m3u8 正常 · 首片 ${r.status} ${magic} · ${fmtBytes(r.body.length)}`;
          else {
            failHop = hop;
            if (hop > 0) lastFailUrl = curUrl;
            note = hop === 0
              ? `m3u8 请求被拒 ${r.status || r.error}（${r.body.length}B）`
              : `首片 ${r.status || r.error} ${(hd(r, 'content-type') || '-').split(';')[0]} ${magic}` +
                (r.status === 403 ? '（分片被拒）' : '');
          }
          finished = true;
        }
        if (!finished) note = `HLS 层级超过 3 层，未取到媒体分片（停在第 ${hop} 层）`;
        kind = 'live';
        // 分片 403/404 → 用「路径变体」做一次归因实验，把猜测变成证据
        if (!ok && lastFailUrl && (status === 403 || status === 404)) {
          for (const v of urlVariants(lastFailUrl).slice(0, 1)) {
            const rv = await httpGet(v.url, hdrFor(v.url), {
              timeout: ctx.timeout, range: '0-2047', echo: false, maxBytes: 65536,
              cat: 'repair', purpose: `分片地址变体 · ${v.why}`,
            });
            const mg = sniff(rv.body);
            const good = (rv.status === 200 || rv.status === 206) && (mg === 'mpeg-ts' || mg.startsWith('mp4'));
            if (good) bytes += rv.body.length;
            pushStep({
              label: '变体', url: v.url, status: rv.status, ms: rv.ms, size: rv.body.length,
              ctype: hd(rv, 'content-type'), range: hd(rv, 'content-range'), curl: rv.curl,
              auth: authOf(v.url), extra: `${v.why} → ${mg}${good ? ' · 命中' : ''}`,
            });
            if (good) { ok = true; status = rv.status; note = `地址变体命中：${v.why}（原写法被 CDN 拒）`; break; }
          }
        }
      } else {
        const r = await httpGet(t.url, hdrFor(t.url), {
          timeout: ctx.timeout, range: '0-1023', echo: false, maxBytes: 65536,
          cat: 'media', purpose: `${kind} 直连探测`,
        });
        status = r.status; bytes = r.body.length;
        const magic = sniff(r.body);
        const ctype = hd(r, 'content-type');
        const isMedia = /^(video|audio)\//.test(ctype) || /octet-stream/.test(ctype) ||
          magic.startsWith('mp4') || magic === 'mpeg-ts' || magic === 'mp3';
        ok = (r.status === 200 || r.status === 206) && isMedia && !/text\/html/.test(ctype);
        note = `${r.status || r.error} ${ctype.split(';')[0] || '-'} ${magic}`;
        pushStep({
          label: kind, url: t.url, final: r.finalUrl, status: r.status, ms: r.ms, size: r.body.length,
          ctype, ttfb: r.ttfb, range: hd(r, 'content-range'), curl: r.curl,
          auth: authOf(t.url), extra: magic,
          tengine: hd(r, 'x-tengine-error'), cdnAuth: hd(r, 'x-oss-cdn-auth'),
        });
      }
      if (!ok && attempt < tries) { note += ' (重试)'; await sleep(600 + Math.random() * 400); }
    }
  } catch (e) {
    ok = false; note = '异常 ' + e.message;
  }

  const lastAuth = (steps.filter((x) => x.status === 403).pop() || {}).auth || '';
  let uaVerdict = '';
  if (!ok && status === 403) {
    // Referer 对照：官方播放器 Referer 放行绝大多数 4K/地方台防盗链；
    // 少数 CDN（如奥点云）带 Referer 反被拒，去 Referer 则 200 → 记入 host 黑名单，
    // 下一次 attempt 的 hdrFor() 自动省略 Referer 重跑，保留完整 steps 与 masterUrl。
    let refHost = '-';
    try { refHost = new URL(lastFailUrl || t.url).host; } catch (_) { /* 忽略 */ }
    const refUrl = lastFailUrl || t.url;
    if (hdrFor(refUrl).Referer && !ctx.refererProbed.has(refHost)) {
      ctx.refererProbed.add(refHost);
      const noRef = { ...hdrFor(refUrl) };
      delete noRef.Referer;
      const rr = await httpGet(refUrl, noRef, {
        timeout: ctx.timeout, echo: false, maxBytes: 4096,
        cat: 'repair', purpose: `Referer 对照 · 去 Referer · ${refHost}`,
      });
      const refOk = rr.status === 200 || rr.status === 206;
      if (LOG.blockOn) LOG.part('Ref对', `带官方Referer=403  去Referer=${rr.status}${refOk ? '（命中）' : ''}`, refOk ? C.green : C.yellow);
      pushStep({
        label: 'Ref', url: refUrl, status: rr.status, ms: rr.ms, size: rr.body.length,
        ctype: hd(rr, 'content-type'), curl: rr.curl, auth: 'Referer: (无)',
        extra: refOk ? '该 CDN 带 Referer 被拒，去 Referer 放行' : '',
      });
      if (refOk) {
        ctx.noRefererHosts.add(refHost);
        note += ` ← ${refHost} 带官方 Referer 被拒、去 Referer 放行`;
      }
    }
    // 每个 host 只做一次 UA 对照，避免几十个失败地址重复实验
    let host = '-';
    try { host = new URL(t.url).host; } catch (_) { /* 忽略 */ }
    if (!ctx.uaProbed.has(host)) {
      ctx.uaProbed.add(host);
      const parts = [];
      for (const [name, ua] of [['probe', UA], ['app', PLAY_UA.app]]) {
        const rv = await httpGet(t.url, { ...hdrFor(t.url), 'User-Agent': ua }, {
          timeout: ctx.timeout, echo: false, maxBytes: 4096,
          cat: 'repair', purpose: `UA 对照 · ${name} · ${host}`,
        });
        const body = rv.body.toString('latin1', 0, Math.min(rv.body.length, 512));
        const acl = /denied by UA ACL/.test(body);
        parts.push(`${name}=${rv.status}${acl ? '(UA ACL)' : ''}`);
        pushStep({
          label: 'UA', url: t.url, status: rv.status, ms: rv.ms, size: rv.body.length,
          ctype: hd(rv, 'content-type'), curl: rv.curl, auth: `User-Agent: ${name}`,
          extra: acl ? 'denied by UA ACL = blacklist' : '',
        });
      }
      uaVerdict = parts.join('  ');
      if (LOG.blockOn) LOG.part('UA对', uaVerdict, C.yellow);
      if (/probe=20[06]/.test(uaVerdict) && /app=403/.test(uaVerdict)) {
        note += ' ← App 浏览器内核 UA 被 CDN 黑名单（换非 Mozilla UA 可播）';
      }
    }
    // Tengine / 阿里云 CDN 的 x-tengine-error 会把拒绝原因直接告诉我们，优先采用，别再猜 UA/IP/时效
    const tErr = (steps.filter((x) => x.tengine).pop() || {}).tengine || '';
    if (/no url arg auth_key/i.test(tErr)) {
      note = `${note} ← CDN 已启用 auth_key URL 鉴权（x-tengine-error: ${tErr}）：`
        + `URL 缺 auth_key，本地 ?sign= 现签不被 CDN 认可，与 UA / 出口 IP / 时效均无关`;
    } else if (/invalid md5hash/i.test(tErr)) {
      note = `${note} ← auth_key 格式合法但 md5 签名不对（x-tengine-error: ${tErr}）：`
        + `A 型 md5 依赖 CDN 私钥，本地无法伪造；重跑 --export 会经 B.9 重新现取（docs/18）`;
    } else if (/invalid url arg auth_key/i.test(tErr)) {
      note = `${note} ← auth_key 格式/签名不合法（x-tengine-error: ${tErr}），需服务端重新签发`;
    } else if (/expired|timeout|out of date/i.test(tErr)) {
      note = `${note} ← auth_key 已过期（x-tengine-error: ${tErr}），需重新现取`;
    } else {
      note = (note + ` ← CDN 拒绝${/已过期/.test(lastAuth) ? '（认证已过期）' : '（缺官方 Referer / 防盗链 / 路径 / 出口 IP / UA ACL）'}`).trim();
    }
  }
  const ms = Date.now() - t0;
  ctx.stats.addPlay({ kind, ok, bytes, ms, info: { item: tag, url: t.url, status, note, kind: t.label || kind } });
  if (ok) LOG.n.playOk += 1;

  const mark = ok ? paint('✔', C.green) : paint('✘', C.red);
  if (LOG.blockOn) {
    if (!ok) {
      LOG.part('Why', note, C.red);
      if (status === 403) {
        const tErr = (steps.filter((x) => x.tengine).pop() || {}).tengine || '';
        if (/no url arg auth_key/i.test(tErr)) {
          LOG.line(paint('      403 判读：CDN 边缘明确回报「no url arg auth_key」——', C.yellow));
          LOG.line(paint('        这是阿里云 CDN/OSS 的 URL 鉴权（A 型 auth_key=<ts>-<rand>-<uid>-<md5>），', C.yellow));
          LOG.line(paint('        本地 AES 现签的 ?sign= 与 sign 请求头都不是 CDN 认的凭证，必然 403。', C.yellow));
          LOG.line(paint('        --export 默认已经 B.9 /storage/video/<vid>.mp4 现取 302 换服务端现签地址（TTL 4h）；', C.yellow));
          LOG.line(paint('        详见 docs/16（根因）与 docs/18（现取修复）；--refresh-definition/-workers/-limit 可调。', C.yellow));
        } else if (/invalid md5hash/i.test(tErr)) {
          LOG.line(paint('      403 判读：auth_key 格式对但 md5 错（invalid md5hash）——', C.yellow));
          LOG.line(paint('        A 型 md5 依赖 CDN 私钥，本地无法伪造；但服务端现取通道不依赖私钥。', C.yellow));
          LOG.line(paint('        重跑 --export 会重新现签；单条复核 tools/refresh-vod-auth.py --url <裸地址>（docs/18）。', C.yellow));
        } else if (failHop === 0) {
          LOG.line(paint('      403 判读：m3u8 本身被拒，与分片路径无关', C.gray));
          LOG.line(paint('        ① 看上面 Auth 行：txTime / auth_key 是否已过期（已给出到期时刻与剩余）；', C.gray));
          LOG.line(paint('        ② 未过期仍 403 → 先看 Ref对 行：4K/地方台 CDN 只认官方 Referer', C.gray));
          LOG.line(paint(`           ${APP_REFERER}（m3u8 与分片都要带），不带必 403；本脚本已默认注入。`, C.gray));
          LOG.line(paint('           若去 Referer 反而放行 → 该 host 已记入无 Referer 名单（如奥点云）。', C.gray));
          LOG.line(paint('        ③ 再看本块 UA对 行：probe/app 双 UA 对照。若 probe=200、app=403(UA ACL)，', C.gray));
          LOG.line(paint('           就是 gehua CDN(Tengine) 的 UA 子串黑名单拒了 mozilla/chrome/lavf 等子串，', C.gray));
          LOG.line(paint('           与 auth_key、Referer 都无关；换 --play-ua probe/curl/vlc 即可复现。', C.gray));
        } else if (failHop > 0) {
          LOG.line(paint('      403 判读：m3u8 能解析、分片被拒 → 先查路径是否被改写', C.gray));
          LOG.line(paint('        gehua CDN 分片必须是 /live/ipcdn,<频道目录>/…（逗号是路径的一部分，不能截掉）；', C.gray));
        LOG.line(paint('        同时看 UA对 行：Tengine 的 UA ACL 是子串黑名单（mozilla/chrome/lavf…）。', C.gray));
          LOG.line(paint('        本脚本按 m3u8 原文拼接，并已用 S 段「变体」探测做过对照实验。', C.gray));
        } else {
          LOG.line(paint('      403 判读：m3u8 与分片均被拒，多为 CDN 对出口 IP / 时效的拒绝。', C.gray));
        }
      }
    }
    LOG.end(`${ok ? '✔ 可播' : '✘ 不可播'} · ${steps.length} 步 · ${fmtBytes(bytes)} · ${fmtMs(ms)}` +
      ` · 累计 ${LOG.n.playOk}/${LOG.n.play}`, ok ? C.green : C.red);
  } else {
    LOG.row('PLAY', `${mark} ${padE(kind, 7)}${padS(fmtMs(ms), 7)} ${padS(fmtBytes(bytes), 7)} ` +
      `${padE(trunc(tag, 42), 44)} ${ok ? paint(note, C.green) : paint(note, C.red)}`, ok ? C.green : C.red);
  }

  LOG.record({
    phase: 'play', seq, kind, item: tag, board: ctxItem.board, title: ctxItem.title,
    url: t.url, status, ok, note, bytes, ms, header: signOf(t.url),
    uaVerdict,
    steps: steps.map((x) => ({
      id: x.id, label: x.label, url: x.url, status: x.status, ms: x.ms, size: x.size,
      ctype: x.ctype, range: x.range || '', sign: x.sign || '', extra: x.extra || '',
      auth: x.auth || '', curl: x.curl || '', final: x.final || '',
    })),
    segUrls,
    masterUrl,
  });
  return ok;
}

// ═══════════════════════════ 板块执行 ═══════════════════════════
/** 专题发现：把「光影岁月」这类栏目下的播放列表拉出来（只取专题元信息） */
async function getSubjectList(ctx, parentCol) {
  const r = await apiCall(ctx, '/column/getColumnAllPager', { columnId: parentCol.id, cursor: 0, size: 50 }, {
    tag: `col${parentCol.id}`, cat: 'subject', purpose: `专题发现 · ${parentCol.title}`,
    view: viewSubjects(parentCol.title),
    summary: (j) => `${arr(j.data).length} 条（其中专题 ${arr(j.data).filter((x) => x.type === 2).length} 个）`,
  });
  return arr(r.json && r.json.data)
    .filter((it) => it.type === 2 && it.subject && it.subject.id)
    .map((it) => ({ id: it.subject.id, title: it.subject.title, columnId: it.columnId }));
}

/** 组装巡检计划（按 UI 路径分组，顺序固定） */
async function buildPlan(ctx, tree, a) {
  const liveAll = [], subjAll = [], colAll = [];

  // type=1 电视台 + （--all 时）type=2 电台；电台通常无直链，跑一遍正好证明这一点
  for (const c of tree.filter((x) => x.type === 1 || (a.all && x.type === 2))) {
    for (const k of arr(c.kids)) {
      liveAll.push({ domain: 'live', kind: 'column', id: k.id, title: k.title, parent: c.title, section: k.section });
    }
  }
  // 只跑直播板块时跳过专题发现（省一次大响应）
  const needSubjects = a.all || !a.boards.length ||
    a.boards.some((b) => FOCUS.vodBoards.includes(b) || FOCUS.vodParents.includes(b)) ||
    tree.some((c) => c.type === 0 && FOCUS.vodParents.includes(c.title) && a.boards.includes(c.title));
  if (needSubjects) {
    for (const c of tree.filter((x) => x.type === 0 && FOCUS.vodParents.includes(x.title))) {
      for (const s of await getSubjectList(ctx, c)) {
        subjAll.push({ domain: 'vod', kind: 'subject', id: s.id, title: s.title, parent: c.title, section: c.section });
      }
    }
  }
  for (const c of tree.filter((x) => x.type === 0 && x.section === 2)) {
    colAll.push({ domain: 'vod', kind: 'column', id: c.id, title: c.title, parent: '新视界', section: 2 });
  }

  const order = (list, names) => {
    const idx = (t) => { const i = names.indexOf(t); return i < 0 ? 999 : i; };
    return list.slice().sort((x, y) => idx(x.title) - idx(y.title));
  };

  let plan;
  if (a.all) {
    plan = [...liveAll, ...subjAll, ...colAll];
    // --all 时补上其余内容栏目（推荐/要闻/微短剧等），确保覆盖全部接口
    for (const c of tree.filter((x) => x.type === 0 && !FOCUS.vodParents.includes(x.title) && x.section !== 2)) {
      plan.push({ domain: 'vod', kind: 'column', id: c.id, title: c.title, parent: c.section === 3 ? '广播' : '首页', section: c.section });
    }
  } else {
    const pick = (list, names) => {
      const hit = list.filter((x) => names.includes(x.title));
      return hit.length ? order(hit, names) : list;
    };
    plan = [
      ...pick(liveAll, FOCUS.liveBoards),
      ...pick(subjAll, FOCUS.vodBoards),
      ...pick(colAll, FOCUS.columnBoards),
    ];
  }

  if (a.boards && a.boards.length && !a.all) {
    const want = new Set(a.boards);
    const hit = plan.filter((b) => want.has(b.title) ||
      [...want].some((w) => b.title.includes(w) || (b.parent && b.parent.includes(w))));
    if (hit.length) plan = hit;
    else LOG.warn(`按名称没匹配到板块（${a.boards.join('、')}），按默认矩阵执行`);
  }
  return plan;
}

/**
 * 播放校验执行器
 *   cohort（默认）—— 按 cohortKey 归为若干「同类」，每类只测 N 个代表；
 *                    代表失败时从同类剩余样本里再抽 1 个复核，区分「个案失效」与「整类不可用」。
 *   full          —— 逐个测（--play-limit 可均匀截断），用于要出真实通过率基线的场合。
 */
async function playJobs(ctx, bs, jobs, mode = ctx.playMode, limit = ctx.playLimit) {
  if (!jobs.length) { LOG.info('没有可校验的播放地址'); return; }
  let plans;
  if (mode === 'full') {
    const picked = limit ? sampleList(jobs, limit) : jobs;
    plans = [{ key: null, all: jobs, picked, rest: jobs.filter((x) => !picked.includes(x)), added: 0 }];
  } else {
    plans = planCohorts(jobs, ctx.cohortN);
  }
  const repTotal = plans.reduce((a, x) => a + x.picked.length, 0);
  const cg = ctx.stats.play.cohort;
  if (mode !== 'full') cg.total += jobs.length;

  if (mode === 'full') {
    if (plans[0].picked.length < jobs.length) {
      LOG.info(`播放校验抽样：${plans[0].picked.length}/${jobs.length} 个（--limit ${limit}；列表与剧集已全量回显）`);
    }
  } else if (repTotal < jobs.length) {
    LOG.info(`同类抽样：${jobs.length} 个地址 → ${plans.length} 类，每类测 ${ctx.cohortN} 个代表` +
      `（实发 ${repTotal} 个播放校验，其余 ${jobs.length - repTotal} 个按同类继承结论）`);
    plans.forEach((pl) => LOG.line(paint(`        · ${padE(pl.key, 40)} 共 ${String(pl.all.length).padStart(3)} 个 · ` +
      `测 ${pl.picked.map((j) => trunc(j.meta.title, 12)).join(' / ')}`, C.gray)));
  }

  for (const plan of plans) {
    const queue = [...plan.picked];
    let i = 0;
    while (i < queue.length) {
      const j = queue[i++];
      bs.plays += 1;
      if (mode !== 'full') cg.tested += 1;
      const ok = await checkPlay(ctx, j.t, j.meta);
      ok ? (bs.ok += 1) : (bs.fail += 1);
      // 代表挂了 → 同类再抽 1 个复核，避免「一个坏样本否定一整类」
      if (!ok && i === queue.length && plan.rest.length && (plan.added || 0) < ctx.cohortRetry) {
        plan.added = (plan.added || 0) + 1;
        const extra = plan.rest.shift();
        LOG.info(`同类复核：${plan.key} · 「${trunc(extra.meta.title, 16)}」代表失败，追加 1 个确认是否整类不可用`);
        queue.push(extra);
      }
      if (ctx.delay) await sleep(ctx.delay);
    }
    if (mode !== 'full') {
      cg.groups += 1;
      cg.inherited += plan.all.length - plan.picked.length - (plan.added || 0);
    }
  }
}

/** 直播板块：频道列表 → 逐频道校验播放 */
async function runLiveBoard(ctx, b) {
  const prog = ctx.progress ? `[${ctx.progress.i}/${ctx.progress.n}] ` : '';
  LOG.title(`${prog}${b.title}   首页 › ${b.parent || '电视台'} › ${b.title}   直播域   columnId=${b.id}`);
  const bs = { title: b.title, domain: 'live', parent: b.parent, id: b.id, items: 0, assets: 0, plays: 0, ok: 0, fail: 0, pages: 0 };
  ctx.stats.boards.push(bs);

  const r = await collectPages(ctx, b);
  bs.items = r.items.length; bs.pages = r.pages;
  ctx.stats.items += r.items.length;

  // ── --channel：按频道名 / code 精确指定单频道（仅直播域；采集完成后过滤，故需 --limit 0） ──
  if (ctx.channel && ctx.channel.length && r.channels.length) {
    const normCh = (s) => String(s || '').toLowerCase()
      .replace(/[\s·•\-—_（）()]/g, '').replace(/超高清|高清|4k|综合|频道/gi, '');
    const wants = ctx.channel.map((x) => ({ raw: String(x).toLowerCase(), norm: normCh(x) }));
    // 先精确（名称/归一名称/code 全等），避免 "CCTV-1" 误带出 CCTV-10/13/17；无精确命中再子串回退
    const exact = (ch, w) =>
      String(ch.title || '').toLowerCase() === w.raw ||
      (w.norm && normCh(ch.title) === w.norm) ||
      (ch.code && String(ch.code).toLowerCase() === w.raw);
    const loose = (ch, w) =>
      String(ch.title || '').toLowerCase().includes(w.raw) ||
      (w.norm && normCh(ch.title).includes(w.norm)) ||
      String(ch.url || '').toLowerCase().includes(`code=${w.raw}`);
    let hit = r.channels.filter((ch) => wants.some((w) => exact(ch, w)));
    let how = '精确';
    if (!hit.length) { hit = r.channels.filter((ch) => wants.some((w) => loose(ch, w))); how = '子串回退'; }
    if (hit.length) {
      LOG.info(`--channel ${how}命中 ${hit.length}/${r.channels.length} 个频道：` +
        hit.map((x) => `${x.title}${x.code ? `(code=${x.code})` : ''}`).join(' / '));
      r.channels = hit;
    } else {
      LOG.warn(`--channel (${ctx.channel.join('、')}) 在本板块没匹配到频道，跳过播放校验；` +
        `可用 node src/live-channel-registry.js 查名称与 code`);
      r.channels = [];
    }
  }

  if (!r.channels.length) { LOG.warn('该频道栏目没有取到可播地址'); return; }

  ctx.stats.dom.live.channels += r.channels.length;
  bs.assets = r.channels.length;
  ctx.stats.assets += r.channels.length;

  if (!ctx.play) return;
  await playJobs(ctx, bs, r.channels.map((ch) => ({
    t: liveTarget(ch), meta: { board: b.title, title: ch.title, kind: 'live' },
  })), ctx.liveMode, ctx.liveSample);
}

/** 影视板块：影片列表 → 电影直接校验 / 电视剧先取剧集再抽样校验 */
async function runVodBoard(ctx, b) {
  const prog = ctx.progress ? `[${ctx.progress.i}/${ctx.progress.n}] ` : '';
  LOG.title(`${prog}${b.title}   ${b.parent ? b.parent + ' › ' : ''}${b.title}   影视域   ` +
    `${b.kind === 'subject' ? 'subjectId' : 'columnId'}=${b.id}` +
    `${b.kind === 'subject' ? '（/subject/getSubjectPager）' : '（/column/getColumnAllPager 懒加载）'}`);
  const bs = { title: b.title, domain: 'vod', parent: b.parent, id: b.id, items: 0, assets: 0, plays: 0, ok: 0, fail: 0, pages: 0, movies: 0, series: 0, eps: 0 };
  ctx.stats.boards.push(bs);

  const r = await collectPages(ctx, b);
  bs.items = r.items.length; bs.pages = r.pages;
  ctx.stats.items += r.items.length;
  if (!r.assets.length) { LOG.warn('该栏目没有取到影片（列表条目可能全是空专题）'); return; }

  const movies = r.assets.filter((x) => x.kind === '电影');
  const series = r.assets.filter((x) => x.kind === '电视剧');
  const inGroup = r.assets.filter((x) => x.kind === '剧集');
  bs.movies = movies.length; bs.series = series.length; bs.assets = r.assets.length;
  ctx.stats.assets += r.assets.length;
  ctx.stats.dom.vod.movies += movies.length;
  ctx.stats.dom.vod.series += series.length;
  ctx.stats.dom.vod.epsInGroup += inGroup.length;

  // ① 先补齐所有「多集影片」的剧集清单（这是接口能力验证，不受播放抽样限制）
  const epMap = new Map();
  for (const { a, group, kind } of r.assets) {
    const name = a.title || `id-${a.id}`;
    if (kind === '电视剧') {
      const lr = await apiCall(ctx, '/mediaasset/load', { id: a.id }, {
        tag: `ep${a.id}`, cat: 'asset', purpose: `剧集清单 · ${trunc(name, 18)}（电视剧 id=${a.id}）`,
        view: viewVodAsset({ group }),
        summary: (j) => `${trunc(((j && j.data) || {}).title || '', 18)}  ${arr(((j && j.data) || {}).items).length} 集`,
      });
      const d = (lr.json && lr.json.data) || null;
      const eps = arr(d && d.items);
      if (!eps.length) {
        LOG.warn(`「${trunc(name, 24)}」标为电视剧但剧集清单为空（items=0）`);
        LOG.record({ phase: 'asset', board: b.title, title: name, domain: 'vod', ok: false, note: '剧集清单为空' });
        continue;
      }
      bs.eps += eps.length;
      ctx.stats.dom.vod.episodes += eps.length;
      epMap.set(a.id, eps);
      if (ctx.delay) await sleep(ctx.delay);
    } else if (!assetTarget(a)) {
      const why = `单片无点播/镜像地址（type=${a.type ?? '-'}, 有 aliVodInfo=${!!a.aliVodInfo}）`;
      LOG.warn(`「${trunc(name, 24)}」${why}`);
      LOG.record({ phase: 'asset', board: b.title, title: name, domain: 'vod', ok: false, note: why });
    }
  }

  // ② 播放校验：摊平成 {目标地址, 所属影片} 列表后统一执行（默认同类抽样）
  if (!ctx.play) return;
  const jobs = [];
  for (const { a, kind } of r.assets) {
    const name = a.title || `id-${a.id}`;
    if (kind !== '电视剧') {
      const t = assetTarget(a);
      if (t) jobs.push({ t, meta: { board: b.title, title: name, kind } });
      continue;
    }
    const eps = epMap.get(a.id);
    if (!eps) continue;                        // 剧集清单取失败，已在 ① 记录
    const sample = sampleEps(eps, ctx.epSample);
    if (sample.length < eps.length) {
      LOG.info(`  剧集抽样：${sample.length}/${eps.length} 集（--ep-sample ${ctx.epSample}；全集地址已在上方 Addr 段回显）`);
    }
    for (const e of sample) {
      const t = assetTarget(e);
      if (t) jobs.push({ t, meta: { board: b.title, title: `${trunc(name, 14)} 第${e.indexNum || '?'}集`, kind } });
    }
  }
  await playJobs(ctx, bs, jobs);
}

// ═══════════════════════════ 汇总 ═══════════════════════════
function printSummary(ctx) {
  const s = ctx.stats, r = s.req, p = s.play;
  const secs = (Date.now() - s.start) / 1000;
  const line = (a, b) => console.log('  ' + padE(a, 20) + b);
  LOG.title('汇总统计');
  line('运行时长', `${secs.toFixed(1)}s`);

  // ── 网络请求总计（每一次 fetch 都登记在案，含重试与 HLS 每一跳） ──
  const tot = NET.totals();
  line('网络请求总计', `${paint(String(tot.n), C.bold)} 次   ` +
    `${paint('2xx ' + tot.ok, C.green)}` + (tot.fail ? ` / ${paint('非2xx ' + tot.fail, C.red)}` : '') +
    `   成功率 ${((tot.ok / Math.max(1, tot.n)) * 100).toFixed(1)}%   流量 ${fmtBytes(tot.bytes)}`);
  line('curl 回显', `${CURLS.length} 条（每次请求一条，含 HLS 分片；--curl-out 可导出为脚本）`);
  console.log('\n' + paint('  按用途分账（这些请求都是干什么的）', C.bold));
  console.log('  ' + paint(padE('用途', 16) + padE('接口', 54) + padS('次数', 5) + padS('2xx', 5) +
    padS('非2xx', 6) + padS('流量', 8) + padS('p50', 8), C.gray));
  console.log('  ' + paint('─'.repeat(101), C.gray));
  Object.keys(CAT).filter((k) => NET.byCat[k]).forEach((k) => {
    const c = NET.byCat[k];
    console.log('  ' + padE(CAT[k].name, 16) + paint(padE(trunc(CAT[k].hint, 52), 54), C.gray) +
      padS(c.n, 5) + padS(c.ok, 5) +
      (c.fail ? paint(padS(c.fail, 6), C.red) : padS('-', 6)) +
      padS(fmtBytes(c.bytes), 8) + padS(fmtMs(Stats.pct(c.ms, 0.5)), 8));
  });
  // 细分标签：把「第 N 页」归一，看请求都落在哪些环节
  const agg = {};
  NET.list.forEach((x) => {
    const k = String(x.purpose || x.cat).replace(/\s*第\s*\d+\s*页/, '').replace(/#\d+/g, '#');
    agg[k] = (agg[k] || 0) + 1;
  });
  const top = Object.entries(agg).sort((a, b) => b[1] - a[1]).slice(0, 12);
  if (top.length) {
    console.log('\n' + paint('  细分（按标签聚合，前 12）', C.gray));
    top.forEach(([k, v]) => console.log('  ' + padE(trunc(k, 66), 68) + padS(v, 6) + ' 次'));
  }
  console.log('');

  line('接口请求', `${r.total} 次  ${paint('成功 ' + r.ok, C.green)} / ${paint('失败 ' + r.fail, r.fail ? C.red : C.gray)}` +
    `  成功率 ${((r.ok / Math.max(1, r.total)) * 100).toFixed(1)}%   仅业务接口调用（重试各计一次，不含拉流与认证）`);
  const au = s.auth;
  if (au.total) {
    line('认证探测', `${au.total} 次  ${au.ok ? paint('成功 ' + au.ok, C.green) : ''}` +
      `${au.fail ? paint(` 失败 ${au.fail}`, C.red) : ''}  （token 校验 / 签发兜底）`);
  }
  line('业务码分布', Object.entries(r.byCode).sort((a, b) => b[1] - a[1]).map(([k, v]) => `${k}×${v}`).join('  '));
  line('接口流量', fmtBytes(r.bytes));
  line('接口时延', `平均 ${fmtMs(Stats.avg(r.ms))}  p50 ${fmtMs(Stats.pct(r.ms, 0.5))}  p95 ${fmtMs(Stats.pct(r.ms, 0.95))}`);
  line('首字节 TTFB', `p50 ${fmtMs(Stats.pct(r.ttfb, 0.5))}  p95 ${fmtMs(Stats.pct(r.ttfb, 0.95))}`);

  // ── 分域概览 ──
  const liveB = s.boards.filter((b) => b.domain === 'live');
  const vodB = s.boards.filter((b) => b.domain === 'vod');
  const livePlays = liveB.reduce((a, b) => a + b.plays, 0);
  const liveOk = liveB.reduce((a, b) => a + b.ok, 0);
  const vodPlays = vodB.reduce((a, b) => a + b.plays, 0);
  const vodOk = vodB.reduce((a, b) => a + b.ok, 0);

  console.log('\n' + paint('  测试矩阵', C.bold));
  line('直播域', `板块 ${liveB.length} · 频道 ${s.dom.live.channels} 个 · 播放校验 ${livePlays} · ` +
    (livePlays ? `${paint(`可播 ${liveOk}`, liveOk === livePlays ? C.green : C.yellow)}（${((liveOk / livePlays) * 100).toFixed(1)}%）` : '未校验'));
  line('影视域', `板块 ${vodB.length} · 条目 ${s.dom.vod.movies + s.dom.vod.series + s.dom.vod.epsInGroup} 条` +
    `（电影 ${s.dom.vod.movies} / 电视剧 ${s.dom.vod.series} / 专题内剧集 ${s.dom.vod.epsInGroup}）· ` +
    `剧集 ${s.dom.vod.episodes} 集 · 播放校验 ${vodPlays} · ` +
    (vodPlays ? `${paint(`可播 ${vodOk}`, vodOk === vodPlays ? C.green : C.yellow)}（${((vodOk / vodPlays) * 100).toFixed(1)}%）` : '未校验'));
  line('采集深度', `--limit ${ctx.limit || '全量'}  --max-pages ${ctx.maxPages || '不限'}  ` +
    `每页 ${PAGE_SIZE} 条  --play-mode ${ctx.playMode}（点播）  --live-mode ${ctx.liveMode}（直播）  ` +
    `--cohort ${ctx.cohortN}  --ep-sample ${ctx.epSample}`);

  // ── 各板块 ──
  console.log('\n' + paint('  各板块', C.bold));
  console.log('  ' + padE('域', 5) + padE('板块', 16) + padS('页', 4) + padS('列表', 6) + padS('影片', 6) +
    padS('校验', 6) + padS('可播', 6) + padS('失败', 6) + '  通过率');
  console.log('  ' + '─'.repeat(76));
  for (const b of s.boards) {
    const rate = b.plays ? ((b.ok / b.plays) * 100) : 0;
    const color = !b.plays ? C.gray : rate >= 95 ? C.green : rate >= 60 ? C.yellow : C.red;
    console.log('  ' + paint(padE(b.domain === 'live' ? '直播' : '影视', 5), C.magenta) +
      padE(trunc(b.title, 15), 16) + padS(b.pages, 4) + padS(b.items, 6) + padS(b.assets, 6) +
      padS(b.plays, 6) + padS(b.ok, 6) + padS(b.fail, 6) + '  ' +
      paint(b.plays ? rate.toFixed(1) + '%' : '-', color));
  }

  if (p.total) {
    console.log('\n' + paint('  播放校验', C.bold));
    const cg = p.cohort;
    const liveN = s.dom.live.channels;
    if (cg.total) {
      line('抽样策略', `直播 ${ctx.liveMode === 'full' ? '逐条' : `同类·每类 ${ctx.cohortN} 个`}` +
        `   ·   点播同类：${cg.total} 个地址 → ${cg.groups} 类，实发 ${cg.tested} 个（继承 ${cg.inherited} 个）`);
      line('为什么不全测', paint('点播是同一份转码产物被上千次引用，按「域名+清晰度档」归 1 类即可；' +
        '直播每个频道是一路独立的流与令牌，不能用同一路代表', C.gray));
      line('代表规则', `每类取 ${ctx.cohortN} 个代表（均匀分布）；代表失败时同类追加 ${ctx.cohortRetry} 个复核`);
      line('口径提示', paint('点播通过率 = 各类代表口的通过率，代表整类可用性；' +
        `要逐条数字用 --play-mode full（${liveN} 个直播 + ${cg.total} 个点播全测）`, C.gray));
    } else {
      line('抽样策略', `全量逐个（--play-mode full${ctx.playLimit ? ` · --play-limit ${ctx.playLimit}` : ''}）`);
    }
    line('检测地址', `${p.total} 个${cg.inherited ? `（点播实测 ${cg.tested} 个代表，候选 ${cg.total}）` : ''}`);
    line('可播', `${paint(String(p.ok), C.green)}  ${paint('不可播 ' + p.fail, p.fail ? C.red : C.gray)}  ` +
      `通过率 ${((p.ok / p.total) * 100).toFixed(1)}%` +
      (cg.inherited ? paint(`  （另有 ${cg.inherited} 个地址未逐一请求，按同类结论继承）`, C.gray) : ''));
    line('播放 UA', `${ctx.playUAName} · ${trunc(ctx.playUA || '(不发送 UA)', 96)}` +
      paint('  （gehua CDN 的 UA 子串黑名单会拒 mozilla/chrome/lavf 等，遇 403 自动做双 UA 对照）', C.gray));
    line('类型分布', Object.entries(p.byKind).map(([k, v]) => `${k} ${v.ok}/${v.n}`).join('   ') +
      (p.skipped ? `   跳过 ${p.skipped}（非 HTTP 协议）` : ''));
    line('拉流流量', fmtBytes(p.bytes) + '（m3u8 首请求全量 · 分片 Range 0-2047 · mp4 Range 0-1023；' +
      '忽略 Range 的 CDN 本地硬截断 64KB）');
    line('拉流时延', `平均 ${fmtMs(Stats.avg(p.ms))}`);

    if (p.fails.length) {
      const bucket = {};
      const reason = (f) => {
        const n = String(f.note || '');
        if (/首片 403/.test(n)) return '分片 403（CDN 防盗链 / 出口 IP）';
        if (/首片 404/.test(n)) return '分片 404（地址失效）';
        if (/m3u8 请求被拒 403/.test(n)) return 'm3u8 403（签名/时效/白名单，非分片问题）';
        if (/m3u8 请求被拒 404/.test(n)) return 'm3u8 404（地址失效）';
        if (/m3u8 请求被拒 5\d\d/.test(n)) return 'm3u8 5xx（服务端错误）';
        if (/m3u8 请求被拒 (ENOTFOUND|EAI_AGAIN)/.test(n)) return '域名解析失败（DNS）';
        if (/m3u8 请求被拒 (ECONNREFUSED|ECONNRESET|timeout)/.test(n)) return '连接失败（拒绝/超时）';
        if (/m3u8 请求被拒/.test(n)) return `m3u8 请求失败（HTTP ${f.status || '?'}）`;
        if (/层级超过/.test(n)) return 'HLS 层级过深（>3 跳）';
        if (/无分片/.test(n)) return 'm3u8 空列表';
        if (/timeout/i.test(n)) return '连接超时';
        if (/异常/.test(n)) return '探测异常';
        if (/^0 /.test(n)) return '连接失败 / DNS';
        return '内容不是媒体（格式不符）';
      };
      p.fails.forEach((f) => { const k = reason(f); bucket[k] = (bucket[k] || 0) + 1; });
      console.log('\n  ' + paint('失败原因归类', C.yellow));
      Object.entries(bucket).sort((a, b) => b[1] - a[1]).forEach(([k, v]) => console.log('   ' + padS(v, 4) + '  ' + k));
      const cap = LOG.full ? p.fails.length : 12;
      console.log('\n  ' + paint(`失败明细（${Math.min(cap, p.fails.length)}/${p.fails.length} 条，完整 URL 不截断` +
        `${cap < p.fails.length ? '；--debug-full 全展开' : ''}）`, C.red));
      p.fails.slice(0, cap).forEach((f) => {
        console.log('   ' + paint('✘', C.red) + ' ' + padE(trunc(f.item, 34), 36) + padE(f.kind, 10) + f.note);
        console.log('     ' + f.url);
      });
    }
  }

  console.log('\n' + paint('  接口明细', C.bold));
  console.log('  ' + padE('接口', 30) + padS('次数', 6) + padS('ok', 5) + padS('失败', 5) +
    padS('流量', 8) + padS('平均', 8) + padS('TTFB', 8) + '  业务码');
  console.log('  ' + '─'.repeat(88));
  Object.entries(r.byPath).sort((a, b) => b[1].n - a[1].n).forEach(([pn, v]) => {
    console.log('  ' + padE(pn, 30) + padS(v.n, 6) + padS(v.ok, 5) + padS(v.n - v.ok, 5) +
      padS(fmtBytes(v.bytes), 8) + padS(fmtMs(Stats.pct(v.ms, 0.5)), 8) + padS(fmtMs(Stats.pct(v.ttfb, 0.5)), 8) +
      '  ' + Object.entries(v.codes).map(([c, n]) => `${c}×${n}`).join(' '));
  });

  if (s.checks.length) {
    console.log('\n' + paint('  自检结论', C.bold));
    s.checks.forEach((c) => {
      const mark = c.skip ? paint('–', C.gray) : c.ok ? paint('✔', C.green) : paint('✘', C.red);
      console.log('  ' + mark + ' ' + padE(c.name, 16) + String(c.detail == null ? '' : c.detail));
    });
    const bad = s.checks.filter((c) => !c.ok && !c.skip);
    console.log('  ' + '─'.repeat(74));
    console.log('  ' + (bad.length
      ? paint(`${bad.length} 项未通过：${bad.map((c) => c.name).join('、')}`, C.yellow)
      : paint('全部通过（含未检测项）', C.green)));
  }
  console.log('');
}

// ═══════════════════════════ 重点测试矩阵（UI 路径） ═══════════════════════════
/**
 * 用户指定范围：直播（首页 → 电视台）+ 影视（光影岁月 / 新视界）
 * 名称只是「首选匹配」；服务端调整后由 buildPlan 自动跟随实际返回结构
 */
const FOCUS = {
  liveBoards: ['总台频道', '超高清频道', '卫视频道', '地面频道', '教育台'],
  vodParents: ['光影岁月'],
  vodBoards: ['流金岁月', '儿时记忆', '英雄儿女', '烽火岁月', '光影留声'],
  columnBoards: ['纪录片', '文化', '历史', '体育', '影视剧', '动画片'],
};

// ═══════════════════════════ 自检 ═══════════════════════════
function selftest() {
  const cases = [
    {
      name: 'HAR 真实 sign（version/getNewsVersion）',
      got: signApi('https://api.chinaaudiovisual.cn/version/getNewsVersion',
        'token=0ecaN%2FDwCNnZnOv8f5EZTvLuMS3Y4xDfhtQQtMh6uxc%3D&type=2&version=1.1.3', 1796981091234),
      want: 'bbX03s/V6/RzxGK5QFMUogBX3szwR96BxYr58A8PItEZZV2vXtTBZG4/t9MPNI02Mzvmt9XTUvjXJrOgNFX5EinpmZA46J5mfKyuzGmfxOu2ABKb0b6fg6sdzSyXf8EjSdct6aYuMAKikcVw97shOatqSJ3jvQ4dWyKkkd7DSQP2Nl+JaOG3sKjRqvjVZLX4UZ/CZ7MdvdMh2x2bA+FyRZCtNYJ/TXIgiRCh+gPrAr6VmIu3lbd00AGB5Vnz30mL',
    },
    {
      name: '媒体签名结构（time 为字符串）',
      got: signFile('geHuaLive', 1796981091234),
      want: aesSign('{"time":"1796981091234","file":"geHuaLive"}'),
    },
    {
      name: 'curl 单行可粘贴',
      got: curlLine('https://x/y', { a: '1', b: '2' }, 'k=v'),
      want: "curl -sS -X POST 'https://x/y' -H 'a: 1' -H 'b: 2' --data-raw 'k=v'",
    },
  ];
  let ok = 0;
  for (const c of cases) {
    const hit = c.got === c.want;
    ok += hit ? 1 : 0;
    console.log(`${hit ? paint('✔', C.green) : paint('✘', C.red)} ${c.name}`);
    if (!hit) console.log('  got : ' + c.got + '\n  want: ' + c.want);
  }
  console.log(`\n自检 ${ok}/${cases.length}`);
  return ok === cases.length;
}

// ═══════════════════════════ CLI ═══════════════════════════
function parseArgs(argv) {
  const a = {
    token: process.env.CNAV_TOKEN || '', boards: [], channel: [], limit: 0, maxPages: 0,
    play: true, json: '', curlOut: '', exportDir: '', exportOnly: 'all', verbose: false, debug: false, full: false, color: true,
    quiet: false, brief: false, noCache: false, har: '', timeout: 20000, retries: 3,
    keepUnsignedVod: false, refreshVod: true, refreshDefinition: 'HD', refreshWorkers: 8, refreshLimit: 0,
    authRefresh: '', authRefreshTimeout: 15000,
    delay: 150, section: [1, 2, 3], all: false, help: false, selftest: false,
    playLimit: 40, epSample: 2, playMode: 'cohort', cohortN: 2, cohortRetry: 1, liveMode: 'full', liveSample: 0, playUA: UA, playUAName: 'probe', verifyOnly: false, probeIssue: true, curl: true,
  };
  for (let i = 0; i < argv.length; i++) {
    const k = argv[i], v = argv[i + 1];
    const num = () => (v !== undefined && !v.startsWith('--') ? (i++, Number(v)) : undefined);
    const str = () => (v !== undefined && !v.startsWith('--') ? (i++, String(v)) : '');
    switch (k) {
      case '--token': a.token = str(); break;
      case '--boards': a.boards = String(str()).split(/[,，\s]+/).filter(Boolean); break;
      case '--channel': a.channel = String(str()).split(/[,，\s]+/).filter(Boolean); break;
      case '--limit': a.limit = num() || 0; break;
      case '--max-pages': a.maxPages = num() || 0; break;
      case '--play-limit': a.playLimit = num() ?? 40; break;
      case '--play-mode': a.playMode = str() === 'full' ? 'full' : 'cohort'; break;
      case '--live-mode': a.liveMode = str() === 'cohort' ? 'cohort' : 'full'; break;
      case '--live-sample': a.liveSample = Math.max(0, num() ?? 0); break;
      case '--play-ua': {
        const k = str() || 'probe';
        if (Object.prototype.hasOwnProperty.call(PLAY_UA, k)) {
          a.playUAName = k; a.playUA = PLAY_UA[k];
        } else { LOG.warn(`未知 UA 预设 ${k}（可用 ${Object.keys(PLAY_UA).join('/')}）`); }
        break;
      }
      case '--cohort': a.cohortN = Math.max(1, num() ?? 2); break;
      case '--cohort-retry': a.cohortRetry = Math.max(0, num() ?? 1); break;
      case '--ep-sample': a.epSample = num() ?? 2; break;
      case '--timeout': a.timeout = num(); break;
      case '--retries': a.retries = num(); break;
      case '--delay': a.delay = num(); break;
      case '--section': a.section = str().split(',').map(Number); break;
      case '--no-play': a.play = false; break;
      case '--all': a.all = true; break;
      case '--json': a.json = str(); break;
      case '--curl-out': a.curlOut = str(); break;
      case '--export': a.exportDir = str() || 'out'; break;
      case '--export-only': {
        const s = str();
        a.exportOnly = s === 'live' || s === 'vod' ? s : 'all';
        break;
      }
      case '--keep-unsigned-vod': a.keepUnsignedVod = true; break;
      case '--refresh-vod': a.refreshVod = true; break;
      case '--no-refresh-vod': a.refreshVod = false; break;
      case '--refresh-definition': {
        const s = String(str()).toUpperCase();
        if (['LD', 'SD', 'HD'].includes(s)) a.refreshDefinition = s;
        else LOG.warn(`未知清晰度 ${s}（可用 LD/SD/HD，沿用 ${a.refreshDefinition}）`);
        break;
      }
      case '--refresh-workers': a.refreshWorkers = Math.max(1, num() ?? 8); break;
      case '--refresh-limit': a.refreshLimit = Math.max(0, num() ?? 0); break;
      case '--auth-refresh': a.authRefresh = str() || 'out'; break;
      case '--auth-refresh-timeout': a.authRefreshTimeout = Math.max(1000, num() ?? 15000); break;
      case '--no-curl': a.curl = false; break;
      case '--verbose': a.verbose = true; break;
      case '--debug': case '-d': a.debug = true; a.verbose = true; break;
      case '--debug-full': a.debug = true; a.verbose = true; a.full = true; break;
      case '--brief': a.brief = true; break;
      case '--no-color': a.color = false; break;
      case '--no-cache': a.noCache = true; break;
      case '--no-probe': a.probeIssue = false; break;
      case '--token-from-har': a.har = str(); break;
      case '--verify-only': a.verifyOnly = true; break;
      case '--quiet': a.quiet = true; break;
      case '--selftest': a.selftest = true; break;
      case '-h': case '--help': a.help = true; break;
      default: break;
    }
  }
  return a;
}

/**
 * ── 播放列表导出（--export <dir> / --export-only <all|live|vod>）──────────
 * 把本轮巡检的地址导成 IPTV 规范 m3u8（默认 6 个产物），供 VLC / mpv / PotPlayer /
 * IPTVChecker 本地直接打开：
 *   <dir>/live.m3u8        直播：完整 m3u8 直链（跟随 302 后的最终地址）+ IPTV 规范头部
 *                          （#EXTM3U x-tvg-url / #EXTGRP / #EXTVLCOPT:http-user-agent /
 *                            #EXTINF 的 tvg-id/tvg-name/tvg-logo/group-title）
 *   <dir>/vod.m3u8         影视全量 vod 直链（?sign= 内嵌）+ #EXTGRP 分组；镜像亦在其中
 *   <dir>/vod-tv.m3u8      电视剧子集       <dir>/vod-movie.m3u8  电影/栏目子集
 *   <dir>/groups.txt       分组清单          <dir>/说明.txt  生成/预计失效/UA 要求/403 排查
 *
 * --export-only live 只写 live.m3u8 + 说明.txt；vod 只写 4 个 VOD 侧文件 + 说明.txt；
 * all（默认）写全部 6 个。说明.txt 按范围裁剪内容并带上重新生成命令。
 * 该参数只控制「写哪些文件」，不改变采集与播放校验范围（由 --boards/--limit/--no-play 决定）。
 * 直播只从本次实测可播（play.ok=true）的记录取地址，且不与历史合并；VOD 来自采集阶段
 *   api 记录的 addrs[]，故 --all --no-play --export-only vod 可跳过全部拉流、最快且完整。
 * EPG / UA 可用环境变量 CNAV_EPG_URL / CNAV_PLAYER_UA 覆盖。
 *
 * 直播为什么用完整 m3u8 而不是其中的某个 ts 分片：
 *   storage/geHuaLive 带 sign 头请求会 302 跳到 CDN 完整 m3u8（audiovisual.vsd.gehua.net.cn/…/CCTV1HD_1200.m3u8?…auth_key=…）。
 *   这个直链把认证内嵌在 URL query，播放器自己拉它会持续取最新分片；而 m3u8 里的某个 .ts 只是几分钟的
 *   滚动窗口，导出后很快 404 → 所以绝不导出分片。checkPlay 里已把第一跳 finalUrl 记为 masterUrl。
 *
 * 影视为什么能全量：所有点播地址在采集阶段的 api 记录 addrs[] 里就是全量的（裸 ?sign= 形态），
 *   不依赖 playback 抽样。这里直接从 addrs[] 汇总，避免只导 23 条同类抽样代表；
 *   CDN 强制 auth_key 时再经 B.9 现取 302 把每个 videoId 换成服务端现签地址（见 docs/18）。
 *
 * 时效：auth_key / txTime 都有时间窗，裸 ?sign= 自 12-24 起已不被 CDN 认可。文件头写明
 *   「生成时间 / 预计失效时间」（取所有 URL 里能解析出的最早到期时刻）：
 *   A 型 B.9 现签 <到期>-0-0-<md5> 首字段即到期、TTL 4h；B 型 gehua 首字段是签发时刻、+2h 到期；
 *   无可解析字段时按生成 +4h（B.9 TTL）保守提示。两种形态见 docs/18 §2。
 */
function expiryOf(url) {
  // 返回 URL 里能解析出的到期时间戳（毫秒），解析不到返回 0
  let q;
  try { q = new URL(String(url)).searchParams; } catch (_) { return 0; }
  const ak = q.get('auth_key');
  if (ak) {
    const ts = Number(String(ak).split('-')[0]);
    // A 型 B.9 现签：首字段就是到期时刻（TTL 4h）；B 型 gehua：首字段是签发时刻，+2h 才是到期
    if (isVodAuthKey(ak)) return ts * 1000;
    if (ts > 1e9) return (ts + GEHUA_AUTH_TTL_SEC) * 1000;
  }
  const tx = q.get('txTime');
  if (tx) {
    const ts = parseInt(tx, 16);
    if (ts > 1e9) return ts * 1000;
  }
  // 部分 CDN 用 t / expire / ws 的秒级字段
  for (const k of ['t', 'expire', 'expires', 'ts']) {
    const v = Number(q.get(k) || 0);
    if (v > 1e9 && v < 4e9) return v * 1000;
  }
  return 0;
}

/**
 * 导出前探测 CDN 鉴权形态（2026-12-24 起 vod.chinaaudiovisual.cn 启用 auth_key URL 鉴权）。
 * 只发 1 个 Range: bytes=0-1，读 x-tengine-error / x-oss-cdn-auth，决定导出走哪条路径：
 *   auth_key → 边缘强制 auth_key；默认经 B.9 现取 302 把裸地址换成现签可播地址（--no-refresh-vod 才回退到过滤）
 *   open     → 未启用，沿用旧行为全量导出（服务端回滚时自动恢复）
 *   unknown  → 探测失败/无样本，不现取不过滤，仅在头部与说明里提示
 * 详见 docs/16-点播403根因与CDN鉴权变更.md、docs/18-点播auth_key现取302修复路径.md。
 */
async function detectVodAuthMode(ctx) {
  let sample = '';
  for (const r of LOG.records) {
    if (r.phase !== 'api') continue;
    for (const a of (r.addrs || [])) {
      const u = String((a && a.url) || '');
      if (/^https?:\/\/vod\.chinaaudiovisual\.cn\//i.test(u) && !/[?&]auth_key=/.test(u)) { sample = u; break; }
    }
    if (sample) break;
  }
  if (!sample) return { mode: 'unknown', reason: '本次采集没有可探测的点播裸地址', sample: '' };
  try {
    const r = await httpGet(sample, { 'User-Agent': ctx.playUA || UA }, {
      timeout: Math.min(ctx.timeout || 20000, 12000), range: '0-1', echo: false,
      maxBytes: 4096, cat: 'media', purpose: '导出前 CDN 鉴权形态探测',
    });
    const te = (r.headers && r.headers.get('x-tengine-error')) || '';
    const ca = (r.headers && r.headers.get('x-oss-cdn-auth')) || '';
    if (/^success$/i.test(ca) || (r.status >= 200 && r.status < 300)) {
      return { mode: 'open', reason: `无 auth_key 亦可访问（HTTP ${r.status}）`, sample };
    }
    if (/no url arg auth_key/i.test(te)) {
      return { mode: 'auth_key', reason: `x-tengine-error: ${te}`, sample };
    }
    return { mode: 'unknown', reason: `HTTP ${r.status} · x-tengine-error=${te || '-'}`, sample };
  } catch (e) {
    return { mode: 'unknown', reason: '探测异常 ' + e.message, sample };
  }
}

/* ── 点播 auth_key 现取（B.9 /storage/video/<videoId>.mp4 → 302 现签）─────────────────
 * 12-24 后 vod.chinaaudiovisual.cn 强制 auth_key，但 API 的 playURL 仍是裸 ?sign=。
 * 服务端在播放前提供现取通道（docs/01 B.9 由 206 改为 302，见 docs/18）：
 *   GET  https://api.chinaaudiovisual.cn/storage/video/<videoId>.mp4?definition=HD
 *   sign: signFile('<videoId>.mp4')   ← 项目本地现签即可，无需 CDN 私钥
 *   → 302 Location: https://vod.chinaaudiovisual.cn/...-sd.mp4?auth_key=<到期>-0-0-<md5>
 * 首字段是【到期时刻】(A 型)，TTL 实测 14400s = 4h；sign 头必需、设备头非必需；
 * ?definition=LD|SD|HD 可选档（全量 HD 实测 10088/10088 成功）。
 * 这是恢复全量点播可播的正式路径，已接入 --export 主流程（默认开启）。
 */
const VOD_VID_RE = /^https?:\/\/vod\.chinaaudiovisual\.cn\/([0-9a-f]{32})\//i;
const REFRESH_UA = 'aliplayer(appv=1.1.3(1)&av=7.2.0&av2=7.2.0_44961375&os=iOS&ov=16.2&dm=iPhone15,3)';

/** 用 redirect:'manual' 只取 302 的 Location，不跟随、不下载视频（所有请求仍走 netFetch 单一出口）。 */
async function resolveVodAuthKey(videoId, opt = {}) {
  const def = opt.definition || 'HD';
  const url = `${API}/storage/video/${videoId}.mp4?definition=${encodeURIComponent(def)}`;
  const r = await httpGet(url, {
    'User-Agent': REFRESH_UA,
    'X-Device-ID': 'edaf387a73794d978fa712cf233899a6',
    'version': APP_VER,
    'Referer': `${API}/`,
    'sign': signFile(`${videoId}.mp4`),
  }, {
    timeout: opt.timeout || 15000, range: '0-1023', redirect: 'manual', maxBytes: 0,
    cat: 'media', purpose: `点播现取 auth_key [${videoId.slice(0, 8)}…]`, echo: false,
  });
  const loc = (r.headers && r.headers.get('location')) || '';
  return /^https?:\/\/vod\.chinaaudiovisual\.cn\//i.test(loc) && /[?&]auth_key=/.test(loc) ? loc : '';
}

/** 并发批量现取：按 videoId 去重（同 id 的 ld/sd/hd 只需换一次），成功后原地重写 entry.url。 */
async function refreshVodAuthKeys(entries, opt = {}) {
  const byVid = new Map();
  for (const e of entries) {
    const u = String(e.url || '');
    const m = VOD_VID_RE.exec(u);
    if (m && !/[?&]auth_key=/.test(u)) {
      if (!byVid.has(m[1])) byVid.set(m[1], []);
      byVid.get(m[1]).push(e);
    }
  }
  let vids = [...byVid.keys()];
  const totalAll = vids.length;
  if (opt.limit) vids = vids.slice(0, opt.limit);
  const st = {
    total: totalAll, tried: vids.length, ok: 0, fail: 0, replaced: 0,
    definition: opt.definition || 'HD', workers: opt.workers || 8,
    expires: [], ms: 0, limit: opt.limit || 0,
  };
  const t0 = Date.now();
  let cur = 0;
  const worker = async () => {
    for (;;) {
      const i = cur++;
      if (i >= vids.length) return;
      const vid = vids[i];
      let loc = '';
      for (let k = 0; k <= (opt.retries ?? 2) && !loc; k++) {
        try { loc = await resolveVodAuthKey(vid, opt); }
        catch (_) { loc = ''; }
        if (!loc && k < (opt.retries ?? 2)) await sleep(300 * (k + 1));
      }
      if (!loc) { st.fail += 1; continue; }
      st.ok += 1;
      const m = /auth_key=(\d+)-/.exec(loc);
      if (m) st.expires.push(Number(m[1]) * 1000);
      for (const e of byVid.get(vid)) { e.url = loc; st.replaced += 1; }
    }
  };
  if (vids.length) await Promise.all(Array.from({ length: Math.min(st.workers, vids.length) }, worker));
  st.ms = Date.now() - t0;
  return st;
}

/**
 * 播放列表导出（--export）：把实测/采集到的可播地址写成 VLC 可直接打开的 m3u8。
 *  - live.m3u8   直播：一律用「完整 m3u8 直链」（跟随 302 后的 masterUrl），认证内嵌 URL，可持续播放。
 *  - vod.m3u8    影视：全量地址，用 #EXTGRP 标准标签按「电视剧/剧名」「电影/栏目」分组。
 *  - vod-tv.m3u8 / vod-movie.m3u8  同一批地址按大类拆分的两个列表（方便单独导入）。
 *  - groups.txt  分组清单（组名 → 条数 → 代表标题）。
 *  - 说明.txt    生成时间、预计失效时间、403 排查提示。
 *
 * 分组依据（服务端原生元数据，采集时写入 addrs 的 vk/vg/vb）：
 *   vk=kind(电影/电视剧/剧集)  vg=group(剧名/专题)  vb=栏目名
 * 老数据没有这些字段时，回退用 note/label/purpose 推断。
 */
/**
 * @param {string} only 导出范围：'all'(默认) / 'live'(只写 live.m3u8+说明.txt) /
 *                      'vod'(只写 vod*.m3u8+groups.txt+说明.txt)
 * 注意：只控制「写哪些文件」，不改变采集/播放校验范围（那由 --boards/--limit 等决定）。
 */
async function exportPlaylists(ctx, dir, only = 'all', opt = {}) {
  const wantLive = only === 'all' || only === 'live';
  const wantVod = only === 'all' || only === 'vod';
  // CDN 已启用 auth_key 时：先把裸 ?sign= 地址经 B.9 现取 302 换成服务端现签地址，
  // 现取失败/未覆盖的残余裸地址仍按旧策略丢弃（--keep-unsigned-vod 可保留）。
  const authMode = opt.authMode || { mode: 'unknown', reason: '' };
  const doRefresh = authMode.mode === 'auth_key' && opt.refresh !== false && wantVod;
  const dropUnsigned = authMode.mode === 'auth_key' && !opt.keepUnsigned;
  let unsignedDropped = 0;
  let refreshStat = null;
  const live = [], vod = [], mirror = [];
  const boardOf = (r) => {
    const p = String(r.purpose || '');
    const m = p.match(/[›>]?\s*([^·›>]+?)(?:\s*第\s*\d+\s*页|\s*清单|\s*$)/);
    return m ? m[1].trim() : '';
  };

  // ── 直播元数据：从 api 阶段 addrs[kind=live] 提取 频道名 → {logo, code} ──
  // note 形如「code=27748  · 封面 https://api.chinaaudiovisual.cn/storage/216*216*xxx.jpg」
  const liveMeta = {};
  const normName = (s) => String(s || '').replace(/[\s·•\-—_（）()]/g, '').replace(/超高清|4K/gi, '').toLowerCase();
  for (const r of LOG.records) {
    for (const a of (r.addrs || [])) {
      if (!a || a.kind !== 'live' || !a.label) continue;
      const note = Array.isArray(a.note) ? a.note.join(' ') : String(a.note || '');
      const code = (note.match(/code=(\d+)/) || [])[1] || '';
      const logo = (note.match(/(https?:\/\/[^\s]+?\.(?:jpe?g|png))/i) || [])[1] || '';
      const key = normName(a.label);
      if (!liveMeta[key] || (logo && !liveMeta[key].logo)) {
        liveMeta[key] = { logo, code, name: String(a.label).trim() };
      }
    }
  }

  // ── 直播：只从实测可播的 play 记录取「完整 m3u8」直链 ──
  for (const r of LOG.records) {
    if (r.phase !== 'play' || !r.ok || r.kind !== 'live') continue;
    const src = String(r.url || '');
    let url = String(r.masterUrl || '');
    if (!/^https?:\/\//i.test(url)) url = '';
    if (!url && /\.m3u8(\?|$)/i.test(src) && !r.header) url = src;
    if (url && /^https?:\/\//i.test(url)) {
      const title = r.title || '';
      const board = r.board || boardOf(r);
      // 纯频道名（去 board 前缀）用于 tvg-name / tvg-id / 查台标
      const short = title.includes('·') ? title.split('·').pop().trim() : title;
      const meta = liveMeta[normName(short)] || liveMeta[normName(title)] || {};
      live.push({ board, title, short, url, logo: meta.logo || '', code: meta.code || '', tvgId: meta.code || normName(short) });
    }
  }

  // ── 影视：全量（采集阶段 api 记录 addrs[]），携带分组元数据 ──
  for (const r of LOG.records) {
    if (r.phase !== 'api') continue;
    const board = boardOf(r);
    for (const a of (r.addrs || [])) {
      if (a.kind !== 'vod' && a.kind !== 'mirror') continue;
      const url = String(a.url || '');
      if (!/^https?:\/\//i.test(url)) continue;
      const kindTag = Array.isArray(a.note) ? (a.note[0] || '') : String(a.note || '');
      const label = String(a.label || '').replace(/…$/, '');
      const entry = {
        board, title: label, url, note: kindTag,
        vk: String(a.vk || ''), vg: String(a.vg || '').replace(/…$/, '').trim(),
        vb: String(a.vb || '').replace(/…$/, '').trim(),
      };
      if (/[?&]sign=/.test(url)) {
        // CDN 要求 auth_key 时，本地现签的 ?sign= 不是有效凭证；
        // 开启现取则先全量收集（下面统一换取并重写 URL），否则按旧策略直接丢弃。
        if (dropUnsigned && !doRefresh && /^https?:\/\/vod\.chinaaudiovisual\.cn\//i.test(url) && !/[?&]auth_key=/.test(url)) {
          unsignedDropped += 1;
          continue;
        }
        vod.push(entry);
      } else mirror.push({ ...entry, header: signFile(baseName(url)) });
    }
  }
  // 注：不再从 play 阶段补充 vod。play 记录里的 URL 是现签的（sign 值与 api addrs 不同），
  // 会与 api 全量地址重复且丢失剧名/栏目元数据；api addrs[] 已是全量，足以覆盖所有可播地址。

  // ── 点播 auth_key 现取（auth_key 模式默认开启，--no-refresh-vod 关闭）────────────
  // 把每个裸 ?sign= 地址按 videoId 经 B.9 现取 302 换成服务端现签地址（TTL 4h），
  // 于是 --export 直接产出全量可播列表，无需再手动跑外部工具。
  if (doRefresh) {
    LOG.info(`点播现取 auth_key：${vod.filter((x) => /[?&]sign=/.test(x.url)).length} 条裸地址按 videoId 去重后并发换取` +
      `（${opt.refreshWorkers || 8} 并发 · ${opt.refreshDefinition || 'HD'} 档${opt.refreshLimit ? ` · 限 ${opt.refreshLimit} 个 id` : ''}）…`);
    refreshStat = await refreshVodAuthKeys(vod, {
      definition: opt.refreshDefinition || 'HD', workers: opt.refreshWorkers || 8,
      limit: opt.refreshLimit || 0, timeout: Math.min(ctx.timeout || 20000, 15000), retries: 2,
    });
    LOG.ok(`点播现取完成：${refreshStat.ok}/${refreshStat.tried} 个 videoId 成功，重写 ${refreshStat.replaced} 条地址，` +
      `耗时 ${(refreshStat.ms / 1000).toFixed(1)}s` +
      (refreshStat.expires.length
        ? `，最早到期 ${new Date(Math.min(...refreshStat.expires)).toLocaleString('zh-CN', { hour12: false })}` : ''));
    if (refreshStat.fail) LOG.warn(`现取失败 ${refreshStat.fail} 个 videoId（对应裸地址按 --keep-unsigned-vod 策略处理）`);
  }
  // 现取后仍残留的裸地址（失败 / 被 --refresh-limit 截断 / 关闭现取时）必然 403，默认丢弃
  if (dropUnsigned) {
    for (let i = vod.length - 1; i >= 0; i--) {
      const u = String(vod[i].url || '');
      if (/^https?:\/\/vod\.chinaaudiovisual\.cn\//i.test(u) && !/[?&]auth_key=/.test(u)) {
        vod.splice(i, 1); unsignedDropped += 1;
      }
    }
  }

  // 去重时优先保留「元数据更全」的一条：若同一 url 出现多次，
  // 若它排在 api 条目前面会覆盖掉正确的剧名/栏目分组。用 richer 先排序再去重。
  const score = (x) => (x.vk ? 2 : 0) + (x.vg ? 1 : 0) + (x.vb ? 1 : 0);
  const dedup = (arr) => {
    const byUrl = new Map();
    for (const x of arr) {
      const prev = byUrl.get(x.url);
      if (!prev || score(x) > score(prev)) byUrl.set(x.url, x);
    }
    return [...byUrl.values()];
  };
  const L = dedup(live), V = dedup(vod), M = dedup(mirror);

  // ── 分组：返回 {cat, name}；cat ∈ 电视剧/电影/栏目 ──
  const groupOf = (x) => {
    const vk = String(x.vk || '');
    const vg = String(x.vg || '').trim();
    const vb = String(x.vb || '').trim();
    const n0 = String(x.note || '');
    const isTV = vk === '电视剧' || vk === '剧集' || n0.startsWith('剧集') || n0.startsWith('电视剧');
    const isMovie = vk === '电影' || n0.startsWith('电影');
    if (isTV) return { cat: '电视剧', name: vg || x.title || '未命名剧集' };
    if (isMovie) return { cat: '电影', name: vb || '电影' };
    return { cat: '栏目', name: vb || n0.split('·')[0].trim() || '其他' };
  };
  // 给每条打上分组，供 EXTGRP / 分列表 / 清单共用
  const tagGroups = (arr) => arr.map((x) => ({ ...x, g: groupOf(x) }));
  const VT = tagGroups(V), MT = tagGroups(M);

  // ── 时效 ──
  const generated = Date.now();
  const fmtDT = (ms) => {
    const d = new Date(ms);
    const p = (n) => String(n).padStart(2, '0');
    return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())} ${p(d.getHours())}:${p(d.getMinutes())}:${p(d.getSeconds())}`;
  };
  const genStr = fmtDT(generated);
  const expiryOfList = (arr) => {
    const raw = arr.map((x) => expiryOf(x.url)).filter((t) => t > 0);
    const sane = raw.filter((t) => t > generated && t - generated < 7 * 86400 * 1000);
    if (sane.length) {
      const rejected = raw.length - sane.length;
      return { ms: Math.min(...sane),
        note: `取本列表主流到期时刻的最早者（${sane.length}/${arr.length} 条有效；剔除 ${rejected} 条陈旧/超长异常值）` };
    }
    if (raw.length) return { ms: generated + 7 * 86400 * 1000, note: `可解析 ${raw.length} 条但均为异常值（已过期或 >7 天），按 7 天标注；以实际遇 403 为准` };
    return { ms: generated + VOD_AUTH_TTL_SEC * 1000, note: '本列表无可解析到期字段，按 B.9 现签 auth_key 的 TTL 4h 保守标注（见 docs/18）' };
  };
  const expLive = expiryOfList(L);
  const expVod = expiryOfList([...V, ...M]);
  const expLiveStr = fmtDT(expLive.ms), expVodStr = fmtDT(expVod.ms);

  const esc = (s) => String(s || '').replace(/[\r\n#]+/g, ' ').trim();
  // M3U8 属性值内需转义双引号与反斜杠（tvg-id/tvg-name/tvg-logo/group-title）
  const attr = (s) => String(s == null ? '' : s).replace(/\\/g, '\\\\').replace(/"/g, '\\"').replace(/[\r\n]+/g, ' ').trim();
  const ext = (title) => `#EXTINF:-1,${esc(title)}`;

  try { fs.mkdirSync(dir, { recursive: true }); }
  catch (e) { LOG.warn(`创建导出目录 ${dir} 失败：${e.message}`); return { live: 0, vod: 0, mirror: 0, ok: false }; }

  const head = (label, n, expStr, expNote) => {
    // 播放验证说明：gehua 直播 CDN 有 Tengine UA ACL 白名单，IPTVChecker/aptv 需配置 UA
    // 才能播 gehua 频道（用户已实证）。vod 走阿里云 VOD，不受此限制。
    const uaNotes = /直播/.test(label) ? [
      '# ── 请求头要求（重要 · 播放器必读）──────────────────────',
      '# 本文件直播流须带【白名单 User-Agent】才能过 gehua CDN 的 Tengine UA ACL（子串黑名单，大小写不敏感）：',
      '#   ✅ 可用(实测200)：aliplayer(任意变体)、VLC、mpv、PotPlayer、curl、wget、ffmpeg(不含Lavf)、',
      '#        nPlayer、IJKPlayer、okhttp、java、python-requests、Dalvik、PerfectPlayer、cnav-probe、空UA',
      '#   ❌ 被拒(403)：UA 含 mozilla / chrome / lavf / go-http-client / tivimate 任一子串即拒',
      '#        （含在中间也拒、大小写不敏感；如 IPTVChecker 默认 TiviMate、ffmpeg 默认 Lavf/60.x 都会中招）',
      `# 每条流已随附 #EXTVLCOPT:http-user-agent=${PLAYER_UA}`,
      '#   VLC / IPTVChecker / aptv / Perfect Player 会自动读取该标签带 UA，通常无需再手动设置；',
      '#   若播放器忽略该标签，请在「设置 → User-Agent」手动填：VLC/3.0.20 LibVLC/3.0.20',
      '#       （或 App 抓包原值：aliplayer(appv=1.1.3(1)&av=7.2.0&os=iOS&ov=16.2&dm=iPhone15,3)）',
      `# 还须带【官方防盗链 Referer】=${APP_REFERER}：4K/地方台 CDN（东方/深圳/重庆/宁夏…）`,
      `#   的 m3u8 与 ts 分片都只认这个 Referer，不带必 403（与 UA / 出口 IP / 时效无关）。`,
      `# 每条流已随附 #EXTVLCOPT:http-referrer=${APP_REFERER}；`,
      '#   若播放器忽略该标签，请在「设置 → HTTP Referrer」手动填上述值（见 docs/10）。',
      '# 鉴权：URL 内已含 auth_key/txTime/sign（有效期见头部「预计失效时间」）；',
      '#   过期表现 403，重跑 --export 生成新地址。详见 docs/05 与 docs/10。',
      '# ──────────────────────────────────────────────────',
    ] : (authMode.mode === 'auth_key' ? [
      '# ── 点播鉴权（重要 · 2026-12-24 变更）──────────────',
      '# vod.chinaaudiovisual.cn 已启用阿里云 CDN/OSS 的 auth_key URL 鉴权：',
      '#   CDN 边缘回报 x-tengine-error: denied by req auth: no url arg auth_key',
      '#   → 本地 AES 现签的 ?sign= 与 sign 请求头都不是 CDN 认可的凭证，裸地址一律 403。',
      ...(refreshStat ? [
        '# 本文件地址已由探针经 B.9 /storage/video/<vid>.mp4 现取 302 换取服务端现签 auth_key：',
        `#   现取 ${refreshStat.ok}/${refreshStat.tried} 个 videoId 成功 · 重写 ${refreshStat.replaced} 条 · ${refreshStat.definition} 档 · ${(refreshStat.ms / 1000).toFixed(1)}s`,
        `#   auth_key 首字段是【到期时刻】，TTL ${VOD_AUTH_TTL_SEC / 3600}h；日常刷新用 --auth-refresh out（几分钟，docs/19），每周一次 --export 全量重采。`,
      ] : [
        '# 本文件只包含 API 在 playURL 中直接下发 auth_key 的地址（可播；--no-refresh-vod 关闭了现取）。',
      ]),
      `#   残余无 auth_key 的裸地址已过滤 ${unsignedDropped} 条（加 --keep-unsigned-vod 可保留旧行为）。`,
      '# 判定与排障：python3 tools/diagnose-vod-auth.py <URL>；详见 docs/16。',
      '# 现取通道与证据链：docs/18；高频轻量认证刷新 --auth-refresh 见 docs/19；',
      '#   独立批量工具 tools/refresh-vod-auth.py 用于单条复核 / 调试（日常刷新优先 --auth-refresh）。',
      '# ──────────────────────────────────────────────────',
    ] : [
      '# ── 播放验证 ──────────────────────────────────────',
      '# 本文件为阿里云 VOD 直链，不受 gehua UA 白名单限制，VLC/mpv/PotPlayer 直接可播',
      ...(authMode.mode === 'unknown'
        ? [`# CDN 鉴权形态未探明（${trunc(authMode.reason || '无样本', 60)}），如遇 403 先跑 tools/diagnose-vod-auth.py`]
        : []),
      '# 若 403：先读响应头 x-tengine-error，别只看「预计失效时间」（见 docs/16）',
      '# 直播频道的 gehua UA 白名单配置说明见 live.m3u8 头部',
      '# ──────────────────────────────────────────────────',
    ]);
    const isLive = /直播/.test(label);
    const m3uHead = isLive && EPG_URL
      ? `#EXTM3U x-tvg-url="${attr(EPG_URL)}"` : '#EXTM3U';
    return [
      m3uHead,
      `# 中国视听 · ${label} · ${n} 条`,
      `# 生成时间: ${genStr}`,
      `# 预计失效时间: ${expStr}  ← ${expNote}`,
      ...(isLive ? [
        '# 时效口径：gehua auth_key(B 型) 首字段是【签发时刻】，实测有效期约 +2 小时（本文件失效时间已按此折算）；',
        '#   旧版本曾把签发时刻误当到期时刻，标注比实际早约 2 小时——若按旧标注判过期会误判，以遇 403 为准。',
      ] : (refreshStat ? [
        '# 时效口径：本文件点播地址是 B.9 现签 A 型 auth_key=<到期时刻>-0-0-<md5>，TTL 4 小时；',
        '#   首字段就是到期时刻，文件头「预计失效时间」直接取最早者，不按 gehua +2h 折算（docs/18 §2）。',
      ] : [
        '# 时效口径：gehua B 型首字段是签发时刻(+2h)；B.9 现签 A 型首字段是到期时刻(TTL 4h)；',
        '#   expiryOf() 按形态分别折算，详见 docs/18 §2；以实际遇 403 为准。',
      ])),
      '# 过期表现：CDN 返回 403；届时重跑 --export 生成新地址即可',
      ...uaNotes,
      isLive
        ? '# 频道行遵循 IPTV M3U8 规范：#EXTINF:-1 tvg-id="" tvg-name="" tvg-logo="" group-title="",显示名'
        : '# 分组用标准 #EXTGRP 标签，VLC/IPTVChecker 可按 Group 筛选',
      '#',
    ];
  };

  // 写带分组的影视条目（#EXTGRP 放在 #EXTINF 前）
  const writeVodEntries = (lines, arr) => {
    let lastG = null;
    arr.forEach((x) => {
      const gname = `${x.g.cat}/${x.g.name}`;
      if (gname !== lastG) { lines.push(`#EXTGRP:${esc(gname)}`); lastG = gname; }
      const hdr = x.header ? `#EXTVLCOPT:http-header=sign: ${x.header}\n` : '';
      lines.push(hdr + ext(`${x.g.cat==='电视剧'?x.g.name:x.title}${x.title && x.g.cat==='电视剧'?' · '+x.title:''}${x.note?' · '+String(x.note).split('·')[0].trim():''}`));
      lines.push(x.url);
    });
  };

  // live.m3u8（IPTV M3U8 规范：tvg-id/tvg-name/tvg-logo/group-title + 请求头标签）
  const liveLines = head('电视台直播（完整 m3u8）', L.length, expLiveStr, expLive.note);
  let lastLiveGroup = null;
  L.forEach((x) => {
    // 分组：标准 #EXTGRP + tvg group-title，方便 IPTVChecker/aptv 按组筛选
    const group = x.board || '直播';
    if (group !== lastLiveGroup) { liveLines.push(`#EXTGRP:${esc(group)}`); lastLiveGroup = group; }
    const display = x.short || x.title;
    const tvgName = display;
    const tvgId = x.tvgId || normName(display);
    // 请求头：VLC 系播放器读取该标签自动带白名单 UA + 官方 Referer 过 CDN ACL/防盗链
    liveLines.push(`#EXTVLCOPT:http-user-agent=${PLAYER_UA}`);
    liveLines.push(`#EXTVLCOPT:http-referrer=${APP_REFERER}`);
    liveLines.push(`#EXTINF:-1 tvg-id="${attr(tvgId)}" tvg-name="${attr(tvgName)}" tvg-logo="${attr(x.logo)}" group-title="${attr(group)}",${esc(display)}`);
    liveLines.push(x.url);
  });
  if (wantLive) fs.writeFileSync(path.join(dir, 'live.m3u8'), liveLines.join('\n') + '\n');

  // vod.m3u8（全量 + EXTGRP 分组）
  const vodLines = head('影视点播（全量·按剧名/栏目分组）', VT.length + MT.length, expVodStr, expVod.note);
  writeVodEntries(vodLines, VT);
  writeVodEntries(vodLines, MT);
  if (wantVod) fs.writeFileSync(path.join(dir, 'vod.m3u8'), vodLines.join('\n') + '\n');

  // 分大类列表：vod-tv.m3u8 / vod-movie.m3u8
  const tv = [...VT, ...MT].filter((x) => x.g.cat === '电视剧');
  const movie = [...VT, ...MT].filter((x) => x.g.cat !== '电视剧');
  const tvLines = head('电视剧（按剧名分组）', tv.length, expVodStr, expVod.note);
  writeVodEntries(tvLines, tv);
  if (wantVod) fs.writeFileSync(path.join(dir, 'vod-tv.m3u8'), tvLines.join('\n') + '\n');
  const movieLines = head('电影与栏目（按栏目分组）', movie.length, expVodStr, expVod.note);
  writeVodEntries(movieLines, movie);
  if (wantVod) fs.writeFileSync(path.join(dir, 'vod-movie.m3u8'), movieLines.join('\n') + '\n');

  // groups.txt 分组清单
  const gc = new Map();
  [...VT, ...MT].forEach((x) => {
    const k = `${x.g.cat}/${x.g.name}`;
    if (!gc.has(k)) gc.set(k, { n: 0, sample: x.title });
    gc.get(k).n++;
  });
  const groupLines = [
    '# 中国视听 · 影视分组清单', `生成于 ${genStr}`,
    `共 ${gc.size} 组；电视剧按剧名、电影/栏目按所属列表分组`, '',
  ];
  [...gc.entries()].sort((a, b) => b[1].n - a[1].n || a[0].localeCompare(b[0], 'zh'))
    .forEach(([k, v]) => groupLines.push(`${String(v.n).padStart(4)} 条  ${k}   （如：${v.sample}）`));
  if (wantVod) fs.writeFileSync(path.join(dir, 'groups.txt'), groupLines.join('\n') + '\n');

  const idx = [
    '# 中国视听 · 本地播放列表（英文文件名，便于脚本处理）',
    `生成于 ${genStr}`,
    `导出范围：${only === 'all' ? '直播 + 点播' : only === 'live' ? '仅直播' : '仅点播'}（--export-only ${only}）`, '',
    ...(wantLive ? [
      `- live.m3u8        直播频道 ${L.length} 条（完整 m3u8 直链，可持续播放）`,
      `  预计失效 ${expLiveStr} · ${expLive.note}`,
    ] : []),
    ...(wantVod ? [
      `- vod.m3u8         影视全量 ${VT.length + MT.length} 条（#EXTGRP 按剧名/栏目分组，推荐用这个）`,
      `  预计失效 ${expVodStr} · ${expVod.note}`,
      `- vod-tv.m3u8      电视剧 ${tv.length} 条（按剧名分组）`,
      `- vod-movie.m3u8   电影与栏目 ${movie.length} 条（按栏目分组）`,
      `- groups.txt       分组清单（${gc.size} 组）`,
    ] : []),
    ...(wantVod ? [
      '',
      '分组说明：',
      '- 电视剧：从剧集清单的剧名归组，多集合并到同一剧名（EXTGRP:电视剧/剧名）；',
      '- 电影：来自光影岁月各专题（流金岁月/儿时记忆…），按专题归组（EXTGRP:电影/专题）；',
      '- 栏目：新视界纪录片/体育/文化等，按栏目归组（EXTGRP:栏目/栏目名）；',
      '- IPTVChecker 导出 CSV 的 Group Name 列即读取 #EXTGRP，分组后不再显示 Unknown Group。',
    ] : []),
    ...(wantLive ? [
      '',
      'UA 限制说明（直播 gehua 频道，已实测 28 个 UA）：',
      '- gehua CDN 是 Tengine UA ACL「子串黑名单」(大小写不敏感)：UA 含 mozilla/chrome/lavf/go-http-client/tivimate 任一子串即 403，其余放行；',
      '- ✅ 可用 UA(实测200)：aliplayer(任意变体)、VLC、mpv、PotPlayer、curl、wget、ffmpeg/ffprobe(不含Lavf)、nPlayer、IJKPlayer、okhttp、java、python-requests、Dalvik、PerfectPlayer、cnav-probe、空UA；',
      '- ❌ 被拒 UA(403)：浏览器(Mozilla/Chrome/WebView)、含 Lavf/ 的 ffmpeg 默认 UA、Go-http-client(reqwest)、TiviMate(IPTVChecker默认)；子串在中间也拒、大小写不敏感；',
      '- App 抓包原值(可用)：aliplayer(appv=1.1.3(1)&av=7.2.0&av2=7.2.0_44961375&os=iOS&ov=16.2&dm=iPhone15,3)；',
      '- 用法：aptv/IPTVChecker → 设置 → User-Agent 填任一「可用 UA」即可播；vod 走阿里云 VOD 不受此限制；详见 docs/05。',
    ] : []),
    '',
    '失效时间说明（2026-12-24 复核，完整实测见 docs/15 / docs/18）：',
    '- auth_key 有两型：gehua/落库 B 型首字段是【签发时刻】（+2h 到期）；B.9 现签 A 型 <到期>-0-0-<md5>',
    '  首字段就是【到期时刻】（TTL 4h）。本文件点播地址属 A 型，expiryOf() 已按型分别折算。',
    '- 腾讯云 CSS 的 txTime 是 hex【到期时刻】，实测 = 签发 +1h；「预计失效」取可解析字段里最早到期者。',
    '- 第三方 auth_key / k&t / 无参数直链各有自己的规则，不套上面任一型口径；异常值在标注时被剔除。',
    ...(authMode.mode === 'auth_key' ? [
      '',
      '点播鉴权变更与现取修复（2026-12-24 实测，详见 docs/16 / docs/18）：',
      '- vod.chinaaudiovisual.cn 已启用阿里云 CDN/OSS 的 auth_key URL 鉴权，',
      '  裸地址响应头 x-tengine-error: denied by req auth: no url arg auth_key；',
      '- 旧的 docs/15「?sign= 无时效、可长期播放」结论已被服务端变更推翻：',
      '  ?sign= 是本地 AES 现签，CDN 不认；API 下发的 playURL 绝大多数也是裸地址；',
      ...(refreshStat ? [
        `- 本次探针已自动现取：${refreshStat.ok}/${refreshStat.tried} 个 videoId 成功，重写 ${refreshStat.replaced} 条`,
        `  （${refreshStat.definition} 档，${(refreshStat.ms / 1000).toFixed(1)}s）；auth_key 首字段是到期时刻，TTL ${VOD_AUTH_TTL_SEC / 3600}h。`,
        '- 到期后重跑 --export 会重新现取；workflow 每小时两次刷新可保持长期有效。',
      ] : [
        '- 本次未现取（--no-refresh-vod）：只保留 API 自带 auth_key 的少量地址。',
        '- 去掉 --no-refresh-vod 即可让探针自动恢复全量可播列表。',
      ]),
      `- 本次探测：${authMode.reason}；残余裸地址已过滤 ${unsignedDropped} 条；`,
      '- 复现判定：python3 tools/diagnose-vod-auth.py <URL>（读 x-tengine-error / x-oss-cdn-auth）；',
      '- 现取通道：GET /storage/video/<vid>.mp4 带 sign 头 → 302 现签 auth_key，项目本地现签即可、无需 CDN 私钥；',
      '  独立批量工具 tools/refresh-vod-auth.py；服务端回滚后探测返回 2xx 自动恢复旧导出行为。',
    ] : [
      '- 当前探测为 open：CDN 未强制 auth_key（服务端若回滚鉴权会自动走这条路径），裸地址可播。',
    ]),
    '',
    'VLC / mpv / PotPlayer 直接打开即可。若 403：先跑 tools/diagnose-vod-auth.py 读响应头，别只看「预计失效时间」。',
    '日常刷新（只换认证，几分钟，docs/19）： node src/cnav-probe.js --auth-refresh out',
    `全量重采（每周一次）： node src/cnav-probe.js <原巡检参数> --export out${only === 'all' ? '' : ` --export-only ${only}`}`,
  ].join('\n');
  // 修正脚本名（保持与实际一致）
  fs.writeFileSync(path.join(dir, '说明.txt'), idx.replace('cnav-probe.js', 'cnav-probe.js') + '\n');

  LOG.ok(`播放列表已导出到 ${path.resolve(dir)}/（--export-only ${only}）：` +
    (wantLive ? `live.m3u8(${L.length}) ` : '') +
    (wantVod ? `vod.m3u8(${VT.length + MT.length}, ${gc.size}组) 电视剧(${tv.length}) 电影/栏目(${movie.length})` : ''));
  if (authMode.mode === 'auth_key') {
    LOG.ok(`CDN 鉴权探测：auth_key（${trunc(authMode.reason, 70)}）` +
      (refreshStat ? ` · B.9 现取 ${refreshStat.ok}/${refreshStat.tried} 个 videoId（重写 ${refreshStat.replaced} 条）` : ' · --no-refresh-vod 已关闭现取') +
      (dropUnsigned ? ` · 残余裸地址已过滤 ${unsignedDropped} 条` : ' · --keep-unsigned-vod 已保留旧行为'));
  } else if (authMode.mode === 'unknown') {
    LOG.warn(`CDN 鉴权探测未定论（${trunc(authMode.reason, 70)}），未做过滤；如遇 403 请跑 tools/diagnose-vod-auth.py`);
  }
  return { live: L.length, vod: V.length, mirror: M.length, groups: gc.size, tv: tv.length, movie: movie.length, dir, generated,
    unsignedDropped, authMode: authMode.mode, refresh: refreshStat,
    expiry: { live: expLive.ms, vod: expVod.ms } };
}

/* ── 轻量认证刷新（--auth-refresh <dir>）────────────────────────────────────
 * 背景：全量 --export 实测约 100 分钟采集 + 数十分钟 B.9 现取，而 B.9 现签
 *       auth_key TTL 只有 4h，高频刷新根本跑不完；且本地播放校验的 403 多为
 *       UA / 出口 IP 误报（官方客户端正常），不该因此重采或丢弃频道。
 * 思路：以现有 out/ 产物为模板（streamUrl 格式基本固定），只把点播 URL 的
 *       认证参数换成服务端现签的新 auth_key；其余行（#EXTINF / 分组 / 台标 /
 *       直播地址 / 说明）原样保留；不采集、不播放校验、不依赖 API token。
 * 依赖：resolveVodAuthKey() 用 signFile('<videoId>.mp4') 本地现签即可，
 *       走 /storage/video/<vid>.mp4 的 302 拿服务端现签，无需 CDN 私钥。
 * 边界：直播第三方 CDN（txSecret / k&t / 无认证）本地无法现签，保持原样，
 *       由每周一次的 --export 全量重采负责更新。详见 docs/19。
 */
const AUTH_REFRESH_FILES = ['vod.m3u8', 'vod-tv.m3u8', 'vod-movie.m3u8'];
/** 点播模板行：<协议+域名+32位videoId+路径> + 可选 query */
const AUTH_REFRESH_URL_RE = /^(https?:\/\/vod\.chinaaudiovisual\.cn\/([0-9a-f]{32})\/[^?\s]+)(\?[^\s]*)?$/i;
const utcStamp = (d) => d.toISOString().slice(0, 19).replace('T', ' ');

async function authRefreshPlaylists(opt = {}) {
  const dir = opt.dir || 'out';
  const abs = path.resolve(dir);
  const files = AUTH_REFRESH_FILES.filter((f) => fs.existsSync(path.join(abs, f)));
  if (!files.length) {
    console.error(`轻量刷新失败：${abs}/ 下没有 ${AUTH_REFRESH_FILES.join(' / ')}，请先跑一次 --export 全量生成模板`);
    return { ok: false };
  }

  // 1) 读入模板，收集待刷新的 videoId（跨文件去重；同一份转码产物被多处引用）
  const docs = files.map((f) => {
    const lines = fs.readFileSync(path.join(abs, f), 'utf8').split(/\r?\n/);
    if (lines.length && lines[lines.length - 1] === '') lines.pop();
    return { file: f, lines };
  });
  const vids = new Set();
  let urlLines = 0;
  for (const d of docs) {
    for (const l of d.lines) {
      const m = AUTH_REFRESH_URL_RE.exec(l.trim());
      if (m) { vids.add(m[2]); urlLines += 1; }
    }
  }
  let list = [...vids];
  const total = list.length;
  if (opt.limit) list = list.slice(0, opt.limit);
  const t0 = Date.now();
  console.log(`轻量认证刷新：${files.join(' / ')} · ${urlLines} 条点播地址 / ${total} 个 videoId` +
    `（本次现取 ${list.length} 个 · ${opt.workers || 8} 并发 · ${opt.definition || 'HD'} 档）`);

  // 2) 并发现取，只拿 302 Location 里的 auth_key（不跟随、不下载视频）
  const newUrl = new Map();
  let cur = 0, ok = 0, fail = 0;
  const worker = async () => {
    for (;;) {
      const i = cur++;
      if (i >= list.length) return;
      const vid = list[i];
      let loc = '';
      for (let k = 0; k <= (opt.retries ?? 2) && !loc; k++) {
        try {
          loc = await resolveVodAuthKey(vid, {
            definition: opt.definition || 'HD', timeout: opt.timeout || 15000,
          });
        } catch (_) { loc = ''; }
        if (!loc && k < (opt.retries ?? 2)) await sleep(300 * (k + 1));
      }
      if (loc) { newUrl.set(vid, loc); ok += 1; } else fail += 1;
    }
  };
  if (list.length) await Promise.all(Array.from({ length: Math.min(opt.workers || 8, list.length) }, worker));

  // 3) 逐行只替换认证部分：路径一致时保留原 path 仅换 query，不一致时整条换成现签 URL
  let rewritten = 0, pathChanged = 0, kept = 0;
  const expires = [];
  for (const d of docs) {
    d.lines = d.lines.map((line) => {
      const m = AUTH_REFRESH_URL_RE.exec(line.trim());
      if (!m) return line;
      const loc = newUrl.get(m[2]);
      if (!loc) { kept += 1; return line; }
      const em = /auth_key=(\d+)-/.exec(loc);
      if (em) expires.push(Number(em[1]) * 1000);
      let lu;
      try { lu = new URL(loc); } catch (_) { kept += 1; return line; }
      const ak = lu.searchParams.get('auth_key');
      if (!ak) { kept += 1; return line; }
      rewritten += 1;
      // A 型 md5 与 URI 绑定：优先沿用模板原路径，只换 auth_key；现签路径不同时才整条替换
      if (`${lu.origin}${lu.pathname}` === m[1]) return `${m[1]}?auth_key=${ak}`;
      pathChanged += 1;
      return `${lu.origin}${lu.pathname}?auth_key=${ak}`;
    });
  }

  // 4) 重建文件头（旧模板头部可能残留「?sign= 无有效期」等过期口径），其余注释/结构不动
  const now = new Date();
  const expMs = expires.length ? Math.min(...expires) : 0;
  const header = [
    `# 生成时间: ${utcStamp(now)}`,
    expMs
      ? `# 预计失效时间: ${utcStamp(new Date(expMs))}  ← 取 B.9 现签 auth_key(A型，首字段即到期，TTL 4h) 的最早到期时刻`
      : '# 预计失效时间: 未知（本次无成功现签，沿用模板地址可能已过期）',
    '# 时效口径：auth_key=<到期时刻>-0-0-<md5> 为 B.9 现签 A 型，首字段就是到期时刻，TTL 实测 4h；',
    '#   gehua B 型 auth_key 首字段才是签发时刻（约 +2h）；两种口径不可混用，见 docs/15 与 docs/18。',
    '# 刷新方式：--auth-refresh 轻量认证刷新，只换 URL 的 auth_key，分组 / 台标 / #EXTINF 等元数据保持原样',
    '# 过期表现：CDN 返回 403（x-tengine-error: denied by req auth: invalid md5hash / no url arg auth_key）；',
    '#   届时重跑 node src/cnav-probe.js --auth-refresh out 即可，无需全量重采（每周一次 --export 负责补齐）',
  ];
  let headTouched = 0;
  for (const d of docs) {
    // 注释块止于第一条「数据行」；#EXTGRP/#EXTINF/#EXTVLCOPT 是标签不是注释，必须保留，
    // 否则头部末尾紧挨着的第一个分组与节目名会被吞掉。
    let end = d.lines.findIndex((l, i) => i > 0 && l &&
      (!l.startsWith('#') || /^#EXT(GRP|INF|VLCOPT|M3U)/i.test(l)));
    if (end < 0) end = d.lines.length;
    const title = d.lines.slice(0, end).find((l) => l.startsWith('# 中国视听'))
      || '# 中国视听 · 影视点播（按剧名/栏目分组）';
    d.lines = [d.lines[0] || '#EXTM3U', title, ...header, ...d.lines.slice(end)];
    headTouched += 1;
  }

  // 5) 原子写回：先写 .tmp 再 rename，避免中断留下半截文件
  for (const d of docs) {
    const p = path.join(abs, d.file), tmp = p + '.tmp';
    fs.writeFileSync(tmp, d.lines.join('\n') + '\n');
    fs.renameSync(tmp, p);
  }

  // 6) 汇总用 console.log 直出：--quiet 只压 LOG.row，保证轻量刷新始终可见
  console.log(`轻量刷新完成：现签 ${ok}/${list.length} 个 videoId（失败 ${fail}）· 重写 ${rewritten} 条地址` +
    `（路径变更 ${pathChanged}）· 保留原状 ${kept} 条 · 重写 ${headTouched} 个文件头 · 耗时 ${((Date.now() - t0) / 1000).toFixed(1)}s`);
  if (expMs) console.log(`最早到期：${utcStamp(new Date(expMs))} UTC（TTL 4h）`);
  console.log(`产物：${files.map((f) => path.join(abs, f)).join(' / ')}`);
  if (fail) console.log(`警告：${fail} 个 videoId 现取失败，对应地址保留原 auth_key（可能已过期）；下次 --export 全量重采可补齐`);
  return { ok: ok > 0, okVids: ok, failVids: fail, rewritten, pathChanged, kept, files, expires: expMs };
}

function usage() {
  console.log(`
${paint('中国视听 · 接口 & 播放链路自检（审计日志版）', C.bold)}

  node src/cnav-probe.js [选项]      ← 均在项目根目录执行

默认范围（UI 路径 · 只测重点内容）
  直播  首页 › 电视台 › 总台频道 / 超高清频道 / 卫视频道 / 地面频道 / 教育台
  影视  首页 › 光影岁月 › 流金岁月 / 儿时记忆 / 英雄儿女 / 烽火岁月 / 光影留声
                                      （走 /subject/getSubjectPager）
        新视界 › 纪录片 / 文化 / 历史 / 体育 / 影视剧 / 动画片
                                      （走 /column/getColumnAllPager 懒加载分页）
  --all 追加其余栏目（推荐/要闻/微短剧/视听矩阵/短视频/寻味/电台…）

采集深度（默认全量）
  --limit <n>          每板块最多取 n 条，0=不限（默认 0）
  --max-pages <n>      每板块最多翻 n 页，0=不限（默认 0，每页 18 条）
  --channel <n|c>       只测指定直播频道：频道名（精确优先/子串回退，大小写不敏感）或 code，逗号分隔可多个；
                       仅作用于直播域（VOD 不受影响）。在采集完成后过滤，须配 --limit 0（默认）；
                       用 --boards 缩小板块可少发列表请求。名称容错去空格/连字符/「综合·高清·4K」；
                       优先「精确匹配」，无精确命中才子串回退（防止 CCTV-1 误带出 CCTV-10/13/17）
  --boards <name,...>  只跑指定「板块」（不是频道名），支持子串模糊匹配；--all 时忽略
  --play-mode <m>      cohort（默认）同类抽样 / full 逐个全量
                       cohort：按「CDN + 协议 + 清晰度档」归为若干类，每类取代表验证；
                               同类只要一个通就说明该类的转码产物与鉴权可用，无需逐条重复
  --cohort <n>         每类取 n 个代表（默认 2：首尾各一，均匀分布）
  --cohort-retry <n>   代表失败时同类再追加 n 个复核（默认 1；用于区分个案失效与整类不可用）
  --live-mode <m>      直播播放校验策略：full（默认，逐条）/ cohort（同类抽样）
                       直播每个频道是一路独立的流（自己的 m3u8 + auth_key + 分片序列），
                       不存在真正的「同类」，逐条才 204 次请求，换来准确的直播通过率
  --live-sample <n>    直播最多校验 n 个，0=全部（默认 0，仅调试时截断用）
  --play-ua <preset>   拉流用的 User-Agent：probe(默认) / app / browser / curl / vlc / bare
                       gehua CDN(Tengine) 的 UA 子串黑名单：含 mozilla/chrome/lavf/
                       go-http-client/tivimate 任一子串即拒（大小写不敏感，在中间也拒）：
                       403 错误页原文 "denied by UA ACL = blacklist"
                       用 --play-ua app 可复现真实 App/WebView 的播放结果
  --play-limit <n>     full 模式下每板块最多校验 n 个，0=全部（默认 40）
  --ep-sample <n>      电视剧每部抽 n 集进抽样池，0=全部（默认 2：首集+末集）
  --delay <ms>         校验间隔，默认 150
  --retries <n>        接口重试次数，默认 3
  --timeout <ms>       单请求超时，默认 20000
  --no-play            只跑接口与列表，不做播放校验
  --section <1,2,3>    栏目树 section 集合（默认 1,2,3），缩小可省栏目树请求

日志
  默认                 审计模式：每请求一个 ┏━/┃/┗━ 块
                       完整 URL / 完整请求头（sign 原文）/ 完整参数 / 完整 curl /
                       响应状态·首字节·字节数 / 响应头 / 业务码 / 分页字段 /
                       频道表（名称·编码·封面）/ 影片表（类型·集数·清晰·体积·年份）/
                       剧集清单 / 完整播放地址（带 sign）
                       播放块逐跳回显：状态 / URL / 认证到期时间 / 该跳的 curl
  -d, --debug          再加 sign 明文、响应头全量、响应体原文、拉流请求头
  --debug-full         sign / 响应体 / 剧集清单 / 列表不截断
  --brief              单行摘要 + 每条请求的 CURL 行（curl 不因精简而丢失）
  --quiet              只打错误与汇总

输出
  --json <file>        结构化流水（请求头/响应头/响应体/列表/剧集/播放地址 + net 台账）
  --curl-out <file>    把本次全部 curl（含分片）导出成可执行 shell 脚本
  --export <dir>       把地址导成 IPTV 规范播放列表（默认目录名 out），共 6 个文件：
                       live.m3u8（直播完整 m3u8 直链，可持续播放，非分片）
                       vod.m3u8 / vod-tv.m3u8 / vod-movie.m3u8 / groups.txt（影视全量+分组）
                       说明.txt（生成时间与预计失效时间、UA 要求、403 排查）
                       CDN 强制 auth_key 时默认先经 B.9 现取 302 换可播地址（TTL 4h）
  --export-only <m>    只写某一类：all(默认) / live(只写 live.m3u8+说明.txt) /
                       vod(只写 vod*.m3u8+groups.txt+说明.txt)；不改变采集与播放校验范围
  --refresh-vod        默认开启：探测到 CDN 强制 auth_key 时，自动把裸 ?sign= 地址按 videoId
                       经 /storage/video/<vid>.mp4 现取 302 换成服务端现签 auth_key 地址
  --no-refresh-vod     关闭现取，回退到「只保留 API 自带 auth_key 地址」的过滤模式
  --refresh-definition <LD|SD|HD>  现取清晰度，默认 HD（全量 HD 实测 10088/10088 成功）
  --refresh-workers <n>  现取并发数，默认 8（1 万条约 4 分钟）
  --refresh-limit <n>  只现取前 n 个 videoId（0=全部，冒烟测试用）
  --keep-unsigned-vod  关闭/失败现取时仍保留无 auth_key 的裸地址（必 403，仅供调试对比）
                       导出前探测：1 个 Range: bytes=0-1 读 x-tengine-error，详见 docs/16
                       现取通道与证据链见 docs/18；独立批量工具 tools/refresh-vod-auth.py

轻量认证刷新（高频刷新用 · 不采集、不播放校验、不需 token，几分钟完成）
  --auth-refresh [dir] 以现有 out/ 为模板，只替换点播 URL 的 auth_key，默认目录 out
                       保留 #EXTINF / 分组 / 台标 / 直播地址 / 说明，重写文件头时间与失效口径
                       直播第三方 CDN（txSecret / k&t）本地无法现签，保持原样等每周全量重采
  --auth-refresh-timeout <ms>  单次现取超时，默认 15000；--refresh-definition/-workers/-limit 通用
                       典型：每小时两次 --auth-refresh，每周一次 --export 全量重采，见 docs/19
  --no-curl            日志里不打印 curl
  --no-color           关闭 ANSI 颜色

认证
  --token <t>          直接指定 token
  --token-from-har <f> 从 HAR 或 .har.zip 取 token
  --no-cache           忽略 ~/.cnav_token.json
  --no-probe           跳过「签发兜底」探测（省一次建号配额）
  --verify-only        只做认证自检
  --selftest           离线校验签名算法

统计口径
  播放请求     = 只对「每类代表」发请求；同类其余地址不发请求，按同类结论继承（--play-mode full 才逐条发）
  网络请求总计 = 真实 fetch 次数：接口重试、302 跳转、HLS 的 m3u8/分片/变体探测都各算 1 次
  按用途分账   = ①token 签发 ②token 校验 ③栏目树 ④列表分页 ⑤专题发现 ⑥剧集清单
                 ⑦HLS 拉流 ⑧直连 mp4/镜像 ⑨地址变体探测

示例
  node src/cnav-probe.js --json out.json --curl-out reqs.sh     # 默认矩阵 + 全量列表
  node src/cnav-probe.js --all -d 2>&1 | tee run.log            # 全栏目 + 深度日志
  node src/cnav-probe.js --play-mode full --play-limit 0        # 逐条全量校验（出准确通过率基线）
  node src/cnav-probe.js --cohort 3 --cohort-retry 2            # 每类 3 个代表，失败复核 2 个
  node src/cnav-probe.js --limit 6                              # 快速冒烟
  node src/cnav-probe.js --verify-only                           # 只做认证链路自检
  node src/cnav-probe.js --boards 总台频道 --channel CCTV-1综合   # 只测单个直播频道（按名称）
  node src/cnav-probe.js --boards 总台频道 --channel 27748 -d    # 只测单个直播频道（按 code）
  node src/cnav-probe.js --export out --quiet                    # 与 Actions 一致（默认矩阵，6 产物）
  node src/cnav-probe.js --auth-refresh out --quiet              # 轻量认证刷新：只换 auth_key，几分钟
  node src/cnav-probe.js --auth-refresh out --refresh-limit 20   # 轻量刷新冒烟（只现取 20 个 videoId）
  node src/cnav-probe.js --all --no-play --export-only vod --export /tmp/vod   # 只导点播，跳过全部拉流（自动现取）
  node src/cnav-probe.js --all --no-play --export-only vod --export /tmp/vod --refresh-limit 20  # 现取冒烟
  node src/cnav-probe.js --all --no-play --export-only vod --export /tmp/vod --no-refresh-vod   # 关现取，看过滤结果
  node src/cnav-probe.js --boards 总台频道 --channel CCTV-1综合 --export-only live --export /tmp/one

  CNAV_EPG_URL / CNAV_PLAYER_UA 可覆盖导出头部的 EPG 与 UA；测试导出一律写 /tmp，勿覆盖 out/。
`);
}

async function main() {
  const a = parseArgs(process.argv.slice(2));
  if (a.help) { usage(); return 0; }
  if (a.selftest) return selftest() ? 0 : 1;
  if (a.quiet) LOG.level = 1;
  // 轻量认证刷新是独立快路径：不签发 token、不采集、不播放校验，只给现有 out/ 换 auth_key
  if (a.authRefresh) {
    if (a.exportDir) LOG.warn('--auth-refresh 与 --export 同时指定，以轻量刷新为准（跳过全量采集）');
    const st = await authRefreshPlaylists({
      dir: a.authRefresh, definition: a.refreshDefinition, workers: a.refreshWorkers,
      limit: a.refreshLimit, timeout: a.authRefreshTimeout, retries: 2,
    });
    return st.ok ? 0 : 1;
  }
  LOG.debugMode = !!(a.debug || a.verbose);
  LOG.audit = !a.brief;
  LOG.full = !!a.full;
  LOG.curl = a.curl;
  EP_CAP = LOG.full ? 100000 : 30;
  if (!a.color) Object.keys(C).forEach((k) => { C[k] = ''; });
  if (LOG.debugMode) LOG.audit = true;

  const stats = new Stats();
  stats.start = Date.now();
  stats.dom = { live: { channels: 0 }, vod: { movies: 0, series: 0, episodes: 0, epsInGroup: 0 } };
  const ctx = {
    token: a.token, tokenSource: a.token ? '--token 指定' : '', stats, play: a.play,
    limit: a.limit, maxPages: a.maxPages, channel: a.channel, playLimit: a.playLimit, epSample: a.epSample,
    playMode: a.playMode, cohortN: a.cohortN, cohortRetry: a.cohortRetry,
    liveMode: a.liveMode, liveSample: a.liveSample,
    playUA: a.playUA, playUAName: a.playUAName, uaProbed: new Set(),
    noRefererHosts: new Set(), refererProbed: new Set(),
    delay: a.delay, timeout: a.timeout, retries: a.retries, curlOut: [],
    async refreshToken({ silent = false } = {}) {
      this.token = await fetchVisitor(this, 4);
      if (this.token) { saveCachedToken(this.token); this.tokenSource = 'getVisitor 现签'; }
      return this.token;
    },
  };

  LOG.title(`中国视听 · 接口与播放链路自检        ${new Date().toLocaleString('zh-CN', { hour12: false })}`);
  LOG.info(`目标 ${API}   ` +
    `采集 ${a.limit ? `每板块 ${a.limit} 条` : '全量（分页拉完）'}   ` +
    `播放校验 ${a.play ? `开（直播 ${a.liveMode === 'full' ? '逐条' : `同类 ${a.cohortN} 个`}` +
      ` · 点播 ${a.playMode === 'full' ? '逐条' : `同类 ${a.cohortN} 个代表`}）` : '关'}   ` +
    `日志 ${LOG.debugMode ? 'debug（含响应体）' : a.brief ? 'brief' : 'audit（完整请求/响应/curl）'}`);
  if (a.channel.length) LOG.info(`指定频道 ${a.channel.join('、')}（仅直播域 · --limit ${a.limit}` +
    `${a.limit ? '，注意可能截断目标频道' : ''}）`);

  // ── token ──
  if (!ctx.token && a.har) {
    try {
      const r = tokenFromHar(a.har);
      if (r) {
        ctx.token = r.token; ctx.tokenSource = `HAR 提取（${path.basename(a.har)}）`;
        LOG.ok(`从 HAR 取到 token ${r.token}（该值出现 ${r.used} 次，候选 ${r.total} 个）`);
      } else LOG.warn(`HAR 里没找到形如 token=… 的参数：${a.har}`);
    } catch (e) { LOG.warn(`HAR 解析失败：${e.message}`); }
  }
  if (!ctx.token && !a.noCache) {
    const cached = loadCachedToken();
    if (cached) {
      ctx.token = cached.token; ctx.tokenSource = '缓存';
      LOG.info(`复用缓存 token ${cached.token}（${TOKEN_CACHE} · ${cached.savedAt} · 已存 ${cached.ageDays.toFixed(2)} 天）`);
    } else {
      LOG.info(`无可用缓存（${TOKEN_CACHE} 不存在或超 7 天），改为现签`);
    }
  }
  if (!ctx.token) {
    ctx.token = await fetchVisitor(ctx);
    if (ctx.token) ctx.tokenSource = 'getVisitor 现签';
  }

  const auth = await verifyAuth(ctx, { probeIssue: a.probeIssue });
  if (!ctx.token) { LOG.err('无可用 token，退出。可 --token 指定或换网络重试'); return 2; }
  saveCachedToken(ctx.token);
  if (a.verifyOnly) { printSummary(ctx); return ctx.token ? 0 : 2; }

  // ── 栏目树 ──
  LOG.subtitle(`拉取栏目树 /column/getAllList（pid=0，section=${a.section.join(',')}）`);
  const tree = [];
  for (const sec of a.section) {
    const cols = await getColumns(ctx, 0, sec);
    cols.forEach((c) => tree.push({ ...c, section: sec }));
  }
  LOG.info(`栏目树：${tree.length} 个一级栏目`);
  ctx.stats.check('栏目树', tree.length > 0, `${tree.length} 个一级栏目（section ${a.section.join(',')}）`);

  // ── 展开电视台/电台子栏目 ──
  LOG.subtitle('展开电视台(type=1) / 电台(type=2) 子栏目（散落 section 1~3，按 id 去重合并）');
  for (const c of tree.filter((x) => x.type === 1 || x.type === 2)) {
    const seen = new Map();
    for (const sec of [...new Set([c.section || 1, 1, 2, 3])]) {
      const kids = await getColumns(ctx, c.id, sec);
      kids.forEach((k) => { if (!seen.has(k.id)) seen.set(k.id, { ...k, section: sec }); });
      if (c.count && seen.size >= c.count) break;
    }
    c.kids = [...seen.values()];
  }
  const liveCount = tree.filter((x) => x.type === 1).reduce((n, c) => n + c.kids.length, 0);
  LOG.info(`电视台子频道 ${liveCount} 个`);

  // ── 计划 ──
  LOG.subtitle('按 UI 路径组装巡检计划');
  const plan = await buildPlan(ctx, tree, a);
  if (!plan.length) { LOG.err('巡检计划为空'); return 2; }
  LOG.info(`计划 ${plan.length} 个板块：` +
    plan.map((b) => `${b.domain === 'live' ? '📺' : '🎬'}${b.title}`).join('  '));

  // ── 执行 ──
  let bi = 0;
  for (const b of plan) {
    ctx.progress = { i: ++bi, n: plan.length };
    try {
      if (b.domain === 'live') await runLiveBoard(ctx, b);
      else await runVodBoard(ctx, b);
    } catch (e) {
      LOG.err(`板块「${b.title}」异常：${e.message}`);
      if (LOG.debugMode) console.error(e.stack);
    }
  }

  // ── 自检结论 ──
  const s = ctx.stats;
  s.check('接口成功率', s.req.fail === 0, `${s.req.ok}/${s.req.total} 成功` + (s.req.fail ? `，${s.req.fail} 次失败` : ''));
  const liveB = s.boards.filter((b) => b.domain === 'live');
  const vodB = s.boards.filter((b) => b.domain === 'vod');
  s.check('直播列表', s.dom.live.channels > 0,
    `${liveB.length} 板块 · ${s.dom.live.channels} 个频道`, !liveB.length);
  s.check('影视列表', s.dom.vod.movies + s.dom.vod.series + s.dom.vod.epsInGroup > 0,
    `${vodB.length} 板块 · 电影 ${s.dom.vod.movies} / 电视剧 ${s.dom.vod.series}` +
    ` / 专题内剧集 ${s.dom.vod.epsInGroup}`, !vodB.length);
  s.check('剧集清单', s.dom.vod.episodes + s.dom.vod.epsInGroup > 0,
    `多集影片 ${s.dom.vod.episodes} 集（/mediaasset/load items[]）` +
    ` + 专题内剧集 ${s.dom.vod.epsInGroup} 条`, s.dom.vod.series === 0 && s.dom.vod.epsInGroup === 0);
  if (s.play.total) {
    const live = s.play.byKind.live || { n: 0, ok: 0 };
    const vod = s.play.byKind.vod || { n: 0, ok: 0 };
    const mir = s.play.byKind.mirror || { n: 0, ok: 0 };
    const mv = mir.n + vod.n;
    s.check('点播/镜像播放', mv === 0 || mir.ok + vod.ok === mv,
      mv === 0 ? '无样本' : `mirror ${mir.ok}/${mir.n} · vod ${vod.ok}/${vod.n}`, mv === 0);
    s.check('直播播放', live.n === 0 || live.ok === live.n,
      live.n === 0 ? '无样本' : `live ${live.ok}/${live.n}` + (live.ok < live.n ? '（详见失败原因归类：地址失效/时效/出口不可播）' : ''),
      live.n === 0);
  }

  printSummary(ctx);

  if (a.exportDir) {
    // 导出前用 1 个 Range 请求判定 CDN 是否已启用 auth_key 鉴权（服务端回滚可自动恢复旧行为）；
    // auth_key 模式下默认经 B.9 现取 302 把裸地址换成服务端现签地址，直接产出全量可播列表。
    const authMode = await detectVodAuthMode(ctx);
    await exportPlaylists(ctx, a.exportDir, a.exportOnly, {
      authMode, keepUnsigned: a.keepUnsignedVod, refresh: a.refreshVod,
      refreshDefinition: a.refreshDefinition, refreshWorkers: a.refreshWorkers,
      refreshLimit: a.refreshLimit,
    });
  }

  if (a.curlOut) {
    // 与日志回显同源：CURLS 由 netFetch 登记，凡是发过的请求一条不落
    const seen = new Set();
    const uniq = CURLS.filter((c) => (seen.has(c.cmd) ? false : (seen.add(c.cmd), true)));
    const lines = ['#!/bin/sh', `# cnav-probe ${new Date().toISOString()}`,
      `# 共 ${uniq.length} 条（原始 ${CURLS.length} 条，已去重）`,
      '# 媒体类请求会输出二进制，只看状态可自行加： -o /dev/null -w \'%{http_code} %{content_type}\\n\'', ''];
    uniq.forEach((c, i) => lines.push(`# ${String(i + 1).padStart(4, '0')}. ${c.label}`, c.cmd, ''));
    fs.writeFileSync(a.curlOut, lines.join('\n'), { mode: 0o755 });
    LOG.ok(`已导出 ${uniq.length} 条 curl（全部请求，去重后）→ ${a.curlOut}`);
  }

  if (a.json) {
    const payload = {
      meta: {
        api: API, startedAt: new Date(stats.start).toISOString(), durationMs: Date.now() - stats.start,
        argv: process.argv.slice(2),
        boards: plan.map((b) => ({ domain: b.domain, kind: b.kind, id: b.id, title: b.title, parent: b.parent })),
        token: ctx.token, tokenSource: ctx.tokenSource,
        auth: {
          valid: auth.valid, issueOk: !!(auth.issue && auth.issue.ok),
          issue: auth.issue && { ok: auth.issue.ok, id: auth.issue.id, ms: auth.issue.ms },
        },
        scope: { limit: a.limit, maxPages: a.maxPages, playLimit: a.playLimit, epSample: a.epSample,
          playMode: a.playMode, cohortN: a.cohortN, cohortRetry: a.cohortRetry,
          liveMode: a.liveMode, liveSample: a.liveSample,
          playUA: a.playUAName,
          refreshVod: a.refreshVod, refreshDefinition: a.refreshDefinition,
          refreshWorkers: a.refreshWorkers, refreshLimit: a.refreshLimit },
      },
      checks: stats.checks,
      net: {
        total: NET.totals(),
        byCat: NET.byCat,
        byPurpose: NET.byPurpose,
        requests: NET.list,
      },
      stats: {
        api: {
          total: stats.req.total, ok: stats.req.ok, fail: stats.req.fail,
          bytes: stats.req.bytes, byCode: stats.req.byCode,
          p50: Stats.pct(stats.req.ms, 0.5), p95: Stats.pct(stats.req.ms, 0.95),
          ttfb50: Stats.pct(stats.req.ttfb, 0.5), ttfb95: Stats.pct(stats.req.ttfb, 0.95),
          byPath: stats.req.byPath,
        },
        play: {
          total: stats.play.total, ok: stats.play.ok, fail: stats.play.fail,
          bytes: stats.play.bytes, byKind: stats.play.byKind, fails: stats.play.fails,
          cohort: stats.play.cohort, mode: ctx.playMode,
        },
        dom: stats.dom,
        boards: stats.boards,
      },
      records: LOG.records,
    };
    fs.writeFileSync(a.json, JSON.stringify(payload, null, 2));
    LOG.ok(`流水已写入 ${a.json}（${LOG.records.length} 条记录，含请求头/响应头/响应体/列表/剧集/播放地址）`);
  }
  return 0;
}

main().then((c) => process.exit(c)).catch((e) => { console.error(e); process.exit(1); });
