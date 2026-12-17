# dotfiles

Sets up a new Mac (Apple Silicon or Intel) with my apps, tools, shell config, macOS settings and app settings.

## New Mac

Paste this into Terminal:

```sh
bash -c "$(curl -fsSL https://raw.githubusercontent.com/SenorLlama/dotfiles/master/install.sh)"
```

It installs the Xcode Command Line Tools if needed, creates `~/work` and clones this repo to `~/work/dotfiles`, and runs `bootstrap.sh`.
Already have a clone? Run `./bootstrap.sh` from it instead.

Everything is safe to run more than once. `bootstrap.sh`:

1. Asks for your password once (and turns on Touch ID for sudo), then installs the Xcode Command Line Tools
2. Installs Homebrew and puts it on your PATH
3. Installs everything in [`Brewfile`](Brewfile)
4. Installs Oh My Zsh
5. Links `.zshrc`, `.gitconfig`, `config/starship.toml` and the global git ignore list (`config/git/ignore`) into your home folder (old copies go to `~/.dotfiles-backup/`)
6. Applies macOS settings from [`config/macos-settings.sh`](config/macos-settings.sh): Dock, hot corners, Finder, key repeat, tap to click, screenshots folder
7. Restores app settings from [`apps/`](apps/README.md): iTerm2, Sublime Text, Raycast, GoLand
8. Installs the latest Node LTS (fnm) and the latest Python (uv)

## Before you switch Macs

On the old Mac, save its settings into the repo:

```sh
cd ~/work/dotfiles && git pull && ./scripts/export-app-settings.sh
```

It:

- Reads your current macOS settings (Dock, hot corners, Finder, keyboard, trackpad, screenshots) into [`config/macos-settings.sh`](config/macos-settings.sh), which `macos.sh` applies on the new Mac
- Copies iTerm2 and Sublime Text settings, and warns about anything in Sublime's settings that looks like an API key (this repo is public)
- Tells you how to export Raycast and GoLand settings

Then review with `git diff`, commit and push. See [`apps/README.md`](apps/README.md) for the app details.

## Changing things

- **Apps:** edit `Brewfile`, then run `brew bundle` in this folder.
- **macOS settings:** edit `config/macos-settings.sh`, then run `./macos.sh`.
- **Shell, git, prompt, Sublime, iTerm2:** these are linked to the repo, so changes save here directly. Commit them.
