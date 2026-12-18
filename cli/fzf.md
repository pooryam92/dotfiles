# Find files, directories and commands

The [CLI installer](README.md) supplies fzf, fd, bat and ripgrep.
[zsh](../zsh/.zshrc) and [PowerShell](../pwsh/profile.ps1) connect them to
the keyboard.

## Pick a file

From the repo root, type `nvim ` with a trailing space. Press `Ctrl+T`, type
`setwin` and select `setup/windows.md`. Press Enter to insert the path, then
Enter again to open the file. Press Esc to cancel the picker.

| Key | zsh | PowerShell 7 |
| --- | --- | --- |
| `Ctrl+T` | Insert a file path | Insert a file path |
| `Alt+C` | Pick a directory and enter it | Pick a directory and enter it |
| `Ctrl+R` | Fuzzy history search with fzf | Incremental reverse history search with PSReadLine |

Both file pickers run `fd --type f --hidden --exclude .git` and use bat
to preview up to 200 lines. The directory picker uses `--type d`. These
commands include hidden entries but still respect ignore files.

Use `Alt+C` for directories **under the current directory**.
Use [`zi`](zoxide.md) to pick from directories you've visited elsewhere.

## Search names and contents

| Command | Result |
| --- | --- |
| `fd wezterm` | Paths with names matching `wezterm` |
| `fd -e md` | Markdown files |
| `rg keep_sudo_fresh` | Lines containing the helper name |
| `rg -i 'tokyo ?night'` | Case-insensitive matches with an optional space |
| `rg --type lua 'config\.'` | Lua lines containing `config.` |
| `rg -l TODO` | Names of files containing `TODO` |
| `bat setup/lib.sh` | Highlighted source with line numbers |

Plain `fd` and `rg` skip hidden and ignored files by default. To include
dotfiles such as `zsh/.zshrc`, use `rg --hidden --glob '!.git' PROMPT`.

## Troubleshooting

- **Linux** — check `command -v fzf fd bat`. The zsh profile loads
  `fzf --zsh` when available and checks the packaged keybinding scripts
  on older installations.
- **Windows** — run `Get-Command fzf, fd, bat` in a new PowerShell 7
  window. The profile registers the two pickers when PSReadLine is loaded
  and both fzf and fd are available. The preview also needs bat.

---

[All guides](../README.md#guides)
