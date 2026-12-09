#!/usr/bin/env bash
#
# Run on your CURRENT Mac to copy app settings into this repo.
# Then review the changes with `git status` / `git diff` and commit them.

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APPS="$DOTFILES_DIR/apps"

info() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
todo() { printf '\033[1;33m  todo\033[0m %s\n' "$*"; }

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
    todo "check apps/sublime/User for API keys or tokens before committing (this repo is public)"
else
    todo "no Sublime Text settings found"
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

info "Next: review with 'git status', then commit and push."
