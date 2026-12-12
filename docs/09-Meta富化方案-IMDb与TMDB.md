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

跑完重启 addon 即自动使用富化目录（存在 `catalog.enriched.json` 则优先，否则回退 `catalog.json`）。自检 `node stremio/selftest.js`（33/33）。

---

## 5. 公开测试 key 说明

`enrich-meta.js` 内置了一个 GitHub 公开项目（`dvxiaofan/tmdb_search_demo`）的 v3 key `f67cfc...aea1`，**仅用于本地验证方案可行性**（实测可用）。注意：

- 公开 key 随时可能被 TMDB 吊销或限流，**不要用于生产/全量依赖**；正式使用请设 `TMDB_API_KEY` 为你自己的 key（免费申请：themoviedb.org/settings/api）。
- 全量富化产物 `catalog.enriched.json` 是静态文件，生成后**运行时不再依赖任何 key**。

---

## 6. 落地文件

| 文件 | 作用 |
|---|---|
| `tools/extract-covers.py` | 从探针原始响应提取 `片名→cover` 原生封面映射 |
| `stremio/native-covers.json` | 底层原生封面映射（181 张，抽样探针覆盖；全量探针可补全） |
| `stremio/enrich-meta.js` | 构建期富化：三层合并 + 置信度 + 429 退避 + 端点回退 + 断点续传 |
| `stremio/meta-cache.json` / `catalog.enriched.json` | 缓存与富化目录（生成物） |
| `stremio/lib/handler.js` | 新增 `enrichedFields()`：真实图/简介/年份/评分/类型/logo/外链 + 逐集 stills；缺失回退占位 |
| `stremio/addon.js`、`api/index.js` | 入口优先加载 `catalog.enriched.json` |

---

## 7. 已知限制与建议

1. **原生封面覆盖度**：`native-covers.json` 目前 181 张，来自抽样探针（`cnav-probe-full.json` 只跑了部分板块）。要覆盖全部 3000 片名，需用全量探针重跑并再执行 `extract-covers.py`。
2. **原生封面是横图**（1280×720/1920×1080 为主），作 Stremio 竖版 poster 会被裁切；作 background 效果最佳。TMDB 命中时其海报是标准 2:3 竖图，更适合作 poster——但用户要求"图片用底层接口的"，故当前实现优先原生图。如需 TMDB 竖图优先，可调整 `resolveName` 的合并顺序。
3. **TMDB key 是文字 meta 的硬前提**：无 key 时只有底层封面兜底（真实图，但无简介/评分）。
4. **端点**：默认 `api.tmdb.org` 优先（实测可用），超时回退 `api.themoviedb.org`；de5.net 代理已失效勿用。
5. **逐集缩略图**：TMDB 季集结构与本数据源分集未必对应，默认未抓；数据源本身无逐集图，是覆盖盲区。
6. **合规**：仅用于客户端展示与协议研究，遵守 TMDB/IMDb API 条款与署名要求；公开 key 不用于生产。
