#!/usr/bin/env zsh
set -euo pipefail

repo_dir=${0:A:h}
dotfiles_dir="$repo_dir/localfiles"
antidote_home="${XDG_DATA_HOME:-$HOME/.local/share}/antidote"

command -v brew >/dev/null || { print -u2 'Homebrew is required.'; exit 1; }
command -v git >/dev/null || { print -u2 'Git is required.'; exit 1; }
brew bundle --file="$repo_dir/Brewfile"

if [[ ! -d "$antidote_home/.git" ]]; then
  command mkdir -p "${antidote_home:h}"
  git clone --depth=1 https://github.com/mattmc3/antidote.git "$antidote_home"
fi
# Antidote's bootstrap inspects optional shell variables that may be unset.
set +u
source "$antidote_home/antidote.zsh"
set -u
antidote bundle < "$dotfiles_dir/zsh/.config/antidote/plugins.txt" > "$antidote_home/.zsh_plugins.zsh"

# Avoid overwriting unmanaged shell or terminal config. Previous stow symlinks
# are safe to reuse. mise is handled separately below because it often contains
# user-installed CLIs and should never be replaced automatically.
for target in "$HOME/.zshrc" "$HOME/.config/ghostty/config"; do
  # A file within a stowed directory is naturally a regular file; its parent
  # symlink is the ownership marker. Do not back it up or rename it.
  if [[ -e "$target" && ! -L "$target" && ! -L "${target:h}" ]]; then
    backup="${target}.localenv-backup-$(date +%Y%m%d%H%M%S)"
    mv "$target" "$backup"
    print "Backed up $target to $backup"
  fi
done

cd "$dotfiles_dir"
stow --restow --target "$HOME" zsh ghostty nvim

mise_config="$HOME/.config/mise/config.toml"
if [[ ! -e "$mise_config" || -L "$mise_config" ]]; then
  stow --restow --target "$HOME" mise
else
  print "Leaving existing mise config untouched: $mise_config"
  print "Merge desired tools from localfiles/mise/.config/mise/config.toml manually."
fi

if (( $+commands[mise] )); then
  mise install
  # Plugins and parsers are bootstrapped once here; opening an editor later does
  # not download or compile anything. Blink fetches its tagged Rust matcher.
  mise exec neovim -- nvim --headless '+lua require("blink.cmp").setup({ fuzzy = { implementation = "prefer_rust" } })' +qa
  mise exec neovim -- nvim --headless '+lua require("nvim-treesitter").install({ "go", "gomod", "gosum", "python", "bash", "lua", "json", "yaml", "toml" }):wait(300000)' +qa
else
  print -u2 'mise was not found on PATH; install it, then run: mise install'
fi
"$HOME/.local/bin/refresh-completions"
print 'Done. Open a new Ghostty window to use Oh My Posh.'
