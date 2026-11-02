# PowerToys FancyZones — light tiling on Windows

[FancyZones](https://learn.microsoft.com/windows/powertoys/fancyzones) snaps windows
into zones you draw. It only acts when you move a window, so unlike komorebi it never
lags. Windows-only and opt-in: the root `install.ps1` never touches it.

```powershell
.\extras\powertoys\install-powertoys.ps1             # install if missing, apply config, restart
.\extras\powertoys\install-powertoys.ps1 export      # copy GUI edits back into the repo
.\extras\powertoys\install-powertoys.ps1 uninstall   # winget-uninstall PowerToys
```

The JSON files here are **copied** into `%LOCALAPPDATA%\Microsoft\PowerToys\`, not
linked: PowerToys saves by replacing the file, which silently breaks a symlink. So
tweak in the GUI, `export`, commit. Install backs up what it overwrites (`.bak.<timestamp>`).

**First run:** press `Win+r` once on each external monitor. On the laptop screen open
the editor (`` Win+Shift+` ``) and pick **No layout**: spotlight is for big screens,
where a full-width window means turning your head. Both choices are remembered per
monitor and per virtual desktop, on this machine only (`applied-layouts.json`).

## Hotkeys

**`Win` + arrow moves. The modifier picks how far.**

| Keys | Does |
| --- | --- |
| `Win+←/→` | snap into the zone (spotlight) / swap sides (two-up) |
| `Win+Shift+←/→` | move to the other monitor |
| `Win+Ctrl+←/→` | switch virtual desktop |
| `Win+↑/↓` | maximize / restore |
| `Win+r` / `Win+Shift+r` | **spotlight** / **two-up** layout on this monitor |
| `Win+PgUp/PgDn` | cycle the windows stacked in a zone |

`Shift`+drag snaps with the mouse. More keys: [docs/windows-window-management.md](../../docs/windows-window-management.md).

## Layouts

```
spotlight (centered 80%)            two-up (50 / 50)
   ┌──────────────────┐             ┌───────────┬───────────┐
   │   focus window   │             │     1     │     2     │
   └──────────────────┘             └───────────┴───────────┘
```

Spotlight is niri's default 80% column. The margins stay empty on purpose: the window
comes to the centre, your eyes don't go to the sides. Snapped windows stack in the one
zone (monocle). Gaps are 8px, as in niri.

**Apps reopen where you last snapped them** (`appLastZone_moveWindows`), so snap each
app once with `Win+→`. That memory is per monitor, desktop and layout; a PowerToys
update can change monitor IDs (0.102 did), and then each app needs one more snap.

## Files

- `custom-layouts.json`: the layouts. Spotlight is a canvas (a grid can't leave empty
  space) drawn on a 1920×1080 reference and scaled to each monitor.
- `layout-hotkeys.json`: FancyZones' `Win+Ctrl+Alt+1/2` layout keys.
- `keyboard-manager.json`: `Win+r` / `Win+Shift+r` → those keys. Virtual-key codes:
  `91` Win, `16` Shift, `17` Ctrl, `18` Alt, `82` R, `49`/`50` 1/2. The Shift line
  comes first so it matches before plain `Win+r`.
- `default-layouts.json`: what a new monitor gets (spotlight).
- `fancyzones-settings.json`: only the settings we change, merged into PowerToys' own.
  `overrideSnapHotkeys` hands `Win+←/→` to FancyZones.

## Trade-offs

- `Win+R` no longer opens Run; use PowerToys Run (`Alt+Space`).
- No auto-tiling: a never-snapped app opens where it likes. Tilers that fix that
  (GlazeWM, FancyWM) watch every window event like komorebi did; GlazeWM is the
  fallback if it's ever really missed.
- No "send window to desktop N" key; drag it in `Win+Tab`.
