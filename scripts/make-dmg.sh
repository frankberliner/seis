#!/bin/sh
# Packages build/Seis.app into build/Seis.dmg with a drag-to-Applications window.
# Run scripts/build-app.sh first.
#
# Uses only hdiutil, so it also works on GitHub's macOS runners, where dmgbuild cannot create
# a filesystem. The Finder window layout (icon positions, background) comes from assets/dmg/DS_Store,
# which scripts/make-dmg-layout.sh regenerates after changing scripts/dmg-settings.py.
set -eu
cd "$(dirname "$0")/.."
APP=build/Seis.app
DMG=build/Seis.dmg
[ -d "$APP" ] || { echo "error: $APP not found, run scripts/build-app.sh first" >&2; exit 1; }

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
ditto "$APP" "$STAGE/Seis.app"
ln -s /Applications "$STAGE/Applications"
cp assets/dmg/background.tiff "$STAGE/.background.tiff"
cp assets/dmg/DS_Store "$STAGE/.DS_Store"

rm -f "$DMG"
# hdiutil on hosted CI runners fails intermittently ("Resource busy"), so retry a few times.
for attempt in 1 2 3 4 5; do
    if hdiutil create -volname Seis -srcfolder "$STAGE" -fs APFS -format UDZO -ov "$DMG"; then
        echo "$DMG"
        exit 0
    fi
    echo "hdiutil create failed (attempt $attempt), retrying" >&2
    sleep $((attempt * 3))
done
exit 1
