# 协议支持

## 接入（推流）

| 协议 | 说明 | 地址示例 |
| --- | --- | --- |
| RTMP 推流 | 标准 RTMP publish，支持 H.264/H.265 + AAC | `rtmp://<ip>:1935/live/test` |
| RTSP 推流 | RTSP ANNOUNCE/RECORD | `rtsp://<ip>:554/live/test` |
| RTP/PS | 裸 RTP 收流 + MPEG-PS 解复用，收流端口由 `/index/api/rtp/open` 分配或固定端口 | `[media] rtp_port` |
| WebRTC（WHIP） | WHIP 推流，支持 H.264 等 WebRTC 编码 | `POST http://<ip>:8080/index/api/whip?app=live&stream=test` |

另外支持 **RTSP 拉流代理**：由引擎去拉一路 RTSP 源（`/index/api/proxy/add`），用于设备预览、云端回放源等场景，支持按需拉起、无人观看自动关闭。

## 分发（播放）

| 协议 | 地址示例 | 说明 |
| --- | --- | --- |
| RTSP | `rtsp://<ip>:554/live/test` | 支持 TCP/UDP 传输 |
| RTMP | `rtmp://<ip>:1935/live/test` | |
| HTTP-FLV | `http://<ip>:8080/live/test.flv` | 低延迟直播 |
| HTTP-TS | `http://<ip>:8080/live/test.ts` | MPEG-TS over HTTP |
| HLS | `http://<ip>:8080/live/test.m3u8` | 需 `[protocol] enable_hls = 1` |
| DASH | `http://<ip>:8080/live/test.mpd` | 直播 DASH（fMP4 分片） |
| WebRTC（WHEP） | `POST http://<ip>:8080/index/api/whep?app=live&stream=test` | 需 `[webrtc] enable = 1`，延时最低 |

## 设备接入（设备端模块）

设备端模块只在 Linux / 板端构建：

| 协议 | 模块 | 能力 |
| --- | --- | --- |
| GB28181 | `libzms_gb28181.so` | 注册、心跳、目录、实时点播、历史回放、云台 |
| ONVIF | `libzms_onvif.so` | WS-Security 鉴权、Profile T、GetStreamUri、WS-Discovery |

设备端模块由 `conf/adv_config.ini` 的 `[gb28181]`、`[onvif]` 段开关，复用全局 HTTP 端口提供 `/onvif/*` 与 `rtsp://<host>:554/live/<stream>`。

## WebRTC

`libzms_webrtc.so`（闭源模块）提供：

- WHEP 播放 / WHIP 推流
- 内置 STUN / TURN 服务端（`[turn]` 段），公网部署填 `external_ip`
- 回传统计、能力查询：`/index/api/webrtc/*`
- 云端信令（设备作为 master 连信令，浏览器按房间观看）

## 存储与回放（`libzms_storage.so`，闭源模块）

- 录制容器：PS（预分配槽位文件）、MP4（分段文件）、fMP4（HLS 分片）
- 连续录像任务：`/index/api/record/*`（起录、停录、列表、删除）
- 录像检索与回放：`/index/api/record/query`、`/index/api/playback/start|stop`，播放走 RTSP `playback` app
- 存储目录可配容量上限与保留天数，支持历史录像接续

## HTTP API 端口

默认 HTTP 端口 8080，提供：

- 播放：`/{app}/{stream}.flv|.ts|.m3u8|.mpd`
- WebRTC：`/index/api/whep`、`/index/api/whip`
- 控制面：`/index/api/*`（`secret` 鉴权，配置见 `adv_config.ini` 的 `[api] secret`）
- 健康检查：`/index/api/system/health`（免鉴权）
