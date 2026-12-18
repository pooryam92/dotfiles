# Git worktrees in VS Code

A worktree gives another branch its own checkout. For example, keep your
current edits in `~/code/myrepo` and open a review branch in
`~/code/myrepo.wt/review`. Keeping the two folders side by side keeps
searches and file watchers in one checkout from traversing the other.

## Shortcuts

The [VS Code settings](settings.json) enable `git.detectWorktrees`.
The following shortcuts use [VSCodeVim](README.md#keybindings) in normal
mode. Press Space, then each letter in order.

| Keys | VS Code command | Action |
| --- | --- | --- |
| `Space g n` | `git.createWorktree` | Choose a branch and location |
| `Space g w` | `git.openWorktree` | Open a worktree in the current window |
| `Space g W` | `git.openWorktreeInNewWindow` | Open a worktree in another window |

To remove a worktree, use **Git: Delete Worktree** in the command palette
after checking for unsaved and uncommitted changes. This setup leaves
`git.deleteWorktree` unbound.

## What carries over

- VS Code's `git.worktreeIncludeFiles` lists `.env` and `.env.local` for
  copying into a new worktree. Check that those local values are appropriate
  for the branch. A plain `git worktree add` does not apply VS Code settings.
- Install dependencies in the new worktree. The copy list excludes
  `node_modules` and `.venv`.
- Both [zsh](../zsh/.zshrc) and [PowerShell](../pwsh/profile.ps1) follow
  the worktree's `.git` file to its own `HEAD`, so the prompt shows the
  checked-out branch.

If worktrees or shortcuts are missing, check the [live user settings](README.md#how-its-wired-in-this-repo).
An existing settings file is preserved on install.

---

[All guides](../README.md#guides)
