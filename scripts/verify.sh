#!/usr/bin/env bash
# 校验 releases/<version> 下所有文件与 SHA256SUMS 一致。
# 用法：scripts/verify.sh [version]（默认读 releases/latest.txt）
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
VERSION="${1:-$(tr -d ' \r\n' < "$ROOT/releases/latest.txt")}"
DIR="$ROOT/releases/$VERSION"
[ -f "$DIR/SHA256SUMS" ] || { echo "[verify] 没有 $DIR/SHA256SUMS" >&2; exit 1; }

cd "$DIR"
sha256sum -c SHA256SUMS
