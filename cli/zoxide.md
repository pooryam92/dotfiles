# Jump between directories with zoxide

[zoxide](https://github.com/ajeetdsouza/zoxide) learns the directories you
visit. It ranks frequent and recent visits higher. The database starts
empty on a new PC, so visit a few directories with `cd` first.

## Daily use

| Command | Action |
| --- | --- |
| `z dot` | Jump to a known directory matching `dot`, such as `~/dotfiles` |
| `z proj api` | Match both fragments in order |
| `zi dot` | Pick a match interactively with [fzf](fzf.md) |
| `z -` | Return to the previous directory |
| `z` | Go home |
| `zoxide query -l` | List tracked directories in rank order |

A single argument that already names a directory takes precedence over a
database match. The regular `cd` command and the `..` and `...` shortcuts
still work.

## How the shells load it

The [CLI installer](README.md) installs zoxide in `~/.local/bin` on Linux
and through Scoop on Windows.

- [zsh](../zsh/.zshrc) runs `zoxide init zsh` when the shell starts.
  Its directory-change hook records visits.
- [PowerShell](../pwsh/profile.ps1) loads the output of
  `zoxide init powershell` from `zoxide_init.ps1` in the user's temporary
  directory. The prompt hook records a visit when the directory changes.
  The cache saves starting zoxide to generate that script in each new pane.

## Troubleshooting

If `z` is missing, run `zoxide --version`, then open a fresh shell with the
appropriate [profile](shell-editing.md) loaded. On Windows,
`.\cli\install.ps1 update` invalidates the cached script after updating
the tools. To check a match without changing directories, use
`zoxide query dot`.

---

[All guides](../README.md#guides)
