#!/usr/bin/env bash
# Builds LuaJIT 2.0.4 for macOS x86-64 from third_party/luajit (the source Nintendo publishes for the
# consoles, see third_party/luajit/NINTENDO.md) and copies luajit + jit/bcsave.lua to OUT_DIR
# (default: Lib/luajit-macos). The consoles use LuaJIT 2.0.x (bytecode version 1), so do NOT use the 2.1 branch.
# LuaJIT 2.0 has no ARM64 support: on Apple Silicon this x86-64 build runs under Rosetta 2.
# Needs: make, clang (Xcode Command Line Tools).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT_DIR="${1:-$ROOT/Lib/luajit-macos}"
WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

cp -R "$ROOT/third_party/luajit/." "$WORK_DIR/"
cd "$WORK_DIR"
MACOSX_DEPLOYMENT_TARGET=10.15 make -j"$(sysctl -n hw.ncpu)" >/dev/null

mkdir -p "$OUT_DIR/jit"
cp src/luajit "$OUT_DIR/luajit"
cp src/jit/bcsave.lua "$OUT_DIR/jit/"
echo "LuaJIT built in $OUT_DIR: $("$OUT_DIR/luajit" -v)"
