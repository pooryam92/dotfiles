# PowerToys FancyZones — light tiling on Windows

[FancyZones](https://learn.microsoft.com/windows/powertoys/fancyzones) snaps windows
into zones you draw. It only acts when you move a window, so unlike komorebi it never
lags. A small AutoHotkey helper snaps new windows into spotlight for you. Windows-only
and opt-in: the root `install.ps1` never touches it.

```powershell
.\extras\powertoys\install-powertoys.ps1             # install if missing, apply config, restart
.\extras\powertoys\install-powertoys.ps1 export      # copy GUI edits back into the repo
.\extras\powertoys\install-powertoys.ps1 uninstall   # stop the helper, winget-uninstall PowerToys
```

The JSON files here are **copied** into `%LOCALAPPDATA%\Microsoft\PowerToys\`, not
linked: PowerToys saves by replacing the file, which silently breaks a symlink. So
tweak in the GUI, `export`, commit. Install backs up what it overwrites (`.bak.<timestamp>`).

**First run:** external screens start in spotlight on their own (`default-layouts.json`;
install also resets screens saved with an older layout). On the laptop screen open the
editor (`` Win+Shift+` ``) and pick **No layout**: spotlight is for big screens, where a
full-width window means turning your head. Layouts are remembered per monitor and per
virtual desktop, on this machine only (`applied-layouts.json`).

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

## New windows open in spotlight

FancyZones has no "default zone" setting, so `spotlight-new-windows.ahk` presses `Win+→`
for you when an app opens a window, the same as niri opening a new 80% column. The
window is really snapped: it stacks, `Win+PgUp/PgDn` cycles it, and FancyZones
remembers the zone. It leaves a window alone when:

- FancyZones already put it back in its last zone (`appLastZone_moveWindows`),
- it's a dialog, splash or fullscreen window (no title bar or resizable frame),
- it opened in the background (snapping needs focus, and it never steals focus),
- it's on a screen narrower than 16:9. Desk monitors are 16:9 or wider; the laptop
  is 16:10 and has No layout, where `Win+→` would be Windows' half-screen snap.

In two-up a new window lands in the left zone. Pause or exit it from its tray icon.
It runs from the repo through a Startup-folder shortcut, so edits apply on the next
login or install.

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
- `spotlight-new-windows.ahk`: the new-window helper (AutoHotkey v2).

## Trade-offs

- `Win+R` no longer opens Run; use PowerToys Run (`Alt+Space`).
- One more background process (AutoHotkey, a few MB). It listens to a shell hook that
  fires only when a taskbar window appears, not to every window event like komorebi,
  so it can't lag. It places new windows; it never rearranges the rest. If real
  auto-tiling is ever missed, GlazeWM is the fallback.
- No "send window to desktop N" key; drag it in `Win+Tab`.
