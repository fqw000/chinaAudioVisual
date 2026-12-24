# cnav-probe.js · 中国视听 App 接口 & 播放链路自检

零依赖（Node 18+ 原生 `fetch`/`crypto`）。按 UI 路径巡检**直播**与**影视**两条主线：

- 每条网络请求都回显**一条完整 curl**（audit 与 brief 模式都回显，含 HLS 每一跳分片）；
- 响应按内容裁剪成表格/清单，播放地址带认证参数原样输出；
- 结尾给出**网络请求总账**：一共发了多少次、都是干什么的、2xx 与非 2xx、流量；
- `--export <dir>` 把地址导成 IPTV 规范的 m3u8 播放列表（6 个产物，见 §8.1）。

> **文档状态**：本文主体写于 2026-12-11，2026-12-17 已按**仓库最新文件**逐条复核并更新：依据 `src/cnav-probe.js`（含新增 `--export-only` / `--channel`）、`src/upgrade-live-format.js`、`src/live-channel-registry.js`、`stremio/lib/cnav-core.js`、`.github/workflows/update-playlists.yml`、`docs/01`~`15`、`out/` 现状（有效期口径以 `docs/15` 为准）。修正了 UA 结论、命令路径、认证时效与 403 分层，补齐导出能力、产物限制与定时刷新现状。**§10 的实测基线是历史快照，不代表当前状态**；当前条数以 `out/说明.txt`、README 状态表为准，频道缺失见 `docs/13`。
> 全部命令均在**项目根目录**执行。按梯度做本地测试请优先看 **docs/14-本地测试指导说明.md**（离线自检 → 单功能 → 单频道/单列表 → 分批 → 全量 → addon 端到端），本文是探针本身的机制说明。

---

## 1. 测什么（默认矩阵，可自动跟随服务端调整）

```
直播   首页 › 电视台
        ├─ 总台频道        ┐ 从 /column/getAllList?pid=0 找到「电视台(type=1)」
        ├─ 超高清频道      │ 再逐 section 展开子栏目，按 id 去重合并
        ├─ 卫视频道        │
        ├─ 地面频道        │
        └─ 教育台          ┘
       每个频道回显：名称 / 频道编码 / 封面 / 地址形态 / 完整直播 URL

影视   首页 › 光影岁月
        ├─ 流金岁月        ┐ 该栏目下 type=2 的「专题」，走 /subject/getSubjectPager 分页拉全
        ├─ 儿时记忆        │
        ├─ 英雄儿女        │
        ├─ 烽火岁月        │
        └─ 光影留声        ┘
       新视界（section=2）
        ├─ 纪录片  文化  历史  体育  影视剧  动画片
        │ 走 /column/getColumnAllPager 懒加载分页（cursor 翻到底）
       每个条目回显：影片名 / 类型（电影·电视剧·专题内剧集）/ 集数 / 时长 /
                     所属专题 / 体积，以及完整点播 URL（带 sign）
       电视剧（type=2）额外请求 /mediaasset/load 取 items[] 剧集清单：
                     集号 / 剧集标题 / 时长 / 清晰度 / id / 每集独立地址
```

板块名只是「首选匹配」。服务端改名或增删时，脚本按**父栏目类型 + 实际返回结构**重建矩阵，不会因为写死名字而漏测。

```bash
node src/cnav-probe.js                              # 默认矩阵（16 板块，全量列表）
node src/cnav-probe.js --all                        # 追加推荐/要闻/微短剧/视听矩阵/短视频/寻味/电台…
node src/cnav-probe.js --boards 纪录片,影视剧        # 指定板块
node src/cnav-probe.js --play-mode full --play-limit 0   # 逐条全量校验，出准确通过率基线
node src/cnav-probe.js --limit 6                     # 冒烟
node src/cnav-probe.js --boards 总台频道 --channel CCTV-1综合   # 只测单个直播频道（见 §2.1）
```

---

## 2. 采集深度

`--limit` 默认 **0（不限）**：一个板块翻到 `nextCursor` 走完为止，每页 18 条，硬上限 200 页。

| 参数                   | 默认       | 说明                                                                        |
| -------------------- | -------- | ------------------------------------------------------------------------- |
| `--limit <n>`        | `0`      | 每板块最多取 n 条，0 = 全部分页                                                       |
| `--max-pages <n>`    | `0`      | 每板块最多翻 n 页，0 = 不限（仍有 200 页硬顶）                                             |
| `--boards <name,…>`  | 默认矩阵  | 只跑指定**板块名**（不是频道名），子串模糊匹配；`--all` 时忽略；没匹配到会 WARN 后回退默认矩阵        |
| `--channel <n\|c>`    | —        | **只测指定直播频道**：频道名或 code，逗号分隔多个；仅直播域，须 `--limit 0`（见 §2.1）             |
| `--play-mode <m>`    | `cohort` | 点播策略：`cohort` 同类抽样 / `full` 逐个                                            |
| `--cohort <n>`       | `2`      | 每类取 n 个代表（首尾各一，均匀分布）                                                      |
| `--cohort-retry <n>` | `1`      | 代表失败时同类再追加 n 个复核                                                          |
| `--live-mode <m>`    | `full`   | 直播策略：`full` 逐条（推荐）/ `cohort` 同类                                           |
| `--live-sample <n>`  | `0`      | 直播最多校验 n 个，0 = 全部（仅调试截断用）                                                 |
| `--play-ua <name>`   | `probe`  | 拉流 UA：`probe`/`app`/`browser`/`curl`/`vlc`/`bare`；`app` 复现真实 WebView 播放结果 |
| `--play-limit <n>`   | `40`     | **仅点播 full 模式**：每板块最多校验 n 个，0 = 全部                                        |
| `--ep-sample <n>`    | `2`      | 电视剧每部抽 n 集进抽样池（首集 + 末集…），0 = 全部                                           |

**列表全量、播放同类抽样**：列表是接口能力验证，必须完整；拉流只验证「这条链路能不能放」——而链路是否可用只取决于 **CDN + 协议 + 转码档位 + 鉴权算法**，跟播的是哪一部片、哪一个频道无关。所以默认按类取代表，同类不重复请求（详见 §5.0）。

```
INFO  同类抽样：9053 个地址 → 15 类，每类测 2 个代表（实发 26 个播放校验，其余 9027 个按同类继承结论）
INFO  同类复核：直播 · 地面频道 · geHuaLive ·「黄山新闻综合」代表失败，追加 1 个确认是否整类不可用
```

要逐条数字就 `--play-mode full --play-limit 0 --ep-sample 0`。

### 2.1 最小集：精确测单个直播频道（`--channel`）

`--limit 1` 能把采集压到「1 板块 × 1 频道」，但取的是**接口分页顺序的第一条**，不能指定是哪一个——实测 `--boards 总台频道 --limit 1` 恰好拿到 `CCTV-1综合`，属于巧合。`--boards` 只认**板块名**，传频道名会 `WARN 按名称没匹配到板块（CCTV-1综合），按默认矩阵执行`，反而跑 11 个板块。

`--channel` 补上精确指定：接受**频道名**或 **code**（`/storage/geHuaLive?code=` 的号码），逗号分隔可多个；仅作用于直播域，VOD 不受影响。匹配规则是**精确优先、子串回退**：名称全等 / 归一全等（去空格、连字符、`综合·高清·4K`）/ code 相等先试，都没有才退到子串匹配——防止 `CCTV-1` 误带出 `CCTV-10/13/17`。

| 写法 | 实测结果 |
| -- | -- |
| `--channel CCTV-1综合` | `精确命中 1/7 个频道：CCTV-1综合(code=27748)` |
| `--channel 27748` | 同上，按 code 命中 |
| `--channel cctv1` | 归一后精确命中，1 个 |
| `--channel CCTV` | 无精确命中 → 子串回退，6 个 |
| `--channel CCTV-1综合,CCTV-13新闻` | 2 个 |
| `--channel 不存在频道` | `WARN …没匹配到频道，跳过播放校验`，0 个 |

> **必须用默认 `--limit 0`**：过滤发生在「采集完成后」，若 `--limit 1` 先把列表截断，目标频道可能压根不在采样里（实测 `--limit 1 --channel CCTV-13新闻` 得到 0 个频道）。日志开头会打 `指定频道 …（仅直播域 · --limit N，注意可能截断目标频道）`。用 `--boards 总台频道` 缩小板块可少发列表请求，`--live-sample 1` 可再压播放校验条数。

```bash
# 单频道完整链路：采集 → geHuaLive 现取 302 → 拉流校验 → 导出单条 IPTV 规范 m3u8
node src/cnav-probe.js --boards 总台频道 --channel CCTV-1综合 \
  --export-only live --export /tmp/cnav-one -d --curl-out /tmp/one.sh

# 按 code 测（code 见日志「频道列表」的「编码」列 / out/live-channels.json）
node src/cnav-probe.js --boards 总台频道 --channel 27748 --export-only live --export /tmp/cnav-one

# 不跑矩阵，只做单 code 的三跳现取诊断（出口 IP → 现取 → CDN UA）
node stremio/diagnose-live.js 27748
```

日志会打 `--channel 精确命中 1/7 个频道：CCTV-1综合(code=27748)`。194 频道注册表（含名称 / code / 台标 / 所属板块）用 `node src/live-channel-registry.js` 查；45 个 `geHuaLive` 频道才有 code，其余 149 个是直链频道。

---

## 3. 请求回显：一条请求 = 一条 curl

**硬约束**：脚本里只有一个网络出口 `netFetch()`，任何请求（接口 / token / 栏目树 / 分页 / 剧集清单 / m3u8 / 分片 / mp4 / 地址变体探测）都必须过它。它做三件事：回显 curl、计时计字节、登记台账。代码里再没有第二处 `fetch()`（`grep "await fetch(" cnav-probe.js` 只有 1 处）。

审计模式（默认）一个请求一个块：

```
21:28:44.243 ┏━ REQ   #012  影视列表 · 新视界 › 动画片  第 1 页  POST /column/getColumnAllPager  [col29]
              ┃ URL    https://api.chinaaudiovisual.cn/column/getColumnAllPager
              ┃ Auth   token=SCpdloFDgoUUcKcUKu0HQbE/HUROJVdYzgh9O8veUdE=    （44 字符 · 参与签名）
              ┃ Head   Content-Type: application/x-www-form-urlencoded; charset=utf-8
              ┃        Accept: */*
              ┃        User-Agent: cnav-probe/2.0 (+node)
              ┃        headers: 1.1.3
              ┃        sign: rPxIqvOEyyEnoUi3jFV3j67zORuKgSC0fnNjWDkFPzYD9UxVyb5Wkj+reJK9kpkj…
              ┃ Body   columnId=29&cursor=0&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVd…
              ┃        82B · 4 个参数（key 升序）：columnId, cursor, size, token
              ┃ Curl   curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: …' -H 'sign: rPxIqvOE…' --data-raw 'columnId=29&cursor=0&size=18&token=SCpd…'
              ┃ Resp   200 OK · 435ms（首字节 395ms / 传输 40ms）· 356.4K · application/json
              ┃ Biz    code=0 · success=true · msg="" · count=6 · nextCursor=9004900.17… · hasnext=true
              ┃ Data   影片 24 条 · 电影 6 · 电视剧 0 · 专题内剧集 18 · 专题 6 个 · 有地址 24 个
              ┃ List   影视列表（新视界 › 动画片） · 共 24 条
              ┃   #  影片名称                类型    集数     时长  所属专题      体积
              ┃ ───  ──────────────────────  ──────  ────  ───────  ────────────  ─────────
              ┃   1  苋草救日                电影       1     5:17  20260707（视）…  238.84M
              ┃ Addr   影片播放地址（完整 URL + 认证参数） · 24 个（完整 URL 可直接复核）
              ┃  1  vod      苋草救日          https://vod.chinaaudiovisual.cn/d0789408…-hd.mp4?sign=VeJjd6CX…
              ┗━ ✔ 200 · 435ms · 356.4K · code:0
```

brief 模式（`--brief`）每请求压成一行 + 一行 CURL，**curl 不会因为精简而消失**：

```
22:30:12.133 CURL  curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getAllList' -H 'Content-Type: …' -H 'sign: ScOUjp29…' --data-raw 'pid=0&section=1&token=SCpd…'
22:30:12.347 REQ   [tree] POST /column/getAllList            200   213ms    5.2K code:0  6 个栏目：推荐 / 要闻 / 电视台 / 电台 / 光影岁月 …
```

字段含义：

| 字段             | 内容                                                                |
| -------------- | ----------------------------------------------------------------- |
| `URL`          | 完整接口地址（不折行、不截断）                                                   |
| `Auth`         | 完整 token + 字符数 + 是否参与签名                                           |
| `Head`         | 全量请求头逐条一行，`sign` 原文（88/176 字符不折叠）                                 |
| `Body`         | 完整 form 体 + 字节数 + 参数个数与 key 顺序                                    |
| `Curl`         | **等价 curl 单行**，复制即可在命令行复跑（GET 带 `-L`，跟随 302 到 CDN）                |
| `Resp`         | 状态 + 总耗时（首字节/传输拆分）+ 字节数 + content-type                            |
| `Biz`          | 业务码 / success / msg + `count`·`totalCount`·`nextCursor`·`hasnext` |
| `Data`         | 按内容裁剪的一句话结论                                                       |
| `List`         | 面向内容的表格（见 §4）                                                     |
| `Addr`         | 完整播放地址 + 清晰度/码率/源片信息 + `sign=` 是否已附加                              |
| `Fail` / `Why` | 失败归因（HTTP 层 / 业务层分开）+ 判读                                          |

`-d` 额外给：sign 明文、响应头全量、响应体原文、拉流请求头、重试历史。

---

## 4. 响应视图：按内容决定回显什么

不做「字段全倒」，而是按板块类型选视图：

| 视图     | 用于                     | 列                       |
| ------ | ---------------------- | ----------------------- |
| `栏目列表` | `/column/getAllList`   | # id 栏目 type 形态 子项 条目数  |
| `频道列表` | 直播板块                   | # id 频道名称 编码 地址形态 封面图   |
| `影视列表` | 影视板块                   | # 影片名称 类型 集数 时长 所属专题 体积 |
| `剧集清单` | 电视剧 `/mediaasset/load` | 集 剧集标题 时长 清晰 id         |
| `播放地址` | 全部                     | 编号 kind 名称 完整 URL + 备注行 |

类型判定：

- `type=1` → **电影**（单集，顶层就有 `aliVodInfo.playInfos`）
- `type=2` → **电视剧**（多集，顶层无点播地址，必须 `/mediaasset/load?id=` 取 `items[]`）
- 条目来自专题（`subject.mediaAssets`）且标题形如 `第N集` → **剧集**，归到「所属专题」

影视列表一行对应一个可播单元，`Addr` 段每个单元给**最高码率一档**的完整地址；电影的 `Addr` 备注行附 `videoId` / 源片 `fileName` / `creationTime` / 分辨率 / `fps` / 体积。

> **两个已知边界（后续另行补齐，别误以为底层只有一档 / 没有封面）**：
> - 底层 `aliVodInfo.playInfos[]` 本来就返回 **LD/SD/HD 多档**（各档 hash 不同、无法从文件名推导）。探针展示与 `Addr` 只取最优一档；全档采集用 `stremio/collect-qualities.js`，注入用 `apply-qualities.js`，最终在 Stremio `stream` 里全档返回且高清在前。直播单码率，无 `#EXT-X-STREAM-INF`。见 `docs/11`。
> - `--json` 里 `records[].respBody` 被截断到 **4000 字符**（token 记录 2000），这是早期「离线还原封面/多清晰度覆盖率低」的根因。展示与 `--export` 用的内存原文不受影响；要做全量离线还原，用 `stremio/fetch-covers.js`（封面/台标）与 `stremio/collect-qualities.js`（多清晰度）重放完整响应。

---

## 5. 播放校验

### 5.0 为什么不是每个播放地址都发请求

拉流只回答一个问题：**这条链路现在能不能放**。而链路能否可用，只取决于四件事——CDN 是谁、什么协议、什么转码档位、什么鉴权算法。跟播的是哪部片、哪个频道没有关系。

所以默认按「同类」取代表，不再逐个重复请求：

| 域  | 候选地址   | 真正不同的东西                         | 策略                            |
| -- | ------ | ------------------------------- | ----------------------------- |
| 点播 | 9053 个 | 15 类（域名 + 清晰度档，`-ld.mp4` 同一份产物） | 每类 2 个代表（首尾），其余按同类继承          |
| 直播 | 204 个  | 204 路（各自的 m3u8、auth_key、分片序列）   | **逐条**（没有「同类」可省，且成本仅 1~2KB/条） |

判同类的 key（`cohortKey()`）：

```
直播   板块 + 地址形态（geHuaLive / m3u8 / 直链）      —— 同板块同网关，转码模板与密钥是同一套
点播   域名 + 清晰度档（蓝光 / 超清 / HD / SD）        —— 同域同档就是同一份转码产物
镜像   域名（storage 的签名规则全局一致）
```

**为什么不把直播也归成一类**：地面频道 150 个频道横跨几十个区县自建网关（`hls.ningxiahuangheyun.com`、`bzrmtv`、`danghongyun`…），只抽 2 个代表会把「实际 50% 可播」报成 33%。直播逐条只花 204 次请求、约 8 秒，不值得为省这点时间牺牲准确率。

**代表失败不是结论，只是线索**：某类代表挂了，脚本自动从同类剩余地址里再抽 1 个复核（`--cohort-retry`），日志里明确写：

```
INFO  同类复核：点播 · vod.chinaaudiovisual.cn · HD mp4 ·「某某影片」代表失败，追加 1 个确认是否整类不可用
```

- 复核也挂 → 判「整类不可用」（CDN / 鉴权 / 档位问题），影响面是该类全部地址；
- 复核通过 → 判「个案失效」（单片下线 / 单文件缺失），只在失败明细里记这一条。

需要逐条数字（例如出季度基线报告）时切全量：

```bash
node src/cnav-probe.js --play-mode full --play-limit 0 --ep-sample 0
```

```
22:30:00.063 ┏━ PLAY  live   #001  总台频道 / CCTV-1综合                          geHuaLive
              ┃ URL    https://api.chinaaudiovisual.cn/storage/geHuaLive?code=27748
              ┃ Auth   无认证参数（公开地址或已内嵌路径） · 另需请求头 sign
              ┃ S1     m3u8    200   713ms    1.1K application/vnd.apple.mpegurl · #EXTM3U · 10 片 · 首片带 ipcdn, 前缀
              ┃          Curl curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=27748' -H 'sign: 45srPV9G…'
              ┃ S2     分片    206   112ms    2.0K video/mp2t · bytes 0-2047/1815328 · mpeg-ts
              ┃          URL  http://audiovisual.vsd.gehua.net.cn/live/ipcdn,CCTV1SD_1200K/299/499/889.ts?auth_key=1797001200-0-0-8f3b…
              ┃          Auth auth_key 到期 23:00:00（剩 30m）
              ┃          Curl curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,CCTV1SD_1200K/299/499/889.ts?auth_key=…' -H 'Range: bytes=0-2047'
              ┗━ ✔ 可播 · 2 步 · 3.1K · 826ms · 累计 1/1
```

每一跳都回显：`状态 · 耗时 · 字节 · content-type · content-range · 魔数`，再给 `URL`、`Auth`（认证到期时间）、`Curl`。判定可播要同时满足 **200/206 + 魔数命中**（`0x47`→TS、`ftyp/styp`→MP4/fMP4、`ID3`→MP3）。


### 5.1 直播 403 的根因（已定位并修复）

`geHuaLive` 返回的 m3u8 里，**分片路径本身带逗号**：

```
#EXTINF:6,
ipcdn,CCTV1SD_1200K/299/499/857.ts?auth_key=1797001010-0-0-d6983986…
```

早期版本用 `/^[^,]+,/`「剥标签」，把 `ipcdn,` 当成标签剥掉，请求变成  
`/live/CCTV1SD_1200K/299/499/857.ts` → CDN 一律 **403**。

抓包对照（同一路流、前后 1 分钟）：

| 写法                                                    | 结果                         |
| ----------------------------------------------------- | -------------------------- |
| `/live/ipcdn,CCTV1SD_1200K/299/499/857.ts?auth_key=…` | **200 / 206**，`video/mp2t` |
| `/live/CCTV1SD_1200K/299/499/857.ts?auth_key=…`（旧逻辑）  | 403，238B HTML 错误页          |

现在的处理：

1. `resolveHlsUri()` **只剥「逗号 + http(s)://」形态的前缀**，`ipcdn,` 原样保留；
2. 分片认证只靠 URL 里的 `auth_key`，**不再额外拼 `sign`**，也不发 `sign` 请求头（CDN 不认）；
3. 仍 403/404 时做**对照实验**：自动试一次路径变体（补/去 `ipcdn,`），把「猜测」变成「证据」，并登记为 `⑨ 地址变体探测`。


### 5.2 其它已修正的坑

| 现象                                                   | 处理                                                          |
| ---------------------------------------------------- | ----------------------------------------------------------- |
| 浏览器 / WebView 播 gehua 直播 403，`curl` 同一条 URL 却 200 | **Tengine UA ACL 子串黑名单**（大小写不敏感）：UA 含 `mozilla` / `chrome` / `lavf` / `go-http-client` / `tivimate` 任一子串即拒，子串在中间也拒；错误页写明 `denied by UA ACL = blacklist`。与 Referer、auth_key 无关。用 `--play-ua app` 复现，403 时自动做双 UA 对照 |
| 江苏/江西卫视 `…geHuaLive?code=27744?txSecret=…` 请求 500    | 服务端地址含两个 `?`；`normalizeUrl()` 把第 2 个起的 `?` 改成 `&`，块内 `Fix` 行说明  |
| 四川卫视 4K 分片 `video/iso.segment` 被判「不是媒体」            | `sniff()` 增加 `styp/moof/sidx/moov` → 识别为 fMP4 分片            |
| `getVisitor` 被 apiCall 自动带上 `token=` 参数               | 增加 `noToken`，签发接口严格空 body；日志里的 Body 与实际一致                   |
| `rtmp://` 无法用 fetch 探测                              | 标 `– 跳过`，不计入通过率分母                                           |
| CDN 忽略 `Range` 返回整段                                  | 本地硬截断 64KB，避免几百 MB 流量                                       |

### 5.3 403 还可能是 UA 黑名单（不是 auth_key、不是 Referer）

用户实测：同一条 gehua URL，`curl` 拉得到，浏览器 / WebView 播放器 403。对 CCTV-1 做 UA 控制变量：

```
无 UA / curl / cnav-probe / VLC   →  m3u8 200，分片 206 video/mp2t
Mozilla/5.0  /  Chrome/           →  403，311B HTML
App WebView 完整 UA               →  403
只带 Referer（不带浏览器 UA）        →  200
```

错误页原文：`denied by UA ACL = blacklist` · `Powered by Tengine`。

> **结论已修正（2026-12-11 之后）**：早期记为「UA 以 `Mozilla/5.0` 或 `Chrome/` 开头才拒」，实测 28 个 UA 后确认是**子串黑名单、大小写不敏感**——`mozilla` / `chrome` / `lavf` / `go-http-client` / `tivimate` 任一子串出现在 UA 任意位置都会 403，其余放行。实测 21 个可用（aliplayer 任意变体、VLC、mpv、PotPlayer、curl、wget、不含 Lavf 的 ffmpeg、nPlayer、IJKPlayer、okhttp、java、python-requests、Dalvik、空 UA…），7 个被拒（浏览器/WebView、`Lavf/`、Go-http-client、TiviMate、ExoPlayer）。用户已在 aptv 配置 UA 后成功播放，推荐值 `VLC/3.0.20 LibVLC/3.0.20` 或抓包原值 `aliplayer(appv=1.1.3(1)&av=7.2.0&os=iOS&ov=16.2&dm=iPhone15,3)`。限制在 CDN 服务端，不在 APK；详见 `docs/05`、`docs/10`。

因此 **脚本报「可播」不等于 App 能播**：默认 `--play-ua probe` 走白名单 UA。要看真实客户端结果：

```bash
node src/cnav-probe.js --boards 总台频道 --limit 3 --play-ua app
```

脚本遇到 403 时会自动对每个 host 做一次 probe/app 双 UA 对照，日志里打 `UA对 probe=200 app=403(UA ACL)`，并提示是否属于 UA 黑名单；并新增 `Ref对` 去 Referer 对照（见 §5.4 ⑤）。4K 三家（btime / netapitest / gdtv）的 403 是空响应体、换 UA 也 403，真正根因是**漏带官方防盗链 `Referer`**（2026-12-24 定位，见 `docs/20`），不是 UA 黑名单。

### 5.4 403 的五层根因（补充 · 别一律当「地址过期」）

后续在 Stremio addon、定时刷新链路与官方客户端抓包里又定位出几层，判 403 时按顺序排除：

| 层 | 现象 | 根因 | 处置 |
| -- | -- | -- | -- |
| ① API/WAF | `/storage/geHuaLive` 403，但**同域** `getVisitor` 200 | API/WAF 按「路径 + 出口 IP」策略拦截；云机房（腾讯云/阿里云）与海外 IP 常被拒 | 换大陆家宽/移动原生 IP 跑 `--export`；与播放器 UA 无关 |
| ② 鉴权时效 | CDN m3u8 403，错误页无 `UA ACL` 字样 | gehua `auth_key`(B 型) 约 +2h / 腾讯云 `txTime` 签发 +1h / 点播 B.9 现签 `auth_key`(A 型) **TTL 4h** | 重跑 `--export`（点播会自动重新现取）；或用 addon 现签现取；分类实测见 `docs/15`、`docs/18 §2` |
| ③ CDN UA | 403 错误页含 `denied by UA ACL = blacklist` | 见 §5.3 子串黑名单 | 换 `--play-ua vlc` / 播放器配 UA / 读 `#EXTVLCOPT:http-user-agent` |
| ④ 点播 CDN 鉴权（12-24 新增） | 点播 403，响应头 `x-tengine-error: denied by req auth: no url arg auth_key`；格式合法但签名错则是 `invalid md5hash` | `vod.chinaaudiovisual.cn` 启用阿里云 CDN/OSS `auth_key` URL 鉴权；本地 `?sign=` 现签不被认可，A 型 md5 依赖 CDN 私钥无法本地伪造 | **修复已内建：`--export` 默认按 `videoId` 经 `/storage/video/<vid>.mp4` 现取 302 换服务端现签 `auth_key`（TTL 4h），直接产出全量可播列表**；不依赖 CDN 私钥。`--no-refresh-vod` 才回退到只过滤裸地址；判定用 `tools/diagnose-vod-auth.py`，独立工具 `tools/refresh-vod-auth.py`；见 `docs/16` / `docs/18` |
| ⑤ 官方防盗链 Referer（12-24 定位，4K/地方台 403 主因） | 直播 m3u8 403 / 0B，`server: MC_VCLOUD_LIVE` 等，`txTime` 未过期、换 UA 无效 | 4K/地方台 CDN 的 m3u8 与 ts 分片只认 `Referer: https://api.chinaaudiovisual.cn/`；缺它必 403，与 UA / 出口 IP / 时效无关 | **修复已内建：`hdrFor()` 默认注入官方 Referer（带 `Ref对` 去 Referer 对照，按 host 记忆例外），`live.m3u8` 每条频道附 `#EXTVLCOPT:http-referrer`，addon `proxyHeaders` 同步注入**；实测东方 4K 403→200、重灾板块 403 归零；见 `docs/20` |

一键诊断（零外部依赖）：

```bash
node stremio/diagnose-live.js 92430      # 默认 code=92430（天津卫视），可换任意频道 code
node src/live-channel-registry.js        # 194 频道注册表 + 缺失清单（含 45 个 geHuaLive 频道）
python3 tools/diagnose-vod-auth.py --playlist out/vod.m3u8 --sample 5   # 第 ④ 层：点播 auth_key 判定
# 修复（已内建进 --export）：重跑导出即自动现取；冒烟加 --refresh-limit 20，关闭用 --no-refresh-vod
node src/cnav-probe.js --all --no-play --export-only vod --export /tmp/vod --refresh-limit 20
python3 tools/refresh-vod-auth.py --url '<裸 vod 地址>'                   # 独立工具：单条现取调试
python3 tools/analyze-har-auth.py <file.har> --urls                      # 离线复核 App 抓包里的签名下发
```

`stremio/lib/cnav-core.js` 的 `liveStreamUrl()` 失败时返回结构化 `{status, from, reason, hint}`，明确区分 `API/WAF 拒绝(403)` 与 `CDN UA 黑名单(403)`，不再笼统报「地址可能过期」。详见 `docs/10`、`docs/13`、`docs/14`。

---

## 6. 请求总账（结尾必看）

```
  网络请求总计        776 次   2xx 632 / 非2xx 144   成功率 81.4%   流量 79.84M
  curl 回显           776 条（每次请求一条，含 HLS 分片；--curl-out 可导出为脚本）

  按用途分账（这些请求都是干什么的）
  用途            接口                                                   次数 2xx 非2xx    流量     p50
  ─────────────────────────────────────────────────────────────────────────────────────────────────────
  ① token 签发   POST /web/user/getVisitor                                 1    1    -     57B    51ms
  ② token 校验   POST /version/getNewsVersion                              1    1    -     48B   182ms
  ③ 栏目树       POST /column/getAllList                                   8    8    -   40.2K    68ms
  ④ 列表分页     POST /column/getColumnAllPager · /subject/getSubjec…   196  193    3  67.39M   753ms
  ⑤ 专题发现     POST /column/getColumnAllPager（光影岁月）                1    1    -  571.2K   1.01s
  ⑥ 剧集清单     POST /mediaasset/load                                   131  131    -   9.76M   152ms
  ⑦ 播放 · HLS   GET m3u8 / 分片                                         391  274  117   2.06M   102ms
  ⑧ 播放 · 直连  GET mp4 / 镜像                                           27   23    4   23.2K    88ms
  ⑨ 地址变体探测 GET 分片路径改写实验                                     20    0   20    7.1K    37ms

  细分（按标签聚合，前 12）
  直播 HLS 第 1 跳                                                       113 次
  直播 HLS 第 2 跳                                                        68 次
  影视列表 · 新视界 › 纪录片                                             74 次
  …
```

口径：

- **网络请求总计** = 真实 `fetch` 次数。接口重试、302 跳转、HLS 的 m3u8/分片/变体探测**各算 1 次**；跳过的 rtmp 不算（没发请求）。
- **2xx / 非2xx** 是 HTTP 层统计；`① token 签发 2xx 1` 但业务 `success:false`（限流）属正常组合，业务成败看下一行的「接口请求」与「自检结论」。
- **接口请求** = 业务接口调用次数，重试各计一次，不含拉流与认证。两者之差 = 认证 + 拉流。
- **⑦ 播放 · HLS** 391 次 ≠ 391 个播放地址：一个直播地址要 2~3 跳（geHuaLive → m3u8 → 分片），点播 mp4 是 1 次。2026-12 基线：204 个直播地址 + 26 个点播代表 = 230 个地址，展开成 418 次 HTTP 请求（⑦+⑧）；⑨ 是失败后的路径变体 / UA 对照诊断请求，不计入播放通过率。

---

## 7. 认证

```
┏━ AUTH  #001  ① 现有 token 有效性  POST /version/getNewsVersion   ✔
┏━ AUTH  #002  ② 签发兜底能力        POST /web/user/getVisitor     ✘ success:false 错误
```

- 复用缓存 token 时**仍然探 `getVisitor`**：缓存只能证明旧号能用，不能证明现在还能建号（这正是「重装后弹登录」的成因）。
- token 缓存在 `~/.cnav_token.json`（7 天，0600）。
- 优先级：`--token` → `--token-from-har` → 缓存 → `getVisitor` 现签。

```bash
node src/cnav-probe.js --verify-only                 # 只看认证链路（① token 有效性 + ② 签发兜底能力）
node src/cnav-probe.js --verify-only --no-probe       # 只测 ①，省一次建号配额
node src/cnav-probe.js --token "<值>"                 # 直接指定
node src/cnav-probe.js --token-from-har x.har.zip       # 从抓包取
node src/cnav-probe.js --no-cache --no-probe --verify-only   # 强制现签（忽略 7 天缓存）
```

**认证时效分层**（决定「什么必须现签、什么可以缓存」，见 `docs/06`）：

| 凭证 | 时效 | 处理 |
| -- | -- | -- |
| token | 长期；缓存 7 天（`~/.cnav_token.json`，0600） | 运行期复用，不签号（`getVisitor` 按出口 IP 限流） |
| API `sign` 头 | 每请求现签；**30 分钟时间窗**（`time` 早于 now-1800s 返回 `code:405 请求验证时间过期`，未来不限；不绑设备/IP，窗内可重放） | 纯 AES 计算，零网络 |
| `signFile`（`/storage/*`） | 明文 `{time,file}`；实测无时间窗（-1h 旧 sign 仍能 302 现签） | 纯 AES 计算，零网络 |
| gehua `auth_key` | 首字段 =**请求时刻 +1800s**（2026-12-17 复测），量级 ≈ +2h；每次现取新签 | 别把首字段当到期时刻（遇 403 为准）；详见 `docs/15 §3.3` |
| 腾讯云 `txTime` | 十六进制**到期时刻**，实测 = 签发 +1h | 勿套 +2h；每次 API 响应现签 |
| VOD `sign` | ⚠️ **12-17 实测不校验 `time`、3 天后仍 206，但 12-24 已被服务端变更推翻**：点播 CDN 现强制 `auth_key`，无 `auth_key` 的 `?sign=` 一律 403 | 不要再按「sign 时效」排查；先读 `x-tengine-error`，见 `docs/16` |
| 点播 B.9 现签 `auth_key`（12-24 起） | **A 型 `<到期时刻>-0-0-<md5>`**，首字段就是到期时刻，TTL **14400s = 4h**；项目本地 `sign` 现签即可换取，无需 CDN 私钥 | `--export` 默认自动现取并写入全量可播列表；高频刷新用 `--auth-refresh` 只换认证（每 <4h，workflow 每 30min），见 `docs/18`、`docs/19` |

`✘ 不可签发` 且响应是 `HTTP 200 / code:0 / success:false / data="错误"` → **按出口 IP 计数建号、触发限流**，不是 sign 错。处置：换 4G/Wi-Fi、`--token` 指定、或 `--token-from-har`。

---

## 8. 其它输出

| 参数                         | 作用                                                                                                                                                          |
| -------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `--json <file>`            | 结构化流水：`records[]` 每条含 `reqHeaders`/`reqBody`/`curl`/`respHeaders`/`respBody`/`list`/`addrs`/`steps`，另有 `net.byCat`/`net.byPurpose`/`net.requests[]` 全量台账（`respBody` 截断 4000 字符，见 §4） |
| `--curl-out <file>`        | 把**本次全部 curl**（含分片）导出成 `chmod +x` 可跑脚本，按用途编号、自动去重                                                                                                          |
| **`--export <dir>`**       | **把地址导成 IPTV 规范播放列表（默认 `all` 写 6 个产物，见 §8.1），默认目录名 `out`**                                                                                          |
| **`--export-only <m>`**    | **只写一类产物**：`all`(默认) / `live`(仅 `live.m3u8`+`说明.txt`) / `vod`(仅 `vod*.m3u8`+`groups.txt`+`说明.txt`)。只控制写文件，不改变采集/播放校验范围（§8.1）                          |
| **`--refresh-vod`（默认开）** | CDN 强制 `auth_key` 时，导出前按 `videoId` 经 B.9 `/storage/video/<vid>.mp4` 现取 302，把裸 `?sign=` 换为服务端现签 `auth_key`（TTL 4h），直接产出全量可播列表（§8.1、docs/18）        |
| `--no-refresh-vod`         | 关闭现取，回退到「只保留 API 自带 `auth_key` 地址」的过滤模式                                                                                                                          |
| `--refresh-definition <m>` | 现取清晰度 `LD`/`SD`/`HD`，默认 `HD`（全量 HD 实测 10088/10088 成功）                                                                                                                |
| `--refresh-workers <n>` / `--refresh-limit <n>` | 现取并发数（默认 8，1 万条约 4 分钟）/ 只现取前 n 个 `videoId`（0=全部，冒烟用）                                                                                   |
| `--keep-unsigned-vod`      | 关闭/失败现取时仍保留无 `auth_key` 的裸地址（必 403，仅供调试对比）                                                                                                                  |
| `--no-curl`                | 日志里不打印 curl（导出仍可用）                                                                                                                                          |
| `--brief`                  | 单行摘要 + CURL 行                                                                                                                                               |
| `--quiet`                  | 只打错误与汇总                                                                                                                                                     |
| `--debug` / `-d` / `--debug-full` | 加 sign 明文/响应体/拉流请求头；`full` 不截断 sign、响应体、剧集清单与列表                                                                                                   |
| `--no-color`               | 关闭 ANSI 颜色，便于日志归档                                                                                                                                        |
| `--no-play`                | 只跑接口与列表                                                                                                                                                     |
| `--section <1,2,3>`        | 栏目树 section 集合（默认 1,2,3）；缩小可省栏目树请求                                                                                                                        |
| `--delay / --retries / --timeout` | 校验间隔 150ms / 接口重试 3 次 / 单请求超时 20000ms                                                                                                               |
| `--verify-only` / `--no-probe` / `--no-cache` | 只做认证自检 / 跳过「签发兜底」探测 / 忽略缓存强制现签                                                                                                              |
| `--selftest`               | 离线校验签名算法与 curl 生成（3/3，零网络）                                                                                                                             |

导出的脚本可直接跑（实测返回真实 JSON）；**注意 sign/token 短时效，历史快照脚本只用来看请求形状**：

```bash
bash cnav-probe-requests.sh | head
# 媒体类请求会输出二进制，只看状态可自行加：-o /dev/null -w '%{http_code} %{content_type}\n'
```

### 8.1 `--export` / `--export-only`：IPTV 规范播放列表

```bash
node src/cnav-probe.js --export /tmp/cnav-out          # 测试一律写临时目录（默认 all）
node src/cnav-probe.js --export out --quiet             # 与 GitHub Actions 内实际执行的命令一致（默认矩阵）
CNAV_EPG_URL='https://你的EPG.xml' CNAV_PLAYER_UA='VLC/3.0.20 LibVLC/3.0.20' \
  node src/cnav-probe.js --export /tmp/cnav-out
```

默认一次写出 **6 个文件**：`live.m3u8`（直播完整 m3u8 直链，非分片）、`vod.m3u8`（全量 + `#EXTGRP` 按剧名/栏目分组）、`vod-tv.m3u8`（电视剧子集）、`vod-movie.m3u8`（电影+栏目子集）、`groups.txt`（分组清单）、`说明.txt`（生成时间/预计失效/UA 要求/403 排查）。

#### 点播现取（`--refresh-vod`，12-24 起默认开启）

12-24 起 `vod.chinaaudiovisual.cn` 强制 `auth_key` URL 鉴权，而 API 下发的 `playURL` 绝大多数仍是裸 `?sign=`（必 403）。
探针在导出前用 1 个 `Range: bytes=0-1` 探测鉴权形态，判定为 `auth_key` 时自动换取可播地址：

```
GET https://api.chinaaudiovisual.cn/storage/video/<videoId>.mp4?definition=HD
sign: signFile('<videoId>.mp4')
→ 302 Location: https://vod.chinaaudiovisual.cn/…-sd.mp4?auth_key=<到期时刻>-0-0-<md5>
```

按 `videoId` 去重（同 id 的 ld/sd/hd 只换一次）、默认 8 并发、失败重试 2 次，成功后原地重写导出 URL；
失败或被 `--refresh-limit` 截断的残余裸地址默认过滤（`--keep-unsigned-vod` 可保留）。
`auth_key` 首字段是**到期时刻**（A 型，TTL 4h），`expiryOf()` 已按形态与 gehua B 型分别折算；
产物头部与 `说明.txt` 写入现取成功率、档位、耗时与过期时刻。

```bash
node src/cnav-probe.js --all --no-play --export-only vod --export /tmp/vod --refresh-limit 20   # 冒烟：只现取 20 个 id
node src/cnav-probe.js --all --no-play --export-only vod --export /tmp/vod --refresh-definition SD
node src/cnav-probe.js --all --no-play --export-only vod --export /tmp/vod --no-refresh-vod    # 回退：只留 API 自带 auth_key
python3 tools/refresh-vod-auth.py --playlist out/vod.m3u8 --out /tmp/vod-auth.m3u8            # 独立工具：就地换签已有列表
```

全量实测：10088/10088 成功（8 并发 251.9s），抽样 5/5 `206 / x-oss-cdn-auth: success`；探针内建版按
`videoId` 去重后请求数约为逐行版的 1/3。TTL 4h，高频刷新因此不必全量重采：
`--auth-refresh out` 以现有列表为模板，9678 个 videoId 现取零失败、**61.7 秒**完成（见 §8.2、`docs/19`）。
根因见 `docs/16`、现取通道与证据链见 `docs/18`。

#### 只导出直播 / 只导出点播

> 早期版本**不支持**分开导出：`--export` 无条件覆盖 6 个文件，用 `--boards` 只选直播板块时 VOD 侧仍会写出 4 个空壳。当前版本已补 `--export-only`。

| 参数值 | 写出的文件 | 不写 |
| -- | -- | -- |
| `all`（默认） | 上述 6 个 | — |
| `live` | `live.m3u8`、`说明.txt` | 4 个 VOD 侧文件 |
| `vod` | `vod.m3u8`、`vod-tv.m3u8`、`vod-movie.m3u8`、`groups.txt`、`说明.txt` | `live.m3u8` |

`说明.txt` 会写明**导出范围**并只列本次实际生成的文件：`仅直播` 时只保留 UA 限制说明，`仅点播` 时只保留分组说明；末尾「重新生成」命令也会带上 `--export-only`。**该参数只控制写哪些文件，采集与播放校验范围仍由 `--boards` / `--limit` / `--no-play` 等决定。**

```bash
# 只导直播：仍需播放校验（直播地址只从 play.ok=true 的记录取）
node src/cnav-probe.js --boards 总台频道,卫视频道 --export-only live --export /tmp/cnav-live

# 只导点播：VOD 来自采集阶段 api 记录的 addrs[]，用 --no-play 跳过全部拉流，最快且完整
node src/cnav-probe.js --all --no-play --export-only vod --export /tmp/cnav-vod

# 只导点播 + 只跑部分栏目（分批验证分组/清晰度）
node src/cnav-probe.js --boards 纪录片 --limit 6 --no-play --export-only vod --export /tmp/cnav-vod-part
```

三种模式均已实测：`live` 只产出 2 个文件（1 条直播）、`vod`+`--no-play` 产出 5 个文件（16 条 VOD）、`all` 产出 6 个文件。

`live.m3u8` 遵循 IPTV M3U8 规范，头部与每条流都写明请求头要求：

```
#EXTM3U x-tvg-url="https://epg.112114.xyz/pp.xml"
# 生成时间 / 预计失效时间 / UA 白名单与被拒子串说明 …
#EXTGRP:超高清频道
#EXTVLCOPT:http-user-agent=VLC/3.0.20 LibVLC/3.0.20
#EXTINF:-1 tvg-id="…" tvg-name="…" tvg-logo="…" group-title="…",显示名
https://…m3u8?…
```

EPG 与 UA 可用 `CNAV_EPG_URL` / `CNAV_PLAYER_UA` 覆盖；历史已导出文件可**离线**升级格式，不必重跑 20 分钟探测：

```bash
node src/upgrade-live-format.js                       # 就地升级 out/live.m3u8
node src/upgrade-live-format.js /tmp/live-copy.m3u8   # 指定文件
```

> ⚠️ **导出只保留本次实测可播的直播频道**（`exportPlaylists()` 取 `phase=play && ok=true`），且不与历史合并。在云机房/海外 IP 上，45 个 `geHuaLive` 频道（含 CCTV）现取被 WAF 403 → `ok=false` → 被静默丢弃，列表单调衰减（历史观测 `132→71→70→58→57`），而 VOD 稳定约 10090 条。**小范围测试绝不要 `--export out`**，否则正式列表会被覆盖成个位数；要恢复完整列表须在大陆原生 IP 跑全量 `--export`。诊断用 `node src/live-channel-registry.js`（194 频道注册表 + 缺失清单，`--merge` 可按规范补回）。详见 `docs/12`、`docs/13`、`docs/14`。

### 8.2 定时刷新与当前产物状态（结合仓库最新文件）

`.github/workflows/update-playlists.yml` 采用**两层刷新**（2026-12-24 起，见 `docs/19`）：

| 模式 | 触发 | 命令 | 说明 |
| --- | --- | --- | --- |
| 轻量认证刷新 `light` | 每小时 11/41 分（UTC，错峰） | `node src/cnav-probe.js --auth-refresh out --quiet` | 以现有 `out/` 为模板，只按 `videoId` 经 B.9 302 换点播 URL 的 `auth_key`；不采集、不播放校验、不需 token，全量 9678 个 id 实测 **61.7s** |
| 全量重采 `full` | 每周日 03:23 UTC | `node src/cnav-probe.js --export out --quiet` | 完整采集 + 播放校验 + 导出 6 产物（内含 B.9 现取，见 §8.1），约 100+ 分钟 |

`workflow_dispatch` 可用 `mode=light|full` 手动指定，`repository_dispatch` 的
`refresh-playlists` / `refresh-playlists-full` 分别对应两层；`timeout-minutes: 180` 给全量留足余量
（旧版 40 分钟覆盖不了实测 99.6 分钟采集）。随后校验 6 个产物非空**且点播 `auth_key` 覆盖率 ≥80%**
才提交（现取大面积失败时保留上次 `out/`），并用 `src/update_readme_status.py` 刷新 README 状态表。
`--quiet` 会压掉 `LOG.ok`，因此 `--auth-refresh` 的汇总改用 `console.log` 直出，静默模式下依然可见。

> **为什么不全量跑**：全量 `--export` 实测约 99.6 分钟采集 + 数十分钟现取，
> 追不上 1~4 小时的认证 TTL；且本地播放校验的 403 有相当比例是 UA / 出口 IP 误报
> （官方客户端同频道正常），全量导出只保留 `phase=play && ok=true` 的直播频道，
> 209 个频道最终只剩 68 条。`--auth-refresh` 不跑播放校验、**完全不动 `live.m3u8`**，
> 因此不会继续误杀频道；新增频道与直播第三方 CDN 认证（`txSecret` 等本地无法现签）交给每周全量补齐。

cron 从 `18 */2 * * *` 改成每小时两个错峰点（`11 * * * *` / `41 * * * *`，UTC；避开整点高峰），
并加 `workflow_dispatch` 与 `repository_dispatch` 外部兜底——GitHub `schedule` 是「尽力而为」，
高负载会延迟或丢弃排队任务，cron 只能降低概率；这也是 `docs/13` 里「定时触发仍未生效」的根因。

当前仓库 `out/` 快照：`live.m3u8` 约 57 条且 CCTV 全无（现取失败被丢弃）、`vod.m3u8` 约 10090 条；完整基线应是 132 条直播（CCTV 12）。频道注册表 `out/live-channels.json` 记 194 个频道（45 个 `geHuaLive` + 149 直链），全部带 `code` 与台标。这些是 `docs/13` 的结论，不是探针机制问题。

---

## 9. 逆向要点

```
sign   = Base64( AES-256-ECB/PKCS7( key, '{"params":"<key 升序 query>","time":<ms 数字>,"url":"https:\/\/…"}' ) )
token  = POST /web/user/getVisitor 下发的 Base64 串（44 字符，解码 32B = 2 个 AES 块；空 body、无 Cookie、无设备头）
直播   = /storage/geHuaLive?code=<频道号>                请求头 sign={"time","file":"geHuaLive"}
镜像   = /storage/video/<videoId>.mp4                    请求头 sign={"time","file":"<videoId>.mp4"}
点播   = vod.chinaaudiovisual.cn/…-hd.mp4?sign=…         query sign={"time","ip","vodFile":"<末段>"}
```

- 接口 API 路径在 HTTP/2 + ANet 下不可从 SSL 层读，`sign` 头可解密复核。
- `getVisitor` 失败响应是 `{"code":0,"data":"错误","success":false}` —— `code:0` 但 `success:false`，只看 `code` 会误判成功。
- 限流按出口 IP 计数建号（约 5~8s 冷却窗口，快速连打第 3 次起 `data:"错误"`）；`sign` 头有 **30 分钟时间窗**（超 1800s 返回 `code:405 请求验证时间过期`），`signFile` 实测无时间窗。
- CDN 认证**四套**并存：`auth_key=<签发时刻>-<rand>-<uid>-<md5>`（gehua B 型，阿里/网宿系）、`auth_key=<到期时刻>-0-0-<md5>`（B.9 现签 A 型，TTL 4h）、`txSecret&txTime`（腾讯云，`txTime` 是 hex 秒）、`sign=<AES>`（自家）。脚本会解码到期时间并标注「剩 N 分钟 / 已过期」。
  **口径修正**：gehua B 型 `auth_key` 首字段不是到期时刻（旧版本直接标成失效时刻，早约 2 小时），2026-12-17 复测为**请求时刻 +1800s**、每次现取新签、量级 ≈ +2h；腾讯云 `txTime` 是 hex 到期时刻、实测签发 +1h；B.9 现签 A 型首字段**就是到期时刻**，`expiryOf()` 按形态分别解析（`isVodAuthKey()` 判定 rand/uid 是否为 0）。
  ⚠️ **2026-12-24 更正**：VOD `?sign=` 的「实测不校验时效」结论已被服务端变更推翻——`vod.chinaaudiovisual.cn` 启用 `auth_key` URL 鉴权后，缺 `auth_key` 的地址一律 403（`x-tengine-error: denied by req auth: no url arg auth_key`），详见 `docs/16-点播403根因与CDN鉴权变更.md`。**修复已内建进 `--export`**：经 B.9 现取 302 换服务端现签 `auth_key`（TTL 4h，无需 CDN 私钥），见 `docs/18`；独立工具 `tools/refresh-vod-auth.py` 可就地换签已有列表。完整分类实测、每次更新是否重新签发、标注偏差清单见 `docs/15-播放地址真实有效期与刷新机制.md`（含 `tools/analyze-ttl.py`）。

---


## 10. 实测基线（历史快照 · 2026-12-11）

> ⚠️ 本节数字是**当时的历史基线**，用于看量级与失败分布，**不代表当前状态**。当前 `out/live.m3u8` 只有约 57 条且 CCTV 全无（WAF 现取失败被静默丢弃），完整频道注册表 194 条、其中 45 条 `geHuaLive`；VOD 仍稳定约 10090 条。当前状态以 `out/说明.txt`、README 状态表、`docs/13` 为准。

**2026-12-11 · 默认矩阵（5 直播 + 5 光影岁月专题 + 6 新视界栏目）· 全量列表 · 直播逐条 + 点播同类抽样**

| 项    | 结果                                                                                   |
| ---- | ------------------------------------------------------------------------------------ |
| 网络请求 | 776 次（2xx 632 / 非2xx 144），79.84M，776 条 curl                                       |
| 接口   | 332 次，329 成功；3 次 `500` 全在 `动画片` 第 4 页（`cursor=2475000.169090205`，服务端该页稳定报错）          |
| 直播   | 204 个频道**逐条全测**：总台 7/7 · 超高清 4/9 · 卫视 36/36 · 地面 84/150 · 教育台 2/2                  |
| 影视   | 8968 条（电影 4150 / 电视剧 127 / 专题内剧集 4691），1455 集                                  |
| 点播播放 | 9053 个地址归 15 类，实发 26 次请求 → `vod 23/23`、`mirror 0/1`（该 mp4 服务端 500）              |
| 合计播放 | 230 个地址实测（204 直播 + 26 点播），156 可播；14 条 rtmp 跳过                                    |

剩余直播失败全部在 CDN 侧，与解析/签名无关（逐条已带 URL 与认证到期时间）：

| CDN                                                             | 现象                              | 涉及                     |
| --------------------------------------------------------------- | ------------------------------- | ---------------------- |
| `visual-play.v.btime.com` / `dfaudiovisual-pull.netapitest.com` / `chinaaudiovisual.gdtv.cn` | m3u8 本身 403（`txTime` 未过期）——**2026-12-24 已定位：缺官方防盗链 `Referer: https://api.chinaaudiovisual.cn/`**，带上即 200（m3u8 与分片都要带）；探针/导出/addon 已注入，见 docs/20 | 北京/东方/广东卫视 4K      |
| `livepull-vidchina.sztv.com.cn`                                 | m3u8 403，`txTime` 已过期 41 天     | 深圳卫视 4K（服务端地址未刷新）      |
| `rmplive.hljtv.com`                                             | m3u8 404                        | 齐齐哈尔、大兴安岭              |
| `hslive.hsnewsnet.com`                                          | 域名解析失败 ENOTFOUND               | 黄山新闻综合                 |
| `live.ahcartv.dev.geek-zoo.cn`                                  | m3u8 403（同域名 6 个频道全挂）           | 安徽公共/经济/影视/综艺…      |
| `play-live-hls.jxtvcn.com.cn`                                   | m3u8 403                        | 江西公共·农业、九江、鹰潭         |
| 云南/西藏等区域网关                                                  | m3u8 502 / 504                  | 韶关、文山、楚雄、迪庆、曲靖、日喀则     |
| `rtmp://splay-qukan.cztv.com/...`                               | 非 HTTP 协议                       | 浙江卫视 4K（标注跳过，不计入通过率）  |

对应产物：

- `cnav-probe-full.log` — 全量 16 板块 brief 日志：每条请求 + 每条 curl + 完整汇总
- `cnav-probe-full.json` — 同轮结构化流水（含 `net` 请求台账）
- `cnav-probe-requests.sh` — 同轮导出的全部 curl（去重后可直接 `bash` 跑）
- `cnav-probe-sample.log` / `.json` / `-reqs.sh` — 审计模式样本（`--limit 3 --live-sample 3 --cohort 1`），每类块都能看到完整样子

（以上为 §8 的 `--json` / `--curl-out` / 日志产物在当轮的具体文件名；当前仓库内的批量 curl 快照在 `examples/curl-all-full.sh` 与 `examples/curl-sample.sh`，**sign/token 已过期，仅供看请求形状**。）

---

## 11. 相关文档索引

| 主题 | 文档 |
| -- | -- |
| **本地测试怎么跑（全量/分批/单频道/单功能）** | **`docs/14-本地测试指导说明.md`** |
| 接口明细 / curl 示例 / 维护 | `docs/01`、`docs/03`、`docs/04` |
| 认证体系、时效与免刷新 | `docs/02`、`docs/06` |
| 直播 403、UA 黑名单、现取根因 | `docs/05`、`docs/10` |
| IPTV M3U8 规范与 Action 定时触发 | `docs/12` |
| 频道缺失、负更新、schedule 排查 | `docs/13` |
| 点播多清晰度全档 | `docs/11` |
| Stremio addon（现签方案 / 四模块 / meta 富化） | `docs/07`、`docs/08`、`docs/09`、`stremio/README.md` |
| 项目总览与当前产物状态 | `README.md`、`out/说明.txt` |
