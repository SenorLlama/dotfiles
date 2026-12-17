#!/usr/bin/env bash
#
# Set up a new Mac from this repo.
#
#   bash -c "$(curl -fsSL https://raw.githubusercontent.com/SenorLlama/dotfiles/master/install.sh)"
#
# or, from a clone of this repo:  ./bootstrap.sh
#
# Safe to run more than once: every step checks what is already done.

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

info() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
ok()   { printf '\033[1;32m  ok\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m  warning\033[0m %s\n' "$*"; }
fail() { printf '\033[1;31m  error\033[0m %s\n' "$*" >&2; exit 1; }

trap 'fail "bootstrap.sh stopped at line $LINENO. Fix the error above and run it again."' ERR

[[ "$(uname -s)" == "Darwin" ]] || fail "This script is for macOS."

# ---------------------------------------------------------------------------
info "Administrator password"
# Homebrew and some apps (DisplayLink, Zoom) need sudo partway through. Ask
# once now and keep it fresh until this script ends, so you can walk away.
echo "  Enter your Mac login password once. Setup won't ask again."
sudo -v
while true; do sudo -n true; sleep 50; kill -0 "$$" 2>/dev/null || exit; done 2>/dev/null &
SUDO_KEEPALIVE_PID=$!
trap 'kill "$SUDO_KEEPALIVE_PID" 2>/dev/null || true' EXIT
ok "got it"

# ---------------------------------------------------------------------------
info "Touch ID for sudo"
# sudo_local is the macOS file meant for this, and macOS updates keep it.
SUDO_LOCAL=/etc/pam.d/sudo_local
if grep -qE '^auth[[:space:]]+sufficient[[:space:]]+pam_tid\.so' "$SUDO_LOCAL" 2>/dev/null; then
    ok "already on"
elif [[ ! -f /etc/pam.d/sudo_local.template ]]; then
    warn "this macOS is older than Sonoma; skipping Touch ID for sudo"
else
    echo 'auth       sufficient     pam_tid.so' | sudo tee -a "$SUDO_LOCAL" >/dev/null
    ok "on (sudo in Terminal now accepts your fingerprint)"
fi

# ---------------------------------------------------------------------------
info "Xcode Command Line Tools"
if xcode-select -p >/dev/null 2>&1; then
    ok "already installed"
else
    xcode-select --install || true
    echo "  A macOS dialog opened. Click Install and wait for it to finish."
    until xcode-select -p >/dev/null 2>&1; do
        sleep 10
    done
    ok "installed"
fi

# ---------------------------------------------------------------------------
info "Homebrew"
if [[ -x /opt/homebrew/bin/brew ]]; then
    BREW=/opt/homebrew/bin/brew          # Apple Silicon
elif [[ -x /usr/local/bin/brew ]]; then
    BREW=/usr/local/bin/brew             # Intel
else
    # NONINTERACTIVE: skip "Press RETURN"; sudo was already granted above.
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    if [[ -x /opt/homebrew/bin/brew ]]; then
        BREW=/opt/homebrew/bin/brew
    else
        BREW=/usr/local/bin/brew
    fi
fi
# Put brew on PATH for the rest of this script.
eval "$("$BREW" shellenv)"
ok "$(brew --version | head -1) at $(brew --prefix)"

# ---------------------------------------------------------------------------
info "Packages and apps from Brewfile"
# Downloads come from many different servers, and any one of them can drop a
# connection. Retry each download, then retry the whole bundle: brew bundle
# skips what is already installed, so each pass only retries what failed.
export HOMEBREW_CURL_RETRIES=5
BREWFILE="$DOTFILES_DIR/Brewfile"
brew update || warn "brew update failed (network?). Continuing with the current package list."

BUNDLE_MISSING=""
for attempt in 1 2 3; do
    if brew bundle --file="$BREWFILE"; then
        break
    fi
    if [[ $attempt -lt 3 ]]; then
        warn "some downloads failed. Retrying the missing ones in 15 seconds (attempt $((attempt + 1)) of 3)..."
        sleep 15
    fi
done
if brew bundle check --file="$BREWFILE" --no-upgrade >/dev/null 2>&1; then
    ok "everything in the Brewfile is installed"
else
    BUNDLE_MISSING="$(brew bundle check --file="$BREWFILE" --no-upgrade --verbose 2>/dev/null | grep -E '^→|needs to be installed' || true)"
    warn "some items are still missing after 3 tries. Setup will continue."
fi

# ---------------------------------------------------------------------------
info "Oh My Zsh"
if [[ -d "$HOME/.oh-my-zsh" ]]; then
    ok "already installed"
else
    # --unattended: don't switch into a new shell (that would stop this script)
    # KEEP_ZSHRC: don't write its own .zshrc; ours is linked below
    if omz_installer="$(curl -fsSL --retry 3 https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
        && RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$omz_installer" "" --unattended; then
        ok "installed"
    else
        warn "Oh My Zsh install failed (network?). Run ./bootstrap.sh again to retry."
    fi
fi

# ---------------------------------------------------------------------------
info "Linking dotfiles"
# link <path in repo> [destination]   (destination defaults to ~/<path in repo>)
link() {
    local src="$DOTFILES_DIR/$1" dest="${2:-$HOME/$1}"
    if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
        ok "$dest already linked"
        return
    fi
    mkdir -p "$(dirname "$dest")"
    if [[ -e "$dest" || -L "$dest" ]]; then
        mkdir -p "$BACKUP_DIR"
        mv "$dest" "$BACKUP_DIR/"
        warn "moved your old $dest to $BACKUP_DIR"
    fi
    ln -s "$src" "$dest"
    ok "$dest -> $src"
}
link .zshrc
link .gitconfig
link config/starship.toml "$HOME/.config/starship.toml"
link config/git/ignore "$HOME/.config/git/ignore"

# ---------------------------------------------------------------------------
info "macOS settings"
"$DOTFILES_DIR/macos.sh"

# ---------------------------------------------------------------------------
info "App settings"
APPS="$DOTFILES_DIR/apps"

# iTerm2: load and save settings in the repo folder.
if [[ -f "$APPS/iterm2/com.googlecode.iterm2.plist" ]]; then
    defaults write com.googlecode.iterm2 PrefsCustomFolder -string "$APPS/iterm2"
    defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true
    ok "iTerm2 uses settings from apps/iterm2 (applies next time iTerm2 opens)"
else
    warn "no iTerm2 settings in apps/iterm2 yet (see apps/README.md)"
fi

# Sublime Text: link the User package folder.
if [[ -d "$APPS/sublime/User" ]]; then
    link apps/sublime/User "$HOME/Library/Application Support/Sublime Text/Packages/User"
else
    warn "no Sublime Text settings in apps/sublime/User yet (see apps/README.md)"
fi

# Raycast: open the newest export; Raycast asks for its password.
RAYCONFIG="$(find "$APPS/raycast" -name '*.rayconfig' -print 2>/dev/null | sort | tail -1)"
RAYCAST_MARK="$HOME/.local/state/dotfiles/raycast-imported"
if [[ -n "$RAYCONFIG" && "$(cat "$RAYCAST_MARK" 2>/dev/null || true)" == "$(basename "$RAYCONFIG")" ]]; then
    ok "Raycast already imported $(basename "$RAYCONFIG")"
elif [[ -n "$RAYCONFIG" ]]; then
    if open -a Raycast "$RAYCONFIG"; then
        mkdir -p "$(dirname "$RAYCAST_MARK")"
        basename "$RAYCONFIG" > "$RAYCAST_MARK"
        ok "opened $(basename "$RAYCONFIG") in Raycast"
    else
        warn "could not open $RAYCONFIG; import it from Raycast by hand"
    fi
else
    warn "no Raycast export in apps/raycast yet (see apps/README.md)"
fi

# GoLand: import is manual; reminder printed at the end.
[[ -f "$APPS/goland/settings.zip" ]] || warn "no GoLand export in apps/goland yet (see apps/README.md)"

# ---------------------------------------------------------------------------
info "Node.js (latest LTS, through fnm)"
if command -v fnm >/dev/null 2>&1; then
    eval "$(fnm env --shell bash)"
    fnm install --lts
    fnm default lts-latest
    ok "node $(fnm exec --using=default node --version)"
else
    warn "fnm is not installed, skipping Node"
fi

# ---------------------------------------------------------------------------
info "Python (latest, through uv)"
if command -v uv >/dev/null 2>&1; then
    uv python install
    ok "$(uv python find)"
else
    warn "uv is not installed, skipping Python"
fi

# ---------------------------------------------------------------------------
info "Done"
if [[ -n "$BUNDLE_MISSING" ]]; then
    printf '\033[1;33m  These Brewfile items did not install (usually a dropped download):\033[0m\n'
    while IFS= read -r line; do echo "    $line"; done <<< "$BUNDLE_MISSING"
    echo "  Run ./bootstrap.sh again to retry them. Everything already done is skipped."
    echo
fi
cat <<'EOF'
  Next steps:
  1. Restart your Mac so DisplayLink can load its driver.
  2. Open a new terminal window to load the new .zshrc.
  3. Run 'gh auth login' to sign in to GitHub. git push and pull over HTTPS
     then use that sign-in too.
  4. Open each app once to sign in and grant the permissions it asks for.
  5. Install Muse (Meta) from https://ai.meta.com/muse/download/
     (Homebrew has no working cask for it yet.)
  6. GoLand: File > Manage IDE Settings > Import Settings, and pick
     apps/goland/settings.zip in this repo.
  7. Log out and back in so key repeat and tap to click apply.
EOF
