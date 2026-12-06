# Dotfiles

Reference dotfiles and setup notes for macOS and Linux.

For Tig, Ghostty, AeroSpace, Borders, tmux, Zsh, and Neovim, use the [chezmoi setup instructions](https://github.com/John-Lin/chezmoi-dotfiles#readme).

## tmux Setup

On macOS, use the [chezmoi setup instructions](https://github.com/John-Lin/chezmoi-dotfiles#readme).

The configuration uses native tmux and Ghostty features and has no plugin-manager dependency. Ghostty remains the outer terminal and sets `TERM=xterm-ghostty`, while applications inside tmux use `TERM=tmux-256color`, following the [Ghostty terminfo documentation](https://ghostty.org/docs/help/terminfo) and [tmux FAQ](https://github.com/tmux/tmux/wiki/FAQ). Ghostty's terminfo already advertises its capabilities to tmux, so no terminal override is needed.

tmux 3.5 or newer is required for CSI-u extended-key reporting, which is enabled for both regular and Pi subagent servers. Ghostty uses its native keyboard protocol instead of mapping modified Enter keys to raw linefeeds. See [Run Pi in tmux](https://pi.dev/docs/latest/tmux).

After installing the configuration, reload Ghostty and start a new tmux server to apply the keyboard settings. Save your work before closing existing sessions.

## GitHub Actions Dependencies

GitHub's [gh-actions-lock](https://github.com/github/gh-actions-lock) extension pins workflow actions to exact commits in `.github/workflows/actions.lock`. The `verify-lockfile` workflow checks it on every pull request and on pushes to `master` or `main`.

After adding or removing a workflow or changing a `uses:` reference, regenerate and verify the lockfile from the repository root with an authenticated GitHub CLI:

```bash
gh extension install github/gh-actions-lock # first time only
gh actions-lock
gh actions-lock --verify
```

Commit the generated lockfile alongside the workflow changes; do not edit it by hand.

## Repo Layout

- `ghostty-linux/` - reference Ghostty config for Linux
- `omarchy/` - setup notes for Omarchy and Hyprland

## Platform Notes

- This repo is portable enough for personal reuse, but it is still opinionated and machine-specific in places.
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

## License

MIT
