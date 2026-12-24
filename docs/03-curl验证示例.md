# 03 · curl 请求验证示例

> 本文给出**可直接复制到命令行**的 curl 示例，覆盖：各业务接口、直播/点播播放地址、认证签发与探测、失败对照实验。
> 示例参数来自 2026-12-11 抓包。**带时间窗的字段（`auth_key`、`txTime`、vod `?sign=`、`token` 会话）可能已失效**，失效时按 [02-认证体系](02-认证体系-从分析到实现.md) 重新生成或换取。
> 全量可运行脚本：`examples/curl-all-full.sh`（776 条 curl，按用途编号去重）；样本脚本：`examples/curl-sample.sh`。

---

## 0. 准备工作：现生成 token 与 sign

每次调试前先拿新 token（游客态，权限等同登录态）：

```bash
# ① 用 cn_sign.py 生成 getVisitor 的空参 sign，申请游客 token
SIGN=$(python3 src/cn_sign.py --api 'https://api.chinaaudiovisual.cn/web/user/getVisitor' '')
curl -sS -X POST 'https://api.chinaaudiovisual.cn/web/user/getVisitor' \
  -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' \
  -H 'Accept: */*' -H 'headers: 1.1.3' -H "sign: $SIGN"
# → {"code":0,"success":true,"data":{"token":"<44位>","id":...,"userRank":99}}
```

把返回的 token 记到 shell 变量（注意值里的 `+ / =` 交给脚本编码，curl 里手填要用 URL 编码 `%2B %2F %3D`）：

```bash
TOKEN_RAW='<上一步返回的 token 原值>'
TOKEN=$(python3 -c "import urllib.parse,sys;print(urllib.parse.quote(sys.argv[1],safe=''))" "$TOKEN_RAW")
```

> 更省事的方式：直接用 `src/cnav_probe.py visitor` 自动申请并落盘，或 `src/cnav-probe.js --verify-only` 自检认证链路。

---

## 1. 认证接口

### 1.1 签发 token（无 token）

```bash
SIGN=$(python3 src/cn_sign.py --api 'https://api.chinaaudiovisual.cn/web/user/getVisitor' '')
curl -sS -X POST 'https://api.chinaaudiovisual.cn/web/user/getVisitor' \
  -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' \
  -H 'Accept: */*' -H 'headers: 1.1.3' -H "sign: $SIGN"
```

### 1.2 token 探活

```bash
P='token='"$TOKEN"'&type=2&version=1.1.3'
SIGN=$(python3 src/cn_sign.py --api 'https://api.chinaaudiovisual.cn/version/getNewsVersion' "$P")
curl -sS -X POST 'https://api.chinaaudiovisual.cn/version/getNewsVersion' \
  -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' \
  -H 'Accept: */*' -H 'headers: 1.1.3' -H "sign: $SIGN" --data-raw "$P"
# → {"code":0,"success":true,"data":null}
```

---

## 2. 业务接口（统一模板）

模板：

```bash
URL='https://api.chinaaudiovisual.cn/<模块>/<方法>'
P='<参数按 key 升序，值 URL 编码>&token='"$TOKEN"
SIGN=$(python3 src/cn_sign.py --api "$URL" "$P")
curl -sS -X POST "$URL" \
  -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' \
  -H 'Accept: */*' -H 'headers: 1.1.3' -H "sign: $SIGN" --data-raw "$P"
```

### 2.1 栏目树 `/column/getAllList`

```bash
P="pid=0&section=1&token=$TOKEN"
SIGN=$(python3 src/cn_sign.py --api 'https://api.chinaaudiovisual.cn/column/getAllList' "$P")
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getAllList' \
  -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' \
  -H 'Accept: */*' -H 'headers: 1.1.3' -H "sign: $SIGN" --data-raw "$P"
# → {"code":0,"success":true,"data":[{id,pid,title,section,type,...}, ...]}
```

### 2.2 栏目分页 `/column/getColumnAllPager`

```bash
P="columnId=36&cursor=0&size=18&token=$TOKEN"
SIGN=$(python3 src/cn_sign.py --api 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' "$P")
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' \
  -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' \
  -H 'Accept: */*' -H 'headers: 1.1.3' -H "sign: $SIGN" --data-raw "$P"
```

### 2.3 专题分页 `/subject/getSubjectPager`

```bash
P="cursor=0&size=18&subjectId=14406&token=$TOKEN"
SIGN=$(python3 src/cn_sign.py --api 'https://api.chinaaudiovisual.cn/subject/getSubjectPager' "$P")
curl -sS -X POST 'https://api.chinaaudiovisual.cn/subject/getSubjectPager' \
  -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' \
  -H 'Accept: */*' -H 'headers: 1.1.3' -H "sign: $SIGN" --data-raw "$P"
```

### 2.4 剧集清单 `/mediaasset/load`

```bash
P="id=51736&token=$TOKEN"
SIGN=$(python3 src/cn_sign.py --api 'https://api.chinaaudiovisual.cn/mediaasset/load' "$P")
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' \
  -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' \
  -H 'Accept: */*' -H 'headers: 1.1.3' -H "sign: $SIGN" --data-raw "$P"
```

### 2.5 数据字典 `/dictionary/getList`（免 token）

```bash
curl -sS 'https://api.chinaaudiovisual.cn/dictionary/getList?version=1.1.4' \
  -H 'version: 1.1.4'
# → {"code":0,"data":[...],"success":true}
```

---

## 3. 播放地址验证

### 3.1 直播 · 自家调度 `/storage/geHuaLive`（第 1 跳，返回 m3u8）

```bash
SIGN=$(python3 src/cn_sign.py --file geHuaLive)
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=27748' \
  -H 'User-Agent: cnav-probe/2.0 (+node)' -H "sign: $SIGN"
# → #EXTM3U ... ipcdn,CCTV1SD_1200K/299/500/671.ts?auth_key=...
```

### 3.1.2 第 2 跳 · gehua CDN 分片（关键是保留 `ipcdn,`）

```bash
# URL 必须原样保留 m3u8 里的 ipcdn, 前缀，auth_key 用 m3u8 给的原值
curl -sS -L -X GET \
  'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,CCTV1SD_1200K/299/500/671.ts?auth_key=1797005892-0-0-8f09be637b946250c296119782270a20' \
  -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047' \
  -o /dev/null -w '%{http_code} %{content_type} %{size_download}\n'
# → 206 video/mp2t（剥掉 ipcdn, 会 403）
```

### 3.2 点播直连 vod（query sign）

```bash
# 把 <末段文件名> 换成 playInfos[].playURL 的末段
VODFILE='9455e75ecc164c639e44a9909e3a38a1-8e2e4f2d890a5e536eef85c474110b14-hd.mp4'
# 生成 vod sign（明文 {"time","ip":"","vodFile":"<末段>"}），再 URL 编码塞进 query
VSIGN_RAW=$(python3 src/cn_sign.py --vod "$VODFILE" '')
VSIGN=$(python3 -c "import urllib.parse,sys;print(urllib.parse.quote(sys.argv[1],safe=''))" "$VSIGN_RAW")
curl -sS -L -X GET \
  "https://vod.chinaaudiovisual.cn/a06f3aa8539171efb6d41776b3ce0102/${VODFILE}?sign=${VSIGN}" \
  -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' \
  -o /dev/null -w '%{http_code} %{content_type}\n'
# → 206 + ftypisom
```

> 现成的完整 vod curl（含已编码的正确 sign）见 `examples/curl-all-full.sh` 中 `[⑧ 播放 · 直连] vod 直连探测` 段，可直接复制复跑。
>
> ⚠️ **2026-12-24 起**：以上是 12-17 的历史 `?sign=` 形态，CDN 启用 `auth_key` 后会返回
> `403 · x-tengine-error: denied by req auth: no url arg auth_key`。当前请经 §3.3 的 B.9 现取 302 换可播地址
> （`python3 tools/refresh-vod-auth.py --url '<裸 vod 地址>'`，或 `node src/cnav-probe.js --export /tmp/vod --quiet`）；
> 根因见 [16](16-点播403根因与CDN鉴权变更.md)，证据链见 [18](18-点播auth_key现取302修复路径.md)。

### 3.3 点播镜像 `/storage/video/<id>.mp4`（12-24 起 = auth_key 现取 302）

```bash
# 不带 -L：只看 302 的 Location（现签 auth_key，TTL 4h）
curl -sS -i -X GET \
  -H "sign: $(python3 src/cn_sign.py --file 467e2df6ba5240f2b4220d45682ae69a.mp4)" \
  -H 'User-Agent: aliplayer(appv=1.1.3(1)&av=7.2.0&av2=7.2.0_44961375&os=iOS&ov=16.2&dm=iPhone15,3)' \
  -H 'Range: bytes=0-1023' \
  'https://api.chinaaudiovisual.cn/storage/video/467e2df6ba5240f2b4220d45682ae69a.mp4?definition=HD'
# → 302 · location: https://vod.chinaaudiovisual.cn/...-hd.mp4?auth_key=<到期时刻>-0-0-<md5>

# 加 -L 跟随现签地址（Range 只取 1KB）
curl -sS -L -X GET -o /dev/null -w '%{http_code} %{content_type}\n' \
  -H "sign: $(python3 src/cn_sign.py --file 467e2df6ba5240f2b4220d45682ae69a.mp4)" \
  -H 'Range: bytes=0-1023' \
  'https://api.chinaaudiovisual.cn/storage/video/467e2df6ba5240f2b4220d45682ae69a.mp4?definition=HD'
# → 206 video/mp4（x-oss-cdn-auth: success）
```

> 12-17 及以前该接口直接返回 `206 Partial Content`；12-24 起 CDN 强制 `auth_key`，改为 302 现签（TTL 14400s = 4h）。
> `sign` 头**必需**（不带 → 403），`?definition=LD/SD/HD` 可选档（默认 SD），设备头非必需。全站 `/storage/*` 图片也是同一现签层。

---

## 4. 失败对照实验（定位 403）

### 4.1 路径变体：`ipcdn,` 前缀

同一 `auth_key`，两种写法对照（结论：必须保留 `ipcdn,`）：

```bash
# ✅ 正确：保留 ipcdn,
curl -sS -o /dev/null -w '%{http_code}\n' \
 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,CCTV1SD_1200K/299/499/859.ts?auth_key=1797001010-0-0-d6983986ff836f923d31127cdba18af5'
# 200 / 206

# ❌ 错误：剥掉前缀
curl -sS -o /dev/null -w '%{http_code}\n' \
 'http://audiovisual.vsd.gehua.net.cn/live/CCTV1SD_1200K/299/499/859.ts?auth_key=1797001010-0-0-d6983986ff836f923d31127cdba18af5'
# 403
```

### 4.2 UA 黑名单对照

```bash
URL='https://api.chinaaudiovisual.cn/storage/geHuaLive?code=27748'
SG=$(python3 src/cn_sign.py --file geHuaLive)

# ✅ 白名单 UA
curl -sS -o /dev/null -w 'probe=%{http_code}\n' "$URL" -H "sign: $SG" -H 'User-Agent: cnav-probe/2.0 (+node)'

# ❌ 浏览器 UA → 命中 UA ACL 黑名单
curl -sS -o /dev/null -w 'app=%{http_code}\n' "$URL" \
  -H "sign: $SG" \
  -H 'User-Agent: Mozilla/5.0 (Linux; Android 13; wv) AppleWebKit/537.36 Chrome/116.0.0.0 Mobile Safari/537.36'
# probe=200  app=403  → 错误页含 "denied by UA ACL = blacklist"
```

> 一键复现：`node src/cnav-probe.js --boards 总台频道 --limit 3 --play-ua app`（默认 `--play-ua probe`）。

### 4.3 服务端双问号修正

```bash
# ❌ 服务端返回的地址含两个 ?，直接请求 500
curl -sS -o /dev/null -w '%{http_code}\n' '...geHuaLive?code=27744?txSecret=...'
# ✅ 第二个 ? 改 & 后正常
curl -sS -o /dev/null -w '%{http_code}\n' '...geHuaLive?code=27744&txSecret=...'
```

---

## 5. 批量验证脚本用法

```bash
# 全量 curl（776 条，二进制媒体会输出到 stdout，建议加 -o /dev/null -w）
bash examples/curl-all-full.sh | head

# 只看状态码（改造示例）
sed "s#curl -sS#curl -sS -o /dev/null -w '%{http_code} %{content_type}\\n'#" \
  examples/curl-sample.sh | bash | head
```

脚本头部自带用途编号注释（如 `# 0013. [⑦ 播放 · HLS] 直播 HLS 第 1 跳`），便于定位。

---

## 6. 验证清单（checklist）

| 目标 | 期望 | 命令 |
| --- | --- | --- |
| 签名自测通过 | 3/3 | `python3 src/cn_sign.py --test` |
| 脚本自检（离线） | 签名/curl 生成一致 | `node src/cnav-probe.js --selftest` |
| 认证链路 | token 可用 + 签发兜底 | `node src/cnav-probe.js --verify-only` |
| 单板块冒烟 | 列表+播放 | `node src/cnav-probe.js --boards 总台频道 --limit 3` |
| 全量基线 | 776 请求 | `node src/cnav-probe.js --all --json out.json --curl-out reqs.sh` |
| 导出本地播放列表（分组） | live + 分组 vod + groups | `node src/cnav-probe.js --export out` |

---

## 7. 导出本地播放列表（`--export`）

巡检结束后用 `--export <dir>` 把地址写成标准 m3u8，VLC / mpv / PotPlayer / IPTVChecker 直接打开即可本地播放测试：

```bash
node src/cnav-probe.js --export out
# → out/live.m3u8  out/vod.m3u8  out/vod-tv.m3u8  out/vod-movie.m3u8  out/groups.txt  out/说明.txt
```

| 文件 | 内容 | 分组 / URL 形态 |
| --- | --- | --- |
| `live.m3u8` | 实测可播直播频道 | **完整 m3u8 直链**（跟随 302 后的 CDN m3u8，认证内嵌 URL），可持续播放 |
| `vod.m3u8` | **全量**影视（约 1 万条，推荐） | `vod...mp4?sign=` 直链；`#EXTGRP:` 按「电视剧/剧名」「电影/栏目」分组 |
| `vod-tv.m3u8` | 电视剧子集 | 按剧名分组，多集合并 |
| `vod-movie.m3u8` | 电影 + 栏目子集 | 按栏目分组 |
| `groups.txt` | 分组清单 | 组名 → 条数 → 代表标题 |

**影视分组依据**：采集时把服务端原生元数据写进 addrs（`vk`=kind、`vg`=group/剧名、`vb`=栏目名）。`exportPlaylists()` 据此把电视剧按剧名归组（多集归入同一 `#EXTGRP:电视剧/<剧名>`），电影/纪录片按所属栏目归组。分组写成标准 `#EXTGRP:` 标签，IPTVChecker 导出 CSV 的 `Group Name` 列会据此显示分组（不再是 `Unknown Group`）。

**直播一律导出完整 m3u8，不再导出 ts 分片**：`storage/geHuaLive?code=xxx` 带 sign 请求头会 302 跳到完整 CDN m3u8（`auth_key` 内嵌 URL），脚本记录 `masterUrl` 供导出；播放器拉它自己取最新分片，不会因 HLS 窗口滚动而 404。

**文件头时效 + UA 验证**：每个列表头部写 `生成时间` 与 `预计失效时间`（剔除陈旧/超长异常值后取主流最早者）；`live.m3u8` 头部另写明 UA 限制、已验证可播/被拒 UA 清单与 aptv 配置方法。**自动续期**：`.github/workflows/update-playlists.yml` 每小时 11/41 分两次错峰跑**轻量认证刷新**
（`--auth-refresh`，只换 `auth_key`，几分钟）并提交，每周日一次**全量重采** `--export`；
刷新分层见 [docs/19](19-刷新分层与轻量认证刷新.md)。

**限制**（详见 [02 · §5 CDN 防盗链](02-认证体系-从分析到实现.md) 与 [05 · 直播 403 诊断](05-直播403诊断与App抓包协作.md)）：
1. **时效**：auth_key / sign 过期返回 403，重跑 `--export`（或等 workflow）。
2. **UA 子串黑名单（已实证解决）**：gehua CDN 对 UA 大小写不敏感子串匹配——含 `mozilla`/`chrome`/`lavf`/`go-http-client`/`tivimate` 即 403（IPTVChecker 默认 TiviMate、ffmpeg 默认 Lavf 都中招，本轮 43 条）；其余放行。**实测 28 个 UA：21 可用**（aliplayer 变体、VLC、mpv、PotPlayer、curl、wget、ffmpeg/ffprobe 不带 Lavf、okhttp、java、空 UA…）、7 被拒。**用户已在 aptv 配置 UA 后成功播放**。推荐值（App 抓包原值，200）：`aliplayer(appv=1.1.3(1)&av=7.2.0&av2=7.2.0_44961375&os=iOS&ov=16.2&dm=iPhone15,3)` 或 `VLC/3.0.20`。限制在 CDN 服务端、不在 APK——APK 里是阿里云播放器 SDK 拼出的 aliplayer UA。完整清单见 docs/05。
3. **镜像需请求头**：`storage/video` 镜像的 `sign` 在请求头，标 `#EXTVLCOPT:http-header=sign:`，个别播放器不支持——vod 直链才是主力。

沙箱无 GUI 播放器，验证方式为 `curl + VLC UA` 拉首块：直播 `200 m3u8`、点播 `206 video/mp4`，魔数正确即视为可播。

沙箱无 GUI 播放器，验证方式为 `curl + VLC UA` 拉首块：直播 `206 video/mp2t`、点播 `206 video/mp4`，魔数正确即视为可播。

---

## 播放列表 vs 请求时现签（Stremio addon）

上面 `--export` 导出的 `out/*.m3u8` 是**快照**，auth_key/sign 会过期。若要在点播时现签（不过期），`stremio/` addon 用同样的 curl 原理做两件事：

```bash
# 直播：点播时现调调度接口，拿带新 auth_key 的直链（只需 sign 头，不要 token）
SIGN=$(python3 src/cn_sign.py --file geHuaLive)
curl -sS -L 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=27748' \
  -H 'User-Agent: VLC/3.0.20' -H "sign: $SIGN" -H 'version: 1.1.4'
# → 302 → http://audiovisual.vsd.gehua.net.cn/live/CCTV1HD_1200.m3u8?...auth_key=<新时刻>

# 影视（12-24 起）：拿 baseUrl 提取 videoId，经 B.9 现取 302 换 auth_key
python3 tools/refresh-vod-auth.py --url '<裸 vod 地址>' --definition HD   # → 302 Location 里的现签 auth_key
# 12-24 前是纯本地现算 ?sign=（python3 src/cn_sign.py --vod '<末段>'），该形态现在一律 403
```

addon 把这两个结果作为 Stremio `stream` 返回给播放器，播放器从自己 IP 拉流。出口 IP 实测与部署见 [07-Stremio-Addon-现签方案](07-Stremio-Addon-现签方案.md)，实现见 [stremio/README.md](../stremio/README.md)。
