#!/usr/bin/env bash
# Dotfiles front door for Pop!_OS / Ubuntu: links every config, then runs the units that
# install software. Each unit also works alone (./nvim/install.sh).
#
#   ./install.sh              link configs + install everything (default; idempotent)
#   ./install.sh update       relink + upgrade every managed tool to its latest release
#   ./install.sh link         only (re)link the configs: no sudo, no packages
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/setup/lib.sh"

# cli first: it brings git/curl that later units rely on.
UNITS=(cli zsh nvim vscode keyd)

# Every plain config link: repo path, then target. Configs that need more than a symlink
# stay with their unit: vscode seeds settings.json once, keyd copies into /etc as root.
link_all() {
  local f
  link "$DOTFILES/zsh/.zshrc"               "$HOME/.zshrc"
  link "$DOTFILES/nvim"                     "$HOME/.config/nvim"
  link "$DOTFILES/wezterm/wezterm.lua"      "$HOME/.config/wezterm/wezterm.lua"
  for f in settings.json keymap.json; do
    link "$DOTFILES/zed/$f"                 "$HOME/.config/zed/$f"
  done
  link "$DOTFILES/intellij/.ideavimrc"      "$HOME/.ideavimrc"
  link "$DOTFILES/vscode/keybindings.json"  "$HOME/.config/Code/User/keybindings.json"
}

usage() {
  cat <<EOF
usage: ./install.sh [command]
  install     link every config, install the command-line core (default; idempotent)
  update      relink, upgrade every managed tool to its latest release
  link        only (re)link the configs

Units, in order after the links: ${UNITS[*]}
Run one alone with ./<unit>/install.sh [install|update|help].
EOF
}

run_all() {
  info "Linking configs…"
  link_all
  keep_sudo_fresh   # one password prompt for the whole run
  refresh_apt
  export DOTFILES_APT_READY=1
  local unit
  for unit in "${UNITS[@]}"; do
    info "[$unit] $1"
    bash "$DOTFILES/$unit/install.sh" "$1"
  done
  info "Done. Open WezTerm (or run 'exec zsh') to start using the setup."
}

case "${1:-install}" in
  install|update) run_all "${1:-install}" ;;
  link) link_all; info "Configs linked." ;;
  help|-h|--help) usage ;;
  *) echo "unknown command: $1" >&2; echo >&2; usage >&2; exit 2 ;;
esac
