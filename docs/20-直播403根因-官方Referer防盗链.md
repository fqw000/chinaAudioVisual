# 20 · 直播 403 真正根因：官方防盗链 `Referer`（2026-12-24）

> 结论先行：日志里「官方客户端正常、探针 403」的直播频道，**主因不是 UA 黑名单、不是出口 IP、也不是过期，而是漏带官方播放器的防盗链 `Referer: https://api.chinaaudiovisual.cn/`**。4K / 地方台 CDN 的 m3u8 与 ts 分片都只认这一个 Referer，不带必 403。已把该请求头注入探针校验、导出 `live.m3u8` 与 Stremio addon，实测东方卫视 4K 从 403 变 200（m3u8 296B + ts 分片 710KB）。

## 1. 为什么之前判错

`docs/19` 把这批 403 笼统归为「防盗链 / 路径 / 出口 IP / UA ACL」，并推测是 gehua Tengine UA 黑名单 + 云机房出口 IP ACL。`README-cnav-probe.md` 甚至记过「换 5 组 UA/Referer 仍 403」。这些都是**没测到正确的 Referer 值**导致的误判：

- 官方客户端播放器（AliPlayer）拉流时带 `Referer: https://api.chinaaudiovisual.cn/`，而探针 `hdrFor()` 只带了 `User-Agent` 和自家域名的 `sign`，**从没带过 Referer**。
- 抓包样本来自 `vod.chinaaudiovisual.cn_12-24-2026-14-48-49.har`（官方客户端真实请求），其 vod / 直播分片请求头含：
  `User-Agent: aliplayer(appv=1.1.3(1)&av=7.2.0&av2=7.2.0_44961375&os=iOS&ov=16.2&dm=iPhone15,3)`、`Referer: https://api.chinaaudiovisual.cn/`、`X-Device-ID: …`、`version: 1.1.3`、`sign: …`。

## 2. 单变量对照实验（同一 URL、同一时刻、只变 Referer）

目标：`https://dfaudiovisual-pull.netapitest.com/smg/dtv4k08.m3u8?txSecret=…&txTime=6B2D1B1E`（东方卫视 4K，`txTime` 到期 21:16:14，未过期）。

| 请求头 | m3u8 | 首片 ts |
| --- | --- | --- |
| 无 Referer（仅 `User-Agent: cnav-probe/2.0`） | **403 / 0B** | — |
| `Referer: https://api.chinaaudiovisual.cn/` | **200 / 296B** `#EXTM3U` | **200 / 710828B** `video/MP2T` |
| `Referer: https://api.chinaaudiovisual.cn`（无尾斜杠） | 200 | — |
| `Referer: https://www.chinaaudiovisual.cn/` | 403 | — |
| `Referer: https://example.com/` / 空 | 403 | — |
| `User-Agent: aliplayer(...)` 单独（无 Referer） | 403 | — |
| `User-Agent: Mozilla/…`（app UA）单独 | 403 | — |

关键：**m3u8 与 ts 分片都要带官方 Referer**；换 UA 无效，只有 `api.chinaaudiovisual.cn` 这一个 Referer 放行。响应头 `server: MC_VCLOUD_LIVE`（网宿系直播 CDN），无 `x-tengine-error`、无 `denied by UA ACL`，因此既不是 Tengine UA 黑名单，也不是 auth_key 鉴权。

批量对照 200 条日志中的 m3u8（含过期样本）：加官方 Referer 后 8 条当场 403→200，覆盖东方 4K、深圳 4K、重庆（`lwhtest.cbgcloud.cn`）、宁夏黄河云（`hls.ningxiahuangheyun.com`）等多个 CDN；另有 2 条 `hlsplay.aodianyun.com`（奥点云）带 Referer 反被拒 → 说明需按 host 做例外。

### 2.1 最小请求头 + 本地代理复核（彻底排除 UA / sign / 出口 IP）

用户用官方客户端真实 curl 对同一条东方 4K 地址（`txSecret=1b9cdcab…&txTime=6B2D1984`，到期 21:09:24 CST）做了两组复核，均 `HTTP/1.1 200 OK`、`Content-Type: application/vnd.apple.mpegurl`、`Content-Length: 296`：

1. **官方完整头**：`aliplayer(...)` UA + `x-device-id` + `version: 1.1.3` + `sign` + `accept-encoding: deflate, gzip --compressed` + `referer: https://api.chinaaudiovisual.cn/`。
2. **最小请求头 + 本地代理**：仅 `Referer: https://api.chinaaudiovisual.cn/`（外加 `Host` / `Connection: close` / `Pragma` / `Cache-Control`），走 `--proxy http://localhost:9090`，同样 200。

沙箱侧按同 URL、同出口 IP（`183.134.9.188`）、同分钟再做一次单变量复核：

| 请求头 | 结果 |
| --- | --- |
| 仅 `Referer: https://api.chinaaudiovisual.cn/`（无 UA、无 sign、无 x-device-id） | **200 / 296B** `#EXTM3U` |
| 无任何自定义头 | **403 / 0B** |

**结论**：`aliplayer` UA、`x-device-id`、`version`、`sign`、出口 IP、代理全部不是必要条件，**防盗链 `Referer` 是唯一决定因素**。这也解释了为何用户本地官方客户端与走 `localhost:9090` 代理都能正常播放——两者都带了这一个 Referer，与出口 IP 白名单无关。

## 3. 落地改动

| 位置 | 改动 |
| --- | --- |
| `src/cnav-probe.js` `APP_REFERER` | 新增常量 `https://api.chinaaudiovisual.cn/` |
| `hdrFor(u)` | 默认注入 `Referer: APP_REFERER`；仅对实测「带 Referer 反被拒」的 host 省略 |
| `checkPlay()` 403 分支 | 新增 `Ref对`：去 Referer 对照，命中则把 host 记入 `ctx.noRefererHosts`，下一次 attempt 自动重跑（保留完整 steps / masterUrl） |
| `exportPlaylists()` | `live.m3u8` 每条频道前新增 `#EXTVLCOPT:http-referrer=https://api.chinaaudiovisual.cn/`，头部补播放器必读说明 |
| `stremio/lib/handler.js` `behaviorHintsFor()` | `proxyHeaders.request` 在白名单 UA 之外同时注入 `Referer`，直播流经 Stremio streaming server 代理时带上 |
| 403 判读文案 | 笼统归因改为「缺官方 Referer / 防盗链 / …」，并加 Ref对 判读指引 |

## 4. 验证

- 单条 `checkPlay` 端到端（vm 加载真实源码）：东方 4K `ok=true`（m3u8 200 + ts 200）、奥点云 `ok=true`。
- 播放校验小矩阵：`live 5/5`；导出 `live.m3u8` 每条频道均带 `#EXTVLCOPT:http-referrer`。
- 探针自检 `3/3`、Stremio addon 自检 `55/55` 全通过。

### 4.1 修复前后对照（同一出口 IP、同一批 403 重灾板块）

用旧代码跑出的 `log2.txt` vs 注入官方 Referer 后的当前代码，同样跑「超高清频道 + 地面频道」（164 个频道）：

| 指标 | 旧代码（漏 Referer） | 当前代码（注入 Referer） |
| --- | --- | --- |
| 超高清频道通过率 | 42.9%（6/14） | 57.1%（4/7，受 `--play-limit` 抽样） |
| 地面频道通过率 | 50.7%（76/150） | 78.6%（55/70） |
| 失败原因归类 | **39 条 m3u8 403** + 36 内容不是媒体 + 13 请求失败 + 6 5xx + 4 DNS + 3 404 + 3 连接失败 | **0 条 403**，仅 3 条 `m3u8 404`（巴彦淖尔台、齐齐哈尔、大兴安岭——真实地址失效） |
| 检测地址通过率 | 55.0% | **95.2%（59/62）** |

**403 归零**，剩下的失败全是真实 404 / 过期 / 出口不可播，不再是 Referer 缺失。这也印证了日志里「41 条 CDN 拒绝」的主因确为缺官方 Referer。

### 4.2 其他代码里的 403 一并修复清单

| 文件 | 原有 403 风险 | 处置 |
| --- | --- | --- |
| `src/cnav-probe.js` | `hdrFor()` 不带 Referer；导出 `live.m3u8` 无 `#EXTVLCOPT:http-referrer`；自检结论硬编码「CDN 403 居多」 | 已注入 Referer + 导出标签 + 403 去 Referer 对照 + 修正自检文案 |
| `stremio/lib/handler.js` | `proxyHeaders` 只注入 UA | 已同时注入 `Referer`（直播流走 Stremio streaming server 代理时带上） |
| `stremio/lib/cnav-core.js` / `cf-worker.js` | B.9 现取 `resolveVodAuthKey` / `resolveVod` 请求头 | 已含 `Referer: ${API}/` + aliplayer UA（点播 auth_key 现取通道，见 docs/18） |
| `tools/refresh-vod-auth.py` | B.9 现取请求头 | 已含 `Referer: API + "/"` |
| `tools/diagnose-vod-auth.py` | `probe()` 不带 Referer，直播 403 会误判「403_OTHER」；判读未提 Referer | 本次补上官方 Referer（点播带它实测 206 不变）+ 403_OTHER 文案指向 docs/20 |
| `stremio/diagnose-live.js` | ③ 段用构建期过期旧地址且只带 UA，导致永远 403、无法区分 UA 黑名单与 Referer | 本次改为优先用 ② 现取的实时地址，加官方 Referer + 无 Referer 对照 |

> 仍无法本地修复的两类：① 真实 `auth_key`/`txTime` 过期（时效问题，只能靠定时 `--auth-refresh` / 每周全量重采更新，属预期机制）；② 少数 CDN 带 Referer 反被拒（奥点云等，已按 host 例外）；③ 真实 404 流下线（换源，无解）。

## 5. 播放器端注意事项

- VLC / IPTVChecker / aptv / Perfect Player 会自动读取 `#EXTVLCOPT:http-user-agent` 与 `#EXTVLCOPT:http-referrer`，通常无需手动设置。
- 忽略该标签的播放器，需在设置里手动填 `User-Agent: VLC/3.0.20 LibVLC/3.0.20`（或 App 抓包 `aliplayer(...)` 原值）与 `HTTP Referrer: https://api.chinaaudiovisual.cn/`。
- 少数 CDN（奥点云）带 Referer 反被拒，故不能全局强制注入；探针侧已按 host 例外，播放器端若遇到个别频道带 Referer 403，可单独去掉该频道的 Referer 标签。

## 6. 与点播 403 的区别

点播 `vod.chinaaudiovisual.cn` 的 403 是另一回事：CDN 强制 `auth_key` URL 鉴权（`x-tengine-error: denied by req auth: no url arg auth_key`），须经 B.9 `/storage/video/<vid>.mp4` 现取 302 换服务端现签 `auth_key`（TTL 4h），见 [docs/16](16-点播403根因与CDN鉴权变更.md)、[docs/18](18-点播auth_key现取302修复路径.md)。二者互不相关，不要混用处置方式。
