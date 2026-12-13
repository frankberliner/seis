# dmgbuild settings for Seis.dmg: drag-to-Applications window with a custom background.
# Used by scripts/make-dmg.sh; `app` is passed with -D app=<path to Seis.app>.
import os

application = defines.get("app", "build/Seis.app")  # noqa: F821 (provided by dmgbuild)
appname = os.path.basename(application)

format = "UDZO"
filesystem = "HFS+"
files = [application]
symlinks = {"Applications": "/Applications"}
icon = os.path.join(os.path.dirname(application), "..", "Support", "AppIcon.icns")
# On GitHub runners dmgbuild's `SetFile -a C /Volumes/<name>` fails (the volume is not found there),
# so the cosmetic volume icon is skipped in CI. The app icon inside the DMG is unaffected.
if not os.path.exists(icon) or os.environ.get("CI"):
    icon = None
badge_icon = None

background = "assets/dmg/background.tiff"
window_rect = ((200, 120), (640, 400))
default_view = "icon-view"
show_status_bar = False
show_tab_view = False
show_toolbar = False
show_pathbar = False
show_sidebar = False

icon_size = 128
text_size = 13
icon_locations = {
    appname: (160, 190),
    "Applications": (480, 190),
}
