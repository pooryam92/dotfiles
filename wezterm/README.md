# WezTerm

[WezTerm](https://wezterm.org/) provides the terminal, panes and tabs on
both platforms. [wezterm.lua](wezterm.lua) selects Tokyo Night, keeps the
default font and sets the font size to 11. The shell is the only
platform-specific setting.

## Install and update

Use the nightly build. On [Linux](https://wezterm.org/install/linux.html),
install `wezterm-nightly` from WezTerm's apt repository. On
[Windows](https://wezterm.org/install/windows.html), use the nightly installer.

Run [`./wezterm/install.sh`](install.sh) or [`.\wezterm\install.ps1`](install.ps1)
from the repo root. Both `install` and `update` link the config to
`~/.config/wezterm/wezterm.lua`, where `~` is `%USERPROFILE%` on Windows.
Update WezTerm through the source you used to install it.

New panes run [`/usr/bin/zsh`](../zsh/README.md) on Linux and
[`pwsh -NoLogo`](../pwsh/README.md) on Windows. Install those shells first
if you're running individual installers.

## Keybindings

Press each shortcut directly. The pane commands work independently of the
program running inside the pane.

| Keys | Action |
| --- | --- |
| `Alt+\` / `Alt+-` | Split right / down |
| `Alt+h/j/k/l` or `Alt+←/↓/↑/→` | Focus the pane in that direction |
| `Alt+Shift+h/j/k/l` | Resize by three cells |
| `Alt+Shift+[` / `Alt+Shift+]` | Rotate panes counterclockwise / clockwise |
| `Alt+z` | Toggle zoom for the focused pane |
| `Alt+w` | Close the focused pane **without confirmation** |
| `Alt+x` | Do nothing, to avoid closing a pane when reaching for zoom |
| `Alt+t` | Open a tab |
| `Alt+[` / `Alt+]` | Previous / next tab |
| `Alt+1` through `Alt+9` | Jump to a numbered tab |
| `Ctrl+S` | Enter copy mode. Search with `/`, copy with `y` and exit with `Esc` |
| `Ctrl+Shift+R` | Reload the config |
| `Ctrl+=` / `Ctrl+-` / `Ctrl+0` | Increase, decrease or reset font size |

Closing the last pane closes its tab. The rotate shortcuts use the physical
bracket key positions, which matters on non-US layouts.

### Built-in shortcuts

| Keys | Action |
| --- | --- |
| `Ctrl+Shift+Space` | QuickSelect a visible path, URL or Git hash by typing its label |
| `Ctrl+Shift+P` | Search the command palette |
| `Ctrl+Shift+F` | Search scrollback |
| `Ctrl+Shift+V` | Paste from the clipboard |
| `Ctrl+Shift+L` | Open the debug overlay |

See [WezTerm's default key assignments](https://wezterm.org/config/default-keys.html)
for other built-in actions.

## Troubleshooting

- **An edit didn't apply** — linked configs reload on save. Try `Ctrl+Shift+R`
  and check the debug overlay for Lua errors. If Windows copied the file,
  [refresh the copy](../setup/README.md#config-paths).
- **Wrong shell** — check `default_prog` in [wezterm.lua](wezterm.lua),
  confirm the shell is available, then open a new pane.
- **A shell shortcut does nothing** — check whether WezTerm handles it
  first. For example, `Ctrl+S` enters copy mode before the shell sees it.

---

[All guides](../README.md#guides)
