# 中国视听 App · 接口与认证协议研究

> 国家广播电视总局官方客户端「中国视听」（`com.prc.chinaaudiovisual.app`）的 HTTP 接口、认证体系与播放链路的协议研究与自检工具集。
> 分析基于 APK 静态逆向 + Frida 动态 hook + 抓包 + 服务端黑盒验证，结论均可复现。
> **用途**：协议研究、兼容性验证与安全评估；不用于绕过鉴权、批量爬取或未经授权访问。

---

## 目录结构

```
china-audiovisual-protocol/
├── README.md                      本文件：总览 + 快速开始 + 实测基线
├── README-cnav-probe.md            探针机制与参数详解：curl 回显 / 采集深度 / 播放校验 / 403 分层 / 导出能力
├── .gitignore
├── docs/
│   ├── 01-接口明细.md             所有接口：作用/URL/头/认证/参数/响应结构/curl 示例
│   ├── 02-认证体系-从分析到实现.md  sign + token + CDN 防盗链的分析与代码落地
│   ├── 03-curl验证示例.md          各接口与播放地址的可复制 curl + 失败对照实验
│   ├── 04-维护指南.md              接口维护 + 认证体系维护 + 播放链路维护
│   ├── 05-直播403诊断与App抓包协作.md  gehua UA 子串黑名单(已实证) + 完整UA清单 + aptv配置 + APK UA来源
│   ├── 06-认证时效与免刷新机制.md  token/sign/auth_key 时效层级 + 为何App不卡而列表会过期
│   ├── 07-Stremio-Addon-现签方案.md  请求时现签(根治过期) + 出口IP实测 + 云/本地/nuvio部署
│   ├── 08-Stremio-Addon-完整使用说明.md  ★四模块(catalog/search/meta/stream)权威文档：设计评估+目录分层+字段表+部署+验证
│   ├── 09-Meta富化方案-IMDb与TMDB.md  底层原生封面兜底 + TMDB 中文补 meta + 置信度过滤
│   ├── 10-直播现取403根因与UA真相.md  三层根因 + WAF/IP 拦截 + proxyHeaders 注入白名单 UA 规范
│   ├── 11-多清晰度流说明.md  直播单码率(无多档) + 点播 LD/SD/HD 全档返回(HD在前) + 采集/注入
│   ├── 12-直播M3U8规范与Action定时触发.md  IPTV 规范 + 请求头注释 + schedule 延迟/丢弃与外部兜底
│   ├── 13-直播频道缺失负更新与定时触发排查.md  45 个 geHuaLive 频道被静默丢弃的根因链与排查证据
│   ├── 14-本地测试指导说明.md ★全量/分批/单频道单列表/单功能分步测试手册 + 403 判读矩阵
│   ├── 15-播放地址真实有效期与刷新机制.md ★6 类地址有效期实测 + 每次更新是否重新签发 + 标注偏差清单
│   ├── 16-点播403根因与CDN鉴权变更.md ★out/ 点播 403 的根因、证据链、修复与判定工具
│   ├── 17-App真实拉流抓包复核-2026-12-24.md ★API 响应层统计、形态 A 落库字段、私钥反推（结论已被 18 部分修正）
│   ├── 18-点播auth_key现取302修复路径.md ★★B.9 现取 302 恢复全量可播列表、TTL 4h、definition 档位
│   └── 19-刷新分层与轻量认证刷新.md ★★高频只换 auth_key（几分钟）+ 每周全量重采的分层依据与实测
├── .github/workflows/
│   └── update-playlists.yml       每小时 2 个错峰点轻量刷新 + 每周日全量重采 + 外部兜底（见 docs/12、docs/19）
├── src/                           核心实现（可运行代码）
│   ├── cnav-probe.js              主自检脚本（零依赖，Node 18+）；--export 按 IPTV 规范导出直播 m3u8
│   ├── upgrade-live-format.js     离线把已有 live.m3u8 升级为 IPTV 规范（tvg-*/请求头注释，秒级）
│   ├── live-channel-registry.js   完整频道注册表 + 缺失诊断 + 可选补回（out/live-channels.json，见 docs/13）
│   ├── cn_sign.py                 sign 生成工具（Python / pycryptodome）
│   ├── cnav_probe.py              API 探针 + 游客 token 自助申请
│   ├── cnav_token.py              token 缓存与管理
│   └── update_readme_status.py    workflow 用：更新 README 状态表
├── tools/                         分析与验证工具
│   ├── analyze-ttl.py             离线解密 VOD sign / 解析 auth_key·txTime / 输出有效期分布（见 docs/15）
│   ├── diagnose-vod-auth.py       点播 403 / auth_key 鉴权判定：单 URL 或 --playlist 抽样（见 docs/16）
│   ├── analyze-har-auth.py        离线解析 HAR：aliVodInfo / playURL / auth_key 下发范围（见 docs/17）
│   └── refresh-vod-auth.py        B.9 现取 302 批量刷新 auth_key（已内建进 --export，此工具用于独立换签，见 docs/18）
├── stremio/                       Stremio addon：四模块 + 点播时现签地址
│   ├── addon.js / api/index.js / cf-worker.js   本地 / Vercel / CF Workers 三个入口
│   ├── lib/handler.js             ★共享四模块路由(catalog/search/meta/stream)
│   ├── lib/cnav-core.js / aes-js.js   签名核心（node:crypto 版 + 纯 JS AES 版）
│   ├── build-catalog.js           从 out/+探针生成目录 v3（直播 movie 平铺 + 影视展开 series）
│   ├── catalog.json               9 栏目 / 3185 items（直播132 movie+影视3053 series）/ 9945 视频
│   ├── catalog.enriched.json      ★最终富化目录（3182/3185 真实图 + 8624 视频多清晰度；入口优先加载）
│   ├── native-covers.json         底层全量封面索引（11290 videoId / 12059 片名 / 200 台标）
│   ├── live-logos.json            直播台标清单（200 个，132 频道全覆盖；频道名/URL/尺寸/hash）
│   ├── collect-qualities.js / apply-qualities.js / qualities.json   点播 LD/SD/HD 多清晰度采集与注入
│   ├── fetch-covers.js / apply-covers.js / enrich-meta.js   底层封面与 TMDB meta 富化流水线
│   ├── logo-curl.js               生成台标接口现签 curl（node stremio/logo-curl.js --exec）
│   ├── diagnose-live.js           直播链路一键诊断（出口IP/现取/UA 三层）
│   ├── selftest.js                离线自检 55/55（含 B.9 现取分支与回退断言）
│   └── README.md / vercel.json / wrangler.toml   部署说明与配置
├── examples/                      批量 curl 验证脚本（可直接 bash 运行）
│   ├── curl-all-full.sh           全量 776 条 curl（按用途编号、去重）
│   └── curl-sample.sh             样本 67 条 curl（审计模式样本）
├── out/                           --export 生成的本地播放列表（已提交，含时效地址，见下方说明）
│   ├── live.m3u8                  直播完整 m3u8 直链（可持续播放）
│   ├── vod.m3u8                   影视全量直链（#EXTGRP 按剧名/栏目分组，推荐）
│   ├── vod-tv.m3u8                电视剧子集（按剧名分组）
│   ├── vod-movie.m3u8             电影 + 栏目子集（按栏目分组）
│   ├── groups.txt                 分组清单
│   └── 说明.txt                   生成时间与 403 排查提示
│   （注：地址含真实 auth_key，有时效；本仓库为私有，由 workflow 定时刷新）
└── research/tools/                分析工具（Frida hook / 脱壳 / 取证）
    ├── crypto_hook.js             hook SecretKeySpec + Cipher，抓 sign 密钥与明文
    ├── ssl_probe.js               hook SSL_write/read，TLS 层明文探针
    ├── token_probe.js             hook SP/Base64/Cipher，追踪 token 来源
    ├── play_header_probe.js       hook 播放器请求头，抓 App 播放用的白名单 UA（见 docs/05）
    ├── dex_dump_v3.js             内存 dex dump（frida 路线）
    ├── unpack_app.py              内存 dump / frida 脱壳
    ├── token_forensics.py         本地存储 token 形态取证
    ├── find_token_on_disk.py      按精确值全盘定位 token
    ├── trace_token_origin.py      HAR 中 token 首次出现方向判定
    └── scan_sign_crypto.py        字符串池 / 加密点扫描
```

---

## 快速开始

按需求选入口：

| 目标 | 命令 |
| --- | --- |
| 签名自测（3/3） | `python3 src/cn_sign.py --test` |
| 脚本离线自检 | `node src/cnav-probe.js --selftest` |
| 只测认证链路 | `node src/cnav-probe.js --verify-only` |
| 申请游客 token | `python3 src/cnav_probe.py visitor` |
| 单板块冒烟 | `node src/cnav-probe.js --boards 总台频道 --limit 3` |
| 单频道最小探针 | `node src/cnav-probe.js --boards 总台频道 --channel CCTV-1综合 -d --export-only live --export /tmp/cnav-one`（`--channel` 也接受 code，如 `27748`；须 `--limit 0`） |
| 全量巡检 + 日志 + curl | `node src/cnav-probe.js --all --json out.json --curl-out reqs.sh` |
| 复现 WebView 403 | `node src/cnav-probe.js --boards 总台频道 --limit 3 --play-ua app` |
| **导出可本地播放列表** | `node src/cnav-probe.js --export out` → 生成 `out/live.m3u8` + 分组的 vod 列表 |
| **Stremio addon 自检** | `node stremio/selftest.js` |
| **启动 Stremio addon** | `node stremio/build-catalog.js --fetch-codes && node stremio/addon.js` → Stremio 添加 `http://127.0.0.1:7000/manifest.json` |
| **按梯度做本地测试** | 见 [docs/14](docs/14-本地测试指导说明.md)：离线自检 → 单功能(token/sign…) → 单频道单列表 → 分批 → 全量 → addon 端到端 |

> 所有命令均在项目根目录执行；`docs/03-curl验证示例.md` 里的 Python 命令假定 cwd 为项目根（`src/` 相对路径）。

### 本地播放列表导出（`--export <dir>`）

巡检结束后，把地址写成标准 m3u8 播放列表，VLC / mpv / PotPlayer / IPTVChecker 直接打开即可本地播放测试。默认一次写 6 个文件；用 `--export-only live|vod` 可**只导出直播或只导出点播**（`说明.txt` 会标注导出范围）：

```bash
node src/cnav-probe.js --boards 总台频道,卫视频道 --export-only live --export /tmp/cnav-live
node src/cnav-probe.js --all --no-play --export-only vod --export /tmp/cnav-vod
```

> 该参数只控制写哪些文件，不改变采集/播放校验范围；点播来自采集阶段记录，可配 `--no-play` 跳过全部拉流，直播必须保留播放校验（只从实测可播的记录取地址）。测试导出一律写 `/tmp`，不要覆盖 `out/`。

<!-- STATUS:START — 由 .github/workflows/update-playlists.yml 每次导出后自动更新，请勿手动改本区块 -->
### 📊 当前产物状态（自动生成）

| 文件 | 条目数 | 更新时间 | 预计失效 | 可用状态 |
| --- | --- | --- | --- | --- |
| `out/live.m3u8` | 39 条直播 | 2026-12-24 13:45:18 | 2026-12-24 14:17:25 | ⏳ 见文件头时效，过期重导 |
| `out/vod.m3u8` | 8505 条（含分组） | 2026-12-25 07:08:21 | 2026-12-25 10:56:30 | ⏳ 见文件头时效，过期重导 |

> 直播最短有效期为腾讯云 CSS 约 1 小时（`txTime`，签发 +1h）、gehua 约 2 小时；文件头的 6 小时只是保守标注。 上表由 workflow 更新：**每小时 11/41 分两次错峰跑轻量认证刷新**（`--auth-refresh`，只换 URL 的 `auth_key`，几分钟），**每周日 03:23 UTC 跑一次全量 `--export` 重采**；分类实测见 [docs/15](docs/15-播放地址真实有效期与刷新机制.md)。 ⚠️ **2026-12-24 起**：点播 CDN 强制 `auth_key`（`x-tengine-error: no url arg auth_key`），裸 `?sign=` 一律 403；B.9 `/storage/video/<vid>.mp4` 现取 302 换服务端现签 `auth_key`（TTL 4h）已内建在 `--export` 与 `--auth-refresh` 两条路径，高频刷新无需额外步骤；`--no-refresh-vod` 才回退到过滤模式。 判定用 `tools/diagnose-vod-auth.py`，独立批量工具 `tools/refresh-vod-auth.py`；详见 [docs/16](docs/16-点播403根因与CDN鉴权变更.md)、[docs/18](docs/18-点播auth_key现取302修复路径.md)、[docs/19](docs/19-刷新分层与轻量认证刷新.md)。
<!-- STATUS:END -->

> ⚠️ **2026-12-24 点播 403 变更**：`vod.chinaaudiovisual.cn` 已启用阿里云 CDN/OSS 的 `auth_key` URL 鉴权，
> 上表 10090 条是 12-17 的历史快照，其 `?sign=` 地址现在会全部返回 `403 Forbidden / Powered by Tengine`
> （响应头 `x-tengine-error: denied by req auth: no url arg auth_key`）。**这不是时效问题**，
> 判定用 `python3 tools/diagnose-vod-auth.py --playlist out/vod.m3u8 --sample 5`。
> 完整根因证据链见 [docs/16](docs/16-点播403根因与CDN鉴权变更.md)。
>
> ✅ **修复已内建进探针（[docs/18](docs/18-点播auth_key现取302修复路径.md)）**：`src/cnav-probe.js --export`
> 在导出前按 `videoId` 经 `/storage/video/<videoId>.mp4` 带 `sign` 头现取 302，换成服务端现签
> `auth_key=<到期>-0-0-<md5>`（A 型，TTL 4h），**无需 CDN 私钥、无需额外命令**，直接产出全量可播列表。
> 参数 `--refresh-definition LD|SD|HD`（默认 HD）、`--refresh-workers`（默认 8）、`--refresh-limit`（冒烟）、
> `--no-refresh-vod`（回退到只过滤裸地址）；产物头部与 `说明.txt` 写入现取成功率与过期时刻。
> **刷新分层（见 [docs/19](docs/19-刷新分层与轻量认证刷新.md)）**：高频刷新不必全量重采——
> `node src/cnav-probe.js --auth-refresh out` 以现有 `out/` 为模板只换 URL 的 `auth_key`
> （全量 9678 个 videoId 实测 **61.7 秒**、零失败），workflow 每小时两次跑的就是它；
> 每周日一次 `--export` 全量重采补齐新增频道、剧集元数据与直播第三方 CDN 认证。
> 独立批量工具 `tools/refresh-vod-auth.py` 亦可就地换签已有 m3u8。

| 文件 | 内容 | URL 形态 / 分组 |
| --- | --- | --- |
| `out/live.m3u8` | 实测可播直播频道 | **完整 m3u8 直链**（跟随 302 后的 CDN m3u8，认证内嵌 URL），可持续播放 |
| `out/vod.m3u8` | **全量**影视，推荐用这个 | 现行产物为 `vod...mp4?auth_key=<到期>-0-0-<md5>`（B.9 现签 A 型，TTL 4h）；用标准 `#EXTGRP:` 按「电视剧/剧名」「电影/栏目」分组。注：上表 12-17 历史快照仍是 `?sign=`，现已 403 |
| `out/vod-tv.m3u8` | 电视剧子集 | 按剧名分组，多集合并到同一剧名 |
| `out/vod-movie.m3u8` | 电影 + 栏目子集 | 按所属栏目/专题分组 |
| `out/groups.txt` | 分组清单（组名 → 条数 → 代表标题） | — |
| `out/说明.txt` | 生成时间、预计失效时间、条数、403 排查提示 | — |

- **直播一律导出完整 m3u8，绝不再导出单个 `.ts` 分片**：`storage/geHuaLive` 带 sign 请求头会 302 到完整 CDN m3u8 直链，脚本记下该最终直链（`masterUrl`），不会因 HLS 窗口滚动而 404。
- **影视全量 + 分组**：从采集阶段 `api` 记录的 `addrs[]` 汇总（约 1 万条），用服务端原生元数据 `kind`/`group`/栏目名分组——电视剧按剧名（多集合并），电影与纪录片等按所属栏目。分组写成标准 `#EXTGRP:`，IPTVChecker 导出 CSV 的 `Group Name` 列会据此显示分组（不再是 `Unknown Group`）。
- **文件头写明时效 + UA 验证**：`生成时间` + `预计失效时间`；`live.m3u8` 头部另写明 UA 限制、已验证可播 UA、被拒 UA 与 aptv/IPTVChecker 配置方法（测试时先看文件头）。直播 `auth_key`(B 型 +2h)/`txTime` 可精确解析；点播现行地址是 B.9 现签 **A 型 `auth_key=<到期>-0-0-<md5>`，TTL 4h**，首字段即到期时刻，`expiryOf()` 按型分别折算（分类实测见 [docs/15](docs/15-播放地址真实有效期与刷新机制.md)、[docs/18 §2](docs/18-点播auth_key现取302修复路径.md)）。
- **自动续期 + 刷新分层**：`.github/workflows/update-playlists.yml` 每小时 11/41 分两次错峰跑**轻量认证刷新** `--auth-refresh`（只换 `auth_key`，几分钟），每周日 03:23 UTC 跑一次**全量重采** `--export`（内含 B.9 点播现取）；点播 `auth_key` TTL 4h，30min 的刷新间隔有充足余量。校验步骤要求 `auth_key` 覆盖率 ≥80%，否则保留上次 `out/` 不提交。可在 Actions 页面用 `mode=light|full` 手动触发或用 `repository_dispatch` 外部兜底。详见 [docs/19](docs/19-刷新分层与轻量认证刷新.md)。

> ⚠️ **直播 UA 限制（已实证解决）**：gehua CDN 用 Tengine UA **子串黑名单**（大小写不敏感）——UA 含 `mozilla`/`chrome`/`lavf`/`go-http-client`/`tivimate` 任一子串即 403，其余放行。实测 28 个 UA：**21 可用**（aliplayer 任意变体、VLC、mpv、PotPlayer、curl、wget、ffmpeg/ffprobe 不含 Lavf、nPlayer、IJKPlayer、okhttp、java、python-requests、Dalvik、空 UA…），7 被拒（浏览器、`Lavf/`、Go-http-client、TiviMate、ExoPlayer）。**用户已在 aptv 配置 UA 后成功播放**。推荐配置值（App 抓包原值，200）：`aliplayer(appv=1.1.3(1)&av=7.2.0&av2=7.2.0_44961375&os=iOS&ov=16.2&dm=iPhone15,3)`，或直接填 `VLC/3.0.20`。限制规则在 CDN 服务端、不在 APK；APK 里是阿里云播放器 SDK 拼出的 aliplayer UA。详见 [docs/05-直播403诊断与App抓包协作.md](docs/05-直播403诊断与App抓包协作.md)。

### Stremio addon：点播时现签（根治静态列表过期）

静态 `out/*.m3u8` 是快照、会过期；`stremio/` 下是**在用户点播那一刻现签/现取地址**的 addon，永不"过期"：

- **影视**：addon 存无 sign 的 baseUrl，点播时经 B.9 `/storage/video/<videoId>.mp4` 带 `sign` 头现取 302，
  换服务端现签 `auth_key`（A 型，TTL 4h）；项目本地现签 `sign` 即可、无需 CDN 私钥，仅需 `api.chinaaudiovisual.cn` 可达。
  旧的「纯 AES 零网络现算 `?sign=`」已作废，仅在现取失败时回退（会 403）；见 [docs/16](docs/16-点播403根因与CDN鉴权变更.md)、[docs/18](docs/18-点播auth_key现取302修复路径.md)；
- **直播**：点播时现调 `/storage/geHuaLive?code=X` 拿带新 `auth_key` 的 CDN 直链，只访问 `api.chinaaudiovisual.cn`；
- **拉流由播放器从用户自己的 IP 完成**，不经 addon。三个运行入口功能等价：本地 `addon.js` / Vercel `api/index.js` / Cloudflare Workers `cf-worker.js`，共用 `lib/handler.js`。

**四模块（catalog / search / meta / stream）全部支持**：`manifest.resources = ['catalog','meta','stream']`，`types=['movie','series']`，search 作为 catalog 的 extra 实现。目录分 9 个栏目 catalog（电视直播/影视剧/动画片/纪录片/文化/历史/体育/流金岁月/光影岁月），共 3185 items / 9945 视频：**电视直播 132 频道各自独立 movie、直接平铺**（板块降为 genre 标签）；电视剧=series、每集=episode；单集栏目=series（有专题的按专题聚合、单集影片各自独立，体育展开为 895 个 series）。列表做成 series 而非 catalog，避免上千个剧名撑爆侧边栏。meta 在数据源范围内补全（自动简介、SVG 占位封面、分集 videos）；stream 返回完整 `url/title/name/description/behaviorHints`。设计评估、字段表与验证清单见 **[docs/08](docs/08-Stremio-Addon-完整使用说明.md)**。

**出口 IP 实测结论**：以荷兰阿姆斯特丹云出口（AS139341）为样本，`GET /dictionary/getList` 返回 `200 / code:0 / success:true`——API 域名对海外云出口可达，云端 addon 可行；CDN 直链的跨境探测失败属测试通道假象（HTTP→HTTPS 升级 / Cloudflare 源站策略），且 addon 本就不从自己出口拉流，不构成障碍。两个边界：`getVisitor` 按出口 IP 限流（故运行期不签号）、播放器需配可用 UA。若自建云出口仍被拒，可**本地部署**或改用 **nuvio provider**（现签逻辑放用户侧）。完整方法与判读见 [docs/07](docs/07-Stremio-Addon-现签方案.md)，实现见 [stremio/README.md](stremio/README.md)。

**全量导出基线**（具体条数以 `out/说明.txt` 与文件头为准；每小时两次轻量刷新只换认证，每周日全量重采才改条数，见 [docs/19](docs/19-刷新分层与轻量认证刷新.md)）：直播 `live.m3u8` 约 130 条（全部完整 m3u8、0 分片）；影视 `vod.m3u8` 约 1 万条按剧名/栏目分组。文件头标注生成时间与预计失效时间；腾讯云 CSS 4K 频道签发 +1h（生成时约剩 40 分钟）、gehua 约 2h，vod 的 +6h 只是保守标注（12-17 实测无时效，见 [docs/15](docs/15-播放地址真实有效期与刷新机制.md)）；**该 VOD 结论已被 12-24 的 CDN `auth_key` 鉴权变更推翻，见 [docs/16](docs/16-点播403根因与CDN鉴权变更.md)**。**当前快照见 out/ 下文件头。**

### 依赖

- `src/cnav-probe.js`：零依赖，Node **18+**（原生 `fetch` / `crypto`）。
- `src/cn_sign.py` 等 Python 工具：`pycryptodome`（`pip3 install pycryptodome`）。
- Frida 工具（仅重抓密钥时需要）：ARMv7 + Android 6~9 真机/模拟器，frida-server **≤15.2.2**。

---

## 核心结论速览

| 项 | 结论 |
| --- | --- |
| API 主域名 | `https://api.chinaaudiovisual.cn` |
| 接口总数 | 约 60 个（dex 字符串池提取） |
| 网络框架 | 阿里 ANet（`anetwork.channel.*`），非 OkHttp |
| 统一鉴权 | 请求头 `sign` = `Base64(AES-256-ECB("01234567890123450123456789012345", {"time","params","url"}))` |
| token | `POST /web/user/getVisitor`（空 body）下发的 32B 随机串，44 位 base64，长期有效 |
| sign 校验 | **API sign 头有 30 分钟时间窗**（`time` 早于 now-1800s 返回 `code:405 请求验证时间过期`，未来不限；不绑设备/IP，窗内可重放）；`signFile`（`{time,file}`，`/storage/*`）实测无时间窗；`params` 需参数名升序 |
| CDN 防盗链 | 三套并存：`auth_key`（阿里）、`txSecret/txTime`（腾讯）、自家 `sign`；⚠️ 12-24 起点播 CDN 已强制 `auth_key`（[docs/16](docs/16-点播403根因与CDN鉴权变更.md)） |
| 403 两大坑 | gehua 分片路径的 `ipcdn,` 前缀被截；Tengine UA 黑名单（`Mozilla/5.0`/`Chrome/`） |

> sign 算法已完整还原并被服务端 `code:0` 闭环验证；token 签发点已定案为 `getVisitor`。详见 [02-认证体系](docs/02-认证体系-从分析到实现.md)。

---

## 实测基线（2026-12-11）

默认矩阵（5 直播 + 5 光影岁月专题 + 6 新视界栏目），全量列表，直播逐条 + 点播同类抽样：

| 项 | 结果 |
| --- | --- |
| 网络请求 | 776 次（2xx 632 / 非2xx 144），79.84M，776 条 curl |
| 接口 | 332 次，329 成功；3 次 500 均在「动画片」第 4 页（服务端该页稳定报错） |
| 直播 | 204 频道逐条：总台 7/7 · 超高清 4/9 · 卫视 36/36 · 地面 84/150 · 教育台 2/2 |
| 影视 | 8968 条（电影 4150 / 电视剧 127 / 专题内剧集 4691），1455 集 |
| 点播播放 | 9053 地址归 15 类，实发 26 次 → vod 23/23、mirror 0/1（1 个服务端 500） |
| 合计播放 | 230 地址实测（204 直播 + 26 点播），156 可播；14 条 rtmp 跳过 |

剩余直播失败全在 CDN 侧（4K 三家 403、txTime 过期、区域网关 502/504、DNS 失败），与解析/签名无关，详见旧版完整报告或脚本日志「失败归类」。

---

## 文档导航

1. **[01 · 接口明细](docs/01-接口明细.md)** —— 每个接口的作用、完整 URL、请求头、认证信息、必要参数、响应结构与 curl 示例。
2. **[02 · 认证体系：从分析到实现](docs/02-认证体系-从分析到实现.md)** —— sign/token/CDN 防盗链的原理、攻坚过程与代码落地。
3. **[03 · curl 验证示例](docs/03-curl验证示例.md)** —— 各接口与播放地址的可复制 curl、失败对照实验、批量验证。
4. **[04 · 维护指南](docs/04-维护指南.md)** —— 接口维护、认证体系维护、播放链路维护。
5. **[05 · 直播 403 诊断与 App 抓包协作](docs/05-直播403诊断与App抓包协作.md)** —— gehua UA 子串黑名单（已实证）+ 完整 UA 清单 + aptv 配置 + APK UA 来源。
6. **[06 · 认证时效与免刷新机制](docs/06-认证时效与免刷新机制.md)** —— token/sign/auth_key 时效层级 + 为何 App 不卡而静态列表会过期。
7. **[07 · Stremio Addon 现签方案](docs/07-Stremio-Addon-现签方案.md)** —— 出口 IP 实测、请求时现签、云/本地/nuvio 部署。
8. **[08 · Stremio Addon 完整使用说明](docs/08-Stremio-Addon-完整使用说明.md)** —— ★catalog/search/meta/stream 四模块权威文档：设计评估、9 栏目分层、字段完整性、安装部署、验证清单。
9. **[09 · Meta 富化方案：IMDb + TMDB](docs/09-Meta富化方案-IMDb与TMDB.md)** —— 构建期富化真实海报/简介/年份/评分/logo：三接口实测、方案对比、置信度过滤、TMDB key 硬前提与端点回退。
10. **[10 · 直播现取 403 根因与 UA 真相](docs/10-直播现取403根因与UA真相.md)** —— 三层根因（WAF/IP 拦截 + 过期快照 + CDN UA 黑名单）+ 结构化诊断 + proxyHeaders 注入白名单 UA 规范。
11. **[11 · 多清晰度流说明](docs/11-多清晰度流说明.md)** —— 直播单码率（无多档）+ 点播 LD/SD/HD 全档返回（HD 在前）+ 采集/注入流程。
12. **[12 · 直播 M3U8 规范与 Action 定时触发](docs/12-直播M3U8规范与Action定时触发.md)** —— IPTV m3u8（x-tvg-url/tvg-id/tvg-logo/group-title）+ 请求头注释 + GitHub schedule 延迟/丢弃根因与多点错峰/外部 cron 兜底。
13. **[13 · 直播频道缺失、负更新与定时触发排查](docs/13-直播频道缺失负更新与定时触发排查.md)** —— 45 个 geHuaLive 频道（含 CCTV）被静默丢弃的根因链、频道单调衰减、近期负更新清单、schedule 官方文档口径与实际触发间隔证据。
14. **[14 · 本地测试指导说明](docs/14-本地测试指导说明.md)** —— ★从零网络自检到 20 分钟全量的六层测试梯度：全量 / 分批部分 / 单频道单列表 / 单功能分步（token、sign、现签、现取、UA）/ addon 端到端，含请求量估算、产物验收与 403 五层判读矩阵。
15. **[README-cnav-probe · 探针机制与参数详解](README-cnav-probe.md)** —— `src/cnav-probe.js` 的完整机制说明：一条请求一条 curl、采集深度与 `--channel` 单频道最小集、播放校验与 403 五层根因、认证时效、`--export` / `--export-only` 六产物、`--auth-refresh` 轻量刷新与 IPTV 规范、定时刷新现状。
16. **[16 · 播放地址真实有效期与刷新机制](docs/15-播放地址真实有效期与刷新机制.md)** —— ★VOD sign 无时效（3 天前旧地址仍 206，此条已被 12-24 变更推翻）、腾讯云 CSS 签发 +1h、gehua 首字段 = 请求 +1800s、第三方直链不随更新刷新；回答「每一次更新都能重新刷新有效期吗」，附 `tools/analyze-ttl.py` 离线复核与现有标注偏差清单。
17. **[17 · 点播 403 根因与 CDN 鉴权变更](docs/16-点播403根因与CDN鉴权变更.md)** —— ★`no url arg auth_key` 的证据链、影响范围、A 型私钥不可伪造、导出前探测；修复路径见 19，附 `tools/diagnose-vod-auth.py`。
18. **[18 · App 真实拉流抓包复核](docs/17-App真实拉流抓包复核-2026-12-24.md)** —— iOS App API 层响应统计、形态 A 落库字段与私钥反推；「无换取链路」结论已被 19 修正；附 `tools/analyze-har-auth.py`。
19. **[19 · 点播 auth_key 现取 302 修复路径](docs/18-点播auth_key现取302修复路径.md)** —— ★★播放器抓包证明存量内容可播；B.9 现取 302 通道、两种 `auth_key` 形态、TTL 4h / LD·SD·HD 档位；**修复已内建进 `cnav-probe.js --export` 与 workflow**，`tools/refresh-vod-auth.py` 为独立批量工具。
20. **[20 · 刷新分层与轻量认证刷新](docs/19-刷新分层与轻量认证刷新.md)** —— ★★「streamUrl 格式固定、高频只需更新认证」的落地方案：全量 `--export` 实测约 100 分钟 vs `--auth-refresh` 全量 9678 个 videoId 仅 **61.7 秒**；403 归因（34 条 `no url arg auth_key`、41 条直播主因缺官方 Referer，见 21）、209 频道被误杀到 68 条、workflow 分层调度与 80% 覆盖率闸门。
21. **[21 · 直播 403 真正根因：官方防盗链 Referer](docs/20-直播403根因-官方Referer防盗链.md)** —— ★★定位「官方客户端正常、探针 403」的主因：4K/地方台 CDN 的 m3u8 与 ts 分片只认 `Referer: https://api.chinaaudiovisual.cn/`；单变量对照（无 Referer 403 / 官方 Referer 200）+ 探针校验、`#EXTVLCOPT:http-referrer` 导出、addon `proxyHeaders` 三处注入，东方 4K 实测 403→200。

---

## 合规声明

本项目对接口的还原与验证用于**协议兼容性研究与安全评估**。文中已指出该认证机制的实际防护价值接近零（弱密钥、不绑设备/IP、`signFile` 无时间窗、token 可无限申请；API sign 头仅有 30 分钟时间窗），可作为厂商侧安全整改输入。请勿用于绕过鉴权、批量爬取或任何未经授权的访问。
