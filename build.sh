#!/bin/sh
# Build Akai's StereoDelay example for the MPC Sample (arm64), using the exact flags
# from Akai's SDK build.py (arm64 target), with Zig 0.13 as the compiler.
# Usage: ZIG=/path/to/zig ./build.sh   -> out/stereo-delay-arm64.so
set -e
ZIG=${ZIG:-zig}
cd "$(dirname "$0")"
mkdir -p out
"$ZIG" c++ -std=c++17 -fPIC -shared -fvisibility=hidden -fvisibility-inlines-hidden \
  -ffunction-sections -fdata-sections -Wall -Wextra -O2 -Iframework -Isrc \
  -Wl,--gc-sections -Wl,-s -Wl,--version-script=tools/exports.map \
  -target aarch64-linux-gnu.2.31 -mcpu=cortex_a55 \
  -o out/stereo-delay-arm64.so src/StereoDelay.cpp
sha256sum out/stereo-delay-arm64.so
