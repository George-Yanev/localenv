# localenv

Fast macOS Zsh environment: Oh My Posh streaming with native Git status, native
fzf history search, zoxide, autosuggestions, mise-managed developer tools, and
Ghostty shell integration.

## Install

```zsh
./setup.sh
```

The installer uses Homebrew only for native terminal utilities, installs the
Zsh autosuggestions plugin with Antidote, stows the config into `$HOME`, then uses mise to
install the declared runtimes and Codex CLI. Conflicting unmanaged Zsh, mise,
or Ghostty config is timestamped before replacement.

Open a new Ghostty window after installation. `Ctrl-R` searches history,
`Ctrl-T` inserts fuzzy-selected files, `Alt-C` changes directory, and `z` / `zi`
use zoxide's directory ranking.

## Update

```zsh
brew bundle --file=Brewfile
source "${XDG_DATA_HOME:-$HOME/.local/share}/antidote/antidote.zsh"
antidote update
antidote bundle < localfiles/zsh/.config/antidote/plugins.txt > "${XDG_DATA_HOME:-$HOME/.local/share}/antidote/.zsh_plugins.zsh"
mise upgrade
```
