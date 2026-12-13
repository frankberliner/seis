#!/bin/sh
# Rebuilds Vendor/Runtimes/FSR4 from an fsr4-native-macos release (UzenUPoZiTiV4ik/fsr4-native-macos).
#
# Usage: scripts/update-fsr4.sh <path to an extracted fsr4-native-macos release or checkout>
#
# Upstream ships an x86_64 CrossOver hook (libfsr4hook.dylib). Seis loads the same live encoders natively,
# so this compiles the live sources (FSR 4.1.x, ANR, Netal stub, panel) for arm64 into libfsr4_seis.dylib,
# without the CrossOver/D3DMetal hook objects. Shader variants are compiled at runtime into
# ~/Library/Caches/Seis/FSR4 by upstream's tools/fsr412 scripts, so tools/ and third_party/ are copied as well.
set -eu
SRC="${1:?usage: scripts/update-fsr4.sh <fsr4-native-macos dir>}"
SRC="$(cd "$SRC" && pwd)"
cd "$(dirname "$0")/.."
DST=Vendor/Runtimes/FSR4
MIN_MACOS=26.0
SDK="$(xcrun --sdk macosx --show-sdk-path)"
OBJ="$(mktemp -d)"
trap 'rm -rf "$OBJ"' EXIT

for f in src/live/fsr4_live.mm src/fsr41x/fsr412_live.mm src/anr/anr_runtime.mm build/fsr412_model/import.json; do
    [ -e "$SRC/$f" ] || { echo "error: $SRC/$f not found" >&2; exit 1; }
done

INC="-I $SRC/src -I $SRC/src/common -I $SRC/src/live -I $SRC/src/fsr402 -I $SRC/src/fsr41x -I $SRC/src/anr -I $SRC/src/netal"
COMMON="-O2 -fobjc-arc -arch arm64 -mmacosx-version-min=$MIN_MACOS -isysroot $SDK"

for s in src/live/fsr4_live.mm src/fsr41x/fsr411_live.mm src/fsr41x/fsr412_live.mm src/live/fsr4_panel.mm \
         src/netal/netal_live.mm src/anr/anr_live.mm src/anr/anr_runtime.mm; do
    [ -e "$SRC/$s" ] || continue
    # shellcheck disable=SC2086
    clang++ -c -std=c++17 $COMMON $INC "$SRC/$s" -o "$OBJ/$(basename "$s" .mm).o"
done
# shellcheck disable=SC2086
clang -c $COMMON scripts/fsr4-seis-shim.c -o "$OBJ/seis_shim.o"

mkdir -p "$DST/build"
# shellcheck disable=SC2086
clang++ -dynamiclib $COMMON "$OBJ"/*.o \
    -framework Foundation -framework Metal -framework MetalFX -framework QuartzCore -framework CoreGraphics \
    -Wl,-U,_fsr411_encode_live_frame -Wl,-U,_fsr411_invalidate_owner -Wl,-U,_fsr411_release_owner \
    -install_name @loader_path/libfsr4_seis.dylib -o "$DST/libfsr4_seis.dylib"
codesign -f -s - "$DST/libfsr4_seis.dylib"

xcrun metal -std=metal3.0 -O2 -c "$SRC/src/anr/anr_helpers.metal" -o "$OBJ/anr_helpers.air"
xcrun metallib "$OBJ/anr_helpers.air" -o "$DST/build/anr_helpers_ui_v2.metallib"

# Runtime shader compilation inputs, replaced wholesale so nothing stale survives.
rm -rf "$DST/src" "$DST/tools" "$DST/third_party" "$DST/build/fsr412_model"
cp -R "$SRC/src" "$DST/src"
cp -R "$SRC/tools" "$DST/tools"
cp -R "$SRC/third_party" "$DST/third_party"
cp -R "$SRC/build/fsr412_model" "$DST/build/fsr412_model"
find "$DST/tools" -name __pycache__ -type d -prune -exec rm -rf {} +

# Prebuilt variants from older releases do not match the new sources; they are rebuilt on first use.
find "$DST/build" -mindepth 1 -maxdepth 1 \( -name 'fsr411_*' -o -name 'fsr412_*' \) ! -name fsr412_model -exec rm -rf {} +

VERSION="$(sed -n 's/^## *\[\{0,1\}v\{0,1\}\([0-9][0-9.]*\).*/\1/p' "$SRC/CHANGELOG.md" 2>/dev/null | head -1)"
echo "fsr4-native-macos ${VERSION:-unknown}" > "$DST/VERSION"
echo "$DST updated (fsr4-native-macos ${VERSION:-unknown})"
