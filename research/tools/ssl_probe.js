/*
 * ssl_probe.js —— 直接读 TLS 明文，绕开所有 Java 网络库差异
 *
 * 为什么换方案（2026-12-11 14:44 那次日志给出的铁证）：
 *   1) App 的网络栈是阿里 ANet，不是 OkHttp。
 *      日志里明确出现：
 *        anetwork.channel.http.NetworkSdkSetting.init(Taobao:47)
 *        anetwork.channel.cookie.CookieManager.setup(Taobao:55)
 *      而 token_probe.js v2 挂的是 okhttp3.Request$Builder —— 这个类在包里
 *      根本不存在，所以 60 秒 40 次重试一次都没成功（日志只到 42 秒，
 *      连 "40 次仍失败" 都没来得及打）。
 *   2) 全程 0 条网络日志，token 在请求里长什么样，一次都没看到。
 *
 * 所以不再猜 Java 类名。OkHttp / ANet / HttpURLConnection / WebView / 阿里播放器，
 * 只要是 HTTPS，最后都落到 BoringSSL(OpenSSL) 的 SSL_write / SSL_read。
 * 这里拿到的是**明文**（加密在 SSL_write 内部完成），一次覆盖全部。
 *
 * 判读规则（这是本脚本唯一的目的）：
 *   [*** TOKEN R ***]  token 第一次出现在「下行/响应」 → 服务端下发
 *   [*** TOKEN W ***]  token 第一次出现在「上行/请求」 → 本地已有（存储或内存）
 *   两次冷启动出现同一个 token            → 必然被持久化在某处
 *
 * 用法（手机 root、frida-server 已跑）：
 *   frida -U -f com.prc.chinaaudiovisual.app -l ssl_probe.js --no-pause
 *
 * 操作：等首页出内容 -> 点进任意栏目 -> 播一个视频 -> Ctrl+C，把整段日志发出来
 */

'use strict';

var CFG = {
    maxChunk: 16384,      // 单次 read/write 最多解析 16KB，防大分片卡死
    printHit: 1400,       // 命中时打印的上下文字符数
    interest: /token=|sign=|vodFile|\/column\/|\/mediaasset\/|\/storage\/|geHuaLive/i
};

function ts() {
    var d = new Date();
    function p(n) { return (n < 10 ? '0' : '') + n; }
    return p(d.getHours()) + ':' + p(d.getMinutes()) + ':' + p(d.getSeconds()) + '.' +
           ('00' + d.getMilliseconds()).slice(-3);
}

function log(tag, msg) { console.log('[' + ts() + '][' + tag + '] ' + msg); }

/* ------------------------------------------------------------ token 首次方向 */
var tokenFirst = {};      // token -> {dir, where, t}
var tokenOrder = [];      // 保持出现顺序，summary 按序打印

/* 首请求判读所需的统计 */
var stats = {
    firstW: 0,            // 首条上行（请求）时间
    firstR: 0,            // 首条下行（响应）时间
    writes: 0,            // 上行报文数
    writesWithToken: 0,   // 其中带 token 的
    firstWriteHadToken: null,
    reads: 0
};

function fingerprint(tok) {
    if (tok.length <= 20) return tok;
    return tok.slice(0, 10) + '..' + tok.slice(-4) + ' (len=' + tok.length + ')';
}

function recordToken(tok, dir, where) {
    if (!tok || tok.length < 20) return;
    if (tokenFirst[tok]) return;                 // 只记第一次，方向才说明性质
    tokenFirst[tok] = { dir: dir, where: where, t: Date.now() };
    tokenOrder.push(tok);
    var arrow = dir === 'W' ? '上行(请求) -->' : '<-- 下行(响应)';
    log('*** TOKEN ' + dir + ' ***', arrow + '  ' + where + '  ' + fingerprint(tok));
}

function scan(text, dir, src) {
    if (!text) return;
    var m;

    // 1) token=xxx —— URL query 与 form body 都覆盖
    var re = /token=([A-Za-z0-9%+\/=_\-\.]{20,})/gi;
    while ((m = re.exec(text)) !== null) {
        var raw = m[1];
        try { raw = decodeURIComponent(raw); } catch (e) { /* 原样保留 */ }
        recordToken(raw, dir, src + ' token=参数');
    }

    // 2) 裸的 44 位 base64（32B），JSON 里的 "token":"..." 也命中
    re = /[A-Za-z0-9+\/]{43}=/g;
    while ((m = re.exec(text)) !== null) {
        recordToken(m[0], dir, src + ' b64-44');
    }
}

/* 只在命中关键字时打印一小段上下文，避免刷屏 */
function dumpHit(text, dir) {
    if (!CFG.interest.test(text)) return;
    var s = text.replace(/[^\x20-\x7e\r\n\t]/g, '.');
    var idx = s.search(/token=|sign=|\/column\/|\/mediaasset\/|\/storage\/|geHuaLive/i);
    if (idx < 0) idx = 0;
    var from = Math.max(0, idx - 260);
    var seg = s.slice(from, from + CFG.printHit).replace(/\r?\n/g, ' | ');
    log(dir === 'W' ? 'SSL>' : 'SSL<', seg);
}

/* ------------------------------------------------------------ 读 buffer */
function bytesToAscii(ptr, n) {
    var ra = Memory.readByteArray(ptr, n);
    var u8 = new Uint8Array(ra);
    var s = '';
    for (var i = 0; i < u8.length; i++) {
        var c = u8[i];
        if (c >= 32 && c < 127) s += String.fromCharCode(c);
        else if (c === 10 || c === 13 || c === 9) s += String.fromCharCode(c);
        else s += '.';
    }
    return s;
}

function handle(ptr, n, dir, src) {
    if (!ptr || n === undefined || n === null) return;
    n = n > CFG.maxChunk ? CFG.maxChunk : n;
    if (n <= 0) return;
    var text;
    try { text = bytesToAscii(ptr, n); } catch (e) { return; }

    // 只统计真正的 HTTP 报文，握手/心跳不算
    var isHttp = /^(GET|POST|PUT|DELETE|HTTP\/1)|Host:|:method|token=|sign=/.test(text) ||
                 CFG.interest.test(text);

    if (isHttp) {
        if (dir === 'W') {
            stats.writes++;
            if (!stats.firstW) stats.firstW = Date.now();
            var hasTok = /token=[A-Za-z0-9%+\/=_\-\.]{20,}/i.test(text);
            if (hasTok) stats.writesWithToken++;
            if (stats.firstWriteHadToken === null) stats.firstWriteHadToken = hasTok;
        } else {
            stats.reads++;
            if (!stats.firstR) stats.firstR = Date.now();
        }
    }

    scan(text, dir, src);
    dumpHit(text, dir);
}

/* ------------------------------------------------------------ 挂 SSL_write / SSL_read */
var attached = {};

function attachFn(addr, fnName, modName) {
    var key = modName + '!' + fnName;
    if (attached[key]) return false;
    attached[key] = 1;

    var isWrite = fnName.indexOf('write') >= 0;

    try {
        Interceptor.attach(addr, {
            onEnter: function (args) {
                this.buf = args[1];
                this.num = args[2].toInt32();
                if (isWrite) {
                    // 请求方向：进来就是明文，直接读
                    handle(this.buf, this.num, 'W', fnName + '@' + modName);
                }
            },
            onLeave: function (ret) {
                if (!isWrite) {
                    var n = ret.toInt32();
                    if (n > 0) handle(this.buf, n, 'R', fnName + '@' + modName);
                }
            }
        });
    } catch (e) {
        log('hook', fnName + '@' + modName + ' attach 失败: ' + e);
        return false;
    }
    log('hook', fnName + ' @ ' + modName + ' 已挂');
    return true;
}

function tryHookModule(modName) {
    var n = 0;
    ['SSL_write', 'SSL_read'].forEach(function (fn) {
        var a = null;
        try { a = Module.findExportByName(modName, fn); } catch (e) {}
        if (a && attachFn(a, fn, modName)) n++;
    });
    return n;
}

function sweep() {
    var mods;
    try { mods = Process.enumerateModules(); } catch (e) { return; }
    for (var i = 0; i < mods.length; i++) {
        var name = mods[i].name;
        // 系统 libssl.so、Conscrypt 的 libjavacrypto.so，以及各家自带的 boring/ssl
        if (!/ssl|crypto|conscrypt|boring|tls/i.test(name)) continue;
        tryHookModule(name);
    }
}

/* ------------------------------------------------------------ 汇总 */
function summary() {
    var hooked = Object.keys(attached);
    log('summary', '已挂载点: ' + (hooked.length ? hooked.join(', ') : '无（没找到 SSL_write）'));

    log('summary', '上行报文 ' + stats.writes + ' 条，其中带 token ' + stats.writesWithToken + ' 条；下行 ' + stats.reads + ' 条');
    if (stats.firstW && stats.firstR) {
        var gap = (stats.firstR - stats.firstW) / 1000;
        log('summary', '首条上行 ' + new Date(stats.firstW).toTimeString().slice(0, 8) +
            ' / 首条下行 ' + new Date(stats.firstR).toTimeString().slice(0, 8) +
            '  相差 ' + gap.toFixed(3) + ' 秒');
    }

    log('summary', '本次会话 token 共 ' + tokenOrder.length + ' 个（按首次出现顺序）:');
    tokenOrder.forEach(function (tok) {
        var c = tokenFirst[tok];
        log('summary', '  [' + c.dir + '] ' + fingerprint(tok) + '  来自 ' + c.where);
    });

    /* 自动判读 */
    if (stats.firstWriteHadToken === true) {
        log('verdict', '首条请求就带 token，且首条响应晚于它 ' +
            ((stats.firstR ? (stats.firstR - stats.firstW) / 1000 : 0).toFixed(2)) +
            ' 秒 → 本次冷启动里 token 是【本地已有】（持久化或本地生成），不是本会话服务端下发');
        log('verdict', '下一步：pm clear 后重跑本脚本。若首条请求仍带同一 token → 内置/本地生成；若不带 → 首次启动由服务端下发');
    } else if (stats.firstWriteHadToken === false) {
        log('verdict', '首条请求【不带】token → 服务端在后续响应里下发，请查上面第一个 [TOKEN R]');
    }

    if (tokenOrder.length === 0) {
        log('summary', '⚠ 一个 token 都没看到。先确认已挂载点非空，再确认 App 真的发了请求。');
    }
}

/* ------------------------------------------------------------ 启动 */
log('start', 'SSL 明文探针 v1（native 层，覆盖 OkHttp/ANet/HttpURLConnection/播放器）');

sweep();                                   // 系统库多半已加载，先扫一遍
var fast = setInterval(sweep, 600);        // 壳解密期间新加载的 .so 也能补挂
var slow = setInterval(sweep, 4000);       // 长期兜底

setTimeout(function () {
    log('ready', '请操作：等首页 -> 进栏目 -> 播放。只关心 [*** TOKEN R/W ***] 谁先出现');
}, 1000);

setTimeout(summary, 20000);
setTimeout(summary, 45000);
setTimeout(summary, 90000);
