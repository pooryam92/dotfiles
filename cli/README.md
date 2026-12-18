# Command-line tools

[Search files and history](fzf.md) · [Jump between directories](zoxide.md)

| Tool | What it does |
| --- | --- |
| [fzf](https://github.com/junegunn/fzf) | Picks a file or directory in both shells and searches history in zsh |
| [fd](https://github.com/sharkdp/fd) | Finds names and supplies candidates to fzf |
| [ripgrep](https://github.com/BurntSushi/ripgrep) | Searches file contents with `rg` |
| [bat](https://github.com/sharkdp/bat) | Shows highlighted previews in the file picker |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | Ranks visited directories for `z` and `zi` |

## Install and update

Run from the repo root. The [zsh](../zsh/README.md) and
[PowerShell](../pwsh/README.md) profiles provide the shortcuts. Open a new
shell after installing so the profile can find the tools.

| Platform | Install | Update |
| --- | --- | --- |
| Linux | `./cli/install.sh` | `./cli/install.sh update` |
| Windows | `.\cli\install.ps1` | `.\cli\install.ps1 update` |

- **Linux** uses apt for fzf, fd, ripgrep, bat, Git, curl and CA certificates.
  [install.sh](install.sh) links `fdfind` and `batcat` as `fd` and `bat` in
  `~/.local/bin` when those names are free. The official zoxide installer
  writes to the same directory.
- **Windows** uses Scoop's `main` bucket for the five tools.
  [install.ps1](install.ps1) clears the profile's cached zoxide initialization
  after a successful update. The next shell regenerates it.

## Check the installation

Run `fd -e md` in the repo to list Markdown files. Try `rg keep_sudo_fresh`
to find uses of the shared Linux helper, then `bat setup/lib.sh` to read it.
If the commands work but the shortcuts do nothing, check the
[shell bindings](shell-editing.md).

---

[All guides](../README.md#guides)
