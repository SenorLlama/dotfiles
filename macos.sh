#!/usr/bin/env bash
#
# macOS settings. Run by bootstrap.sh, or on its own: ./macos.sh
# Safe to re-run: each line just sets a value.
# Change a value below and run the script again to apply it.

set -euo pipefail

SCREENSHOT_DIR="$HOME/Screenshots"

# Hot corners. Values:
#   0 none, 2 Mission Control, 3 Application windows, 4 Desktop,
#   5 Start screen saver, 10 Put display to sleep, 11 Launchpad,
#   12 Notification Center, 13 Lock screen, 14 Quick Note
HOT_CORNER_TOP_LEFT=2       # Mission Control
HOT_CORNER_TOP_RIGHT=12     # Notification Center
HOT_CORNER_BOTTOM_LEFT=0    # none (leaves Quick Note off)
HOT_CORNER_BOTTOM_RIGHT=4   # Desktop

echo "==> Applying macOS settings"

# Close System Settings so it doesn't overwrite these values.
osascript -e 'tell application "System Settings" to quit' >/dev/null 2>&1 || true

# ---------- Dock ----------
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock tilesize -int 48
defaults write com.apple.dock show-recents -bool false

# ---------- Hot corners ----------
defaults write com.apple.dock wvous-tl-corner -int "$HOT_CORNER_TOP_LEFT"
defaults write com.apple.dock wvous-tl-modifier -int 0
defaults write com.apple.dock wvous-tr-corner -int "$HOT_CORNER_TOP_RIGHT"
defaults write com.apple.dock wvous-tr-modifier -int 0
defaults write com.apple.dock wvous-bl-corner -int "$HOT_CORNER_BOTTOM_LEFT"
defaults write com.apple.dock wvous-bl-modifier -int 0
defaults write com.apple.dock wvous-br-corner -int "$HOT_CORNER_BOTTOM_RIGHT"
defaults write com.apple.dock wvous-br-modifier -int 0

# ---------- Finder ----------
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder AppleShowAllFiles -bool true        # hidden files
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv" # list view
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# ---------- Keyboard ----------
# Fast key repeat (lower is faster). Takes effect after logging out.
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15
# Hold a key to repeat it instead of showing the accent menu.
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false

# ---------- Trackpad ----------
# Tap to click, for the built-in and Bluetooth trackpads and the login screen.
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
defaults write NSGlobalDomain com.apple.mouse.tapBehavior -int 1

# ---------- Screenshots ----------
mkdir -p "$SCREENSHOT_DIR"
defaults write com.apple.screencapture location -string "$SCREENSHOT_DIR"
defaults write com.apple.screencapture type -string "png"

# Restart the apps that read these settings.
for app in Dock Finder SystemUIServer; do
    killall "$app" >/dev/null 2>&1 || true
done

echo "    Done. Key repeat and tap to click fully apply after you log out and back in."
