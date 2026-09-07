# Preferences and setup record

## User preferences

- macOS on Apple Silicon, Ghostty, and Zsh.
- Responsiveness is non-negotiable, including huge dirty Git repositories. Do
  not introduce synchronous prompt Git work or broad scans.
- Prefer a restrained, low-saturation prompt. Reserve strong color for useful
  state such as Git changes, failures, or battery state.
- Prefer Oh My Posh streaming with native Git; it replaced Spaceship because
  Spaceship's Zsh PTY async worker was unreliable on this Mac.
- Use Homebrew only for native base utilities. Use mise for runtimes,
  developer CLIs, Codex, Go, and other code-related tools.
- Do not add Atuin unless asked.
- This repository is the source of truth and deploys through GNU Stow.
- Never overwrite an existing unmanaged configuration, especially mise. Merge
  desired settings deliberately and preserve user-installed tools.
- Commit the known-good setup before making a prompt experiment, so it is easy
  to return to the last accepted configuration.
- Commit and push accepted changes to the tracked branch automatically so the
  remote is a current recovery point. Routine Git staging, commits, and pushes
  for this repository are pre-authorized. Do not ask before them; ask only
  before destructive Git operations or when the target or scope is ambiguous.

## What was configured

- `localfiles/zsh`: shared history, cached completion, fzf bindings, zoxide,
  async history-only autosuggestions, aliases, and Oh My Posh.
- Oh My Posh: repo-managed, streaming `jandedobbeleer` variant with native Git
  status, language sections (including Rust), and a right-side battery display.
  Do not reference `$POSH_THEMES_PATH`: Homebrew does not export it to shells.
- Vendor CLI completions are generated on demand by `refresh-completions` into
  `$XDG_DATA_HOME/zsh/completions`, which is added to `fpath` before `compinit`.
  Do not source `command completion zsh` dynamically during shell startup.
- Antidote compiles only autosuggestions to a static source file;
  no plugin resolution or network work occurs at shell startup.
- `localfiles/mise`: the preserved Codex alias, Neovim, Node latest, Go,
  Python, and Rust.
- `localfiles/ghostty`: Nerd Font, shell integration, SSH/sudo terminfo support,
  cursor/mouse behavior, and macOS window preferences.
- `localfiles/nvim`: minimal Neovim foundation. Both `<leader>` and local leader
  are Space; keep this declaration before all future mappings. It uses native
  LSP with Blink's Rust-backed completion UI and `vim.pack`, while mise owns
  Go/Python/shell language tools. Blink owns completion triggers (including Go
  members after `.`); Tab/Shift-Tab cycle suggestions and Enter accepts the
  highlighted choice. Do not also enable Neovim's native completion menu. Never
  add Mason or a framework distribution; avoid full-repository scans. `gr`
  uses fzf-lua's floating references picker so Escape dismisses results.
  `<leader>b` goes back through the jump list; prefer it to Ctrl-o in docs.
- `setup.sh`: installs dependencies, backs up conflicts, stows files, and runs
  mise installation. `Brewfile` supplies mise itself as the bootstrap tool;
  all runtimes and developer CLIs remain mise-managed. It also bootstraps the
  pinned Neovim plugins and selected Tree-sitter parsers once.
