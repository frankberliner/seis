#!/bin/sh
# Regenerates assets/dmg/DS_Store, the Finder layout of the Seis.dmg window, from scripts/dmg-settings.py.
# Needs dmgbuild (pip install dmgbuild) and build/Seis.app. Run locally; dmgbuild does not work on GitHub runners.
set -eu
cd "$(dirname "$0")/.."
[ -d build/Seis.app ] || { echo "error: build/Seis.app not found, run scripts/build-app.sh first" >&2; exit 1; }
OUT="$(mktemp -d)"
MNT="$OUT/mnt"
trap 'hdiutil detach "$MNT" -quiet 2>/dev/null || true; rm -rf "$OUT"' EXIT
dmgbuild -s scripts/dmg-settings.py -D app=build/Seis.app "Seis" "$OUT/layout.dmg"
mkdir -p "$MNT"
hdiutil attach -nobrowse -readonly -mountpoint "$MNT" "$OUT/layout.dmg" >/dev/null
cp "$MNT/.DS_Store" assets/dmg/DS_Store
echo assets/dmg/DS_Store
