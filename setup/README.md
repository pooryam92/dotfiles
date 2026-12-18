# Installers and config paths

The root scripts own every plain config link (the table below). A tool
folder has an installer only when it installs software or needs more than a
link. The root scripts pass the same command to each installer in order.
`link` relinks the configs without running any installer.

| Platform | Order |
| --- | --- |
| Linux | links, `cli`, `zsh`, `nvim`, `vscode`, `keyd` |
| Windows | `pwsh`, links, `cli`, `nvim`, `vscode`, `ahk`, `powertoys` |

On Windows the links follow `pwsh`, which reports the profile path.

The root [Linux installer](../install.sh) refreshes apt once for the full
run. The [Windows installer](../install.ps1) runs each tool in its own
process, starting with Windows PowerShell 5.1 for the PowerShell unit.
See [Quick start](../README.md#quick-start) for the initial commands.

## Shared helpers

- [lib.sh](lib.sh) provides paths, logging, sudo keepalive, apt refresh,
  `link` and `copy_config`.
- [lib.ps1](lib.ps1) provides paths, logging, Scoop setup and error handling,
  `Link-Config` and `Copy-Config`.

The root and tool installers source these helpers. Run the installer in a
tool's folder to work on that tool alone.

## Config paths

The link helpers keep matching links and back up conflicting paths as
`<name>.bak.<timestamp>` before linking. On Windows, file links fall back
to copies if link creation fails. Run `.\install.ps1 link` to refresh those copies.

| Source | Linux target | Windows target |
| --- | --- | --- |
| [zsh/.zshrc](../zsh/.zshrc) | `~/.zshrc` | — |
| [pwsh/profile.ps1](../pwsh/profile.ps1) | — | `$PROFILE.CurrentUserAllHosts` |
| [nvim/](../nvim/README.md) | `~/.config/nvim` | `%LOCALAPPDATA%\nvim` (junction) |
| [wezterm/wezterm.lua](../wezterm/wezterm.lua) | `~/.config/wezterm/wezterm.lua` | `%USERPROFILE%\.config\wezterm\wezterm.lua` |
| [zed/](../zed/README.md) settings and keymap | `~/.config/zed/` | `%APPDATA%\Zed\` |
| [intellij/.ideavimrc](../intellij/.ideavimrc) | `~/.ideavimrc` | `%USERPROFILE%\.ideavimrc` |
| [vscode/](../vscode/README.md) keybindings and initial settings | `~/.config/Code/User/` | `%APPDATA%\Code\User\` |
| [keyd/default.conf](../keyd/default.conf) | `/etc/keyd/default.conf` (copy) | — |
| [ahk/keymap.ahk](../ahk/keymap.ahk) | — | Runs from the checkout at logon |
| [powertoys/](../powertoys/README.md) layouts and settings | — | `%LOCALAPPDATA%\Microsoft\PowerToys\FancyZones\` (merged) |

## After editing

- **Shell** — run `exec zsh` on Linux or start a new PowerShell 7 session on Windows.
- **WezTerm and Zed** — linked settings reload on save. `Ctrl+Shift+R` also reloads WezTerm.
- **Neovim and IdeaVim** — restart Neovim or press `Space s r` in IdeaVim.
- **VS Code** — keybindings are linked. The installer only creates a missing
  `settings.json`. [Merge or reapply the settings](../vscode/README.md#how-its-wired-in-this-repo)
  to change an existing setup.
- **keyd** — run `./keyd/install.sh`. It backs up a changed system config and restarts the service.
- **AutoHotkey** — choose **Reload Script** from the keymap's tray icon.
- **PowerToys** — quit PowerToys and run `.\powertoys\install.ps1` to merge
  the repo's changes. The `update` command leaves FancyZones settings alone.

---

[All guides](../README.md#guides)
