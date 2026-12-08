# Fast, framework-free interactive Zsh. Local machine-only additions: ~/.zshrc.local
[[ -o interactive ]] || return

export HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history" HISTSIZE=100000 SAVEHIST=100000
setopt APPEND_HISTORY INC_APPEND_HISTORY_TIME SHARE_HISTORY HIST_EXPIRE_DUPS_FIRST
setopt HIST_FIND_NO_DUPS HIST_IGNORE_ALL_DUPS HIST_IGNORE_DUPS HIST_REDUCE_BLANKS
setopt HIST_SAVE_NO_DUPS HIST_VERIFY AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT
setopt INTERACTIVE_COMMENTS NO_BEEP

zmodload -i zsh/complist
autoload -Uz compinit
typeset -U path PATH fpath
# path_helper leaves /usr/bin ahead of Homebrew. Prepend Homebrew here, before
# ~/.local/bin, compinit, and mise, so the Homebrew ssh tools win while mise
# and personal bins stay in front of /opt/homebrew/bin.
eval "$(/opt/homebrew/bin/brew shellenv)"
path=("$HOME/.local/bin" $path)
completion_dir="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/completions"
[[ -d "$completion_dir" ]] && fpath=("$completion_dir" $fpath)
[[ -d "$HOME/.grok/completions/zsh" ]] && fpath=("$HOME/.grok/completions/zsh" $fpath)
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'
zstyle ':completion:*' special-dirs true
zcompdump="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump-${ZSH_VERSION}"
[[ -d ${zcompdump:h} ]] || command mkdir -p "${zcompdump:h}"
compinit -d "$zcompdump"
# Terraform distributes a Bash-style completion hook. Register it only when
# Terraform exists; it asks Terraform for candidates on Tab, never on prompt.
if (( $+commands[terraform] )); then
  autoload -Uz bashcompinit
  bashcompinit
  complete -C terraform terraform
fi
if (( $+commands[mise] )); then
  eval "$(mise activate zsh)"
elif [[ -x "$HOME/.local/bin/mise" ]]; then
  eval "$("$HOME/.local/bin/mise" activate zsh)"
fi

if (( $+commands[fzf] )); then
  source <(fzf --zsh)
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
  export FZF_CTRL_R_OPTS='--height 60% --layout=reverse --border --preview-window=hidden'
fi
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"

ANTIDOTE_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/antidote"
if [[ -f "$ANTIDOTE_HOME/.zsh_plugins.zsh" ]]; then
  ZSH_AUTOSUGGEST_STRATEGY=(history)
  ZSH_AUTOSUGGEST_USE_ASYNC=1
  ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=40
  source "$ANTIDOTE_HOME/.zsh_plugins.zsh"
fi

if (( $+commands[eza] )); then
  # eza intentionally gives -t a time-field argument, unlike BSD ls. Preserve
  # the familiar `ls -ltra` workflow by translating its time-sort flag.
  function ls() {
    local arg has_time_sort=false
    local -a ls_args
    for arg in "$@"; do
      if [[ "$arg" == -* && "$arg" == *t* ]]; then
        has_time_sort=true
        arg="${arg//t/}"
      fi
      [[ "$arg" == '-' ]] || ls_args+=("$arg")
    done
    if $has_time_sort; then
      command eza --group-directories-first --icons=auto --sort=modified "${ls_args[@]}"
    else
      command eza --group-directories-first --icons=auto "${ls_args[@]}"
    fi
  }
  alias ll='eza --long --group-directories-first --icons=auto --git'
  alias la='eza --all --group-directories-first --icons=auto'
  alias lt='eza --tree --level=2 --group-directories-first --icons=auto'
fi
(( $+commands[bat] )) && alias cat='bat'
alias c='clear' ..='cd ..' ...='cd ../..' ....='cd ../../..'
alias g='git' gs='git status --short --branch' ga='git add' gaa='git add --all'
alias gc='git commit' gcm='git commit -m' gca='git commit --amend' gcam='git commit --amend --no-edit'
alias gd='git diff' gds='git diff --staged' gl='git log --oneline --decorate --graph -20'
alias glo='git log --oneline --decorate -20' gp='git push' gpf='git push --force-with-lease'
alias gpl='git pull --rebase' gb='git branch' gco='git checkout' gcb='git checkout -b'
alias gst='git status' gsta='git stash' gsp='git stash push' gpop='git stash pop' grb='git rebase'
alias grba='git rebase --abort' grbc='git rebase --continue' gfix='git commit --fixup'
alias gundo='git reset --soft HEAD~1'
[[ -r "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"

# Persistent renderer plus native Git status: no Zsh PTY workers and no
# foreground `git status` for ordinary repositories. Keep this as the last line.
if (( $+commands[oh-my-posh] )); then
  eval "$(oh-my-posh init zsh --config "$HOME/.config/ohmyposh.toml" --strict)"
fi

# >>> grok installer >>>
export PATH="$HOME/.grok/bin:$PATH"
fpath=(~/.grok/completions/zsh $fpath)
autoload -Uz compinit && compinit -C
# <<< grok installer <<<
