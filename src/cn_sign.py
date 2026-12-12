#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
中国视听 App 请求签名 (sign) 生成 / 校验工具

算法（已由 frida hook 实测 + 抓包样本 4/4 复现确认）:
    plaintext = JSON  {"time":"<13位毫秒>","file":"<文件名>"}            -> 媒体地址签名
                      {"time":"<13位毫秒>","params":"<query>","url":"<完整URL>"} -> 接口签名
    cipher    = AES/ECB/PKCS5Padding(key, plaintext)
    sign      = Base64(cipher)

    key = "01234567890123450123456789012345"   # 32 byte ASCII

注意: JSON 由 Gson 默认(htmlSafe)序列化, 会把 = & < > ' 转成 \u003d \u0026 ...
"""
import base64
import json
import sys
import time

from Crypto.Cipher import AES
from Crypto.Util.Padding import pad

KEY = b"01234567890123450123456789012345"

# Gson 默认 htmlSafe 转义表
_GSON_ESC = {
    "&": "\\u0026",
    "=": "\\u003d",
    "<": "\\u003c",
    ">": "\\u003e",
    "'": "\\u0027",
}


def gson_dumps(obj) -> str:
    """模拟 Gson 的紧凑序列化 + htmlSafe 转义(不排序字段, 保持插入顺序)。"""
    s = json.dumps(obj, ensure_ascii=False, separators=(",", ":"))
    for k, v in _GSON_ESC.items():
        s = s.replace(k, v)
    return s


def _encrypt(plaintext: str) -> str:
    raw = plaintext.encode("utf-8")
    ct = AES.new(KEY, AES.MODE_ECB).encrypt(pad(raw, 16))
    return base64.b64encode(ct).decode()


def sign_file(filename: str, ts_ms: int = None) -> str:
    """媒体地址(直播 m3u8 / ts / mp4)签名。filename 为 URL 最后一段。"""
    ts = ts_ms if ts_ms is not None else int(time.time() * 1000)
    return _encrypt(gson_dumps({"time": str(ts), "file": filename}))


def sign_api(url: str, params: str, ts_ms: int = None) -> str:
    """接口签名。params 必须与真实请求参数完全一致(含顺序与编码)。"""
    ts = ts_ms if ts_ms is not None else int(time.time() * 1000)
    return _encrypt(gson_dumps({"time": str(ts), "params": params, "url": url}))


def sign_vod(filename: str, ip: str = "", ts_ms: int = None) -> str:
    """vod.chinaaudiovisual.cn 的 URL 鉴权 sign。

    明文 {"time":"<ms>","ip":"<客户端IP>","vodFile":"<文件名>"}
    实测(2026-12-11): 由未登录抓包里那段 ?sign= 解密还原得到;
    服务端不校验 ip 字段(空串/错误IP 均 206), 但 time 有时间窗, 文件名须与 URL 末段一致。
    """
    ts = ts_ms if ts_ms is not None else int(time.time() * 1000)
    return _encrypt(gson_dumps({"time": str(ts), "ip": ip, "vodFile": filename}))


# ------------------------------------------------------------------ 自测
_CASES = [
    ('{"time":"1796966716219","file":"geHuaLive"}',
     "1262a17b5bf29d5ed519e925945cf47ba7e09a0792b25373ef4295835675125b837494123abc7d97ae3d71dd345c8024"),
    ('{"time":"1796966727995","file":"btv_shiting_s110.m3u8"}',
     "1262a17b5bf29d5ed519e925945cf47bb007406cbfb2822774e6b2b432772fbaa3520e646d6df549ebec5f050ebfe8f776953fb3aff7fd69407266f02c14c11e"),
    ('{"time":"1796966742179","file":"467e2df6ba5240f2b4220d45682ae69a.mp4"}',
     "1262a17b5bf29d5ed519e925945cf47b2f4670369ffad49b64f1599b35750f0d011d3a74ee34e39b7845acac736ccf07382c235b57b005e079becaa09388038a190d91db8d82fdf9faaa4a66a7472127"),
]


def _self_test():
    ok = 0
    for pt, exp in _CASES:
        got = _encrypt(pt)
        b = base64.b64decode(got)
        match = len(b) == len(bytes.fromhex(exp)) and _encrypt(pt) == base64.b64encode(bytes.fromhex(exp)).decode()
        ok += match
        print(f"  in={len(pt)}B out={len(b)}B match={match}")
    print(f"自测 {ok}/{len(_CASES)} 通过")
    return ok == len(_CASES)


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "--test":
        sys.exit(0 if _self_test() else 1)

    if len(sys.argv) > 1 and sys.argv[1] == "--file":
        print(sign_file(sys.argv[2]))
    elif len(sys.argv) > 2 and sys.argv[1] == "--vod":
        print(sign_vod(sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else ""))
    elif len(sys.argv) > 3 and sys.argv[1] == "--api":
        print(sign_api(sys.argv[2], sys.argv[3]))
    else:
        _self_test()
        print()
        print("用法:")
        print("  python3 cn_sign.py --file  CCTV1HD.m3u8")
        print("  python3 cn_sign.py --vod   xxx-sd.mp4")
        print("  python3 cn_sign.py --api   https://api.chinaaudiovisual.cn/dictionary/getList 'version=1.1.4'")
