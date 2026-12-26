# zmedia-fusion

zeroo vision 自研流媒体引擎。一个进程把接入、分发、录像、回放、设备接入全包了。

本仓库只放对外提供的部分：预编译二进制、SDK、配置模板、文档。源码不在本仓库。

## 做什么的

摄像头推流上来，或者从别处拉流进来，它负责转成各种协议发给播放器、边看边录、按时间回放；也负责以设备身份接 GB28181 / ONVIF 平台。云端服务器和嵌入式摄像机用的是同一份引擎。

## 有什么

### 协议

| 方向 | 协议 |
| --- | --- |
| 接入（推流） | RTMP、RTSP、RTP/PS、WebRTC（WHIP） |
| 分发（播放） | RTSP、RTMP、HTTP-FLV、HTTP-TS、HLS、DASH、WebRTC（WHEP） |
| 拉流代理 | RTSP 源拉流，按需拉起/关闭，可作云端回放源 |
| 设备接入 | GB28181（设备端）、ONVIF（设备端） |

详见 [docs/protocols.md](docs/protocols.md)。

### 音视频格式

| 类别 | 支持 |
| --- | --- |
| 视频编码 | H.264、H.265、H.266、AV1、VP8、VP9 |
| 音频编码 | AAC、Opus、G.711A、G.711U |
| 录像容器 | PS、MP4、fMP4 |
| 回放 | RTSP（`playback` app） |

各协议自身限制照常适用（比如浏览器 WebRTC 常用 H.264 / VP8 / VP9）。详见 [docs/codecs.md](docs/codecs.md)。

### 平台

| 平台 | 目录 | 用途 |
| --- | --- | --- |
| Linux x64 | `releases/<ver>/linux-x64/` | 云端 / 服务器 |
| Linux arm64 | `releases/<ver>/linux-arm64/` | 云端 / 服务器（aarch64） |
| Linux arm32（Hi3516CV610） | `releases/<ver>/linux-arm32-hisi/`、`sdk/<ver>/linux-arm32-hisi/` | 板端固件、进程内集成 |
| Windows x64 | `releases/<ver>/windows-x64/` | 开发 / 演示（不含设备端模块） |

性能说明和测试方法见 [docs/performance.md](docs/performance.md)。

## 优势

**一个核心，一条管线**

流进来只解析一次。RTSP / RTMP / HTTP-FLV / HTTP-TS / HLS / DASH / WebRTC 分发，PS / MP4 / fMP4 录像，回放，全都挂在同一个 MediaSource + GOP 缓存上。不转码，不落临时文件。

**WebRTC 自研**

WHIP 推流、WHEP 播放内置。ICE、STUN、DTLS、SRTP、信令都是自己实现的，不依赖 coturn / mediasoup / SRS；需要中继时引擎自带 TURN 服务端，公网部署填 `external_ip` 即可。

**存储引擎**

同一套录制器写三种容器：PS（预分配槽位）、MP4（分段文件）、fMP4（HLS 分片）。录像检索、时间轴切片、回放 seek 都在引擎内完成。云端连续录像和设备侧回放共用一套回放接口。

**嵌入式设备端**

同一份引擎在 Hi3516CV610（arm32 musl）上直接跑，可进程内集成进摄像机固件；GB28181、ONVIF 设备端模块齐全，注册、目录、预览、回放整条链路是通的。

## 怎么用

解压对应平台目录即可运行，`modules/` 必须和主程序放一起，加载器按目录识别模块。

Windows x64：

```
cd releases\v1.0.0\windows-x64
zmedia-fusion.exe --config conf\config.ini
```

Linux x64：

```
cd releases/v1.0.0/linux-x64
./zmedia-fusion --config conf/config.ini
```

启动前按 `conf/config.ini` 改三处：`[server] public_ip`、`[ports]`、`[storage] dir`。高级项（WebRTC、鉴权、ONVIF、GB28181）在 `conf/adv_config.ini`。

健康检查（不需要密钥）：

```
curl http://127.0.0.1:8080/index/api/system/health
```

推流与播放（示例）：

```
ffmpeg -re -i demo.mp4 -c copy -f flv rtmp://127.0.0.1:1935/live/test
rtsp://127.0.0.1:554/live/test
http://127.0.0.1:8080/live/test.flv
http://127.0.0.1:8080/live/test.m3u8        # 需 [protocol] enable_hls=1
```

WebRTC：

```
WHEP:  POST http://127.0.0.1:8080/index/api/whep?app=live&stream=test
WHIP:  POST http://127.0.0.1:8080/index/api/whip?app=live&stream=test
```

`modules/` 下的 `webrtc`、`storage` 是闭源模块，随包以预编译形式提供；其余模块与主程序同批构建。模块和主程序有 ABI 校验（当前 `zms_abi = 5`），不要混用不同版本的文件，`manifest.json` 里有 ABI 号。

## 目录

```
zmedia-fusion-pub/
├── README.md
├── LICENSE
├── docs/                      # 协议、编码、性能、变更
├── releases/
│   ├── latest.txt             # 最新版本号
│   └── <version>/             # 如 v1.0.0
│       ├── manifest.json      # 版本 / ABI / 文件 sha256
│       ├── linux-x64/         # 可直接运行的布局：主程序 + 库 + modules/ + conf/
│       ├── linux-arm64/
│       ├── linux-arm32-hisi/
│       └── windows-x64/
├── sdk/<version>/<platform>/  # 进程内集成用：include/ lib/ modules/
├── conf/                      # 配置模板（去敏）
└── scripts/
    ├── pack-release.sh        # 把构建产物收集成 release 目录
    ├── gen_manifest.py        # 生成 manifest.json
    └── verify.sh              # 按校验和检查文件完整性
```

## 文档

- [协议支持](docs/protocols.md)
- [音视频格式](docs/codecs.md)
- [性能](docs/performance.md)
- [变更记录](docs/CHANGELOG.md)

## 许可

MIT，见 [LICENSE](LICENSE)。Copyright (c) 2026 chenqianwu (Zeroo Vision)。
