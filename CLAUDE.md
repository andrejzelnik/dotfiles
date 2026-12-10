---
model: claude-opus-4-7
---

# Dotfiles

macOS (Apple Silicon) dotfiles symlinked to `$HOME` via `install.sh`.

## Structure

- `.zimrc` `.zshrc` `.gitconfig` `.gitignore_global` `.tmux.conf` `.ssh/config` → `~/` equivalents
- `.mise.toml` → `~/.config/mise/config.toml`, `starship.toml` → `~/.config/starship.toml`, `atuin/config.toml` → `~/.config/atuin/config.toml`
- `claude/CLAUDE.md` → `~/.claude/CLAUDE.md` (global Claude Code preferences)
- `claude/skills/<skill>/` → `~/.claude/skills/<skill>` (public skills); private skills from `~/.claude-skills-private/skills/` (cloned from `claude-skills-private` by `install.sh`) are linked the same way
- `vscode/` → VS Code User dir, `macos.sh` → system defaults, `Brewfile` → Homebrew packages

## Conventions

- `link.sh` (called by `install.sh` and `make link`) backs up to `~/.dotfiles-backup/` before linking
- `.gitconfig.local` and `.ssh/config.local` for untracked local overrides
- Pre-commit hook: `shellcheck` (via `make lint`) and `gitleaks` on staged changes

## Tasks

`make install` | `make update` | `make upgrade` | `make link` | `make macos` | `make lint` | `make test`
