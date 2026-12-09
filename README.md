# dotfiles

Sets up a new Mac (Apple Silicon or Intel) with my apps, tools, shell config, macOS settings and app settings.

## New Mac

Paste this into Terminal:

```sh
bash -c "$(curl -fsSL https://raw.githubusercontent.com/SenorLlama/dotfiles/master/install.sh)"
```

It installs the Xcode Command Line Tools if needed, clones this repo to `~/dotfiles`, and runs `bootstrap.sh`.
Already have a clone? Run `./bootstrap.sh` from it instead.

Everything is safe to run more than once. `bootstrap.sh`:

1. Installs the Xcode Command Line Tools
2. Installs Homebrew and puts it on your PATH
3. Installs everything in [`Brewfile`](Brewfile)
4. Installs Oh My Zsh
5. Links `.zshrc`, `.gitconfig` and `config/starship.toml` into your home folder (old copies go to `~/.dotfiles-backup/`)
6. Applies macOS settings from [`macos.sh`](macos.sh): Dock, hot corners, Finder, key repeat, tap to click, screenshots folder
7. Restores app settings from [`apps/`](apps/README.md): iTerm2, Sublime Text, Raycast, GoLand
8. Installs the latest Node LTS (fnm) and the latest Python (uv)

## Before you switch Macs

On the old Mac, save your app settings into the repo:

```sh
./scripts/export-app-settings.sh
```

It copies iTerm2 and Sublime Text settings and tells you how to export Raycast and GoLand. See [`apps/README.md`](apps/README.md).

## Changing things

- **Apps:** edit `Brewfile`, then run `brew bundle` in this folder.
- **macOS settings:** edit `macos.sh`, then run `./macos.sh`.
- **Shell, git, prompt, Sublime, iTerm2:** these are linked to the repo, so changes save here directly. Commit them.
