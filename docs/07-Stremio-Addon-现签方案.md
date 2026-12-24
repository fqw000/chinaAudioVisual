# 07 · Stremio Addon：请求时现签（含出口 IP 实测）

> 问题：静态 `out/*.m3u8` 快照会过期（直播 auth_key 几十分钟、vod sign 数小时，见 [06](06-认证时效与免刷新机制.md)）。
> 方案：做成 Stremio addon，在用户点播的那一刻现签/现取新鉴权地址；把 App 的「现取」逻辑搬到服务端。
> 本文记录**出口 IP 可达性实测**、架构决策、部署选项与降级路径。实现见 [`stremio/`](../stremio/README.md)。

## 1. 结论先行

1. **技术可行**：云端 addon 只依赖 `api.chinaaudiovisual.cn`（实测云端出口可达）+ 本地 AES 计算；真正的拉流由 Stremio 播放器从**用户自己的 IP** 完成，不经 addon。因此「云出口能不能播 CDN」不影响方案成立。
2. **云端出口实测**：以荷兰阿姆斯特丹 `AS139341`（CF/Vercel 类云出口）为样本，`GET /dictionary/getList` 返回 `200 / code:0 / success:true`——API 域名对海外云出口开放。
3. **两个必须记住的边界**：
   - `getVisitor` 按出口 IP 限流 → addon **不在运行期签号**，token 仅在构建目录时一次性注入；
   - gehua CDN 有 UA 子串黑名单 → 播放器端要配可用 UA（见 [05](05-直播403诊断与App抓包协作.md)），addon 侧用白名单 UA 只为保证调度成功。
4. **降级**：若自建云端出口仍被 API 拒绝，改**本地部署**（家宽出口最稳）或 **nuvio provider**（把现签逻辑放客户端侧）。

## 2. 出口 IP 可达性实测（2026-12-12）

### 2.1 方法

| 环节 | 手段 | 出口 |
| --- | --- | --- |
| 本机（对照基线） | `curl` 直连 | 南京腾讯云 `43.137.18.98` / `175.27.231.158`（AS45090，境内） |
| 云端出口样本 | 内置 fetch 抓取 `ipinfo.io` | 阿姆斯特丹 `43.175.185.154`（AS139341，海外云） |
| CDN 跨境探测 | 云代理转发 HTTP 直链 | Cloudflare 725 系列，结论见 §2.4 |

### 2.2 DNS / 网络画像

| 域名 | 解析 | 说明 |
| --- | --- | --- |
| `api.chinaaudiovisual.cn` | `123.56.67.54` 单 IP | 阿里云，`acw_tc` WAF Cookie |
| `vod.chinaaudiovisual.cn` | `61.164.147.34~41` | 阿里云 VOD 多线 |
| `audiovisual.vsd.gehua.net.cn` | 16 个 ISP IP | gehua 多线 CDN，HTTP，Tengine |

### 2.3 API 域名：云端出口可达 ✅

| 从 | 请求 | 结果 |
| --- | --- | --- |
| 阿姆斯特丹云出口 | `GET /dictionary/getList?version=1.1.4`（免鉴权探针） | `{"code":0,"success":true}` |
| 南京（本机） | 同上 | `HTTP/2 200`，`set-cookie: acw_tc=…` |

判读：API 网关对海外云出口**不封锁**。addon 部署到 CF/Vercel 后，运行期调用 `api.chinaaudiovisual.cn` 的调度/签名接口在可达性上没问题。

> 注意：`getVisitor`（签发 token）实测按**出口 IP 计数建号**，同 IP 高频调用会偶发 `code:0 但 success:false, data:"错误"`（见 [01](01-接口明细.md) B.1）。共享云出口 IP 上这一风险更高——所以 addon 设计成**运行期不调用 getVisitor**，token 只在离线构建目录时用一次。

### 2.4 CDN 直链：云端探测失败，但不影响方案 ❌（且无关）

| 从 | 目标 | 结果 |
| --- | --- | --- |
| 内置 fetch | `http://audiovisual.vsd.gehua.net.cn/.../CCTV1HD_1200.m3u8?auth_key=…` | `502 Bad Gateway`（工具强制 HTTP→HTTPS 升级，gehua 无 HTTPS → 测试假象） |
| 云代理(allorigins) | 同上 | `522 connection timeout`（源站对 Cloudflare 出口握手超时/防火墙） |

判读：这两条都是**测试通道的假象/限制**（协议升级、代理源站策略），不能据此断言真实云函数出口不可达。更重要的是——**addon 从来不从自己的出口拉这条流**：

- addon 只做两件事：① 调 `api.chinaaudiovisual.cn/storage/geHuaLive?code=X` 拿新直链；② 把直链返回给 Stremio。
- 播放器（Kodi/Stremio/VLC）在自己的网络里拉 CDN 流；用户在哪（通常在境内），体验就跟现在用 VLC 播一样。

所以 §2.4 的失败**不构成部署障碍**。

## 3. 架构：现签替换静态快照

```
Stremio 客户端
   │ ① 点播 → GET /stream/movie/<id>.json   或   /stream/tv/<id>.json
   ▼
Addon（云 / 本地）
   │ 影视：GET api…/storage/video/<videoId>.mp4?definition=HD（带 signFile 头）→ 302 → 现签 auth_key
   │ 直播：GET api…/storage/geHuaLive?code=X（带 signFile 头）→ 302 → 新 auth_key 直链
   ▼
返回 { streams:[{url}] }  ← 永远是新地址，不存在"过期"
   │
   ▼
播放器用【用户自己的 IP + 可用 UA】拉流 → CDN（不经 addon）
```

与静态列表的本质区别：静态列表把 auth_key/sign **固化成文本**（必然过期）；addon 把这些参数的生产放在**点播当下**（永远新鲜）。这正是 [06 §3](06-认证时效与免刷新机制.md) 里 App 不卡的同一机制。

### 3.1 影视：从「零网络现签」改为「B.9 现取 302」（2026-12-24 更正）

**12-24 前**：vod 直链的 `?sign=` = `Base64(AES-ECB({"time":<ms>,"ip":"","vodFile":"<末段>"}))`，addon 存去掉 sign 的 baseUrl、点播时用当前毫秒重算 `vodStreamUrl()`（[cnav-core.js](../stremio/lib/cnav-core.js)），纯 AES、零网络，实测 `206 video/mp4`。

⚠️ **该结论已被服务端变更推翻**：`vod.chinaaudiovisual.cn` 启用 `auth_key` URL 鉴权后，裸 `?sign=` 一律 `403 · x-tengine-error: denied by req auth: no url arg auth_key`，根因见 [16](16-点播403根因与CDN鉴权变更.md)。

**现行路径**：`cnav-core.js` 的 `resolveVodAuthKey()` 从 baseUrl 提取 `videoId`，带 `signFile('<videoId>.mp4')` 头请求 `/storage/video/<videoId>.mp4?definition=HD`，取 302 `Location` 里的 `auth_key=<到期时刻>-0-0-<md5>`（A 型，TTL 4h）；`handler.js` 由宿主注入 `resolveVod`，多清晰度并发换取，失败才回退 `?sign=` 并在 stream 描述标注 403 风险。三个入口（本地 / Vercel / CF Workers）均已注入。

实测（12-24）：现取 `302` → 播放 `206 video/mp4 · x-oss-cdn-auth: success`，到期 = 现取 +4h；项目本地现签 `sign` 即可、无需 CDN 私钥，只需 `api.chinaaudiovisual.cn` 可达。证据链与参数见 [18](18-点播auth_key现取302修复路径.md)。

### 3.2 为什么直播只需一次轻量调度

`/storage/geHuaLive?code=X` 只要 `sign` 头（不要 token），返回 302 到带新 `auth_key` 的 CDN m3u8。addon 现调现返，实测返回的新直链 `auth_key` 到期时刻为「当前 + 几十分钟」，m3u8 `200`、首片可拼可播。

### 3.3 catalog 的 code 从哪来

`build-catalog.js` 从 `out/*.m3u8` + 探针 JSON 生成目录 v3；`--fetch-codes`（需 token）或 `--probe` 补齐直播 `code` 并还原影视专题层级。当前目录：9 catalog / 3185 items（**132 直播频道=独立 movie 平铺**，45 条有 code 可现取；影视 3053 series，含电视剧 1183 + 专题 760 + 单集影片 1110）/ 9945 视频。单集栏目已展开（体育 1→895 series）。无 code 的频道回退到带 auth_key 的静态地址（会过期，返回里如实标注）。目录设计见 [08](08-Stremio-Addon-完整使用说明.md)。

## 4. 部署选项

| 方案 | 出口 | 适用 | 关键点 |
| --- | --- | --- | --- |
| **本地 Node**（推荐起步） | 家宽/手机 IP | 个人使用、最稳 | `node stremio/addon.js`，Stremio 加 `http://127.0.0.1:7000/manifest.json` |
| **Vercel** | 海外云出口 | 想公网可访问 | `api/index.js` + `vercel.json`；API 出口实测可达 |
| **Cloudflare Workers** | 海外云出口 | 边缘、低延迟 | `cf-worker.js` + 纯 JS AES（无 node:crypto）；catalog 打包或放 KV |
| **nuvio provider / 客户端现签** | 用户侧 | 云出口被拒时 | addon 只返回 baseUrl，现签逻辑移植到 provider 运行时 |

三个运行入口功能等价（manifest/catalog/stream/health），签名实现两份但已校验逐字节一致（`node:crypto` ↔ 纯 JS AES，含中文文件名 4/4 一致）。

## 5. 验证清单（部署后）

> addon 已升级为**四模块 + 9 栏目分层目录**，完整逐项命令见 **[docs/08 §9](08-Stremio-Addon-完整使用说明.md)**。要点：

1. `GET /manifest.json` 返回 9 catalog、`resources=['catalog','meta','stream']`（search 为 catalog extra）。
2. `GET /health` 回显出口 IP，确认是云出口还是本地出口。
3. `GET /stream/series/<id>/1/1.json` 返回带 `auth_key` 的 URL（12-24 起 B.9 现取生效，不再是 `?sign=`）；拿 URL `Range: 0-1023` 应 `206 video/mp4`。
4. `GET /stream/series/<直播videoId>.json` 返回的 `auth_key` 首字段是**签发时刻**（≈刚刚），真实到期 = 签发 + 2h（2026-12-12 实测修正，见 [06 §2.4](06-认证时效与免刷新机制.md)）。
5. 播放器侧配置可用 UA（见 [05](05-直播403诊断与App抓包协作.md)），否则 gehua 直播 403。

## 6. 边界与合规

- addon 不缓存、不持久化用户数据；token 仅在离线构建时使用，不写进云函数环境变量也能运行（只是直播无 code）。
- 本项目仅用于协议兼容性与安全评估，不用于绕过鉴权、批量爬取或未经授权访问。
- 认证时效的底层分析见 [06](06-认证时效与免刷新机制.md)；实现速览见 [`stremio/README.md`](../stremio/README.md)。
- **四模块（catalog/search/meta/stream）的目录分层设计、字段完整性、安装部署与验证清单见 [08 · Stremio Addon 完整使用说明](08-Stremio-Addon-完整使用说明.md)**——本文（07）聚焦现签方案与出口 IP 实测，08 是使用权威文档。
