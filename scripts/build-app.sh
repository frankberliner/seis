#!/bin/sh
# Builds build/Seis.app (release).
# Default: clean open-source app bundle without proprietary external runtimes.
# Set SEIS_BUNDLE_RUNTIMES=1 to embed minimal locally staged runtimes from Vendor/Runtimes/.
# Signs with a stable identity so macOS keeps Camera/Microphone permission across rebuilds: TCC ties the grant
# to the signature, and an ad-hoc signature changes with every build, which re-triggers the permission prompt.
# Override with SEIS_SIGN_ID=<identity hash or name>; falls back to ad-hoc when no identity exists.
set -eu
cd "$(dirname "$0")/.."
swift build -c release
BIN="$(swift build -c release --show-bin-path)/Seis"
APP=build/Seis.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/Seis"
cp Support/Info.plist "$APP/Contents/Info.plist"
cp Support/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"

SIGN_ID="${SEIS_SIGN_ID:-$(security find-identity -v -p codesigning | awk '/Apple Development|Developer ID Application/ { print $2; exit }')}"
SIGN_ARG="${SIGN_ID:--}"

sign_bin() {
    [ -f "$1" ] && codesign --force --sign "$SIGN_ARG" "$1"
}

if [ "${SEIS_BUNDLE_RUNTIMES:-0}" = "1" ]; then
    # Embed minimal runtime payloads (no .air caches, logs or duplicate weights).
    if [ -f "Vendor/Runtimes/FSR4/libfsr4_seis.dylib" ]; then
        # FSR 4.1.2 compiles shader variants on first use with upstream's tools/fsr412 scripts and dxc,
        # so the model, sources and tools ship alongside the dylib. Variants go to ~/Library/Caches/Seis/FSR4.
        SRC=Vendor/Runtimes/FSR4
        DST="$APP/Contents/Resources/FSR4"
        mkdir -p "$DST/build"
        cp "$SRC/libfsr4_seis.dylib" "$DST/libfsr4_seis.dylib"
        [ -f "$SRC/VERSION" ] && cp "$SRC/VERSION" "$DST/VERSION"
        cp -R "$SRC/build/fsr412_model" "$DST/build/fsr412_model"
        for d in src tools third_party; do
            [ -d "$SRC/$d" ] && cp -R "$SRC/$d" "$DST/$d"
        done
        find "$DST" \( -name __pycache__ -o -name "*.air" -o -name "*.log" -o -name "*.lock" \) -prune -exec rm -rf {} +
        sign_bin "$DST/libfsr4_seis.dylib"
        for bin in "$DST"/tools/bin/* "$DST"/tools/lib/*.dylib; do
            file "$bin" 2>/dev/null | grep -q Mach-O && sign_bin "$bin"
        done
    fi

    if [ -f "Vendor/Runtimes/DLSS5/runtime/mlxdlss" ]; then
        DST="$APP/Contents/Resources/DLSS5"
        mkdir -p "$DST/runtime" "$DST/models"
        cp "Vendor/Runtimes/DLSS5/runtime/mlxdlss" "$DST/runtime/mlxdlss"
        if [ -f "Vendor/Runtimes/DLSS5/runtime/mlx.metallib" ]; then
            cp "Vendor/Runtimes/DLSS5/runtime/mlx.metallib" "$DST/runtime/mlx.metallib"
        fi
        if [ -d "Vendor/Runtimes/DLSS5/models/NeuralRendering.dlssmodel" ]; then
            cp -R "Vendor/Runtimes/DLSS5/models/NeuralRendering.dlssmodel" "$DST/models/NeuralRendering.dlssmodel"
        fi
        if [ -f "Vendor/Runtimes/DLSS5/models/BUNDLE.json" ]; then
            cp "Vendor/Runtimes/DLSS5/models/BUNDLE.json" "$DST/models/BUNDLE.json"
        fi
        # VFG frame generation (scripts/build-vfg-stream.sh); shares mlx.metallib with mlxdlss.
        if [ -f "Vendor/Runtimes/DLSS5/runtime/vfg-stream" ]; then
            cp "Vendor/Runtimes/DLSS5/runtime/vfg-stream" "$DST/runtime/vfg-stream"
            sign_bin "$DST/runtime/vfg-stream"
        fi
        sign_bin "$DST/runtime/mlxdlss"
    fi

    if [ -f "Vendor/Runtimes/Netal/libnetal_sr.dylib" ]; then
        DST="$APP/Contents/Resources/Netal"
        mkdir -p "$DST"
        cp "Vendor/Runtimes/Netal/libnetal_sr.dylib" "$DST/libnetal_sr.dylib"
        if [ -d "Vendor/Runtimes/Netal/sr-runtime" ]; then
            cp -R "Vendor/Runtimes/Netal/sr-runtime" "$DST/sr-runtime"
            find "$DST/sr-runtime" -type f \( -name "*.log" -o -name "*.lock" -o -name "*.air" \) -delete
        fi
        for lib in "$DST"/*.dylib; do
            sign_bin "$lib"
        done
    fi

    if [ -f "Vendor/Runtimes/VFG/dlssg-weights-fp16.safetensors" ]; then
        mkdir -p "$APP/Contents/Resources/VFG"
        cp "Vendor/Runtimes/VFG/dlssg-weights-fp16.safetensors" "$APP/Contents/Resources/VFG/"
    fi

    if [ -f "Vendor/Runtimes/RIFE/rife425-fp16.safetensors" ]; then
        mkdir -p "$APP/Contents/Resources/RIFE"
        cp "Vendor/Runtimes/RIFE/rife425-fp16.safetensors" "$APP/Contents/Resources/RIFE/"
    fi
fi

codesign --force --sign "$SIGN_ARG" "$APP"
echo "$APP (signed: ${SIGN_ID:-ad-hoc}, runtimes: ${SEIS_BUNDLE_RUNTIMES:-0})"
