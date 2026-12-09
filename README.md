# dotfiles

Sets up a new Mac (Apple Silicon or Intel) with my apps, tools and shell config.

## New Mac

```sh
git clone https://github.com/SenorLlama/dotfiles.git ~/dotfiles
cd ~/dotfiles && ./bootstrap.sh
```

If `git` isn't there yet, macOS will offer to install the Command Line Tools first. Accept, then run the command again.

The script is safe to run more than once. It:

1. Installs the Xcode Command Line Tools
2. Installs Homebrew and puts it on your PATH
3. Installs everything in [`Brewfile`](Brewfile)
4. Installs Oh My Zsh
5. Links `.zshrc` and `.gitconfig` into your home folder (old copies go to `~/.dotfiles-backup/`)
6. Installs the latest Node LTS (fnm) and the latest Python (uv)

## Adding or removing apps

Edit `Brewfile`, then run `brew bundle` in this folder.
Because the dotfiles are symlinked, edits to `.zshrc` and `.gitconfig` here take effect right away.
