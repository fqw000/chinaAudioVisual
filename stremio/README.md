# Stremio Addon · 现签播放地址（实验）

> 目标：用「请求时现签」根治静态播放列表的认证过期问题（背景见 [`docs/07`](../docs/07-Stremio-Addon-现签方案.md) 与 [`docs/06`](../docs/06-认证时效与免刷新机制.md)）。
> 状态：**实验性、可运行**。本地已端到端验证：影视现签 URL 返回 `206 video/mp4`，直播现取 URL 返回带**新 auth_key** 的 m3u8。

## 1. 核心原理：把「现取」放到点播那一刻

静态 `out/*.m3u8` 会过期，是因为它把「开播瞬间才生成的鉴权参数」提前固化成了文本。App 不卡，是因为它每次开播才现取。addon 把 App 的逻辑搬到服务端：

| 类型 | 点播时 addon 做什么 | 是否访问 China 网络 | 交付给播放器的地址 |
| --- | --- | --- | --- |
| **影视 VOD** | 拿 `baseUrl` 现算 `?sign=`（`{"time","ip","vodFile"}` AES 加密） | **零网络**（纯 AES 计算） | 全新 `?sign=`，etime=当前毫秒 |
| **直播** | 拿 `code` 现调 `/storage/geHuaLive?code=X` → 302 到带新 `auth_key` 的 CDN m3u8 | 仅 `api.chinaaudiovisual.cn`（轻量调度接口） | 全新 `auth_key`，几十分钟内有效 |

关键点：**addon 自己从不拉流**。真正的视频流是 Stremio 播放器从**用户自己的 IP** 去 CDN 拉——addon 只在点播瞬间做一次签名/调度。所以云端部署只需 API 域名可达，不需要 CDN 对云端出口开放。

## 2. 为什么可以上云？（出口 IP 实测结论）

用云端出口（内置 fetch 从荷兰 AS139341，代表 CF/Vercel 类出口）实测：

| 目标 | 云端出口实测 | 结论 |
| --- | --- | --- |
| `api.chinaaudiovisual.cn`（公开接口） | `200 / code:0 / success:true` | ✅ **可达** —— addon 的直播调度、catalog 都靠它 |
| `/storage/geHuaLive` 调度接口 | 境内取到两级 302（yun.gehua:8088 → vsd.gehua），最终 m3u8 需可用 UA | ✅ 可达；但 gehua CDN 有 UA 子串黑名单，播放器需配 UA（见 docs/05） |
| gehua CDN 直链（HTTP） | 云代理强制升级 HTTPS 导致 522；属测试假象，非地域封锁 | ⚠️ 无关紧要：拉流走客户端 IP，不经 addon |

**结论**：CF/Vercel 云端部署**可行**。addon 只依赖 `api.chinaaudiovisual.cn`（云端可达）+ 纯本地 AES；CDN 拉流由客户端完成，不受云出口 IP 影响。

> ⚠️ 两个真实风险：① `getVisitor` 有**按出口 IP 的建号限流**——云端共享出口 IP 可能被限流；因此 addon **不自带 getVisitor**，token 由构建目录时一次性注入（`--token`），运行期不签号。② gehua CDN 的 UA 黑名单要求播放器配置可用 UA（见 docs/05）；这属于客户端配置，addon 无法绕过。

### 若云端出口仍不可达，两种降级方案
1. **本地部署**：`node stremio/addon.js`，Stremio 添加 `http://127.0.0.1:7000/manifest.json`。本机出口通常是家宽/手机 IP，API 与 CDN 均可直连，最稳。
2. **nuvio provider 方式**：nuvio / 自建 Stremio provider 把「取流地址」逻辑放在用户侧（客户端或用户可信任的边缘节点），addon 只返回 `baseUrl`，由客户端现签。等价于把本项目的 `vodStreamUrl` / `liveStreamUrl` 移植到 provider 运行时。

---

## 目录

```
stremio/
├── addon.js              Node 本地服务器（含 /health 出口自检）
├── api/index.js          Vercel serverless handler
├── cf-worker.js          Cloudflare Workers（ES module，纯 JS AES）
├── lib/cnav-core.js      签名 + 调度核心（Node）
├── lib/aes-js.js         纯 JS AES-256-ECB（Workers 用，已与 node:crypto 校验一致）
├── build-catalog.js      从 out/*.m3u8 生成 catalog.json（可选 --fetch-codes 补直播 code）
├── catalog.json          目录数据（132 直播 + 9832 影视，45 直播有 code 可现取）
├── selftest.js           离线自检（11/11）
├── vercel.json / wrangler.toml   云部署配置
└── README.md             本文件
```

## 快速开始（本地）

```bash
cd <项目根>
# 1) 生成目录（用缓存/指定 token 补直播 code；没有 token 则只用静态地址）
node stremio/build-catalog.js --fetch-codes   # 需 CNAV_TOKEN 环境变量
# 或： node stremio/build-catalog.js --probe out.json

# 2) 自检
node stremio/selftest.js

# 3) 启动
node stremio/addon.js 7000
# Stremio → Addons → 自定义地址 → http://127.0.0.1:7000/manifest.json
```

## 部署到 Vercel

```bash
cd stremio
vercel                       # 以本目录为项目根（vercel.json 同级）
vercel env add CNAV_TOKEN     # 仅 build-catalog 需要；运行期不需要
```
`vercel.json` 已把所有路径 rewrite 到 `/api/index.js`。`catalog.json` 随源码提交。

## 部署到 Cloudflare Workers

```bash
cd stremio
npm i -D wrangler
npx wrangler deploy           # 按 wrangler.toml：main=cf-worker.js
```
Workers 无 `node:crypto`，签名走 `lib/aes-js.js`（纯 JS，与 Node 版逐字节一致）。`catalog.json` 由 wrangler 打包内联；若超脚本体积上限，改用 KV（见 wrangler.toml 注释）。

## 验证现签是否生效

```bash
# 同一 id 请求两次，URL 应不同（毫秒时间戳在 sign 明文首个 AES 块）
curl -s localhost:7000/stream/movie/<id>.json
curl -s localhost:7000/stream/movie/<id>.json
# 解密 sign 可见 time 递增：
#   node -e 'const c=require("crypto"),k=Buffer.from("01234567890123450123456789012345");
#   ...createDecipheriv("aes-256-ecb",k,null)...'
# 直播：/stream/tv/<有code的id>.json 返回的 m3u8 里 auth_key 应是「刚刚」的到期时刻
```

`/health` 会回显 addon 的**出口 IP**，部署到云后访问它，对照本文 §2 判断出口形态。

## 合规

同主项目：仅用于协议兼容性与安全评估研究，不用于绕过鉴权、批量爬取或未授权访问。
