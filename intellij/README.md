# IdeaVim

[IdeaVim](https://github.com/JetBrains/ideavim) adds Vim editing and
JetBrains IDE actions to IntelliJ IDEA, Rider, PyCharm and other JetBrains
IDEs. The shared config is [.ideavimrc](.ideavimrc).

## Install and update

Install the IDE and enable its IdeaVim plugin. From the repo root, run
[`./intellij/install.sh`](install.sh) on Linux or
[`.\intellij\install.ps1`](install.ps1) on Windows. Both `install` and
`update` link the config to `~/.ideavimrc` on Linux or
`%USERPROFILE%\.ideavimrc` on Windows. Manage the plugin in the IDE.

Press `Space f c` to open the live config and `Space s r` to reload it
after saving. If Windows [copied the file](../setup/README.md#config-paths),
rerun the installer to apply repo changes before reloading.

## Keybindings

Space is the leader. Press the letters in sequence, using Shift for
uppercase letters. For example, `Space g P` pushes changes.

| Keys | Action |
| --- | --- |
| `Ctrl+h/j/k/l` | Move between splits |
| `Alt+j` / `Alt+k` | Move the current line down / up |
| `Space -` / `Space \|` | Split below / right |
| `Space Space` / `Space /` | Go to file / find in path |
| `Space e` / `Space e p` | Toggle the file tree / focus the Project tool window |
| `Space n h` | Clear search highlighting |
| `gd` / `gD` | Go to declaration / super method |
| `gi` / `gy` / `gr` | Go to implementation / type declaration / find usages |
| `ga` / `gR` | Show intention actions / rename |
| `gcc` / `cs"'` | Comment a line / change surrounding double quotes to single quotes |
| `Alt+n` / `Alt+i` / `Alt+o` / `Alt+c` | Step over / into / out / resume |

### Shortcuts after Space

| Group | Keys after Space |
| --- | --- |
| Files | `fr` recent files · `fn` new item · `fc` edit `.ideavimrc` |
| Git | `gs` version control · `gb` branches · `gc` commit · `gB` annotate · `gh` file history · `gp` update project · `gP` push |
| Code | `cr` rename · `ca` intention actions · `cf` reformat · `co` optimize imports |
| Run | `mr` run · `md` debug · `ms` stop |
| Debug | `db` breakpoint · `dc` resume · `dC` run to cursor · `di` step into · `dO` step over · `do` step out · `dt` stop · `de` evaluate |
| Tests and terminal | `tr` run class · `tf` rerun failed tests · `tl` rerun · `t` or `tt` terminal |
| Settings and search | `so` settings · `sa` actions · `ss` symbols · `sc` classes · `sr` reload config · `st` Vim Coach tip |

`Space s t` requires the optional Vim Coach plugin. See the
[VS Code guide](../vscode/README.md#keybindings) for comparable shortcuts.

## Adding an IDE action

Enable **IdeaVim: track action Ids** or run `:action VimFindActionIdAction`.
Trigger the desired IDE action and copy its ID into a mapping. For example,
this adds `Space g l` for the Git log.

```vim
nmap <leader>gl <Action>(Git.Log)
```

Use `nmap` with `<Action>(ID)` and `nnoremap` for plain Ex commands such as
`:nohlsearch<CR>`. Escape a literal pipe as `\|`. For shortcut conflicts,
check **Settings → Editor → Vim**.

---

[All guides](../README.md#guides)
