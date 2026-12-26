#!/usr/bin/env bash
# 把一个平台的构建产物收集成 releases/<version>/<platform>/，然后重建 manifest。
#
# 用法：scripts/pack-release.sh <platform> <version> <src-bin-dir>
#   platform : linux-x64 | linux-arm64 | linux-arm32-hisi | windows-x64
#   version  : 如 v1.0.0
#   src-bin-dir : 构建输出目录（如 zmedia-fusion 的 build/windows-x64/bin/Release，
#                 或 build/linux-x64/bin）
# 可选环境变量：ENGINE_VERSION（默认取 docs/CHANGELOG.md 记的引擎版本）、ZMS_ABI、GIT_REV
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
PLATFORM="${1:?usage: pack-release.sh <platform> <version> <src-bin-dir>}"
VERSION="${2:?usage: pack-release.sh <platform> <version> <src-bin-dir>}"
SRC="${3:?usage: pack-release.sh <platform> <version> <src-bin-dir>}"
DEST="$ROOT/releases/$VERSION/$PLATFORM"

[ -d "$SRC" ] || { echo "[pack] 产物目录不存在: $SRC" >&2; exit 1; }

rm -rf "$DEST"
mkdir -p "$DEST/modules" "$DEST/conf"

case "$PLATFORM" in
  windows-x64)
    for f in zmedia-fusion.exe zbase.dll zms.dll znet.dll; do
      [ -f "$SRC/$f" ] || { echo "[pack] 缺少 $SRC/$f" >&2; exit 1; }
      install -m 755 "$SRC/$f" "$DEST/$f"
    done
    for f in "$SRC"/modules/zms_*.dll; do
      [ -f "$f" ] || continue
      case "$(basename "$f")" in
        zms_onvif.dll|zms_gb28181.dll) continue ;; # Windows 不构建设备端模块
      esac
      install -m 755 "$f" "$DEST/modules/$(basename "$f")"
    done
    ;;
  linux-*)
    [ -f "$SRC/zmedia-fusion" ] || { echo "[pack] 缺少 $SRC/zmedia-fusion" >&2; exit 1; }
    install -m 755 "$SRC/zmedia-fusion" "$DEST/zmedia-fusion"
    for f in libzms.so libzbase.so libznet.so; do
      [ -f "$SRC/$f" ] || { echo "[pack] 缺少 $SRC/$f" >&2; exit 1; }
      install -m 755 "$SRC/$f" "$DEST/$f"
    done
    for f in "$SRC"/modules/libzms_*.so; do
      [ -f "$f" ] || continue
      install -m 755 "$f" "$DEST/modules/$(basename "$f")"
    done
    ;;
  *)
    echo "[pack] 不支持的平台: $PLATFORM（应为 linux-x64 / linux-arm64 / linux-arm32-hisi / windows-x64）" >&2
    exit 1
    ;;
esac

cp -a "$ROOT/conf/config.ini" "$ROOT/conf/adv_config.ini" "$DEST/conf/"

echo "[pack] 已收集 $VERSION/$PLATFORM:"
( cd "$DEST" && find . -type f | sort )

PY=""
for c in python3 python /c/Python314/python; do
  if command -v "$c" >/dev/null 2>&1 && "$c" -c 'import sys; sys.exit(0 if sys.version_info[0] == 3 else 1)' >/dev/null 2>&1; then
    PY="$c"
    break
  fi
done
[ -n "$PY" ] || { echo "[pack] 找不到 python3，无法生成 manifest" >&2; exit 1; }
"$PY" "$ROOT/scripts/gen_manifest.py" "$VERSION"
