#!/usr/bin/env bash
#
# Run on your CURRENT Mac to copy its macOS settings and app settings into
# this repo, so a new Mac set up from the repo matches this one.
#
#   cd ~/work/dotfiles && ./scripts/export-app-settings.sh
#
# Then review the changes with `git status` / `git diff` and commit them.

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APPS="$DOTFILES_DIR/apps"

info() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
todo() { printf '\033[1;33m  todo\033[0m %s\n' "$*"; }
alert() { printf '\033[1;31m  WARNING\033[0m %s\n' "$*"; }

[[ "$(uname -s)" == "Darwin" ]] || { echo "Run this on your Mac." >&2; exit 1; }

# ---------------------------------------------------------------------------
info "macOS settings"
SETTINGS="$DOTFILES_DIR/config/macos-settings.sh"

# read_pref [-currentHost] <domain> <key> <type>
# Prints the current value (shell-quoted), or "default" if it was never
# changed on this Mac.
read_pref() {
    local host=()
    if [[ "$1" == "-currentHost" ]]; then host=(-currentHost); shift; fi
    local value
    if ! value="$(defaults ${host[@]+"${host[@]}"} read "$1" "$2" 2>/dev/null)"; then
        echo default
        return
    fi
    if [[ "$3" == bool ]]; then
        case "$value" in 1|true|YES) value=true ;; *) value=false ;; esac
    fi
    printf '%q\n' "$value"
}

# Screenshots folder: store it relative to $HOME so it works with any username.
shot_dir="$(defaults read com.apple.screencapture location 2>/dev/null || echo default)"
shot_dir="${shot_dir/#\~/$HOME}"
if [[ "$shot_dir" == "$HOME"* ]]; then
    shot_dir_line="SCREENSHOT_DIR=\"\$HOME${shot_dir#"$HOME"}\""
else
    shot_dir_line="SCREENSHOT_DIR=$(printf '%q' "$shot_dir")"
fi

# Tap to click that was never turned on means off.
tap="$(read_pref com.apple.AppleMultitouchTrackpad Clicking bool)"
[[ "$tap" == default ]] && tap=false

computer="$(scutil --get ComputerName 2>/dev/null || hostname)"

{
    echo "# shellcheck shell=bash disable=SC2034"
    echo "# macOS settings applied by macos.sh."
    echo "#"
    echo "# Exported from \"$computer\" on $(date +%Y-%m-%d) by scripts/export-app-settings.sh."
    echo "# Run that script again to refresh this file, or edit values by hand."
    echo "#"
    echo "# A value of \"default\" resets that setting to the macOS factory default."
    echo "# Hot corners: 0 none, 2 Mission Control, 3 Application windows, 4 Desktop,"
    echo "#   5 Start screen saver, 10 Put display to sleep, 11 Launchpad,"
    echo "#   12 Notification Center, 13 Lock screen, 14 Quick Note"
    echo
    echo "# Dock"
    echo "DOCK_AUTOHIDE=$(read_pref com.apple.dock autohide bool)"
    echo "DOCK_AUTOHIDE_DELAY=$(read_pref com.apple.dock autohide-delay float)"
    echo "DOCK_TILESIZE=$(read_pref com.apple.dock tilesize int)"
    echo "DOCK_SHOW_RECENTS=$(read_pref com.apple.dock show-recents bool)"
    echo
    echo "# Hot corners (action, then modifier key: 0 none)"
    for c in tl tr bl br; do
        upper="$(echo "$c" | tr '[:lower:]' '[:upper:]')"
        echo "HOT_CORNER_$upper=$(read_pref com.apple.dock "wvous-$c-corner" int); HOT_CORNER_${upper}_MOD=$(read_pref com.apple.dock "wvous-$c-modifier" int)"
    done
    echo
    echo "# Finder"
    echo "FINDER_SHOW_ALL_EXTENSIONS=$(read_pref NSGlobalDomain AppleShowAllExtensions bool)"
    echo "FINDER_SHOW_HIDDEN_FILES=$(read_pref com.apple.finder AppleShowAllFiles bool)"
    echo "FINDER_SHOW_PATHBAR=$(read_pref com.apple.finder ShowPathbar bool)"
    echo "FINDER_SHOW_STATUSBAR=$(read_pref com.apple.finder ShowStatusBar bool)"
    echo "FINDER_EXTENSION_CHANGE_WARNING=$(read_pref com.apple.finder FXEnableExtensionChangeWarning bool)"
    echo "FINDER_VIEW_STYLE=$(read_pref com.apple.finder FXPreferredViewStyle string)   # Nlsv list, icnv icons, clmv columns, glyv gallery"
    echo
    echo "# Keyboard (lower is faster)"
    echo "KEY_REPEAT=$(read_pref NSGlobalDomain KeyRepeat int)"
    echo "INITIAL_KEY_REPEAT=$(read_pref NSGlobalDomain InitialKeyRepeat int)"
    echo "PRESS_AND_HOLD=$(read_pref NSGlobalDomain ApplePressAndHoldEnabled bool)   # false: holding a key repeats it"
    echo
    echo "# Trackpad"
    echo "TAP_TO_CLICK=$tap"
    echo
    echo "# Screenshots"
    echo "$shot_dir_line"
    echo "SCREENSHOT_TYPE=$(read_pref com.apple.screencapture type string)"
} > "$SETTINGS"

echo "  saved to config/macos-settings.sh"

# ---------------------------------------------------------------------------
info "iTerm2"
ITERM_PLIST="$HOME/Library/Preferences/com.googlecode.iterm2.plist"
if [[ "$(defaults read com.googlecode.iterm2 LoadPrefsFromCustomFolder 2>/dev/null || true)" == "1" ]]; then
    echo "  iTerm2 already saves to $(defaults read com.googlecode.iterm2 PrefsCustomFolder). Nothing to copy."
elif [[ -f "$ITERM_PLIST" ]]; then
    # Quit iTerm2 first if this runs from a different terminal, so the file is current.
    cp "$ITERM_PLIST" "$APPS/iterm2/com.googlecode.iterm2.plist"
    plutil -convert xml1 "$APPS/iterm2/com.googlecode.iterm2.plist"  # readable diffs
    echo "  copied to apps/iterm2/"
else
    todo "no iTerm2 settings found"
fi

# ---------------------------------------------------------------------------
info "Sublime Text"
SUBLIME_USER="$HOME/Library/Application Support/Sublime Text/Packages/User"
if [[ -L "$SUBLIME_USER" ]]; then
    echo "  already linked to this repo. Nothing to copy."
elif [[ -d "$SUBLIME_USER" ]]; then
    mkdir -p "$APPS/sublime/User"
    rsync -a --delete \
        --exclude 'Package Control.cache/' \
        --exclude 'Package Control.last-run' \
        --exclude '*.sublime_session' \
        "$SUBLIME_USER/" "$APPS/sublime/User/"
    echo "  copied to apps/sublime/User/"
else
    todo "no Sublime Text settings found"
fi

# Look for anything that looks like a secret. Prints file and line only, not the value.
if [[ -d "$APPS/sublime/User" ]]; then
    secret_pattern='(api[_-]?key|access[_-]?token|auth[_-]?token|secret|password|passwd|bearer|"token"|sk-[A-Za-z0-9_-]{16,}|gh[pousr]_[A-Za-z0-9]{20,}|xox[abprs]-[A-Za-z0-9-]{10,}|AKIA[0-9A-Z]{16})'
    hits="$(grep -rIinE "$secret_pattern" "$APPS/sublime/User" 2>/dev/null | cut -d: -f1,2 || true)"
    if [[ -n "$hits" ]]; then
        alert "possible API keys or passwords in Sublime settings. This repo is PUBLIC."
        while IFS= read -r hit; do
            echo "         ${hit#"$DOTFILES_DIR/"}"
        done <<< "$hits"
        echo "         Open each line above. Remove the key, or add that file to apps/.gitignore, before you commit."
    else
        echo "  no likely API keys found in Sublime settings"
    fi
fi

# ---------------------------------------------------------------------------
info "Raycast (manual export)"
if compgen -G "$APPS/raycast/*.rayconfig" >/dev/null; then
    echo "  found: $(cd "$APPS/raycast" && ls -- *.rayconfig)"
fi
todo "In Raycast, run 'Export Settings & Data', set a password, and save the file into:"
echo "         $APPS/raycast/"

# ---------------------------------------------------------------------------
info "GoLand (manual export)"
if [[ -f "$APPS/goland/settings.zip" ]]; then
    echo "  found: apps/goland/settings.zip"
fi
todo "In GoLand, choose File > Manage IDE Settings > Export Settings, and save it as:"
echo "         $APPS/goland/settings.zip"

info "Next: review with 'git status' and 'git diff', then commit and push."
