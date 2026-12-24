# 08 · Stremio Addon 完整使用说明（catalog / search / meta / stream 四模块）

> 本文是 `stremio/` 的**权威文档**：回答「四模块是否支持」「meta 补全到什么程度」「stream 字段是否完整」「目录分层设计是否合理」，并给出安装、部署、API、验证与维护的完整说明。
> 背景：[07 · 现签方案与出口 IP 实测](07-Stremio-Addon-现签方案.md)｜[06 · 认证时效](06-认证时效与免刷新机制.md)｜[05 · 直播 UA](05-直播403诊断与App抓包协作.md)。实现：[`stremio/`](../stremio/README.md)。

---

## 0. 直接回答三个问题

| 问题 | 回答 |
| --- | --- |
| **支持 catalog / search / meta / stream 四个模块吗？** | **全部支持。** `manifest.resources = ['catalog','meta','stream']`；search 是 Stremio 协议里 catalog 的标准 extra（不是独立 resource），已为每个 catalog 声明 `search` extra 并实现 `?search=` 路由。 |
| **meta 数据补全了吗？** | **在数据源允许的范围内补全了。** 补齐：`name`、`type`、`description`（自动生成的中文简介）、`poster`/`background`（SVG 占位封面 data URI）、`releaseInfo`（栏目名）、`links`、以及 series 的 `videos[]`（每集含 `id/title/season/episode/overview`）。**无法补的**：真实海报、剧照、简介正文、年份、演员、评分——原始 API 的列表项只有 `{name,kind,eps,dur,size,group}`，压根不返回这些字段（见 §6）。 |
| **stream 返回的 title / name / url 完整吗？** | **完整。** 每条 stream 含 `url`、`title`、`name`、`description`、`behaviorHints`；直播还带现取到期时刻，影视带时长/大小。详见 §5.3 字段表与实测样例。 |

---

## 1. 目录分层设计：评估与结论

> **🔄 v3 变更（用户最新要求，已实现）**：
> - **电视直播**：不再按「总台/超高清/卫视/地面/教育台」分板块 series —— 改为**每个频道是一个独立 movie**，直接平铺在「电视直播」catalog（板块降级为 genre 标签）。
> - **单集栏目**（动画片/纪录片/文化/历史/体育/流金岁月等）：不再把整个栏目塞进 1 个巨型 series —— 改为**有专题的按专题聚成 series、单集影片各自独立成 series**。
>
> 以下 §1.1~1.3 是「最初设想与评估」，v3 的最终结构以 **§2** 为准。

### 1.1 你的原始设想

> ① live 放一个 catalog，「超高清 / 卫视 / 地面 / 教育台」每个当作一个 series，每个频道是一个 episode；
> ② 动画片 / 影视剧 / 纪录片 / 文化 / 历史 / 体育 / 光影岁月 / 流金岁月各设为单独 catalog；
> ③ 栏目下含列表的：列表中有电视剧→该列表独立成一个 catalog；都是单集→列表名当栏目 catalog 里的一个 series，影片当 episode；
> ④ 电影只有 1 个 episode。

### 1.2 逐条评估

| 条目 | 评估 | 处理 |
| --- | --- | --- |
| ① 直播板块 = series，频道 = episode | ✅ 最初合理。**但用户最新要求改为平铺 movie**。 | **v3 已改**：132 频道各自独立 movie，直接显示在直播 catalog；板块降为 genre 标签。 |
| ② 8 个栏目各设 catalog | ✅ **合理**。catalog 是侧边栏入口，栏目级粒度正好。 | 采纳：扩展为 9 个 catalog（直播 + 8 栏目）。 |
| ③-a 含电视剧的列表独立成 catalog | ⚠️ **有严重问题**。光「电视剧/剧名」分组就有 **1183 个**，若每个独立成 catalog，manifest 会有 1200+ catalog，Stremio 侧边栏直接不可用、manifest 体积暴涨、加载极慢。 | **改进**：列表统一做成所属栏目 catalog 里的**一个 series meta**，剧集作为它的 episodes。效果等价（点开列表=看到分集），但 catalog 数量恒定 9 个。 |
| ③-b 全单集列表：列表名当 series，影片当 episode | ✅ 合理，但**最初把整栏目塞进 1 个 series 过度聚合**。 | **v3 已展开**：有专题的按专题聚成 series、单集影片各自独立 series（体育 1→895 个 series）；电影天然 1 集。 |
| ④ 电影只有 1 个 episode | ✅ **合理**。 | 采纳：光影岁月/流金岁月下的影片 series，每部影片 1 个 episode。 |

### 1.3 更好建议（已采纳的关键改进）

1. **catalog 数量恒定，绝不随影片数增长**——这是 Stremio 可用性的硬约束。用 series meta 承载「列表」，用 `videos[]` 承载「分集/影片」，层级一样清晰，侧边栏却只有 9 项。
2. **search 用 catalog extra**——Stremio 的搜索不是独立资源，而是 `/catalog/{type}/{id}/search=关键词.json`。已给每个 catalog 声明 search extra 并实现。
3. **genre 筛选**——每个 series 的栏目名写入 `genre`，manifest 声明 genre extra，可在栏目内按子分类筛选（直播 catalog 有 5 个 genre：总台/超高清/卫视/地面/教育台）。
4. **meta 带占位海报**——数据源无海报，但空 poster 在 Stremio 里是灰色方块；用按名称哈希配色的 SVG data URI 占位，观感完整且零外部依赖。
5. **三入口共用一套路由**——`lib/handler.js` 统一 catalog/meta/stream，本地、Vercel、CF Workers 只注入各自的签名实现，避免三个部署版本行为漂移。

---

## 2. 最终目录结构（v3：9 catalog，直播 movie 平铺 + 影视展开 series）

```
Stremio 侧边栏（9 个 catalog）
│
├─ 📺 电视直播  cnav.live  [type=movie]
│    → 132 个频道各自是独立 movie，直接平铺显示在 catalog（不再分板块 series）
│       CCTV-1综合 / CCTV-2财经 / … / 北京卫视 / … / 江苏城市 / …
│       原板块（总台/超高清/卫视/地面/教育台）降级为 genre 标签，仍可按板块筛选
│
├─ 🎬 影视剧    cnav.tvseries  [series]  → 1183 个剧名 series（西游记 30 集…）+ 76 单集影片
├─ 🎞 动画片    cnav.cartoon   [series]  → 29 个 series（有专题的聚合 + 单集影片各自独立，共 122 影片）
├─ 🎥 纪录片    cnav.documentary[series] → 532 个 series（共 1005 影片）
├─ 🏛 文化      cnav.culture   [series]  → 217 个 series（共 735 影片）
├─ 📜 历史      cnav.history   [series]  → 41 个 series（共 136 影片）
├─ ⚽ 体育      cnav.sports    [series]  → 895 个 series（共 1853 影片）
├─ ✨ 流金岁月  cnav.liujin    [series]  → 35 个 series（共 37 影片）
└─ 🌅 光影岁月  cnav.guangying [series]  → 45 个专题 series（共 73 影片）
```

> **v3 展开规则（本次改动）**：
> 1. **直播**：每个频道从"板块 series 里的一个 episode"改为**独立 movie meta**，直接平铺在「电视直播」catalog —— 打开即见 132 个频道，点哪个播哪个；板块名保留为 `genre`，可在侧边栏按板块筛选。
> 2. **单集栏目**（动画片/纪录片/文化/历史/体育/流金岁月）：从旧版"整个栏目塞进 1 个巨型 series"（体育 1871 集）改为——**有专题(列表)的影片按专题聚成一个 series，无专题的单集影片各自独立成一个 series**。这样体育从 1 个 series 展开为 895 个，浏览/搜索体验与影片列表一致。
> 3. **电视剧**：每部剧仍是 1 个 series、每集 1 个 episode（不变）。
>
> 专题层级来自 `--probe cnav-probe-full.json` 里影视列表项的 `group` 字段（覆盖约 7805/8983 条）；未匹配到探针的全量条目各自成独立单集 series，不丢条目。catalog 总数 3185 items / 9945 视频。

### 数据层级来源（v3）

| 层级 | 数据来源 |
| --- | --- |
| 频道（独立 movie） | `out/live.m3u8` 每条 `#EXTINF` + URL；`--probe` 补 code 供现取 |
| 板块（genre 标签） | `out/live.m3u8` 的 `#EXTINF` 前缀（如「卫视频道 · 北京卫视」）取"·"前部分 |
| 栏目（动画片/影视剧…） | `out/vod.m3u8` 的 `#EXTGRP`（如「电视剧/西游记」「电影/体育」）映射 |
| 专题 / 剧名（series） | 电视剧取 `#EXTGRP` 斜杠后部分；电影类取探针 `list[].group` |
| 影片 / 分集（episode） | `#EXTINF` 标题 + URL |
| 时长 / 大小（overview） | 可选：`--probe cnav-probe-full.json` 从探针 `list[].dur/size` 补 |

---

## 3. manifest.json 说明

```jsonc
{
  "id": "org.chinaaudiovisual.stremio",
  "version": "2.0.0",
  "name": "中国视听 (CNTV)",
  "resources": ["catalog", "meta", "stream"],   // 四模块：search 是 catalog 的 extra
  "types": ["movie", "series"],
  "catalogs": [
    {
      "type": "movie", "id": "cnav.live", "name": "电视直播",
      "extra": [
        { "name": "search", "isRequired": false },
        { "name": "genre", "isRequired": false, "options": ["总台频道", "卫视频道", "地面频道", "…"] }
      ]
    },
    {
      "type": "series", "id": "cnav.tvseries", "name": "影视剧",
      "extra": [
        { "name": "search", "isRequired": false },
        { "name": "genre", "isRequired": false, "options": ["影视剧"] }
      ]
    }
    // …其余 8 个
  ],
  "behaviorHints": { "configurable": false }
}
```

> `types` 为 `['movie','series']`：**电视直播 catalog 的 132 个频道是独立 movie**（type=movie，直接平铺），影视类栏目是 series（专题/剧名为 series、影片/分集为 episode）。两类资源各自的 meta 与 stream 路由都已实现。

---

## 4. catalog 与 search API

### 4.1 路由

| 路由 | 作用 | 返回 |
| --- | --- | --- |
| `/catalog/movie/cnav.live.json` | 电视直播：132 个独立频道 movie 直接平铺 | `{ metas: [...] }`（每项 type=movie） |
| `/catalog/movie/cnav.live/genre={板块}.json` | 直播按板块筛选（总台/超高清/卫视/地面/教育台） | `{ metas: [...] }` |
| `/catalog/series/{catalogId}.json` | 该栏目全部 series（专题/剧名/单集影片） | `{ metas: [...] }` |
| `/catalog/{type}/{catalogId}/search={关键词}.json` | 在该栏目内搜索（匹配剧名/简介/分集标题） | `{ metas: [...] }` |
| `/catalog/{type}/{catalogId}/genre={分类}.json` | 栏目内按 genre 筛选 | `{ metas: [...] }` |

### 4.2 meta preview 字段（catalog 列表项）

| 字段 | 值 | 说明 |
| --- | --- | --- |
| `id` | `ser:xxxx`（影视）/ `chl:xxxx`（直播频道） | 稳定 SHA1，用作 meta/stream 的标识 |
| `type` | `series`（影视）/ `movie`（直播频道） | 直播是独立 movie，影视是 series |
| `name` | 剧名 / 专题名 / 频道名 | 数据源原始标题 |
| `poster` / `background` | `data:image/svg+xml;charset=utf-8,...` | 按名称哈希配色的 SVG 占位封面 |
| `description` | 中文简介（自动生成） | 含栏目、集数、现签说明 |
| `releaseInfo` | 栏目名 | 数据源无年份，用栏目名占位 |
| `links` | `[{name:栏目, category:'Genres', url:...}]` | 点击跳到该 genre |

### 4.3 实测样例

```bash
curl -s localhost:7000/catalog/movie/cnav.live.json | jq '.metas | length'          # 132（独立频道）
curl -s localhost:7000/catalog/series/cnav.sports.json | jq '.metas | length'        # 895（专题/单集影片）
curl -s 'localhost:7000/catalog/series/cnav.tvseries/search=%E8%A5%BF%E6%B8%B8%E8%AE%B0.json' | jq '.metas[].name'
# ["西游记"]
```

---

## 5. meta 与 stream API

### 5.1 meta 路由

`/meta/series/{seriesId}.json` → `{ meta: {...} }`，在 preview 字段基础上增加：

| 字段 | 说明 |
| --- | --- |
| `videos[]` | 分集列表；每集：`id`（`ser:xxx__s1eN`）、`title`、`season`=1、`episode`=N、`overview`（时长/大小）、`thumbnail`=null |

> 直播频道是独立 movie，通常无需 `/meta/movie/`（Stremio 打开 movie 直接请求 stream）；如需也可返回其单个 video。
> `thumbnail` 为 null：原始 API 不返回逐集缩略图（见 §6）。Stremio 会用默认占位。

实测：`西游记` 的 meta 含 30 个 videos，首条 `id=ser:c8c7b5eaa6e3__s1e1, title=第1集 猴王出世`。

### 5.2 stream 路由

| 路由 | 作用 |
| --- | --- |
| `/stream/movie/{channelId}.json` | 直播频道（type=movie）：现取新 auth_key 地址 |
| `/stream/series/{seriesId}/{season}/{episode}.json` | Stremio 标准分集路由（播放器点某集时请求这个） |
| `/stream/series/{videoId}.json` | 直接用 meta.videos[].id（调试/兼容） |

### 5.3 stream 字段表（完整性）

| 字段 | 影视（B.9 现取 auth_key） | 直播（现取） | 说明 |
| --- | --- | --- | --- |
| `url` | ✅ 全新 `?auth_key=<到期>-0-0-<md5>` | ✅ 全新 `auth_key` m3u8 | 点播那一刻现取，非静态过期链接 |
| `title` | `中国视听 · 现取 auth_key` | `中国视听 · 直播（现取）` | 流标题 |
| `name` | `第N集 xxx · 现取 · HH:MM:SS 到期` | `频道名 · HH:MM:SS 到期` | 播放器显示名，含到期提示；**点播 A 型首字段即到期（TTL 4h，见 [18 §2](18-点播auth_key现取302修复路径.md)）**，直播 B 型按签发 +2h 折算（见 [06 §2.4](06-认证时效与免刷新机制.md)） |
| `description` | 栏目 · 时长 · 大小 · B.9 现取 auth_key（TTL 4h） | 板块 · code · 说明 | 附加信息；现取失败会标注「此 ?sign= 地址当前会 403」 |
| `behaviorHints` | `{notWebReady:false}` | `{notWebReady:false}` | 均为可直接播放的 HTTP 流 |

实测样例（影视，12-24 起）：

```json
{
  "streams": [{
    "url": "https://vod.chinaaudiovisual.cn/.../xxx-hd.mp4?auth_key=<到期时刻>-0-0-<md5>",
    "title": "中国视听 · 现取 auth_key",
    "name": "第1集 猴王出世 · 现取 · 19:48:32 到期",
    "description": "影视剧 · 时长 45:12 · 大小 1.20G · B.9 现取 auth_key（TTL 4h）",
    "behaviorHints": { "notWebReady": false }
  }]
}
```

> ⚠️ **2026-12-24 变更**：旧的「零网络纯 AES 现算 `?sign=`」已作废（`?sign=` 现在一律 403），
> 三个入口均注入 `resolveVod` 经 B.9 现取 302 换服务端现签地址。根因见 [16](16-点播403根因与CDN鉴权变更.md)，
> 现取通道见 [18](18-点播auth_key现取302修复路径.md)。

实测样例（直播）：

```json
{
  "streams": [{
    "url": "http://audiovisual.vsd.gehua.net.cn/live/CCTV1HD_1200.m3u8?sign=test&auth_key=<新到期>-...",
    "title": "中国视听 · 直播（现取）",
    "name": "CCTV-1综合 · 17:31:48 到期",
    "description": "总台频道 · code=27748 · 点播时现取新鉴权地址",
    "behaviorHints": { "notWebReady": false }
  }]
}
```

> 直播 UA：gehua CDN 有 UA 子串黑名单（见 [05](05-直播403诊断与App抓包协作.md)），播放器仍需在设置里配一个可用 UA（如 `VLC/3.0.20` 或 App 抓包原值）。addon 侧已用白名单 UA 保证调度成功，但拉流 UA 由播放器决定，addon 无法代配。

---

## 6. meta 数据的边界：哪些能补、哪些补不全

原始 API 的**精简列表项**字段（探针 `list` 提取，实测 `cnav-probe-full.json`）：

```json
{ "i": 1, "name": "《林海雪原》高清修复版", "kind": "电影",
  "eps": 1, "dur": "1:56:34", "size": "8.40G", "group": "—" }
```

- **精简列表有**：`name`（标题）、`kind`（电影/电视剧/剧集）、`eps`（集数）、`dur`（时长）、`size`（大小）、`group`（专题）。
- **精简列表没有**：海报、简介正文、年份、演员、导演、评分、逐集缩略图。
- **但原始响应里有**：影片/频道对象带真实封面 `cover` 字段（如 `《林海雪原》高清修复版` 的 `1596*1074*...png`，`curl -L` 实测 `200 image/png`）——此前只看精简 `list` 漏掉了，已纠正。

因此本 addon 的 meta **只补数据源存在或可安全生成/派生的字段**，不编造演职员与剧情。无富化时占位海报是「按名称生成的 SVG」，明确不是真实封面。

**真实海报/简介/年份/评分/logo 的补全见 [docs/09](09-Meta富化方案-IMDb与TMDB.md)**：`enrich-meta.js` 三层合并——① 底层原生封面（真实图，无需 key，来自原始响应 `cover`）作图片兜底；② TMDB 中文接口补文字 meta（简介/年份/评分/logo，需 key，内置公开测试 key 可验证）；③ IMDb 低置信降级。置信度过滤防错误匹配，产出 `catalog.enriched.json`，入口优先加载，`handler.js` 的 `metaPreview`/`metaDetail` 优先使用其 `enrich` 字段，缺失时自动回退占位。关键结论：**底层封面无需 key 即可用于真实图；TMDB key 仅文字 meta 需要**。

---

## 6.5 播放常见问答（清晰度 / 过期误判 / 失败频道）

**Q1：直播源有清晰度选择吗？CCTV-1 返回的数据里分不同清晰度吗？**
没有。直播走 `geHuaLive?code=<频道号>`，服务端下发给 CCTV-1 的是**单码率 m3u8**（文件名 `CCTV1HD_1200.m3u8`，约 1200kbps）。核查整个原始探针数据：`BANDWIDTH` / `#EXT-X-STREAM-INF`（多码率 master playlist 标志）出现 **0 次**；频道列表项与 `addrs[]` 里都没有 `definition/quality/bitrate` 多档数组——`definition`（LD/SD/HD）字段只出现在**点播** `playInfos`（917 次），直播链路完全不返回。全部 45 个 gehua 频道只有 `1200`（44 个）和 `800`（CGTN 1 个）两种固定档，且是**不同频道各自的档位**，不是同一频道可选的多清晰度。

**Q2：为什么导出的 live.m3u8 播放效果不如 App 客户端清晰？**
因为服务端没有给直播多一档可选，导出拿到的就是唯一的 1200kbps 档。App 看起来更清晰，来自其内置播放器（阿里/系统播放器）的解码、缓存与画质增强策略，而非更高码率的源。想更高画质只能用源头自带的高清频道（"超高清频道"板块的 4K 台），但这些台多为腾讯云 `txSecret/txTime` 防盗链、地域受限，海外出口测会 Geoblocked。

**Q3：为什么"认证过期"后 live.m3u8 还能播？**
这是旧版**标注错误**造成的误判，不是真的没过期。gehua `auth_key` 首字段（如 `1797062604`）是**签发时刻**，不是到期时刻；实测有效期 ≈ **签发 + 2 小时**。旧版把它直接标成"预计失效时间"，早标了约 2 小时，所以按旧标注以为过期、实际还能播。已修正：`expiryOf()` 与 out 文件头均按"签发+2h"折算（实证见 [06 §2.4](06-认证时效与免刷新机制.md)）。**判断真实过期以 CDN 返回 403 为准。**（2026-12-17 复测：首字段实为「请求时刻 +1800s」、每次现取新签，量级仍约 2h；完整分类与刷新机制见 [15](15-播放地址真实有效期与刷新机制.md) §3.3。）

**Q4：IPTVChecker 实测 133 条里 19 条失败，是什么原因？**
114 Alive / 12 Geoblocked / 7 Dead。失败集中在少数第三方源，与导出主链路和 UA/时效无关：
- **12 Geoblocked**：江苏/山东/四川 4K、江苏城市/综艺/影视/新闻/体育/优漫卡通——腾讯云 `txSecret/txTime` 与地方台 `auth_key`/`k=` 防盗链 + 地域限制，需境内出口/正确 Referer，导出侧无法直接修。
- **7 Dead**：吉林都市/生活/影视/乡村/综艺、通化新闻（源站 `index.m3u8` HTTP 567，源站波动——境内复测吉林都市已恢复 200）、江门综合（HTTP 400）。源站侧问题，重导有机会恢复。
- 对照：44 个 gehua 频道（含全部 CCTV）全部 Alive，说明导出逻辑本身正常。

---

## 7. 安装与部署

### 7.1 本地（推荐先测）

```bash
cd china-audiovisual-protocol
# 1) 生成/更新目录（用 --probe 补时长大小与直播 code，无需网络）
node stremio/build-catalog.js --probe /workspace/cnav-probe-full.json
# 若要用 API 现取直播 code（需缓存 token）：
# node stremio/build-catalog.js --token "$TOKEN" --fetch-codes

# 2) 自检（55/55，含 B.9 现取分支）
node stremio/selftest.js

# 3) 启动
node stremio/addon.js 7000
```

Stremio → 左侧 Addons 图标 → 搜索框粘贴 `http://127.0.0.1:7000/manifest.json` → Install。

### 7.2 Vercel

以 `stremio/` 为项目根（含 `vercel.json`）：

```bash
cd stremio && vercel
```
`vercel.json` 把所有请求 rewrite 到 `api/index.js`；`catalog.json` 随源码打包。安装地址 `https://<你的域>/manifest.json`。

### 7.3 Cloudflare Workers

```bash
cd stremio && npx wrangler deploy
```
`wrangler.toml` 指定 `main = "cf-worker.js"`，wrangler 的 esbuild 会把 `handler.js`、`aes-js.js`、`catalog.json` 打进单文件。Workers 无 `node:crypto`，签名走纯 JS AES（已与 `node:crypto` 逐字节校验一致，含中文文件名）。

### 7.4 三种部署的一致性

| 入口 | 签名实现 | 路由 | 目录 |
| --- | --- | --- | --- |
| `addon.js`（本地） | `lib/cnav-core.js`（node:crypto） | `lib/handler.js` | fs 读 `catalog.json` |
| `api/index.js`（Vercel） | `lib/cnav-core.js` | `lib/handler.js` | fs 读 `catalog.json` |
| `cf-worker.js`（CF） | `lib/aes-js.js`（纯 JS） | `lib/handler.js` | import `catalog.json` |

三者共用 `lib/handler.js`，四模块行为完全一致；仅签名后端不同。

---

## 8. 维护

| 场景 | 操作 |
| --- | --- |
| 影片/频道有增减 | 重跑 `node src/cnav-probe.js --export out` → `node stremio/build-catalog.js --probe <探针JSON>` |
| 直播地址过期且无 code | 用 `--token <t> --fetch-codes` 补 code 启用现取 |
| 补时长/大小/播出版块细化 | 在探针导出时把 `group` 字段写入 `#EXTGRP` 的第三段，再改 `build-catalog.js` 的 `columnOf()` |
| 加真实海报/简介 | 在 `catalog.json` 的 item 上加 `poster`/`plot`，并在 `handler.js` 的 `metaPreview()` 里优先读取 |
| 换签名密钥/算法 | 同步改 `lib/cnav-core.js`（Node）与 `lib/aes-js.js`（CF），跑 `selftest.js` 校验一致 |

---

## 9. 验证清单（部署后逐项确认）

```bash
BASE=http://127.0.0.1:7000            # 或你的云端地址

# ① manifest 四模块声明
curl -s $BASE/manifest.json | jq '.resources, (.catalogs|length)'
# 期望：["catalog","meta","stream"] 与 9

# ② catalog + search
curl -s $BASE/catalog/series/cnav.tvseries.json | jq '.metas|length'        # >1000
curl -s "$BASE/catalog/series/cnav.tvseries/search=%E8%A5%BF%E6%B8%B8%E8%AE%B0.json" | jq '.metas[].name'

# ③ meta 分集
SID=$(curl -s $BASE/catalog/series/cnav.tvseries.json | jq -r '.metas[0].id')
curl -s $BASE/meta/series/$SID.json | jq '.meta.videos|length'               # >1

# ④ stream 现取（带 auth_key + 可播；12-24 起不再检查 ?sign= 是否变化）
U=$(curl -s $BASE/stream/series/$SID/1/1.json | jq -r '.streams[0].url')
echo "$U" | grep -q 'auth_key=' && echo "B.9 现取生效"
curl -s -L -o /dev/null -w '%{http_code} %{content_type}\n' -r 0-1023 "$U"  # 206 video/mp4

# ⑤ 直播现取
LID=$(curl -s $BASE/catalog/series/cnav.live.json | jq -r '.metas[0].id')
curl -s $BASE/meta/series/$LID.json | jq '.meta.videos[0].id'                # 取 episode id
# 用该 id 请求 /stream/series/<videoId>.json，name 应含「到期」时刻

# ⑥ 出口 IP（云端部署后确认形态）
curl -s $BASE/health | jq '.exitIp, .counts'
```

全部通过即表示四模块、现签现取、meta 分集均正常。

---

## 10. 合规

同主项目：仅用于协议兼容性与客户端技术研究，不用于绕过鉴权、批量爬取或未授权访问。示例 token/sign 均为过期样本。
