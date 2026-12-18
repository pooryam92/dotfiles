# PowerToys FancyZones

[FancyZones](https://learn.microsoft.com/windows/powertoys/fancyzones)
provides two layouts for wide displays. The [AutoHotkey keymap](../ahk/README.md)
switches layouts. A separate [snapping helper](spotlight-new-windows.ahk)
places eligible new windows in the active layout.

## Install and update

[Install PowerToys](https://learn.microsoft.com/windows/powertoys/install)
or run `winget install --id Microsoft.PowerToys --scope user`. Quit PowerToys
from its tray menu before applying the config. The installer skips this
step if PowerToys is missing or still running.

Run these commands from the repo root in PowerShell 7.

| Command | Action |
| --- | --- |
| [`.\powertoys\install.ps1`](install.ps1) | Merge the settings, start PowerToys and set up the helper if AutoHotkey v2 is available |
| `.\powertoys\install.ps1 update` | Leave the configuration unchanged. PowerToys handles app updates |
| `.\powertoys\install.ps1 export` | Copy live layouts, hotkeys, defaults and selected settings back into the repo |
| `.\powertoys\install.ps1 uninstall` | Stop the helper and remove its startup shortcut. PowerToys and its settings stay in place |

If AutoHotkey is missing, FancyZones still receives the configuration.
Install the [AutoHotkey unit](../ahk/README.md), quit PowerToys and run the
PowerToys installer again for automatic snapping.

## Layouts

```text
Spotlight (centered 80%)            Two-up (50 / 50)
   ┌──────────────────┐             ┌───────────┬───────────┐
   │   focus window   │             │     1     │     2     │
   └──────────────────┘             └───────────┴───────────┘
```

New horizontal screens default to Spotlight. Vertical screens default to
two rows. **Existing monitor assignments stay in place.** Use the FancyZones
editor to select Spotlight on an existing external display or **No layout**
on a laptop screen.

## Keybindings

| Keys | Action |
| --- | --- |
| `Win+Ctrl+Alt+1` / `Win+Ctrl+Alt+2` | Select Spotlight / Two-up |
| `Win+R` / `Win+Shift+R` | Same actions with the AutoHotkey keymap and FancyZones running |
| `Win+←/→` | Move the window between zones on a configured display |
| `Win+PgUp/PgDn` | Cycle windows in a zone |
| `Shift` + drag | Place a window in a zone with the mouse |

See [Windows window management](../setup/windows.md#window-management)
for moving windows between displays and desktops.

## What gets merged

The installer writes JSON files under
`%LOCALAPPDATA%\Microsoft\PowerToys\FancyZones\`. It backs up changed files
as `<name>.bak.<timestamp>` and preserves entries outside the managed keys.

| Repo file | Matched by |
| --- | --- |
| [custom-layouts.json](custom-layouts.json) | Layout UUID |
| [layout-hotkeys.json](layout-hotkeys.json) | Hotkey number |
| [default-layouts.json](default-layouts.json) | Monitor orientation |
| [fancyzones-settings.json](fancyzones-settings.json) | Property name in the live `settings.json` |

PowerToys owns `applied-layouts.json`. The installer leaves this file alone.
After using `export`, review `git diff -- powertoys` before committing.
The exported layout files include any additional layouts on this PC.

## How automatic snapping works

The helper runs from the repo through a Startup shortcut named
`Spotlight new windows.lnk`. It waits 300 ms after a window appears,
then sends `Win+→` if FancyZones is running and the window qualifies.

It skips background windows, windows already assigned to a zone, windows
without both a caption and a resizable frame, and screens with a width-to-height
ratio below 1.7. This includes a 16:10 laptop display. On a wide screen with
no layout, Windows may handle `Win+→` itself. Pause the helper from its tray
icon if you want to place windows manually.

---

[All guides](../README.md#guides)
