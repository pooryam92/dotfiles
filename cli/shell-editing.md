# Shell line editing

The [zsh configuration](../zsh/.zshrc) and [PowerShell profile](../pwsh/profile.ps1)
use Emacs-style editing at the prompt. These keys work while you're typing.
For a longer command, use `Ctrl+X Ctrl+E` to open it in [Neovim](../nvim/README.md).

## Shared shortcuts

| Keys | Action |
| --- | --- |
| `Ctrl+A` / `Ctrl+E` | Go to the start / end of the line |
| `Alt+B` | Move back one word |
| `Ctrl+W` / `Alt+D` | Delete the previous / next word |
| `Ctrl+K` | Delete from the cursor to the end of the line |
| `Ctrl+Y` | Paste the last text removed by a kill command |
| `↑` / `↓` | Search history using the text before the cursor as a prefix |
| `Alt+.` | Insert the last argument from a previous command |
| `Tab` | Complete a command or path |
| `Ctrl+X Ctrl+E` | Edit the current command in the configured editor |
| `Ctrl+T` | Insert a file path from the [fzf picker](fzf.md) |
| `Alt+C` | Pick a directory under the current one and enter it |

Both profiles skip commands beginning with a space when saving shell history.

## Where the shells differ

| Keys | zsh | PowerShell 7 |
| --- | --- | --- |
| `Ctrl+R` | Fuzzy history picker with fzf | Incremental reverse history search with PSReadLine |
| `Ctrl+U` | Clear the entire line | Delete from the start of input to the cursor |
| `Alt+F` | Move forward one word or accept part of a suggestion | Accept the next word of the suggestion |

For example, with the cursor between `git ` and `status`, `Ctrl+U` clears
the entire command in zsh and leaves `status` in PowerShell. At the end
of a single line, it clears the command in both shells.

When a suggestion appears at the end of the line, press `Ctrl+E` to accept
it all or `Alt+F` for one word. PowerShell uses
[PSReadLine](https://learn.microsoft.com/powershell/module/psreadline/about/about_psreadline_functions)
and zsh uses the autosuggestions plugin.

## Check a binding

In zsh, run `bindkey '^U'`. In PowerShell 7, run
`Get-PSReadLineKeyHandler -Chord Ctrl+u`. If a key never reaches the shell,
check [WezTerm's bindings](../wezterm/README.md#keybindings).
For example, WezTerm handles `Ctrl+S` itself to enter copy mode.

After editing a profile, run `exec zsh` on [Linux](../zsh/README.md) or
open a new [PowerShell 7](../pwsh/README.md) session on Windows.

---

[All guides](../README.md#guides)
