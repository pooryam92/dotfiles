# keyd

[keyd](https://github.com/rvaiya/keyd) remaps keys at the Linux input
layer. [default.conf](default.conf) matches **all keyboards**, including
external ones. The mappings apply in Wayland, X11 and the text console.

## Install and update

The [Linux installer](../install.sh) runs this unit last. To run it
separately, use one of these commands from the repo root.

| Command | Action |
| --- | --- |
| [`./keyd/install.sh`](install.sh) | Build keyd if missing, then apply the config |
| `./keyd/install.sh update` | Pull or clone the source, rebuild and apply the config |

The source checkout defaults to `~/src/keyd`. Set `SRC_DIR` to change its
parent directory. The build uses Git, build-essential and `sudo make install`.
If that path contains a Git checkout with an unexpected origin, the build stops.

Both commands validate the config, copy changes to `/etc/keyd/default.conf`
with a numbered backup of the previous file, enable the service and restart
it. The copy is available at boot. Rerun `./keyd/install.sh` after editing
the repo file.

## Keybindings

| Physical key | Tap | Hold |
| --- | --- | --- |
| CapsLock | Esc | Ctrl |
| Esc | Toggle CapsLock | — |
| Left Alt | One-shot Alt | Alt |
| Left or right Shift | One-shot Shift | Shift |
| Left Ctrl | One-shot Ctrl | Ctrl |
| Right Alt | Super | Super |

**Right Alt replaces AltGr** to provide a working Super key on a laptop
with a faulty Super switch. If you type symbols with AltGr, review the
`rightalt = layer(meta)` line before installing. The
[Windows keymap](../ahk/README.md) leaves Right Alt alone.

## One-shot modifiers

A tapped modifier applies to the next key. Taps stack and expire after one
second if unused. Held modifiers still work for shortcuts such as `Alt+Tab`.

- For `Ctrl+Shift+P`, tap Shift, then hold CapsLock and press P.
- For `Ctrl+Alt+Shift+H`, tap Left Alt, tap Shift, then hold CapsLock and press H.

## Troubleshooting

Run `keyd check keyd/default.conf` from the repo root to validate the file.
Check `systemctl status keyd` and `journalctl -u keyd` for service errors.
Use `sudo keyd monitor` to see input events.

---

[All guides](../README.md#guides)
