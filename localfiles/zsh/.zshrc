# Fast, framework-free interactive Zsh. Local machine-only additions: ~/.zshrc.local
[[ -o interactive ]] || return

export HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history" HISTSIZE=100000 SAVEHIST=100000
setopt APPEND_HISTORY INC_APPEND_HISTORY_TIME SHARE_HISTORY HIST_EXPIRE_DUPS_FIRST
setopt HIST_FIND_NO_DUPS HIST_IGNORE_ALL_DUPS HIST_IGNORE_DUPS HIST_REDUCE_BLANKS
setopt HIST_SAVE_NO_DUPS HIST_VERIFY AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT
setopt INTERACTIVE_COMMENTS NO_BEEP

zmodload -i zsh/complist
autoload -Uz compinit
[[ -d "$HOME/.grok/completions/zsh" ]] && fpath=("$HOME/.grok/completions/zsh" $fpath)
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'
zstyle ':completion:*' special-dirs true
zcompdump="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump-${ZSH_VERSION}"
[[ -d ${zcompdump:h} ]] || command mkdir -p "${zcompdump:h}"
compinit -d "$zcompdump"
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
# Spaceship's async engine needs one spare PTY. macOS can temporarily exhaust
# them (for example after many terminal panes or agent sessions). Fall back to
# a clean synchronous prompt in that exceptional state instead of printing
# zpty/async-worker errors on every redraw.
if zmodload -i zsh/zpty 2>/dev/null; then
  zpty -b localenv_pty_probe /bin/true 2>/dev/null
  localenv_pty_status=$?
  zpty -d localenv_pty_probe 2>/dev/null || true
  (( localenv_pty_status == 0 )) || export SPACESHIP_PROMPT_ASYNC=false
else
  export SPACESHIP_PROMPT_ASYNC=false
fi
export SPACESHIP_CONFIG="$HOME/.config/spaceship.zsh"
if [[ -f "$ANTIDOTE_HOME/.zsh_plugins.zsh" ]]; then
  ZSH_AUTOSUGGEST_STRATEGY=(history)
  ZSH_AUTOSUGGEST_USE_ASYNC=1
  ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=40
  source "$ANTIDOTE_HOME/.zsh_plugins.zsh"
fi

if (( $+commands[eza] )); then
  alias ls='eza --group-directories-first --icons=auto'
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
alias gst='git stash' gsp='git stash push' gpop='git stash pop' grb='git rebase'
alias grba='git rebase --abort' grbc='git rebase --continue' gfix='git commit --fixup'
alias gundo='git reset --soft HEAD~1'
[[ -r "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
