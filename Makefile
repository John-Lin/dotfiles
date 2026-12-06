# Default target
all: sync

# Recipes use bash-only features (process substitution, [[ ]], read -n).
SHELL := /bin/bash

REPO_ROOT := $(abspath $(CURDIR))

define remove_managed_path
target="$(1)"; source="$(2)"; quiet_non_symlink="$(3)"; \
if [ -L "$$target" ]; then \
	current="$$(readlink "$$target")"; \
	resolved_target="$$(realpath "$$target" 2>/dev/null || true)"; \
	resolved_source="$$(realpath "$$source" 2>/dev/null || true)"; \
	if [ -n "$$resolved_source" ] && [ "$$resolved_target" = "$$resolved_source" ]; then \
		rm -f "$$target"; \
	else \
		echo "⚠️  Skipping unmanaged symlink $$target -> $$current"; \
	fi; \
elif [ -e "$$target" ] && [ "$$quiet_non_symlink" != "quiet" ]; then \
	echo "⚠️  Skipping unmanaged path $$target"; \
fi
endef

# Shared prerequisite
require-stow:
	@command -v stow >/dev/null 2>&1 || { echo "❌ stow is not installed. Please install it first."; exit 1; }

# Install all dotfiles (removed automatic installation)
sync:
	@echo "⚠️  Please specify which configuration to install:"
	@echo "  make sync-neovim        - Install Neovim configuration"
	@echo "  make sync-zsh           - Install Zsh configuration"
	@echo "  make sync-tmux          - Install tmux configuration"
	@echo "  make sync-aerospace     - Install Aerospace configuration"

# Install Neovim configuration
sync-neovim: require-stow
	@echo "📝 Installing Neovim configuration..."
	stow -t ~ nvim
	@echo "✅ Neovim configuration installed"

# Install Zsh configuration
sync-zsh: require-stow
	@echo "🐚 Installing Zsh configuration..."
	stow -t ~ zsh
	@echo "✅ Zsh configuration installed"

# Install tmux configuration
sync-tmux: require-stow
	@if [ -e ~/.tmux.conf ] || [ -L ~/.tmux.conf ]; then \
		echo "❌ ~/.tmux.conf takes precedence over ~/.config/tmux/tmux.conf"; \
		echo "   Move or remove it before installing this configuration"; \
		exit 1; \
	fi
	@echo "🧩 Installing tmux configuration..."
	stow -t ~ tmux
	@echo "✅ tmux configuration installed"

# Install Aerospace configuration (includes Borders)
sync-aerospace: require-stow
	@echo "🚀 Installing Aerospace configuration..."
	stow -t ~ aerospace
	@echo "✅ Aerospace configuration installed"
	@echo "🔳 Installing Borders configuration..."
	stow -t ~ borders
	@echo "✅ Borders configuration installed"

# Remove all symlinks and configuration directories (with confirmation)
clean:
	@echo "⚠️  WARNING: This will remove configurations managed by this Makefile!"
	@echo "  - ~/.config/nvim/"
	@echo "  - ~/.config/aerospace/aerospace.toml"
	@echo "  - ~/.config/borders/bordersrc"
	@echo "  - ~/.config/tmux/"
	@echo "  - ~/.zshrc, ~/.p10k.zsh"
	@echo ""
	@read -p "Are you sure? [y/N] " -n 1 -r; \
	echo ""; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		$(MAKE) clean-force; \
	else \
		echo "❌ Clean cancelled"; \
	fi

# Force clean without confirmation (used by clean target)
clean-force:
	@echo "🧹 Removing configurations managed by this Makefile..."
	@$(MAKE) clean-neovim
	@$(MAKE) clean-tmux
	@$(MAKE) clean-zsh
	@$(MAKE) clean-aerospace
	@echo "✅ All configurations removed"

# Individual clean targets
clean-tmux:
	@echo "🧹 Removing tmux configuration..."
	@command -v stow >/dev/null 2>&1 && stow -D -t ~ tmux || { $(call remove_managed_path,$${HOME}/.config,$(REPO_ROOT)/tmux/.config,quiet); $(call remove_managed_path,$${HOME}/.config/tmux,$(REPO_ROOT)/tmux/.config/tmux); $(call remove_managed_path,$${HOME}/.config/tmux/tmux.conf,$(REPO_ROOT)/tmux/.config/tmux/tmux.conf); }
	@echo "✅ tmux configuration removed"

clean-neovim:
	@echo "🧹 Removing Neovim configuration..."
	@command -v stow >/dev/null 2>&1 && stow -D -t ~ nvim || { $(call remove_managed_path,$${HOME}/.config/nvim,$(REPO_ROOT)/nvim/.config/nvim); }
	@echo "✅ Neovim configuration removed"

clean-zsh:
	@echo "🧹 Removing Zsh configuration..."
	@command -v stow >/dev/null 2>&1 && stow -D -t ~ zsh || { $(call remove_managed_path,$${HOME}/.zshrc,$(REPO_ROOT)/zsh/.zshrc); $(call remove_managed_path,$${HOME}/.p10k.zsh,$(REPO_ROOT)/zsh/.p10k.zsh); }
	@echo "✅ Zsh configuration removed"

clean-aerospace:
	@echo "🧹 Removing Aerospace configuration..."
	@command -v stow >/dev/null 2>&1 && { stow -D -t ~ aerospace; stow -D -t ~ borders; } || { $(call remove_managed_path,$${HOME}/.config/aerospace/aerospace.toml,$(REPO_ROOT)/aerospace/.config/aerospace/aerospace.toml); $(call remove_managed_path,$${HOME}/.config/borders/bordersrc,$(REPO_ROOT)/borders/.config/borders/bordersrc); }
	@echo "✅ Aerospace configuration removed"
	@echo "✅ Borders configuration removed"

# Test commands
test: check-syntax lint test-safety test-sync-smoke test-tmux-config
	@echo "✅ All checks passed!"

test-safety:
	@bash "./test_makefile_safety.sh"

test-sync-smoke:
	@bash "./test_sync_smoke.sh"

test-tmux-config:
	@bash "./test_tmux_config.sh"

# Check syntax of configuration files
check-syntax:
	@echo "🔍 Checking syntax..."
	@echo "Checking Lua files..."
	@for file in $$(find . -name "*.lua" -type f -not -path "./.git/*"); do \
		echo "  Checking $$file"; \
		luac -p "$$file" || { echo "❌ Syntax error in $$file"; exit 1; }; \
	done
	@echo "Checking JSON files..."
	@for file in nvim/.config/nvim/lazy-lock.json; do \
		if [ -f "$$file" ]; then \
			echo "  Checking $$file"; \
			python3 -m json.tool "$$file" >/dev/null || { echo "❌ Invalid JSON in $$file"; exit 1; }; \
		fi; \
	done
	@echo "✅ Syntax check passed"

# Lint configuration files
lint:
	@echo "🔍 Running linter..."
	@if command -v luacheck >/dev/null 2>&1; then \
		luacheck nvim/.config/nvim/lua/ nvim/.config/nvim/init.lua; \
	else \
		echo "⚠️  luacheck not found, skipping Lua linting"; \
	fi
	@echo "✅ Linting completed"

.PHONY: all require-stow clean clean-force clean-neovim clean-zsh clean-tmux clean-aerospace sync sync-neovim sync-zsh sync-tmux sync-aerospace test test-safety test-sync-smoke test-tmux-config check-syntax lint
