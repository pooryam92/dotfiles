# AutoHotkey keymap

[keymap.ahk](keymap.ahk) implements the Windows keyboard shortcuts with
AutoHotkey v2. It runs from this checkout through an elevated `Keymap` logon
task, so the shortcuts also work in elevated windows.

## Install and update

The [Windows installer](../install.ps1) runs this unit before PowerToys.
To run it alone, use PowerShell 7 from the repo root.

| Command | Action |
| --- | --- |
| [`.\ahk\install.ps1`](install.ps1) | Install AutoHotkey v2 with winget if needed, register the task and start the keymap |
| `.\ahk\install.ps1 update` | Request an AutoHotkey upgrade and restart the keymap if it was running |
| `.\ahk\install.ps1 uninstall` | Stop and unregister this checkout's task, leaving AutoHotkey installed |

The installer requests elevation for this unit. Declining the UAC prompt
skips it and lets the root installer continue. If an unrelated task already
uses the name `Keymap`, the installer stops and leaves that task alone.
Other remappers and their startup entries are untouched.

After editing [keymap.ahk](keymap.ahk), right-click its tray icon and
choose **Reload Script**. Rerunning `install` leaves a running keymap alone.

## Keybindings

| Physical key | Tap | Hold |
| --- | --- | --- |
| CapsLock | Esc | Ctrl |
| Esc | Toggle CapsLock | — |
| Left Alt | One-shot Alt | Alt |
| Left or right Shift | One-shot Shift | Shift |
| Left Ctrl | One-shot Ctrl | Ctrl |

Right Alt keeps its normal behavior, including AltGr where available.
The [Linux keymap](../keyd/README.md) maps Right Ctrl to Super. On Windows,
Right Ctrl remains Ctrl.

### One-shot modifiers

A tap lasts less than 300 ms. A tapped modifier applies to the next key,
and the one-shot state expires after one second. Taps stack.

- For `Ctrl+Shift+P`, tap Shift, then hold CapsLock and press P.
- For `Ctrl+Alt+J`, tap Left Alt, tap Left Ctrl, then press J.
- For `Shift+Esc`, tap Shift, then tap CapsLock.

Tap an armed modifier again to cancel it. A mouse click or vertical scroll
clears the armed modifiers. Holding Shift or Ctrl while clicking still
works normally.

### FancyZones layouts

While FancyZones is running, `Win+R` sends `Win+Ctrl+Alt+1` and
`Win+Shift+R` sends `Win+Ctrl+Alt+2`. The [PowerToys config](../powertoys/README.md)
assigns these to Spotlight and Two-up. If FancyZones is running but its
config was skipped, apply the PowerToys config before using the shortcuts.

## Troubleshooting

- **Nothing remaps** — check the tray for **Keymap (CapsLock + one-shot mods)**.
  From an elevated PowerShell window, inspect `Get-ScheduledTask -TaskName Keymap`.
  The task starts after sign-in.
- **Overlapping shortcuts** — check whether another remapper or PowerToys
  Keyboard Manager also handles these keys.

---

[All guides](../README.md#guides)
