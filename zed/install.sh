#!/usr/bin/env bash
# Links Zed's settings, keymap and agent rules. Config only: install Zed yourself
# (README.md has the pointer); it self-updates.
#
#   ./zed/install.sh [install|update]    both just (re)link the config
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/setup/lib.sh"

link_all() {
  local f
  for f in settings.json keymap.json AGENTS.md; do
    link "$DOTFILES/zed/$f" "$HOME/.config/zed/$f"
  done
}

case "${1:-install}" in
  install|update) link_all ;;
  help|-h|--help) echo "usage: ./zed/install.sh [install|update]   (both link ~/.config/zed/{settings.json,keymap.json,AGENTS.md})" ;;
  *) echo "unknown command: $1" >&2; exit 2 ;;
esac
