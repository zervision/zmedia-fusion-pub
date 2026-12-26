# sdk

进程内集成用的媒体 SDK（头文件 + 库 + 模块），给 `zsmart-device` 这类嵌入式固件工程使用。

## 目录

```
sdk/<version>/<platform>/
├── include/    # zms/ zn/ zb/ zsignal/ zjson 头文件
├── lib/        # libzms.so libznet.so libzbase.so + libzsignal.a libzjson.a
└── modules/    # 该平台需要的模块 .so（webrtc / storage 等）
```

平台名与 `releases/` 一致。当前只提供 `linux-arm32-hisi`（Hi3516CV610，arm32 musl）。

## 用法

CMake 工程设 `-DZMF_SDK_DIR=<本目录的绝对路径>` 即走二进制 SDK 模式，不设则回退到源码仓
`../zmedia-fusion` 的构建产物。产物内容与源码构建一致，由构建机打包后放进本仓库。
