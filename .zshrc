# Homebrew: /opt/homebrew on Apple Silicon, /usr/local on Intel
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time oh-my-zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME=""  # prompt comes from Starship (see the end of this file)

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git sublime)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

# Folder Location Variables
export DOCS=~/Documents
export DOWN=~/Downloads
export PROJ=~/work

# Folder Location Aliases
alias docs="cd $DOCS"
alias down="cd $DOWN"
alias proj="cd $PROJ"

# Bash Profile Commands
alias azp=". ~/.zshrc"
alias ezp="st ~/.zshrc && azp"
alias lsa="ls -a"

# git helpers
alias gco="git checkout "
alias gcb="git checkout -b "
alias gtg="git tag "
alias gpt="git push origin --tags"
# git_clean: delete local branches whose branch on GitHub was deleted (e.g. after a PR merges)
alias git_clean="git fetch -p && git branch -vv | grep ': gone]' | awk '{print \$1}' | xargs git branch -D"
function parse_git_branch {
  git branch --no-color 2> /dev/null | sed -e '/^[^*]/d' -e 's/* \(.*\)/\1/'
}



# Node version manager (switches Node version per project on cd)
if command -v fnm >/dev/null 2>&1; then
  eval "$(fnm env --use-on-cd --shell zsh)"
fi

# Git settings live in ~/.gitconfig (linked from this repo by bootstrap.sh)

# Suggest commands from history as you type (press the right arrow to accept)
if [[ -n "$HOMEBREW_PREFIX" && -f "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
  source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi

# Prompt: Starship (keep this last)
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi
