#!/usr/bin/env bash
# Links keybindings.json, seeds settings.json and installs the extensions in
# extensions.txt. Config only: install VS Code yourself (README.md has the pointer).
#
#   ./vscode/install.sh           link + copy the config, install extensions (default)
#   ./vscode/install.sh update    relink keybindings, re-apply extensions.txt
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/setup/lib.sh"

USER_DIR="$HOME/.config/Code/User"

# One id per line in extensions.txt (trailing `# comments` allowed). --force makes
# --install-extension idempotent, so this runs on install and update alike.
install_extensions() {
  command -v code >/dev/null || { warn "'code' not on PATH; skipping extensions (install VS Code, then re-run)"; return; }
  local line ext
  while read -r line || [ -n "$line" ]; do
    ext="${line%%#*}"
    ext="$(printf '%s' "$ext" | tr -d '[:space:]')"
    [ -z "$ext" ] && continue
    info "Installing VS Code extension $ext…"
    code --install-extension "$ext" --force </dev/null \
      || warn "could not install $ext; install it from the Extensions view"
  done < "$DOTFILES/vscode/extensions.txt"
}

case "${1:-install}" in
  install)
    link "$DOTFILES/vscode/keybindings.json" "$USER_DIR/keybindings.json"
    copy_config "$DOTFILES/vscode/settings.json" "$USER_DIR/settings.json"
    install_extensions ;;
  update)
    link "$DOTFILES/vscode/keybindings.json" "$USER_DIR/keybindings.json"
    install_extensions ;;
  help|-h|--help)
    echo "usage: ./vscode/install.sh [install|update]"
    echo "  install   link keybindings.json, seed settings.json only if missing, install extensions"
    echo "  update    relink keybindings.json, re-apply extensions.txt" ;;
  *) echo "unknown command: $1" >&2; exit 2 ;;
esac
