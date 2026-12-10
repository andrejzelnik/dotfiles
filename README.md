# dotfiles

Customized dotfiles and base tools for macOS (Apple Silicon).

## Quick start

```sh
curl -fsSL https://raw.githubusercontent.com/andrejzelnik/dotfiles/main/install.sh | zsh
```

Re-running it is safe: existing files are backed up to `~/.dotfiles-backup/` before being replaced by symlinks.

### What `install.sh` does

1. Installs Xcode Command Line Tools and Homebrew (if missing)
2. Installs Zim (zsh framework, if missing)
3. Clones this repo to `~/.dotfiles` (or pulls it) and, if your SSH key has access, the private Claude skills repo to `~/.claude-skills-private`
4. Links the dotfiles into place with `link.sh` – see `CLAUDE.md` for the full map
5. Installs everything in the `Brewfile` and the repo's pre-commit hook
6. Installs Zim modules and the VS Code extensions from `vscode/extensions.txt`
7. Clones TPM, asks for your git name and email if unset (stored in the untracked `~/.gitconfig.local`), sets zsh as the login shell
8. Optionally applies macOS defaults (`macos.sh`)

To link the dotfiles without installing anything, run `make -C ~/.dotfiles link`.

### After install

- tmux plugins: start tmux and press `prefix` + `I` (prefix is `Ctrl-a`)
- Private Claude skills: if the clone was skipped (no SSH key yet), clone `git@github.com:andrejzelnik/claude-skills-private.git` to `~/.claude-skills-private` and run `make -C ~/.dotfiles link`
- Docker: first start the engine with `colima start --ssh-config=false` – otherwise colima adds a machine-specific `Include` to `~/.ssh/config`, which is linked to this repo. colima saves the setting, so later `colima start` (or `brew services start colima` to run it at login) needs no flag
- Machine-specific settings go in `~/.gitconfig.local` and `~/.ssh/config.local` (not tracked)

## Makefile targets

| Target | Description |
|--------|-------------|
| `make install` | Full setup from scratch |
| `make update` | Pull latest dotfiles and private Claude skills + re-link (no package changes) |
| `make upgrade` | `update`, then install/upgrade brew packages, mise tools and Zim modules |
| `make link` | Re-link dotfiles only (runs `link.sh`) |
| `make macos` | Apply macOS system defaults |
| `make lint` | Run shellcheck and zsh syntax checks on all shell scripts |
| `make test` | Smoke-test `link.sh` against a temporary HOME |

## Updating

```sh
make -C ~/.dotfiles update      # dotfiles and private skills, re-link
make -C ~/.dotfiles upgrade     # also brew packages, mise tools, Zim modules
```

Symlinks mean edits take effect immediately; run `make -C ~/.dotfiles link` only when files are added or moved.

---

## Client CA certificates (TLS inspection)

`.zshrc` sets `SSL_CERT_FILE` to Homebrew's CA bundle. That bundle includes CAs trusted for SSL in the **System** keychain, but only as of its last rebuild – not the login keychain, and not CAs added later. On a network that inspects TLS:

```sh
# 1. Trust the client's CA system-wide for SSL (asks for your password)
sudo security add-trusted-cert -d -r trustRoot -p ssl -k /Library/Keychains/System.keychain client-ca.pem

# 2. Rebuild Homebrew's bundle (curl, git, OpenSSL and other SSL_CERT_FILE users)
brew postinstall ca-certificates
```

Tools with their own bundles ignore `SSL_CERT_FILE`; point them at it per project in `.envrc` (ignored globally):

```sh
export REQUESTS_CA_BUNDLE="$SSL_CERT_FILE"   # az, pip, Python requests
export AWS_CA_BUNDLE="$SSL_CERT_FILE"        # AWS CLI
export NODE_EXTRA_CA_CERTS=/path/to/client-ca.pem
```

When the engagement ends, remove the CA (`sudo security delete-certificate -c "<CA common name>" /Library/Keychains/System.keychain`) and run `brew postinstall ca-certificates` again.

## What's installed

| Category | Tools |
|---|---|
| Shell | zsh, Zim, Starship prompt |
| Terminal | tmux, bash-completion, fzf, fd, ripgrep, zoxide, bat, lazygit |
| Containers | colima, docker CLI, docker compose, docker buildx, docker-credential-helper (Keychain), lazydocker |
| Cloud | azure-cli, awscli, kubectl, helm, k9s, kubectx, sops |
| IaC | terraform, vault, terragrunt, tflint (via mise), infracost |
| Data | jq, yq, duckdb, libpq (psql), mssql-tools18 |
| Development | gh, pre-commit, git-delta, mise, uv, direnv, typst, shellcheck, starship |
| Languages (mise) | python, node, go — versions pinned in `.mise.toml` |
| Security | gnupg, trivy, checkov, gitleaks |
| Fonts | JetBrains Mono, JetBrainsMono Nerd Font (for starship prompt icons) |
| Apps | VS Code, Claude Code, Fliqlo (flip clock menu bar app) |
