#!/usr/bin/env bash
#
# macOS settings. Run by bootstrap.sh, or on its own: ./macos.sh
# The values live in config/macos-settings.sh. Edit that file (or refresh it
# from your current Mac with scripts/export-app-settings.sh) and run this again.
# Safe to re-run: each line just sets a value.

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=config/macos-settings.sh
source "$DOTFILES_DIR/config/macos-settings.sh"

# pref [-currentHost] <domain> <key> <type> <value>
# A value of "default" deletes the key, which restores the macOS default.
pref() {
    local host=()
    if [[ "$1" == "-currentHost" ]]; then host=(-currentHost); shift; fi
    local domain="$1" key="$2" type="$3" value="$4"
    if [[ "$value" == "default" ]]; then
        defaults ${host[@]+"${host[@]}"} delete "$domain" "$key" >/dev/null 2>&1 || true
    else
        defaults ${host[@]+"${host[@]}"} write "$domain" "$key" "-$type" "$value"
    fi
}

echo "==> Applying macOS settings"

# Close System Settings so it doesn't overwrite these values.
osascript -e 'tell application "System Settings" to quit' >/dev/null 2>&1 || true

# ---------- Dock ----------
pref com.apple.dock autohide       bool  "$DOCK_AUTOHIDE"
pref com.apple.dock autohide-delay float "$DOCK_AUTOHIDE_DELAY"
pref com.apple.dock tilesize       int   "$DOCK_TILESIZE"
pref com.apple.dock show-recents   bool  "$DOCK_SHOW_RECENTS"

# ---------- Hot corners ----------
pref com.apple.dock wvous-tl-corner   int "$HOT_CORNER_TL"
pref com.apple.dock wvous-tl-modifier int "$HOT_CORNER_TL_MOD"
pref com.apple.dock wvous-tr-corner   int "$HOT_CORNER_TR"
pref com.apple.dock wvous-tr-modifier int "$HOT_CORNER_TR_MOD"
pref com.apple.dock wvous-bl-corner   int "$HOT_CORNER_BL"
pref com.apple.dock wvous-bl-modifier int "$HOT_CORNER_BL_MOD"
pref com.apple.dock wvous-br-corner   int "$HOT_CORNER_BR"
pref com.apple.dock wvous-br-modifier int "$HOT_CORNER_BR_MOD"

# ---------- Finder ----------
pref NSGlobalDomain   AppleShowAllExtensions         bool   "$FINDER_SHOW_ALL_EXTENSIONS"
pref com.apple.finder AppleShowAllFiles              bool   "$FINDER_SHOW_HIDDEN_FILES"
pref com.apple.finder ShowPathbar                    bool   "$FINDER_SHOW_PATHBAR"
pref com.apple.finder ShowStatusBar                  bool   "$FINDER_SHOW_STATUSBAR"
pref com.apple.finder FXEnableExtensionChangeWarning bool   "$FINDER_EXTENSION_CHANGE_WARNING"
pref com.apple.finder FXPreferredViewStyle           string "$FINDER_VIEW_STYLE"
# No .DS_Store files on network and USB drives.
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# ---------- Keyboard ----------
pref NSGlobalDomain KeyRepeat                int  "$KEY_REPEAT"
pref NSGlobalDomain InitialKeyRepeat         int  "$INITIAL_KEY_REPEAT"
pref NSGlobalDomain ApplePressAndHoldEnabled bool "$PRESS_AND_HOLD"

# ---------- Trackpad ----------
# Tap to click, for the built-in and Bluetooth trackpads and the login screen.
if [[ "$TAP_TO_CLICK" == "true" ]]; then tap=1; else tap=0; fi
pref com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking bool "$TAP_TO_CLICK"
pref com.apple.AppleMultitouchTrackpad Clicking bool "$TAP_TO_CLICK"
pref -currentHost NSGlobalDomain com.apple.mouse.tapBehavior int "$tap"
pref NSGlobalDomain com.apple.mouse.tapBehavior int "$tap"

# ---------- Screenshots ----------
if [[ "$SCREENSHOT_DIR" != "default" ]]; then mkdir -p "$SCREENSHOT_DIR"; fi
pref com.apple.screencapture location string "$SCREENSHOT_DIR"
pref com.apple.screencapture type     string "$SCREENSHOT_TYPE"

# Restart the apps that read these settings.
for app in Dock Finder SystemUIServer; do
    killall "$app" >/dev/null 2>&1 || true
done

echo "    Done. Key repeat and tap to click fully apply after you log out and back in."
