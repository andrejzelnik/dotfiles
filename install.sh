#!/usr/bin/env zsh
# From-scratch macOS setup script

set -e

DOTFILES_REPO="https://github.com/andrejzelnik/dotfiles.git"
DOTFILES_DIR="$HOME/.dotfiles"

info()    { print -P "%F{blue}==>%f %B$1%b"; }
success() { print -P "%F{green}✓%f $1"; }
error()   { print -P "%F{red}✗%f $1" >&2; exit 1; }

# ── 1. Xcode Command Line Tools ───────────────────────────────────────────────
info "Checking Xcode Command Line Tools..."
if ! xcode-select -p &>/dev/null; then
  xcode-select --install
  print "Please complete the Xcode CLT installation, then re-run this script."
  exit 0
fi
success "Xcode CLT installed"

# ── 2. Homebrew ───────────────────────────────────────────────────────────────
info "Checking Homebrew..."
if ! command -v brew &>/dev/null; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  if ! grep -q 'brew shellenv' ~/.zprofile 2>/dev/null; then
    echo >> ~/.zprofile
    # shellcheck disable=SC2016
    echo 'eval "$(/opt/homebrew/bin/brew shellenv zsh)"' >> ~/.zprofile
  fi
fi
eval "$(/opt/homebrew/bin/brew shellenv zsh)"
success "Homebrew ready"

# ── 3. Zim ────────────────────────────────────────────────────────────────────
info "Checking Zim..."
if [[ ! -d ${ZIM_HOME:-~/.zim} ]]; then
  curl -fsSL https://raw.githubusercontent.com/zimfw/install/master/install.zsh | zsh
fi
success "Zim ready"

# ── 4. Dotfiles ───────────────────────────────────────────────────────────────
info "Syncing dotfiles repo..."
if [[ ! -d "$DOTFILES_DIR" ]]; then
  git clone "$DOTFILES_REPO" "$DOTFILES_DIR"
else
  git -C "$DOTFILES_DIR" pull
fi

info "Syncing private Claude skills..."
PRIVATE_SKILLS_REPO="git@github.com:andrejzelnik/claude-skills-private.git"
PRIVATE_SKILLS_DIR="$HOME/.claude-skills-private"
if [[ -d "$PRIVATE_SKILLS_DIR" ]]; then
  git -C "$PRIVATE_SKILLS_DIR" pull \
    || print -P "%F{yellow}!%f Private skills: pull failed, skipping"
elif git clone "$PRIVATE_SKILLS_REPO" "$PRIVATE_SKILLS_DIR"; then
  success "Private skills cloned"
else
  print -P "%F{yellow}!%f Private skills: clone failed (see error above; no SSH key yet?), skipping — rerun 'make link' after cloning"
fi

info "Linking dotfiles..."
zsh "$DOTFILES_DIR/link.sh"
success "Dotfiles linked"

# ── 5. Tools via Brewfile ─────────────────────────────────────────────────────
info "Installing tools via Brewfile..."
HOMEBREW_ACCEPT_EULA=Y brew bundle --file="$DOTFILES_DIR/Brewfile"
success "Tools installed"

info "Installing the repo's pre-commit hook..."
if ! command -v pre-commit &>/dev/null; then
  print -P "%F{yellow}!%f pre-commit not found, skipping — run 'pre-commit install' in $DOTFILES_DIR later"
elif (cd "$DOTFILES_DIR" && pre-commit install); then
  success "pre-commit hook installed"
else
  print -P "%F{yellow}!%f pre-commit hook install failed — run 'pre-commit install' in $DOTFILES_DIR"
fi

# ── 6. Zim modules ────────────────────────────────────────────────────────────
info "Installing Zim modules..."
export ZIM_HOME="${ZIM_HOME:-$HOME/.zim}"
zsh "$ZIM_HOME/zimfw.zsh" install
success "Zim modules installed"

# ── 7. VS Code ────────────────────────────────────────────────────────────────
info "Configuring VS Code..."
if command -v code &>/dev/null; then
  grep -v '^#' "$DOTFILES_DIR/vscode/extensions.txt" | grep -v '^$' | while read -r ext; do
    code --install-extension "$ext" --force >/dev/null 2>&1 \
      || print -P "%F{yellow}!%f Failed to install VS Code extension: $ext"
  done
  success "VS Code configured"
else
  success "VS Code not found, skipping (install and rerun to configure)"
fi

# ── 8. Post-install ───────────────────────────────────────────────────────────
info "Running post-install steps..."

# TPM (tmux plugin manager)
if [[ ! -d ~/.tmux/plugins/tpm ]]; then
  git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
fi

# Git identity (stored in ~/.gitconfig.local, not tracked by dotfiles)
if [[ -z $(git config user.name 2>/dev/null) ]]; then
  print -n "Git name:  "; read -r git_name < /dev/tty
  print -n "Git email: "; read -r git_email < /dev/tty
  git config -f ~/.gitconfig.local user.name "$git_name"
  git config -f ~/.gitconfig.local user.email "$git_email"
fi

# Set zsh as default shell
if [[ "$SHELL" != "/bin/zsh" ]]; then
  chsh -s /bin/zsh
fi

success "Done! Restart your terminal."

# ── 9. macOS defaults (optional) ──────────────────────────────────────────────
print ""
print -n "Apply macOS system defaults? (Dock, Finder, keyboard) [y/N] "
read -r reply < /dev/tty
if [[ "$reply" =~ ^[Yy]$ ]]; then
  zsh "$DOTFILES_DIR/macos.sh"
  success "macOS defaults applied"
else
  print "Skipped. Run 'make macos' later to apply."
fi

print ""
print "To update: make -C ~/.dotfiles update  (dotfiles only) or upgrade  (also packages)"
