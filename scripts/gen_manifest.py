#!/usr/bin/env python3
"""扫描 releases/<version>/* 目录，生成 manifest.json 与 SHA256SUMS。

用法：scripts/gen_manifest.py <version>
环境变量（可选）：
  ENGINE_VERSION  引擎版本号（默认 0.7.0）
  ZMS_ABI         模块 ABI 版本（默认 5）
  GIT_REV         源码提交号
"""
import hashlib
import json
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def guess_git_rev():
    rev = os.environ.get("GIT_REV", "")
    if rev:
        return rev
    mf = os.path.join(os.path.dirname(ROOT), "zmedia-fusion")
    try:
        out = subprocess.check_output(
            ["git", "-C", mf, "rev-parse", "--short", "HEAD"],
            stderr=subprocess.DEVNULL,
        )
        return out.decode().strip()
    except Exception:
        return ""


def main():
    if len(sys.argv) < 2:
        sys.exit("usage: gen_manifest.py <version>")
    version = sys.argv[1]
    vdir = os.path.join(ROOT, "releases", version)
    if not os.path.isdir(vdir):
        sys.exit("版本目录不存在: %s" % vdir)

    platforms = {}
    sums = []
    for name in sorted(os.listdir(vdir)):
        pdir = os.path.join(vdir, name)
        if not os.path.isdir(pdir):
            continue
        files = []
        for base, _dirs, names in os.walk(pdir):
            for fn in sorted(names):
                if fn == ".gitkeep":
                    continue
                full = os.path.join(base, fn)
                rel = os.path.relpath(full, pdir).replace(os.sep, "/")
                digest = sha256(full)
                files.append({"path": rel, "size": os.path.getsize(full), "sha256": digest})
                sums.append("%s  %s/%s" % (digest, name, rel))
        platforms[name] = {"files": files}

    manifest = {
        "version": version,
        "engine_version": os.environ.get("ENGINE_VERSION", "0.7.0"),
        "zms_abi": int(os.environ.get("ZMS_ABI", "5")),
        "git_rev": guess_git_rev(),
        "platforms": platforms,
    }
    with open(os.path.join(vdir, "manifest.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(manifest, f, ensure_ascii=False, indent=2)
        f.write("\n")
    with open(os.path.join(vdir, "SHA256SUMS"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(sums) + ("\n" if sums else ""))
    print("[manifest] %s: %d 个平台, %d 个文件" % (version, len(platforms), len(sums)))


if __name__ == "__main__":
    main()
