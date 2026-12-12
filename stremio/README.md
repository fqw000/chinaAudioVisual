# Stremio Addon · 中国视听（四模块版）

> 完整权威文档见 **[`docs/08-Stremio-Addon-完整使用说明.md`](../docs/08-Stremio-Addon-完整使用说明.md)**（设计评估 / 四模块 API / 字段表 / 部署 / 验证清单）。
> 背景：[`docs/07`](../docs/07-Stremio-Addon-现签方案.md)（出口 IP 实测）｜[`docs/06`](../docs/06-认证时效与免刷新机制.md)｜[`docs/05`](../docs/05-直播403诊断与App抓包协作.md)（直播 UA）。

状态：**可运行**。四模块（catalog / search / meta / stream）全部实现；本地端到端验证：影视现签 `206 video/mp4`、直播现取带**新 auth_key**、search 命中、meta 分集；离线自检 **33/33** 通过。真实海报/简介等 meta 富化为可选增强，见 [docs/09](../docs/09-Meta富化方案-IMDb与TMDB.md)。

## 核心原理

静态 `out/*.m3u8` 会过期（直播 auth_key 几十分钟、vod sign 数小时）。addon 把 App 的「开播现取」逻辑搬到服务端，在用户点播那一刻现签/现取：

| 类型 | 点播时 addon 做什么 | 网络 |
| --- | --- | --- |
| 影视 VOD | 拿 baseUrl 现算 `?sign=` | **零网络**（纯 AES） |
| 直播 | 拿 code 现调 `/storage/geHuaLive` → 302 到新 auth_key m3u8 | 仅 `api.chinaaudiovisual.cn` |

关键点：**addon 自己从不拉流**，视频由 Stremio 从用户自己的 IP 拉——云端部署只需 API 域名可达。详见 [07](../docs/07-Stremio-Addon-现签方案.md)。

## 目录分层（v3：9 catalog，直播 movie 平铺 + 影视展开）

```
侧边栏 9 个 catalog
├─ 电视直播  [movie] → 132 频道各自独立 movie，直接平铺；板块（总台/超高清/卫视/地面/教育台）为 genre 标签
├─ 影视剧    [series] → 1183 剧名 series + 76 单集（西游记 30 集…）
├─ 动画片    [series] → 29 series（122 影片）
├─ 纪录片    [series] → 532 series（1005 影片）
├─ 文化      [series] → 217 series（735 影片）
├─ 历史      [series] → 41 series（136 影片）
├─ 体育      [series] → 895 series（1853 影片）
├─ 流金岁月  [series] → 35 series（37 影片）
└─ 光影岁月  [series] → 45 专题 series（73 影片）
```

**v3 改动**：① 直播每频道改为独立 movie 平铺（原为 5 板块 series）；② 单集栏目从「整个栏目 1 个巨型 series」改为「有专题按专题聚成 series、单集影片各自独立 series」（体育 1→895）。专题来自 `--probe` 里影视列表的 `group` 字段；构建用 `node stremio/build-catalog.js --probe cnav-probe-full.json`。列表做成 series（不是 catalog）以避免上千剧名撑爆侧边栏。完整评估见 [docs/08 §1~2](../docs/08-Stremio-Addon-完整使用说明.md)。

## 四模块 API 速查

| 模块 | 路由 | 返回 |
| --- | --- | --- |
| catalog | `/catalog/series/{id}.json` | `{metas:[...]}` |
| **search** | `/catalog/series/{id}/search={词}.json` | `{metas:[...]}`（catalog extra） |
| meta | `/meta/series/{seriesId}.json` | `{meta:{...,videos:[...]}}` |
| stream | `/stream/series/{seriesId}/{season}/{episode}.json` | `{streams:[{url,title,name,description,behaviorHints}]}` |

meta 补全边界：原始接口精简字段为 `{name,kind,eps,dur,size,group}`（无简介/年份），但**原始响应里有真实封面 `cover` 字段**（此前遗漏，已纠正）。默认补 `description`（自动生成）、`poster`（SVG 占位）、`videos` 分集；不编造剧情与演职员。**可选增强**：`enrich-meta.js` 三层合并——① 底层原生封面（真实图，无需 key）作图片兜底；② TMDB 中文接口补简介/年份/评分/logo（需 key，内置公开测试 key 可验证）；③ IMDb 低置信降级。置信度过滤防错误匹配，产出 `catalog.enriched.json`，入口自动优先加载、缺失回退占位。详见 [docs/09](../docs/09-Meta富化方案-IMDb与TMDB.md) 与 [docs/08 §6](../docs/08-Stremio-Addon-完整使用说明.md)。

## 快速开始

```bash
cd china-audiovisual-protocol
node stremio/build-catalog.js --probe /workspace/cnav-probe-full.json   # 或你的探针路径；--token T --fetch-codes 可补直播 code
node stremio/selftest.js                    # 33/33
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
├── build-catalog.js      从 out/*.m3u8 生成分层 catalog.json（v3）
├── catalog.json          9 栏目 / 3185 items（直播132 movie+影视3053 series）/ 9945 视频
├── enrich-meta.js        构建期 meta 富化（底层原生封面 + TMDB 文字 + IMDb 降级 + 置信度过滤）
├── native-covers.json    底层接口真实封面映射（tools/extract-covers.py 产出，无需 key）
├── meta-cache.json       富化片名级缓存（生成物，可删重跑）
├── catalog.enriched.json 富化目录（生成物；存在则入口优先加载，否则回退 catalog.json）
├── selftest.js           离线自检（33/33）
├── vercel.json / wrangler.toml
└── README.md             本文件
```

## 合规

仅用于协议兼容性与客户端技术研究，不用于绕过鉴权、批量爬取或未授权访问。
