'use strict';
/*
 * crypto_hook.js —— 抓 AES 密钥与加解密明文
 * 用法:
 *   frida -U -f com.prc.chinaaudiovisual.app -l crypto_hook.js --no-pause
 *   然后在手机上操作 App（进首页/点直播/打开专题），观察终端输出
 */

var MAXIN = 512;   // 只打印这个长度以下的输入，避免音频数据刷屏

function hex(arr) {
  if (!arr) return 'null';
  var s = '';
  for (var i = 0; i < arr.length; i++) {
    var h = (arr[i] & 0xff).toString(16);
    s += (h.length === 1 ? '0' : '') + h;
  }
  return s;
}

function printable(buf) {
  var s = '';
  for (var i = 0; i < buf.length; i++) {
    var c = buf[i] & 0xff;
    s += (c >= 32 && c < 127) ? String.fromCharCode(c) : '.';
  }
  return s;
}

Java.perform(function () {

  // ---------- 1. 密钥 ----------
  try {
    var SKS = Java.use('javax.crypto.spec.SecretKeySpec');
    SKS.$init.overload('[B', 'java.lang.String').implementation = function (k, alg) {
      var h = hex(k);
      console.log('\n========== [SecretKeySpec] ==========');
      console.log('  algorithm = ' + alg + '   keyLen = ' + k.length + ' bytes');
      console.log('  KEY(hex)  = ' + h);
      console.log('  KEY(text) = ' + printable(k));
      return this.$init(k, alg);
    };
    SKS.$init.overload('[B', 'int', 'int', 'java.lang.String').implementation = function (k, off, len, alg) {
      console.log('\n===== [SecretKeySpec-slice] alg=' + alg + ' fullKey=' + hex(k));
      return this.$init(k, off, len, alg);
    };
  } catch (e) { console.log('[!] SecretKeySpec hook 失败: ' + e); }

  // ---------- 2. 加解密 ----------
  try {
    var Cipher = Java.use('javax.crypto.Cipher');

    Cipher.init.overload('int', 'java.security.Key').implementation = function (mode, key) {
      var alg = '';
      try { alg = this.getAlgorithm(); } catch (e) {}
      console.log('\n[Cipher.init] alg=' + alg + ' mode=' + (mode === 1 ? 'ENCRYPT' : 'DECRYPT') +
                  ' key=' + hex(key.getEncoded()));
      return this.init(mode, key);
    };

    Cipher.init.overload('int', 'java.security.Key', 'java.security.spec.AlgorithmParameterSpec').implementation = function (mode, key, spec) {
      var alg = '', sp = '';
      try { alg = this.getAlgorithm(); } catch (e) {}
      try { sp = spec.toString(); } catch (e) {}
      console.log('\n[Cipher.init+spec] alg=' + alg + ' mode=' + (mode === 1 ? 'ENCRYPT' : 'DECRYPT') +
                  '\n  key=' + hex(key.getEncoded()) + '\n  spec=' + sp);
      return this.init(mode, key, spec);
    };

    Cipher.doFinal.overload('[B').implementation = function (input) {
      var out = this.doFinal(input);
      var alg = '';
      try { alg = this.getAlgorithm(); } catch (e) {}
      if (input && input.length <= MAXIN) {
        console.log('\n[Cipher.doFinal] ' + alg + '  in=' + input.length + 'B  out=' + (out ? out.length : 0) + 'B');
        console.log('  IN (hex) = ' + hex(input));
        console.log('  IN (txt) = ' + printable(input));
        if (out) console.log('  OUT(hex) = ' + hex(out));
        var txt = printable(input);
        if (input.length === 32 && /^[0-9a-fA-F]{32}$/.test(txt)) {
          console.log('  ★★★ 命中: 32位hex 明文, 输出 ' + (out ? out.length : 0) + ' 字节 = 这就是 SIGN ★★★');
        }
      }
      return out;
    };
  } catch (e) { console.log('[!] Cipher hook 失败: ' + e); }

  // ---------- 3. 摘要 ----------
  try {
    var MD = Java.use('java.security.MessageDigest');
    MD.digest.overload('[B').implementation = function (input) {
      var out = this.digest(input);
      if (input && input.length <= 256) {
        var alg = '';
        try { alg = this.getAlgorithm(); } catch (e) {}
        console.log('\n[Digest] ' + alg + '\n  IN (txt) = ' + printable(input));
        console.log('  OUT(hex) = ' + hex(out));
      }
      return out;
    };
  } catch (e) { console.log('[!] MessageDigest hook 失败: ' + e); }

  // ---------- 4. 业务签名函数 ----------
  try {
    var AT = Java.use('android.app.ActivityThread');
    var pkg = AT.currentPackageName();
    console.log('\n[+] 已挂载 hook, 当前包: ' + pkg);
    console.log('[+] 现在去手机上操作: 打开首页 → 点直播 → 打开专题页');
    console.log('[+] 重点看 [SecretKeySpec] 那几行的 KEY(hex)\n');
  } catch (e) {}
});
