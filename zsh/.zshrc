# Ghostty only injects shell integration into the shell it launches directly.
# Source it again so interactive zsh shells created by tmux retain SSH integration.
if [[ -n "${GHOSTTY_RESOURCES_DIR:-}" ]]; then
  source "$GHOSTTY_RESOURCES_DIR/shell-integration/zsh/ghostty-integration"
fi

# https://github.com/romkatv/powerlevel10k?tab=readme-ov-file#how-do-i-initialize-direnv-when-using-instant-prompt
(( ${+commands[direnv]} )) && emulate zsh -c "$(direnv export zsh)"
# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
# Powerlevel10k's gitstatus can move a shell out of the terminal's foreground
# process group when a launcher such as Rex starts it without job control.
if [[ -o monitor && -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi
(( ${+commands[direnv]} )) && emulate zsh -c "$(direnv hook zsh)"

if [[ -o monitor ]]; then
  source /opt/homebrew/share/powerlevel10k/powerlevel10k.zsh-theme
fi

# Keep PATH entries unique across repeated reloads.
typeset -U path PATH

# alias ripgrep to grep
# https://news.ycombinator.com/item?id=22281977
alias grep="rg"
# alias grep="rg -uuu"

# alias bat to cat
alias cat="bat"
# alias cat="bat --paging=never"

# nvim editor quick access
n() { if [ "$#" -eq 0 ]; then nvim .; else nvim "$@"; fi; }
# alias for nvim
alias vim="nvim"
alias vi="nvim"
alias vimdiff='nvim -d'

# kubectl editor
export KUBE_EDITOR="nvim"

# Homebrew install golang
export GOPATH=$HOME/go
export GOROOT="$(brew --prefix golang)/libexec"
path+=("${GOPATH}/bin" "${GOROOT}/bin")

# alias python3
alias python='python3'
# ctags
alias ctags='/opt/homebrew/bin/ctags'

# krew
path=("${KREW_ROOT:-$HOME/.krew}/bin" $path)
# tfswitch for terraform
path+=("$HOME/bin")

# kubecolor
alias kubectl="kubecolor"

# kubectl prompt
autoload -U colors; colors
source /opt/homebrew/etc/zsh-kubectl-prompt/kubectl.zsh
# default kubectl prompt
RPROMPT='%{$fg[blue]%}($ZSH_KUBECTL_PROMPT)%{$reset_color%}'

# enable git completion
autoload -Uz compinit && compinit

# History control for zsh
# https://unix.stackexchange.com/questions/568907/why-do-i-lose-my-zsh-history
HISTFILE=$HOME/.zsh_history

# Append history lines to the history file instead of overwriting it
setopt append_history
# Ignore commands that start with a space in the history
setopt hist_ignore_space
# Ignore duplicate commands in the history
setopt hist_ignore_all_dups
# Number of history entries kept in memory
HISTSIZE=500000
# Number of history entries saved to the history file
SAVEHIST=500000
# Write each command to the history file immediately after it is executed
setopt inc_append_history
# Share history between all running zsh sessions in real time
setopt share_history

# claude code
path+=("$HOME/.claude/local")
# To stop Claude getting confused about which directory it should be running commands in
export CLAUDE_BASH_MAINTAIN_PROJECT_WORKING_DIR=1

# llm tools
export EDITOR="nvim"

# # fzf init
# if command -v fzf &> /dev/null; then
#   source <(fzf --zsh)
# fi

# zoxide init
if command -v zoxide &> /dev/null; then
  eval "$(zoxide init zsh)"

  # zoxide required
  alias cd="zd"
  zd() {
    if [ $# -eq 0 ]; then
      builtin cd ~ && return
    elif [ -d "$1" ]; then
      builtin cd "$1"
    else
      z "$@" && printf " \U000F17A9 " && pwd || echo "Error: Directory not found"
    fi
  }
fi

# File system, fzf and eza aliases
alias ls='eza -lh --group-directories-first --icons=auto'
alias lsa='ls -a'
alias lt='eza --tree --level=2 --long --icons --git'
alias lta='lt -a'
alias ff="fzf --preview 'bat --style=numbers --color=always {}'"

# ~/.local/bin is added to PATH in ~/.zshenv so it applies to every shell
# (interactive, login, and non-interactive), not just this interactive config.

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
if [[ -o monitor && -f ~/.p10k.zsh ]]; then
  source ~/.p10k.zsh
fi

# Source local-only configuration for machine-specific secrets and overrides.
[[ ! -f ~/.zshrc.local ]] || source ~/.zshrc.local
