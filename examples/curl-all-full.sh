#!/bin/sh
# cnav-probe 2026-12-11T15:48:10.343Z
# 共 707 条（原始 776 条，已去重）
# 媒体类请求会输出二进制，只看状态可自行加： -o /dev/null -w '%{http_code} %{content_type}\n'

# 0001. [② token 校验] token 有效性校验
curl -sS -X POST 'https://api.chinaaudiovisual.cn/version/getNewsVersion' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: bbX03s/V6/RzxGK5QFMUogmvb2rjkQFf6TcMNT1ZC1gBZSoJ7pY5cng0ICYi46R3tFGi7wQptScZ2NbJ4kloQCnpmZA46J5mfKyuzGmfxOu2ABKb0b6fg6sdzSyXf8EjR6zBkke/Qkmxzu+g0V3ou6tqSJ3jvQ4dWyKkkd7DSQP2Nl+JaOG3sKjRqvjVZLX4UZ/CZ7MdvdMh2x2bA+FyRZCtNYJ/TXIgiRCh+gPrAr6VmIu3lbd00AGB5Vnz30mL' --data-raw 'token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D&type=2&version=1.1.3'

# 0002. [① token 签发] 签发兜底探测
curl -sS -X POST 'https://api.chinaaudiovisual.cn/web/user/getVisitor' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: GoleaazHfC4uTytsktu3G80MAZIaZYViAtyDIrrqBtJL2rFojnHhbOaVqKT81BL3Cug4VUBCvApLmmVzEoeIs/vnrcpIghw2O/ZDuJXcdDKfGCXoLgQsDhyzwRTU1XhG3JW3IxipMLijHZvNdQG2FQ=='

# 0003. [③ 栏目树] 栏目树 pid=0 section=1
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getAllList' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: ScOUjp29+lJzVtydHCQE8tbfM1JBoaY6Y7LwiRB4mYQJr29q45EBX+k3DDU9WQtYAWUqCe6WOXJ4NCAmIuOkd7RRou8EKbUnGdjWyeJJaEAqZsk/tuu6rDip6u0jLbAf487pHtRDUJExpSspGKG5I6agu656lRRIThST0GF5IjctaFUkNp1MK3WoUVifgQBSfqET/6dQ6FIlp2fzOTzhnVmrrBXM3tgzwPaGeeZdLbg=' --data-raw 'pid=0&section=1&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0004. [③ 栏目树] 栏目树 pid=0 section=2
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getAllList' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: ScOUjp29+lJzVtydHCQE8uFh/8C96w42XzMm5dyvPeQJr29q45EBX+k3DDU9WQtYAWUqCe6WOXJ4NCAmIuOkd7RRou8EKbUnGdjWyeJJaEAqZsk/tuu6rDip6u0jLbAfisC5MjWPcFYbu1kP0dwwlqagu656lRRIThST0GF5IjctaFUkNp1MK3WoUVifgQBSfqET/6dQ6FIlp2fzOTzhnVmrrBXM3tgzwPaGeeZdLbg=' --data-raw 'pid=0&section=2&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0005. [③ 栏目树] 栏目树 pid=0 section=3
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getAllList' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: ScOUjp29+lJzVtydHCQE8iJMkXEeTBqIV9ZSd33pnkcJr29q45EBX+k3DDU9WQtYAWUqCe6WOXJ4NCAmIuOkd7RRou8EKbUnGdjWyeJJaEAqZsk/tuu6rDip6u0jLbAfZDqqN7MyPsUzz7EfY3QLnqagu656lRRIThST0GF5IjctaFUkNp1MK3WoUVifgQBSfqET/6dQ6FIlp2fzOTzhnVmrrBXM3tgzwPaGeeZdLbg=' --data-raw 'pid=0&section=3&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0006. [③ 栏目树] 栏目树 pid=32 section=1
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getAllList' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: nP0z9wOXtTlabIu1XfLMg8waHjksUD28UihjCMZeHSbQ53As2SgBHd26XrQctAUxGJF9DJQXWZgXMoCPq5LiPm7QgYoICP46PqoINr6kgHlMVD/+d/Z/x/BXvZNY3y9PGUVY3Y5m65rnsNSIl+jtjKqslFjcG6wMYV8Nl5lvu4zNY3dpfNMFv9u/dP8aukceAuLQnK5qYJA50NgduGPJggF3dOUqFDfXtlgFvUdEqSg=' --data-raw 'pid=32&section=1&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0007. [③ 栏目树] 栏目树 pid=32 section=2
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getAllList' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: nP0z9wOXtTlabIu1XfLMgxPUimtDEp+SCCOc6SfI+tXQ53As2SgBHd26XrQctAUxGJF9DJQXWZgXMoCPq5LiPm7QgYoICP46PqoINr6kgHlMVD/+d/Z/x/BXvZNY3y9PfKyIRizob6MXylmyNkVRkqqslFjcG6wMYV8Nl5lvu4zNY3dpfNMFv9u/dP8aukceAuLQnK5qYJA50NgduGPJggF3dOUqFDfXtlgFvUdEqSg=' --data-raw 'pid=32&section=2&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0008. [③ 栏目树] 栏目树 pid=50 section=1
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getAllList' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: gapev/nwvsaoGs6PFG3ATYaVU3MqH1Dfil/Nb6nz19TQ53As2SgBHd26XrQctAUxGJF9DJQXWZgXMoCPq5LiPm7QgYoICP46PqoINr6kgHlMVD/+d/Z/x/BXvZNY3y9P4IvhiAT9GxKo0Xw/oS7dz6qslFjcG6wMYV8Nl5lvu4zNY3dpfNMFv9u/dP8aukceAuLQnK5qYJA50NgduGPJggF3dOUqFDfXtlgFvUdEqSg=' --data-raw 'pid=50&section=1&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0009. [③ 栏目树] 栏目树 pid=50 section=2
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getAllList' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: gapev/nwvsaoGs6PFG3ATXQosTCT/7x/r/+sWiA1soPQ53As2SgBHd26XrQctAUxGJF9DJQXWZgXMoCPq5LiPm7QgYoICP46PqoINr6kgHlMVD/+d/Z/x/BXvZNY3y9PAlOM/aepbYf9G6iIjClIsaqslFjcG6wMYV8Nl5lvu4zNY3dpfNMFv9u/dP8aukceAuLQnK5qYJA50NgduGPJggF3dOUqFDfXtlgFvUdEqSg=' --data-raw 'pid=50&section=2&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0010. [③ 栏目树] 栏目树 pid=50 section=3
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getAllList' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: gapev/nwvsaoGs6PFG3ATZrdKgt48fZ4EP3JBi1DvDfQ53As2SgBHd26XrQctAUxGJF9DJQXWZgXMoCPq5LiPm7QgYoICP46PqoINr6kgHlMVD/+d/Z/x/BXvZNY3y9PI7mKkTdGCqsB2LGWZmD7ZaqslFjcG6wMYV8Nl5lvu4zNY3dpfNMFv9u/dP8aukceAuLQnK5qYJA50NgduGPJggF3dOUqFDfXtlgFvUdEqSg=' --data-raw 'pid=50&section=3&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0011. [⑤ 专题发现] 专题发现 · 光影岁月
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j/rkmqv+V6UzDoY9L/ZAP+zWwvBkoy99dGLdvrOEtrcSplllrxvjPkvCxWjX1yZHir6YzrSymXQ1FfS0SAUWJ+a8RM9JfoZZGxJkXTqwA9HgHZ+DXv2HAKxsYTqwHv3zPur37mquEMA4fS4pDJ7jlrJHD/kWNn9jTripfXpqbRvrN8Uy8AD/Lm43r6CMVc1ZL3vPs9a6lc6Nu6aLz0QSl/Tm3YHxkvCsMu3LSbpDXrBv' --data-raw 'columnId=345&cursor=0&size=50&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0012. [④ 列表分页] 频道列表 · 电视台 › 总台频道  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j7+b0rAlEUNM6Djg9gb6z5GKDtREn3A1b0YkAUg/AV5UqdWhnsfKfkUQiNCsss67FfRS4NiOUyxWle4g/jBnJTKHXYiqB0py3EkXjA0zGEQYkqdr62Wqt04588h18eRlgY1/HzTNVoZzYib2u479fPsV1N/pIQqW/CtjyNVFEbMeFndg5JzpwnfUq9juW4pMEuxvOlMjtSxpDMQZUPDSBTcsO9hbhAFm4QLGTsrPehnf' --data-raw 'columnId=36&cursor=0&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0013. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=27748' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVM5bgugDUSBiGmyM7QUqTsODdJQSOrx9l649cd00XIAk'

# 0014. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,CCTV1SD_1200K/299/500/608.ts?auth_key=1797005513-0-0-ff7d92cb231b22af21b3c780cd3a323c' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0015. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=42623' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVErhEACq9OwzUBH/67EE5zODdJQSOrx9l649cd00XIAk'

# 0016. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,CCTV2SD_1200K/299/500/609.ts?auth_key=1797005514-0-0-2aa4beb249d5877a3cb2257ec2e9d4e6' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0017. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=42629' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVGrwDDHVo8xir93acIFmsjqDdJQSOrx9l649cd00XIAk'

# 0018. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,CCTV7SD_1200K/299/500/609.ts?auth_key=1797005515-0-0-4be4f38849c45481735fa93537437ad0' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0019. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=42631' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVOWfYpHohoHqPw9IEcKkDkCDdJQSOrx9l649cd00XIAk'

# 0020. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,CCTV10SD_1200K/299/500/609.ts?auth_key=1797005516-0-0-75c36981fa31afc9e813cb8240805df5' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0021. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=58473' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVD+OlWSd0XLxwNUp/RdSAJ6DdJQSOrx9l649cd00XIAk'

# 0022. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn/CCTV13HD/ipcdn,CCTV13SD2_1200K/299/500/609.ts?auth_key=1797005516-0-0-3448242c2e83b3a930a8fd4ddd78be09' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0023. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=49695' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVHv5L52flEtLyFQuEyFZH/aDdJQSOrx9l649cd00XIAk'

# 0024. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,CCTV17SD_1200K/299/500/609.ts?auth_key=1797005517-0-0-b899a34d3b370d042675f98b5c4fb8d7' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0025. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=8418' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVOO20HZD+OuFFX5+uy6Ij8KDdJQSOrx9l649cd00XIAk'

# 0026. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,CCTVnewsSD_800K/299/500/609.ts?auth_key=1797005517-0-0-6aacb22788d1eb39c0ca6784e4a85df2' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0027. [④ 列表分页] 频道列表 · 电视台 › 超高清频道  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j8UFN1oh+CqNix1OoBNh0evWL748en0YOBKzZuIPV2f0plllrxvjPkvCxWjX1yZHir6YzrSymXQ1FfS0SAUWJ+a8RM9JfoZZGxJkXTqwA9HgHZ+DXv2HAKxsYTqwHv3zPgwPSX/JkOP29vdkDt+kqE5HD/kWNn9jTripfXpqbRvrN8Uy8AD/Lm43r6CMVc1ZL3vPs9a6lc6Nu6aLz0QSl/Tm3YHxkvCsMu3LSbpDXrBv' --data-raw 'columnId=350&cursor=0&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0028. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://visual-play.v.btime.com/live/btv_shiting_s110.m3u8?txSecret=138c63fe3b4dd4f9e7573156f265af29&txTime=6B1C27D6' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0029. [⑨ 地址变体探测] UA 对照 · app · visual-play.v.btime.com
curl -sS -L -X GET 'https://visual-play.v.btime.com/live/btv_shiting_s110.m3u8?txSecret=138c63fe3b4dd4f9e7573156f265af29&txTime=6B1C27D6' -H 'User-Agent: Mozilla/5.0 (Linux; Android 13; V2227A Build/TP1A.220624.014; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/116.0.0.0 Mobile Safari/537.36'

# 0030. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://dfaudiovisual-pull.netapitest.com/smg/dtv4k08.m3u8?txSecret=004b74da0f198d08e2135679e1954272&txTime=6B1C27D6' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0031. [⑨ 地址变体探测] UA 对照 · app · dfaudiovisual-pull.netapitest.com
curl -sS -L -X GET 'https://dfaudiovisual-pull.netapitest.com/smg/dtv4k08.m3u8?txSecret=004b74da0f198d08e2135679e1954272&txTime=6B1C27D6' -H 'User-Agent: Mozilla/5.0 (Linux; Android 13; V2227A Build/TP1A.220624.014; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/116.0.0.0 Mobile Safari/537.36'

# 0032. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://zjcn-live-play-encrypted.jstv.com/4klive/jsws4kpro.m3u8?txSecret=bd41c4c2c80cd9aad785b21f43adb1fd&txTime=6B1C27D6' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0033. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://zjcn-live-play-encrypted.jstv.com/4klive/jsws4kpro-1795840147.ts?txspiseq=10397242647790001243' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0034. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://alivealone302.litenews.cn/21/c43e2c9a802f42dbb432d30f60cb86f2/playlist.m3u8?k=ea4a2a4e46c6ae25d3fc4f3fe49c371d&t=1797003479' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0035. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://tg1q3gaa1hcjwghzdncbsfaaunqbpcfsg17ufcfsg65ufgcadr.100ycdn.com/alivealone302.litenews.cn/21/c43e2c9a802f42dbb432d30f60cb86f2/playlist.m3u8?k=ea4a2a4e46c6ae25d3fc4f3fe49c371d&t=1797003479&wsSession=6aaf7ba73a87d8de5d2eda64-179700372165204&wsIPSercert=907a923bae4ee81d8ee78c51a0044133&wsBindIP=2&wsserid=1168296995169668789' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0036. [⑦ 播放 · HLS] 直播 HLS 第 3 跳
curl -sS -L -X GET 'https://tg1q3gaa1hcjwghzdncbsfaaunqbpcfsg17ufcfsg65ufgcadr.100ycdn.com/alivealone302.litenews.cn/21/c43e2c9a802f42dbb432d30f60cb86f2/1797003721.ts?k=ea4a2a4e46c6ae25d3fc4f3fe49c371d&t=1797003479&wsSession=6aaf7ba73a87d8de5d2eda64-179700372165204&wsIPSercert=907a923bae4ee81d8ee78c51a0044133&wsBindIP=2&wsserid=1168296995169668789&wsApp=HLS' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0037. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://hlsal-ldvt.qing.mgtv.com/nn_live/nn_x64/dWlwPTEyNy4wLjAuMSZ1aWQ9cWluZy1jbXMmbm5fdGltZXpvbmU9OCZjZG5leF9pZD1hbF9obHNfbGR2dCZ1dWlkPTliODY4NmU5ZTM2YzYwMmMmZT02OTE0NjA0JnY9MSZpZD1ITldTWkdTVCZzPTcwN2RiYTc2YzJjNmJmMTQ4MmUyZGYzOWU2NWM3YWFi/HNWSZGST.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0038. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://hlsal-ldvt.qing.mgtv.com/nn_live/nn_x64/dWlwPTEyNy4wLjAuMSZ1aWQ9cWluZy1jbXMmbm5fdGltZXpvbmU9OCZjZG5leF9pZD1hbF9obHNfbGR2dCZ1dWlkPTliODY4NmU5ZTM2YzYwMmMmZT02OTE0NjA0JnY9MSZpZD1ITldTWkdTVCZzPTcwN2RiYTc2YzJjNmJmMTQ4MmUyZGYzOWU2NWM3YWFi/HNWSZGST-7022744-1-hls.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0039. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://chinaaudiovisual.gdtv.cn/live/gdws4k.m3u8?txSecret=2e728242e9131d810264ca6900bcf351&txTime=6B1C27D6' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0040. [⑨ 地址变体探测] UA 对照 · app · chinaaudiovisual.gdtv.cn
curl -sS -L -X GET 'https://chinaaudiovisual.gdtv.cn/live/gdws4k.m3u8?txSecret=2e728242e9131d810264ca6900bcf351&txTime=6B1C27D6' -H 'User-Agent: Mozilla/5.0 (Linux; Android 13; V2227A Build/TP1A.220624.014; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/116.0.0.0 Mobile Safari/537.36'

# 0041. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://hcmmslivef.scgczm.com/live/4ksctv1.m3u8?auth_key=1797007318-0-0-d89baf57928d3c0aa404baa08e6bec2f' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0042. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://hcmmslivef.scgczm.com/live/4ksctv1-video.m3u8?aliyunols=on&auth_key=1797007318-0-0-4de6ec3cd4f3887a1ae031d92ec51b0c' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0043. [⑦ 播放 · HLS] 直播 HLS 第 3 跳
curl -sS -L -X GET 'https://hcmmslivef.scgczm.com/live/4ksctv1/1797003706_62217_video.m4s?aliyunols=on&auth_key=1797007318-0-0-c5e86fe72f3041f50b1e3cdb354ab7b1' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0044. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://livepull-vidchina.sztv.com.cn/live/4KBack.m3u8?txSecret=6155cc14bd08c3378520b177844cc839&txTime=6AE5AECB' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0045. [⑨ 地址变体探测] UA 对照 · app · livepull-vidchina.sztv.com.cn
curl -sS -L -X GET 'http://livepull-vidchina.sztv.com.cn/live/4KBack.m3u8?txSecret=6155cc14bd08c3378520b177844cc839&txTime=6AE5AECB' -H 'User-Agent: Mozilla/5.0 (Linux; Android 13; V2227A Build/TP1A.220624.014; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/116.0.0.0 Mobile Safari/537.36'

# 0046. [④ 列表分页] 频道列表 · 电视台 › 卫视频道  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j+TvOHHHu1CxbPMHUJzM7AmKDtREn3A1b0YkAUg/AV5UqdWhnsfKfkUQiNCsss67FfRS4NiOUyxWle4g/jBnJTKHXYiqB0py3EkXjA0zGEQYxOZ0BVnjpusSjgljGAQRE7fWFgw+3W2qOcOtHbXCcywV1N/pIQqW/CtjyNVFEbMeFndg5JzpwnfUq9juW4pMEuxvOlMjtSxpDMQZUPDSBTcsO9hbhAFm4QLGTsrPehnf' --data-raw 'columnId=33&cursor=0&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0047. [④ 列表分页] 频道列表 · 电视台 › 卫视频道  第 2 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j74MUCwLrqxajRjyRsVyJX3GBHcD/4iAPvenLVqPIQpWig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGMTmdAVZ46brEo4JYxgEERM2dtOI21nLYrPdt6jolz+fFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=33&cursor=608100.1742781884&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0048. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=27747' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVKjSiYkbxwweliF1CeC4imeDdJQSOrx9l649cd00XIAk'

# 0049. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,BTV1SD_1200K/299/500/611.ts?auth_key=1797005525-0-0-e3103d19ef31602b2435774748bd31a5' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0050. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=92430' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVO/KhOpVfYPkFdEirDRlGcODdJQSOrx9l649cd00XIAk'

# 0051. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,TianJinSD_1200K/299/500/610.ts?auth_key=1797005526-0-0-4ae95e2fff6e729602b3ccb3a40fde2b' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0052. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=20738' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVLaXGzpJo28mw31TNq+QojmDdJQSOrx9l649cd00XIAk'

# 0053. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn/HeBeiHD/ipcdn,HeBeiSD_1200K/299/500/610.ts?auth_key=1797005526-0-0-cb269ec53b419a31242c648f67604393' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0054. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=60028' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVJOzK/1mBPi3mPz6k60J5CODdJQSOrx9l649cd00XIAk'

# 0055. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,SXTV-HDX1_1200K/299/500/611.ts?auth_key=1797005527-0-0-bd53a0527ae1be7005bf9165819c65d6' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0056. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=60023' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVH5JwlUtVsfcreP9ymgc8wWDdJQSOrx9l649cd00XIAk'

# 0057. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,NMGTV-HDX1_1200K/299/500/610.ts?auth_key=1797005528-0-0-86fd56932f46e29de71a901fef8602d5' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0058. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=77636' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVLeXdSWMdBubiHz8g0tHYeaDdJQSOrx9l649cd00XIAk'

# 0059. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn/LiaoNingHD/ipcdn,LiaoNingSD_1200K/299/500/610.ts?auth_key=1797005528-0-0-41b11d58d8be499f8e8997fed842f243' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0060. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=32104' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVLQHPMorJF46utvqODuvFf6DdJQSOrx9l649cd00XIAk'

# 0061. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn/JiLinWeiShiHD/ipcdn,JiLinWeiShiSD_1200K/299/500/612.ts?auth_key=1797005529-0-0-0af7f0b75b49ede8f10b00228156bed0' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0062. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=92429' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVPbR0wqT1OX2MP6lVRO2hHWDdJQSOrx9l649cd00XIAk'

# 0063. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,HeiLongJiangSD_1200K/299/500/611.ts?auth_key=1797005530-0-0-3ceec38139b98d41ec52288e5232a478' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0064. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=31325' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVLqg/MkBSt+XJOocekcXDsaDdJQSOrx9l649cd00XIAk'

# 0065. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,DongFangSD_1200K/299/500/611.ts?auth_key=1797005530-0-0-137db70102e0fa6cc26d5a93767030e8' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0066. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=27744&txSecret=511140e923c1885632535a3376d8c684&txTime=6B1C27DD' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVMSHY6iFL1TYN3vXBUqgvZODdJQSOrx9l649cd00XIAk'

# 0067. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,JiangSuSD_1200K/299/500/611.ts?auth_key=1797005532-0-0-e6348dd58c0084e536dc60e4ae0217e4' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0068. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=27750' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVAscvkKp3z1WMzRZ6y1CesmDdJQSOrx9l649cd00XIAk'

# 0069. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,ZheJiangSD_1200K/299/500/611.ts?auth_key=1797005532-0-0-c924fed5cfdf3af79f170cfb053d2a16' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0070. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=77635' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVMs6SH369jIBwZ8INRk32G+DdJQSOrx9l649cd00XIAk'

# 0071. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn/AnHuiHD/ipcdn,AnHuiSD_1200K/299/500/611.ts?auth_key=1797005533-0-0-03bb9e61ee4cd07ed9fd5312508510f7' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0072. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=18375' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVNqcEJADG2pFEuPWFQ6+WNqDdJQSOrx9l649cd00XIAk'

# 0073. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn/FuJianDongNanHD/ipcdn,FuJianSD_1200K/299/500/612.ts?auth_key=1797005533-0-0-becbde8e6f5651ba846601d41943de54' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0074. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=47542&uid=0&time=1797003725&sign=9c318b279531a42a41dacb2161fee7cd' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVFloTyJ/rg8PbYbt4+0ztQiDdJQSOrx9l649cd00XIAk'

# 0075. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn/JiangXiHD/ipcdn,JiangXiSD_1200K/299/500/612.ts?auth_key=1797005534-0-0-d86bad41d6a52571df49465ea21a3da7' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0076. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=92426' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVClLySqC2zkUoJ3Qo0Ng4VaDdJQSOrx9l649cd00XIAk'

# 0077. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,ShanDongSD_1200K/299/500/611.ts?auth_key=1797005535-0-0-25a5b72a83938d0c12eb538e4e9e1dc3' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0078. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=18439' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVAye2K/edi4Vmv2Qr8qMorGDdJQSOrx9l649cd00XIAk'

# 0079. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn/HeNanHD/ipcdn,HeNanSD_1200K/299/500/612.ts?auth_key=1797005535-0-0-6a0c70aec818bc681ed67cb1a034f27c' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0080. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=92427' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVP23gcecR23KYvxGsUjDtwmDdJQSOrx9l649cd00XIAk'

# 0081. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,HuBeiSD_1200K/299/500/612.ts?auth_key=1797005536-0-0-da6a45c468231a08b8d0c0629d61f6e4' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0082. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=27745' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVDZhdseZ1ucNMt3sPWpIe2+DdJQSOrx9l649cd00XIAk'

# 0083. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,HuNanSD_1200K/299/500/612.ts?auth_key=1797005536-0-0-5af97e7f4169f509e12b5688d99d73b2' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0084. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=92428' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVJR9SFHMLWAwLV0Qde3kcJODdJQSOrx9l649cd00XIAk'

# 0085. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,GuangDongSD_1200K/299/500/612.ts?auth_key=1797005537-0-0-5c6b387b79edeb1c343ead88b99ec907' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0086. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=35230' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVPCdzJL2LAeXc/31THFc6FyDdJQSOrx9l649cd00XIAk'

# 0087. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn/GuangXiHD/ipcdn,GuangXiSD_1200K/299/500/612.ts?auth_key=1797005538-0-0-a99cac84b32120b303db6b53324137d9' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0088. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=32103' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVOrZxOUjhlODOOoiBG4xeTmDdJQSOrx9l649cd00XIAk'

# 0089. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn/LvYouWeiShiHD/ipcdn,LvYouWeiShiSD_1200K/299/500/613.ts?auth_key=1797005538-0-0-673334e7dc8514afb28e799b68249ce7' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0090. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=77637' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVPbdCJrWkw2pHTGSpE6Q1USDdJQSOrx9l649cd00XIAk'

# 0091. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn/ChongQingHD/ipcdn,ChongQingSD_1200K/299/500/612.ts?auth_key=1797005539-0-0-c82561594cdeaffa40943cae32a92103' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0092. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=16968' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVKDirPzzkdP/mWg/dovuygGDdJQSOrx9l649cd00XIAk'

# 0093. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn/SiChuanHD/ipcdn,SiChuanSD_1200K/299/500/612.ts?auth_key=1797005539-0-0-4e87c9cca2c3df982b2cf4873b6f2e0b' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0094. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=81916' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVNdb0c0TrrKPdQOnoeQ6eKCDdJQSOrx9l649cd00XIAk'

# 0095. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn/GuiZhouHD/ipcdn,GuiZhouSD2_1200K/299/500/613.ts?auth_key=1797005540-0-0-5b388ba25d812e5d4dae5b002ef8c1e8' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0096. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=73304' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVAWdKfSG3pT4Z6y/absJVO+DdJQSOrx9l649cd00XIAk'

# 0097. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn/YunNanHD/ipcdn,YunNanSD2_1200K/299/500/612.ts?auth_key=1797005540-0-0-31fe76c38a1b4ea1cfde0eb93f214342' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0098. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=60035' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVFg1evFWSfKf7VDskkkUenGDdJQSOrx9l649cd00XIAk'

# 0099. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,XZTV-HDX1_1200K/299/500/614.ts?auth_key=1797005541-0-0-f24f92b9b42befad37462c5d95662fc7' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0100. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=9304' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVE9Fxann/DU61hTxy0LZUU+DdJQSOrx9l649cd00XIAk'

# 0101. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn/ShanXiiHD/ipcdn,ShanXiSD2_1200K/299/500/614.ts?auth_key=1797005542-0-0-cefedd6fd4f1f10cd0a7eaea57814984' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0102. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=60001' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVN9mgx6yibC6BTcnNnKjQBSDdJQSOrx9l649cd00XIAk'

# 0103. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn/GanSuHD/ipcdn,GanSuSD2_1200K/299/500/613.ts?auth_key=1797005542-0-0-f74e6a591e1708eb4aa67069d6f37498' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0104. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=60027' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVATGhCTcGrLDyDXNynKo5MiDdJQSOrx9l649cd00XIAk'

# 0105. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,QHTV-HDX1_1200K/299/500/614.ts?auth_key=1797005543-0-0-8051baf34a871647ba3feebb3a232d24' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0106. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=60034' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVF/otrBhaouSsE7QTXCtlaiDdJQSOrx9l649cd00XIAk'

# 0107. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,NXTV-HDX1_1200K/299/500/613.ts?auth_key=1797005544-0-0-abf23f6e6b4335e5be9336f0759b4393' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0108. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=60030' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVGHHZ4nTNxSaugzPaGsMgrODdJQSOrx9l649cd00XIAk'

# 0109. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,XJTV-HDX1_1200K/299/500/614.ts?auth_key=1797005544-0-0-eee096f11ffe32f47190b2c77df7ee58' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0110. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=60031' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVGwNpgEn0iTmUHR5pJuGrb6DdJQSOrx9l649cd00XIAk'

# 0111. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,BTTV-HDX1_1200K/299/500/614.ts?auth_key=1797005545-0-0-dbc3c74c0f525bbac46c4c02af73217a' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0112. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=92431' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVPliZYblOY67UtOpV7d9KwqDdJQSOrx9l649cd00XIAk'

# 0113. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,ShenZhenSD_1200K/299/500/613.ts?auth_key=1797005545-0-0-cdfc1aca10278b0b149b41bd1f4cfa67' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0114. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=60037' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVL4OU7QRtB6jzNPezpG9keyDdJQSOrx9l649cd00XIAk'

# 0115. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,XMTV-HDX1_1200K/299/500/613.ts?auth_key=1797005546-0-0-ae42b0002c599ca64db033868550d609' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0116. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=60013' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVJxsVIRVAHLo0jTZUw2V0QaDdJQSOrx9l649cd00XIAk'

# 0117. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,SanShaSD2_1200K/299/500/614.ts?auth_key=1797005546-0-0-90389cf1745063955a80a0a310cc17f1' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0118. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=98915' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVOGcy7uucQ5ipKEqDmiqFQqDdJQSOrx9l649cd00XIAk'

# 0119. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,JYKT-HDX1_1200K/299/500/613.ts?auth_key=1797005547-0-0-a8464dcb7f7f70c3bb1ae3e5e7888023' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0120. [④ 列表分页] 频道列表 · 电视台 › 地面频道  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j/4xrcVXYW/rhIRBolndF3CKDtREn3A1b0YkAUg/AV5UqdWhnsfKfkUQiNCsss67FfRS4NiOUyxWle4g/jBnJTKHXYiqB0py3EkXjA0zGEQYnYtWDS40dUiFV6T8PUdDYG6DB5y/D69Im1i6nQkt79IV1N/pIQqW/CtjyNVFEbMeFndg5JzpwnfUq9juW4pMEuxvOlMjtSxpDMQZUPDSBTcsO9hbhAFm4QLGTsrPehnf' --data-raw 'columnId=35&cursor=0&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0121. [④ 列表分页] 频道列表 · 电视台 › 地面频道  第 2 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j102nEgrRQXLhMZSKt7E5v0KErJqJyU3IYt8FWkNONuXig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGJ2LVg0uNHVIhVek/D1HQ2BHN/dU/T6gaItpuTbU+bVxFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=35&cursor=469000.1735806985&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0122. [④ 列表分页] 频道列表 · 电视台 › 地面频道  第 3 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j5If4neDF+xz9p4W64LimXJvHb20R2cglqoh/uuuLRgg1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4B2fg179hwCsbGE6sB798z4rCTGCbbEA+9zvm7v3FMnfRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=35&cursor=449100.17454669694&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0123. [④ 列表分页] 频道列表 · 电视台 › 地面频道  第 4 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j6scpnS5rFX/B4MoEDZHBeA6O2BYhSx8a3kKp8DgeJnCig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGJ2LVg0uNHVIhVek/D1HQ2CLTVMqPT7EhwwEbJgrmc59FdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=35&cursor=419600.1736915054&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0124. [④ 列表分页] 频道列表 · 电视台 › 地面频道  第 5 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jyZ0cmJ3/WcCewBBuSBquSdK/K+hUk2yjt7DFYyDYTpYig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGJ2LVg0uNHVIhVek/D1HQ2AjOH/wulpc/muczpCmQp0LFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=35&cursor=399600.1735105711&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0125. [④ 列表分页] 频道列表 · 电视台 › 地面频道  第 6 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j/Az2x6t8AWSr9a0fSUIfaXQRc0i0+eMTYqjWEMRp//f1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4B2fg179hwCsbGE6sB798z57TdVN5Kx4yKl3DvLiuyOuRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=35&cursor=379000.17351061257&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0126. [④ 列表分页] 频道列表 · 电视台 › 地面频道  第 7 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j6LGSN5WxWJxo1ELOrzwij7YXecPgu7jGbVrQ18k7RpXig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGJ2LVg0uNHVIhVek/D1HQ2BjzfFvL0fqLluORl8ZmTsEFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=35&cursor=339700.1796002587&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0127. [④ 列表分页] 频道列表 · 电视台 › 地面频道  第 8 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jynf6V/W8up4YeM4lb/ICIT6l5In43kOHhBPh/UwRqI/pbzcIjOfblZobqB1qu0K4et/Jrcsdio/BUfaA3DoBcmgUgGXs7XPO19OXlV7rqfhezqxfT7jDcj48Ws1P0lQok0wVWui2H8FAbjXh/67Vij5o88fNbPuektquX+gdCg6h8fIxh3ZnjlxLzUPMVhf7I7uIBJebdqSvQgozhPKX4854o3Rl4vTeYJhfVCSHtpv1a/dlrbcFNz37k1+TwP9JA==' --data-raw 'columnId=35&cursor=328100.173761746&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0128. [④ 列表分页] 频道列表 · 电视台 › 地面频道  第 9 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j1jporRSsG8G6e3nL/Xz5k8/CmaLBA8qz1ZUg24qVClJ1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4B2fg179hwCsbGE6sB798z6MwuDy+frBXw8OxJ5S1E1YRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=35&cursor=259400.17935881208&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0129. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://s1.pull.hebrts.cn/a7f3/m7p3.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0130. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://s1.pull.hebrts.cn/a7f3/m7p3-598992882.ts?ctyun_app=a7f3&ctyun_stream=m7p3&ctyun_rate=1210.000' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0131. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://s1.pull.hebrts.cn/a7f3/f5q8.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0132. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://s1.pull.hebrts.cn/a7f3/f5q8-598992783.ts?ctyun_app=a7f3&ctyun_stream=f5q8&ctyun_rate=1210.000' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0133. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://s1.pull.hebrts.cn/a7f3/z1w4.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0134. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://s1.pull.hebrts.cn/a7f3/z1w4-598992912.ts?ctyun_app=a7f3&ctyun_stream=z1w4&ctyun_rate=1210.000' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0135. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://s1.pull.hebrts.cn/a7f3/r6t2.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0136. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://s1.pull.hebrts.cn/a7f3/r6t2-598992818.ts?ctyun_app=a7f3&ctyun_stream=r6t2&ctyun_rate=2675.000' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0137. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://s1.pull.hebrts.cn/a7f3/a9s7.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0138. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://s1.pull.hebrts.cn/a7f3/a9s7-598992785.ts?ctyun_app=a7f3&ctyun_stream=a9s7&ctyun_rate=1210.000' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0139. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://live.llxw.cn:8088/rftlive/b8786a5cba024cd0938dbd3268b058f5/b8786a5cba024cd0938dbd3268b058f5.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0140. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://live.llxw.cn:8088/rftlive/b8786a5cba024cd0938dbd3268b058f5/b8786a5cba024cd0938dbd3268b058f5.m3u8?hls_ctx=307fgxa7' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0141. [⑦ 播放 · HLS] 直播 HLS 第 3 跳
curl -sS -L -X GET 'https://live.llxw.cn:8088/rftlive/b8786a5cba024cd0938dbd3268b058f5/524283_1797003688704.ts?hls_ctx=307fgxa7' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0142. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://live.jztvnews.cn/lsdream/40Xc057/1000/live.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0143. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://live.jztvnews.cn/lsdream/40Xc057/1000/1796918400000/85306393D3M73_.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0144. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1769652018126032.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0145. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1769652018126032-1796732637.ts?txspiseq=108051918395365362677' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0146. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1769652054950003.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0147. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1769652054950003-1795642115.ts?txspiseq=103535089402811918138' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0148. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1769652083789030.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0149. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1769652083789030-1796639091.ts?txspiseq=101373583683607983336' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0150. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1769652109096027.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0151. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1769652109096027-1796639881.ts?txspiseq=10461580569809627063' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0152. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1769652136365000.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0153. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1769652136365000-1795647115.ts?txspiseq=105964760511004722187' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0154. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1769652168071023.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0155. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1769652168071023-1795630134.ts?txspiseq=101805929247201985942' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0156. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1769652200508020.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0157. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1769652200508020-1796641049.ts?txspiseq=10605695757885644291' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0158. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735545967595013.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0159. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735545967595013-1796794274.ts?txspiseq=107000191544263657010' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0160. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735546150395017.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0161. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735546150395017-1796751817.ts?txspiseq=106136938537366550512' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0162. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735546791130040.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0163. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735546791130040-1795653502.ts?txspiseq=108172024606253412078' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0164. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735546886977046.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0165. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735546886977046-1796479217.ts?txspiseq=109155522365373259936' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0166. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735546745882037.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0167. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735546745882037-1796959792.ts?txspiseq=1076265518665009884' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0168. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735546697341033.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0169. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735546697341033-1796753491.ts?txspiseq=106574091166430585368' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0170. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735546994821050.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0171. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735546994821050-1797001008.ts?txspiseq=101785138581796395914' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0172. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735546836103043.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0173. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735546836103043-1796645262.ts?txspiseq=10157002654775598061' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0174. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735546299241021.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0175. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735546299241021-1796462164.ts?txspiseq=1012043042008766661' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0176. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735546423467029.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0177. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735546423467029-1796644661.ts?txspiseq=106137220009970300327' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0178. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735546358166026.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0179. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735546358166026-1796736699.ts?txspiseq=104696631081203614303' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0180. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735547046115053.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0181. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://play1-qk.nmtv.cn/live/1735547046115053-1796344989.ts?txspiseq=105768815446905716104' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0182. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://lsfb.avap.jilintv.cn/zqvk7vpj/channel/7e8474e6daea44ccaa5aa2300191439e/index.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0183. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://lsfb.avap.jilintv.cn/zqvk7vpj/channel/7e8474e6daea44ccaa5aa2300191439e/1.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0184. [⑦ 播放 · HLS] 直播 HLS 第 3 跳
curl -sS -L -X GET 'https://lsfb.avap.jilintv.cn/zqvk7vpj/channel/7e8474e6daea44ccaa5aa2300191439e/20260616T020028-1-25675294.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0185. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://lsfb.avap.jilintv.cn/zqvk7vpj/channel/0a76740c72b74fabae611845aa21e06a/index.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0186. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://lsfb.avap.jilintv.cn/zqvk7vpj/channel/0a76740c72b74fabae611845aa21e06a/1.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0187. [⑦ 播放 · HLS] 直播 HLS 第 3 跳
curl -sS -L -X GET 'https://lsfb.avap.jilintv.cn/zqvk7vpj/channel/0a76740c72b74fabae611845aa21e06a/20260616T020028-1-25675254.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0188. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://lsfb.avap.jilintv.cn/zqvk7vpj/channel/906341e6f19b4c4bacdc89941eb85d12/index.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0189. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://lsfb.avap.jilintv.cn/zqvk7vpj/channel/906341e6f19b4c4bacdc89941eb85d12/1.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0190. [⑦ 播放 · HLS] 直播 HLS 第 3 跳
curl -sS -L -X GET 'https://lsfb.avap.jilintv.cn/zqvk7vpj/channel/906341e6f19b4c4bacdc89941eb85d12/20260616T020028-1-25675244.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0191. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://lsfb.avap.jilintv.cn/zqvk7vpj/channel/3ffc4824dce54b92be185555923ce382/index.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0192. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://lsfb.avap.jilintv.cn/zqvk7vpj/channel/3ffc4824dce54b92be185555923ce382/1.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0193. [⑦ 播放 · HLS] 直播 HLS 第 3 跳
curl -sS -L -X GET 'https://lsfb.avap.jilintv.cn/zqvk7vpj/channel/3ffc4824dce54b92be185555923ce382/20260616T020028-1-25675245.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0194. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://lsfb.avap.jilintv.cn/zqvk7vpj/channel/b3925adaf01e41f287f482f0aea3d233/index.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0195. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://lsfb.avap.jilintv.cn/zqvk7vpj/channel/b3925adaf01e41f287f482f0aea3d233/1.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0196. [⑦ 播放 · HLS] 直播 HLS 第 3 跳
curl -sS -L -X GET 'https://lsfb.avap.jilintv.cn/zqvk7vpj/channel/b3925adaf01e41f287f482f0aea3d233/20260616T020028-1-25675222.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0197. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://stream2.jlntv.cn/jlcc/sd/live.m3u8?_upt=62fc42641745340902' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0198. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://stream2.jlntv.cn/jlcc_sd/1797002794/1797003736657.ts?_upt=868e22fd1797010936' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0199. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://stream2.jlntv.cn/jilin1/sd/live.m3u8?_upt=fc747c681743410988' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0200. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://stream2.jlntv.cn/jilin1_sd/1797002825/1797003724192.ts?_upt=a96f6eaa1797010924' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0201. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://srs.iyb983.cn/video/CYS/index.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0202. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://srs.iyb983.cn/video/CYS/20261211/ts/2341/1797003688463@9600.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0203. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://stream2.jlntv.cn/sptv/sd/live.m3u8?_upt=f27750421743154598' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0204. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://stream2.jlntv.cn/sptv_sd/1797002822/1797003730099.ts?_upt=7438259a1797010930' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0205. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://stream2.jlntv.cn/liaoyuan1/sd/live.m3u8?_upt=4394dd011743349040' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0206. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://stream2.jlntv.cn/forbid/51c604b0/0.ts?_upt=f90d03171797010954' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0207. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://stream2.jlntv.cn/baicheng1/sd/live.m3u8?_upt=38fb03bc1743340233' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0208. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://stream2.jlntv.cn/baicheng1_sd/1797003414/1797003729432.ts?_upt=7b11a91a1797010929' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0209. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://lsfb.avap.jilintv.cn/zqvk7vpj/channel/43ea5771aa44421591f9dfd2b71f1b9b/index.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0210. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://lsfb.avap.jilintv.cn/zqvk7vpj/channel/43ea5771aa44421591f9dfd2b71f1b9b/1.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0211. [⑦ 播放 · HLS] 直播 HLS 第 3 跳
curl -sS -L -X GET 'http://lsfb.avap.jilintv.cn/zqvk7vpj/channel/43ea5771aa44421591f9dfd2b71f1b9b/20261008T013758-1-1428322.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0212. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://stream2.jlntv.cn/baishan1/sd/live.m3u8?_upt=76b153931743154677' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0213. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://stream2.jlntv.cn/baishan1_sd/1797003352/1797003740570.ts?_upt=07c533d51797010940' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0214. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://idclive.hljtv.com:4430/live/hljwy_hd.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0215. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://idclive.hljtv.com:4430/live/hljwy_hd-2249920.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0216. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://idclive.hljtv.com:4430/live/hljys_hd.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0217. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://idclive.hljtv.com:4430/live/hljys_hd-2594707.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0218. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://idclive.hljtv.com:4430/live/hljxw_hd.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0219. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://idclive.hljtv.com:4430/live/hljxw_hd-2398984.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0220. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://idclive.hljtv.com:4430/live/dushi_hd.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0221. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://idclive.hljtv.com:4430/live/dushi_hd-2491529.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0222. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://idclive.hljtv.com:4430/live/hljgg_hd.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0223. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://idclive.hljtv.com:4430/live/hljgg_hd-2589301.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0224. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://rmplive.hljtv.com/live/qiqihaer.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0225. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://rmplive.hljtv.com/live/qitaihe.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0226. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://rmplive.hljtv.com/live/qitaihe-839540.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0227. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://rmplive.hljtv.com/live/hegang.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0228. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://rmplive.hljtv.com/live/hegang-272801.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0229. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://rmplive.hljtv.com/live/heihe.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0230. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://rmplive.hljtv.com/live/heihe-214511.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0231. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://rmplive.hljtv.com/live/daxinganling.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0232. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://zjcn-live-play-encrypted.jstv.com/live/jscs_live.m3u8?txSecret=94e8de3629cada53511e0013bbfa27cc&txTime=6B1C27F4' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0233. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://zjcn-live-play-encrypted.jstv.com/live/jscs_live-1795714129.ts?txspiseq=102044826777608468669' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0234. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://zjcn-live-play-encrypted.jstv.com/live/jszy_live.m3u8?txSecret=00e6a72b08462541ca74531ec3f28b4e&txTime=6B1C27F4' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0235. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://zjcn-live-play-encrypted.jstv.com/live/jszy_live-1795713304.ts?txspiseq=102952021727058424024' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0236. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://zjcn-live-play-encrypted.jstv.com/live/jsys_live.m3u8?txSecret=3f32e0fca236e0ba22286450d9e1f452&txTime=6B1C27F4' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0237. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://zjcn-live-play-encrypted.jstv.com/live/jsys_live-1795709836.ts?txspiseq=108771294730547937206' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0238. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://zjcn-live-play-encrypted.jstv.com/live/jsxw_live.m3u8?txSecret=8c59d9e5274c39513301ec0fe2c7f0f9&txTime=6B1C27F4' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0239. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://zjcn-live-play-encrypted.jstv.com/live/jsxw_live-1795712081.ts?txspiseq=10268680010541466833' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0240. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://zjcn-live-play-encrypted.jstv.com/live/jsxx_live.m3u8?txSecret=b343a3920029e7a0c5c5d0b4511759f4&txTime=6B1C27F4' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0241. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://zjcn-live-play-encrypted.jstv.com/live/jsxx_live-1795720638.ts?txspiseq=102414855282654212313' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0242. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://zjcn-live-play-encrypted.jstv.com/live/ymkt_live.m3u8?txSecret=518471afaa6e22958c2428fd83e94ef9&txTime=6B1C27F4' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0243. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://zjcn-live-play-encrypted.jstv.com/live/ymkt_live-1795707018.ts?txspiseq=106713315727095759877' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0244. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://zjcn-live-play-encrypted.jstv.com/live/changzhou.m3u8?txSecret=173b9a54d4956ca6451fb79c0c94930a&txTime=6B1C27F4' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0245. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://zjcn-live-play-encrypted.jstv.com/live/changzhou-1796738733.ts?txspiseq=103746621187150535703' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0246. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://play-qk.wzrb.com.cn/live/1728463192330572.m3u8?auth_key=2109032891-727f77061cb64723a1ace13b32355fe2-0-7ecddffead7bbd1662bf36bced4845cf' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0247. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://play-qk.wzrb.com.cn/live/play-qk.wzrb.com.cn_1728463192330572-1797003721096.ts?auth_key=2109032891-727f77061cb64723a1ace13b32355fe2-0-71cbb2bb2049f0360a3b601bdd00c7a0' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0248. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://hls.quklive.com/live/play-sh-21.quklive.com/1786269336829351.m3u8?auth_key=2108373975-c392e694efa24b488019f727154c3e3b-0-e9e4f6061d8c7f8764d17ff27f67ef9b' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0249. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://play-sh-21.quklive.com/live/play-sh-21.quklive.com_1786269336829351-1797003740410.ts?auth_key=1846749619-0-0-f2e86f195dfbe1c7b07afe35b6cc161e' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0250. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://live.ahcartv.dev.geek-zoo.cn/live/ggtv.m3u8?txSecret=dc4b32e3220de934aa38e3f8e9cfe15d&txTime=6B35F8C0' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0251. [⑨ 地址变体探测] UA 对照 · app · live.ahcartv.dev.geek-zoo.cn
curl -sS -L -X GET 'https://live.ahcartv.dev.geek-zoo.cn/live/ggtv.m3u8?txSecret=dc4b32e3220de934aa38e3f8e9cfe15d&txTime=6B35F8C0' -H 'User-Agent: Mozilla/5.0 (Linux; Android 13; V2227A Build/TP1A.220624.014; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/116.0.0.0 Mobile Safari/537.36'

# 0252. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://live.ahcartv.dev.geek-zoo.cn/live/gjtv.m3u8?txSecret=d17de021288dc173063072db72501f73&txTime=6B35F8C0' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0253. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://live.ahcartv.dev.geek-zoo.cn/live/jjshtv.m3u8?txSecret=002c5d36f8956d31be1c550b8561a1a7&txTime=6B35F8C0' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0254. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://live.ahcartv.dev.geek-zoo.cn/live/nykjtv.m3u8?txSecret=566cb22da0c8663bf5f0bca469b1f0bf&txTime=6B35F8C0' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0255. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://live.ahcartv.dev.geek-zoo.cn/live/ystv.m3u8?txSecret=f965f3cc315e5d517a91f300228cc7cb&txTime=6B35F8C0' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0256. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://live.ahcartv.dev.geek-zoo.cn/live/zytytv.m3u8?txSecret=a851730068d441dec1a5bcf3c0210b29&txTime=6B35F8C0' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0257. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://live.ahcartv.dev.geek-zoo.cn/live/hbds.m3u8?txSecret=ea62b957fe7309a56efe0793c9a6b7fb&txTime=6B35F8C0' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0258. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://zbbf2.ahbztv.com/live/416.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0259. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://58.220.78.68/zbbf2.ahbztv.com/live/416.m3u8?wsSession=fbb6c65389d70ff2547df41b-179700378466178&wsIPSercert=4d5ae3a8750aac1934f73b3094de5782&wsBindIP=2&wsserid=1172752772020018119' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0260. [⑦ 播放 · HLS] 直播 HLS 第 3 跳
curl -sS -L -X GET 'http://58.220.78.68/zbbf2.ahbztv.com/live/416/1796991741.ts?wsSession=fbb6c65389d70ff2547df41b-179700378466178&wsIPSercert=4d5ae3a8750aac1934f73b3094de5782&wsBindIP=2&wsserid=1172752772020018119&wsApp=HLS' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0261. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://live.ahcartv.dev.geek-zoo.cn/live/bbtv.m3u8?txSecret=68fd9d29cac0f83d282a45158ec61fb3&txTime=6B35F8C0' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0262. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://live.ahcartv.dev.geek-zoo.cn/live/whpd.m3u8?txSecret=41713449ef0d5922f1506c590b1bea1c&txTime=6B35F8C0' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0263. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://live.ahcartv.dev.geek-zoo.cn/live/xctv.m3u8?txSecret=f4e8522e5438381bd1674c92bf369298&txTime=6B35F8C0' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0264. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://hslive.hsnewsnet.com/lsdream/hve9Wjs/1000/live.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0265. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://play-live-hls.jxtvcn.com.cn/live-city/tv_jxtv2.m3u8?uid=0&time=1797003748&sign=e59b6113a87e0f2bcbbc487b85bf37e2' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0266. [⑨ 地址变体探测] UA 对照 · app · play-live-hls.jxtvcn.com.cn
curl -sS -L -X GET 'https://play-live-hls.jxtvcn.com.cn/live-city/tv_jxtv2.m3u8?uid=0&time=1797003748&sign=e59b6113a87e0f2bcbbc487b85bf37e2' -H 'User-Agent: Mozilla/5.0 (Linux; Android 13; V2227A Build/TP1A.220624.014; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/116.0.0.0 Mobile Safari/537.36'

# 0267. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://play-live-hls.jxtvcn.com.cn/live-city/tv_jxtv3.m3u8?uid=0&time=1797003748&sign=e59b6113a87e0f2bcbbc487b85bf37e2' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0268. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://play-live-hls.jxtvcn.com.cn/live-city/tv_jxtv5.m3u8?uid=0&time=1797003748&sign=e59b6113a87e0f2bcbbc487b85bf37e2' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0269. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://play-live-hls.jxtvcn.com.cn/live-city/tv_jxtv6.m3u8?uid=0&time=1797003748&sign=e59b6113a87e0f2bcbbc487b85bf37e2' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0270. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://play-live-hls.jxtvcn.com.cn/live-city/tv_jxtv7.m3u8?uid=0&time=1797003748&sign=e59b6113a87e0f2bcbbc487b85bf37e2' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0271. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://play-live-hls.jxtvcn.com.cn/live-city/tv_nanchang.m3u8?uid=0&time=1797003748&sign=e59b6113a87e0f2bcbbc487b85bf37e2' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0272. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://play-live-hls.jxtvcn.com.cn/live-city/tv_jiujiang.m3u8?uid=0&time=1797003748&sign=e59b6113a87e0f2bcbbc487b85bf37e2' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0273. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://play-live-hls.jxtvcn.com.cn/live-city/tv_jingdezhen.m3u8?uid=0&time=1797003748&sign=e59b6113a87e0f2bcbbc487b85bf37e2' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0274. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://play-live-hls.jxtvcn.com.cn/live-city/tv_pingxiang.m3u8?uid=0&time=1797003748&sign=e59b6113a87e0f2bcbbc487b85bf37e2' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0275. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://play-live-hls.jxtvcn.com.cn/live-city/tv_xinyu.m3u8?uid=0&time=1797003748&sign=e59b6113a87e0f2bcbbc487b85bf37e2' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0276. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://play-live-hls.jxtvcn.com.cn/live-city/tv_yingtan.m3u8?uid=0&time=1797003748&sign=e59b6113a87e0f2bcbbc487b85bf37e2' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0277. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://play-live-hls.jxtvcn.com.cn/live-city/tv_yichun.m3u8?uid=0&time=1797003748&sign=e59b6113a87e0f2bcbbc487b85bf37e2' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0278. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://play-live-hls.jxtvcn.com.cn/live-city/tv_shangrao.m3u8?uid=0&time=1797003748&sign=e59b6113a87e0f2bcbbc487b85bf37e2' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0279. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://play-live-hls.jxtvcn.com.cn/live-city/tv_jian.m3u8?uid=0&time=1797003748&sign=e59b6113a87e0f2bcbbc487b85bf37e2' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0280. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://play-live-hls.jxtvcn.com.cn/live-city/tv_fuzhou.m3u8?uid=0&time=1797003748&sign=e59b6113a87e0f2bcbbc487b85bf37e2' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0281. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://p8.vzan.com/22461/665183782701132405/live.m3u8?zbid=22461&tpid=149921269' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0282. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://pull-gy1.vzan.com/slowlive/665183782701132405/157123629493-3-1708544_3009_450832_d0_mb572856_sb572856_ms1708544.ts?vzlive=1' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0283. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://44721.hlsplay.aodianyun.com/tv_radio_44721/tv_channel_3031.m3u8?auth_key=3310696673-0-0-0a89119fd258cfc80ef8db3cbfc3e790&extra_key=OjVlA1M6NXaBp27VgwrWdnxkTx34iJChrdCA4wi2Rjq-VPDl85HsFAzyfCWsVw2SAwwrnpWzYlr8ckaC18qwAy7gCtg_rEnLiP0ti5JA9q32a6po3sDHlmrd9pUrSjQ2VoAGLXZmD_EA8_YXrUoHnnDfxDjRjzUclg6yWSDe8JE' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0284. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://44721.hlsplay.aodianyun.com/tv_radio_44721/44721.hlsplay.aodianyun.com_tv_channel_3031-1797003771658.ts?auth_key=3310696673-0-0-cc1fdbcc4dbe46f6a70c81ef5e15b05c' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0285. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://stream.jmtv.com.cn/xwzh/sd/live.m3u8?_upt=341f4b8e1791883036' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0286. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://stream.jmtv.com.cn/xwzh_sd/1797000554/1797003775611.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0287. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://34766.hlsplay.aodianyun.com/guangdianyun_34766/tv_channel_304.m3u8?auth_key=1823568925-0-0-029e91e2989e58e0887f81afe4485b1a&extra_key=Kte7zJT-asFsiEaJRPj90F13NOjoog1bU1eoSk1doXMfDUXg4tTzwE8KlfXNEx_zPaRNs4sgJ3FgjdflPwCmt5MyVCQRYTdqGtndqcnvN4ZjoCuzp2ndEuL5yI0xAfhen_Y1HVaEYCuCFDbo02J-5J2OWTzAKcanI2fiBxa3UWU' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0288. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://34766.hlsplay.aodianyun.com/guangdianyun_34766/34766.hlsplay.aodianyun.com_tv_channel_304-1797003766468.ts?auth_key=1823568925-0-0-aa2935f7e78011e9f421ed24e01e791f' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0289. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://34766.hlsplay.aodianyun.com/guangdianyun_34766/tv_channel_305.m3u8?auth_key=1823568978-0-0-7c0ec8815d2245aa2e13412fc6160e28&extra_key=fAvoillCleDVd7SvVo9lUcPACyOi-_Nn_JzNKPkrnKWHgh5SvX_PM7J0T63piuntXLcDoAhh9BiE6HGuYBx8pr6QLyHeC_KfI-eOT8aR6nZeA0_BLY7fUXUSNVSSwuvWy8Bw1SzUGEZ-9t_CHCj7HeLX--0LhqX76kvVJzMISKo' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0290. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://34766.hlsplay.aodianyun.com/guangdianyun_34766/34766.hlsplay.aodianyun.com_tv_channel_305-1797003771266.ts?auth_key=1823568978-0-0-bc6a74d0470b522f19c62d272184ca9e' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0291. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://34911-live.hlsplay.aodianyun.com/tv_radio_34911/tv_channel_2675.m3u8?auth_key=1886573920-0-0-0c874626dbcfee156191d58656a2a594&extra_key=V0tf7CZxSXJnBfZiWdYR5wB7Th40anxBp9AAfWzI0Uw4a52A9VbbaWRUR0gZyO1M7jJIFlKk56UjPdNmxrd2BRZmEBr9wylt_FxPfoMbs3t6YZyY2vToTuhS9tbzf-ELFyYHPTJxRQ7vcpy427YK17z3hxJHnQuT0aNlNtJqInE' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0292. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://34911-live.hlsplay.aodianyun.com/tv_radio_34911/34911.hlsplay.aodianyun.com_tv_channel_2675-1797003792843.ts?auth_key=1886573920-0-0-4cdaa68495c5ee13e44426cbcd505769' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0293. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://31176-live.hlsplay.aodianyun.com/lms_31176/tv_channel_64.m3u8?auth_key=3368833476-0-0-a2352eafd864983abbfcc43b5f718703&extra_key=xZGBuyU_BXzBldgqatf-hgUnD3UNs2YrgwOuUZs1PL7EueCQ6XUAz3bPuJYzxAwwnLwpw714Zcism8ET38mn91OwKUTwy9h9OrGYzZbXpOOsx5UuPi5mZvmUjMIJ4utbUe-rgInp51W8-FVedcC_MwrrMbmMq-f-ADw4R8kS5DE' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0294. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://31176-live.hlsplay.aodianyun.com/lms_31176/31176.hlsplay.aodianyun.com_tv_channel_64-1797003795100.ts?auth_key=3368833476-0-0-6405ac1dab48232e506e574d50e94873' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0295. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://31176-live.hlsplay.aodianyun.com/tv_radio_31176/tv_channel_3683.m3u8?auth_key=3368833511-0-0-e5a071c942c8a2b4247a08569e0584ba&extra_key=9-iHjLWOWOCgPQbSb5Z2-fEtor0DBejR5SIP_qPC18-yloSmqWHdiMb6btNjQ-MBAwp2dxm5Y5VWKDQx3LcTYw2l8ub8vkHlVOBp8pyilm6r7cb9b9FG4Xk2xDCEpQqFO6cHXUMzvB1qYA_nPWvCm5ZlKK7mMTzqW0xuMs1IyfM' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0296. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://31176-live.hlsplay.aodianyun.com/tv_radio_31176/31176.hlsplay.aodianyun.com_tv_channel_3683-1797003796898.ts?auth_key=3368833511-0-0-6871cf58342be73e0fa30416a23bc2f2' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0297. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://liveplay.ycrmt.cn/sxgd/zhpd.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0298. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://liveplay.ycrmt.cn/sxgd/liveplay.ycrmt.cn_zhpd-1797003763723.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0299. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://liveplay.ycrmt.cn/sxgd/lysh.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0300. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://liveplay.ycrmt.cn/sxgd/liveplay.ycrmt.cn_lysh-1797003757227.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0301. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://35848-live.hlsplay.aodianyun.com/guangdianyun_35848/tv_channel_346.m3u8?auth_key=1827562249-0-0-3d20ddee1ec840d7460ac6e3a9cb32e2&extra_key=fOKBT4wd6Ly9yyWc2DnUZK9Ki3jOG8lMk2JyW3IB3Vw2Qz0n2GmuEDSAwOXwT1MQep7g8bjXc48HDDQRGQYbrCBTwhc3JvN3RvVVvNll6R0V0XR8XapWcdErfz_T8Oen711krdRrOjqh-TsA5tzmoGXmgSo1mGkqM6UUtZsAilo' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0302. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://35848-live.hlsplay.aodianyun.com/guangdianyun_35848/35848.hlsplay.aodianyun.com_tv_channel_346-1797003772423.ts?auth_key=1827562249-0-0-30b0d17db80c744ff45e48c1dc2c5ddd' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0303. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://35848-live.hlsplay.aodianyun.com/guangdianyun_35848/tv_channel_348.m3u8?auth_key=1827562234-0-0-3a3362dd1bca568e5559d54214246b2d&extra_key=L5knV2eac1t9qWpBm7xrAnivXAkS6PPtFET3cVPD1uJ9CNJVagjyqkbvFCi261BeJL1hcFhLqBQSMyYb6-cXhEUTjcnI21o0QsWJpQeCib2FBvBy8ArTooN5Pn5uwsYRXNN8MmQtxmjGfTQI24x69QMi3zE3YhoxAOaz5nWy8GA' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0304. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://35848-live.hlsplay.aodianyun.com/guangdianyun_35848/35848.hlsplay.aodianyun.com_tv_channel_348-1797003772084.ts?auth_key=1827562234-0-0-f4ace1347523b4bdebe0937a9bec6731' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0305. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://35848-live.hlsplay.aodianyun.com/tv_radio_35848/tv_channel_3830.m3u8?auth_key=1827562193-0-0-5f84487c9b0ee9dadc58dd27c9c110ce&extra_key=6Bvehay02VjVUAe5OxqRUCrgjQILhBx-5L0hloNUNvNvD82Rxm9YD86UdE3RCAnu5dqYoXSz4K-qO-SmV7lG4tH2cw0yOncEzGI2n3ow6ZsOFw-krgf5Dbtn2JNQiuihZaZsDu4jdq2XiOGud1NpM9OUGHLFtjbNkOjwAZ0Bpng' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0306. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://35848-live.hlsplay.aodianyun.com/tv_radio_35848/35848.hlsplay.aodianyun.com_tv_channel_3830-1797003771069.ts?auth_key=1827562193-0-0-aae6e894da7e76584118333c5d9924b0' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0307. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://35848-live.hlsplay.aodianyun.com/guangdianyun_35848/tv_channel_356.m3u8?auth_key=1827562216-0-0-9f677e25bb81772bb2a03a6131bb75c2&extra_key=G_VcVY1pWkoRTaHq0duvQ0rQKmSAK1qIUqq8nZtTEaJxhVdix-FmzP_cDVb2dnPxkwScECaFuD3AZ-1SS6mcA78u0laXoaSfWuz20wVeSjmyA_pHJrV_8xoKwjEf4nL5sxNl3GSbVi8bo6jbk_Kv2MzpWyoSCdJvtu1W9RQxLws' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0308. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://35848-live.hlsplay.aodianyun.com/guangdianyun_35848/35848.hlsplay.aodianyun.com_tv_channel_356-1797003776860.ts?auth_key=1827562216-0-0-efee773fb155bf41dc71254e7be6b47e' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0309. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://pull2.ngcz.tv/SXRM/CZ20261211.m3u8?auth_key=1796953744-0-0-88d487466e26d2d4fefe0c4d34bd143c' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0310. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://pull2.ngcz.tv/SXRM/pull2.ngcz.tv_CZ20261211-1797003769329.ts?auth_key=1796953744-0-0-8f083d98cdb67603a344995486c1e6fc' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0311. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://live.changdejia.com/cdtv-pdzb/xwzh-zgst.m3u8?auth_key=1791936989-0-0-e52380b72a3ee3c60a41a8904121a166' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0312. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://live.changdejia.com/cdtv-pdzb/live.changdejia.com_xwzh-zgst-1797003794850.ts?auth_key=1791936989-0-0-bb8b5464f2a9bc0b6e5b217d714952b7' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0313. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://tencentplaybusiness.gztv.com/live/zonghes.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0314. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://tencentplaybusiness.gztv.com/live/zonghes-1796181592.ts?txspiseq=105152762381342924868' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0315. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://publive.zhrct.com/zhtv1/zhtv1.m3u8?auth_key=1846377627-0-0-0299971d8df328389d66143f799797aa' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0316. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://publive.zhrct.com/zhtv1/publive.zhrct.com_zhtv1-1797003783455.ts?auth_key=1846377627-0-0-a0f92b3f2cc7e57614facbe821cfaba0' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0317. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://live.sgmsw.cn/hls/lhx1FUeZg/playlist.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0318. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://live.sgmsw.cn/hls/lhx1FUeZg/20261211/20261211230002/lhx1FUeZg-20261211234414-58328.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0319. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://tmpstream.hyrtv.cn/xwzh/sd/live.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0320. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://livepull.hellohakka.cn/live/ch_zonghe.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0321. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://livepull.hellohakka.cn/live/ch_zonghe-599000776.ts?ctyun_app=live&ctyun_stream=ch_zonghe&ctyun_rate=1101.000' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0322. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://b.hzrtvbackup1.hztvmg.com/AppName/StreamName.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0323. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://iswtv.swrtv.com/live/xwzhpd.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0324. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://iswtv.swrtv.com/live/xwzhpd-598788433.ts?ctyun_app=live&ctyun_stream=xwzhpd&ctyun_rate=0.000' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0325. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://stream.sun0769.com/dgrtv1/mp4tv1_1500/index.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0326. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://stream.sun0769.com/dgrtv1/mp4tv1_1500/mp4tv1_1500-299500639.ts?ctyun_app=dgrtv1&ctyun_stream=mp4tv1_1500&ctyun_rate=1564.000' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0327. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://v.zsbtv.com.cn/lsdream/qTl38me/1000/live.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0328. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://v.zsbtv.com.cn/lsdream/qTl38me/1000/1796918400000/85408919D2M08.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0329. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://tidelive.jmtv.cn/lsdream/BRXH74E/800/z7ddRgH.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0330. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://yangjiang-live2.itouchtv.cn/tv/yjzh.m3u8?auth_key=1792723300-0-0-d9816e4d3fe9b1d9da2ff0cb93dc703f' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0331. [⑨ 地址变体探测] UA 对照 · app · yangjiang-live2.itouchtv.cn
curl -sS -L -X GET 'https://yangjiang-live2.itouchtv.cn/tv/yjzh.m3u8?auth_key=1792723300-0-0-d9816e4d3fe9b1d9da2ff0cb93dc703f' -H 'User-Agent: Mozilla/5.0 (Linux; Android 13; V2227A Build/TP1A.220624.014; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/116.0.0.0 Mobile Safari/537.36'

# 0332. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://gbtv-hls-wjq.zjwtv.com/zjtv/zhpd.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0333. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://maoming-live2.itouchtv.cn/tv/mmzh.m3u8?auth_key=1792723085-0-0-343016f6b6a8d375a36d06513d516fd6' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0334. [⑨ 地址变体探测] UA 对照 · app · maoming-live2.itouchtv.cn
curl -sS -L -X GET 'https://maoming-live2.itouchtv.cn/tv/mmzh.m3u8?auth_key=1792723085-0-0-343016f6b6a8d375a36d06513d516fd6' -H 'User-Agent: Mozilla/5.0 (Linux; Android 13; V2227A Build/TP1A.220624.014; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/116.0.0.0 Mobile Safari/537.36'

# 0335. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'http://livezhpd.czbtv.com:38880/live/ctvzhpd.m3u8?secret=czbtv20260101' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0336. [⑨ 地址变体探测] UA 对照 · app · livezhpd.czbtv.com:38880
curl -sS -L -X GET 'http://livezhpd.czbtv.com:38880/live/ctvzhpd.m3u8?secret=czbtv20260101' -H 'User-Agent: Mozilla/5.0 (Linux; Android 13; V2227A Build/TP1A.220624.014; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/116.0.0.0 Mobile Safari/537.36'

# 0337. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://lwhtest.cbgcloud.cn/live/cbg_cqnews.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0338. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://lwhtest.cbgcloud.cn/live/lwhtest.cbgcloud.cn_cbg_cqnews-1797003854388.ts' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0339. [⑧ 播放 · 直连] live 直连探测
curl -sS -L -X GET 'https://bzrmtlive.bzitv.cn/live/240726Bztv001001.live.flv' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023'

# 0340. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://hwapi.yntv.net/ew265l/d919nz.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0341. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://hwapi.yntv.net/ew265l/29vf20.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0342. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://hwapi.yntv.net/ew265l/b4v0s0.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0343. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://hwapi.yntv.net/6tt654/1i495z.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0344. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://hwapi.yntv.net/ew265l/5fkqnm.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0345. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://hwapi.yntv.net/ew265l/848y54.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0346. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://hwapi.yntv.net/ew265l/n944fg.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0347. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://hwapi.yntv.net/ew265l/ke88o9.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0348. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://hwapi.yntv.net/r5fc3f/4kzlat_hd.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0349. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://hwapi.yntv.net/ew265l/d543pi.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0350. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://hwapi.yntv.net/s5xpv2/9r4ei4.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0351. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://hwapi.yntv.net/7y80ii/7672o4.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0352. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://hwapi.yntv.net/ew265l/9gp7eg.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0353. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://live.vtibet.cn/live/ZYWS20261016.stream.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0354. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://live.vtibet.cn/live/ZYWS20261016.stream-599001294.ts?ctyun_app=live&ctyun_stream=ZYWS20261016.stream&ctyun_rate=2564.000' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0355. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://live.lasatv.cn/HYZH/20260114.m3u8?auth_key=1823328676-0-0-f010726bb255eac8c0aa85d86992d9dd' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0356. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'https://live.lasatv.cn/HYZH/live.lasatv.cn_20260114-1797003828930.ts?auth_key=1823328676-0-0-e987e8368f6bcc253561401bfd31afff' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0357. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://consolestream.rkzrm.cn:20323/4.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0358. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://consolestream.rkzrm.cn:20323/8.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0359. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://hls.ningxiahuangheyun.com/live/nxgg1M.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0360. [⑨ 地址变体探测] UA 对照 · app · hls.ningxiahuangheyun.com
curl -sS -L -X GET 'https://hls.ningxiahuangheyun.com/live/nxgg1M.m3u8' -H 'User-Agent: Mozilla/5.0 (Linux; Android 13; V2227A Build/TP1A.220624.014; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/116.0.0.0 Mobile Safari/537.36'

# 0361. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://hls.ningxiahuangheyun.com/live/nxjj1M.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0362. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://hls.ningxiahuangheyun.com/live/nxwl1M.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0363. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://hls.ningxiahuangheyun.com/live/nxse1M.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0364. [④ 列表分页] 频道列表 · 电视台 › 教育台  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j9/Rv3Jazicx33RhFj9dq0GKDtREn3A1b0YkAUg/AV5UqdWhnsfKfkUQiNCsss67FfRS4NiOUyxWle4g/jBnJTKHXYiqB0py3EkXjA0zGEQY0+nTuXryqU3ZomfrEWgT6sQSdaJBwauk++1DRV7nnFUV1N/pIQqW/CtjyNVFEbMeFndg5JzpwnfUq9juW4pMEuxvOlMjtSxpDMQZUPDSBTcsO9hbhAFm4QLGTsrPehnf' --data-raw 'columnId=34&cursor=0&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0365. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=42634' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVHwEx1Cv4r2N8KSD3OC9YkODdJQSOrx9l649cd00XIAk'

# 0366. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,CETV1SD_1200K/299/500/637.ts?auth_key=1797005688-0-0-ce12fd676f4389b3f71c3e1eaffba4bf' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0367. [⑦ 播放 · HLS] 直播 HLS 第 1 跳
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/geHuaLive?code=99087' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'sign: UE7Zc3aV3CmIya0b8tSeVDg+pbe+vFUwtT4QOiMXTYSDdJQSOrx9l649cd00XIAk'

# 0368. [⑦ 播放 · HLS] 直播 HLS 第 2 跳
curl -sS -L -X GET 'http://audiovisual.vsd.gehua.net.cn/live/ipcdn,SDETV-HDX1_1200K/299/500/638.ts?auth_key=1797005689-0-0-5f6296544304c523d322c6b92fb48f12' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-2047'

# 0369. [④ 列表分页] 影视列表 · 光影岁月 › 流金岁月  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/subject/getSubjectPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: jzSUiKvLeYFCxhtRtSh52bEJ3AjwihXMbbhWYXCrWyrBHvogDZsrklDPDl5V14uS0OdwLNkoAR3dul60HLQFMRiRfQyUF1mYFzKAj6uS4j5u0IGKCAj+Oj6qCDa+pIB5TFQ//nf2f8fwV72TWN8vT3JSgBZiYXY58+l/jMF0n2KqrJRY3BusDGFfDZeZb7uMzWN3aXzTBb/bv3T/GrpHHgaRWapo12ImZjUage6sCVDty6Un0L+F9VvqGsZbVYfg' --data-raw 'cursor=0&size=18&subjectId=14406&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0370. [④ 列表分页] 影视列表 · 光影岁月 › 流金岁月  第 2 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/subject/getSubjectPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: jzSUiKvLeYFCxhtRtSh52fRuUHKpFaMNGx6FfGFgoBjIwIuFuLQCyagLT85RCXLQVXfkFxvDsSIN57V2leVw+yc+ysSFSJLdJ8LAXzZ2Vzxcc9mRq+B8XeKvdl6mqoCwhXseWnQ8UdeY7LGmoiBjpcWTZ2SM1mtezfzk7wy6zalq1VTYZJv1qJzukRFcK71y+P/NXNmgyuSFU111ii0ZJ5z1H2Mze2enZhLE9j8MoRUE/0H5syd+qXlllivetju7Szq54dPU5031KEcco7MAPQ==' --data-raw 'cursor=3151.4944060585176&size=18&subjectId=14406&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0371. [④ 列表分页] 影视列表 · 光影岁月 › 流金岁月  第 3 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/subject/getSubjectPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: jzSUiKvLeYFCxhtRtSh52akurMYTa1zjV7GYnV4WHAOxdbvQn3xg3Zx/JEUfOgCaVXfkFxvDsSIN57V2leVw+yc+ysSFSJLdJ8LAXzZ2Vzxcc9mRq+B8XeKvdl6mqoCwhXseWnQ8UdeY7LGmoiBjpcWTZ2SM1mtezfzk7wy6zakUNL0Toe7X29RwtdmtMjVw+P/NXNmgyuSFU111ii0ZJ5z1H2Mze2enZhLE9j8MoRUE/0H5syd+qXlllivetju7Szq54dPU5031KEcco7MAPQ==' --data-raw 'cursor=1400.1699431167347&size=18&subjectId=14406&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0372. [⑥ 剧集清单] 剧集清单 · 女篮5号（电视剧 id=51939）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: vxCsyznFArOEDctsW3qpp4PYj2vq1/0jokQUDOJRQLVcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktxpHWFClbFoveejZSplj5z1/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=51939&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0373. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/a06f3aa8539171efb6d41776b3ce0102/9455e75ecc164c639e44a9909e3a38a1-8e2e4f2d890a5e536eef85c474110b14-hd.mp4?sign=UE7Zc3aV3CmIya0b8tSeVJwwBQqiOuk%2BQ1VR4ofuGVvzdq3Uk9D7%2FEywYnsEHyGyvzxjAPVSHFwEm1oNdMB3KgV3yFRzy9je62e3xcZHtm1Sr5ifS6R7%2FSfqYZHJb4PhmKqYHfDpCq0PZRmmV32l4kjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: UE7Zc3aV3CmIya0b8tSeVOUfBwO6CUbxZJYI32K+E7QscLgq8pnghbzNY43CAwcDgryBSeA6UP/FJbd8pSi/+c5LyIdhy6V4u2npV1s92RDwbAjKDeu5DKiSVDWRYR67O6H5iDLqbvne2bbHOCGdGg=='

# 0374. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/b4391a113c09439295648d211918ef81/ba6a6bf317f74c7f8b18d27decfdb454-0f7008515225bdf079d6b34e64a49eb0-hd.mp4?sign=UE7Zc3aV3CmIya0b8tSeVJwwBQqiOuk%2BQ1VR4ofuGVudnk3aye9JbzRElncmeJ94BV2Hu9ccZi9NVQuz7uvasPegsGmU1Jn5dTEzwl%2B7bBdnqhYpmfx36p1uOPYx%2Be%2BQQJu%2BSQzdw4foPVe7xsZ%2FoEjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: UE7Zc3aV3CmIya0b8tSeVJC6gxx1ivpnc++CR/rrD/hfBfoiYaXTJ0SYBKzecvSW+tcvfGyOuEbOD7XPQBwm6URi6jrfMZFNUfl9RgUCvWmeE6Lnbg++PFWCJgbpsc+SVA3i1guwLcVuBGlZHxYNhg=='

# 0375. [④ 列表分页] 影视列表 · 光影岁月 › 儿时记忆  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/subject/getSubjectPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: jzSUiKvLeYFCxhtRtSh52bEJ3AjwihXMbbhWYXCrWyoXdQ7y1EuD8ZALoa2YAq4N0OdwLNkoAR3dul60HLQFMRiRfQyUF1mYFzKAj6uS4j5u0IGKCAj+Oj6qCDa+pIB5TFQ//nf2f8fwV72TWN8vT/v7VKGiq+Ui+4inBEBwV1iqrJRY3BusDGFfDZeZb7uMzWN3aXzTBb/bv3T/GrpHHgaRWapo12ImZjUage6sCVDty6Un0L+F9VvqGsZbVYfg' --data-raw 'cursor=0&size=18&subjectId=14400&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0376. [⑥ 剧集清单] 剧集清单 · 黑猫警长（电视剧 id=51736）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: vxCsyznFArOEDctsW3qpp9THtOR6sSu0Z7awpCR6nw5cRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktxwUwYdXVD3fzJlAIMUULFi/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=51736&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0377. [⑥ 剧集清单] 剧集清单 · 西游记（电视剧 id=51983）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: vxCsyznFArOEDctsW3qpp4SN+4XNM/FFmxZqqI81DStcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktwXDsxPbAYc5VbZKd52bZ0v/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=51983&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0378. [⑥ 剧集清单] 剧集清单 · 大头儿子和小头爸爸（电视剧 id=51972）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: vxCsyznFArOEDctsW3qpp4imdUPI/dIHQlvtx1Ol/wpcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktyVYfRyZ19H+Lihcs8WCyYF/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=51972&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0379. [⑥ 剧集清单] 剧集清单 · 蓝皮鼠和大脸猫（电视剧 id=51973）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: vxCsyznFArOEDctsW3qpp8FZeRsdIe3iEUe4vC3Z0R5cRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktwq4cUr0dsnxiiJ/ETI835//WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=51973&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0380. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/58951151170d417a86849b4608880bfd/efb1bd9fabfd4a7aa1938340ac2c7a81-cb137ca6513900665ccd4bac6e26878b-hd.mp4?sign=UE7Zc3aV3CmIya0b8tSeVGvH7r22glVnHNvoXMSLopCFjYnr6nQxYbGslcrgc607XXWxGuChDC6hL4XMTgRVnOD1UC1zxYR8oInvkqdO0fsfXJJ%2FY9IwzGs7H21MZ%2Fpi3d%2Fs%2BovuISkFeY0Vbc1Lukjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: UE7Zc3aV3CmIya0b8tSeVJXrBlbMqgkCUMsCKOc8pVbBXkqUU0c2iiktmegEtyZzABPF7ssXpLc+XuCIesSB69ozsBUB7CbAbxRf+Vy3DcS/70aaipYXRNHHdZyrxisYp9d3JBqHJ8Di242MFiNmkQ=='

# 0381. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/cd91d650884271ee82931776b3cf0102/5317201dc1514630a913fd626cf69966-129710b5ae3c1ffb82be39d84bf35dda-hd.mp4?sign=UE7Zc3aV3CmIya0b8tSeVOT4fciD9bd6SRIsmpJYmHSC9muZsBlShGnOlaLMcQ4t7vS6Xg%2Fc8rh4f4kz9Fx%2Bbg805MGeQhy1pTHpwCZk6QUTHN%2FecgDJDFwLbkhhOvb%2BqLahZ%2F5iloLLoPohzLRQxUjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: UE7Zc3aV3CmIya0b8tSeVBUQ3FMlJdqbgDvEivW9TLYVMRVU603u0kIXPHHOHYKCxetJy75m6wsfsdMAbSCgL6RH1+ppvPabINY8gzy5ELWAAbxjMS3fu6i/SowFtwbMlscgNm/RGLnY6dmhhRnwdA=='

# 0382. [④ 列表分页] 影视列表 · 光影岁月 › 英雄儿女  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/subject/getSubjectPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: jzSUiKvLeYFCxhtRtSh52bEJ3AjwihXMbbhWYXCrWyrhQ96K4Sb1SXsXS2qHF8kt0OdwLNkoAR3dul60HLQFMRiRfQyUF1mYFzKAj6uS4j5u0IGKCAj+Oj6qCDa+pIB5TFQ//nf2f8fwV72TWN8vT5TyK1HNrhl+TZG2fG9B2fOqrJRY3BusDGFfDZeZb7uMzWN3aXzTBb/bv3T/GrpHHgaRWapo12ImZjUage6sCVDty6Un0L+F9VvqGsZbVYfg' --data-raw 'cursor=0&size=18&subjectId=14419&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0383. [④ 列表分页] 影视列表 · 光影岁月 › 英雄儿女  第 2 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/subject/getSubjectPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: jzSUiKvLeYFCxhtRtSh52cfo8O4xEM74wTgg93f2Qe+43JA4QRbvAIWCiJnS+VUJ4UPeiuEm9Ul7F0tqhxfJLdDncCzZKAEd3bpetBy0BTEYkX0MlBdZmBcygI+rkuI+btCBiggI/jo+qgg2vqSAeUxUP/539n/H8Fe9k1jfL087W9Zq8rMFODHkhv/2Fe6rqqyUWNwbrAxhXw2XmW+7jM1jd2l80wW/2790/xq6Rx4GkVmqaNdiJmY1GoHurAlQ7culJ9C/hfVb6hrGW1WH4A==' --data-raw 'cursor=900.1699497307122&size=18&subjectId=14419&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0384. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/90639291539471ef86ad7fb2780c0102/ac5485299905435f93063baa7c983735-a45d068c60e5d84c7e968b64789d4799-hd.mp4?sign=UE7Zc3aV3CmIya0b8tSeVN7MOJy42WC7HqeKRs4Rt8GCKfkR5HvFx%2BN1DGRq2HlTrW0gsRGY1oiYVw1GOWwUAYwAvXS%2FDPSQlV1llmR5dsHq7ALRZOLE3G%2BzoGlB4ymlXQ2mVvYVQ9mRWZFWVw6lWUjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: UE7Zc3aV3CmIya0b8tSeVNKh/KHic18iJYoLE/810Xpq8FA7F+zV1YhfbuKc/JGz/vaAYd8kqaDQaEpikojZwR/NEISWMv2Md9jwpLM0RMJF/sXFLzPv1pxo/PUrkFPAbfcVK7pidapiNrWtrX1jVg=='

# 0385. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/3262f2c02c2d71eeb93f35a6ecca0102/973f157ca0994e20a63eaabd3fdd4cf5-bf22c8a5255aac3b273aacaaf34f37de-hd.mp4?sign=UE7Zc3aV3CmIya0b8tSeVDXlJPcyA5%2B3ckx0Iuz%2BfUw6Rl2ilOuNr16LtpBLhWjyYzIsaVR2Iw7rLSGeCXn6WZVpKNbaVSD5zkRByCl%2B%2BaTYkKfqYbvUfuAME5gybJSzfNTCSfzLxiX0sQAShCQrHEjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: UE7Zc3aV3CmIya0b8tSeVNXBDCcGCBvm80x2aYxhNThY39j7bWbNyv/njKjzLu5RIBJXXv/pzRX33HZ17izBYY8IKlMmWiaNrprkAN0qz37rTbxqYzb+vI09f52rca28A5/WLfa37cLRtd7hBVkpgA=='

# 0386. [④ 列表分页] 影视列表 · 光影岁月 › 烽火岁月  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/subject/getSubjectPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: jzSUiKvLeYFCxhtRtSh52bEJ3AjwihXMbbhWYXCrWyqJ57r23FaCeHmL3uBAosa60OdwLNkoAR3dul60HLQFMRiRfQyUF1mYFzKAj6uS4j5u0IGKCAj+Oj6qCDa+pIB5TFQ//nf2f8fwV72TWN8vT1blz2yQdlJISfxk3nmJ/YuqrJRY3BusDGFfDZeZb7uMzWN3aXzTBb/bv3T/GrpHHgaRWapo12ImZjUage6sCVDty6Un0L+F9VvqGsZbVYfg' --data-raw 'cursor=0&size=18&subjectId=14404&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0387. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/8d43c5d6235c409981552e4075d70efb/d66c712c40fc437699e0d0b3b96862e3-55933e433b6a78168248a5751d30bbe1-hd.mp4?sign=UE7Zc3aV3CmIya0b8tSeVJ5CKNouloeU69dkZjF%2FfLl3eBfiRtVe7RnMVRe8YITZ5aMA5nwVYaFwJULOOoUxa22k6DeTCVfx43r6dmc3IZriQBYfLXegkM%2F96GLYvyEksdsAb6Mo%2FOUwIovawpWeeEjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: UE7Zc3aV3CmIya0b8tSeVK1vwRlKpEF7ithST4hqgbVOeqSKlsVwcAZMjy8r+nx/gAsvuPBI9WmQrRnCPtR8eygUoFMunw3UTcALqGPAHmRTU8BabzwNDKm2jYBfQJNjLEKE7nXvOGcW4HtM9otPag=='

# 0388. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/84035af67a0b46b69e697d392f46b4bc/ef1e4564fdd8487faa8d49d31a87d3c5-8d2a74bdbfc91e3803d7ec6dd375dd62-hd.mp4?sign=UE7Zc3aV3CmIya0b8tSeVJ5CKNouloeU69dkZjF%2FfLnwSr0g18MrZzyI55qu17isoywnOouj0qjA0CULtFay7qE0384Con5hmSpXPxX9a3GszIVf%2BnZ1u3AD9MvQlvgZ5hJmlIifUCqN502J%2BceY%2FUjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: UE7Zc3aV3CmIya0b8tSeVGYyQoDs6B6mIJKtN55OtBqEIl7GxcSwTlKFbsIFbqTGL57g2WQDCk2WuO5P2+UB+VCK1QziDcO1yBHZH6q7zXhJb+97v4IRrSYygJo4Vh2+FnIdM/w+Mtge9ZZ8tTMGxQ=='

# 0389. [④ 列表分页] 影视列表 · 光影岁月 › 光影留声  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/subject/getSubjectPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: jzSUiKvLeYFCxhtRtSh52bEJ3AjwihXMbbhWYXCrWyrfNRZc5vOSkcjwHl21gwTI0OdwLNkoAR3dul60HLQFMRiRfQyUF1mYFzKAj6uS4j5u0IGKCAj+Oj6qCDa+pIB5TFQ//nf2f8fwV72TWN8vT+f8X3a+M7MWacDsCSnWvBiqrJRY3BusDGFfDZeZb7uMzWN3aXzTBb/bv3T/GrpHHgaRWapo12ImZjUage6sCVDty6Un0L+F9VvqGsZbVYfg' --data-raw 'cursor=0&size=18&subjectId=14462&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0390. [④ 列表分页] 影视列表 · 光影岁月 › 光影留声  第 2 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/subject/getSubjectPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: jzSUiKvLeYFCxhtRtSh52ccLjl9efI0ivcXmEu0Rv5vxx5lphckIJ4rvFJZF3pdy3zUWXObzkpHI8B5dtYMEyNDncCzZKAEd3bpetBy0BTEYkX0MlBdZmBcygI+rkuI+btCBiggI/jo+qgg2vqSAeUxUP/539n/H8Fe9k1jfL081+k/scI9yjYeFJtvYW1+eqqyUWNwbrAxhXw2XmW+7jM1jd2l80wW/2790/xq6Rx4GkVmqaNdiJmY1GoHurAlQ7culJ9C/hfVb6hrGW1WH4A==' --data-raw 'cursor=500.1699673021785&size=18&subjectId=14462&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0391. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/61fbc2a6b26e44cfafedffcc4b06d8e9/226be3a0309f488d99302f06c607e393-1359ed8e772f217cf2b7232a01104bcf-hd.mp4?sign=UE7Zc3aV3CmIya0b8tSeVNovWfibaug3FrcgVZAzYIJR86LYLefv%2BdkUwMACsxIDrwCc8vuZky2Jv%2FOD3cCcQxyVnDwoeSwts5SPDKb2zSr84IuXXe26ncP4%2Bu5KDaF1kwt%2FrcCmPsF4C6l37Mby10jt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: UE7Zc3aV3CmIya0b8tSeVIrcyXJwhcER0SK6mXoQCq3Zm0wvvtArXRKfUeb9C9GC+Uf2vpzLC+bl+o6S300uJaeLHRMX4MQqPs7VCmx64w4BRnVQPYpJ26W0clhQAhCPzsIJLL7jPJwvnU9fE8eKUw=='

# 0392. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/b39b43c0874e71eeadfe0666a2ec0102/fa34e4a19a0c4836a06dc8b3ba6ac458-674bee1b59d7745ef9e2090a404b32b9-hd.mp4?sign=UE7Zc3aV3CmIya0b8tSeVNovWfibaug3FrcgVZAzYIIPA%2Fz08htQyh2yGA2tjPNPZO3wm8Wk8viPI2gEs%2B0mRQg6sCvo2xdwj023kT8Rx7aKAjNGrvEZLA5iiGGbyzdgQRm822Vde0mdvTWu57X5TUjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: UE7Zc3aV3CmIya0b8tSeVLdVxfFfHrZe8B9F3z49USB5YUENeY0GFwa0ImVWGo3DNCEkZZ0Tno8F3Vsh9e+ntAh/OQCXWfcXcVGarIOE+Ofx1uZniIrPeL8LLBmMQ9tSbfcVK7pidapiNrWtrX1jVg=='

# 0393. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j5KTApvqpTwE0bCC2wN9LRaKDtREn3A1b0YkAUg/AV5UqdWhnsfKfkUQiNCsss67FfRS4NiOUyxWle4g/jBnJTKHXYiqB0py3EkXjA0zGEQYifdR9wVCL8zRFxzhC2CLKewBwebrsnpLPPus8sZ2QuUV1N/pIQqW/CtjyNVFEbMeFndg5JzpwnfUq9juW4pMEuxvOlMjtSxpDMQZUPDSBTcsO9hbhAFm4QLGTsrPehnf' --data-raw 'columnId=28&cursor=0&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0394. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 2 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j/W8b+4n7ljffTXHSWeI3kjWsfOAyFBtPLSHvynbVeyg1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4FmXJYb0i7nI85Vc80TD6+Z1uxOU+SWSNqCl9Oa4mfRkRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=1234300.1783482493&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0395. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 3 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j/W8b+4n7ljffTXHSWeI3kjLK/wv+fcbbS/Eyp4iUspz1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4FmXJYb0i7nI85Vc80TD6+byjeJ9/mCa/8uSa+XPA/d/Rw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=1230500.1773803663&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0396. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 4 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j/W8b+4n7ljffTXHSWeI3kjufKoGxItH/V9j5zAqN8nh1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4FmXJYb0i7nI85Vc80TD6+aXNGXBvZnyX9bcEYpBSlqeRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=1228600.1770001145&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0397. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 5 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j/W8b+4n7ljffTXHSWeI3kjTOHAs4wlKcExMyyyYL1O21i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3AvXJkzGB8/W2uyzOjpE/bYRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=1226700.1764819962&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0398. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 6 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j/W8b+4n7ljffTXHSWeI3kgUj5T1ZAig7IHdvVcyJH691i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3BQWSN2UuTObWUfHkZlDYS8Rw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=1218300.1748574008&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0399. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 7 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j/W8b+4n7ljffTXHSWeI3kj/xbL+e2B82vT8KmtJK985ig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGAcreO4NAfYzHeBaC7Wld6dmIRrexnZ6NrBK+w2H0MZwFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=1215500.174037064&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0400. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 8 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j/W8b+4n7ljffTXHSWeI3khKajJKp+W2UaBj73V52mNn1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3AjLG4HbBfwz6Y++A/M/McyRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=1213300.1735873322&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0401. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 9 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j/W8b+4n7ljffTXHSWeI3ki1/KYkRZbjVGhRh24MRYlF1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3DRw2xtgpwgrlM9I+OriQOeRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=1210300.1734070098&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0402. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 10 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j/W8b+4n7ljffTXHSWeI3ki1GUIy8JK3F2vBE65hoIDp1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3CcJCHnB1fccgOscamRm3gqRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=1207400.1732258517&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0403. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 11 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j/W8b+4n7ljffTXHSWeI3khXukIz5ZuQukodNd2LSp8h1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3BEfqivbGEjWUptVrV/p+RARw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=1203200.1730445134&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0404. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 12 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j1MURaza24hfpVko5SZMIdVmPpVEKoHk8/PimLduRUfJ1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3B73HCYJMFYSes5nr6/AS9vRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=1199300.1728697475&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0405. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 13 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j1MURaza24hfpVko5SZMIdXZrrsq2y3epjVrkYWTgiV0ig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGAcreO4NAfYzHeBaC7Wld6dkIwQDJqt/qbPh7/mabvApFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=1197300.172705825&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0406. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 14 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j1MURaza24hfpVko5SZMIdXhEPkC9K0aTDKc95MR+sNlig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGNZJyOYuw9KkTEg9tC1RdDNDExs4JRyoqx6uGq3e4FYZFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=1185500.172532948&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0407. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 15 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j1MURaza24hfpVko5SZMIdVfF6ooTH7/C2wcJULer/RH1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3CrSN6rzsQ0uIgteBzLERwpRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=1177300.1723311553&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0408. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 16 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j1MURaza24hfpVko5SZMIdXIMHnUPzNFbTJxO55s/XP91i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3BR6CHeWFSGwwfGt1TNd6XIRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=1152375.8554912137&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0409. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 17 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j1MURaza24hfpVko5SZMIdVwW7fpJfNzaMctT/IAoDAa1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3BeRU+Mb8HpfEMGjtBJhcrwRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=1150612.4337967886&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0410. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 18 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j1MURaza24hfpVko5SZMIdUG7lwm48nZnhi3mD9LR5HE1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3D4Qrl4yqELe8lBsyz4+TICRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=1150608.2528885854&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0411. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 19 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j1MURaza24hfpVko5SZMIdWjB9uyY8s/vzG4vR/Cbwqk1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3AXs8bhaQ+luguIC254qOo/Rw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=1135400.1717122865&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0412. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 20 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j1MURaza24hfpVko5SZMIdVMhii1SssQ1OX1jw1CKob01i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3C+RiSdqigfGYHHaxg41Ij8Rw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=1126200.1715743942&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0413. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 21 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j1MURaza24hfpVko5SZMIdWQrF4nwQRQHDv0JgeOTDfC1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3AG++HlGpTHrLtBpDlHgvg/Rw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=1121100.1713925495&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0414. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 22 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j8OOqYXYByeWO/69iWInk2HNOjYOayX/BvWWMmipiaZh1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3Cc3IKDe9FIyS/I6pqeIQJZRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=1099100.1713925495&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0415. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 23 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j8OOqYXYByeWO/69iWInk2Hly2ms5uF8LOtgSReZwMcr1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3CLIiIUzReL/kNwAisfh9K1Rw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=1075100.1713925495&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0416. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 24 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j8OOqYXYByeWO/69iWInk2GDJYPmh63oRO+iPbNo9cNh1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3Dx37jkj2rvJU7FxgBgr97pRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=1055100.1713925493&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0417. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 25 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j8OOqYXYByeWO/69iWInk2Fk1t8/OBEEUUAfZY7IbONd1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3CVDH7ktne25xsMR4sJktwiRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=1032100.1713925493&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0418. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 26 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j8OOqYXYByeWO/69iWInk2Fu0h96B5QZmQ15PjsJdZeO1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3C2gXRM8kpeHAe1YwVF8hgZRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=1008100.1713925493&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0419. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 27 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j6LYTMb16TuwDeeqJEmhabKK/htWkRdO9g3f17HXU5rFig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGHBu8cT9wJ9MW5TadfUjhOtc96qLW4W7Pcb/C8mgrz0yFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=986100.1713925492&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0420. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 28 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j3Y99JLLtTmAbOI/a8b2xS1R01DmxdoVQK9RInFQF+iKig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGHBu8cT9wJ9MW5TadfUjhOvn9Tbjxiz+nkXqHBr64QnAFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=956100.1713925491&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0421. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 29 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j5RAkZ90WwELDTHd6MmryNyPQEsMc4f2KD47mEADQoZIig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGHBu8cT9wJ9MW5TadfUjhOuP5JEaKvfGQec6y45ND4ggFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=933100.1713925491&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0422. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 30 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j0T+L3u0q2HQy+wfos84NOmltabk0I+CRwjK2UJArBTnpbzcIjOfblZobqB1qu0K4et/Jrcsdio/BUfaA3DoBcmgUgGXs7XPO19OXlV7rqfhezqxfT7jDcj48Ws1P0lQopldeUVkLrPLX1+JFd+XBq4I/BMJiBWH2lKKFaTSBkHnh8fIxh3ZnjlxLzUPMVhf7I7uIBJebdqSvQgozhPKX4854o3Rl4vTeYJhfVCSHtpv1a/dlrbcFNz37k1+TwP9JA==' --data-raw 'columnId=28&cursor=910100.171392549&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0423. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 31 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jyw56MyoAA9pHS1m0wilK94ob0/2cDVD8Do8Wj7OXNz9ig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGHBu8cT9wJ9MW5TadfUjhOvsOTvYb7o4hxQouDeJCNzmFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=883100.1713925488&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0424. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 32 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j1+lsQ1np4XJJXJfXGIam2Aob0/2cDVD8Do8Wj7OXNz9ig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGHBu8cT9wJ9MW5TadfUjhOt4+PNKCxdpmR8PACUfgERhFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=863100.1713925488&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0425. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 33 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jyGfbPRLDbW6gd+3ZojuvNt7CpVs7XCin6KWJj5ojw+Lig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGHBu8cT9wJ9MW5TadfUjhOupvbhO6FKJdZXSwSYwS6jHFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=842100.1713925487&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0426. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 34 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j4s14G+ByaGas0e2kVBmqnDoWceWieN6QmnwVVa6EGqPig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGNAxIhWZ0gC7pVa1RK6flpU/+k/0AZMRJbElVOkbzxPMFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=818100.1713925487&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0427. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 35 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j9LWEphtAh0/2BnrGIyGZpoJOo5FQ1B0sm5oY5REdpZcig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGNAxIhWZ0gC7pVa1RK6flpX6ipwcdSnE7RTI+S2LIgHaFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=799100.1713925486&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0428. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 36 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j31zcBd0f8Mo6RMsqJ7GkfoJOo5FQ1B0sm5oY5REdpZcig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGNAxIhWZ0gC7pVa1RK6flpXaRjrwwxMjKS30ngFd8OMUFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=779100.1713925486&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0429. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 37 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jxmrhR4gYIapXprza1gW5TN3UvHJndmkl6JGU/r0+aTKig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGNAxIhWZ0gC7pVa1RK6flpUS4hS2MuFXECLAATYmjoS/FdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=759100.1713925485&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0430. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 38 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j6h6LZ2F22v8cQzjC9979rPBVDsfpKYUV1L5xvQ4ieB/ig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGNAxIhWZ0gC7pVa1RK6flpWHWqPhxTUgec+eRCNl0Y+rFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=738100.1713925485&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0431. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 39 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j5d5xNu87rLfInzn2ahhShACTd6VC2fznCdE2qI4gwKgig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGNAxIhWZ0gC7pVa1RK6flpV78LYfDg7BNKPMmRwWjLl+FdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=719100.1713925484&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0432. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 40 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j7flYrlxPjEv/yoh1Uv5VjHN+Z4///HajoBlbPA4d9yjig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGNAxIhWZ0gC7pVa1RK6flpV56yBRRN8NvqHstWfk1wLZFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=700100.1713925484&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0433. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 41 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j+iLwx/PJjZXYqOMlqqYXTUlnZmWvAM8sJnD+rDRQZtsig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGNAxIhWZ0gC7pVa1RK6flpX+5FMvzSK+OmXXCJYgV3qVFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=679100.1713925482&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0434. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 42 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j5K2ADjRQPPhjSABf4GzLMVHTKKCVLSFUtDiqV/EhRt4ig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGNAxIhWZ0gC7pVa1RK6flpU8blO1ogSmJ9OuF3xotv7dFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=656100.1713925481&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0435. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 43 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j4/CQxC4QgomAaawNmQZC01L5Z0mPF5JueMgtd5kdQzlig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGNAxIhWZ0gC7pVa1RK6flpVYkifGHgMHKPi3fgYr1SMDFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=635100.1713925481&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0436. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 44 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j0VyukKBLG7Xo5GRdWq55BaukAHKnvDh2+l1y9hAG395pbzcIjOfblZobqB1qu0K4et/Jrcsdio/BUfaA3DoBcmgUgGXs7XPO19OXlV7rqfhezqxfT7jDcj48Ws1P0lQoslOoDnu0jq0XOgKeFRFpFZjhM2Tz7QnLd/GpGygrH9Yh8fIxh3ZnjlxLzUPMVhf7I7uIBJebdqSvQgozhPKX4854o3Rl4vTeYJhfVCSHtpv1a/dlrbcFNz37k1+TwP9JA==' --data-raw 'columnId=28&cursor=615100.171392548&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0437. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 45 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j1ODNCLhr7nICS2sAhi6JA+ukAHKnvDh2+l1y9hAG395pbzcIjOfblZobqB1qu0K4et/Jrcsdio/BUfaA3DoBcmgUgGXs7XPO19OXlV7rqfhezqxfT7jDcj48Ws1P0lQomLq2Vbw9XgC01WMcxEui4a3L0QS+f/WFPd2+ytCQ9Sch8fIxh3ZnjlxLzUPMVhf7I7uIBJebdqSvQgozhPKX4854o3Rl4vTeYJhfVCSHtpv1a/dlrbcFNz37k1+TwP9JA==' --data-raw 'columnId=28&cursor=595100.171392548&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0438. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 46 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j7NSPvYFio6uEpFDRVoqChJyMFcPCYgHCnikVV79z4P+ig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGOdLJsGm3HfaRFzZnjxNFYvBlyYGjsZVO000Y4mQv/vmFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=574100.1713925479&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0439. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 47 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j0/7bWH7NvMGAm07mEg5C94yRhl9MghvZrjRyjvlv8dAig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGOdLJsGm3HfaRFzZnjxNFYv0RwKEbykStLNzxfC00Fu6FdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=551100.1713925479&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0440. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 48 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jxQYk1NV3vUIMGQsNZh4VuY5l25R+gxFAv8xynIQ/6kEig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGOdLJsGm3HfaRFzZnjxNFYv0QkCpUTcXP4DzYpXINo18FdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=532100.1713925478&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0441. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 49 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j8A+4+9Rh5hRdu+tNaaW5UN+YJq6Z3W8I+S7rS3sjh1oig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGOdLJsGm3HfaRFzZnjxNFYv3bRG4wvYzMTl3ibpEtcreFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=512100.1713925477&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0442. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 50 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j1c4m7FRwIQXRG3WnsvNMDtQ7pHaPs3aG6AlNjGfJdsC1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3CkYCD2cMK7dbmr3ZHqxauhRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=486100.17139254767&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0443. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 51 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j5oPpWIYTHfGjuXAp3zqdYljEEcbh/PVSgwMAsXiXOIWig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGOdLJsGm3HfaRFzZnjxNFYsCYs4M8pTyqf9QrAiCbh4pFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=465100.1713925476&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0444. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 52 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j3DN4gaP9+6VnYuEwwjoox9fRHltA9koIxqlB+vSf37s1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3BrJVl2HT5h5d2v8S662HuuRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=445100.17139254755&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0445. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 53 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j+zG7rSO8eJnDFXvCAdE1pmqUfZcxbq8cHEUGrjbKqMGig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGOdLJsGm3HfaRFzZnjxNFYshlndb0u3ykEFumSJHpCEGFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=424100.1713925475&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0446. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 54 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jydGw+qSqkdXQ8LBe5eu9ZAD2tkDI6PMDn3Yn63+rGSO1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3DOaoZDgtRfQbSQXmbfi1NaRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=405100.17139254743&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0447. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 55 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jykYgHdO9+SW6+VyMK5W24+INmi7o5xOtxXc5/qSk6baig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGOdLJsGm3HfaRFzZnjxNFYvCQiy/O14DdoJoyCufKPyuFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=387100.1713925474&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0448. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 56 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j98mZ8i5jTJhj+nfnVbPrWAIyTi2CsyZOejSLkU0l/XSig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGOdLJsGm3HfaRFzZnjxNFYuRDUGCrRH8ivOO4SDTCROLFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=366100.1713925473&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0449. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 57 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jzu3C31HP9r97VlWAQ1kxV2xpIXQxYfBKpRV4iSyWak/1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3CT5piWRrCyJcF4AyrCbaavRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=347100.17139254726&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0450. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 58 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j/9ympDBujpKEQB5n1YQI4n4/DpEJiG2lnV298B3dd/Qig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGPq3BhxRsvL5cuv0GKq4H6SbDOjTP3s8jyPoSLtL/Bh+FdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=327100.1713925472&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0451. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 59 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j6+bIA8C0lhltHV3377YplnfhkG1qVQHHHKm5Gw0SSmp1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3AxngvrlVJwp4zutk8yO6bnRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=307100.17139254714&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0452. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 60 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j2K/OKBBk5MHD0DNIQEVBmJqx3i1cVmDH0wtc+AU3KfCpbzcIjOfblZobqB1qu0K4et/Jrcsdio/BUfaA3DoBcmgUgGXs7XPO19OXlV7rqfhezqxfT7jDcj48Ws1P0lQosWkjWJS/uI5fKsoEMXhbnXbQ5LOSoFRTzpKO1Y70LP2h8fIxh3ZnjlxLzUPMVhf7I7uIBJebdqSvQgozhPKX4854o3Rl4vTeYJhfVCSHtpv1a/dlrbcFNz37k1+TwP9JA==' --data-raw 'columnId=28&cursor=286100.171392547&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0453. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 61 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j6IsMG+gxNcPVdirs7a689PjcQKskIsKOIS4WeymCyNE1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3CeggZkWf+xexZHjN2BDKbIRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=267100.17139254697&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0454. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 62 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jwZCr3KS/JZCvzE8iUqWzk2cT2jRsHnQ8b38F5st1Jv61i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3C1L4rSLyqXjHmAF+etLKZIRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=248100.17139254694&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0455. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 63 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jylBu9vqnqWFMFp/7j8aYmTHPjha/+AbcH7bpeKv2blw1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3A8sd5+wu676pw8PlBdGT3ARw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=230100.17139254688&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0456. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 64 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j6sOTxdGU2aP/2c8JDvzjhuYmXCz4bhBpkGybpI7vZQf1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3CY00hAi6/sjBw949xWqd/sRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=211100.17139254682&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0457. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 65 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jz/CJF74t9+PYy8hKntXoQYUvNMuKwDT3Ro+IKElaHEs1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3CLf+pJSY3QVnLWQI/DzjP2Rw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=191100.17139254676&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0458. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 66 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j45Gfko91zhjJncoxOsqGI+UUeCrS93kFCwO3gD0u6bjig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGPq3BhxRsvL5cuv0GKq4H6RRdFZlTUDdC/7zBP66xF6kFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=173100.1713925467&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0459. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 67 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j67vHXc0KZCIlXxgz1wNtwsq2JSudqTDIQaJMWWuMJvz1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3ANewg0yo8QXbJYXvmoSy/uRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=155100.17139254665&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0460. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 68 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j/jABhPCqp28xIh/Qu4vuylUrR7zZUHzvBOtXadqj6kbig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGPq3BhxRsvL5cuv0GKq4H6TJ1a1G+MTORP+LZIdvofnrFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=137100.1713925466&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0461. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 69 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j1MURaza24hfpVko5SZMIdWxZKXTiFUH4sL8TmNsGi1l1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3BR9t05aYqZyloofqGYVo0QRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=116100.17139254653&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0462. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 70 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j6LYTMb16TuwDeeqJEmhabITaSBWbkOh4XHUM9urQeGlig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGPq3BhxRsvL5cuv0GKq4H6Q/ZBiOoNSfJmgKFpsMHjbTFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=28&cursor=98100.17139254647&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0463. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 71 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jxmrhR4gYIapXprza1gW5TMGivo2u/d+fXRgji4cYUorpbzcIjOfblZobqB1qu0K4et/Jrcsdio/BUfaA3DoBcmgUgGXs7XPO19OXlV7rqfhezqxfT7jDcj48Ws1P0lQovNhkRUdgiJqW7FmqwDCQ9XQ0BXlUGEm5I7ZI37hGU1Uh8fIxh3ZnjlxLzUPMVhf7I7uIBJebdqSvQgozhPKX4854o3Rl4vTeYJhfVCSHtpv1a/dlrbcFNz37k1+TwP9JA==' --data-raw 'columnId=28&cursor=75100.1713925464&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0464. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 72 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j16WAVls2FMo5KaJJ60K/MoTWN1dKPe+soJrO9VIjOmE1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3CzwqrjFBwUYWJXHHQFQQqVRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=54100.170287897716&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0465. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 73 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jzCtdtAWNMlzhrtrYhEdDGRZ+u4zEG3EZPFKDuyFYi551i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3AgqbW1dt2vMxHcE7c8RsjkRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=33100.170287897636&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0466. [④ 列表分页] 影视列表 · 新视界 › 纪录片  第 74 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j0cWOhgduUI7B9E/FpgpLD9aO7krB4JUdXvOu0FQvUqQ1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3D/6IChE1hoQCaklwKvuZTIRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=28&cursor=14100.170287897563&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0467. [⑥ 剧集清单] 剧集清单 · 寿春城（电视剧 id=88695）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: H9/1PIm+eFBtpZ7JuUnaSKcR4N7CWUr+BuG5JTAxw4pcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUkty/S/QZSLYVjHnVW96UE1NV/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=88695&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0468. [⑥ 剧集清单] 剧集清单 · 走出茶马古道（电视剧 id=70200）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: h8jrUfWq3yaIVVlqe8E56Qi8FGEFYF2JxbetUOgH9cpcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktylYM0s2vPuzpry9gFtJQPw/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=70200&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0469. [⑥ 剧集清单] 剧集清单 · 《极致中国》第二季（电视剧 id=47227）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: EsL7KddOktZ88P4M0VjIwTdUR9Krhf9hBNgg0gbil7lcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktyMn5iiliglruc6UBjGXt2w/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=47227&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0470. [⑥ 剧集清单] 剧集清单 · 《鲜生史》第二季（电视剧 id=70650）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: h8jrUfWq3yaIVVlqe8E56R67MxfoNYdkUYm1jItPd8tcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktzkvfBRhNDOeynAXX+oedXT/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=70650&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0471. [⑥ 剧集清单] 剧集清单 · 重回长江的江豚（电视剧 id=70345）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: h8jrUfWq3yaIVVlqe8E56X11jFQ75lv0b+QCoBwKdXFcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktx9L857RqEVf8mMRbU43xmu/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=70345&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0472. [⑥ 剧集清单] 剧集清单 · 门捷列夫很忙（电视剧 id=38555）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: LT3qlarwWVmdCd1HhlrU4EAm3FHinu/TGQkcZ4X2qNpcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktyKefSOJz+Tvo74TEAKJgdT/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=38555&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0473. [⑥ 剧集清单] 剧集清单 · 非遗有新人（电视剧 id=20111）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: o/0WolWpfeUSV4uuj2wrHBcc1yuib5H7unCr3KyAoKpcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktwJxTGK75aOEsPY5rOvCfTT/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=20111&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0474. [⑥ 剧集清单] 剧集清单 · 《我们村》第二季（电视剧 id=42993）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: opbNAzzHKlYn83dJFtxYu3cwgqQVfMi8kYd76Gg9FJ1cRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktz6GF4gIqlg1AWiJnX+6IId/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=42993&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0475. [⑥ 剧集清单] 剧集清单 · 《了不起的中国创造》第二季…（电视剧 id=42551）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: opbNAzzHKlYn83dJFtxYu8GHhi73s+p53TgxcASYdDxcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktx3YKmb3TrYJGBtFxSQWcfY/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=42551&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0476. [⑥ 剧集清单] 剧集清单 · 又见三星堆（电视剧 id=13931）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: fUbY/lRx1F4QYa1DBkcsNIs2tf9FblIHpVwyj9mhFZRcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktygjt7fYz0Ho/B+Ega8ns/W/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=13931&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0477. [⑥ 剧集清单] 剧集清单 · 百年警察·香港1997（电视剧 id=40306）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: MpYjUcqLNFHseURzLyN1r+jcLj9jFNdlwAcjZwsJllNcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktxzK/vo1gDu0fqyfJwvvOp0/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=40306&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0478. [⑥ 剧集清单] 剧集清单 · 蜀道风流（电视剧 id=40295）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: MpYjUcqLNFHseURzLyN1ry81VLmU5QrMGp/SUG0cFgxcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktwEfS5WBuLHFiKZJtpNjnj9/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=40295&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0479. [⑥ 剧集清单] 剧集清单 · 时光的旋律（电视剧 id=41279）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: aWEoaYIyBZ/owTS6pvHpuOfsWOanMcc2Gov//y3Lj4pcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktxnvIVV3glzMRkTbKkziSkP/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=41279&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0480. [⑥ 剧集清单] 剧集清单 · 无声的功勋（电视剧 id=1408）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: P2/sRNyLV3Cb5TgU3U53P2FAjSsAxGN3gCmSd1hFoQad3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OriyeumLe9WOR0bVzst3xSKgnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1408&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0481. [⑥ 剧集清单] 剧集清单 · 理想照耀中国（电视剧 id=13275）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: fUbY/lRx1F4QYa1DBkcsNFhOPoG+oPILHMxngEUubg5cRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktwJF23m257lHZs7np5TJZ2d/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=13275&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0482. [⑥ 剧集清单] 剧集清单 · 八月桂花遍地开（电视剧 id=1764）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: x2GWl3Xe9T6ty440KpsG0PMLrsyiREMzJR8veronb4yd3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrjhafW/tABv9hBjEHN6CCpFnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1764&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0483. [⑥ 剧集清单] 剧集清单 · 白山黑水铸英魂（电视剧 id=23446）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: UNzu6BJpbKyQkcb4/MpxRx1zzZ+NRKdlFYvemCkmfqFcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktyMdWStzd6gB9sHjhVRrU+S/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=23446&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0484. [⑥ 剧集清单] 剧集清单 · 共产党人（电视剧 id=1758）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: x2GWl3Xe9T6ty440KpsG0LVS4gH7wpHIgyZn/1VUoved3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrgQF+s2xdozcYSiTGNMZogTnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1758&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0485. [⑥ 剧集清单] 剧集清单 · 十一书（电视剧 id=1374）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: fUbY/lRx1F4QYa1DBkcsNGj6jMWBeQGdhXseNVS4I5ed3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrhvmbzaEB4vG+PSZL4fOZZcnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1374&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0486. [⑥ 剧集清单] 剧集清单 · 坐上火车去拉萨（电视剧 id=7138）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: 9NJc0QE+3kiKlGOnNVeRUBbA9b4PhpOkSEEeK0QFkjud3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrhoeylsWgruWoA7oe953xJnnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=7138&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0487. [⑥ 剧集清单] 剧集清单 · 重回长江的麋鹿（电视剧 id=61）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: 7BaVjm74Y2uNUEeOKPyrKLAkHUeR8sXDWqY1Xe9hv7B+8ghLwttQVJ/uFh3ryOEcmGgeHHmfO1RR9NGoiBM/38rEPHB7L74K70S5DcGV/46geLOMXfyendMIgGk1W/IQ0XhcS8BZ/JesnumDcu+FxUjPjzNLTb07bK5FslDmpNtfQOP04kwSKJXMR3cqNTQCYqjd5mlvu9N1S3by3dGCLg==' --data-raw 'id=61&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0488. [⑥ 剧集清单] 剧集清单 · 西泠印社（电视剧 id=572）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: Ft6enRznL18PZyWpJfq+HUDCejbR0i34g4Q2nQlboNt+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUdlaw2NobdXogLa9Qg3xe625pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=572&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0489. [⑥ 剧集清单] 剧集清单 · 古镇里的年轻人（电视剧 id=1731）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: x2GWl3Xe9T6ty440KpsG0DS63w+CNk92deG5VxrpZl+d3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrjdTUsSonQnrm9Sp7kHnHncnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1731&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0490. [⑥ 剧集清单] 剧集清单 · 先生 叶连平（电视剧 id=57）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: Ft6enRznL18PZyWpJfq+HbAkHUeR8sXDWqY1Xe9hv7B+8ghLwttQVJ/uFh3ryOEcmGgeHHmfO1RR9NGoiBM/38rEPHB7L74K70S5DcGV/45E3UdY96tWfzBwG5MJuzMU0XhcS8BZ/JesnumDcu+FxUjPjzNLTb07bK5FslDmpNtfQOP04kwSKJXMR3cqNTQCYqjd5mlvu9N1S3by3dGCLg==' --data-raw 'id=57&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0491. [⑥ 剧集清单] 剧集清单 · 有意思的课堂（电视剧 id=1754）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: x2GWl3Xe9T6ty440KpsG0HIfa0hUgRsYrEkldZLr5fmd3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OriS61s9ksZlt6xh50wzd5rPnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1754&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0492. [⑥ 剧集清单] 剧集清单 · 无声的功勋（电视剧 id=1408）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: P2/sRNyLV3Cb5TgU3U53P2FAjSsAxGN3gCmSd1hFoQad3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrhUbXaWbM6a/LHRi9idx34Ensfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1408&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0493. [⑥ 剧集清单] 剧集清单 · 大地生灵·驰骋天地间…（电视剧 id=3555）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: eldAav1g5gM55Cb8dmORpTinVMia5XfcMJv8oAoYFZ6d3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrgXHnN3YguhtDHgA7l5crYlnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=3555&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0494. [⑥ 剧集清单] 剧集清单 · 大地生灵·昼夜觅生机…（电视剧 id=3557）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: eldAav1g5gM55Cb8dmORpUZa2DgMc8JXJgXE/F9g7lKd3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+Ori2EQOH3pmCWFBMRiOosizxnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=3557&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0495. [⑥ 剧集清单] 剧集清单 · 大地生灵·陆地的尽头…（电视剧 id=3559）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: eldAav1g5gM55Cb8dmORpfIrLzwnngKRPZV3LjsFvF+d3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrhcGagrysJ7Ci+7/9mKFYwjnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=3559&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0496. [⑥ 剧集清单] 剧集清单 · 大地生灵·生命的高原…（电视剧 id=3562）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: eldAav1g5gM55Cb8dmORpVn1na3xy+MkEfxFfNetp1Od3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrjaLLGjU6DNswlih8jTQdzQnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=3562&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0497. [⑥ 剧集清单] 剧集清单 · 生命缘·来自武汉的报道…（电视剧 id=457）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: wVbnSR7ZPJnbZE3AOhCE7EvQ/hO6K7z2Fm8NUIozXHN+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUd67QnYdRFh0F3UNEb6SZOs5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=457&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0498. [⑥ 剧集清单] 剧集清单 · 党旗下的人民海军（电视剧 id=253）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: eu8bO/d+nMbzOgYgXtXgVfmg3xOaGt/QhUnZiMKTwWd+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUeAOCMUgpqI21NuorfbmwOK5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=253&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0499. [⑥ 剧集清单] 剧集清单 · 代号221（电视剧 id=423）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: opbNAzzHKlYn83dJFtxYu/mg3xOaGt/QhUnZiMKTwWd+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUdFLQClU/C8qDjTRPpjo4Iv5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=423&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0500. [⑥ 剧集清单] 剧集清单 · 小小少年（电视剧 id=642）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: tObIlOi10bKBfjVyvLtzpUDCejbR0i34g4Q2nQlboNt+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUeujgrCwKGI4EdayLOOvvVK5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=642&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0501. [⑥ 剧集清单] 剧集清单 · 棒！少年（电视剧 id=641）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: tObIlOi10bKBfjVyvLtzpWEiSBHd3Ah4/kXxPUm1ICh+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUd1MbOg7XSwDa2hKiNn49fn5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=641&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0502. [⑥ 剧集清单] 剧集清单 · 我们都是追梦人（电视剧 id=1633）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: 17tpJGXrAAQ0wCAjaDt2tencXDcXhI8r2OuE+xrIQP+d3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+Orhgsum1yiDFVHJjhxrwbQgFnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1633&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0503. [⑥ 剧集清单] 剧集清单 · 年轻党员云在线（电视剧 id=1625）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: 17tpJGXrAAQ0wCAjaDt2tfF6D3QM3wAYw1QZSt45dcKd3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+Orh9paHo4qOhU25Qe2+uBqGhnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1625&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0504. [⑥ 剧集清单] 剧集清单 · 盛会（电视剧 id=1557）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rmZIFHopcCEWuHy6s+staEZa2DgMc8JXJgXE/F9g7lKd3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+Orgi7F7GT6UY+JGWJguewTUpnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1557&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0505. [⑥ 剧集清单] 剧集清单 · 山里娃冰球队（电视剧 id=634）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: Hdf+X3AngmMg6Ggnk2G7Jf4HthYycANwBgFi51fDSpB+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUfQxUxyi7ID6jCKJzQvRNM25pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=634&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0506. [⑥ 剧集清单] 剧集清单 · 简单的快乐（电视剧 id=632）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: Hdf+X3AngmMg6Ggnk2G7JUDCejbR0i34g4Q2nQlboNt+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUd9MRqfK/Rh631VutDlUyQa5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=632&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0507. [⑥ 剧集清单] 剧集清单 · 破雪而上（电视剧 id=633）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: Hdf+X3AngmMg6Ggnk2G7Jfmg3xOaGt/QhUnZiMKTwWd+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUdumNQz81CIDuqKeVobxMMP5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=633&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0508. [⑥ 剧集清单] 剧集清单 · 我让冰嬉“活”起来（电视剧 id=636）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: Hdf+X3AngmMg6Ggnk2G7JXLyjdZ/UMqNx2AN6rEd2sR+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUfZAL4AUD3mXMw/k6MfhuKE5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=636&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0509. [⑥ 剧集清单] 剧集清单 · 欢乐冰蹴球（电视剧 id=635）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: Hdf+X3AngmMg6Ggnk2G7JWlaON8MNjdk3/TniwgrQOh+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUcEznYfG8RS13L99AmjzUpZ5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=635&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0510. [⑥ 剧集清单] 剧集清单 · 与你为邻（电视剧 id=60）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: YobTXgNgy7Vmty5GREqnp7AkHUeR8sXDWqY1Xe9hv7B+8ghLwttQVJ/uFh3ryOEcmGgeHHmfO1RR9NGoiBM/38rEPHB7L74K70S5DcGV/4592eAvYn9UvA/pQkQidpH80XhcS8BZ/JesnumDcu+FxUjPjzNLTb07bK5FslDmpNtfQOP04kwSKJXMR3cqNTQCYqjd5mlvu9N1S3by3dGCLg==' --data-raw 'id=60&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0511. [⑥ 剧集清单] 剧集清单 · 志同道合（电视剧 id=228）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: 90I3gUghSz0NW+2wrlhEBOIvoH4NYxRkj9Sgt/MFj6V+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUf99Twd02YCA/2C47YV9W2d5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=228&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0512. [⑥ 剧集清单] 剧集清单 · 家在青山绿水间（电视剧 id=1308）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: fUbY/lRx1F4QYa1DBkcsNGFAjSsAxGN3gCmSd1hFoQad3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+Ori7RZgRc84ySpF2LCPz25DKnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1308&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0513. [⑥ 剧集清单] 剧集清单 · 共和国医者·汉斯·米勒和中村京子的…（电视剧 id=50）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: P6d4Az/kiBCUZanRDc89jbAkHUeR8sXDWqY1Xe9hv7B+8ghLwttQVJ/uFh3ryOEcmGgeHHmfO1RR9NGoiBM/38rEPHB7L74K70S5DcGV/44G8ZbnMCyISZM8KDGK05zy0XhcS8BZ/JesnumDcu+FxUjPjzNLTb07bK5FslDmpNtfQOP04kwSKJXMR3cqNTQCYqjd5mlvu9N1S3by3dGCLg==' --data-raw 'id=50&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0514. [⑥ 剧集清单] 剧集清单 · 共和国医者·李桓英（电视剧 id=11）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: onnlEwCUAT7E2QOx0h8k4rAkHUeR8sXDWqY1Xe9hv7B+8ghLwttQVJ/uFh3ryOEcmGgeHHmfO1RR9NGoiBM/38rEPHB7L74K70S5DcGV/47D1y8myt20OeOXAfPnOa3Q0XhcS8BZ/JesnumDcu+FxUjPjzNLTb07bK5FslDmpNtfQOP04kwSKJXMR3cqNTQCYqjd5mlvu9N1S3by3dGCLg==' --data-raw 'id=11&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0515. [⑥ 剧集清单] 剧集清单 · 幸存者（电视剧 id=1511）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rmZIFHopcCEWuHy6s+staPfob9yhi3VPw89Pbwc3XLed3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrhnJA0y90nmENVj8p261f77nsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1511&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0516. [⑥ 剧集清单] 剧集清单 · 沙漠人家（电视剧 id=1509）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rmZIFHopcCEWuHy6s+staNOE7svvpD2lIctxMNr2eB6d3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrjMENuJ6xAi6nvAe3EsNlEdnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1509&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0517. [⑥ 剧集清单] 剧集清单 · 追春光的年轻人（电视剧 id=1667）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: 17tpJGXrAAQ0wCAjaDt2tQxybSbOJqERTxUFzI3hpmed3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrgvGq5ta5kZu1vUSW1kUtDCnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1667&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0518. [⑥ 剧集清单] 剧集清单 · 人间世（电视剧 id=257）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: eu8bO/d+nMbzOgYgXtXgVUvQ/hO6K7z2Fm8NUIozXHN+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUe4yQAIroPU/5rnaqHdaQup5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=257&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0519. [⑥ 剧集清单] 剧集清单 · 巡逻现场实录（电视剧 id=296）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: 4hYLizVdkQ3fU1RPh5eESXLyjdZ/UMqNx2AN6rEd2sR+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUcDMsL43+knyOf2RJ4vInh45pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=296&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0520. [⑥ 剧集清单] 剧集清单 · 山水人和（电视剧 id=1515）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rmZIFHopcCEWuHy6s+staLyJpydrmEB9z58OSaysTfmd3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OriI2azsKUGS808VuG4aGCj1nsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1515&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0521. [⑥ 剧集清单] 剧集清单 · 让我们一起飞翔（电视剧 id=1550）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rmZIFHopcCEWuHy6s+staEucj4mDZoHmufZwjnzcq/ed3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+Orj9yo1TP7CUQv2UPVM9dnBmnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1550&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0522. [⑥ 剧集清单] 剧集清单 · 查干萨依的八月（电视剧 id=1514）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rmZIFHopcCEWuHy6s+staMm0liuRNZkCovhKqRHtBXSd3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrhuPJJOsKvR6PHH/DyzJnFDnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1514&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0523. [⑥ 剧集清单] 剧集清单 · 养驴记（电视剧 id=1319）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: fUbY/lRx1F4QYa1DBkcsNHBHWlbTJ9j7IPi10mxfWDWd3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+Org4V01YS9TiLriS/wtpQZxjnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1319&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0524. [⑥ 剧集清单] 剧集清单 · 家是玉麦 国是中国（电视剧 id=1292）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: EuBxU5XqOaX1CzMDDC+Gt5PAGMK7W8TcrPWVvMt18t+d3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+Orh2VLXcj8cJ4/nnXZShHTgAnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1292&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0525. [⑥ 剧集清单] 剧集清单 · 追光者:脱贫攻坚人物志…（电视剧 id=648）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: tObIlOi10bKBfjVyvLtzpeIvoH4NYxRkj9Sgt/MFj6V+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUff0MhXckJ9C62X7DRDC0zI5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=648&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0526. [⑥ 剧集清单] 剧集清单 · 劳生不悔（电视剧 id=1628）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: 17tpJGXrAAQ0wCAjaDt2tcLdRl1wbL2UZ6h2DuvibGWd3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrglzqDoCdYCmtsAKdJPN+LKnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1628&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0527. [⑥ 剧集清单] 剧集清单 · 国医有方（电视剧 id=637）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: Hdf+X3AngmMg6Ggnk2G7JUvQ/hO6K7z2Fm8NUIozXHN+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUcGF+Zu7BdR2fYFG4Emv94o5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=637&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0528. [⑥ 剧集清单] 剧集清单 · 金银潭实拍80天（电视剧 id=507）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: P6d4Az/kiBCUZanRDc89jUvQ/hO6K7z2Fm8NUIozXHN+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUfH3JgcyDncoQDPD55RHDyt5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=507&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0529. [⑥ 剧集清单] 剧集清单 · 一级响应（电视剧 id=454）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: wVbnSR7ZPJnbZE3AOhCE7P4HthYycANwBgFi51fDSpB+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUcl7doWtlRZCTB2mG2Y9tSR5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=454&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0530. [⑥ 剧集清单] 剧集清单 · 武汉战疫（电视剧 id=461）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: Oj6gInECQmPt4QA88Ja8bmEiSBHd3Ah4/kXxPUm1ICh+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUd/pBb0GhQXKupWZ0iUUuyN5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=461&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0531. [⑥ 剧集清单] 剧集清单 · 生命·方舱（电视剧 id=518）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: vxCsyznFArOEDctsW3qpp+IvoH4NYxRkj9Sgt/MFj6V+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUcDnAGxmjbRHBNjutOAdYTw5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=518&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0532. [⑥ 剧集清单] 剧集清单 · 解码战疫24小时（电视剧 id=453）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: wVbnSR7ZPJnbZE3AOhCE7Pmg3xOaGt/QhUnZiMKTwWd+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUcwv5kY9cFPu27RsnMzxT5S5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=453&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0533. [⑥ 剧集清单] 剧集清单 · 今日龙抬头（电视剧 id=1547）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rmZIFHopcCEWuHy6s+staHPubIbf/CywT39hSpym5nGd3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OriAQ+lU3uG0JASbvX87zRsXnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1547&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0534. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/d0a76c0bf51371f18304e6e6d55b0102/5ae1fa8946b34b159e40eef2af5b60a3-bceb9673e4c0903bdab1458b955c25fe-hd.mp4?sign=UE7Zc3aV3CmIya0b8tSeVA2J%2BsHWS52esyi8L1Qr29DNqoPt%2BSr6IgSXWd2Q9Y8nucWMbCLKhxxgwJFYhoZFcG%2BGsfOKDHnb4fgEksR2p0SB7aAachYRVjqH%2Fni6%2Fmuc%2FH72000L1vu6wnUBjiKtj0jt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: UE7Zc3aV3CmIya0b8tSeVA2osA+Vl9lN7bLMS5TV6VkGgu/w60+vGFSsCoIm9FHt8UvcV0Npnf+XzskhAJcVY0lZ6waS5vGxYnonr21g+OhQVU5klbfqqtbHSd7bf5NMA5/WLfa37cLRtd7hBVkpgA=='

# 0535. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/1dbc687c29684c9daa6ac646a3e4b444/73533d582eea4feab2a58e2bd867842b-912535f488a0c3cfb6873013cfaf6191-hd.mp4?sign=UE7Zc3aV3CmIya0b8tSeVBKoYoW71%2F86vdy2%2B146aKfAGYbxxSDFmcDsqkxzKOoHnygBtRDpeyWWzoIO09ARCnmHKOTYQXLLj%2BB3hdwWDrqhAUzlLsZb1bR7McZTNdjbd7%2Fvmr5%2B5Z%2FYSIA2gLQd0Ujt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: UE7Zc3aV3CmIya0b8tSeVGJZY2Q5r95JDNAIvBNeBF8gtWJOWRQs9aRzXurVvZKaecC+oZ4HGqufT9Isrm9yAAGxbJDdTLQVUpywr5mfFpsGQH1V2bKlF8ZfouqCMElgLEKE7nXvOGcW4HtM9otPag=='

# 0536. [⑧ 播放 · 直连] mirror 直连探测
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/video/50b0ceceeb9271f083411776b3ce0102.mp4' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: UE7Zc3aV3CmIya0b8tSeVD+16Ydbv81hnPApc/H9r8d2TjIypg/UtUk+XhjPuamLeRDzBn7ekgi+k0RTSRGrohkNkduNgv35+qpKZqdHISc='

# 0537. [⑧ 播放 · 直连] mirror 直连探测
curl -sS -L -X GET 'https://api.chinaaudiovisual.cn/storage/video/50b0ceceeb9271f083411776b3ce0102.mp4' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: UE7Zc3aV3CmIya0b8tSeVNih2SF7lqV3Ivp9a2xNvQ52TjIypg/UtUk+XhjPuamLeRDzBn7ekgi+k0RTSRGrohkNkduNgv35+qpKZqdHISc='

# 0538. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/585cf170f94171ed87667fb2780c0102/8b394714af92402a8ca0fdae6d8b3722-255004b6a753ad6337394a7c28a68846-sd.mp4?sign=UE7Zc3aV3CmIya0b8tSeVD6ggep7xE5s1kJndDiE6A4NZrAntWm633vKX2k6e282wahlC7MstfD5gFL1lt5mHuniwDl0r4QQpSWcciNGJ527266r4D26XUHdxNgS2waVVCNU94s90KxXxihd19N5EEjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: UE7Zc3aV3CmIya0b8tSeVJqQ0zhThGg7Uzh+w9VTeNzTOy1kMjWdQCSlpVyA+mP42xVDCXuaYRh5w+09Szx5Yvw3edQW3F3cBFSbImHyUTSUfnWf3lBzyyn/ilfJytGMLZmWMiu98A1PFH7G9cTAug=='

# 0539. [④ 列表分页] 影视列表 · 新视界 › 文化  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j5pBurCBEdROILvUd8fBjxrWL748en0YOBKzZuIPV2f0plllrxvjPkvCxWjX1yZHir6YzrSymXQ1FfS0SAUWJ+a8RM9JfoZZGxJkXTqwA9Hg7nxz2QlZCd6FyPz91ucjcDfZxI6vj/pm7rVg+2xBDtJHD/kWNn9jTripfXpqbRvrN8Uy8AD/Lm43r6CMVc1ZL3vPs9a6lc6Nu6aLz0QSl/Tm3YHxkvCsMu3LSbpDXrBv' --data-raw 'columnId=327&cursor=0&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0540. [④ 列表分页] 影视列表 · 新视界 › 文化  第 2 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j6En7FAhHP1yQdSmPKz+DrurBj2ecArS6gzfERAWOZ7/1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3DO/Xg3fm31abzXSkR0EVbKRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=327&cursor=6002600.174105634&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0541. [④ 列表分页] 影视列表 · 新视界 › 文化  第 3 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jypWRy98edBhLCP3Luc4gTwp8PFdxMjVJkgQVAxfT1F01i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3D4UcFoga0/pu1CeJOs5T8uRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=327&cursor=5000200.172411792&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0542. [④ 列表分页] 影视列表 · 新视界 › 文化  第 4 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jzzxtjubpozO3ZWR1zQoJpF68Ljs7ZdaFkkA5hT0qQNc2qxVnSttLLwI9x2dWNJQ9dIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ec3yIoa7rw+iYd58891so/0GSQc9IAVWaEvtPxLByE4Vq5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=327&cursor=1054597.0467721783&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0543. [④ 列表分页] 影视列表 · 新视界 › 文化  第 5 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jzzxtjubpozO3ZWR1zQoJpE+are7CTTb7eSxfqjdaJTGYiWx6oRtNO+W4/HbIEyP/dIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ec3yIoa7rw+iYd58891so/0FKoKKdNrszjkZgDRrpIce15vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=327&cursor=1050100.1709019102&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0544. [④ 列表分页] 影视列表 · 新视界 › 文化  第 6 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jzzxtjubpozO3ZWR1zQoJpHEptdMj494+bm/t3slqB4N364wGK5GmFWY7mX/o7ppC9IUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ec3yIoa7rw+iYd58891so/0FHSj9lZA9OqvZuteYNhhtu5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=327&cursor=1035806.4204191501&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0545. [④ 列表分页] 影视列表 · 新视界 › 文化  第 7 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jzzxtjubpozO3ZWR1zQoJpGNzC9Hhyf0EIBPEcmPeMhIIyxcJDePzxdtG1/ZRVZ3YtIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ec3yIoa7rw+iYd58891so/0FbLjS9aa98y8bEtf7kKZ8q5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=327&cursor=1031900.1695086785&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0546. [④ 列表分页] 影视列表 · 新视界 › 文化  第 8 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jzzxtjubpozO3ZWR1zQoJpGWumQv8qxtK7giw6ZSO7XaDqmQpjd/IasNWJjAehyPedIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ec3yIoa7rw+iYd58891so/0EZfGU43sl5f6SvfibsnB3p5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=327&cursor=1028900.1689827297&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0547. [④ 列表分页] 影视列表 · 新视界 › 文化  第 9 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jzzxtjubpozO3ZWR1zQoJpGrOnFSToUhwj+4fwuBRRty9zc2/jy3kyS/VLBtcSpn/NIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ec3yIoa7rw+iYd58891so/0HJMtY7rbS9leMWk1TxvlJ45vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=327&cursor=1019500.1685956346&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0548. [④ 列表分页] 影视列表 · 新视界 › 文化  第 10 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jzzxtjubpozO3ZWR1zQoJpGs9ZA66oPkCFZ4ZNPXaZKhnjzRW14YXgBCdPALgTXrMtIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ec3yIoa7rw+iYd58891so/0GhgqlhrJYiyiTf4ZlV+OdK5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=327&cursor=1014600.1680800708&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0549. [④ 列表分页] 影视列表 · 新视界 › 文化  第 11 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jzzxtjubpozO3ZWR1zQoJpFdPiq8QWV4cjxpS5JT6xIi364wGK5GmFWY7mX/o7ppC9IUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ec3yIoa7rw+iYd58891so/0GZZE9AAFzYhaLH6QGwMXt/5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=327&cursor=1010600.1675310691&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0550. [④ 列表分页] 影视列表 · 新视界 › 文化  第 12 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jzzxtjubpozO3ZWR1zQoJpHPGrhHSEFpDd/LWYdbXVkq1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3BXfk+5J9+ILbKUTtgCngmKRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=327&cursor=1000000.167210988&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0551. [④ 列表分页] 影视列表 · 新视界 › 文化  第 13 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j6YxVQ2gHOGBfnitqcrX2d2fkgbmk11OGRjEaF3i5wwb1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4O58c9kJWQnehcj8/dbnI3CMdfeN17DhEEaHqfBBkVKrRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=327&cursor=73100.16707255285&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0552. [④ 列表分页] 影视列表 · 新视界 › 文化  第 14 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jypWRy98edBhLCP3Luc4gTyaB9IyPuU38KHaf1RfkTPR1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYRa2ZTiezS/QrACtp1AgAzRRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=327&cursor=50100.16707255275&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0553. [④ 列表分页] 影视列表 · 新视界 › 文化  第 15 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j9CnhWN1t08UjBMML5NxojzoNan1X8gJOEM3kj3NUR/31i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYT/UNOO3JgZB2CWm9hOpQXURw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=327&cursor=24100.16707255264&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0554. [⑥ 剧集清单] 剧集清单 · A大调单簧管协奏曲（电视剧 id=40329）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: MpYjUcqLNFHseURzLyN1rz/XrWWhbXQBxN8rX69zYzlcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktxHC5YZ+UupWcDJekfJAmWH/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=40329&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0555. [⑥ 剧集清单] 剧集清单 · G大调中提琴协奏曲（电视剧 id=40369）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: MpYjUcqLNFHseURzLyN1r94Fn4A7PKVyeY9lGaZZFNRcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktwkoNPx7orkm3auOOylkWxr/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=40369&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0556. [⑥ 剧集清单] 剧集清单 · g小调木管五重奏（电视剧 id=40385）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: MpYjUcqLNFHseURzLyN1rxJJvqr4Lgsr3T8aLTYDL6RcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktxqKItyXks6PTx+SnCCvsnV/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=40385&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0557. [⑥ 剧集清单] 剧集清单 · 贝多芬 第五交响曲（电视剧 id=40424）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: MpYjUcqLNFHseURzLyN1r2rQd0AGvQB89yyfXp8cPCdcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktwrfNZSYSSfCLcIsoeBQ1vA/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=40424&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0558. [⑥ 剧集清单] 剧集清单 · 叹·粤剧之北美行（电视剧 id=591）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: Rr6SYwC/3+EqgNJd75BaCmEiSBHd3Ah4/kXxPUm1ICh+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUedN9PuElznaztvsMP5FJi15pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=591&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0559. [⑥ 剧集清单] 剧集清单 · 跨越千年溯源中国春节习俗｜2022…（电视剧 id=1404）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: P2/sRNyLV3Cb5TgU3U53P3NTeGWAVHY1IRgEUxXwUqGd3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OriCx+UEs3kphb7CRs3UAqCrnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1404&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0560. [⑥ 剧集清单] 剧集清单 · 香事中国（电视剧 id=587）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: Ea1+OzdUOoRahjp5PSTDtUvQ/hO6K7z2Fm8NUIozXHN+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUdIdl9IWuc0Y8JzQGvHV9TK5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=587&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0561. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/70f382dd685d71f181bd1776b3ce0102/fd4ded26d9e542a88c3e9a44cc8a51b8-752d14d3b35f7b0532d55e2bf06a1f08-hd.mp4?sign=o4zg7tIR5DdQCXsyKFq7RDdmZCXJ2pweKO9Yl5fke9F%2BanuqKXkE7D2cGwcCFggTNfaxnFejdWDWBoR9eoozA4dZAipkXbR4wvScTMudlpppqiE7DIX5ou4VtvVGWzxMW8pcSmu7ngprqcADL3opekjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: o4zg7tIR5DdQCXsyKFq7RDE1n8++MhvfVNBcqpmO+1NqxcL1Y4HNApk1Fax5OZhMxoc7H3jE5dkEEcfPn1e0FnVIKUTNoo1/Z8r17VeY+AuvVY8L6EQgZuW9lG1Ayh0B1qi+DjYB5HSUSlO7VEu+kg=='

# 0562. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/ca60568d2e514be8a6ca1cdbf34f86b4/9daf41063fa64e03a36c08e21f3776ca-dcfbdf48e92122fb7745723e0c74ad84-hd.mp4?sign=o4zg7tIR5DdQCXsyKFq7RKdVj6eZjfvuUErmzGXhGbISqkB3Qdb1XxZ%2Fh%2B6Z61gfoT4vRIdUXuad9%2FW6UbmVnlpe5G9PRy%2BnyeI1gVcg7HYZxWl5VeIs3ELXFJqz5gR4oXl1RDSlLNSB3ucCQc9bZUjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: o4zg7tIR5DdQCXsyKFq7RIXaZoQRvgcqQDZT1cWyDOjNFSsuB/TESl+BB8cjNNe6HRyaJO3cYA6AKykGv5v5iKxr42caNVTwO6AwayO8BZBL6hwfVTudtfkEIyEY+ITmO6H5iDLqbvne2bbHOCGdGg=='

# 0563. [④ 列表分页] 影视列表 · 新视界 › 历史  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j/rIwD28nVgKk9oDhJlfuMXWL748en0YOBKzZuIPV2f0plllrxvjPkvCxWjX1yZHir6YzrSymXQ1FfS0SAUWJ+a8RM9JfoZZGxJkXTqwA9HgI3AKBSfLhVjLhk92VyTJhI2y/Ga4WxnqDJaDmBURs6VHD/kWNn9jTripfXpqbRvrN8Uy8AD/Lm43r6CMVc1ZL3vPs9a6lc6Nu6aLz0QSl/Tm3YHxkvCsMu3LSbpDXrBv' --data-raw 'columnId=329&cursor=0&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0564. [④ 列表分页] 影视列表 · 新视界 › 历史  第 2 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j+VMLOty1MuJG+HkcYbXCL9nTQfxO62RMEeB2m6yD1SN1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYRac/HTsR/7BgRheblM4q+vRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=329&cursor=246275.1727660668&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0565. [④ 列表分页] 影视列表 · 新视界 › 历史  第 3 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j+VMLOty1MuJG+HkcYbXCL8fWBjtVyf0PDXxKLWBMpBH2qxVnSttLLwI9x2dWNJQ9dIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpRfeOLYV7SRWfJj4eNOnRhEG5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=329&cursor=234006.81238714643&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0566. [④ 列表分页] 影视列表 · 新视界 › 历史  第 4 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j+VMLOty1MuJG+HkcYbXCL8aIBMAigNjx2IAJ+9Bn+Qc1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYSoM25OdjTWn0hLMEN9/TJMRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=329&cursor=224500.1709627116&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0567. [④ 列表分页] 影视列表 · 新视界 › 历史  第 5 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j+VMLOty1MuJG+HkcYbXCL+hQYkjtDIlSCwIMU/q7TRb1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYTIDEpdluCbnCC/G7jVR8TfRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=329&cursor=201100.1709198559&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0568. [④ 列表分页] 影视列表 · 新视界 › 历史  第 6 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j6d7uJl+r/q3iVrOE6q5lue5oQwAUUpWWimRT8nXPkFLYiWx6oRtNO+W4/HbIEyP/dIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpRfKKKKBIoe86j+h1bvAN4ua5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=329&cursor=177100.17091985582&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0569. [④ 列表分页] 影视列表 · 新视界 › 历史  第 7 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j6d7uJl+r/q3iVrOE6q5ludtgwNpvctqrbYb8HpkyY0k7WO8Ovi7k9INxLZyL4pjodIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpReEC2x0eUQaaCL5XEzxs7TU5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=329&cursor=149100.17091985574&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0570. [④ 列表分页] 影视列表 · 新视界 › 历史  第 8 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j6d7uJl+r/q3iVrOE6q5ludtJLZLl7j9cMASP0aaxi/r2qxVnSttLLwI9x2dWNJQ9dIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpReZ8rbL1bel3xsT4Dq+oOZ+5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=329&cursor=125100.17091985563&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0571. [④ 列表分页] 影视列表 · 新视界 › 历史  第 9 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j4F7Bz7Ed70FqTL9UIi35Wh3ZIqxEkWHAmw2T5O5zgKF1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYTLVcCD8SUZT5tkm0rKjy2XRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=329&cursor=98100.17091985555&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0572. [④ 列表分页] 影视列表 · 新视界 › 历史  第 10 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jz8gifHZcUhVmmFf2KjVFLJIsAhN9ucNfxCXjps56Ih01i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYSc6ujfKTC6HO9KgSvAoky4Rw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=329&cursor=77100.17091985547&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0573. [④ 列表分页] 影视列表 · 新视界 › 历史  第 11 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j6XgGzq709JP0ghujLHrCVchvz3mILY8zED7M947ccHrig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGGgug7YdK27Wiz/1crM2uT34YLrjrR4ZwnC/JdEtBx5yFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=329&cursor=58100.1709198554&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0574. [④ 列表分页] 影视列表 · 新视界 › 历史  第 12 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j64YvhRhl+K+3mz5dfNHTFD22Z94VnEwFJq2HdKZwUj1DqmQpjd/IasNWJjAehyPedIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpRcrtCuL/omvNlLxdSAs0CzS5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=329&cursor=32100.170919855307&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0575. [④ 列表分页] 影视列表 · 新视界 › 历史  第 13 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j6d7uJl+r/q3iVrOE6q5ludN5Mc8GFhYZhVs5a9ehDtK9zc2/jy3kyS/VLBtcSpn/NIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpReE4kvywlLmZNasbqZGOTf/5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=329&cursor=13100.170919855236&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0576. [⑥ 剧集清单] 剧集清单 · 王者的独白（电视剧 id=40321）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: MpYjUcqLNFHseURzLyN1r+I8u52LfhEmEuXa/zUb4z1cRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktwdTxwznQw7vYMwf8xapj7v/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=40321&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0577. [⑥ 剧集清单] 剧集清单 · 山河岁月（电视剧 id=1482）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: P2/sRNyLV3Cb5TgU3U53P6cd2tE8OlAXPJiAJ2xSE6ad3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrhRlUbqpX9P9ImLPlmYSVibnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1482&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0578. [⑥ 剧集清单] 剧集清单 · 这就是中国（电视剧 id=865）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: kN0DQL4vxAhGX1ctPvM7nmlaON8MNjdk3/TniwgrQOh+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUf+tsIR0xhDw0i6QXdDpTTF5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=865&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0579. [⑥ 剧集清单] 剧集清单 · 自信中国说（电视剧 id=837）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: 1n9EKwxgY7n+iNILpSI0AkvQ/hO6K7z2Fm8NUIozXHN+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUfRHb6yM2Dc0TQj2nSWUsTM5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=837&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0580. [⑥ 剧集清单] 剧集清单 · 三星堆：跨越千年的对视…（电视剧 id=623）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: qhJC0RpL9l1jhk6FNhMYEfmg3xOaGt/QhUnZiMKTwWd+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUfH72r+cT5j+7yuZbZ47Wa75pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=623&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0581. [⑥ 剧集清单] 剧集清单 · 在山西遇见你（电视剧 id=1505）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rmZIFHopcCEWuHy6s+staJVsLqZEK1hfguXib6JFlq2d3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrgiBQQdoD10C6S/DfPuVk9Bnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1505&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0582. [⑥ 剧集清单] 剧集清单 · 在山西遇见你（电视剧 id=1505）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rmZIFHopcCEWuHy6s+staJVsLqZEK1hfguXib6JFlq2d3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+Orid5fiijoNpeXfNv5rmw16wnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1505&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0583. [⑥ 剧集清单] 剧集清单 · 在山西遇见你（电视剧 id=1505）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rmZIFHopcCEWuHy6s+staJVsLqZEK1hfguXib6JFlq2d3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrgOD9di0CR2FjW+5+UpFdXQnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1505&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0584. [⑥ 剧集清单] 剧集清单 · 百炼成钢 ：党史上的今天…（电视剧 id=1615）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: 17tpJGXrAAQ0wCAjaDt2tbyJpydrmEB9z58OSaysTfmd3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrhxLzFl9wmqDXaiIoaP45O4nsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1615&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0585. [⑥ 剧集清单] 剧集清单 · 百炼成钢 ：党史上的今天…（电视剧 id=1615）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: 17tpJGXrAAQ0wCAjaDt2tbyJpydrmEB9z58OSaysTfmd3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+Ori4utDrkpXv6ELUYFvjZdKZnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1615&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0586. [⑥ 剧集清单] 剧集清单 · 百炼成钢 ：党史上的今天…（电视剧 id=1615）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: 17tpJGXrAAQ0wCAjaDt2tbyJpydrmEB9z58OSaysTfmd3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OriNKTKnUU5HSJ4OIe5JnC75nsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1615&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0587. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/00afcfba280071f181d61777b3cf0102/41462cf405d24b0dbc6c850ff33ea975-ef0515ed572438864f98f21b371fcec8-hd.mp4?sign=o4zg7tIR5DdQCXsyKFq7RMXu7HTd%2FqiYxLKziHiJkhatJ6ZAgSU05KsOrj2GC8bFamWZmucwcTCCqva0zZ3TgQf5eXnhyUhii3GYGgy2lrDB1lPt7XjDi6FgJFFOsGRAmqwYb3KU18lWxYs5yhiemkjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: o4zg7tIR5DdQCXsyKFq7RMurbbGBxWWj/SJH77P2Y88Z1VzVPs1fr3OZNWhWcd9LB9ZHLRjvQXX1X6TFuuv45zse/0qbC1357b1KSkTXbmMWSddBKaRfNENig2Su4JOP1qi+DjYB5HSUSlO7VEu+kg=='

# 0588. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/4cd356c56c924f0f92b95696ff49a9b5/79f1e81ab57246f2939938187a84c2b8-20750fb797570a5586c706e5b29531ea-hd.mp4?sign=o4zg7tIR5DdQCXsyKFq7RMos%2FtNvuF1o2DUA%2B8EDljJZ%2B%2FyXeLlY4BCrBwQdj%2FNTjMIP0gx8L%2BQ%2Fr0667bcbg7Og5FZ7jpiwT11Yhjr3s6GZIVHoMudmbMcl6e03UGlIRAXSfknn2TK6JFT5cQCqNkjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: o4zg7tIR5DdQCXsyKFq7RJEdrCtk/wBGHWdm9PxPEdG8I3OiXPegC8agcTIdfWK1A1WLkbvbX8WpFXBeXEux6qdmo2sFjsy/a4gRvDRTBgVhTKATFDOWISeRfcI4KqeVlscgNm/RGLnY6dmhhRnwdA=='

# 0589. [④ 列表分页] 影视列表 · 新视界 › 体育  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j5s1sEcXAeKxQm4/OQMAxzvWL748en0YOBKzZuIPV2f0plllrxvjPkvCxWjX1yZHir6YzrSymXQ1FfS0SAUWJ+a8RM9JfoZZGxJkXTqwA9HgI3AKBSfLhVjLhk92VyTJhBaYZxm4IAQvLywiY267fmJHD/kWNn9jTripfXpqbRvrN8Uy8AD/Lm43r6CMVc1ZL3vPs9a6lc6Nu6aLz0QSl/Tm3YHxkvCsMu3LSbpDXrBv' --data-raw 'columnId=334&cursor=0&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0590. [④ 列表分页] 影视列表 · 新视界 › 体育  第 2 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j6bFVnRkG9Ka9+GLXYZeuUE7PnQN19pDSGriAh6RT+MknjzRW14YXgBCdPALgTXrMtIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpRfNOiGY1eiYQnH6gDlkJtU95vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=334&cursor=2000000.1729056868&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0591. [④ 列表分页] 影视列表 · 新视界 › 体育  第 3 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j6bFVnRkG9Ka9+GLXYZeuUE6Jt7WXN27zWEKm+ptlovQ1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYTLTeI2IrJOUVZqQlRSFK1FRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=2000000.172706686&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0592. [④ 列表分页] 影视列表 · 新视界 › 体育  第 4 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j22mSl1/GS9CGPP9foFoPq8VU4gy/x9ZPjaOPVxd3PoHnjzRW14YXgBCdPALgTXrMtIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpRfdDxoSCAqWM34rqrmQE5eB5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=334&cursor=1014100.1726718678&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0593. [④ 列表分页] 影视列表 · 新视界 › 体育  第 5 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j7bIpXCazRCFrh0x7ewA/8plBGOsfiPoilmGYgQsTYym1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYSAzaFkRX8dmvYZsdbWet1KRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=995100.1726718677&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0594. [④ 列表分页] 影视列表 · 新视界 › 体育  第 6 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j7bIpXCazRCFrh0x7ewA/8ptYFDAyAmRbqR0Jdg/ftkC1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYSUzPbJPB0svZLmCeNH++Q6Rw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=977100.1726718677&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0595. [④ 列表分页] 影视列表 · 新视界 › 体育  第 7 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j7bIpXCazRCFrh0x7ewA/8oGyrgaM40sK+CzgftlusXf1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYTO23p4ILQerYCWqRZRacOPRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=958100.1726718675&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0596. [④ 列表分页] 影视列表 · 新视界 › 体育  第 8 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j7bIpXCazRCFrh0x7ewA/8rziwzbO4LpnYnu2A0K1g9k1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYRt8N9wi37PsfzJ+2DS2fTYRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=939100.1726718674&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0597. [④ 列表分页] 影视列表 · 新视界 › 体育  第 9 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j7bIpXCazRCFrh0x7ewA/8rQ7iNoGRQ/rlDRZvaSVbsT1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYSlheCQVfKamGVNfSVKyK1HRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=919100.1726718673&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0598. [④ 列表分页] 影视列表 · 新视界 › 体育  第 10 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j7bIpXCazRCFrh0x7ewA/8q915SPIjyCwvQF/84baXdL1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYSqqsNN4DzL0AM/qsHEeqPZRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=901100.1726718673&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0599. [④ 列表分页] 影视列表 · 新视界 › 体育  第 11 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jz76RNPoh/JuVvxegnvKJgB+1lmXKkGRuzv9eS2HaZhI1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYT8bGwbUi84sLXhoR9VfSoHRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=883100.1723601521&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0600. [④ 列表分页] 影视列表 · 新视界 › 体育  第 12 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jz76RNPoh/JuVvxegnvKJgASIPQ/Lp63tK8hppppD/xCig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGJSl8lzlg3/KADseo4hf0AeZ7nG/FaiFKP0O8GjJDnV+FdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=334&cursor=865100.172360152&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0601. [④ 列表分页] 影视列表 · 新视界 › 体育  第 13 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jz76RNPoh/JuVvxegnvKJgCqMSxyAYfyXy3CTKyzyoPQ1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYTZ6cWpjlhMqRqwVsCSbw4TRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=846100.1723601519&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0602. [④ 列表分页] 影视列表 · 新视界 › 体育  第 14 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jz76RNPoh/JuVvxegnvKJgBCA+26Krhpe3Jr/tnYgGW/1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYSSY+lw+GIf+REnhC+TbqczRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=828100.1723601519&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0603. [④ 列表分页] 影视列表 · 新视界 › 体育  第 15 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jz76RNPoh/JuVvxegnvKJgCT0P32giZsQ6vbaSGaqoLo1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYT+9k0FGgigXeEclFDQS0NmRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=810100.1723601518&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0604. [④ 列表分页] 影视列表 · 新视界 › 体育  第 16 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jy8x24QfiCr/Bw0t5gjrS9o78RoRKRAETcVd3PPmw2iB1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYS9THhpBJU7G8r5XVg/B7XURw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=792100.1723601517&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0605. [④ 列表分页] 影视列表 · 新视界 › 体育  第 17 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jy8x24QfiCr/Bw0t5gjrS9otWw2LPDapRifA8s9qDHs61i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYQl2OgHbQeXJdKw59X/IApDRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=774100.1723601517&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0606. [④ 列表分页] 影视列表 · 新视界 › 体育  第 18 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jy8x24QfiCr/Bw0t5gjrS9roFxAbvGE0EoS0c3We4z0o1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYS6zijs+JZA1AsgxuNMVJF0Rw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=756100.1723601515&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0607. [④ 列表分页] 影视列表 · 新视界 › 体育  第 19 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jy8x24QfiCr/Bw0t5gjrS9rDkXo4u3fig4N+jjGy6aTN1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYTj4MWjwku1axTHresmDseGRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=738100.1723601514&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0608. [④ 列表分页] 影视列表 · 新视界 › 体育  第 20 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jy8x24QfiCr/Bw0t5gjrS9qlrCXId89hfywrb6LpP81F1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYQTuE1u+HfOSfBhY6xbazzRRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=719100.1726718668&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0609. [④ 列表分页] 影视列表 · 新视界 › 体育  第 21 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jy8x24QfiCr/Bw0t5gjrS9rhhMnO1IPdFZc8mLSgT8/91i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYTlFsKgfB63yo33oTC1lOGvRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=701100.1726718667&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0610. [④ 列表分页] 影视列表 · 新视界 › 体育  第 22 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j0wOIPnQ843EWT+2M5lF2xvk2WMeD+RqiIuCi+EtUxlw1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYQCAN7xFOYK09Q8TLzbIQ1URw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=683100.1726718666&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0611. [④ 列表分页] 影视列表 · 新视界 › 体育  第 23 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j0wOIPnQ843EWT+2M5lF2xvSnJBYd58fBHcG3mBTaZ3W1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYRTeMPDDRaClUwbYM0JjCIqRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=664100.1726718666&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0612. [④ 列表分页] 影视列表 · 新视界 › 体育  第 24 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j0wOIPnQ843EWT+2M5lF2xvo+rY+vIsf0hvO5Lo9eAgB1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYQ4//elBe3NNZB5Lq62nLvvRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=646100.1726718665&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0613. [④ 列表分页] 影视列表 · 新视界 › 体育  第 25 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j0wOIPnQ843EWT+2M5lF2xv9DdCF9/dqcmHQbpyojPT41i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYQlmrdATaBYd5Opsl1gx+3qRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=628100.1726718664&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0614. [④ 列表分页] 影视列表 · 新视界 › 体育  第 26 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j0wOIPnQ843EWT+2M5lF2xsq5TGlr5/i4Yiibcg3V7t21i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYQXww1mgZRGob0Fj8LrCsABRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=610100.1726718664&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0615. [④ 列表分页] 影视列表 · 新视界 › 体育  第 27 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j5+l0ZRYD6dDYwKLtJY5tJHH103+wIW8qEWTU2U0P6Ov1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYQ+N8BZqXWTCEVZpnCh2WXfRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=592100.1726718663&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0616. [④ 列表分页] 影视列表 · 新视界 › 体育  第 28 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j5+l0ZRYD6dDYwKLtJY5tJGC/MfKviPX6BvdNo9uVljg1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYQAO63mTwq/K0lByyjVkz6gRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=573100.1726718663&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0617. [④ 列表分页] 影视列表 · 新视界 › 体育  第 29 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j5+l0ZRYD6dDYwKLtJY5tJEQA1pwuJNvHNdSEg5173R01i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYRuQeRfOk0FWUL3x4CwwUUaRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=555100.1726718661&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0618. [④ 列表分页] 影视列表 · 新视界 › 体育  第 30 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j5+l0ZRYD6dDYwKLtJY5tJGlSFqEkPJhfguh1XOAaEFAig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGE8A5Qzo6v1bfVQaIbd4v+KDITAdMJO/TxstkrZKcrbFFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=334&cursor=537100.172671866&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0619. [④ 列表分页] 影视列表 · 新视界 › 体育  第 31 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j5+l0ZRYD6dDYwKLtJY5tJFJZ51D/gm3TpOaXc8+OLoY9zc2/jy3kyS/VLBtcSpn/NIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpRfYv/d0hz033ZYiQEGnvHrj5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=334&cursor=519100.17267186596&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0620. [④ 列表分页] 影视列表 · 新视界 › 体育  第 32 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j5+l0ZRYD6dDYwKLtJY5tJFTAgVw5ALFD3DbI98oImE91i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYTuu8esHnYZxSB8Wh7ANFCIRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=502100.1726718659&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0621. [④ 列表分页] 影视列表 · 新视界 › 体育  第 33 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jzYMzC3LiN48zVYOOiXKVYeFzB9wcy6Zdatj6r10fnfr2qxVnSttLLwI9x2dWNJQ9dIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpRfXzJycdJqs/oK5zl1VsMPU5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=334&cursor=484100.17183397623&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0622. [④ 列表分页] 影视列表 · 新视界 › 体育  第 34 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jzYMzC3LiN48zVYOOiXKVYcybTpp9XHqLYMYTmUzL6qH1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYT1/j1MeQ4tKB8FShQGJ+RjRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=466100.1718339762&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0623. [④ 列表分页] 影视列表 · 新视界 › 体育  第 35 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jzYMzC3LiN48zVYOOiXKVYeKDxk0hmylFGyErQPHAyK01i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYS0XoeJ5N0L1FMiqs5hFxRgRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=448100.1718339761&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0624. [④ 列表分页] 影视列表 · 新视界 › 体育  第 36 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jzYMzC3LiN48zVYOOiXKVYc0VmuyW1ZTp3CerXiyLTTZ9zc2/jy3kyS/VLBtcSpn/NIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpReetiaa9jKc6iBZW5XSRZuT5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=334&cursor=430100.17183397606&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0625. [④ 列表分页] 影视列表 · 新视界 › 体育  第 37 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jzYMzC3LiN48zVYOOiXKVYfzDeIvJ9iCwrO97QQUTLZ2ig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGE8A5Qzo6v1bfVQaIbd4v+JPdoJxJ8cp9HV9gaO5QH9nFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=334&cursor=412100.171833976&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0626. [④ 列表分页] 影视列表 · 新视界 › 体育  第 38 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j7HPaolcRSqwBM+kEQU/tbyf5SYAwqJes8Sxy9uBQ+8z1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYQqA72RCVJyfpvxlXvtuO6mRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=394100.1718339759&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0627. [④ 列表分页] 影视列表 · 新视界 › 体育  第 39 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j7HPaolcRSqwBM+kEQU/tbyioa+BHzl2LPs0IQkxxD2X1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYT0GM7BqQxw43DbNZjteCm+Rw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=376100.1718339758&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0628. [④ 列表分页] 影视列表 · 新视界 › 体育  第 40 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j7HPaolcRSqwBM+kEQU/tbzOqYdAbObzcDSjvZN9Nnok9zc2/jy3kyS/VLBtcSpn/NIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpReKPJYSTGCFYrVshmZp4P4R5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=334&cursor=358100.17183397576&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0629. [④ 列表分页] 影视列表 · 新视界 › 体育  第 41 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j7HPaolcRSqwBM+kEQU/tbwiw8M8WsOvM8pz90ckTbFg1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYSIJRua6vB/wd2X7NgmOQ5bRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=340100.1718339757&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0630. [④ 列表分页] 影视列表 · 新视界 › 体育  第 42 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j7HPaolcRSqwBM+kEQU/tbzK3B1ay75+gzvekX6kKWMAIyxcJDePzxdtG1/ZRVZ3YtIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpRc15XwEsI/d9dsaMHRnFocW5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=334&cursor=321100.17183397565&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0631. [④ 列表分页] 影视列表 · 新视界 › 体育  第 43 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j7HPaolcRSqwBM+kEQU/tbzcHQxXRuR1yUv2abEyElk31i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYTMyN43pNcD5alhs8x82p1cRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=303100.1718339756&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0632. [④ 列表分页] 影视列表 · 新视界 › 体育  第 44 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j6bFVnRkG9Ka9+GLXYZeuUHnldQpgVnlbGjBky9blI682qxVnSttLLwI9x2dWNJQ9dIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpRc94xp50e/Cj5MhfD6lHstF5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=334&cursor=285100.17183397553&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0633. [④ 列表分页] 影视列表 · 新视界 › 体育  第 45 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j6bFVnRkG9Ka9+GLXYZeuUHNkwmnRz8Tl1wGmyPz98441i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYSrG/VLNrfKgzk3xk8hmaH/Rw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=267100.1718339755&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0634. [④ 列表分页] 影视列表 · 新视界 › 体育  第 46 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j6bFVnRkG9Ka9+GLXYZeuUGkUtM8na96UAQd/nWvFi0z7WO8Ovi7k9INxLZyL4pjodIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpRfpBvI7VkFLNV5TLmRH9/y05vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=334&cursor=249100.17183397544&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0635. [④ 列表分页] 影视列表 · 新视界 › 体育  第 47 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j6bFVnRkG9Ka9+GLXYZeuUEuKvbVNWm9rFgEa2tILj891i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYSXHDFxw/YkMnoq6h1H6obBRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=231100.1718339754&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0636. [④ 列表分页] 影视列表 · 新视界 › 体育  第 48 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j6bFVnRkG9Ka9+GLXYZeuUE5WiLbU+o9mH40FT0ZHKTu2qxVnSttLLwI9x2dWNJQ9dIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpRfQFoQVpn/bKPQllcIE7nBI5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=334&cursor=213100.17183397533&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0637. [④ 列表分页] 影视列表 · 新视界 › 体育  第 49 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j22mSl1/GS9CGPP9foFoPq+0V93Ep/8deGImXTAn+gOeDqmQpjd/IasNWJjAehyPedIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpRfsb0U7Z4P8z5KtaR75H0bS5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=334&cursor=195100.17183397527&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0638. [④ 列表分页] 影视列表 · 新视界 › 体育  第 50 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j22mSl1/GS9CGPP9foFoPq99ai1Q7PvUk/yuW/fRHL1f1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYSBdq1YrWF7hzdAXcJryL4wRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=177100.1718339752&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0639. [④ 列表分页] 影视列表 · 新视界 › 体育  第 51 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j22mSl1/GS9CGPP9foFoPq8RRh/5zIfn63hGUYz6PFE1YiWx6oRtNO+W4/HbIEyP/dIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpRdh1FIBOlbjF/0netm2D8pX5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=334&cursor=159100.17183397512&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0640. [④ 列表分页] 影视列表 · 新视界 › 体育  第 52 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j22mSl1/GS9CGPP9foFoPq+/0NAkYJMjVsrxtlUW2TfdDqmQpjd/IasNWJjAehyPedIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpReStlf700TZGQBaSLhRbrEM5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=334&cursor=141100.17183397507&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0641. [④ 列表分页] 影视列表 · 新视界 › 体育  第 53 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j22mSl1/GS9CGPP9foFoPq+tuKU+j0L1JbwdkL2nZFI8YiWx6oRtNO+W4/HbIEyP/dIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpRchZhLOU3H5mQmpvezqo0dr5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=334&cursor=122100.17183397502&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0642. [④ 列表分页] 影视列表 · 新视界 › 体育  第 54 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j22mSl1/GS9CGPP9foFoPq/ra2hJ9rSKsL5q37IuOQsw2qxVnSttLLwI9x2dWNJQ9dIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpRd/QzHsYvdBPO6LaxOkZgri5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=334&cursor=104100.17054560223&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0643. [④ 列表分页] 影视列表 · 新视界 › 体育  第 55 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jz76RNPoh/JuVvxegnvKJgCoEGJv2uKiqCFmyHMYBNBC1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYS77yLWqbN5d2NeQR2ErWtrRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=85100.16867101663&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0644. [④ 列表分页] 影视列表 · 新视界 › 体育  第 56 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j0wOIPnQ843EWT+2M5lF2xstHtuT+epFr66RCMzsGOyD1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYTH9zNS9QRwn/frrui327N1Rw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=67100.16867101657&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0645. [④ 列表分页] 影视列表 · 新视界 › 体育  第 57 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jzYMzC3LiN48zVYOOiXKVYcun/CTCwJ6YBERCafHuY/x7WO8Ovi7k9INxLZyL4pjodIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpRcgTxkwKHk6RLyXvtkFGVHd5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=334&cursor=49100.168671016494&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0646. [④ 列表分页] 影视列表 · 新视界 › 体育  第 58 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j7HPaolcRSqwBM+kEQU/tbzOWiAThbJYST4MV2u7FJWrIyxcJDePzxdtG1/ZRVZ3YtIUUHMcPINPL/0xREhJqVG2RmSQGKMPqP4Ic1YuaFJGHnNOYgdwt9l4XV+6dl0Ecwg1P0bs9ZF0/77y72eTpRckXXbm9mzqcOqVXaJsNSRs5vitwwj9qCVBQFN2jcbvyPQ4tg+QSaiWUtGhZ4lqOjZGJdFJmN10xHOZ5DUeWg+Ix2DBmlSj02ukuNtcQw9e6g==' --data-raw 'columnId=334&cursor=31100.168671016425&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0647. [④ 列表分页] 影视列表 · 新视界 › 体育  第 59 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j22mSl1/GS9CGPP9foFoPq8D1ZIsQQy0N2JYJt3rldro1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYQpis+p7pbpbEH1/FYjiYdvRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=334&cursor=13100.16867101636&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0648. [⑥ 剧集清单] 剧集清单 · 单人花样跳绳（电视剧 id=55264）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: hkdcPeg0TIJ25yo5MRcjwK2XMTlfjxoWoQ1+/oxc+6hcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktxMcTjglf4VLOqf6wldS2kk/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=55264&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0649. [⑥ 剧集清单] 剧集清单 · 健步走线路（电视剧 id=22248）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: 90I3gUghSz0NW+2wrlhEBBSxRGoIR+/S1jFKrOdDDHxcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktxQciKHyAj9MbeFoLNIkNkM/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=22248&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0650. [⑥ 剧集清单] 剧集清单 · 跑步线路（电视剧 id=22246）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: 90I3gUghSz0NW+2wrlhEBJoOpVq2X/45dhE/ERbFyFtcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktyVRlds+tjAzZ3dM1xzjKxM/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=22246&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0651. [⑥ 剧集清单] 剧集清单 · 登山线路（电视剧 id=22247）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: 90I3gUghSz0NW+2wrlhEBE+de8MUlIl3t/ZhpX0jSGhcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktyXHGfm6aRhLRE1CKBwC/a0/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=22247&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0652. [⑥ 剧集清单] 剧集清单 · 骑行线路（电视剧 id=22245）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: 90I3gUghSz0NW+2wrlhEBB6iAnH5MJkM4lgKZAn8GS9cRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktzx3fH3MXi960tAEaArV3u3/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=22245&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0653. [⑥ 剧集清单] 剧集清单 · 青少年近视防控操（电视剧 id=13040）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: fUbY/lRx1F4QYa1DBkcsNMb6dQpBh8OvlOJJWlrQt+9cRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktzRgXs5v7va1gvdQ+BBYIRV/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=13040&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0654. [⑥ 剧集清单] 剧集清单 · 体育价值观（电视剧 id=5706）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: Ft6enRznL18PZyWpJfq+Hd9/7wFpByo6k/dYeVpMjhGd3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrhF8OEqE5irh+Kt43h+IWmMnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=5706&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0655. [⑥ 剧集清单] 剧集清单 · 武当太极剑（电视剧 id=11787）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: onnlEwCUAT7E2QOx0h8k4oaGM5jWk8hbZAE70M8179lcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUkty4ywxJ1pO2a2/ofUxmZ3ni/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=11787&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0656. [⑥ 剧集清单] 剧集清单 · 杨氏太极藏拳（电视剧 id=11789）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: onnlEwCUAT7E2QOx0h8k4n+uQGeuNypjb7Xk8JYh1udcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktwdreLv23PR2AtItX5Dvjp5/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=11789&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0657. [⑥ 剧集清单] 剧集清单 · 杨氏太极十三刀（电视剧 id=11790）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: onnlEwCUAT7E2QOx0h8k4mH1gcKvwMCMungSaQaJPDtcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktwGi1ftuFG31711NILe/2H2/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=11790&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0658. [⑥ 剧集清单] 剧集清单 · 四十二式太极拳（电视剧 id=11791）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: onnlEwCUAT7E2QOx0h8k4l5maXmkU/8Mq4zC7eiXlc1cRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktw5S2q9hetFg+L8TSg11ZaE/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=11791&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0659. [⑥ 剧集清单] 剧集清单 · 冠军说（电视剧 id=11777）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: onnlEwCUAT7E2QOx0h8k4qI7lYDloJuxc1XE0VcE+nNcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktyqcRlGJs0rRIdH/1Qu3x7Y/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=11777&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0660. [⑥ 剧集清单] 剧集清单 · 高强度运动与免疫力（电视剧 id=11779）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: onnlEwCUAT7E2QOx0h8k4pp1L5Fjfku3DygdO3uLks9cRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktwq0N/0Lb2quw9gkSQNV1ad/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=11779&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0661. [⑥ 剧集清单] 剧集清单 · 健身燃脂 就练这套!（电视剧 id=11778）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: onnlEwCUAT7E2QOx0h8k4nz55q1PICBVC6iXeAcHUINcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktwbbjsemHEjdHyATxvAR9dH/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=11778&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0662. [⑥ 剧集清单] 剧集清单 · 亲子爱眼健身操（电视剧 id=11780）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: onnlEwCUAT7E2QOx0h8k4nMS/DLKcyNd475fCJzjlxNcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktzqwMihyBtRhRph4N60CmiC/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=11780&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0663. [⑥ 剧集清单] 剧集清单 · 鲍克老师带你运动（电视剧 id=5723）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: Ft6enRznL18PZyWpJfq+HWYPJvE2sEiq5aB6GMawi+6d3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrijV+r7uCbB4IRwTndwLjpVnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=5723&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0664. [⑥ 剧集清单] 剧集清单 · 高考加油站（电视剧 id=5759）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: Ft6enRznL18PZyWpJfq+HfIrLzwnngKRPZV3LjsFvF+d3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrhIu1cWkrV4c1w/n4fMm+LPnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=5759&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0665. [⑥ 剧集清单] 剧集清单 · 弹力带健身操（电视剧 id=5747）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: Ft6enRznL18PZyWpJfq+HXPubIbf/CywT39hSpym5nGd3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+Orhsr0Uh2u6EKcnofCksrDqensfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=5747&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0666. [⑥ 剧集清单] 剧集清单 · 养生筑基功（电视剧 id=11771）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: onnlEwCUAT7E2QOx0h8k4ryBKC3TPnEuwOs5HwTr1NhcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUkty3pzzAorIMUjy2/7XPi7o2/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=11771&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0667. [⑥ 剧集清单] 剧集清单 · 冬奥之约（电视剧 id=5757）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: Ft6enRznL18PZyWpJfq+HUZa2DgMc8JXJgXE/F9g7lKd3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrhB060ovpWGRQWIN+4rxbkZnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=5757&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0668. [⑥ 剧集清单] 剧集清单 · 杨氏太极藏拳（电视剧 id=11789）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: onnlEwCUAT7E2QOx0h8k4n+uQGeuNypjb7Xk8JYh1udcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktz9EijfyAHaagVqi5YdMQzT/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=11789&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0669. [⑥ 剧集清单] 剧集清单 · 白震民太极拳二十四式…（电视剧 id=5720）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: Ft6enRznL18PZyWpJfq+HdoBl5Kxw1vjRnGJ152cA36d3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OriuQegtivbYHRG4EFOd5sSensfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=5720&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0670. [⑥ 剧集清单] 剧集清单 · 陈式太极拳56式（电视剧 id=5736）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: Ft6enRznL18PZyWpJfq+HZBnNPw5073Y/TlyT2xLgCyd3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrjjmJMzoaG+8YPWN4pJjGcfnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=5736&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0671. [⑥ 剧集清单] 剧集清单 · 杨氏太极十三刀（电视剧 id=11790）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: onnlEwCUAT7E2QOx0h8k4mH1gcKvwMCMungSaQaJPDtcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktyAcbJTEd0cn0LJ4NsxnywB/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=11790&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0672. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/509cc37357e671f1b6d51777b3cf0102/14512f6c021447f6a23fde649cfd60fd-09e02193b5d6d8852b37061ec4007241-hd.mp4?sign=o4zg7tIR5DdQCXsyKFq7RBI0OPkeNqLq8lslg7T%2BPw5kp9uq9W7ljV62LJAXnQCUjYIkBj%2FVmZjJaToVzHH7O1Joqb7DzPbshIEC%2F%2BIQ3dhVMYm5V5cs2GPmKjD1KZcjq7XEWFlpn0qdo%2FsmJjx%2FtUjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: o4zg7tIR5DdQCXsyKFq7RLrI3h6PUtxUaRxzGeuj3+/lu5KmYdKNhcZ5P12BUEN173GiHerWrv0IYoXegVGaYBK5ebj+6vq8Um93gvPEl2s2pISxIfZdTHcXTU1goA2FLEKE7nXvOGcW4HtM9otPag=='

# 0673. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/52ce11b320c64013aa14db77a9dfd24c/ba0b78fdf5124f3290a977a8c8c83b86-e211ca44ab6f09f8e46a03c736068388-hd.mp4?sign=o4zg7tIR5DdQCXsyKFq7RLJE7Sol6Onig%2BGCRE7aPGsgHFRy3wYPBXZk%2FE1G7pVEg92%2BoK7KPVosVDnJPMXzQ2jOsQ3hMviKbsgIFLpSE1tTTu%2BQisbCTDBHIkUVe%2BDy%2BwKd65zEcy3830EzBDz8%2Fkjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: o4zg7tIR5DdQCXsyKFq7RGgtZMEkLDMbZLr3e06WT/cpEerlq2hcupc/5H6tMDFuhIadh9T2m3zR783Jj7pW5E4BdqHpqhQ1KWbf9aLOCyXeuTrJMqG34rWSEHPgQqtZ1qi+DjYB5HSUSlO7VEu+kg=='

# 0674. [⑦ 播放 · HLS] 点播 HLS 第 1 跳
curl -sS -L -X GET 'http://vklqv1b8.live2.danghongyun.com/live/hls/ffcdf2ffcf333e8eb7649a06b3d04c74/95bc66f1ffbd23c733e18608d0eb52a9.m3u8' -H 'User-Agent: cnav-probe/2.0 (+node)'

# 0675. [④ 列表分页] 影视列表 · 新视界 › 影视剧  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3jzid89LY0qpI+LsEiy4X/iqKDtREn3A1b0YkAUg/AV5UqdWhnsfKfkUQiNCsss67FfRS4NiOUyxWle4g/jBnJTKHXYiqB0py3EkXjA0zGEQYDWlxduiGQGny6jBSpfAaVJ8Q3br4CX/rUplyE0O2250V1N/pIQqW/CtjyNVFEbMeFndg5JzpwnfUq9juW4pMEuxvOlMjtSxpDMQZUPDSBTcsO9hbhAFm4QLGTsrPehnf' --data-raw 'columnId=27&cursor=0&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0676. [④ 列表分页] 影视列表 · 新视界 › 影视剧  第 2 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j80CQkZ1Fdm5PjFqqe2ZJZPP8yIdi/2a8cIh/QQrqaIQig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGA1pcXbohkBp8uowUqXwGlQqMBdjYohcBYlTtvWeP84rFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=27&cursor=821997.0453210168&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0677. [④ 列表分页] 影视列表 · 新视界 › 影视剧  第 3 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j4auiH7KqQbv5uh3Wpkv4N9kcz5130j8kB+eMrb07/+Yig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGA1pcXbohkBp8uowUqXwGlQeZBnkdJT+I0dabitJlF83FdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=27&cursor=815990.0138791894&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0678. [④ 列表分页] 影视列表 · 新视界 › 影视剧  第 4 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j4auiH7KqQbv5uh3Wpkv4N+ESFAT+PS7fI648Qho4Jg5ig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGA1pcXbohkBp8uowUqXwGlTZ1zL7GAseE2ELT/EyJD/9FdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=27&cursor=813979.0762496241&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0679. [④ 列表分页] 影视列表 · 新视界 › 影视剧  第 5 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j7DyMUDP3Y4Pa786xer/xTwZ9uHiiuQRX7rVSpT/D5F9ig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGA1pcXbohkBp8uowUqXwGlQYfK1rYH5fU9byLkxDjxFJFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=27&cursor=51099.48283648085&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0680. [④ 列表分页] 影视列表 · 新视界 › 影视剧  第 6 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j1JQ6eG8T9ZJ+1aLoKXz+s96JrmDLu8jACxOaFQl33Th1i++PHp9GDgSs2biD1dn9KZZZa8b4z5LwsVo19cmR4q+mM60spl0NRX0tEgFFifmvETPSX6GWRsSZF06sAPR4CNwCgUny4VYy4ZPdlckyYSbPbEBsoaJ2C7zbphgmcNjRw/5FjZ/Y064qX16am0b6zfFMvAA/y5uN6+gjFXNWS97z7PWupXOjbumi89EEpf05t2B8ZLwrDLty0m6Q16wbw==' --data-raw 'columnId=27&cursor=49250.166437797336&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0681. [⑥ 剧集清单] 剧集清单 · 曾少年之小时侯（电视剧 id=43553）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: CcJtodIrkaMp2GBWUuaKyztOCMDN5XrbyvxnjeWlACNcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktyWKQMoq30ru8yFVoWQlWf7/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=43553&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0682. [⑥ 剧集清单] 剧集清单 · 《若你安好便是晴天》…（电视剧 id=9085）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: 8wc1h1Y0LGv0c6ASNI2zXYvOlfnTZVVV/7uQjX2I6iGd3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrguZfxLyGfusHqsTMRfKGhHnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=9085&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0683. [⑥ 剧集清单] 剧集清单 · 《你是我的荣耀》（电视剧 id=6976）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: t0Lulj9GxT+yO0nh+EHmtNiX99Dw7mEIZjyxGWOboT+d3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+Org1MUk51CthwPapkzXOMZUhnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=6976&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0684. [⑥ 剧集清单] 剧集清单 · 《冰球少年》（电视剧 id=8280）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: ETWZYBLaoDMaqdFu0c3twkyp9cI1MhPguNnlh6VgyNid3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrhY4IROz/dBcnUtb74Toc5lnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=8280&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0685. [⑥ 剧集清单] 剧集清单 · 《黄文秀》（电视剧 id=7988）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: W6fceoKMkCapctt+c4rSrBCfyYV/+L1/6QfT1LzvIXGd3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OripvrmOId3Ix3G19b3r75+unsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=7988&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0686. [⑥ 剧集清单] 剧集清单 · 《运河边的人们》（电视剧 id=4375）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: CcJtodIrkaMp2GBWUuaKyyRucaRamZdiDNl5B8Svbaqd3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+Orjeh0SyRGworjiWGxetMQaknsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=4375&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0687. [⑥ 剧集清单] 剧集清单 · 冰球少年（电视剧 id=8280）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: ETWZYBLaoDMaqdFu0c3twkyp9cI1MhPguNnlh6VgyNid3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrhZ1AMlZJj7Y/C6+vOE7Nornsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=8280&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0688. [⑥ 剧集清单] 剧集清单 · 大浪淘沙（电视剧 id=1150）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: onnlEwCUAT7E2QOx0h8k4kucj4mDZoHmufZwjnzcq/ed3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OriznPv4nlPtTtqOtW8E2w+Wnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=1150&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0689. [⑥ 剧集清单] 剧集清单 · 2021年度网络推优作品｜《约定》…（电视剧 id=638）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: Hdf+X3AngmMg6Ggnk2G7JeIvoH4NYxRkj9Sgt/MFj6V+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUdNqMfouOqhs8tG7DsBhIcl5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=638&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0690. [⑥ 剧集清单] 剧集清单 · 2021年度网络推优作品｜《启航：…（电视剧 id=149）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: P2/sRNyLV3Cb5TgU3U53PxqjJvkIZUaIx6b5/SpzYlV+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUdjIRhmXXtxAqu83QYX2EeO5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=149&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0691. [⑥ 剧集清单] 剧集清单 · 2021年中国梦优秀作品｜《青春创…（电视剧 id=4984）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: n7BjC77kWVmqT63lnrPSW90fD7XUL4bSW+/RRD3aPVid3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OriL6SSfXK7Vr9NhJ41a05Ginsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=4984&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0692. [⑥ 剧集清单] 剧集清单 · 《理想照耀中国》精彩看点…（电视剧 id=649）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: tObIlOi10bKBfjVyvLtzpRqjJvkIZUaIx6b5/SpzYlV+HrrOZb44r5BBXBfwQBR6R/Xa5YLXEJTfBya8RA781MO5Pf9PE6tdjzEd8SgiSUfuQBaVM5rbwCnPIbgG7+6M5pUO0goWIQeTNv94jS7P2iDGBK2WtOZK9K/zPjcaMlmkPcZ4YXPDYPbepDcY1XVPbZIlLJ4wBXSv4uuRCVFfhw==' --data-raw 'id=649&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0693. [⑥ 剧集清单] 剧集清单 · 装台（电视剧 id=4756）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: EsL7KddOktZ88P4M0VjIwd6z/0g8sZmh/eNGWISrxc+d3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+OrhqUL0MIFOEoHUpyYPDbXSvnsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=4756&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0694. [⑥ 剧集清单] 剧集清单 · 我在他乡挺好的（电视剧 id=4770）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: EsL7KddOktZ88P4M0VjIwQkOYZt3FiALb9UO7qp1/mCd3mkNqZn5OjzCLdiCMN6iyWchSddmXOMC8mL2Ih3Sfn2ddH0iJxQGx05rUTE+Org53UJ8f6lXVxVQiYuLoLt/nsfowx7V+tfzZ8a0IMq0UBDiWHkBgGWSQX9gMesZcLPPh+nBJ6ldbYxrmaOB+ZIxFic1xkJ8ka1bCQDj7A17RA==' --data-raw 'id=4770&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0695. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/8087b0e111ed71f1bfdf752281ed0102/863d454c952d4b529029487b5a5998bf-fc0939e9e488aedbf821206c59608eec-hd.mp4?sign=o4zg7tIR5DdQCXsyKFq7RCyXsCJPCidihm0B8YF%2BfyD66%2Fh407scfD7Ox33fEAzcFP2DhKqMYsUoenrwCxCC1PfZMklA%2BiHJ%2BcW13IUrccCgQHCd%2FXsehnq%2FcC6Jhix6jGqmgxKmuY9DNZ1xxZtw3Ejt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: o4zg7tIR5DdQCXsyKFq7RGUW4UCdZOsYOQ0SjtZpjAW7JZOncWjX6YXO6Z4d6K2Lmc6AGeaBNO2hGuzjw9UKWC0g+Z+/MrXZBwxMyG7DURkmyaqPqHXPjvEeAbWgDxcMhUoK2J/eykuWm3MUhcrXlA=='

# 0696. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/2dfc3b0183bc494485c1323d1169698c/7988bdbf0c134646ab4e47252ad86f1f-de89fe5c6fd935982dd2affcd192ac7d-hd.mp4?sign=o4zg7tIR5DdQCXsyKFq7RDmDRhvmhgYeBHJVa6NcM5wX5%2Fm0EysnDc3dexEvE2Mfk3hOOVP4NyN8UduZY4QzmiM9FGdEwUIxFa8CIXEUqGc2GPYAMBN87%2FE8sx7%2Be%2BBfU3IofJjhZfnf2xkSSpGKIEjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: o4zg7tIR5DdQCXsyKFq7REdiVw2pb22IqxlSskQnRu4cpX8hZJbqNbi12x1NoKnp/EvztZkxgCjBAD3O++bcuAITHSUvVP7faHSbL4yHZLi1xWYrcz/jkrdrBxIhp/aGUotOcHGJfEQObgvWAUHlMg=='

# 0697. [④ 列表分页] 影视列表 · 新视界 › 动画片  第 1 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j67zORuKgSC0fnNjWDkFPzaKDtREn3A1b0YkAUg/AV5UqdWhnsfKfkUQiNCsss67FfRS4NiOUyxWle4g/jBnJTKHXYiqB0py3EkXjA0zGEQYNl57Ca8Xt0rSpei0Adg463M0az1Wg/XFLWH6X80Bd/EV1N/pIQqW/CtjyNVFEbMeFndg5JzpwnfUq9juW4pMEuxvOlMjtSxpDMQZUPDSBTcsO9hbhAFm4QLGTsrPehnf' --data-raw 'columnId=29&cursor=0&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0698. [④ 列表分页] 影视列表 · 新视界 › 动画片  第 2 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j8Sig7gwxLsBusYMSeaZMQoW+TUEgnyDxpF4OkBk+mZkig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGDZeewmvF7dK0qXotAHYOOvxUavO7/OphnaiKbNGAJnIFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=29&cursor=9003700.175807681&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0699. [④ 列表分页] 影视列表 · 新视界 › 动画片  第 3 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j7UF1aJSEFXPHOjag11VR1ca5iTiGcO26kgxWystZJabig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGDZeewmvF7dK0qXotAHYOOuTPEgrG5xgrVb8YId3VO/dFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=29&cursor=4298000.169784881&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0700. [④ 列表分页] 影视列表 · 新视界 › 动画片  第 4 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j1o78XyueAJwwbAZZ5WuiVGDLzBhtDNNZXVoaUhf4nvvig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGDZeewmvF7dK0qXotAHYOOtvh/d7f4f2Q5mXxHtGHCMiFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=29&cursor=2475000.169090205&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0701. [④ 列表分页] 影视列表 · 新视界 › 动画片  第 4 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j1o78XyueAJwwbAZZ5WuiVGDLzBhtDNNZXVoaUhf4nvvig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGDZeewmvF7dK0qXotAHYOOswY6YfYRF1b6+IeFmpoQlRFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=29&cursor=2475000.169090205&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0702. [④ 列表分页] 影视列表 · 新视界 › 动画片  第 4 页
curl -sS -X POST 'https://api.chinaaudiovisual.cn/column/getColumnAllPager' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: rPxIqvOEyyEnoUi3jFV3j1o78XyueAJwwbAZZ5WuiVGDLzBhtDNNZXVoaUhf4nvvig7URJ9wNW9GJAFIPwFeVKnVoZ7Hyn5FEIjQrLLOuxX0UuDYjlMsVpXuIP4wZyUyh12IqgdKctxJF4wNMxhEGDZeewmvF7dK0qXotAHYOOuZ22NisMsd9V4aaR/AtFmDFdTf6SEKlvwrY8jVRRGzHhZ3YOSc6cJ31KvY7luKTBLsbzpTI7UsaQzEGVDw0gU3LDvYW4QBZuECxk7Kz3oZ3w==' --data-raw 'columnId=29&cursor=2475000.169090205&size=18&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0703. [⑥ 剧集清单] 剧集清单 · 《三国演义》第三季（电视剧 id=42966）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: opbNAzzHKlYn83dJFtxYuyaiZx9VHjPoLhBek/ChE29cRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktx4hMNgDIvjYCkHi51HTDmD/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=42966&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0704. [⑥ 剧集清单] 剧集清单 · 少年苏东坡传奇（电视剧 id=42973）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: opbNAzzHKlYn83dJFtxYu8FZeRsdIe3iEUe4vC3Z0R5cRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktyG1zVfAwZwMisLPDBQTGPQ/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=42973&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0705. [⑥ 剧集清单] 剧集清单 · 天眼之父南仁东（电视剧 id=42457）
curl -sS -X POST 'https://api.chinaaudiovisual.cn/mediaasset/load' -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' -H 'Accept: */*' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'headers: 1.1.3' -H 'sign: opbNAzzHKlYn83dJFtxYu1+xwHaoih5MH3JgSwgf+PRcRLT6nIBcVACMxEPy895VXvTYZyFNl1ayPCMU3YU2hl8Q9EChk0ma2fN5d6qUktzQtgCAXWg834sBIYQN30qk/WKUawGwyuyPjRvuMV4cge0ynJBJrR1d/P16cUzX+ogZPzXsJ8KixEciVbfx5yWyAIC+Ue2UkgcHZCmTWcxvsA==' --data-raw 'id=42457&token=SCpdloFDgoUUcKcUKu0HQbE%2FHUROJVdYzgh9O8veUdE%3D'

# 0706. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/d07894088d4271ee806e1777b3ce0102/baa8b2edcee344b99ef84131d6dd444c-c1558ae0e438cdcb40418be17e64e629-hd.mp4?sign=o4zg7tIR5DdQCXsyKFq7RHdQ13alKlCMeuKu%2BdLVzXyVs0FPvmG6F5urXCdKNZFIK8F%2BVqq0AnFFuL2cpGBDwoE%2BQ5KUmhNulfjv%2BoApEKvIebrLkpJqFS3OXJ19%2BSwhTBpVFfF1Bj3F0EbDFaKM7Ujt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: o4zg7tIR5DdQCXsyKFq7RI5UCBeyjxZxg9me1Y7qNAFfXm2xRTpn+2xRbgQ+4HZpW+80EOhKTFAMFZoXqLbvdfhuM4EYMGeb8uvutUdk5MSQikLixFbQiOx/ddwggY0qbfcVK7pidapiNrWtrX1jVg=='

# 0707. [⑧ 播放 · 直连] vod 直连探测
curl -sS -L -X GET 'https://vod.chinaaudiovisual.cn/2b52aff19e3f4b97bb0f4192dc96d94c/0072f78045d84f4eb0b2db8bbb0910b0-75acc39cedb9e0652ffb5c678084a65f-hd.mp4?sign=o4zg7tIR5DdQCXsyKFq7RNZmTd9UE4kdNxiKvPtC1t4m82FSIZdtLnRCx%2B%2B5xuvsjtuVndJ2RWIIUrBrBwVl2qTE1eB%2FccJaCWHz8POSgI0%2Fb8idEaodU6ozbNWLxDuAc1lYqy48XNNJ9Wykh8HIgEjt4pqVzTRp2zeV7DOuQg8%3D' -H 'User-Agent: cnav-probe/2.0 (+node)' -H 'Range: bytes=0-1023' -H 'sign: o4zg7tIR5DdQCXsyKFq7RGiYsjdq09LgAUPf9MJWos7WUsU/NRL4FQiXNS7+wrNxiRVxezWpJP2KmywGv1udbogXHXuIPtQ8A3E2ULA98tMQwOxDm2k5PA0wfnpNWKpfzsIJLL7jPJwvnU9fE8eKUw=='
