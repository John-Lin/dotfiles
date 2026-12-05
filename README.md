# Dotfiles

Personal dotfiles for macOS and Linux. Tig is managed with [chezmoi](https://www.chezmoi.io/); the other install targets use `make` and GNU Stow.

## Quick Start

```bash
# Clone the repository
git clone https://github.com/John-Lin/dotfiles ~/dotfiles
cd ~/dotfiles

# Show available install targets
make sync

# Common installs
make sync-zsh
make sync-neovim
make sync-ghostty
make sync-tmux
```

Most sync targets fail fast if the destination already contains unmanaged files or symlinks.
Use the corresponding `*-force` target only when you explicitly want to replace local contents.

## Common Commands

```bash
make sync-neovim        # Neovim configuration
make sync-zsh           # Zsh shell configuration
make sync-ghostty       # Ghostty terminal (macOS)
make sync-ghostty-linux # Ghostty terminal (Linux)
make sync-tmux          # tmux configuration
make sync-aerospace     # Aerospace window manager + Borders (macOS)

make sync-ghostty-linux-force

make test
make clean
```

- `make test` runs syntax checks, linting, safety regression tests, sync smoke tests, and isolated tmux runtime checks.
- `make clean` removes configurations managed by the Makefile. It leaves the chezmoi-managed `~/.tigrc` alone.

## Tig Setup

On a new machine with chezmoi and Tig installed:

```bash
chezmoi init https://github.com/John-Lin/dotfiles.git
chezmoi diff
chezmoi apply
```

`.chezmoiroot` limits deployment to `home/`. The only managed target is `~/.tigrc`, installed as a regular file from `home/dot_tigrc`.

If you previously installed Tig with `make sync-tig`, initialize chezmoi without applying and review `chezmoi diff ~/.tigrc` first. If `~/.tigrc` points to this repo's old `tig/.tigrc`, run `make clean-tig` in the old checkout **before updating it**, then run `chezmoi apply ~/.tigrc`. If you already updated the old checkout, the symlink may be dangling; verify where it points before removing it. If `~/.tigrc` is a local file instead, review and preserve any local edits before applying.

Run `chezmoi update` to pull and apply changes. To preview first, run `chezmoi update --apply=false`, then `chezmoi diff` and `chezmoi apply`. To change Tig settings, run `chezmoi edit ~/.tigrc`, then commit and push the source change.

## tmux Setup

Install the tmux config with:

```bash
make sync-tmux
```

The configuration uses native tmux and Ghostty features and has no plugin-manager dependency. Ghostty remains the outer terminal and sets `TERM=xterm-ghostty`, while applications inside tmux use `TERM=tmux-256color`, following the [Ghostty terminfo documentation](https://ghostty.org/docs/help/terminfo) and [tmux FAQ](https://github.com/tmux/tmux/wiki/FAQ). Ghostty's terminfo already advertises its capabilities to tmux, so no terminal override is needed.

tmux 3.5 or newer is required for CSI-u extended-key reporting, which is enabled for both regular and Pi subagent servers. Ghostty uses its native keyboard protocol instead of mapping modified Enter keys to raw linefeeds. See [Run Pi in tmux](https://pi.dev/docs/latest/tmux).

After installing the configuration, reload Ghostty and start a new tmux server to apply the keyboard settings. Save your work before closing existing sessions.

## Neovim Plugin Sync

The lazy.nvim lockfile workflow runs every Monday at 00:17 UTC and can also be run manually from GitHub Actions. When its PR is merged, pull the repo and then sync your local plugin installs to the updated lockfile:

```bash
git pull
nvim --headless "+Lazy! restore" +qa
```

Inside Neovim you can do the same thing with `:Lazy` and then press `R`.
Use restore here, not update: `restore` matches your local plugins to `lazy-lock.json`, while `update` moves plugins forward and rewrites the lockfile.

## GitHub Actions Dependencies

GitHub's [gh-actions-lock](https://github.com/github/gh-actions-lock) extension pins workflow actions to exact commits in `.github/workflows/actions.lock`. The `verify-lockfile` workflow checks it on every pull request and on pushes to `master` or `main`.

After adding a workflow or changing a `uses:` reference, regenerate and verify the lockfile from the repository root with an authenticated GitHub CLI:

```bash
gh extension install github/gh-actions-lock # first time only
gh actions-lock
gh actions-lock --verify
```

Commit the generated lockfile alongside the workflow changes; do not edit it by hand.

## Repo Layout

- `nvim/` - Neovim configuration
- `zsh/` - Zsh shell configuration
- `home/dot_tigrc` - Tig configuration (chezmoi)
- `tmux/` - tmux configuration
- `ghostty/` - Ghostty config for macOS
- `ghostty-linux/` - Ghostty config for Linux, including `custom.conf`
- `aerospace/`, `borders/` - macOS window management
- `omarchy/` - Linux desktop and Hyprland-related setup (documentation-driven, not `make`)

## Platform Notes

- This repo is portable enough for personal reuse, but it is still opinionated and machine-specific in places.
- `zsh/.zshrc` still assumes a macOS/Homebrew-oriented toolchain.
- `aerospace/` and `borders/` are macOS-specific.
- `omarchy/` is Linux-specific and includes Arch-oriented setup.
- Put machine-specific secrets and overrides in `~/.zshrc.local`.

## AI Agent Config

Claude Code, OpenCode, ccstatusline, and pi config now live in a separate repo:
[agent-configs](https://github.com/John-Lin/agent-configs).

## More Docs

- `docs/neovim.md` - plugins, language support, key bindings, Neovim customization
- `docs/shell.md` - aliases, terminal setup, local shell overrides
- `docs/desktop.md` - Aerospace, Borders, Omarchy, and Linux desktop notes
- `omarchy/MIGRATION-4.0.md` - configuring an Omarchy 4.x machine
- `omarchy/fix-brcmfmac/README.md` - Broadcom Wi-Fi workaround

## Requirements

Essential:
- macOS or Linux
- Git
- Make
- GNU Stow
- chezmoi (for Tig and the sync smoke tests)
- tmux 3.5 or newer
- Neovim (recent version; current config uses modern built-in LSP APIs)
- Node.js

Optional:
- Tig (to use the Tig configuration)
- Python 3, Go
- ripgrep, bat, eza, zoxide, fzf
- bun
- Ghostty

## License

MIT
