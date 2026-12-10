DOTFILES_DIR := $(CURDIR)
SCRIPTS      := install.sh link.sh macos.sh tests/link_test.sh
# zimfw.zsh builds all its paths from ZIM_HOME
export ZIM_HOME ?= $(HOME)/.zim
ZIMFW        := zsh $(ZIM_HOME)/zimfw.zsh

.PHONY: install update upgrade link macos lint test help

install: ## Full setup from scratch
	@zsh $(DOTFILES_DIR)/install.sh

update: ## Pull dotfiles and private Claude skills, re-link (fast, no package changes)
	@git -C $(DOTFILES_DIR) pull
	@[ ! -d $(HOME)/.claude-skills-private ] || git -C $(HOME)/.claude-skills-private pull \
		|| echo "warning: private skills pull failed; continuing" >&2
	@zsh $(DOTFILES_DIR)/link.sh
	@echo "Updated."

# brew update runs explicitly: .zshrc sets HOMEBREW_NO_AUTO_UPDATE, so brew bundle
# would otherwise upgrade against a stale formula index. brew upgrade then catches
# dependencies (e.g. libgcrypt for gnupg) that brew bundle only upgrades with their parent
upgrade: update ## update, then install/upgrade brew packages, mise tools and Zim modules
	@brew update
	@HOMEBREW_ACCEPT_EULA=Y brew bundle --file=$(DOTFILES_DIR)/Brewfile
	@HOMEBREW_ACCEPT_EULA=Y brew upgrade
	@mise install && mise upgrade
	@$(ZIMFW) install && $(ZIMFW) update && $(ZIMFW) upgrade \
		|| echo "warning: zim update failed; run 'zimfw install && zimfw update && zimfw upgrade' manually" >&2
	@echo "Upgraded."

link: ## Re-link dotfiles only
	@zsh $(DOTFILES_DIR)/link.sh
	@echo "Dotfiles linked."

macos: ## Apply macOS system defaults
	@zsh $(DOTFILES_DIR)/macos.sh

lint: ## Run shellcheck and zsh syntax checks on all shell scripts
	@shellcheck -s bash -e SC1090,SC1091 $(SCRIPTS)
	@for f in $(SCRIPTS) .zshrc .zimrc; do zsh -n $$f || exit 1; done
	@echo "All scripts pass shellcheck and zsh -n."

test: ## Smoke-test link.sh against a temporary HOME
	@zsh $(DOTFILES_DIR)/tests/link_test.sh

help: ## Show available targets
	@grep -E '^[a-zA-Z_-]+:.*##' $(MAKEFILE_LIST) | awk -F ':.*## ' '{printf "  %-12s %s\n", $$1, $$2}'
