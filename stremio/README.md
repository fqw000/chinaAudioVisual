# Stremio Addon · 中国视听（四模块版）

> 完整权威文档见 **[`docs/08-Stremio-Addon-完整使用说明.md`](../docs/08-Stremio-Addon-完整使用说明.md)**（设计评估 / 四模块 API / 字段表 / 部署 / 验证清单）。
> 背景：[`docs/07`](../docs/07-Stremio-Addon-现签方案.md)（出口 IP 实测）｜[`docs/06`](../docs/06-认证时效与免刷新机制.md)｜[`docs/05`](../docs/05-直播403诊断与App抓包协作.md)（直播 UA）。

状态：**可运行**。四模块（catalog / search / meta / stream）全部实现；本地端到端验证：影视现签 `206 video/mp4`、直播现取带**新 auth_key**、search 命中、meta 分集；离线自检 **22/22** 通过。

## 核心原理

静态 `out/*.m3u8` 会过期（直播 auth_key 几十分钟、vod sign 数小时）。addon 把 App 的「开播现取」逻辑搬到服务端，在用户点播那一刻现签/现取：

| 类型 | 点播时 addon 做什么 | 网络 |
| --- | --- | --- |
| 影视 VOD | 拿 baseUrl 现算 `?sign=` | **零网络**（纯 AES） |
| 直播 | 拿 code 现调 `/storage/geHuaLive` → 302 到新 auth_key m3u8 | 仅 `api.chinaaudiovisual.cn` |

关键点：**addon 自己从不拉流**，视频由 Stremio 从用户自己的 IP 拉——云端部署只需 API 域名可达。详见 [07](../docs/07-Stremio-Addon-现签方案.md)。

## 目录分层（9 catalog + 1201 series + 9964 视频）

```
侧边栏 9 个 catalog（type=series）
├─ 电视直播  → 5 板块 series（总台/超高清/卫视/地面/教育台），132 频道 episodes
├─ 影视剧    → 1183 剧名 series（西游记 30 集…）
├─ 动画片 / 纪录片 / 文化 / 历史 / 体育 / 流金岁月 → 单集 series（影片为 episodes）
└─ 光影岁月  → 6 专题 series（儿时记忆/英雄儿女/烽火岁月/光影留声…）
```

设计取舍：**列表做成 series（不是 catalog）**，因为「电视剧/剧名」分组有 1183 个，若每个独立成 catalog 会撑爆 Stremio 侧边栏；用 series + videos 表达层级，效果等价而 catalog 恒定 9 个。完整评估见 [docs/08 §1](../docs/08-Stremio-Addon-完整使用说明.md)。

## 四模块 API 速查

| 模块 | 路由 | 返回 |
| --- | --- | --- |
| catalog | `/catalog/series/{id}.json` | `{metas:[...]}` |
| **search** | `/catalog/series/{id}/search={词}.json` | `{metas:[...]}`（catalog extra） |
| meta | `/meta/series/{seriesId}.json` | `{meta:{...,videos:[...]}}` |
| stream | `/stream/series/{seriesId}/{season}/{episode}.json` | `{streams:[{url,title,name,description,behaviorHints}]}` |

meta 补全边界：原始 API 只有 `{name,kind,eps,dur,size,group}`，无海报/简介/年份——本项目补 `description`（自动生成）、`poster`（SVG 占位 data URI）、`videos` 分集；不编造剧情与演职员。详见 [docs/08 §6](../docs/08-Stremio-Addon-完整使用说明.md)。

## 快速开始

```bash
cd china-audiovisual-protocol
node stremio/build-catalog.js --probe /workspace/cnav-probe-full.json   # 或你的探针路径；--token T --fetch-codes 可补直播 code
node stremio/selftest.js                    # 22/22
node stremio/addon.js 7000
# Stremio → Addons → 自定义地址 → http://127.0.0.1:7000/manifest.json
```

部署 Vercel：`cd stremio && vercel`；CF Workers：`cd stremio && npx wrangler deploy`。三入口共用 `lib/handler.js`，四模块行为一致。

## 目录结构

```
stremio/
├── addon.js              本地服务器（Node）
├── api/index.js          Vercel serverless 入口
├── cf-worker.js          Cloudflare Workers（纯 JS AES）
├── lib/handler.js        ★ 共享四模块路由（catalog/search/meta/stream）
├── lib/cnav-core.js      签名+调度（Node:crypto）
├── lib/aes-js.js         纯 JS AES-256-ECB（Workers；已校验逐字节一致）
├── build-catalog.js      从 out/*.m3u8 生成分层 catalog.json（v2）
├── catalog.json          9 栏目 / 1201 series / 9964 视频
├── selftest.js           离线自检（22/22）
├── vercel.json / wrangler.toml
└── README.md             本文件
```

## 合规

仅用于协议兼容性与客户端技术研究，不用于绕过鉴权、批量爬取或未授权访问。
