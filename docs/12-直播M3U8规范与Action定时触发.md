# 12 · 直播 M3U8 的 IPTV 规范改造与 Action 定时触发修复

## 一、直播 m3u8 改为 IPTV 规范格式

### 1.1 旧格式的问题

旧 `out/live.m3u8` 用简化写法，缺少 IPTV 播放器（IPTVChecker / aptv / Tivimate / Perfect Player）识别节目单与台标所需的标准属性：

```
#EXTM3U
#EXTINF:-1,超高清频道 · 江苏卫视4K超高清
http://.../jsws4kpro.m3u8?...
```

- 无 `x-tvg-url`：播放器不知道 EPG 节目单地址，无法显示节目指南。
- 无 `tvg-id / tvg-name / tvg-logo / group-title`：EPG 无法按频道 ID 对齐、无台标、无分组。

### 1.2 新格式（已实现）

```
#EXTM3U x-tvg-url="https://epg.112114.xyz/pp.xml"
# ── 请求头要求（见文件头注释，逐条流已注入 UA）──
#EXTGRP:超高清频道
#EXTVLCOPT:http-user-agent=VLC/3.0.20 LibVLC/3.0.20
#EXTINF:-1 tvg-id="江苏卫视" tvg-name="江苏卫视4K超高清" tvg-logo="https://api.chinaaudiovisual.cn/storage/600*600*d976...png" group-title="超高清频道",江苏卫视4K超高清
https://zjcn-live-play-encrypted.jstv.com/4klive/jsws4kpro.m3u8?txSecret=...
```

| 属性 | 取值来源 | 说明 |
| --- | --- | --- |
| `x-tvg-url` | `EPG_URL` 常量（`CNAV_EPG_URL` 可覆盖） | 标准 XMLTV 节目单地址；当前默认公开源 `https://epg.112114.xyz/pp.xml` |
| `tvg-id` | 底层 `addrs[].note` 的 `code`，无 code 时用规范化频道名 | EPG 对齐用的频道唯一 ID |
| `tvg-name` | 去掉 board 前缀的纯频道名 | 显示名 |
| `tvg-logo` | `addrs[].note` 里的封面 URL / `live-logos.json` | 台标（200 个，132 频道全覆盖） |
| `group-title` | 频道所属板块（超高清频道/地面频道/…） | 分组筛选，同时输出标准 `#EXTGRP:` |
| `#EXTVLCOPT:http-user-agent` | `PLAYER_UA`（`CNAV_PLAYER_UA` 可覆盖，默认 `VLC/3.0.20 LibVLC/3.0.20`） | 逐条流注入白名单 UA，自动过 gehua CDN 的 Tengine UA ACL |

### 1.3 请求头要求在文件头注释中说明

`live.m3u8` 头部新增专门段落，明确写出：

- 每条流已通过 `#EXTVLCOPT:http-user-agent=...` 注入白名单 UA；
- gehua CDN 的 UA ACL 子串黑名单规则（含 `mozilla/chrome/lavf/go-http-client/tivimate` 即 403）；
- 鉴权参数内嵌在流地址里（sign / auth_key，短时效），过期表现 403，重跑刷新。

原有的详细 UA 白/黑名单说明、时效口径说明均保留。

### 1.4 两处实现（格式一致）

1. **`src/cnav-probe.js --export`**（权威路径）：导出时直接按新规范生成，EPG/UA 可用环境变量覆盖。完整探测约 20 分钟，Action 走此路径。
2. **`src/upgrade-live-format.js`**（离线升级）：对已导出但未带属性的历史文件就地升级格式，保留最新流地址，秒级完成。
   ```bash
   node src/upgrade-live-format.js                 # 升级 out/live.m3u8
   CNAV_EPG_URL="https://你的EPG.xml" node src/upgrade-live-format.js
   ```

> EPG 说明：`x-tvg-url` 默认用公开源 `epg.112114.xyz`。若你有自建/更稳定的 EPG，用 `CNAV_EPG_URL` 覆盖；置空则不输出该属性。EPG 里的频道 ID 未必与 `tvg-id` 完全一致，部分播放器需手动映射。

---

## 二、Action 定时触发不稳定的根因与修复

### 2.1 现象

`定时刷新播放列表 (out/)` 的自动触发（`Scheduled`）偶尔发生，多数时候要手动（`Manually run by fqw000`）。运行历史里 Scheduled 只有零星几次，且时间点不规律（07:50 / 14:27），远少于 cron 配置的预期。

### 2.2 根因（GitHub 官方明确说明）

GitHub Docs《Events that trigger workflows》原文：

> The `schedule` event can be delayed during periods of high loads of GitHub Actions workflow runs. High load times include the start of every hour. If the load is sufficiently high enough, some queued jobs may be dropped. To decrease the chance of delay, schedule your workflow to run at a different time of the hour.

要点：

1. **`schedule` 是「尽力而为」，不保证准时**：高负载（尤其整点）会延迟，负载过高时排队任务直接被丢弃。这是平台机制，不是本项目的 bug。
2. 原 cron 只有一个时间点 `18 */2 * * *`（每 2 小时一次），一旦某次被丢就要空等 2 小时，命中率低。
3. 计划任务只在默认分支（`main`）的最新 commit 上运行——本项目已满足（workflow 在 main）。
4. 公开仓库 60 天无活动会自动禁用计划任务——本项目持续有 commit，不触发此条。

用户看到的 Scheduled 时间（07:50 / 14:27）与配置的 `:18` 不符，正是 GitHub 延迟触发的典型表现。

### 2.3 已做的修复（`.github/workflows/update-playlists.yml`）

1. **多个错峰时间点**：由单一 `18 */2` 改为每小时 2 个点 `11 * * * *` + `41 * * * *`（UTC，即北京时间每小时的第 11、41 分）。
   - 命中率大幅提升：某点被丢，另一补上；
   - 两点间隔 30 分钟 > 单次运行时长（约 20 分钟），不会因 `concurrency`（`cancel-in-progress: false`）大量排队。
   - 均避开整点高峰。
2. **新增 `repository_dispatch` 触发器**：`types: [refresh-playlists, refresh-playlists-full]`，
   前者走轻量认证刷新、后者走全量重采，作为外部定时兜底入口。
3. **刷新分层（2026-12-24）**：`11`/`41` 两个错峰点现跑 `--auth-refresh out`（只换 `auth_key`，几分钟，
   全量 9678 个 videoId 实测 61.7s），每周日 `23 3 * * 0` 跑一次 `--export` 全量重采；
   `workflow_dispatch` 可用 `mode=light|full` 手动指定，`timeout-minutes` 提到 180 给全量留余量。
   详见 [docs/19](19-刷新分层与轻量认证刷新.md)。

### 2.4 彻底可靠的兜底（可选，需你配置）

GitHub 自带 `schedule` 无法 100% 保证。若要稳定触发，用外部免费 cron 服务（如 [cron-job.org](https://cron-job.org)）每 30~60 分钟打一次 `repository_dispatch`，这才是准时的关键。

**① 生成一个有 repo 权限的 PAT**（fine-grained，勾选 Contents: read/write）。

**② 在 cron-job.org 建定时任务**：

- URL：
  ```
  POST https://api.github.com/repos/fqw000/chinaAudioVisual/dispatches
  ```
- Headers：
  ```
  Authorization: Bearer <你的PAT>
  Accept: application/vnd.github+json
  X-GitHub-Api-Version: 2022-11-28
  ```
- Body：
  ```json
  {"event_type":"refresh-playlists"}
  ```
- 频率：每 30~60 分钟。

或用 curl 验证一次：

```bash
curl -sS -X POST 'https://api.github.com/repos/fqw000/chinaAudioVisual/dispatches' \
  -H 'Authorization: Bearer <你的PAT>' \
  -H 'Accept: application/vnd.github+json' \
  -H 'X-GitHub-Api-Version: 2022-11-28' \
  --data '{"event_type":"refresh-playlists"}'
```

返回 `204` 即触发成功。PAT 不要写进仓库/workflow，只在外部 cron 服务里配置。

### 2.5 如何判断真过期

不管触发是否准时，播放列表的认证参数都是短时效的。判断依据始终是**文件头「预计失效时间」**，遇 403 即刷新（手动触发或等下一次自动）。相关背景见 [docs/06](06-认证时效与免刷新机制.md)、[docs/10](10-直播现取403根因与UA真相.md)。
