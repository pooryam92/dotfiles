# dotfiles

A keyboard-first setup for **Pop!_OS / Ubuntu** and **native Windows**.
WezTerm handles panes and tabs. The shell is zsh on Linux and PowerShell 7
on Windows. Both prompts show the current directory and Git branch, and
the `>` turns red after a failed command.

[Quick start](#quick-start) · [Updates](#keeping-things-updated) ·
[Config paths](setup/README.md#config-paths) · [Cheat sheet](#cheat-sheet) · [Guides](#guides)

## Quick start

Install Git before cloning and choose any [optional apps](#optional-apps)
you use. Keep the checkout in a permanent location. The installers link
files to it and run the Windows helpers from it.

**A full install changes keyboard shortcuts.** On both platforms, tap CapsLock
for Esc, hold it for Ctrl, and press Esc to toggle CapsLock. Linux also maps
Right Alt to Super on all keyboards, so review [keyd](keyd/README.md) first
if you use AltGr. To choose individual tools, run their
[installers separately](#how-the-installers-work).

### Linux (Pop!_OS / Ubuntu)

Run as your regular user. The installer uses `sudo` for packages and keyd.
Changing the login shell with `chsh` may ask for your password separately.

```sh
git clone https://github.com/pooryam92/dotfiles ~/dotfiles
cd ~/dotfiles
./install.sh
```

Open a new WezTerm window or run `exec zsh`. Log out and back in to pick up
the new login shell across your desktop session.

### Windows (native)

Start in a regular Windows PowerShell 5.1 window. Have `winget` available for
AutoHotkey. Enable Developer Mode first if you want live file links. If you
use PowerToys, quit it from the tray before running the installer.

```powershell
git clone https://github.com/pooryam92/dotfiles $HOME\dotfiles
cd $HOME\dotfiles
powershell -ExecutionPolicy Bypass -File install.ps1
```

The installer sets the current user's execution policy to `RemoteSigned`,
installs Scoop and PowerShell 7, and links the profile. The
[AutoHotkey installer](ahk/README.md) requests elevation for its logon task.
Declining skips that step. Open a new PowerShell 7 or WezTerm window when
the run finishes. See [Windows setup](setup/windows.md) for details.

### Check the setup

Run `nvim --version` and look for 0.12 or newer. Type `nvim ` with a trailing
space and press `Ctrl+T` to pick a file. In WezTerm, press `Alt+-` to split
down and `Alt+k` to return to the upper pane.

## What gets installed

| Component | Linux | Windows |
| --- | --- | --- |
| [Command-line tools](cli/README.md) | fzf, fd, ripgrep, bat and zoxide | Same tools via Scoop |
| Shell | [zsh](zsh/README.md), autosuggestions and syntax highlighting | [PowerShell 7](pwsh/README.md) via Scoop |
| [Neovim](nvim/README.md) | Stable release and wl-clipboard | Neovim and win32yank via Scoop |
| Keyboard | [keyd](keyd/README.md) system service | [AutoHotkey v2](ahk/README.md) and the `Keymap` logon task |

### Optional apps

You can link editor and terminal configs before installing the apps.
VS Code extensions and PowerToys setup need the apps installed.

| App | How to install | What this repo configures |
| --- | --- | --- |
| [WezTerm](wezterm/README.md) | Use the nightly build for [Linux](https://wezterm.org/install/linux.html) (`wezterm-nightly`) or [Windows](https://wezterm.org/install/windows.html) | Shell, panes, tabs and Tokyo Night |
| [Zed](zed/README.md) | [Linux installer](https://zed.dev/docs/linux) or `winget install -e --id ZedIndustries.Zed` | Vim mode, keymap, panels and agent settings |
| [VS Code](vscode/README.md) | [Standard installer](https://code.visualstudio.com/download) with `code` on `PATH` | Keybindings, initial settings and [extensions](vscode/extensions.txt) |
| [IdeaVim](intellij/README.md) | Add the IdeaVim plugin to your JetBrains IDE | `.ideavimrc` |
| [PowerToys](powertoys/README.md) | Windows only, `winget install --id Microsoft.PowerToys --scope user` | FancyZones layouts, hotkeys and a window-snapping helper |

WezTerm and Neovim use Tokyo Night. Zed keeps its default theme, and VS Code
uses Dark Modern. The setup requires no extra font installation.

## How the installers work

The root scripts link every config, then run the installers of the tools
that need software installed, in [platform order](setup/README.md). They
stop if a tool fails. Configs for apps you install yourself (WezTerm, Zed,
IdeaVim) are only linked, so they have no installer of their own.

Run these examples from the repo root. Omitting the command runs `install`.
Use `help` to see what a particular installer manages.

| Task | Linux | Windows (PowerShell 7) |
| --- | --- | --- |
| Show full installer help | `./install.sh help` | `.\install.ps1 help` |
| Install the command-line tools | `./cli/install.sh` | `.\cli\install.ps1` |
| Update Neovim | `./nvim/install.sh update` | `.\nvim\install.ps1 update` |
| Relink every config, nothing else | `./install.sh link` | `.\install.ps1 link` |
| Apply VS Code settings if missing and install extensions | `./vscode/install.sh` | `.\vscode\install.ps1` |

After fixing a failure, rerun the root command to finish the remaining tools.
If an optional app was skipped, run just that tool's installer once it's ready.

### Keeping things updated

Run `git pull` to update the checkout. Linked configs follow those changes.
See [After editing](setup/README.md#after-editing) for copies and reloads.
Run the update command for your platform from the repo root.

```sh
./install.sh update
```

```powershell
.\install.ps1 update
```

- **Linux** refreshes apt once, upgrades managed packages, fetches zoxide
  and managed Neovim releases, and rebuilds keyd.
- **Windows** updates Scoop packages and requests an AutoHotkey upgrade
  through winget. The pwsh upgrade is skipped while pwsh is running.
  See [Updating on Windows](setup/windows.md#updating).
- **Both** reapply VS Code extensions if `code` is available. Update GUI apps
  separately. Inside Neovim, run `:lua vim.pack.update()` for plugins.

## Cheat sheet

### WezTerm

| Keys | Action |
| --- | --- |
| `Alt+\` / `Alt+-` | Split right / down |
| `Alt+h/j/k/l` | Move between panes |
| `Alt+Shift+h/j/k/l` | Resize the focused pane |
| `Alt+z` | Toggle pane zoom |
| `Alt+w` | Close the focused pane without confirmation, closing the tab if it's the last pane |
| `Alt+t` / `Alt+1…9` | New tab / jump to a tab |
| `Ctrl+S` | Enter copy mode. Use `/` to search, `y` to copy and `Esc` to exit |
| `Ctrl+Shift+Space` | QuickSelect a path, URL or hash |
| `Ctrl+Shift+P` | Open the command palette |

### Shell

| Keys or command | Action |
| --- | --- |
| `Ctrl+A` / `Ctrl+E` | Move to the start / end of the line |
| `Ctrl+W` / `Alt+D` | Delete the previous / next word |
| `Ctrl+U` | Clear the line in zsh or delete back to the start of input in PowerShell |
| `Ctrl+K` | Delete to the end of the line |
| `Alt+.` | Insert the last argument from history |
| `↑` / `↓` | Search history by prefix |
| `Ctrl+X Ctrl+E` | Edit the command in Neovim |
| `Ctrl+R` | Search history with fzf in zsh or PSReadLine in PowerShell |
| `Ctrl+T` / `Alt+C` | Insert a file path / change directory with fzf |
| `rg pattern` / `fd name` | Search file contents / names |
| `z name` / `zi name` | Jump to a known directory / pick one interactively |
| `z -` / `z` | Previous directory / home |
| `ll` / `la` | List entries with details / names, including hidden entries |
| `..` / `...` | Go up one / two directories |

## Guides

- **Setup** — [installers and config paths](setup/README.md), [Windows setup](setup/windows.md)
- **Shell** — [zsh](zsh/README.md), [PowerShell](pwsh/README.md), [editing shortcuts](cli/shell-editing.md)
- **Search and navigation** — [command-line tools](cli/README.md), [fzf, fd, rg and bat](cli/fzf.md), [zoxide](cli/zoxide.md)
- **Terminal and editors** — [WezTerm](wezterm/README.md), [Neovim](nvim/README.md), [Zed](zed/README.md), [VS Code](vscode/README.md), [Git worktrees](vscode/worktrees.md), [IdeaVim](intellij/README.md)
- **Keyboard and windows** — [keyd](keyd/README.md), [AutoHotkey](ahk/README.md), [FancyZones](powertoys/README.md), [Windows shortcuts](setup/windows.md#window-management)
