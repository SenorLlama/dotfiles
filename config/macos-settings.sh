# shellcheck shell=bash disable=SC2034
# macOS settings applied by macos.sh.
#
# Overwrite this file with your current Mac's values by running:
#   ./scripts/export-app-settings.sh
#
# A value of "default" resets that setting to the macOS factory default.
# Hot corners: 0 none, 2 Mission Control, 3 Application windows, 4 Desktop,
#   5 Start screen saver, 10 Put display to sleep, 11 Launchpad,
#   12 Notification Center, 13 Lock screen, 14 Quick Note

# Dock
DOCK_AUTOHIDE=true
DOCK_AUTOHIDE_DELAY=0
DOCK_TILESIZE=48
DOCK_SHOW_RECENTS=false

# Hot corners (action, then modifier key: 0 none)
HOT_CORNER_TL=2;  HOT_CORNER_TL_MOD=0
HOT_CORNER_TR=12; HOT_CORNER_TR_MOD=0
HOT_CORNER_BL=0;  HOT_CORNER_BL_MOD=0
HOT_CORNER_BR=4;  HOT_CORNER_BR_MOD=0

# Finder
FINDER_SHOW_ALL_EXTENSIONS=true
FINDER_SHOW_HIDDEN_FILES=true
FINDER_SHOW_PATHBAR=true
FINDER_SHOW_STATUSBAR=true
FINDER_EXTENSION_CHANGE_WARNING=false
FINDER_VIEW_STYLE=Nlsv   # Nlsv list, icnv icons, clmv columns, glyv gallery

# Keyboard (lower is faster)
KEY_REPEAT=2
INITIAL_KEY_REPEAT=15
PRESS_AND_HOLD=false     # false: holding a key repeats it

# Trackpad
TAP_TO_CLICK=true

# Screenshots
SCREENSHOT_DIR="$HOME/Screenshots"
SCREENSHOT_TYPE=png
