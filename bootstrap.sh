#!/usr/bin/env bash
#
# Set up a new Mac from this repo.
#
#   git clone https://github.com/SenorLlama/dotfiles.git ~/dotfiles
#   cd ~/dotfiles && ./bootstrap.sh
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
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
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
brew update
if ! brew bundle --file="$DOTFILES_DIR/Brewfile"; then
    warn "some items in the Brewfile failed. The rest were installed."
    warn "Run 'brew bundle --file=$DOTFILES_DIR/Brewfile' again later to retry them."
fi

# ---------------------------------------------------------------------------
info "Oh My Zsh"
if [[ -d "$HOME/.oh-my-zsh" ]]; then
    ok "already installed"
else
    # --unattended: don't switch into a new shell (that would stop this script)
    # KEEP_ZSHRC: don't write its own .zshrc; ours is linked below
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
        "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
        "" --unattended
    ok "installed"
fi

# ---------------------------------------------------------------------------
info "Linking dotfiles"
link() {
    local src="$DOTFILES_DIR/$1" dest="$HOME/$1"
    if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
        ok "$dest already linked"
        return
    fi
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
cat <<'EOF'
  Next steps:
  1. Restart your Mac so DisplayLink can load its driver.
  2. Open a new terminal window to load the new .zshrc.
  3. Run 'gh auth login' to sign in to GitHub.
  4. Open each app once to sign in and grant the permissions it asks for.
  5. In iTerm2, set the font to "JetBrainsMono Nerd Font" (Settings > Profiles > Text)
     so the Starship prompt icons show.
  6. Install Muse (Meta) from https://ai.meta.com/muse/download/
     (Homebrew has no working cask for it yet.)
EOF
