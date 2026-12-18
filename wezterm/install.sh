#!/usr/bin/env bash
# Links wezterm.lua. Config only: install WezTerm yourself (README.md has the pointers);
# it updates through its apt repo.
#
#   ./wezterm/install.sh [install|update]    both just (re)link the config
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/setup/lib.sh"

case "${1:-install}" in
  install|update) link "$DOTFILES/wezterm/wezterm.lua" "$HOME/.config/wezterm/wezterm.lua" ;;
  help|-h|--help) echo "usage: ./wezterm/install.sh [install|update]   (both link ~/.config/wezterm/wezterm.lua)" ;;
  *) echo "unknown command: $1" >&2; exit 2 ;;
esac
