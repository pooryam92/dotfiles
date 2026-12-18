# Windows setup

This is a native Windows setup. Use **Windows PowerShell 5.1** for the
first install and **PowerShell 7** (`pwsh`) for everyday work.

## Before you start

1. Install Git for Windows and check `git --version`. Check `winget --version`
   if you want the AutoHotkey keymap.
2. Enable **Developer Mode** in Windows Settings for live file links.
   When a file link fails, the installer copies the file and prints a warning.
   The Neovim directory uses a junction.
3. Choose your [optional apps](../README.md#optional-apps).
   Open a fresh shell after installing VS Code so `code` is on `PATH`.
   Quit PowerToys from its tray menu before applying FancyZones settings.

## Install

Use a regular Windows PowerShell window under the account that will use
these dotfiles. Keep the checkout in place after installation.

```powershell
git clone https://github.com/pooryam92/dotfiles $HOME\dotfiles
cd $HOME\dotfiles
powershell -ExecutionPolicy Bypass -File install.ps1
```

The [root installer](../install.ps1) runs each tool in a separate process.
The [PowerShell unit](../pwsh/README.md) runs first in Windows PowerShell.
It sets the current user's execution policy to `RemoteSigned`, bootstraps
Scoop and installs PowerShell 7. The root installer then links every config,
including the profile. The remaining installers run in PowerShell 7.

| Component | What happens |
| --- | --- |
| [CLI tools](../cli/README.md) and [Neovim](../nvim/README.md) | Scoop installs the search tools, Neovim and win32yank from its main bucket. |
| [WezTerm](../wezterm/README.md), [Zed](../zed/README.md) and [IdeaVim](../intellij/README.md) | The root installer links their configs, even when the apps are absent. |
| [VS Code](../vscode/README.md) | The root installer links keybindings. The unit creates missing settings and installs extensions when `code` is available. |
| [AutoHotkey](../ahk/README.md) | A UAC prompt allows this unit to set up its elevated logon task. Declining skips the keymap. |
| [PowerToys](../powertoys/README.md) | The installer merges FancyZones settings if PowerToys is installed and closed. The snapping helper also needs AutoHotkey v2. |

See the [config paths](README.md#config-paths) for each destination. A failed
unit stops the run. After fixing the error, run the root installer again.

## Verify the setup

Open a new PowerShell 7 window and run these checks.

```powershell
$PSVersionTable.PSVersion
Get-Item -LiteralPath $PROFILE.CurrentUserAllHosts
Get-Command fzf, fd, rg, bat, zoxide, nvim, win32yank
```

Try `Ctrl+T` to pick a file, then `Esc` to cancel. In Neovim, run
`:checkhealth` to check clipboard support. For desktop shortcuts, see
[Window management](#window-management).

## Updating

Run `.\install.ps1 update` from the repo root. This upgrades the CLI tools
and Neovim, requests an AutoHotkey upgrade, refreshes config links and
reapplies VS Code extensions. VS Code's existing settings and FancyZones
layouts stay in place.

To include PowerShell itself, close all `pwsh` sessions and run the full
update from Windows PowerShell 5.1. The installer skips the PowerShell
upgrade while a `pwsh` process is running.

```powershell
cd $HOME\dotfiles
powershell -ExecutionPolicy Bypass -File install.ps1 update
```

## Window management

Use Windows shortcuts for desktop windows and [WezTerm shortcuts](../wezterm/README.md#keybindings)
for panes inside a terminal. [FancyZones](../powertoys/README.md) adds layouts
on top of the desktop shortcuts.

### Windows shortcuts

| Keys | Action |
| --- | --- |
| `Win+1…9` | Open or switch to the corresponding pinned taskbar app |
| `Alt+Tab` | Switch windows |
| `Win+Shift+←/→` | Move the active window to the other monitor |
| `Win+↑` / `Win+↓` | Maximize or restore a window |
| `Win+Tab` | Open Task View |
| `Win+Ctrl+D` | Create a virtual desktop |
| `Win+Ctrl+←/→` | Switch virtual desktops |
| `Win+V` | Open clipboard history when enabled |
| `Win+Shift+S` | Capture a region of the screen |

Pin your most-used apps in a fixed order. For example, put WezTerm first,
your browser second and your editor third. Then `Win+3` takes you to the
editor regardless of which window you used last.

### Shortcuts added by this setup

- **[FancyZones](../powertoys/README.md)** uses `Win+←/→` to move between
  zones on a screen with a layout. The optional helper sends `Win+→` to
  eligible new windows on wide displays.
- **[AutoHotkey](../ahk/README.md)** maps `Win+R` and `Win+Shift+R` to the
  Spotlight and Two-up layout shortcuts while FancyZones is running. Without
  the keymap or the FancyZones process, the script leaves `Win+R` to Windows.
- **PowerToys Run** can provide an alternative launcher on `Alt+Space` if
  you enable it. The installer configures FancyZones only.

### Optional Windows settings

These are manual preferences. The installers leave them alone.

- **System → Multitasking** — choose how many browser tabs appear in Alt+Tab,
  whether Snap suggests other windows and which desktops appear in the switcher.
- **Personalization → Taskbar** — choose which apps to pin and their order.
- **System → Clipboard** — enable clipboard history to use `Win+V`.

## Troubleshooting

- **Missing prompt or bindings** — check the [all-hosts profile](../pwsh/README.md#check-the-profile)
  in PowerShell 7. A redirected Documents folder can change its location.
- **Edits don't appear** — if a file was copied as a fallback, run
  `.\install.ps1 link` after enabling Developer Mode. [VS Code settings](../vscode/README.md#how-its-wired-in-this-repo)
  are always a separate file.
- **Skipped FancyZones setup** — quit PowerToys, then run
  `.\powertoys\install.ps1` in PowerShell 7 from the repo root.
- **Wrong shell in WezTerm** — check `Get-Command pwsh` in a new window and
  [reload the terminal config](../wezterm/README.md#troubleshooting).

---

[All guides](../README.md#guides)
