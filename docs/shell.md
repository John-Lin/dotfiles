# Shell And Terminal

## Shell

On an Apple Silicon Mac, follow the [chezmoi setup instructions](https://github.com/John-Lin/chezmoi-dotfiles#choose-what-to-sync-on-each-machine) to opt in to `~/.zshrc` and `~/.p10k.zsh`.

Machine-specific secrets and overrides should go in:

```bash
~/.zshrc.local
```

`~/.zshrc` sources `~/.zshrc.local` when the local file exists. Keep `~/.zshenv` on the machine.

## Common Aliases

| Alias | Command | Purpose |
|-------|---------|---------|
| `grep` | `rg` | ripgrep search |
| `cat` | `bat` | syntax-highlighted file output |
| `vim` / `vi` | `nvim` | Neovim |
| `vimdiff` | `nvim -d` | Neovim diff mode |
| `ls` | `eza` | modern ls replacement |
| `lsa` | `ls -a` | list all files including hidden |
| `lt` | `eza --tree` | tree view with git info |
| `lta` | `lt -a` | tree view with all files |
| `ff` | `fzf --preview 'bat ...'` | fzf with preview |
| `cd` | `zd` | zoxide smart cd |
| `python` | `python3` | Python 3 |
| `kubectl` | `kubecolor` | colored kubectl output |

## Ghostty

Follow the [chezmoi setup instructions](https://github.com/John-Lin/chezmoi-dotfiles#readme) on macOS and Linux.

On Linux, chezmoi installs only `~/.config/ghostty/custom.conf`. Keep the main `~/.config/ghostty/config` under Omarchy or local control. If the main config does not already load `custom.conf`, add this line at the end:

	config-file = ?"~/.config/ghostty/custom.conf"

If `~/.config` or `~/.config/ghostty` is a symlink, chezmoi skips Ghostty. Use `ghostty-linux/.config/ghostty/config` as a reference if you need a main config. The Makefile no longer installs or removes Ghostty files.

## Alacritty

- Config file: `alacritty/alacritty.toml`
- This is manual setup, not stow-managed by the Makefile flow

## Remote Ghostty SSH

Both Ghostty configs enable `ssh-env` and explicitly disable `ssh-terminfo`. For interactive `ssh` commands, Ghostty's shell integration uses `TERM=xterm-256color` instead of installing the `xterm-ghostty` terminfo entry. It also requests forwarding for `COLORTERM`, `TERM_PROGRAM`, and `TERM_PROGRAM_VERSION`; the remote SSH server may discard those optional variables unless its `AcceptEnv` configuration permits them.

Ghostty injects shell integration only into the shell it launches directly. The tracked `.zshrc` sources the official integration when `GHOSTTY_RESOURCES_DIR` is present so the SSH wrapper also remains available inside tmux-created zsh shells.

The wrapper applies to interactive `ssh` entered in that shell. Tools that launch SSH themselves, such as Git, `scp`, `rsync`, `mosh`, and non-interactive scripts, do not inherit shell functions. See the [Ghostty SSH documentation](https://ghostty.org/docs/features/ssh) for those cases.
