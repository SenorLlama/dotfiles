#!/usr/bin/env bash
#
# One-line setup for a new Mac:
#
#   bash -c "$(curl -fsSL https://raw.githubusercontent.com/SenorLlama/dotfiles/master/install.sh)"
#
# Clones (or updates) this repo into ~/work/dotfiles, then runs bootstrap.sh.
# Set DOTFILES_DIR to clone somewhere else.

set -euo pipefail

REPO_URL="https://github.com/SenorLlama/dotfiles.git"
DOTFILES_DIR="${DOTFILES_DIR:-$HOME/work/dotfiles}"

[[ "$(uname -s)" == "Darwin" ]] || { echo "This script is for macOS." >&2; exit 1; }

# git on a new Mac comes with the Xcode Command Line Tools.
if ! xcode-select -p >/dev/null 2>&1; then
    echo "==> Installing Xcode Command Line Tools (needed for git)"
    xcode-select --install || true
    echo "    A macOS dialog opened. Click Install and wait for it to finish."
    until xcode-select -p >/dev/null 2>&1; do
        sleep 10
    done
fi

if [[ -d "$DOTFILES_DIR/.git" ]]; then
    echo "==> Updating $DOTFILES_DIR"
    git -C "$DOTFILES_DIR" pull --ff-only
else
    echo "==> Cloning dotfiles into $DOTFILES_DIR"
    mkdir -p "$(dirname "$DOTFILES_DIR")"
    git clone "$REPO_URL" "$DOTFILES_DIR"
fi

exec "$DOTFILES_DIR/bootstrap.sh"
