# Windows window management

The Windows keys worth learning, the settings worth changing, and what this repo
changes. The layouts themselves live in [extras/powertoys](../extras/powertoys/README.md);
`Win+Shift+/` shows every `Win` shortcut on screen.

**One lane per modifier**, so new bindings never collide: `Win` = windows and
desktops, `Alt` = WezTerm panes and tabs, `Ctrl` = the app you're in.

## Learn these first

| Keys | Does |
| --- | --- |
| `Win+1…9` | open or switch to the *n*th taskbar app (again to cycle its windows) |
| `Alt+Tab` | last window; keep tapping `Tab` to go further back |
| `Win+→` | snap into the spotlight zone (FancyZones) |
| `Win+r` / `Win+Shift+r` | spotlight / two-up layout on this monitor |
| `Win+Shift+←/→` | move the window to the other monitor |
| `Win+↑` / `Win+↓` | maximize / restore |
| `Win+Ctrl+←/→` | previous / next virtual desktop (`Win+Ctrl+D` new, `Win+Tab` all) |
| `Alt+Space` | PowerToys Run: apps, files, `<` open windows, `>` shell, `=` calc |
| `Win+V` | clipboard history |
| `Win+Shift+S` | screenshot a region |
| `Win+Ctrl+T` | keep a window on top (PowerToys) |
| `Win+Shift+V` | paste as plain text / Markdown / JSON (PowerToys) |

**The biggest win is `Win+1…9`.** Pin daily apps in a fixed order (1 WezTerm,
2 browser, 3 editor, 4 Slack, 5 Teams) and each is one chord away: muscle memory
instead of `Alt+Tab` roulette.

## One-time settings

- **System → Multitasking:** set Alt+Tab tabs to *Don't show tabs* (Edge tabs bury your
  windows otherwise); turn off Snap's "suggest what I can snap" (FancyZones does that
  job); set Desktops to *only this desktop* so each desktop is its own workspace.
- **Personalization → Taskbar:** pin apps in your `Win+1…9` order, unpin the rest.
- **System → Clipboard:** turn on clipboard history for `Win+V`.

## What this repo changes

- `Win+r` is the spotlight layout, not Run (use `Alt+Space`).
- `Win+←/→` move between FancyZones zones instead of half-screen snap.
- New windows open in the spotlight zone on wide screens (a small AutoHotkey helper).
- CapsLock is Esc on tap, Ctrl on hold ([dual-key-remap](../extras/dual-key-remap/README.md)).

## Next to learn

1. Use `Win+1…9` for a week instead of `Alt+Tab`.
2. With many windows open, find one by name with PowerToys Run's `<`.
3. Put chat and mail on a second virtual desktop; switch with `Win+Ctrl+←/→`.
