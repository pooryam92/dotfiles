# Neovim

[init.lua](init.lua) configures Neovim for quick edits, Git commit messages
and [editing shell commands](../cli/shell-editing.md) with `Ctrl+X Ctrl+E`.
It uses Neovim 0.12 or newer for `vim.pack`. The only plugin is
[Tokyo Night](https://github.com/folke/tokyonight.nvim).

## Install and update

Run from the repo root. Git and a network connection are needed for the
first plugin download.

| Platform | Install | Update |
| --- | --- | --- |
| Linux | [`./nvim/install.sh`](install.sh) | `./nvim/install.sh update` |
| Windows | [`.\nvim\install.ps1`](install.ps1) | `.\nvim\install.ps1 update` |

- **Linux** — the installer extracts the stable release under `~/.local/nvim`,
  links `~/.local/bin/nvim` and installs wl-clipboard for Wayland. The root
  installer links the config directory at `~/.config/nvim`. Updates replace
  only releases marked with `~/.local/nvim/.dotfiles-installed`. An existing independent installation
  needs its own update method.
- **Windows** — Scoop installs `neovim` and `win32yank`. The installer creates
  a junction from `%LOCALAPPDATA%\nvim` to this folder.

## Keybindings

Space is the leader. Use the same split shortcuts in [IdeaVim](../intellij/README.md)
and [VS Code](../vscode/README.md).

| Keys | Action |
| --- | --- |
| `Ctrl+h/j/k/l` | Focus the split to the left, below, above or right |
| `Space -` | Split below |
| `Space \|` | Split right |
| `Esc` | Clear search highlighting in normal mode |
| `Esc Esc` | Exit terminal mode in a terminal buffer |

Use `:e <path>` to open a file, `:find` to search the configured path or
`:b <name>` to switch buffers. The config also enables persistent undo,
smart-case search, system clipboard integration and a flash on yank.

## Working with the config

[init.lua](init.lua) groups options, keymaps and the colorscheme into
three blocks. Restart Neovim after editing it. The generated
`nvim-pack-lock.json` is ignored by Git.

| Task | Command inside Neovim |
| --- | --- |
| List plugins | `:lua =vim.pack.get()` |
| Update plugins | `:lua vim.pack.update()` |
| Check the environment and clipboard provider | `:checkhealth` |
| Read about the built-in package manager | `:help vim.pack` |

If `vim.pack` is missing, check `nvim --version` and which executable the
shell found with `command -v nvim` on Linux or `Get-Command nvim` on Windows.

---

[All guides](../README.md#guides)
