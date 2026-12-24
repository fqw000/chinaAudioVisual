# 18 · 点播 auth_key 现取 302 修复路径（2026-12-24）

> **本文推翻 docs/16、docs/17 中「存量内容没有 auth_key 来源、无法修复全量」的结论。**
> 服务端确实存在现取通道：`GET /storage/video/<videoId>.mp4` 带 `sign` 头 →
> **302 到现签 `auth_key` 的可播地址（TTL 4 小时）**。项目现签的 sign 就能用，无需私钥。
> **修复已落地**：`src/cnav-probe.js --export` 默认自动现取（§5），workflow 每次刷新即重新现签；
> `tools/refresh-vod-auth.py` 保留作独立批量换签/单条调试工具。
> 证据来源：`vod.chinaaudiovisual.cn_12-24-2026-14-48-49.har.zip`（Proxyman，18 请求）。

---

## 1. 抓包概况与决定性证据

| 项 | 值 |
| --- | --- |
| 抓取工具 / 时间 | Proxyman 6.17.0，2026-12-24 14:48（+8）/ 06:48 UTC |
| 请求数 | 18 个 GET，**全部 200** |
| 域名 | `audiovisual.vsd.gehua.net.cn` 8、`vod.chinaaudiovisual.cn` **4**、`zgst.tx.wisetv.com.cn` 4、`oss.chinaaudiovisual.cn` 2 |
| 播放器 UA | `aliplayer(appv=1.1.3(1)&av=7.2.0&av2=7.2.0_44961375&os=iOS&ov=16.2&dm=iPhone15,3)`（阿里云播放器 SDK） |

**4 条 `vod.chinaaudiovisual.cn` 拉流全部 200 + `x-oss-cdn-auth: success`**，
且资源是**存量内容**（`last-modified` 分别 2022-09-01、2023-11-27、2026-02-25），
不是 docs/17 里那个 12-24 新上架的唯一带签名资源。也就是说：
**App 能正常播放存量点播，且用的就是带 `auth_key` 的 URL。**

请求形态（#0）：

```
GET https://vod.chinaaudiovisual.cn/9059cd3d8d4271ee801434b6fdcb0102/b09643dab0a341f88374765185b09e88-2c0056686a7121b12358976a54f7092c-sd.mp4
      ?auth_key=1798109114-0-0-fbcd0b0befda07f43165eee92a885504
sign: CkdaJWi954dykg2TPK7engkemDln1nwbvmd5bklacsjHEDmFSKaeJpImufe5tfuzUE5yZNN08XUrfwJfOry2+SmdBaK3Aer4bcslEvwW1+M=
referer: https://api.chinaaudiovisual.cn/     x-device-id: edaf387a73794d978fa712cf233899a6     version: 1.1.3
→ 200 video/mp4 · x-oss-cdn-auth: success · content-length: 75339126
```

解密 `sign` 头（AES key `01234567890123450123456789012345`，与 `src/cn_sign.py` 一致）：

```
{"file":"9059cd3d8d4271ee801434b6fdcb0102.mp4","time":1798094696869}
```

即 `signFile("<videoId>.mp4")` —— 正是 [docs/01 B.9](01-接口明细.md) 记录的
`GET /storage/video/<videoId>.mp4` 的凭证形态。

---

## 2. 两种 auth_key 形态，别再混淆

| | 形态 A：落库字段 | 形态 B：现签（本次突破） |
| --- | --- | --- |
| 格式 | `<ctime秒>-<32位rand>-0-<md5>` | `<过期时刻>-0-0-<md5>`（标准 A 型，rand/uid 恒 0） |
| 首字段语义 | 资源 `ctime/1000`（签发/创建时刻） | **过期时刻 = 请求时刻 + TTL** |
| TTL | 很长（实测 24h 后仍 206） | 点播 **14400s = 4h**；图片/直播分片 1800s = 30min |
| 出现位置 | API 响应 `aliVodInfo.playInfos[].playURL`，仅 12-24 新上架的 1 个资源（docs/17） | `/storage/*` 的 302 Location、播放器实际拉流 URL |
| 生成方 | 资源入库/转码时写库 | **服务端按请求现签** |

docs/16 的「私钥反推」针对形态 A（rand 非 0、ts 是签发时刻），docs/17 又扩到 2160 组仍 0 命中；
本轮对形态 B 的 4 条干净样本再试 4560 组（38 个候选密钥 × 4 种分隔符 × 5 种 URI 形态 × 6 种拼接顺序），
仍 0 命中 —— **A 型 md5 的私钥依然拿不到，但已经不需要了**：服务端替我们签。

---

## 3. 现取机制（docs/01 B.9 在 12-24 后的行为变更）

`docs/01 B.9` 原记录为「返回二进制 MP4，206 Partial Content」，是变更前的回退镜像。
现在实测为 **302 现签**：

```bash
curl -sS -i 'https://api.chinaaudiovisual.cn/storage/video/467e2df6ba5240f2b4220d45682ae69a.mp4' \
  -H "sign: $(python3 src/cn_sign.py --file 467e2df6ba5240f2b4220d45682ae69a.mp4)" \
  -H 'X-Device-ID: edaf387a73794d978fa712cf233899a6' -H 'version: 1.1.3' \
  -H 'Referer: https://api.chinaaudiovisual.cn/' -H 'Range: bytes=0-1023'
# → 302
# location: https://vod.chinaaudiovisual.cn/467e2df6ba5240f2b4220d45682ae69a/
#           07ce5276659b463fb1c3b796e9203f76-a035780357c0b0d48a748f590664d45d-sd.mp4
#           ?auth_key=1798109728-0-0-e5697e23ab93f479b0903cd6c818ac98
```

实测结论（2026-12-24 14:52~14:59 +8）：

| 实验 | 结果 |
| --- | --- |
| 5 个 videoId（2022/2023 存量 + 12-24 新上架） | **全部 302**，TTL 精确 4.00h |
| `sign` 头用项目 `cn_sign.py --file` 现签（`time` 字符串、字段顺序 time/file） | 302 成功 → 服务端按 JSON map 解析，不关心顺序/类型 |
| 不带 `sign` 头 | **403** → sign 必需 |
| 去掉 `X-Device-ID` / `version` | 仍 302 → 设备头非必需 |
| `?definition=LD / SD / HD` | 分别返回 ld / sd / hd 档；默认 **SD** |
| 裸 VOD URL 直接带 sign 头（不调 B.9） | 403 `no url arg auth_key` → CDN 不认 sign 头、也不自行 302 |
| 换取的 URL 去掉 sign 头再播 | 仍 200 → sign 头只作用于 B.9，CDN 只认 `auth_key` |

**同一机制也在图片上**：`api.chinaaudiovisual.cn/storage/xxx.jpg?quality=60&format=2`
302 到 `oss.chinaaudiovisual.cn/...?x-oss-process=...&auth_key=<ts>-0-0-<md5>`（14:23 抓包里 101 个 302）。
所以这是**全站统一的 CDN 现签层**，不是点播专用接口。

---

## 4. 端到端闭环与批量验证

```
out/vod.m3u8 里的裸地址（?sign=）
  → 提取 path 第一段 videoId
  → GET /storage/video/<videoId>.mp4 + sign 头 → 302 Location
  → 带 auth_key 的 URL
  → Range 播放：206 · x-oss-cdn-auth: success
```

抽 `out/vod.m3u8` 前 3 条裸地址实测，全部换取成功且 206 可播（含 `content-range: bytes 0-1023/1429384171`）。
用 `tools/refresh-vod-auth.py` 批量：

| 规模 | 并发 | 耗时 | 成功率 |
| --- | --- | --- | --- |
| 20 条 | 6 | 0.8s | 20/20 |
| 200 条 | 8 | 4.7s | **200/200**，无限流 |
| **全量 10088 条** | 8 | **251.9s（4.2 分钟）** | **10088/10088（100%）**，无限流 |

全量产物 `vod-auth-refreshed.m3u8`：10088 条全部带 `auth_key`、0 条残留 `?sign=`、
1852 个 `#EXTGRP` 分组与全部 `#EXTINF` 保留；抽样 5 条 →
`206 / x-oss-cdn-auth: success / video/mp4`（5/5 OK）。

**探针内建版端到端复验**（`--all --limit 1 --no-play --export-only vod --export /tmp/vod`）：
41 条裸地址按 `videoId` 去重后全量现取成功，产物 42 条、0 条残余裸地址，
`--refresh-definition SD` 生效（35 条 `-sd.mp4`），文件头「预计失效」= 生成 +4h（A 型按到期时刻折算），
抽样 4/4 = `206 / x-oss-cdn-auth: success`；`--no-refresh-vod` 回退到 3 条 API 自带 `auth_key` 的地址。

---

## 5. 修复方案（已内建进探针主流程）

`src/cnav-probe.js --export` 在写文件前先用 1 个 `Range: bytes=0-1` 探测鉴权形态
（`detectVodAuthMode()`），判定为 `auth_key` 时进入现取流程：

| 函数 / 参数 | 作用 |
| --- | --- |
| `resolveVodAuthKey(videoId, opt)` | `httpGet(..., redirect:'manual')` 只取 302 `Location`，不跟随、不下载视频；所有请求仍走 `netFetch()` 单一出口 |
| `refreshVodAuthKeys(entries, opt)` | 按 `videoId` 去重（同 id 的 ld/sd/hd 只换一次）、并发换取、失败重试 2 次、成功后原地重写 `entry.url` |
| `exportPlaylists()` | 现取后统一丢弃残余裸地址，再去重/分组/写 6 个产物；头部与 `说明.txt` 写入成功率、档位、耗时与过期时刻 |
| `--refresh-vod`（默认开）/ `--no-refresh-vod` | 关闭时回退到「只保留 API 自带 `auth_key`」的过滤模式 |
| `--refresh-definition LD/SD/HD`（默认 HD）、`--refresh-workers`（默认 8）、`--refresh-limit`（冒烟） | 现取参数；`--keep-unsigned-vod` 语义不变 |
| `isVodAuthKey()` / `expiryOf()` | A 型 `<到期>-0-0-<md5>` 首字段按到期时刻算，B 型 gehua 按签发 +2h 算，不再混淆 |

```bash
# ① 常规导出即自动现取（无需额外命令）
node src/cnav-probe.js --export out --quiet

# ② 冒烟 / 换档 / 回退
node src/cnav-probe.js --all --no-play --export-only vod --export /tmp/vod --refresh-limit 20
node src/cnav-probe.js --all --no-play --export-only vod --export /tmp/vod --refresh-definition SD
node src/cnav-probe.js --all --no-play --export-only vod --export /tmp/vod --no-refresh-vod

# ③ 独立工具：就地换签已有 m3u8 / 单条调试
python3 tools/refresh-vod-auth.py --playlist out/vod.m3u8 --out /tmp/vod-auth.m3u8
python3 tools/refresh-vod-auth.py --url '<裸 vod 地址>'

# ④ 验证
python3 tools/diagnose-vod-auth.py --playlist /tmp/vod/vod.m3u8 --sample 5
```

探针内建版按 `videoId` 去重，请求数约为逐行刷新版的 1/3；产物保留 `#EXTGRP` 分组与全部 `#EXTINF`，
失败条目默认过滤（`--keep-unsigned-vod` 可保留）。独立工具则保留 m3u8 所有非 URL 行、只替换点播 URL 行，
失败条目保留原地址便于重试，头部追加「现取刷新时间 / 成功率 / 档位 / TTL≈4h」说明。

**必须定时刷新**：`auth_key` 过期时刻 = 现取时刻 + 4h，过期后 403。
`.github/workflows/update-playlists.yml` 每小时 11/41 分跑两次**轻量认证刷新**
`--auth-refresh out`（只按 `videoId` 换 URL 的 `auth_key`，全量 9678 个 id 实测 61.7s），
每周日跑一次全量 `--export`；两条路径都含 B.9 现取，**无需新增步骤**
（4h TTL 对 30min 间隔有充足余量）。校验步骤会打印带 `auth_key` 的条数并要求覆盖率 ≥80%。
刷新分层依据与实测见 `docs/19`。

---

## 6. 对既有结论的修正

| 位置 | 原结论 | 修正 |
| --- | --- | --- |
| docs/16 §4 / §6 | 「存量内容没有 auth_key 来源」「重跑 --export 不会修好」 | 前半句错：有 B.9 现取来源；后半句在探针内建现取后**也不再成立**：`--export` 默认即现取 |
| docs/16 §6 建议 | 「需要服务端回滚 / 回填 / 提供现取 302 换取接口」 | **现取 302 接口已存在**（B.9），无需等服务端 |
| docs/17 §2 结论 1 | 「App 没有走别的链路」 | 不成立：14:23 的 HAR 是首页浏览、没触发播放；14:48 的 HAR 按媒体域名过滤、没抓 API。两份抓包都没覆盖播放瞬间的 API 请求，App 实际走了 B.9 |
| docs/17 §2 结论 3 | 「App 拿存量内容也是裸地址，若直接播同样 403」 | 前半句成立（API 响应确实是裸 playURL），后半句错：App 用 B.9 换取后才播 |
| docs/17 §7 答复 ① | 「存量内容没有 auth_key 来源，确认成立」 | 改为「API 响应不补发，但播放前有现取通道」 |
| README / README-cnav-probe 告警 | 「重跑 --export 不会修好」 | 已删除该口径，改为「`--export` 默认自动现取、每次 workflow 刷新即重新现签」 |

保留有效部分：`no url arg auth_key` / `invalid md5hash` 的归因、A 型私钥不可本地伪造、
`out/` 12-17 历史快照的 `?sign=` 地址确实全 403、导出前探测与「现取失败时过滤残余裸地址」的防守价值。

---

## 7. 仍待观察（非阻塞）

1. **GitHub Actions 云机房出口 IP** 能否稳定访问 B.9（`sign` 头必需，可能与 `/storage/geHuaLive` 一样有 WAF 路径+IP 策略）。
   本地沙箱 IP 全量 10088 条零失败、`--auth-refresh` 9678/9678 零失败；但 12-24 本地全量日志曾出现
   **现取失败 2579 个 videoId**。现由 workflow 的 `auth_key` 覆盖率 ≥80% 闸门兜底：
   失败率过高就不提交、保留上次 `out/`，等下次轻量刷新或每周全量重试。详见 `docs/19 §5`。
2. ~~`?definition=HD` 是否对所有资源都有对应转码档~~ → 全量 10088 条 HD 现取 100% 成功，已确认。
3. TTL 是否恒为 14400s（多次现取实测均为 +4.00h；图片/分片为 +1800s）。探针 `expiryOf()` 按 A 型直接取首字段，
   即使 TTL 调整也会跟随响应里的到期时刻，无需改代码。
4. 4h TTL 与刷新的配合已由 workflow 每小时两次轻量认证刷新覆盖（每周一次全量重采）；
   若连续失败 >4h 产物会过期，可用 `python3 tools/diagnose-vod-auth.py --playlist out/vod.m3u8 --sample 5`
   做人工/CI 校验；分层设计见 `docs/19`。
