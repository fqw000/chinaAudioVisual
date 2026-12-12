/*
 * play_header_probe.js —— 抓取「中国视听」App 播放直播时真正发出的请求头
 *
 * 背景（为什么要这个脚本）：
 *   脚本探针(cnav-probe)用 VLC/curl UA 能播 gehua 直播，但 IPTVChecker(reqwest/ffprobe)
 *   和浏览器内核 UA 全部 403，错误页是 Tengine "denied by UA ACL = blacklist"。
 *   也就是说 gehua CDN 有一套 UA 白名单 —— App 自己的播放器既然能播，说明它发的
 *   User-Agent（以及可能的 Referer/自有头）在白名单里，这正是我们缺的关键信息。
 *
 * 这个脚本 hook Android 侧所有常见网络栈，把「点开一个直播频道」时发出的
 * URL + 请求头完整打印出来，重点抓 User-Agent / Referer / 自定义 sign 头。
 *
 * 用法（手机已 root、frida-server 已运行）：
 *   frida -U -f com.prc.chinaaudiovisual.app -l play_header_probe.js --no-pause \
 *     2>&1 | tee /tmp/play_headers.log
 *
 * 然后：在 App 里点开「电视台 → CCTV-1」并让它播放 2-3 秒，Ctrl-C 结束。
 *
 * 判读：
 *   过滤 gehua / m3u8 / ts 相关行，看 [HEADERS] 块里的 User-Agent 值。
 *   把该 UA 填进 IPTVChecker 的设置（Settings → User Agent，默认 TiviMate/5.1.6），
 *   或填进 cnav-probe 的 --play-ua，即可复现 App 的白名单 UA。
 *
 * 说明：只打印 URL 与请求头，不打印鉴权 token 的完整值（脱敏），避免泄露。
 */

'use strict';

var TARGET = /gehua|m3u8|\.ts(\?|$)|chinaaudiovisual/i;   // 只关心播放相关域名
var SEEN = {};

function now() { return new Date().toISOString().slice(11, 23); }
function mask(s) {
  s = String(s == null ? '' : s);
  // token / sign / auth_key 只留前 8 位，够识别格式即可
  return s.replace(/([?&](?:token|sign|auth_key|authNum|txSecret)=)([^&]{8})[^&]*/gi, '$1$2…');
}
function dumpHeaders(tag, url, headers) {
  if (!url || !TARGET.test(String(url))) return;
  var key = mask(url);
  if (SEEN[key]) return;           // 同一 URL 只打一次，避免分片刷屏
  SEEN[key] = 1;
  console.log('\n========== [' + tag + '] ' + now() + ' ==========');
  console.log('URL: ' + key);
  try {
    var it;
    if (headers && typeof headers.forEach === 'function') {
      headers.forEach(function (v, k) { console.log('  H ' + k + ': ' + mask(v)); });
    } else if (headers && typeof headers === 'object') {
      Object.keys(headers).forEach(function (k) { console.log('  H ' + k + ': ' + mask(headers[k])); });
      if (headers.map) headers.map.forEach(function (e) { console.log('  H ' + e.getKey() + ': ' + mask(e.getValue())); });
    }
  } catch (e) { console.log('  (headers 解析失败: ' + e + ')'); }
}

Java.perform(function () {
  console.log('[play_header_probe] 已挂载，去 App 点开一个直播频道…');

  // ---------- 1) OkHttp（绝大多数 Android App） ----------
  try {
    var Interceptor = Java.use('okhttp3.Interceptor');
    var Chain = Java.use('okhttp3.Interceptor$Chain');
    // hook 所有 Interceptor.intercept 实现：chain.request() 里带完整 header
    Chain.request.overload().implementation = function () {
      var req = this.request();
      try { dumpHeaders('okhttp', req.url().toString(), req.headers()); }
      catch (e) {}
      return req;
    };
    console.log('  [+] okhttp3.Interceptor$Chain.request hooked');
  } catch (e) { console.log('  [-] okhttp3 chain hook 失败: ' + e); }

  try {
    var Req = Java.use('okhttp3.Request');
    var B = Java.use('okhttp3.Request$Builder');
    B.build.implementation = function () {
      var r = this.build();
      try { dumpHeaders('okhttp.build', r.url().toString(), r.headers()); }
      catch (e) {}
      return r;
    };
    console.log('  [+] okhttp3.Request$Builder.build hooked');
  } catch (e) { console.log('  [-] okhttp3 builder hook 失败: ' + e); }

  // ---------- 2) HttpURLConnection（部分老代码/播放器用） ----------
  try {
    var URL = Java.use('java.net.URL');
    var openC = URL.openConnection.overload();
    openC.implementation = function () {
      var c = this.openConnection();
      try {
        var u = this.toString();
        if (TARGET.test(u) && !SEEN['urlconn' + u]) {
          SEEN['urlconn' + u] = 1;
          console.log('\n========== [URLConnection] ' + now() + ' ==========');
          console.log('URL: ' + mask(u));
          console.log('  UA: ' + mask(c.getRequestProperty('User-Agent')));
          console.log('  Referer: ' + mask(c.getRequestProperty('Referer')));
        }
      } catch (e) {}
      return c;
    };
    console.log('  [+] java.net.URL.openConnection hooked');
  } catch (e) { console.log('  [-] URLConnection hook 失败: ' + e); }

  // ---------- 3) WebView / 系统 UA 兜底 ----------
  try {
    var WV = Java.use('android.webkit.WebView');
    var getUA = WV.getDefaultUserAgent.overload('android.content.Context');
    getUA.implementation = function (ctx) {
      var ua = getUA.call(this, ctx);
      console.log('\n========== [WebView Default UA] ' + now() + ' ==========');
      console.log('  ' + ua);
      return ua;
    };
    console.log('  [+] WebView.getDefaultUserAgent hooked');
  } catch (e) { console.log('  [-] WebView UA hook 失败: ' + e); }
});
