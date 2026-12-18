# Zed

[Zed](https://zed.dev) uses Vim mode, its default theme, split diffs and
Markdown preview. The project, outline, collaboration and Git panels dock
on the left. The terminal and agent dock on the right.

## Install and update

Install Zed from the [Linux instructions](https://zed.dev/docs/linux) or
run `winget install -e --id ZedIndustries.Zed` on Windows. From the repo root,
run [`./zed/install.sh`](install.sh) or [`.\zed\install.ps1`](install.ps1).
Both `install` and `update` link the following files. Zed handles app updates.

| File | Purpose |
| --- | --- |
| [settings.json](settings.json) | Editor preferences, panel placement, preview and agent configuration |
| [keymap.json](keymap.json) | Custom shortcuts added to Zed's built-in bindings |
| [AGENTS.md](AGENTS.md) | Instructions for the agent |

The destination is `~/.config/zed/` on Linux or `%APPDATA%\Zed\` on Windows.
Edit the JSONC files directly to preserve their comments. Linked settings
and keybindings reload on save. See [Windows link behavior](../setup/README.md#config-paths)
if the installer copied the files.

## Keybindings

| Context | Keys | Action |
| --- | --- | --- |
| Vim control modes | `Ctrl+h/j/k/l` | Focus the pane to the left, below, above or right |
| Normal | `gi` | Go to implementation |
| Normal | `gr` | Find all references |
| Visual | `Space a q` | Add the selection to the agent thread and type a question |
| Visual | `Space a e` | Send the selection to the agent with an explanation request |
| Markdown normal mode or preview | `Space m t` | Switch between source and preview |

The Vim bindings yield to an open menu. The custom `gr` mapping takes
precedence over longer commands beginning with `gr`. The keymap comments
list alternate shortcuts for rename and code actions.

## Editor and agent settings

- Markdown files open in preview with a maximum content width of 1,100 px.
  Use `Space m t` to start editing.
- Format on save is off. The which-key hint delay is 400 ms.
- The agent starts in the `ask` profile. The registry entries in
  `agent_servers` are editor integrations. The installers only link the
  configuration.

See Zed's [settings reference](https://zed.dev/docs/reference/all-settings),
[Vim guide](https://zed.dev/docs/vim) and [keybinding guide](https://zed.dev/docs/key-bindings).

---

[All guides](../README.md#guides)
