# 性能

引擎围绕"不重复干活"设计：

- **不转码**：接入的编码帧原样分发。RTSP / RTMP / HTTP-FLV / HLS / DASH / WebRTC 从同一份 GOP 缓存取数据，一路推流 N 路播放只解析、封装一次。
- **一个流一份数据**：全网关共享同一个 MediaSource，按读者各自维护发送进度，不复制整帧。
- **单进程事件驱动**：基于 znet poller（Linux epoll / Windows wepoll），IO 线程数可配（`[general] poller_threads`），几十路以内建议 4–8。
- **低延迟分发**：RTSP / HTTP-FLV / HTTP-TS 按 GOP 缓存直接从关键帧起播；WebRTC 走 RTP 直转，不经 MPEG-TS/FLV 二次封装。
- **录像零拷贝**：PS 直接写预分配槽位，不经过文件系统碎片分配；MP4 / fMP4 按段落盘，封口后立即可查。

## 基准测试方法

同一台机器、同一组参数（脚本保存在内部仓，发版前复测）：

- 推流：`ffmpeg -re -stream_loop -1 -i 1080p.mp4 -c copy -f flv rtmp://127.0.0.1:1935/live/bench`（N 路）
- 观看：M 路 RTSP / HTTP-FLV / WHEP 并发拉流
- 统计：引擎进程 CPU、RSS，`/index/api/media/list` 里的 `bytesSpeed`、`readers`，端到端延迟（RTMP 推流时间戳 vs 播放时间戳）

## 实测数据

发版前复测后填入，测试机环境随数据一起写。

| 场景 | 路数 | CPU | 内存 | 备注 |
| --- | --- | --- | --- | --- |
| 空载 | — | — | — | 待测 |
| RTMP 推流 → RTSP 播放 | 1 / 8 / 32 | — | — | 待测 |
| RTMP 推流 → HTTP-FLV 扇出（每路 4 读者） | 8 | — | — | 待测 |
| WebRTC 推流 → WHEP 播放 | 1 / 8 | — | — | 待测 |
| 连续录像 PS（8 路） | 8 | — | — | 待测 |
