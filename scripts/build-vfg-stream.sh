#!/bin/sh
# Builds Tools/vfg-stream and installs it as Vendor/Runtimes/DLSS5/runtime/vfg-stream,
# next to the mlx.metallib it loads at runtime.
set -eu
cd "$(dirname "$0")/.."
# Map the checkout path to "." so the binary does not embed the builder's home directory.
ROOT="$(pwd)"
MAP="-Xcc -ffile-prefix-map=$ROOT=. -Xcxx -ffile-prefix-map=$ROOT=. -Xswiftc -file-prefix-map -Xswiftc $ROOT=."
# shellcheck disable=SC2086
swift build -c release --package-path Tools/vfg-stream $MAP
# shellcheck disable=SC2086
BIN="$(swift build -c release --package-path Tools/vfg-stream $MAP --show-bin-path)/vfg-stream"
DST=Vendor/Runtimes/DLSS5/runtime
mkdir -p "$DST"
cp "$BIN" "$DST/vfg-stream"
codesign -f -s - "$DST/vfg-stream"
echo "$DST/vfg-stream"
