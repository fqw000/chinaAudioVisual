# 09 · Meta 富化方案：IMDb + TMDB（构建期预生成）

> 目标：把 Stremio addon 的 meta 从「SVG 占位图 + 模板描述」升级为真实海报、中文简介、年份、评分、logo、逐集缩略图。
> 结论先行：**可行，但必须走「构建期预生成 + 置信度过滤」，且 TMDB API key 是硬前提**。没有 key 时，对以中文栏目片为主的本数据源，IMDb 降级路径产出接近于零。

---

## 1. 提议方案与实测评估

提议链路：`片名 → IMDb suggestion 拿 imdbId → TMDB 把 imdbId 转 tmdbId → TMDB 中文接口取完整 meta（logo/剧集缩略图）`。

对三个接口和本数据源真实片名做了实测：

| 环节 | 实测结果 |
|---|---|
| IMDb suggestion（`v3.sg.media-imdb.com`） | ✅ 可用；中文片名能查，返回 `id/l/y/qid/rank/i.imageUrl` |
| 纯中文片名匹配正确率 | ⚠️ 约 10~15%，**错误匹配多于正确匹配** |
| `api.themoviedb.org` | ❌ 当前网络超时（15s 无响应） |
| `api.tmdb.org` | ✅ 可用（约 1.4s），官方别名，同样强制要 API key |
| `tmdb-proxy.demojameson.de5.net` | ❌ 已失效：HTTP 402 `DEPLOYMENT_DISABLED` |
| catalog 是否带年份 | ❌ `id/type/catalog/genre/name/description/videos`，无年份字段可交叉校验 |

**致命问题：错误匹配污染 meta**。IMDb suggestion 按罗马化/别名匹配，中文短名极易撞车：

- “遇见卡塔尔” → 《驴子巴勒达扎》(1966)
- “手作新世代” → 《吸血鬼日记》(2009)
- “人参” → 《夏目友人帐》(2008)
- “我和我的村庄” → 《无能为力》(2024 美剧)

只有“女篮5号”“黑猫警长”“大头儿子和小头爸爸”这类有罗马化标题的国产片能对上——即提议中的例子是特例。而本数据源 3132 个片名中大量是短视频/专题栏目（“全身肌肉训练”“《渝快运动》微课堂”“20260720（视）王羲之…”），IMDb/TMDB 根本没有条目。

---

## 2. 改进方案（已实现）

核心三点，相对提议方案的关键差异：

### 2.1 数据源顺序：TMDB 中文直搜为主，跳过 IMDb 中转

```
片名 --(/search/multi?language=zh-CN)--> TMDB 中文条目
        ├─ 一步拿到：中文 title / 年份 / 类型 / 海报 / tmdbId / imdb_id
        └─ 详情 append_to_response=images → 中文简介 / logos
```

理由：
1. TMDB 详情本身返回 `imdb_id`，**无需先用 IMDb 拿 id 再转**；中文名直接搜 TMDB 一步到位，少一次中转且更准。
2. IMDb suggestion 对中文片名命中率低且错配严重，把它放在链路前端会系统性污染数据。
3. IMDb 仅作**无 key 时的降级源**，且默认被置信度阈值过滤。

### 2.2 置信度过滤：宁缺毋滥

`enrich-meta.js` 对每个候选打分，低于阈值（`--min-confidence`，默认 0.6）一律不写入：

- TMDB：中文标题精确匹配 = 0.97；包含匹配 = 0.8；原名匹配 = 0.7；其余拒绝。
- IMDb：纯中文名无法与英文标题可靠校验，统一压到 0.2~0.5，**默认全部被挡掉**。

小样本（catalog 前 25 个片名，无 key）实测：命中 **0/25**，错误匹配（西游记→Monkey King、冰城破晓→暮光之城）全部被拦截——证明过滤有效，同时印证无 key 时 IMDb 路径几乎零产出。

### 2.3 构建期预生成，运行时零网络

```
enrich-meta.js（离线，可限速/重试/断点续传）
   └─ meta-cache.json（片名级缓存）
        └─ catalog.enriched.json（每个 item 挂 enrich 字段）
             └─ 入口优先加载 → handler.js 读取 enrich 生成标准 meta 字段
```

这与此前定的原则一致：**meta 是静态数据，只需富化一次；认证（token/sign/auth_key）短时效才必须现签**。两者分开，运行时 meta 请求零外部延迟。

---

## 3. 落地文件

| 文件 | 作用 |
|---|---|
| `stremio/enrich-meta.js` | 构建期富化脚本。TMDB 主 + IMDb 降级、置信度过滤、端点回退、限速/重试/断点续传 |
| `stremio/meta-cache.json` | 片名级缓存（生成物，可删重跑） |
| `stremio/catalog.enriched.json` | 富化目录（生成物，入口优先加载；不存在则回退 `catalog.json`） |
| `stremio/lib/handler.js` | 新增 `enrichedFields()`：海报/背景/简介/年份/评分/类型/logo/IMDb·TMDB 外链 + 逐集 stills；缺失全部回退占位 |
| `stremio/addon.js`、`stremio/api/index.js` | 入口优先加载 `catalog.enriched.json` |

---

## 4. 使用方法

```bash
# 配置 TMDB API key（必须，否则只有被过滤掉的 IMDb 降级数据）
export TMDB_API_KEY=你的_key

# 全量富化（约 3000 片名，串行限速，可中断续跑）
node stremio/enrich-meta.js

# 小样本试跑
node stremio/enrich-meta.js --limit 30

# 参数
#   --min-confidence 0.3   放宽阈值（错误匹配增多，不推荐）
#   --concurrency 5        并发数
#   --delay 200            请求间隔 ms（防限流）
#   --timeout 6000         单次超时 ms
#   --tmdb-host api.themoviedb.org   覆盖默认端点顺序
#   --episode-stills       预留：抓 TMDB 逐集 stills（需另行补齐映射）
```

跑完后重启 addon 即自动使用富化目录。自检：`node stremio/selftest.js`（31/31）。

---

## 5. 已知限制与建议

1. **TMDB key 是硬前提**：免费注册 [themoviedb.org](https://www.themoviedb.org/settings/api) 即可获得。无 key 时本数据源的中文栏目片富化产出≈0，不建议强行放开阈值。
2. **端点**：默认 `api.tmdb.org` 优先（实测可用），超时回退 `api.themoviedb.org`；de5.net 代理已失效，勿用。
3. **逐集缩略图**：TMDB 季集结构与本数据源的分集未必对应，默认不抓；即使开启也需人工校对映射。数据源本身无逐集图，这是覆盖盲区。
4. **logo**：TMDB `images.logos` 多为英文/图形标，中文 logo 通常没有。
5. **重复运行**：`meta-cache.json` 已缓存的片名会跳过；想强制刷新删缓存或改 `--min-confidence`。
6. **合规**：富化数据来自公开 API，仅用于客户端展示；遵守 TMDB/IMDb 的API 使用条款与署名要求。
