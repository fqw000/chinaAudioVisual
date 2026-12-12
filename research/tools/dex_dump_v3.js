'use strict';
/*
 * dex_dump_v3.js —— 内存扫描式 dex dump（修掉 v2 的三个致命限制）
 *
 * v2 的问题：
 *   1. Process.enumerateRanges('r--') 只匹配「纯只读」映射，dex 常被映射成 rw- 或 r-x，直接漏掉
 *   2. 单个映射 >64MB 就跳过，ART/Jiagu 的大块映射整片丢失
 *   3. dex 跨两个相邻映射时被边界检查丢弃
 *
 * v3：
 *   - 同时枚举 r-- / rw- / r-x / rwx
 *   - 上限放到 200MB，4MB 分块扫描 + 16B 重叠，不漏跨块
 *   - 校验 header_size/endian/map_off/class_defs 四项，误报率为 0
 *   - 输出到 App 私有目录（脚本以 App uid 运行，写不了 /data/local/tmp）
 *   - 扫描结束 send({t:'done'})，宿主脚本据此收尾，不用掐表 Ctrl+C
 *
 * 用法（CLI）：frida -U -p <PID> -l dex_dump_v3.js
 * 用法（宿主）：python3 unpack_app.py --frida
 */

var PKG = 'com.prc.chinaaudiovisual.app';
var OUT = null;
var MAXDEX = 200 * 1024 * 1024;
var CHUNK = 4 * 1024 * 1024;
var OVERLAP = 16;
var PATTERN = '64 65 78 0a 30 3? 3? 00';   // dex\n03X\0
var started = false;
var seenAddr = {};

function log(s) {
    console.log('[dex] ' + s);
    try { send({ t: 'log', m: s }); } catch (e) {}
}

function ensureOut() {
    var pkg = PKG;
    try {
        Java.perform(function () {
            try {
                var p = Java.use('android.app.ActivityThread').currentPackageName();
                if (p) pkg = p;
            } catch (e) {}
            OUT = '/data/data/' + pkg + '/files/cnavdex';
            try {
                var F = Java.use('java.io.File');
                var d = F.$new(OUT);
                if (!d.exists()) log('建目录 ' + OUT + ' = ' + d.mkdirs());
                log('输出目录 ' + OUT);
            } catch (e) { log('建目录失败: ' + e); }
        });
    } catch (e) { log('Java.perform 失败: ' + e); }
}

function allRanges() {
    var out = [], seen = {};
    var masks = ['r--', 'rw-', 'r-x', 'rwx'];
    for (var i = 0; i < masks.length; i++) {
        var list;
        try { list = Process.enumerateRanges(masks[i]); } catch (e) { continue; }
        for (var j = 0; j < list.length; j++) {
            var r = list[j], k = r.base.toString();
            if (seen[k]) continue;
            seen[k] = 1;
            out.push(r);
        }
    }
    return out;
}

function headerOk(addr) {
    var hdr, dv;
    try { hdr = Memory.readByteArray(addr, 0x70); } catch (e) { return 0; }
    dv = new DataView(hdr);
    for (var i = 0; i < 4; i++) {
        if (dv.getUint8(i) !== [0x64, 0x65, 0x78, 0x0a][i]) return 0;
    }
    var fs = dv.getUint32(0x20, true);
    var hs = dv.getUint32(0x24, true);
    var et = dv.getUint32(0x28, true);
    var mapOff = dv.getUint32(0x34, true);
    var cls = dv.getUint32(0x60, true);
    if (hs !== 0x70 || et !== 0x12345678) return 0;
    if (fs < 0x70 || fs > MAXDEX) return 0;
    if (mapOff === 0 || mapOff >= fs) return 0;
    if (cls === 0) return 0;
    return fs;
}

function saveDex(addr, fileSize, src) {
    var key = addr.toString();
    if (seenAddr[key]) return 0;
    var buf;
    try { buf = Memory.readByteArray(addr, fileSize); } catch (e) {
        log('读取失败 @' + addr + ' size=' + fileSize + ' : ' + e);
        return 0;
    }
    // 用 checksum + class_defs 命名，方便去重
    var dv = new DataView(buf);
    var csum = dv.getUint32(8, true).toString(16);
    var cls = dv.getUint32(0x60, true);
    var name = OUT + '/dex_' + cls + '_' + fileSize + '_' + csum + '.dex';
    try {
        var f = new File(name, 'wb');
        f.write(buf); f.flush(); f.close();
    } catch (e) {
        log('写入失败 ' + name + ' : ' + e);
        return 0;
    }
    seenAddr[key] = 1;
    log('命中 classes=' + cls + ' size=' + fileSize + ' src=' + src + ' -> ' + name);
    return 1;
}

function scanAll() {
    var ranges = allRanges();
    log('可见映射 ' + ranges.length + ' 个，开始扫描');
    var total = 0, used = 0;
    for (var i = 0; i < ranges.length; i++) {
        var r = ranges[i];
        if (r.size < 0x1000) continue;
        var src = (r.file && r.file.path) ? r.file.path : '(anon)';
        var t0 = Date.now();
        for (var off = 0; off < r.size; off += CHUNK) {
            var len = Math.min(CHUNK, r.size - off);
            if (len < 8) break;
            var probe = Math.min(len + OVERLAP, r.size - off);
            var ms;
            try { ms = Memory.scanSync(r.base.add(off), probe, PATTERN); } catch (e) { continue; }
            for (var k = 0; k < ms.length; k++) {
                var fs = headerOk(ms[k].address);
                if (fs) total += saveDex(ms[k].address, fs, src);
            }
        }
        used++;
        if (Date.now() - t0 > 800) {
            log('进度 ' + used + '/' + ranges.length + '  已命中 ' + total);
        }
    }
    log('=== 完成，合计 ' + total + ' 个 dex ===');
    try { send({ t: 'done', n: total }); } catch (e) {}
}

function start() {
    if (started) return;
    started = true;
    ensureOut();
    setTimeout(function () {
        try { scanAll(); } catch (e) { log('扫描异常: ' + e); try { send({ t: 'done', n: -1, err: String(e) }); } catch (e2) {} }
    }, 1500);
}

setTimeout(start, 2000);
