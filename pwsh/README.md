# PowerShell 7

[profile.ps1](profile.ps1) is the Windows counterpart of
[`zsh/.zshrc`](../zsh/.zshrc). It sets `$env:EDITOR` to `nvim`, configures
PSReadLine, draws the prompt and loads the search and navigation shortcuts.

## Install and update

For a new PC, follow [Windows setup](../setup/windows.md). To run only this
installer, use a regular **Windows PowerShell 5.1** window in the repo root.

```powershell
powershell -ExecutionPolicy Bypass -File pwsh\install.ps1
```

[install.ps1](install.ps1) sets `RemoteSigned` for the current user, installs
Scoop if missing and installs PowerShell 7. The root installer then asks
`pwsh` for the user's all-hosts profile path and links the profile there.
This accounts for a redirected Documents folder. Run `.\install.ps1 link`
to link only the configs.

To upgrade PowerShell itself, close running `pwsh` sessions and run the
following from Windows PowerShell 5.1.

```powershell
powershell -ExecutionPolicy Bypass -File pwsh\install.ps1 update
```

If a `pwsh` process is running, the installer skips the upgrade. The update
command requires an existing Scoop install.

## Check the profile

Open PowerShell 7 and inspect the file that the installer targets.

```powershell
$PSVersionTable.PSVersion
Get-Item -LiteralPath $PROFILE.CurrentUserAllHosts
Get-PSReadLineKeyHandler -Chord Ctrl+t, Alt+c
```

`$PROFILE` alone refers to the current host's profile. This repo uses
`$PROFILE.CurrentUserAllHosts`. Open a new PowerShell 7 session after edits
so the profile and [zoxide hook](../cli/zoxide.md) load together. If the
installer reported a copy, rerun it to apply changes or enable Developer
Mode for live links.

## What's in the profile

- **Prompt** — directory and Git branch on the first line, then a green or
  red `>`. The prompt reads `.git/HEAD` directly and follows worktree pointers.
- **[Line editing](../cli/shell-editing.md)** — Emacs mode, inline history
  predictions, prefix search with the arrow keys and menu completion with Tab.
  The history limit is 50,000 entries.
- **[File and directory pickers](../cli/fzf.md)** — `Ctrl+T` inserts a path
  and `Alt+C` changes directory. These handlers invoke fzf on demand.
  `Ctrl+R` uses PSReadLine's history search.
- **Directory shortcuts** — `ll` lists details and `la` lists names. Both
  include hidden items. `..` and `...` move up one or two directories.
- **Terminal** — [WezTerm](../wezterm/README.md) starts `pwsh -NoLogo`
  and manages tabs and panes.

---

[All guides](../README.md#guides)
