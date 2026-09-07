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
install the declared runtimes and Codex CLI. Conflicting unmanaged Zsh or
Ghostty config is timestamped before replacement; an existing mise config is
preserved and must be merged deliberately.

Open a new Ghostty window after installation. `Ctrl-R` searches history,
`Ctrl-T` inserts fuzzy-selected files, `Alt-C` changes directory, and `z` / `zi`
use zoxide's directory ranking.

## Neovim IDE

Neovim is deliberately framework-free. Space is the leader key.

- `Space e`: toggle the file tree
- `Space f f`: find files; `Space f g`: search project text; `Space f b`:
  switch buffers
- `g d`: definition; `g r`: references in a floating picker (`Enter` jumps,
  `Esc` closes); `K`: documentation
- `Space b`: go back to the previous location after a definition or reference
  jump
- `Space r n`: rename; `Space c a`: code action; `Space d`: diagnostics
- `Space f`: format the current buffer
- `]c` / `[c`: next / previous Git hunk; `Space h p`: preview hunk
- Completion is automatic while typing and after `.`. `Tab` / `Shift-Tab`
  cycle suggestions; `Enter` accepts the highlighted one. `Ctrl-Space` opens
  it manually, `Ctrl-n` / `Ctrl-p` choose an item, `Ctrl-e` closes it, and
  `Ctrl-k` toggles call signatures.

Go uses gopls with Blink's Rust-backed completion interface, Python uses
BasedPyright plus Ruff, and shell scripts use bash-language-server, ShellCheck,
and shfmt. All language tools are managed by mise; Neovim's plugins are pinned
in its native lockfile.

## Update

```zsh
brew bundle --file=Brewfile
source "${XDG_DATA_HOME:-$HOME/.local/share}/antidote/antidote.zsh"
antidote update
antidote bundle < localfiles/zsh/.config/antidote/plugins.txt > "${XDG_DATA_HOME:-$HOME/.local/share}/antidote/.zsh_plugins.zsh"
mise upgrade
```
