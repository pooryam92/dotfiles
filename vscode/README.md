# VS Code

The shared config uses Vim mode, Dark Modern and Markdown preview. It turns
off format on save and the minimap. The integrated terminal starts zsh on
Linux and PowerShell 7 on Windows.

## Install and update

Use the [standard VS Code installer](https://code.visualstudio.com/download)
and open a fresh shell. The scripts target the standard user directories,
so a portable installation with its own data directory needs different paths.

| Platform | Install | Update |
| --- | --- | --- |
| Linux | [`./vscode/install.sh`](install.sh) | `./vscode/install.sh update` |
| Windows | [`.\vscode\install.ps1`](install.ps1) | `.\vscode\install.ps1 update` |

Run from the repo root. Both commands apply the extension list. Only
`install` creates a missing settings file. The root installer links the
keybindings (`./install.sh link` / `.\install.ps1 link`). If `code` is unavailable,
the config steps still run and the installer skips extensions. Once
`code --version` works, run the unit's `update` to install them.
Update VS Code itself through the app or your package manager.

## How it's wired in this repo

| File | Linux | Windows | Behavior |
| --- | --- | --- | --- |
| [settings.json](settings.json) | `~/.config/Code/User/settings.json` | `%APPDATA%\Code\User\settings.json` | Copied once if missing |
| [keybindings.json](keybindings.json) | `~/.config/Code/User/keybindings.json` | `%APPDATA%\Code\User\keybindings.json` | Linked by the root installer |
| [extensions.txt](extensions.txt) | `code` CLI | `code` CLI | Read on install and update |

**Existing settings stay in place.** To adopt changes, merge them into the
live settings file. To start from the repo defaults, move your existing
file aside and run the unit's `install` again. Keep machine-specific paths,
connection details and work preferences in the local file.

On Windows, a failed link can produce a copy of `keybindings.json`.
See [config paths and backups](../setup/README.md#config-paths).

### Extensions

Both installers read [extensions.txt](extensions.txt), one ID per line.
Use `#` for comments. Add an ID there and run the unit's `update` to apply it.

| Extension | Used for |
| --- | --- |
| `vscodevim.vim` | Vim mode and the mappings in `settings.json` |
| `anthropic.claude-code` | The editor's Claude Code panel and file mentions |

Language-specific extensions are a per-machine choice.

## Markdown

The initial settings open `*.md` files in preview. Diffs open as text.
Press `Ctrl+Shift+V` to switch between source and preview, or `Ctrl+K V`
to open a preview beside the source. The return shortcut lives in
[keybindings.json](keybindings.json) so it works when the preview has focus.

To change the default, edit `workbench.editorAssociations` in your **live**
settings. Remove the `*.md` entry or narrow it to `**/README.md`.
Markdown uses word wrap and preserves trailing spaces for hard line breaks.
The final newline setting applies to Markdown too.

## Keybindings

Space is the Vim leader. Vim mappings live under
`vim.normalModeKeyBindingsNonRecursive` in [settings.json](settings.json).
The Alt shortcuts live in [keybindings.json](keybindings.json).

| Keys | Action |
| --- | --- |
| `Ctrl+h/j/k/l` | Move between editor groups |
| `gd` / `gD` | Go to definition / declaration |
| `gi` / `gy` | Go to implementation / type definition |
| `gr` | Find references |
| `ga` / `gR` | Quick fix / rename |
| `Alt+j` / `Alt+k` | Move the current line down / up |
| `Alt+Shift+K` | Insert a file mention in Claude Code |
| `Space Space` / `Space /` | Go to file / find in files |
| `Space e` | Focus Explorer |
| `Space -` / `Space \|` | Split down / right |
| `Space n h` | Clear search highlighting |
| `Space a` | Open the last Claude Code panel |

### Shortcuts after Space

Press the letters in sequence. For example, `Space f c` opens the live
user settings. Uppercase letters use Shift.

| Group | Keys after Space |
| --- | --- |
| Files | `fr` recent editors · `fn` new file · `fc` user settings JSON |
| Git | `gs` Source Control · `gb` checkout · `gc` commit · `gp` pull · `gP` push · `gh` Timeline · `gB` inline blame |
| [Worktrees](worktrees.md) | `gn` create · `gw` open here · `gW` open in a new window |
| Code | `cr` rename · `ca` quick fix · `cf` format · `co` organize imports |
| Run and debug | `mr` run · `md` debug · `ms` stop · `mb` breakpoint · `mc` select and start a configuration |
| Tests and terminal | `tr` run tests in file · `tf` rerun failed · `tl` rerun last · `tt` toggle terminal |
| Settings and search | `so` settings · `sa` command palette · `ss` workspace symbols · `sf` file symbols |

Several groups overlap with [IdeaVim](../intellij/README.md). Two differences
worth remembering are `gD`, which goes to the super method in IdeaVim, and
breakpoints, which use `Space d b` there.

## Troubleshooting

- **Vim shortcuts missing** — check `code --list-extensions` for
  `vscodevim.vim` and compare your live settings with [settings.json](settings.json).
  An existing file may predate the repo's mappings.
- **A shortcut runs the wrong command** — open Keyboard Shortcuts with
  `Ctrl+K Ctrl+S` to inspect conflicts. Use the command ID when adding an action.

See the [VS Code settings guide](https://code.visualstudio.com/docs/getstarted/settings),
[keyboard shortcut guide](https://code.visualstudio.com/docs/getstarted/keybindings)
and [VSCodeVim documentation](https://github.com/VSCodeVim/Vim).

---

[All guides](../README.md#guides)
