# 音视频格式

## 视频编码

| 编码 | 说明 |
| --- | --- |
| H.264 / AVC | 主流接入与分发，支持 AVCC / Annex-B 互转 |
| H.265 / HEVC | RTMP/FLV、RTSP、HTTP-FLV、WebRTC 均可用 |
| H.266 / VVC | 识别与封装 |
| AV1 | RTMP/FLV（enhanced）、RTP、DASH fMP4 |
| VP8 / VP9 | RTP / WebRTC 方向 |

## 音频编码

| 编码 | 说明 |
| --- | --- |
| AAC | 直播、录像、回放通用 |
| Opus | WebRTC 方向 |
| G.711A（PCMA） | 国标/安防设备常用 |
| G.711U（PCMU） | 国标/安防设备常用 |

## 录像容器

| 容器 | 说明 |
| --- | --- |
| PS | 预分配槽位写入，国标/安防常用，起播快 |
| MP4 | 分段文件，标准播放器可直接播 |
| fMP4 | HLS / DASH 分片，支持 DASH 直播与点播 |

三种容器由同一个录制器写，录制任务可按时段、码流、编码组合选择格式。

## 回放

- 回放流走 RTSP：`rtsp://<ip>:554/playback/<channel>?start=<ms>`（云端）、`/live/<channel>_playback`（设备侧回放）
- 支持时间轴 seek（起播偏移、窗口截止）
- 录像检索：云端录像按存储节点槽位查，设备侧回放按协议查询（GB28181 RecordInfo / ONVIF Profile G）

## 协议与编码组合

| 协议 | 视频 | 音频 |
| --- | --- | --- |
| RTMP / HTTP-FLV | H.264、H.265、AV1（enhanced） | AAC、G.711* |
| RTSP | H.264、H.265、H.266、AV1 | AAC、Opus、G.711A、G.711U |
| HTTP-TS / HLS / DASH | H.264、H.265 | AAC、G.711* |
| WebRTC（WHEP/WHIP） | H.264、VP8、VP9 | Opus、AAC |
| RTP/PS 接入 | H.264、H.265 | G.711A、G.711U、AAC |

\* 实际可用组合以设备和播放端支持为准。
