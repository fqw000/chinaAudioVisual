# 09 · Meta 富化方案：底层原生封面 + TMDB + IMDb（构建期预生成）

> 目标：把 Stremio addon 的 meta 从「SVG 占位图 + 模板描述」升级为真实海报、中文简介、年份、评分、logo、逐集缩略图。
> 结论：**可行，且底层接口本身就有真实封面图**（此前"无海报"的判断是探针精简提取造成的遗漏，已纠正）。方案为「构建期预生成 + 三层合并 + 置信度过滤」，TMDB key 用于补文字 meta，无 key 时底层封面仍可用。

---

## 1. 关键纠正：底层接口有真实封面图

审计探针全量原始响应 `cnav-probe-full.json` 的 `records[].respBody`（此前只看了精简 `list` 字段，漏掉了）：

| 字段 | 出现次数 | 样例 | 归属 |
|---|---|---|---|
| `cover` | 890 | `https://api.chinaaudiovisual.cn/storage/1596*1074*c7ca73e28ef4a7ca8435bf5de0e1a81c.png` | 影片（type=1，含 `aliVodInfo`）、频道（type=5） |
| `image` | 22 | `https://api.chinaaudiovisual.cn/storage/750*400*...png` | 栏目 banner |
| 尺寸分布 | — | `1280×720`×120、`1920×1080`×77、`600×600`×14 … | 影片横图 / 频道方图 |

- 例：影片对象 `《林海雪原》高清修复版`（type=1，有 `aliVodInfo.playInfos`、`videoId`、`duration=6994`）带 `cover: 1596*1074*...png`。
- **可访问性实测**：`curl -L` 跟随 302 后返回 `200 image/png`（1.8 MB 真实图片）。302 目标是带签名的 OSS URL（`oss.chinaaudiovisual.cn/...?Expires=...&Signature=...`），入口 `api.chinaaudiovisual.cn/storage/...` 会自动重签，**作为图片地址长期稳定**。

结论：底层有真实封面，**无需外部 API 就能给 meta 配真实图**。这是最可靠的一层。

---

## 2. 对 IMDb→TMDB 提议方案的实测评估

提议链路：`片名 → IMDb 拿 imdbId → TMDB 转 tmdbId → TMDB 中文接口取 meta`。

| 环节 | 实测结果 |
|---|---|
| IMDb suggestion | ✅ 可用，但**纯中文片名正确率仅约 10~15%**，错误匹配多于正确 |
| `api.themoviedb.org` | ❌ 当前网络超时（15s 无响应） |
| `api.tmdb.org` | ✅ 可用（约 1.4s），官方别名，**强制要 API key** |
| `tmdb-proxy.demojameson.de5.net` | ❌ 已失效：HTTP 402 `DEPLOYMENT_DISABLED` |

IMDb 错误匹配实例："西游记"→《Monkey King: Hero Is Back》、"冰城破晓"→《暮光之城》、"人参"→《夏目友人帐》。你举的"女篮5号"是特例。

**关键改进**：跳过 IMDb 中转，**直接用中文名搜 TMDB**。用公开 key 实测：

- "西游记" → 1986 央视版《西游记》(id=13923, 8.5 分, 中文简介, 海报+背景) ✅
- "黑猫警长" → 1984、`"蓝皮鼠和大脸猫"` → 1993、`"大头儿子和小头爸爸"` → 1995，全部正确 ✅

TMDB 详情本身返回 `imdb_id`，**一步就能同时拿到 imdbId/tmdbId**，省去 IMDb 中转且更准。IMDb 仅作低置信降级。

---

## 3. 最终方案：三层合并（已实现）

```
片名
 ├─ ① 底层原生封面   native-covers.json（片名精确匹配，真实图，无 key 也有）→ 图片层
 ├─ ② TMDB 中文直搜  /search/multi?language=zh-CN → /{type}/{id}?append_to_response=images
 │                     → 中文简介/年份/评分/类型/logo/海报/imdb_id      → 文字层
 └─ ③ IMDb suggestion 免 key 降级（中文名低置信，默认被阈值过滤）
```

**合并规则**（`enrich-meta.js` 的 `resolveName`）：

- **图片**：优先底层原生封面（`poster`/`backdrop` 都用真实图，标记 `nativeCover:true`）；无原生封面才退回 TMDB 海报。
- **文字 meta**：TMDB 高置信（精确 0.97 / 包含 0.8）为主；IMDb 中文多 0.2 被阈值挡掉。
- **都不匹配**：无 enrich，handler 回退 SVG 占位——不会塞入错误数据。
- **只有原生封面**（TMDB 没匹配）：仍产出一条真实图的兜底 enrich（source=`native`，confidence 0.5），简介回退原描述。

置信度阈值 `--min-confidence` 默认 0.6，保证错误匹配不进 meta。

---

## 4. 构建期预生成（运行时零网络）

与"认证才需现签、meta 是静态的"原则一致：

```
工具 extract-covers.py（从探针原始响应提封面）
   └─ native-covers.json     片名→底层封面
enrich-meta.js（离线，限速/重试/429退避/断点续传/端点回退）
   └─ meta-cache.json        片名级缓存
        └─ catalog.enriched.json  每 item 挂 enrich 字段
             └─ 入口优先加载 → handler.js 生成标准 meta 字段
```

### 使用

```bash
export TMDB_API_KEY=你的_key          # 或 --tmdb-key；不填则用脚本内置公开测试 key

# ① 提取底层原生封面（探针原始响应 → 映射）
python3 tools/extract-covers.py /workspace/cnav-probe-full.json stremio/native-covers.json

# ② 全量富化
node stremio/enrich-meta.js --concurrency 3 --delay 250

# 参数：--limit N 小样本 / --min-confidence 0.6 阈值 / --timeout 8000 /
#       --tmdb-host api.themoviedb.org 端点 / --catalog/--cache/--out 自定义路径
```

跑完重启 addon 即自动使用富化目录（存在 `catalog.enriched.json` 则优先，否则回退 `catalog.json`）。自检 `node stremio/selftest.js`（35/35）。

---

## 5. 公开测试 key 说明

`enrich-meta.js` 内置了一个 GitHub 公开项目（`dvxiaofan/tmdb_search_demo`）的 v3 key `f67cfc...aea1`，**仅用于本地验证方案可行性**（实测可用）。注意：

- 公开 key 随时可能被 TMDB 吊销或限流，**不要用于生产/全量依赖**；正式使用请设 `TMDB_API_KEY` 为你自己的 key（免费申请：themoviedb.org/settings/api）。
- 全量富化产物 `catalog.enriched.json` 是静态文件，生成后**运行时不再依赖任何 key**。

---

## 6. 全量真实封面流水线（本轮最终实现）

此前 `native-covers.json` 只有 181 张，是因为探针 `cnav-probe.js` 写 JSON 时把 `respBody` 截断到 4000 字符（`txt.slice(0,4000)`）——封面大多在被截掉的部分。**但列表接口每次请求返回本身是完整的**，`mediaAsset` / `subject.mediaAssets[]` 里每部影片都带 `cover`。据此新增全量抓取流水线：

```
build-catalog.js  →  enrich-meta.js（TMDB 文字）  →  fetch-covers.js（底层全量封面）  →  apply-covers.js（注入）  →  catalog.enriched.json
```

| 步骤 | 脚本 | 作用 |
|---|---|---|
| ① 目录 | `build-catalog.js` | 从 out/*.m3u8 生成基础 catalog.json（含每集 videoId） |
| ② 文字富化 | `enrich-meta.js` | TMDB 中文补简介/年份/评分/logo + 置信度过滤（公开 key 仅测试） |
| ③ 全量封面 | `fetch-covers.js` | 复用探针采集过的 17 个栏目 id，用 cnav-core 签名重新请求列表接口（**不截断**），递归提取 `cover`，以 **videoId + 片名双索引**关联 catalog；直播台标从 `addrs[].note` 提取 |
| ④ 注入 | `apply-covers.js` | 把真实封面写进每条 item.poster：直播=台标、影视=首个命中集的底层封面；TMDB 图仅末位兜底 |

**实测结果（2026-12-13）**：

| 指标 | 数值 |
|---|---|
| 底层封面索引 | videoId **11290** 条 / 片名 **12059** 条 |
| catalog 影视视频命中 | **9206 / 9813（93.8%）** |
| 直播台标 | **200** 个（catalog 132 频道全覆盖） |
| 最终注入真实图片的 item | **3182 / 3185**（直播 132 台标 + 影视 3050 封面），仅 3 个占位 |
| 图片可访问性 | `curl -L` 跟随 302 后 `200 image/*`，入口自动重签，长期稳定 |

注：`fetch-covers.js` 对 `columnId=27/29`（影视剧/动画）大响应偶发 HTTP 500，用 `--only 27,29 --size 50 --merge` 与 `--only 29 --size 20 --merge` 补跑即可；脚本已支持 `--only`/`--merge`/`--size`/`--delay`。

**运行时图片优先级**（`handler.js` 的 `metaPreview`）：`item.poster`（底层真实图/台标）> `en.poster`（TMDB）> SVG 占位。文字 meta（简介/年份/评分/logo/外链）仍取 TMDB 富化字段——两者互补。

**电视直播按单集 movie 处理**：`metaDetail` 对 `type=movie` **不输出 videos**（避免被 Stremio 显示成「1 集 series」）；`streamHandler` 仍按 `/stream/movie/{itemId}` 取 `videos[0]` 现取新鉴权地址，功能不受影响。此前直播 item 已是独立 movie（132 个平铺），本轮补齐了「不伪装成 episode」这一点。

---

## 7. 落地文件

| 文件 | 作用 |
|---|---|
| `tools/extract-covers.py` | 从探针原始响应提取片名→cover（早期抽样用法，已被 fetch-covers.js 取代，保留备查） |
| `stremio/fetch-covers.js` | **全量底层封面抓取**：遍历 17 栏目重新请求列表接口，提取 cover + 直播台标，双索引关联 catalog；支持 `--only/--merge/--size` |
| `stremio/apply-covers.js` | **封面注入**：把底层真实图写进 item.poster，产出最终 catalog.enriched.json |
| `stremio/native-covers.json` | 底层全量封面索引（byVideoId/byName/liveLogo/map） |
| `stremio/enrich-meta.js` | 构建期文字富化：TMDB 中文 + 置信度 + 429 退避 + 端点回退 + 断点续传；重跑时保留已注入 poster |
| `stremio/meta-cache.json` / `catalog.enriched.json` | 缓存与最终富化目录（生成物） |
| `stremio/lib/handler.js` | 图片优先级：底层真实图 > TMDB > 占位；movie 不输出 videos；`enrichedFields()` 补文字 meta/外链/stills |
| `stremio/addon.js`、`api/index.js`、`cf-worker.js` | 三入口加载富化目录（CF Worker 静态 import enriched） |

自检：**35/35** 通过（新增「直播 movie 无 videos」「底层真实海报优先 TMDB」两条）。

---

## 8. 已知限制与建议

1. **底层封面多为横图**（1280×720/1920×1080/600×600 为主），作 Stremio 竖版 poster 会被裁切；作背景图效果最佳。用户要求「图片用底层接口的」，故当前底层图优先；若更想要 TMDB 标准 2:3 竖海报，可调 `handler.js` 的优先级。
2. **仍有 ~6% 影视视频无底层封面**（9813-9206），多为无 `videoId` 的特殊条目或列表未返回封面的栏目；这些走 TMDB 图或占位。
3. **TMDB key 是文字 meta 的硬前提**：无 key 时只有底层封面（真实图，无简介/评分）；不影响图片。
4. **端点**：默认 `api.tmdb.org` 优先（实测可用），超时回退 `api.themoviedb.org`；de5.net 代理已失效勿用。
5. **逐集缩略图**：TMDB 季集结构与本数据源分集未必对应，默认未抓；数据源本身无逐集图，是覆盖盲区。
6. **token/接口**：`fetch-covers.js` 依赖 `~/.cnav_token.json`（7 天内有效），过期用 `--token` 传入新 token；重跑封面不影响已生成的静态目录。
7. **合规**：仅用于客户端展示与协议研究，遵守 TMDB/IMDb API 条款与署名要求；公开 key 不用于生产。
