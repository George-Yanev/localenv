# Preferences and setup record

## User preferences

- macOS on Apple Silicon, Ghostty, and Zsh.
- Responsiveness is non-negotiable, including huge dirty Git repositories. Do
  not introduce synchronous prompt Git work or broad scans.
- Use Spaceship v4, not Powerlevel10k, Starship, or Oh-My-Zsh.
- Use Homebrew only for native base utilities. Use mise for runtimes,
  developer CLIs, Codex, Go, and other code-related tools.
- Do not add Atuin unless asked.
- This repository is the source of truth and deploys through GNU Stow.

## What was configured

- `localfiles/zsh`: shared history, cached completion, fzf bindings, zoxide,
  async history-only autosuggestions, aliases, and Spaceship.
- Spaceship v4: async Git and battery, concise two-line output, and relevant
  Node/Python/Go/Rust sections.
- Antidote compiles only Spaceship and autosuggestions to a static source file;
  no plugin resolution or network work occurs at shell startup.
- `localfiles/mise`: Node LTS, Go, Python, Rust, and the Codex CLI.
- `localfiles/ghostty`: Nerd Font, shell integration, SSH/sudo terminfo support,
  cursor/mouse behavior, and macOS window preferences.
- `setup.sh`: installs dependencies, backs up conflicts, stows files, and runs
  mise installation.
