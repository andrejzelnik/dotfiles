#!/usr/bin/env zsh
# Symlink dotfiles into $HOME — safe to re-run; backs up real files first

set -e

DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$(dirname "$0")" && pwd)}"
# Link through ~/.dotfiles when it is this checkout, so the links don't flip between
# ~/.dotfiles and the real path depending on how link.sh was started (make resolves it)
if [[ "$DOTFILES_DIR" != "$HOME/.dotfiles" && "$DOTFILES_DIR" -ef "$HOME/.dotfiles" ]]; then
  DOTFILES_DIR="$HOME/.dotfiles"
fi
BACKUP_DIR="$HOME/.dotfiles-backup"

# Back up existing file (if it's a real file, not already a symlink) then symlink
link_file() {
  local src="$1" dst="$2"
  if [[ -e "$dst" && ! -L "$dst" ]]; then
    mkdir -p "$BACKUP_DIR"
    mv "$dst" "$BACKUP_DIR/$(basename "$dst").$(date +%s)"
    print "Backed up $dst → $BACKUP_DIR/"
  fi
  ln -sfn "$src" "$dst"
}

link_file "$DOTFILES_DIR/.zimrc"            ~/.zimrc
link_file "$DOTFILES_DIR/.zshrc"            ~/.zshrc
link_file "$DOTFILES_DIR/.gitconfig"        ~/.gitconfig
link_file "$DOTFILES_DIR/.gitignore_global" ~/.gitignore_global
link_file "$DOTFILES_DIR/.tmux.conf"        ~/.tmux.conf

mkdir -p ~/.config
link_file "$DOTFILES_DIR/starship.toml" ~/.config/starship.toml

mkdir -p ~/.config/mise
link_file "$DOTFILES_DIR/.mise.toml" ~/.config/mise/config.toml

mkdir -p ~/.config/atuin
link_file "$DOTFILES_DIR/atuin/config.toml" ~/.config/atuin/config.toml

# SSH config — only link if no existing config
if [[ ! -f ~/.ssh/config ]]; then
  mkdir -p ~/.ssh && chmod 700 ~/.ssh
  ln -sf "$DOTFILES_DIR/.ssh/config" ~/.ssh/config
  chmod 600 ~/.ssh/config
fi

# Git identity (stored in ~/.gitconfig.local, not tracked)
[[ -f ~/.gitconfig.local ]] || touch ~/.gitconfig.local

# Linked even before VS Code is installed (install.sh links before brew bundle);
# VS Code picks up the existing settings.json on first launch
VSCODE_USER_DIR="$HOME/Library/Application Support/Code/User"
mkdir -p "$VSCODE_USER_DIR"
link_file "$DOTFILES_DIR/vscode/settings.json" "$VSCODE_USER_DIR/settings.json"

# Docker CLI plugins (compose, buildx) from Homebrew; a link instead of
# cliPluginsExtraDirs in ~/.docker/config.json, which `docker login` writes to
mkdir -p ~/.docker
link_file "${HOMEBREW_PREFIX:-/opt/homebrew}/lib/docker/cli-plugins" ~/.docker/cli-plugins

# Docker registry logins in the macOS Keychain (docker-credential-helper) instead of
# base64 in ~/.docker/config.json. The file stays untracked; only credsStore is added
# A broken file only skips this step (with a warning) so the remaining links still happen
python3 - ~/.docker/config.json <<'EOF'
import json, os, sys, tempfile
path = sys.argv[1]

def skip(reason):
    print(f"! {path}: {reason}; skipping the Docker Keychain setup", file=sys.stderr)
    sys.exit(0)

cfg = {}
if os.path.exists(path):
    try:
        with open(path) as f:
            cfg = json.load(f)
    except (OSError, ValueError) as e:
        skip(f"can't read it ({e})")
if not isinstance(cfg, dict):
    skip("not a JSON object")

store = cfg.get("credsStore")
if store is None:
    cfg["credsStore"] = "osxkeychain"
    # Write a temp file and rename it, so a failed write can't truncate existing logins
    mode = os.stat(path).st_mode & 0o777 if os.path.exists(path) else 0o600
    try:
        fd, tmp = tempfile.mkstemp(dir=os.path.dirname(path), prefix=".config.json.")
        with os.fdopen(fd, "w") as f:
            json.dump(cfg, f, indent="\t")
            f.write("\n")
        os.chmod(tmp, mode)
        os.replace(tmp, path)
    except OSError as e:
        skip(f"can't write it ({e})")
    print(f"Set credsStore=osxkeychain in {path}")
elif store != "osxkeychain":
    print(f"! {path}: credsStore is '{store}', leaving it", file=sys.stderr)

auths = cfg.get("auths")
if isinstance(auths, dict) and any(isinstance(v, dict) and "auth" in v for v in auths.values()):
    print(f"! {path} still holds plain-text logins; run docker logout/login to move them to the Keychain", file=sys.stderr)
EOF

# Claude Code global preferences
mkdir -p ~/.claude
link_file "$DOTFILES_DIR/claude/CLAUDE.md" ~/.claude/CLAUDE.md

# Claude Code skills — public from dotfiles, private from a separate repo (optional)
SKILLS_DIR="$HOME/.claude/skills"
PRIVATE_SKILLS_DIR="${PRIVATE_SKILLS_DIR:-$HOME/.claude-skills-private}"
mkdir -p "$SKILLS_DIR"

# Remove dangling links left behind by renamed or deleted skills (only ours)
prune_skill_links() {
  setopt local_options null_glob
  local link target
  for link in "$SKILLS_DIR"/*; do
    [[ -L "$link" && ! -e "$link" ]] || continue
    target="$(readlink "$link")"
    case "$target" in
      "$DOTFILES_DIR/claude/skills/"*|"$PRIVATE_SKILLS_DIR/skills/"*)
        rm "$link"
        print "Removed stale skill link $link"
        ;;
    esac
  done
}

link_skills() {
  setopt local_options null_glob
  local skill src dst
  for skill in "$1"/*/; do
    src="${skill%/}"
    dst="$SKILLS_DIR/$(basename "$src")"
    if [[ -L "$dst" && -e "$dst" && "$(readlink "$dst")" != "$src" ]]; then
      print -P "%F{yellow}!%f Skill $(basename "$src"): replacing link to $(readlink "$dst")"
    fi
    link_file "$src" "$dst"
  done
}

prune_skill_links
link_skills "$DOTFILES_DIR/claude/skills"
if [[ -d "$PRIVATE_SKILLS_DIR/skills" ]]; then
  link_skills "$PRIVATE_SKILLS_DIR/skills"
fi
