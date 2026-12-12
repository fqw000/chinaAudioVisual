/*
 * token_probe.js v2 —— 定位「中国视听」token 的诞生点（Android / Frida）
 *
 * v1 实测暴露的问题，v2 逐个修掉：
 *   1. okhttp3.Request$Builder 找不到 → 加固壳(StubApp)在 onCreate 里才解密 dex，
 *      脚本跑得太早。v2 改为「ClassLoader.loadClass 监听 + 定时重试」双路挂载；
 *   2. dumpSuspiciousClasses 让 Frida 直接崩(Unexpected end of block / _code of null)
 *      → 整个删掉，枚举类在加固环境里不可靠；
 *   3. SecureRandom / UUID 把日志刷满（实测 95% 是 Fragment、Glide、阿里播放器的噪音）
 *      → 默认关闭，只计数；
 *   4. 只打 key 命中 token 的 SP 项，漏掉 userInfo 这类 JSON 壳 → 改为全量打印(脱敏)；
 *   5. 不知道 App 自己的 SP 文件叫什么 → hook ContextImpl.getSharedPreferences 打文件名。
 *
 * 用法（手机已 root、frida-server 已跑）：
 *   frida -U -f com.prc.chinaaudiovisual.app -l token_probe.js --no-pause
 *   # 想看噪音(RANDOM/UUID)：加参数
 *   frida -U -f com.prc.chinaaudiovisual.app -l token_probe.js --no-pause -P '{"noise":true}'
 *
 * 判读（关键就在这三行谁先出现）：
 *   [*** NEW TOKEN ***] 首次出现于 [Base64.encodeToString]   → 本地生成
 *   [*** NEW TOKEN ***] 首次出现于 [Cipher.doFinal 解密]      → 本地解密(存储过密文)
 *   [*** NEW TOKEN ***] 首次出现于 [SP:read:xxx]             → 从本地存储取出
 *   [*** NEW TOKEN ***] 首次出现于 [request.url / OK:call]   → 内存直传，来源是响应体 → 服务端下发
 *
 * 建议流程：设置里清除数据 → 挂脚本冷启动 → 等首页出内容 → 整段日志保存。
 */

'use strict';

var CFG = {
    pkg: 'com.prc.chinaaudiovisual.app',
    tokenLike: /^[A-Za-z0-9+/]{43}=$/,        // 32B -> base64 = 44 字符
    tokenLoose: /[A-Za-z0-9+/]{43}=/,          // 嵌在 JSON/URL 里的
    keyHint: /token|ticket|session|auth|user_?key|device/i,
    noise: false,                              // RANDOM / UUID 噪音开关
    stack: true,
    maxLog: 4000
};

function ts() {
    var d = new Date();
    function p(n) { return (n < 10 ? '0' : '') + n; }
    return p(d.getHours()) + ':' + p(d.getMinutes()) + ':' + p(d.getSeconds()) + '.' +
           ('00' + d.getMilliseconds()).slice(-3);
}

var logCount = 0;
function log(tag, msg) {
    if (++logCount > CFG.maxLog) return;
    console.log('[' + ts() + '][' + tag + '] ' + msg);
}

function stack(skip) {
    if (!CFG.stack) return '';
    try {
        var T = Java.use('java.lang.Throwable').$new();
        var s = Java.use('android.util.Log').getStackTraceString(T);
        return s.split('\n')
                .filter(function (l) {
                    return l.indexOf('at ') >= 0 &&
                           !/android\.|java\.|kotlin\.|okhttp3\.internal|com\.android|frida/.test(l);
                })
                .slice(0, skip || 5)
                .map(function (l) { return '    ' + l.replace(/^\s+/, ''); })
                .join('\n');
    } catch (e) { return ''; }
}

function bytesToHex(b) {
    var s = '';
    for (var i = 0; i < b.length && i < 16; i++) {
        s += ('0' + (b[i] & 0xff).toString(16)).slice(-2);
    }
    return s + (b.length > 16 ? '..' : '') + ' (' + b.length + 'B)';
}

function bytesToStr(b) {
    try {
        var s = '';
        for (var i = 0; i < b.length; i++) {
            var c = b[i] & 0xff;
            if (c < 32 || c > 126) return '';
            s += String.fromCharCode(c);
        }
        return s;
    } catch (e) { return ''; }
}

function looksToken(v) { return typeof v === 'string' && CFG.tokenLike.test(v); }

function mask(v) {
    var s = (typeof v === 'string') ? v : String(v);
    if (s.length <= 20) return s;
    return s.slice(0, 8) + '...' + s.slice(-4) + ' (len=' + s.length + ')';
}

/* ------------------------------------------------------- 首次出现即"诞生点" */
var seen = {};
var candidates = [];

function noteToken(v, where) {
    var s = String(v);
    if (!looksToken(s)) return false;
    if (seen[s]) return false;
    seen[s] = where;
    candidates.push({ token: s, where: where, t: Date.now() });
    log('*** NEW TOKEN ***', '首次出现于 [' + where + ']\n    ' + mask(s) + '\n' + stack(6));
    return true;
}

/* 从任意字符串里捞出所有 44 位 base64（应对 userInfo 这种 JSON 壳） */
function noteEmbedded(text, where) {
    if (typeof text !== 'string' || text.length < 44) return;
    var re = /[A-Za-z0-9+/]{43}=/g, m;
    while ((m = re.exec(text)) !== null) {
        noteToken(m[0], where);
    }
}

/* ------------------------------------------------------- 1. SP 文件名 + 全量读写 */
var spFiles = {};

function hookPrefs() {
    // 1.1 先记下每个 SP 文件叫什么 —— 不知道文件名，[SP:all] 就是无头案
    try {
        var CtxImpl = Java.use('android.app.ContextImpl');
        var gsp = CtxImpl.getSharedPreferences.overload('java.lang.String', 'int');
        gsp.implementation = function (name, mode) {
            if (!spFiles[name]) {
                spFiles[name] = 1;
                log('SPFILE', '打开 ' + name + '\n' + stack(4));
            }
            return gsp.call(this, name, mode);
        };
        log('hook', 'ContextImpl.getSharedPreferences 已挂');
    } catch (e) {
        log('hook', 'getSharedPreferences 失败: ' + e);
    }

    try {
        var Impl = Java.use('android.app.SharedPreferencesImpl');

        // 1.2 getString 全量打印：token 可能藏在 userInfo / loginInfo 之类的 JSON 里
        var g = Impl.getString.overload('java.lang.String', 'java.lang.String');
        g.implementation = function (key, def) {
            var v = g.call(this, key, def);
            if (v === null || v === undefined) return v;
            var s = String(v);
            if (s.length >= 16) {
                log('SP:read', 'key=' + key + '  val=' + mask(s));
                noteEmbedded(s, 'SP:read:' + key);
                noteToken(s, 'SP:read:' + key);
            }
            return v;
        };

        var ga = Impl.getAll.overload();
        ga.implementation = function () {
            var m = ga.call(this);
            try {
                if (m && m.size() > 0) {
                    var it = m.keySet().iterator();
                    var out = [];
                    while (it.hasNext()) {
                        var k = it.next();
                        var val = String(m.get(k));
                        out.push('    ' + k + ' = ' + mask(val));
                        noteEmbedded(val, 'SP:all:' + k);
                    }
                    log('SP:all', '共 ' + m.size() + ' 项\n' + out.join('\n'));
                }
            } catch (e) {}
            return m;
        };

        var Editor = Java.use('android.app.SharedPreferencesImpl$EditorImpl');
        var put = Editor.putString.overload('java.lang.String', 'java.lang.String');
        put.implementation = function (key, val) {
            if (val !== null && val !== undefined) {
                var s = String(val);
                if (s.length >= 16) {
                    log('SP:write', 'key=' + key + '  val=' + mask(s) + '\n' + stack(5));
                    noteEmbedded(s, 'SP:write:' + key);
                }
            }
            return put.call(this, key, val);
        };
        log('hook', 'SharedPreferences 读写已挂');
    } catch (e) {
        log('hook', 'SharedPreferences 失败: ' + e);
    }
}

/* ------------------------------------------------------- 2. OkHttp（延迟 + 重试） */
var okhttpHooked = false;

function hookOkHttpOnce() {
    if (okhttpHooked) return true;
    try {
        var RB = Java.use('okhttp3.Request$Builder');
    } catch (e) {
        return false;                       // 类还没加载，等下一次
    }
    try {
        var RB = Java.use('okhttp3.Request$Builder');

        ['addHeader', 'header'].forEach(function (name) {
            try {
                var m = RB[name].overload('java.lang.String', 'java.lang.String');
                m.implementation = function (k, v) {
                    if (/token|auth|sign|device|version|headers/i.test(k)) {
                        log('OK:header', k + ': ' + mask(v));
                        noteToken(String(v), 'header:' + k);
                    }
                    return m.call(this, k, v);
                };
            } catch (e) {}
        });

        // 关键：build() 里拿到最终 URL，token 若在 query 就一定看得到
        var build = RB.build.overload();
        build.implementation = function () {
            var req = build.call(this);
            try {
                var u = req.url().toString();
                if (/chinaaudiovisual|\/column\/|\/mediaasset\/|\/storage\//i.test(u)) {
                    log('OK:url', u.replace(/token=([^&]{6})[^&]*/ig, 'token=$1...'));
                    var m = u.match(/[?&]token=([^&]+)/i);
                    if (m) {
                        var raw = m[1];
                        try { raw = decodeURIComponent(raw); } catch (e2) {}
                        noteToken(raw, 'request.url');
                    }
                }
            } catch (e) {}
            return req;
        };
        log('hook', 'OkHttp Request$Builder 已挂（含 build 取最终 URL）');

        // 业务层 wrapper：日志里出现过 com.okhttp.utils.OkHttpUtils
        try {
            var OU = Java.use('com.okhttp.utils.OkHttpUtils');
            var post = OU.post.overload('java.lang.String',
                'java.util.Map', 'java.lang.Object', 'java.lang.String');
            post.implementation = function (url, params, tag, id) {
                log('OK:wrapper', 'post ' + url + '  params=' + mask(String(params)));
                if (params) {
                    try {
                        var it = params.keySet().iterator();
                        while (it.hasNext()) {
                            var k = it.next();
                            var v = String(params.get(k));
                            if (/token/i.test(k)) {
                                log('OK:param', k + '=' + mask(v));
                                noteToken(v, 'OkHttpUtils.post');
                            }
                        }
                    } catch (e) {}
                }
                return post.call(this, url, params, tag, id);
            };
            log('hook', 'com.okhttp.utils.OkHttpUtils.post 已挂');
        } catch (e) { /* 该版本没有这个类，正常 */ }

        okhttpHooked = true;
        return true;
    } catch (e) {
        log('hook', 'OkHttp 挂载异常: ' + e);
        return false;
    }
}

function hookOkHttp() {
    // 2.1 定时重试：加固壳解密 dex 需要时间，实测 1~3 秒后类才可见
    var tries = 0;
    var timer = setInterval(function () {
        tries++;
        if (hookOkHttpOnce() || tries > 40) {
            clearInterval(timer);
            if (!okhttpHooked) log('hook', 'OkHttp 40 次重试仍失败（可能整包混淆）');
        }
    }, 1500);

    // 2.2 另一条路：监听 ClassLoader 实际加载 okhttp3 的时机
    try {
        var CL = Java.use('java.lang.ClassLoader');
        var lc = CL.loadClass.overload('java.lang.String');
        lc.implementation = function (name) {
            var c = lc.call(this, name);
            if (!okhttpHooked && name && name.indexOf('okhttp3.') === 0) {
                setImmediate(hookOkHttpOnce);
            }
            return c;
        };
        log('hook', 'ClassLoader.loadClass 已挂（等 okhttp3 出现）');
    } catch (e) {
        log('hook', 'ClassLoader 监听失败: ' + e);
    }
}

/* ------------------------------------------------------- 2.5 MMKV（SP 的替代品） */
/* 很多国内 App 用腾讯 MMKV 代替 SharedPreferences。若 App 用 MMKV 存 token，
   hook SharedPreferencesImpl 会一无所获——这就是"SP 里什么都没有"的另一种解释。 */
function hookMMKV() {
    var MM;
    try {
        MM = Java.use('com.tencent.mmkv.MMKV');
    } catch (e) {
        log('hook', '未使用 MMKV（或类名被混淆），跳过');
        return;
    }
    try {
        var ds = MM.decodeString.overload('java.lang.String');
        ds.implementation = function (key) {
            var v = ds.call(this, key);
            if (v !== null && v !== undefined && String(v).length >= 16) {
                log('MMKV:read', 'key=' + key + '  val=' + mask(String(v)));
                noteEmbedded(String(v), 'MMKV:read:' + key);
                noteToken(String(v), 'MMKV:read:' + key);
            }
            return v;
        };
        var es = MM.encode.overload('java.lang.String', 'java.lang.String');
        es.implementation = function (key, val) {
            if (val !== null && val !== undefined && String(val).length >= 16) {
                log('MMKV:write', 'key=' + key + '  val=' + mask(String(val)) + '\n' + stack(4));
                noteEmbedded(String(val), 'MMKV:write:' + key);
            }
            return es.call(this, key, val);
        };
        log('hook', 'MMKV 读写已挂');
    } catch (e) {
        log('hook', 'MMKV hook 失败: ' + e);
    }
}

/* ------------------------------------------------------- 3. base64 / 加密 */
function hookCrypto() {
    try {
        var B64 = Java.use('android.util.Base64');
        var enc = B64.encodeToString.overload('[B', 'int');
        enc.implementation = function (buf, flags) {
            var s = enc.call(this, buf, flags);
            if (looksToken(s)) {
                log('B64:44', '输出 ' + mask(s) + '  输入=' + buf.length + 'B');
                noteToken(s, 'Base64.encodeToString');
            }
            return s;
        };
        log('hook', 'Base64.encodeToString 已挂');
    } catch (e) {
        log('hook', 'Base64 失败: ' + e);
    }

    try {
        var Cipher = Java.use('javax.crypto.Cipher');
        var df = Cipher.doFinal.overload('[B');
        df.implementation = function (buf) {
            var out = df.call(this, buf);
            try {
                if (out) {
                    // 解密方向：输出像 token 就是关键证据
                    var s = bytesToStr(out);
                    if (s && looksToken(s)) {
                        log('CRYPT:out', buf.length + 'B -> ' + out.length + 'B  明文=' + mask(s));
                        noteToken(s, 'Cipher.doFinal 解密');
                    } else if (out.length === 32 && buf.length <= 64) {
                        log('CRYPT', 'doFinal ' + buf.length + 'B -> 32B  ' +
                            bytesToHex(out) + '\n' + stack(4));
                    }
                }
            } catch (e) {}
            return out;
        };
        log('hook', 'Cipher.doFinal 已挂');
    } catch (e) {
        log('hook', 'Cipher 失败: ' + e);
    }
}

/* ------------------------------------------------------- 4. 噪音（默认关） */
var noiseCount = { random: 0, uuid: 0 };

function hookNoise() {
    try {
        var SR = Java.use('java.security.SecureRandom');
        var nb = SR.nextBytes.overload('[B');
        nb.implementation = function (b) {
            var r = nb.call(this, b);
            if (CFG.noise && b && b.length >= 16) {
                log('RANDOM', 'nextBytes(' + b.length + ')\n' + stack(3));
            } else {
                noiseCount.random++;
            }
            return r;
        };
    } catch (e) {}

    try {
        var UUID = Java.use('java.util.UUID');
        var ru = UUID.randomUUID.overload();
        ru.implementation = function () {
            var u = ru.call(this);
            if (CFG.noise) log('UUID', String(u));
            else noiseCount.uuid++;
            return u;
        };
    } catch (e) {}
    log('hook', '噪音计数器已挂（SecureRandom/UUID 只计数，--noise 才打印）');
}

/* ------------------------------------------------------- 汇总 */
function summary() {
    log('summary', 'SP 文件: ' + Object.keys(spFiles).join(', '));
    log('summary', '疑似 token 共 ' + candidates.length + ' 个:');
    candidates.forEach(function (c) {
        log('summary', '  ' + mask(c.token) + '  来自 [' + c.where + ']');
    });
    log('summary', '噪音计数: random=' + noiseCount.random + ' uuid=' + noiseCount.uuid);
}

/* ------------------------------------------------------- 启动 */
setTimeout(function () {
    try {
        var A = Java.use('android.app.ActivityThread');
        var app = A.currentApplication();
        if (app) {
            var ctx = app.getApplicationContext();
            var ver = '?';
            try {
                ver = ctx.getPackageManager().getPackageInfo(ctx.getPackageName(), 0)
                         .versionName.value;
            } catch (e) {}
            log('start', CFG.pkg + ' v' + ver);
        } else {
            log('start', CFG.pkg + ' (application 尚未就绪)');
        }
    } catch (e) {
        log('start', CFG.pkg + ' (取版本失败: ' + e + ')');
    }

    hookPrefs();
    hookMMKV();
    hookOkHttp();
    hookCrypto();
    hookNoise();

    setTimeout(summary, 30000);
    setTimeout(summary, 60000);
    log('ready', '请操作 App（首页 -> 进栏目 -> 播放）。关键看 [*** NEW TOKEN ***] 出现在哪一步');
}, 0);
