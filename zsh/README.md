# zsh

[.zshrc](.zshrc) configures interactive zsh on Pop!_OS and Ubuntu.
It puts `~/.local/bin` first on `PATH`, sets `EDITOR=nvim` and reads
`.git/HEAD` for the branch in the prompt, including in Git worktrees.

## Install and update

Run from the repo root. [install.sh](install.sh) uses apt to install zsh,
zsh-autosuggestions and zsh-syntax-highlighting and runs `chsh` if your
login shell differs. The update command only upgrades the packages. The
root installer links `~/.zshrc` (`./install.sh link` does only that).

```sh
./zsh/install.sh
./zsh/install.sh update
```

Run `exec zsh` after editing the linked file. To check your login shell,
run `getent passwd "$USER" | cut -d: -f7`. A new login session picks up
the change. [WezTerm](../wezterm/README.md) starts `/usr/bin/zsh` directly.

## Daily use

- [Line editing](../cli/shell-editing.md) covers Emacs mode, history,
  autosuggestions and editing a command in Neovim.
- [fzf](../cli/fzf.md) handles `Ctrl+R` for history, `Ctrl+T` for files
  and `Alt+C` for directories. [zoxide](../cli/zoxide.md) provides `z` and `zi`.
  Install the [CLI tools](../cli/README.md) if you ran this unit by itself.
- `ll` runs `ls -lah` and `la` runs `ls -A`. Use `..` or `...` to move up
  one or two directories.

## Customizing

Add aliases and functions to the aliases section of [.zshrc](.zshrc).
For example, these give you a short Git status command and a function
to create and enter a directory.

```sh
alias gs='git status'
mkcd() { mkdir -p "$1" && cd "$1"; }
```

The two zsh plugins load from their apt package paths. If you also use
nvm, the profile loads `~/.nvm/nvm.sh` when present.

---

[All guides](../README.md#guides)
