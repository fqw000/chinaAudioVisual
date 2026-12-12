#!/bin/sh
# cnav-probe 2026-12-11T15:48:29.377Z
# 共 67 条（原始 71 条，已去重）
# 媒体类请求会输出二进制，只看状态可自行加： -o /dev/null -w '%{http_code} %{content_type}\n'

# 0001. [② token 校验] token 有效性校验
curl -sS -X POST 'https://api.chinaaudiovisual.cn/version/getNewsVersion' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: bbX03s/V6/RzxGK5QFMUogmvb2rjkQFf6TcMNT1ZC1gBZSoJ7pY5cng0ICYi46R3tFGi7wQptScZ2NbJ4kloQCnpmZA46J5mfKyuzGmfxOu2ABKb0b6fg6sdzSyXf8EjcjxeMpeX5+K0BFdxaTKVk6tqSJ3jvQ4dWyKkkd7DSQP2Nl+JaOG3sKjRqvjVZLX4UZ/CZ7MdvdMh2x2bA+FyRZCtNYJ/TXIgiRCh+gPrAr6VmIu3lbd00AGB5Vnz30mL' --data-raw 'token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D&type=2&version=1.1.3'

# 0002. [① token 签发] 签发兜底探测
curl -sS -X POST 'https://api.chinaaudiovisual.cn/web/user/getVisitor' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: GoleaazHfC4uTytsktu3Gw/okp5t/3tKti6y8QAWbEhahPkEcAvIsKBEyOIXtEoGCug4VUBCvApLmmVzEoeIs/vnrcpIghw2O/ZDuJXcdDKfGCXoLgQsDhyzwRTU1XhG3JW3IxipMLijHZvNdQG2FQ=='

# 0003. [③ 栏目树] 栏目树 pid=0 section=1
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getAllList' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: ScOUjp29+lJzVtydHCQE8tbfM1JBoaY6Y7LwiRB4mYQJr29q45EBX+k3DDU9WQtYAWUqCe6WOXJ4NCAmIuOkd7RRou8EKbUnGdjWyeJJaEAqZsk/tuu6rDip6u0jLbAfBl72Q4Y+qRh8BsCDU1b4yKagu656lRRIThST0GF5IjctaFUkNp1MK3WoUVifgQBSfqET/6dQ6FIlp2fzOTzhnVmrrBXM3tgzwPaGeeZdLbg=' --data-raw 'pid=0&section=1&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0004. [③ 栏目树] 栏目树 pid=0 section=2
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getAllList' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: ScOUjp29+lJzVtydHCQE8uFh/8C96w42XzMm5dyvPeQJr29q45EBX+k3DDU9WQtYAWUqCe6WOXJ4NCAmIuOkd7RRou8EKbUnGdjWyeJJaEAqZsk/tuu6rDip6u0jLbAfomv5QVX8DKeQ8Avtt6T+iKagu656lRRIThST0GF5IjctaFUkNp1MK3WoUVifgQBSfqET/6dQ6FIlp2fzOTzhnVmrrBXM3tgzwPaGeeZdLbg=' --data-raw 'pid=0&section=2&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0005. [③ 栏目树] 栏目树 pid=0 section=3
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getAllList' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: ScOUjp29+lJzVtydHCQE8iJMkXEeTBqIV9ZSd33pnkcJr29q45EBX+k3DDU9WQtYAWUqCe6WOXJ4NCAmIuOkd7RRou8EKbUnGdjWyeJJaEAqZsk/tuu6rDip6u0jLbAf0vlJtoS+3xEgR0b8O6tN+qagu656lRRIThST0GF5IjctaFUkNp1MK3WoUVifgQBSfqET/6dQ6FIlp2fzOTzhnVmrrBXM3tgzwPaGeeZdLbg=' --data-raw 'pid=0&section=3&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0006. [③ 栏目树] 栏目树 pid=32 section=1
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getAllList' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: nP0z9wOXtTlabIu1XfLMg8waHjksUD28UihjCMZeHSbQ53As2SgBHd26XrQctAUxGJF9DJQXWZgXMoCPq5LiPm7QgYoICP46PqoINr6kgHlMVD/+d/Z/x/BXvZNY3y9P9xvaec4iqLTUUXhz40OcfKqslFjcG6wMYV8Nl5lvu4zNY3dpfNMFv9u/dP8aukceAuLQnK5qYJA50NgduGPJggF3dOUqFDfXtlgFvUdEqSg=' --data-raw 'pid=32&section=1&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0007. [③ 栏目树] 栏目树 pid=32 section=2
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getAllList' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: nP0z9wOXtTlabIu1XfLMgxPUimtDEp+SCCOc6SfI+tXQ53As2SgBHd26XrQctAUxGJF9DJQXWZgXMoCPq5LiPm7QgYoICP46PqoINr6kgHlMVD/+d/Z/x/BXvZNY3y9PtgbsH+a6q1+b9I5oTt9dYqqslFjcG6wMYV8Nl5lvu4zNY3dpfNMFv9u/dP8aukceAuLQnK5qYJA50NgduGPJggF3dOUqFDfXtlgFvUdEqSg=' --data-raw 'pid=32&section=2&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0008. [③ 栏目树] 栏目树 pid=50 section=1
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getAllList' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: gapev/nwvsaoGs6PFG3ATYaVU3MqH1Dfil/Nb6nz19TQ53As2SgBHd26XrQctAUxGJF9DJQXWZgXMoCPq5LiPm7QgYoICP46PqoINr6kgHlMVD/+d/Z/x/BXvZNY3y9Pi68SsL3HziZ/Mr386xL9eKqslFjcG6wMYV8Nl5lvu4zNY3dpfNMFv9u/dP8aukceAuLQnK5qYJA50NgduGPJggF3dOUqFDfXtlgFvUdEqSg=' --data-raw 'pid=50&section=1&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0009. [③ 栏目树] 栏目树 pid=50 section=2
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getAllList' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: gapev/nwvsaoGs6PFG3ATXQosTCT/7x/r/+sWiA1soPQ53As2SgBHd26XrQctAUxGJF9DJQXWZgXMoCPq5LiPm7QgYoICP46PqoINr6kgHlMVD/+d/Z/x/BXvZNY3y9PoHMYMe5+KmNfEN+GOui4wKqslFjcG6wMYV8Nl5lvu4zNY3dpfNMFv9u/dP8aukceAuLQnK5qYJA50NgduGPJggF3dOUqFDfXtlgFvUdEqSg=' --data-raw 'pid=50&section=2&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0010. [③ 栏目树] 栏目树 pid=50 section=3
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getAllList' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: gapev/nwvsaoGs6PFG3ATZrdKgt48fZ4EP3JBi1DvDfQ53As2SgBHd26XrQctAUxGJF9DJQXWZgXMoCPq5LiPm7QgYoICP46PqoINr6kgHlMVD/+d/Z/x/BXvZNY3y9Py1mCyIsj2I5rQsjGdd4ryqqslFjcG6wMYV8Nl5lvu4zNY3dpfNMFv9u/dP8aukceAuLQnK5qYJA50NgduGPJggF3dOUqFDfXtlgFvUdEqSg=' --data-raw 'pid=50&section=3&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0011. [⑤ 专题发现] 专题发现 · 光影岁月
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j/rkmqv+V6UzDoY9L/ZAP+zWwvBkoy99dGLdvrOEtrcSplllrxvjPkvCxWjX1yZHir6YzrSymXQ1FfS0SAUWJ+a8RM9JfoZZGxJkXTqwA9HgI3AKBSfLhVjLhk92VyTJhLgsLhmVSuHTursphztOa0FHD/kWNn9jTripfXpqbRvrN8Uy8AD/Lm43r6CMVc1ZL3vPs9a6lc6Nu6aLz0QSl/Tm3YHxkvCsMu3LSbpDXrBv' --data-raw 'columnId=345&cursor=0&size=50&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0012. [④ 列表分页] 频道列表 · 电视台 › 总台频道  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j7+b0rAlEUNM6Djg9gb6z5GlU6TrttDjM0hwZOdF5t5+638mtyx2Kj8FR9oDcOgFyaBSAZeztc87X05eVXuup+F7OrF9PuMNyPjxazU/SVCisGMFDsZfS9B3itdch5bRRibXKsRtp10p2SZ1lD+3JTGHx8jGHdmeOXEvNQ8xWF/sju4gEl5t2pK9CCjOE8pfjznijdGXi9N5gmF9UJIe2m/Vr92WttwU3PfuTX5PA/0k' --data-raw 'columnId=36&cursor=0&size=3&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0013. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=27748' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: o4zg7tIR5DdQCXsyKFq7RAPLK0AiZ7j57EmZSgtNYHWDdJQSOrx9l649cd00XIAk'

# 0014. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,CCTV1SD_1200K/299/500/671.ts?auth_key=1797005892-0-0-8f09be637b946250c296119782270a20' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0015. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=42623' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: o4zg7tIR5DdQCXsyKFq7RNi4pmSyNR4pd4EnY0ulIFeDdJQSOrx9l649cd00XIAk'

# 0016. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,CCTV2SD_1200K/299/500/672.ts?auth_key=1797005893-0-0-652b62fa02ad321d1d7d0e20d0918459' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0017. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=42629' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: o4zg7tIR5DdQCXsyKFq7RFXFzdWdDVWliTLGWAhlCamDdJQSOrx9l649cd00XIAk'

# 0018. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,CCTV7SD_1200K/299/500/672.ts?auth_key=1797005894-0-0-8c90f794cea76d6e823e2dbeea4a1119' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0019. [④ 列表分页] 频道列表 · 电视台 › 超高清频道  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j8UFN1oh+CqNix1OoBNh0euMw7/jeIpW9IWa1eEfKKtqqdWhnsfKfkUQiNCsss67FfRS4NiOUyxWle4g/jBnJTKHXYiqB0py3EkXjA0zGEQYFq3+fMf+fQKV0Y+cwrHsyht96c/YJrea/LA57JwlIYoV1N/pIQqW/CtjyNVFEbMeFndg5JzpwnfUq9juW4pMEuxvOlMjtSxpDMQZUPDSBTcsO9hbhAFm4QLGTsrPehnf' --data-raw 'columnId=350&cursor=0&size=3&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0020. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://visual-play.v.btime.com/live/btv_shiting_s110.m3u8?txSecret=1a97f972434c3972c6e799aac7795430&txTime=6B1C294E' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0021. [⑨ 地址变体探测] UA 对照 · app · visual-play.v.btime.com
curl -sS -L -X GET 'https://visual-play.v.btime.com/live/btv_shiting_s110.m3u8?txSecret=1a97f972434c3972c6e799aac7795430&txTime=6B1C294E' -H 'User-Agent: Mozilla/5.0 (Linux; Android 13; V2227A Build/TP1A.220624.014; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/116.0.0.0 Mobile Safari/537.36'

# 0022. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://dfaudiovisual-pull.netapitest.com/smg/dtv4k08.m3u8?txSecret=2aded8d3368ae85c60f96bb6c6b2234a&txTime=6B1C294E' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0023. [⑨ 地址变体探测] UA 对照 · app · dfaudiovisual-pull.netapitest.com
curl -sS -L -X GET 'https://dfaudiovisual-pull.netapitest.com/smg/dtv4k08.m3u8?txSecret=2aded8d3368ae85c60f96bb6c6b2234a&txTime=6B1C294E' -H 'User-Agent: Mozilla/5.0 (Linux; Android 13; V2227A Build/TP1A.220624.014; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/116.0.0.0 Mobile Safari/537.36'

# 0024. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://zjcn-live-play-encrypted.jstv.com/4klive/jsws4kpro.m3u8?txSecret=50e04a184715642c81b182787bf65968&txTime=6B1C294E' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0025. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://zjcn-live-play-encrypted.jstv.com/4klive/jsws4kpro-1795840272.ts?txspiseq=10397242647790001243' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0026. [④ 列表分页] 频道列表 · 电视台 › 卫视频道  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j+TvOHHHu1CxbPMHUJzM7AmlU6TrttDjM0hwZOdF5t5+638mtyx2Kj8FR9oDcOgFyaBSAZeztc87X05eVXuup+F7OrF9PuMNyPjxazU/SVCi2hvgXkyn7WHcxXFLeInuFwDvqwJth3yRdgtNaRzvpJ+Hx8jGHdmeOXEvNQ8xWF/sju4gEl5t2pK9CCjOE8pfjznijdGXi9N5gmF9UJIe2m/Vr92WttwU3PfuTX5PA/0k' --data-raw 'columnId=33&cursor=0&size=3&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0027. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=27747' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: o4zg7tIR5DdQCXsyKFq7REzrGaMdy9Pt1mtm/DBDtzeDdJQSOrx9l649cd00XIAk'

# 0028. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,BTV1SD_1200K/299/500/673.ts?auth_key=1797005897-0-0-b8ab5dc06c5ce5c209e0d695e8127b08' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0029. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=92430' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: o4zg7tIR5DdQCXsyKFq7RJ1IKdw6ng8F6kRKA6AmLyuDdJQSOrx9l649cd00XIAk'

# 0030. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,TianJinSD_1200K/299/500/672.ts?auth_key=1797005898-0-0-f13fe209c9665d0724cf8548bfce4e42' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0031. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=20738' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: o4zg7tIR5DdQCXsyKFq7RJ5UR8S7cAK4ppAX9Ia+nA6DdJQSOrx9l649cd00XIAk'

# 0032. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn/HeBeiHD/ipcdn,HeBeiSD_1200K/299/500/672.ts?auth_key=1797005898-0-0-e908f5e7a7d921c8c34288b262f1ec0b' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0033. [④ 列表分页] 频道列表 · 电视台 › 地面频道  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j/4xrcVXYW/rhIRBolndF3ClU6TrttDjM0hwZOdF5t5+638mtyx2Kj8FR9oDcOgFyaBSAZeztc87X05eVXuup+F7OrF9PuMNyPjxazU/SVCilsTZPY6Ot44U8KX7rhR34kWot3cmQtWDaxfLopuihT2Hx8jGHdmeOXEvNQ8xWF/sju4gEl5t2pK9CCjOE8pfjznijdGXi9N5gmF9UJIe2m/Vr92WttwU3PfuTX5PA/0k' --data-raw 'columnId=35&cursor=0&size=3&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0034. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://s1.pull.hebrts.cn/a7f3/m7p3.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0035. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://s1.pull.hebrts.cn/a7f3/m7p3-598992971.ts?ctyun_app=a7f3&ctyun_stream=m7p3&ctyun_rate=1210.000' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0036. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://s1.pull.hebrts.cn/a7f3/f5q8.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0037. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://s1.pull.hebrts.cn/a7f3/f5q8-598992871.ts?ctyun_app=a7f3&ctyun_stream=f5q8&ctyun_rate=1210.000' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0038. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://s1.pull.hebrts.cn/a7f3/z1w4.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0039. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://s1.pull.hebrts.cn/a7f3/z1w4-598993001.ts?ctyun_app=a7f3&ctyun_stream=z1w4&ctyun_rate=1210.000' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0040. [④ 列表分页] 频道列表 · 电视台 › 教育台  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j9/Rv3Jazicx33RhFj9dq0GlU6TrttDjM0hwZOdF5t5+638mtyx2Kj8FR9oDcOgFyaBSAZeztc87X05eVXuup+F7OrF9PuMNyPjxazU/SVCij4vrJTXQWSiajVqrWeRlYnKUCA+wAVm/ccOnM2NPTymHx8jGHdmeOXEvNQ8xWF/sju4gEl5t2pK9CCjOE8pfjznijdGXi9N5gmF9UJIe2m/Vr92WttwU3PfuTX5PA/0k' --data-raw 'columnId=34&cursor=0&size=3&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0041. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=42634' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: o4zg7tIR5DdQCXsyKFq7RNJqUWrZwmrxINdq9rcXxy+DdJQSOrx9l649cd00XIAk'

# 0042. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,CETV1SD_1200K/299/500/673.ts?auth_key=1797005903-0-0-3ffc59f3b7003efdb910e469e52cb8cf' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0043. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=99087' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: o4zg7tIR5DdQCXsyKFq7ROAVJJy+hJfya84lKxk31yGDdJQSOrx9l649cd00XIAk'

# 0044. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,SDETV-HDX1_1200K/299/500/673.ts?auth_key=1797005903-0-0-6ea370b5ecedca7739cab67984c83e88' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0045. [④ 列表分页] 影视列表 · 光影岁月 › 流金岁月  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/subject/getSubjectPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: jzSUiKvLeYFCxhtRtSh52eOAfcpD1BaHLgSoC8MI0KXiDaQK4HAiyTuPm+2ePWKRCa9vauORAV/pNww1PVkLWAFlKgnuljlyeDQgJiLjpHe0UaLvBCm1JxnY1sniSWhAKmbJP7bruqw4qertIy2wH2xbXYAMjdfaRGSXBlWp0COmoLuuepUUSE4Uk9BheSI3LWhVJDadTCt1qFFYn4EAUi/R8hqgZgTC79TWRieYFUir98e41bIRUsRy69shZDHG' --data-raw 'cursor=0&size=3&subjectId=14406&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0046. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/a06f3aa8539171efb6d41776b3ce0102/9455e75ecc164c639e44a9909e3a38a1-8e2e4f2d890a5e536eef85c474110b14-hd.mp4?sign=o4zg7tIR5DdQCXsyKFq7RPNUMnYuX6G7CVtj5UYgCELzdq3Uk9D7%2FEywYnsEHyGyvzxjAPVSHFwEm1oNdMB3KgV3yFRzy9je62e3xcZHtm1Sr5ifS6R7%2FSfqYZHJb4PhmKqYHfDpCq0PZRmmV32l4kjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: o4zg7tIR5DdQCXsyKFq7RO2onkpXsEa8ldsl4sg/6KAscLgq8pnghbzNY43CAwcDgryBSeA6UP/FJbd8pSi/+c5LyIdhy6V4u2npV1s92RDwbAjKDeu5DKiSVDWRYR67O6H5iDLqbvne2bbHOCGdGg=='

# 0047. [④ 列表分页] 影视列表 · 光影岁月 › 儿时记忆  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/subject/getSubjectPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: jzSUiKvLeYFCxhtRtSh52eOAfcpD1BaHLgSoC8MI0KUdcvEGUH2WrdW8EVeccuy1Ca9vauORAV/pNww1PVkLWAFlKgnuljlyeDQgJiLjpHe0UaLvBCm1JxnY1sniSWhAKmbJP7bruqw4qertIy2wHw1FHYQRb4+WgPZj3jK+h2GmoLuuepUUSE4Uk9BheSI3LWhVJDadTCt1qFFYn4EAUi/R8hqgZgTC79TWRieYFUir98e41bIRUsRy69shZDHG' --data-raw 'cursor=0&size=3&subjectId=14400&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0048. [⑥ 剧集清单] 剧集清单 · 黑猫警长（电视剧 id=51736）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: vxCsyznFArOEDctsW3qpp9THtOR6sSu0Z7awpCR6nw5cRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktwFoJHOT8TUZG2dL/mst8h7/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=51736&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0049. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/58951151170d417a86849b4608880bfd/efb1bd9fabfd4a7aa1938340ac2c7a81-cb137ca6513900665ccd4bac6e26878b-hd.mp4?sign=o4zg7tIR5DdQCXsyKFq7RFe%2F81D6bR8Wbfmcuw9iUaSFjYnr6nQxYbGslcrgc607XXWxGuChDC6hL4XMTgRVnOD1UC1zxYR8oInvkqdO0fsfXJJ%2FY9IwzGs7H21MZ%2Fpi3d%2Fs%2BovuISkFeY0Vbc1Lukjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: o4zg7tIR5DdQCXsyKFq7RHOm3k96gKPU/QwLQPe6sRfBXkqUU0c2iiktmegEtyZzABPF7ssXpLc+XuCIesSB69ozsBUB7CbAbxRf+Vy3DcS/70aaipYXRNHHdZyrxisYp9d3JBqHJ8Di242MFiNmkQ=='

# 0050. [④ 列表分页] 影视列表 · 光影岁月 › 英雄儿女  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/subject/getSubjectPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: jzSUiKvLeYFCxhtRtSh52eOAfcpD1BaHLgSoC8MI0KUDxgwSk/lEnaGAdfRQl4qDCa9vauORAV/pNww1PVkLWAFlKgnuljlyeDQgJiLjpHe0UaLvBCm1JxnY1sniSWhAKmbJP7bruqw4qertIy2wH1wwKomDUqpytcTuSGAwl7umoLuuepUUSE4Uk9BheSI3LWhVJDadTCt1qFFYn4EAUi/R8hqgZgTC79TWRieYFUir98e41bIRUsRy69shZDHG' --data-raw 'cursor=0&size=3&subjectId=14419&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0051. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/90639291539471ef86ad7fb2780c0102/ac5485299905435f93063baa7c983735-a45d068c60e5d84c7e968b64789d4799-hd.mp4?sign=o4zg7tIR5DdQCXsyKFq7RH2Qd3GkUCMQYwWHJ80456qCKfkR5HvFx%2BN1DGRq2HlTrW0gsRGY1oiYVw1GOWwUAYwAvXS%2FDPSQlV1llmR5dsHq7ALRZOLE3G%2BzoGlB4ymlXQ2mVvYVQ9mRWZFWVw6lWUjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: o4zg7tIR5DdQCXsyKFq7ROBBnS3GFAQ5QDHVzTEF0/xq8FA7F+zV1YhfbuKc/JGz/vaAYd8kqaDQaEpikojZwR/NEISWMv2Md9jwpLM0RMJF/sXFLzPv1pxo/PUrkFPAbfcVK7pidapiNrWtrX1jVg=='

# 0052. [④ 列表分页] 影视列表 · 光影岁月 › 烽火岁月  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/subject/getSubjectPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: jzSUiKvLeYFCxhtRtSh52eOAfcpD1BaHLgSoC8MI0KXwNyZxUYjbDGRYZjDULY7hCa9vauORAV/pNww1PVkLWAFlKgnuljlyeDQgJiLjpHe0UaLvBCm1JxnY1sniSWhAKmbJP7bruqw4qertIy2wH1QCyZxqvXe8TFeL9mGU3B6moLuuepUUSE4Uk9BheSI3LWhVJDadTCt1qFFYn4EAUi/R8hqgZgTC79TWRieYFUir98e41bIRUsRy69shZDHG' --data-raw 'cursor=0&size=3&subjectId=14404&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0053. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/8d43c5d6235c409981552e4075d70efb/d66c712c40fc437699e0d0b3b96862e3-55933e433b6a78168248a5751d30bbe1-hd.mp4?sign=o4zg7tIR5DdQCXsyKFq7RLUR8RYEpsWAZJVmD%2F5LW%2FR3eBfiRtVe7RnMVRe8YITZ5aMA5nwVYaFwJULOOoUxa22k6DeTCVfx43r6dmc3IZriQBYfLXegkM%2F96GLYvyEksdsAb6Mo%2FOUwIovawpWeeEjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: o4zg7tIR5DdQCXsyKFq7REbNSpJe+KCPxMqr1htSE5tOeqSKlsVwcAZMjy8r+nx/gAsvuPBI9WmQrRnCPtR8eygUoFMunw3UTcALqGPAHmRTU8BabzwNDKm2jYBfQJNjLEKE7nXvOGcW4HtM9otPag=='

# 0054. [④ 列表分页] 影视列表 · 光影岁月 › 光影留声  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/subject/getSubjectPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: jzSUiKvLeYFCxhtRtSh52eOAfcpD1BaHLgSoC8MI0KU5iQzo7ofG9a8y9bOuw31NCa9vauORAV/pNww1PVkLWAFlKgnuljlyeDQgJiLjpHe0UaLvBCm1JxnY1sniSWhAKmbJP7bruqw4qertIy2wHwUPB+T/fQ7fVkmtCYomWsmmoLuuepUUSE4Uk9BheSI3LWhVJDadTCt1qFFYn4EAUi/R8hqgZgTC79TWRieYFUir98e41bIRUsRy69shZDHG' --data-raw 'cursor=0&size=3&subjectId=14462&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0055. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/61fbc2a6b26e44cfafedffcc4b06d8e9/226be3a0309f488d99302f06c607e393-1359ed8e772f217cf2b7232a01104bcf-hd.mp4?sign=o4zg7tIR5DdQCXsyKFq7RKMYHJamD2QrBN6HmWimIq1R86LYLefv%2BdkUwMACsxIDrwCc8vuZky2Jv%2FOD3cCcQxyVnDwoeSwts5SPDKb2zSr84IuXXe26ncP4%2Bu5KDaF1kwt%2FrcCmPsF4C6l37Mby10jt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: o4zg7tIR5DdQCXsyKFq7RAZa3vyjfJXlDWmhSTJ2TJDZm0wvvtArXRKfUeb9C9GC+Uf2vpzLC+bl+o6S300uJaeLHRMX4MQqPs7VCmx64w4BRnVQPYpJ26W0clhQAhCPzsIJLL7jPJwvnU9fE8eKUw=='

# 0056. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j5KTApvqpTwE0bCC2wN9LRalU6TrttDjM0hwZOdF5t5+638mtyx2Kj8FR9oDcOgFyaBSAZeztc87X05eVXuup+F7OrF9PuMNyPjxazU/SVCirQrTYMN/71cn2IhAY5zE/VpYKNUOezLtyzT0J1AwnVGHx8jGHdmeOXEvNQ8xWF/sju4gEl5t2pK9CCjOE8pfjznijdGXi9N5gmF9UJIe2m/Vr92WttwU3PfuTX5PA/0k' --data-raw 'columnId=28&cursor=0&size=3&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0057. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/d0a76c0bf51371f18304e6e6d55b0102/5ae1fa8946b34b159e40eef2af5b60a3-bceb9673e4c0903bdab1458b955c25fe-hd.mp4?sign=o4zg7tIR5DdQCXsyKFq7RGdmGm64dwLqqi5qzpfuiN3NqoPt%2BSr6IgSXWd2Q9Y8nucWMbCLKhxxgwJFYhoZFcG%2BGsfOKDHnb4fgEksR2p0SB7aAachYRVjqH%2Fni6%2Fmuc%2FH72000L1vu6wnUBjiKtj0jt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: o4zg7tIR5DdQCXsyKFq7RKzHmV147x6lEPKK83sI748Ggu/w60+vGFSsCoIm9FHt8UvcV0Npnf+XzskhAJcVY0lZ6waS5vGxYnonr21g+OhQVU5klbfqqtbHSd7bf5NMA5/WLfa37cLRtd7hBVkpgA=='

# 0058. [④ 列表分页] 影视列表 · 新视界 › 文化  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j5pBurCBEdROILvUd8fBjxqMw7/jeIpW9IWa1eEfKKtqqdWhnsfKfkUQiNCsss67FfRS4NiOUyxWle4g/jBnJTKHXYiqB0py3EkXjA0zGEQYDNaC2zGttJR1uPIwfM3g2KHIaY4ZFse1qHzlqsHB+lcV1N/pIQqW/CtjyNVFEbMeFndg5JzpwnfUq9juW4pMEuxvOlMjtSxpDMQZUPDSBTcsO9hbhAFm4QLGTsrPehnf' --data-raw 'columnId=327&cursor=0&size=3&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0059. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/70f382dd685d71f181bd1776b3ce0102/fd4ded26d9e542a88c3e9a44cc8a51b8-752d14d3b35f7b0532d55e2bf06a1f08-hd.mp4?sign=o4zg7tIR5DdQCXsyKFq7RCN9mot2KTUJ8CfgWTv0xRh%2BanuqKXkE7D2cGwcCFggTNfaxnFejdWDWBoR9eoozA4dZAipkXbR4wvScTMudlpppqiE7DIX5ou4VtvVGWzxMW8pcSmu7ngprqcADL3opekjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: o4zg7tIR5DdQCXsyKFq7RB0B9y3BwnfwSdrxX109/wZqxcL1Y4HNApk1Fax5OZhMxoc7H3jE5dkEEcfPn1e0FnVIKUTNoo1/Z8r17VeY+AuvVY8L6EQgZuW9lG1Ayh0B1qi+DjYB5HSUSlO7VEu+kg=='

# 0060. [④ 列表分页] 影视列表 · 新视界 › 历史  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j/rIwD28nVgKk9oDhJlfuMWMw7/jeIpW9IWa1eEfKKtqqdWhnsfKfkUQiNCsss67FfRS4NiOUyxWle4g/jBnJTKHXYiqB0py3EkXjA0zGEQYDNaC2zGttJR1uPIwfM3g2I4DFMvntncT09uqgdUEWSwV1N/pIQqW/CtjyNVFEbMeFndg5JzpwnfUq9juW4pMEuxvOlMjtSxpDMQZUPDSBTcsO9hbhAFm4QLGTsrPehnf' --data-raw 'columnId=329&cursor=0&size=3&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0061. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/00afcfba280071f181d61777b3cf0102/41462cf405d24b0dbc6c850ff33ea975-ef0515ed572438864f98f21b371fcec8-hd.mp4?sign=o4zg7tIR5DdQCXsyKFq7RK88S2SOkq%2Fhfb1MUR7bkSmtJ6ZAgSU05KsOrj2GC8bFamWZmucwcTCCqva0zZ3TgQf5eXnhyUhii3GYGgy2lrDB1lPt7XjDi6FgJFFOsGRAmqwYb3KU18lWxYs5yhiemkjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: o4zg7tIR5DdQCXsyKFq7RHEEP6slxWSo3KIDqajWCyUZ1VzVPs1fr3OZNWhWcd9LB9ZHLRjvQXX1X6TFuuv45zse/0qbC1357b1KSkTXbmMWSddBKaRfNENig2Su4JOP1qi+DjYB5HSUSlO7VEu+kg=='

# 0062. [④ 列表分页] 影视列表 · 新视界 › 体育  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j5s1sEcXAeKxQm4/OQMAxzuMw7/jeIpW9IWa1eEfKKtqqdWhnsfKfkUQiNCsss67FfRS4NiOUyxWle4g/jBnJTKHXYiqB0py3EkXjA0zGEQYDNaC2zGttJR1uPIwfM3g2EBFol2BelHMx4Q5RlgKbk0V1N/pIQqW/CtjyNVFEbMeFndg5JzpwnfUq9juW4pMEuxvOlMjtSxpDMQZUPDSBTcsO9hbhAFm4QLGTsrPehnf' --data-raw 'columnId=334&cursor=0&size=3&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0063. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/509cc37357e671f1b6d51777b3cf0102/14512f6c021447f6a23fde649cfd60fd-09e02193b5d6d8852b37061ec4007241-hd.mp4?sign=o4zg7tIR5DdQCXsyKFq7RCRlZqP%2FSel9avLM0r5T1Phkp9uq9W7ljV62LJAXnQCUjYIkBj%2FVmZjJaToVzHH7O1Joqb7DzPbshIEC%2F%2BIQ3dhVMYm5V5cs2GPmKjD1KZcjq7XEWFlpn0qdo%2FsmJjx%2FtUjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: o4zg7tIR5DdQCXsyKFq7RG8nWdOlqURZapQdpKwaESPlu5KmYdKNhcZ5P12BUEN173GiHerWrv0IYoXegVGaYBK5ebj+6vq8Um93gvPEl2s2pISxIfZdTHcXTU1goA2FLEKE7nXvOGcW4HtM9otPag=='

# 0064. [④ 列表分页] 影视列表 · 新视界 › 影视剧  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jzid89LY0qpI+LsEiy4X/iqlU6TrttDjM0hwZOdF5t5+638mtyx2Kj8FR9oDcOgFyaBSAZeztc87X05eVXuup+F7OrF9PuMNyPjxazU/SVCivOSraZpxt8TRHspSyi4PjtNkacViXly5gTEQMsQzhoiHx8jGHdmeOXEvNQ8xWF/sju4gEl5t2pK9CCjOE8pfjznijdGXi9N5gmF9UJIe2m/Vr92WttwU3PfuTX5PA/0k' --data-raw 'columnId=27&cursor=0&size=3&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0065. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/8087b0e111ed71f1bfdf752281ed0102/863d454c952d4b529029487b5a5998bf-fc0939e9e488aedbf821206c59608eec-hd.mp4?sign=o4zg7tIR5DdQCXsyKFq7RFf16sz%2BjBwqXG5P0srPh%2B766%2Fh407scfD7Ox33fEAzcFP2DhKqMYsUoenrwCxCC1PfZMklA%2BiHJ%2BcW13IUrccCgQHCd%2FXsehnq%2FcC6Jhix6jGqmgxKmuY9DNZ1xxZtw3Ejt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: o4zg7tIR5DdQCXsyKFq7RLp2w24Yq3efFGTRGMK7y6e7JZOncWjX6YXO6Z4d6K2Lmc6AGeaBNO2hGuzjw9UKWC0g+Z+/MrXZBwxMyG7DURkmyaqPqHXPjvEeAbWgDxcMhUoK2J/eykuWm3MUhcrXlA=='

# 0066. [④ 列表分页] 影视列表 · 新视界 › 动画片  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j67zORuKgSC0fnNjWDkFPzalU6TrttDjM0hwZOdF5t5+638mtyx2Kj8FR9oDcOgFyaBSAZeztc87X05eVXuup+F7OrF9PuMNyPjxazU/SVCivOSraZpxt8TRHspSyi4Pjs1zUeTfb5x+Adif5hZHr9iHx8jGHdmeOXEvNQ8xWF/sju4gEl5t2pK9CCjOE8pfjznijdGXi9N5gmF9UJIe2m/Vr92WttwU3PfuTX5PA/0k' --data-raw 'columnId=29&cursor=0&size=3&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0067. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/d07894088d4271ee806e1777b3ce0102/baa8b2edcee344b99ef84131d6dd444c-c1558ae0e438cdcb40418be17e64e629-hd.mp4?sign=o4zg7tIR5DdQCXsyKFq7RJlDBgMjm%2BB7YrM%2FHjTbwuOVs0FPvmG6F5urXCdKNZFIK8F%2BVqq0AnFFuL2cpGBDwoE%2BQ5KUmhNulfjv%2BoApEKvIebrLkpJqFS3OXJ19%2BSwhTBpVFfF1Bj3F0EbDFaKM7Ujt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: o4zg7tIR5DdQCXsyKFq7REV16iyCps+0hhkRuogNwp9fXm2xRTpn+2xRbgQ+4HZpW+80EOhKTFAMFZoXqLbvdfhuM4EYMGeb8uvutUdk5MSQikLixFbQiOx/ddwggY0qbfcVK7pidapiNrWtrX1jVg=='
