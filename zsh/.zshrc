# Path
typeset -U path PATH
path=(
  "$HOME/bin"
  "$HOME/.local/bin"
  "$HOME/go/bin"
  "$HOME/.cargo/bin"
  "$HOME/.bun/bin"
  $path
)
export PATH

# ls colors
export LSCOLORS="Gxfxcxdxbxegedabagacad"
alias ls='ls -G'
alias l='ls -lah'
alias ll='ls -lh'
alias la='ls -lAh'

# History
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt append_history
setopt extended_history
setopt hist_ignore_dups
setopt hist_ignore_space
setopt hist_reduce_blanks
setopt inc_append_history
setopt hist_verify
unsetopt share_history

# Completion
ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
[[ -d "$ZSH_CACHE_DIR" ]] || mkdir -p "$ZSH_CACHE_DIR"

typeset -U fpath
if [[ -d /opt/homebrew/share/zsh/site-functions ]]; then
  fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
fi

autoload -Uz compinit
compinit -d "$ZSH_CACHE_DIR/zcompdump-$ZSH_VERSION"

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list \
  'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' \
  'r:|[._-]=* r:|=*' \
  'l:|=* r:|=*'
zstyle ':completion:*' special-dirs true
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path "$ZSH_CACHE_DIR"

# Git aliases
function git_main_branch() {
  command git rev-parse --git-dir &>/dev/null || return

  local ref remote
  for ref in refs/{heads,remotes/{origin,upstream}}/{main,trunk,mainline,default,stable,master}; do
    if command git show-ref -q --verify "$ref"; then
      echo "${ref:t}"
      return 0
    fi
  done

  for remote in origin upstream; do
    ref=$(command git rev-parse --abbrev-ref "$remote/HEAD" 2>/dev/null)
    if [[ "$ref" == "$remote/"* ]]; then
      echo "${ref#"$remote/"}"
      return 0
    fi
  done

  echo master
  return 1
}

function git_develop_branch() {
  command git rev-parse --git-dir &>/dev/null || return

  local branch
  for branch in dev devel develop development; do
    if command git show-ref -q --verify "refs/heads/$branch"; then
      echo "$branch"
      return 0
    fi
  done

  echo develop
  return 1
}

function git_current_branch() {
  command git symbolic-ref --short HEAD 2>/dev/null ||
    command git rev-parse --short HEAD 2>/dev/null
}

alias g='git'
alias gs='git status --short --branch'
alias ga='git add'
alias gaa='git add --all'
alias gd='git diff'
alias gds='git diff --staged'
alias gc='git commit'
alias gca='git commit --amend'
alias gl='git log --oneline --graph --decorate --all'
alias gf='git fetch --all --prune'
alias gp='git push'
alias gpf='git push --force-with-lease'
alias gr='git restore'
alias grs='git restore --staged'
alias gsw='git switch'
alias gswc='git switch -c'
alias gb='git branch'
alias gba='git branch --all'
alias gcb='git_current_branch'

function gmain() {
  local branch
  branch=$(git_main_branch) || return
  command git switch "$branch"
}

function gdev() {
  local branch
  branch=$(git_develop_branch) || return
  command git switch "$branch"
}

# Tmux shortcuts
alias ta='tmux attach-session || tmux new-session'

# Tools
if (( $+commands[zoxide] )); then
  eval "$(zoxide init --cmd "${ZOXIDE_CMD_OVERRIDE:-z}" zsh)"
fi

if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
fi

# Zsh plugins
ZSH_PLUGIN_DIR="$HOME/.zsh/plugins"

if [[ -r "$ZSH_PLUGIN_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
  ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
  source "$ZSH_PLUGIN_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi

if [[ -r "$ZSH_PLUGIN_DIR/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
  source "$ZSH_PLUGIN_DIR/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi
