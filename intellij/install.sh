#!/usr/bin/env bash
# Links .ideavimrc. Config only: the JetBrains IDE and its IdeaVim plugin are yours.
#
#   ./intellij/install.sh [install|update]    both just (re)link the config
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/setup/lib.sh"

case "${1:-install}" in
  install|update) link "$DOTFILES/intellij/.ideavimrc" "$HOME/.ideavimrc" ;;
  help|-h|--help) echo "usage: ./intellij/install.sh [install|update]   (both link ~/.ideavimrc)" ;;
  *) echo "unknown command: $1" >&2; exit 2 ;;
esac
