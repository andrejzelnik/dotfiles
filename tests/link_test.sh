#!/usr/bin/env zsh
# Smoke test for link.sh: runs it twice against a temporary HOME and checks the links.
# Only touches the temporary HOME, so it is safe to run locally and in CI.

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TEST_HOME="$(mktemp -d)"
trap 'rm -rf "${TEST_HOME:?}"' EXIT

fail() { print -P "%F{red}✗%f $1" >&2; exit 1; }

# Expect $TEST_HOME/<dst> to be a symlink to $DOTFILES_DIR/<src>
check_link() {
  local src="$DOTFILES_DIR/$1" dst="$TEST_HOME/$2"
  [[ -L "$dst" ]] || fail "$2 is not a symlink"
  [[ "$(readlink "$dst")" == "$src" ]] || fail "$2 -> $(readlink "$dst"), expected $src"
}

check_all_links() {
  local skill
  check_link .zimrc            .zimrc
  check_link .zshrc            .zshrc
  check_link .gitconfig        .gitconfig
  check_link .gitignore_global .gitignore_global
  check_link .tmux.conf        .tmux.conf
  check_link starship.toml     .config/starship.toml
  check_link .mise.toml        .config/mise/config.toml
  check_link atuin/config.toml .config/atuin/config.toml
  check_link .ssh/config       .ssh/config
  check_link vscode/settings.json "Library/Application Support/Code/User/settings.json"
  check_link claude/CLAUDE.md  .claude/CLAUDE.md
  for skill in "$DOTFILES_DIR"/claude/skills/*/; do
    skill="$(basename "$skill")"
    check_link "claude/skills/$skill" ".claude/skills/$skill"
  done
  [[ "$(readlink "$TEST_HOME/.docker/cli-plugins")" == "${HOMEBREW_PREFIX:-/opt/homebrew}/lib/docker/cli-plugins" ]] \
    || fail ".docker/cli-plugins does not link to Homebrew's Docker plugins"
  [[ -f "$TEST_HOME/.gitconfig.local" ]] || fail ".gitconfig.local was not created"
  python3 -c 'import json, sys; c = json.load(open(sys.argv[1])); sys.exit(c != {"auths": {}, "currentContext": "colima", "credsStore": "osxkeychain"})' \
    "$TEST_HOME/.docker/config.json" || fail ".docker/config.json: credsStore not added or other keys lost"
}

# Exactly one backup (the pre-existing .zshrc) with its original content
check_backup() {
  setopt local_options null_glob glob_dots
  local backups=("$TEST_HOME"/.dotfiles-backup/*)
  (( ${#backups[@]} == 1 )) || fail "expected 1 backup, found ${#backups[@]}: ${backups[*]}"
  [[ "$(<"${backups[1]}")" == "original" ]] || fail "backup content changed: ${backups[1]}"
}

run_link() {
  HOME="$TEST_HOME" zsh "$DOTFILES_DIR/link.sh" >/dev/null \
    || fail "link.sh failed (run $1)"
}

# A real file in place must be backed up, not overwritten
print "original" > "$TEST_HOME/.zshrc"
# An existing Docker config keeps its keys; only credsStore is added
mkdir -p "$TEST_HOME/.docker"
print '{"auths": {}, "currentContext": "colima"}' > "$TEST_HOME/.docker/config.json"

run_link 1
check_all_links
check_backup

# Re-running must change nothing and create no new backups
run_link 2
check_all_links
check_backup

# With ~/.dotfiles pointing at the checkout, links go through ~/.dotfiles whether
# link.sh is run via the real path (like make) or via ~/.dotfiles (like install.sh)
ALIAS_HOME="$TEST_HOME/alias-home"
mkdir -p "$ALIAS_HOME"
ln -s "$DOTFILES_DIR" "$ALIAS_HOME/.dotfiles"
check_alias_links() {
  local skill
  [[ "$(readlink "$ALIAS_HOME/.zshrc")" == "$ALIAS_HOME/.dotfiles/.zshrc" ]] \
    || fail "alias run $1: .zshrc -> $(readlink "$ALIAS_HOME/.zshrc"), expected via ~/.dotfiles"
  for skill in "$DOTFILES_DIR"/claude/skills/*/; do
    skill="$(basename "$skill")"
    [[ "$(readlink "$ALIAS_HOME/.claude/skills/$skill")" == "$ALIAS_HOME/.dotfiles/claude/skills/$skill" ]] \
      || fail "alias run $1: skill $skill not linked via ~/.dotfiles"
  done
}
HOME="$ALIAS_HOME" zsh "$DOTFILES_DIR/link.sh" >/dev/null || fail "link.sh failed (alias run 1)"
check_alias_links 1
output="$(HOME="$ALIAS_HOME" zsh "$ALIAS_HOME/.dotfiles/link.sh" 2>&1)" || fail "link.sh failed (alias run 2)"
check_alias_links 2
[[ "$output" != *replacing* ]] || fail "alias run 2 replaced links: $output"

# A malformed ~/.docker/config.json is left untouched, warned about, and doesn't stop
# the links that come after the Docker step
BROKEN_HOME="$TEST_HOME/broken-docker-home"
mkdir -p "$BROKEN_HOME/.docker"
print '{"auths": {,}' > "$BROKEN_HOME/.docker/config.json"
output="$(HOME="$BROKEN_HOME" zsh "$DOTFILES_DIR/link.sh" 2>&1)" \
  || fail "link.sh failed with a malformed Docker config: $output"
[[ "$output" == *"skipping the Docker Keychain setup"* ]] || fail "no warning for the malformed Docker config"
[[ "$(<"$BROKEN_HOME/.docker/config.json")" == '{"auths": {,}' ]] || fail "malformed Docker config was modified"
[[ -L "$BROKEN_HOME/.claude/CLAUDE.md" ]] || fail "links after the Docker step were skipped"

print -P "%F{green}✓%f link.sh: fresh, repeated, ~/.dotfiles and broken Docker config runs OK"
