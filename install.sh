#!/usr/bin/env bash
# Dotfiles front door for Pop!_OS / Ubuntu: runs every Linux unit's install.sh, in order,
# with the same command. Each unit also works alone (./zed/install.sh).
#
#   ./install.sh              install everything (default; idempotent)
#   ./install.sh update       upgrade every managed tool to its latest release
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/setup/lib.sh"

# cli first: it brings git/curl that later units rely on.
UNITS=(cli zsh nvim wezterm zed intellij vscode keyd)

usage() {
  cat <<EOF
usage: ./install.sh [command]
  install     install the command-line core + link every config (default; idempotent)
  update      upgrade every managed tool to its latest release

Units, in order: ${UNITS[*]}
Run one alone with ./<unit>/install.sh [install|update|help].
EOF
}

run_all() {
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
  help|-h|--help) usage ;;
  *) echo "unknown command: $1" >&2; echo >&2; usage >&2; exit 2 ;;
esac
