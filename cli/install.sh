#!/usr/bin/env bash
# The command-line core on Linux: fzf, fd, ripgrep, bat (apt) and zoxide (its official
# installer, into ~/.local/bin), plus the base tools the other units lean on.
#
#   ./cli/install.sh           install (default; idempotent)
#   ./cli/install.sh update    upgrade them to the latest
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/setup/lib.sh"

APT=(git curl ca-certificates fzf fd-find ripgrep bat)

# Ubuntu renames two of them (fd→fdfind, bat→batcat), so put the real names on PATH.
link_command() {
  local target="$1" dst="$BIN/$2"
  # Leave existing binaries and links (including broken ones) alone.
  if command -v "$target" >/dev/null && [ ! -e "$dst" ] && [ ! -L "$dst" ]; then
    ln -sT "$(command -v "$target")" "$dst"
  fi
}

fetch_zoxide() {
  curl -fsSL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh \
    | sh -s -- --bin-dir "$BIN"
}

cmd_install() {
  mkdir -p "$BIN"
  info "Installing apt packages (needs sudo)…"
  refresh_apt
  sudo apt-get install --no-remove -y "${APT[@]}"
  link_command fdfind fd
  link_command batcat bat
  if command -v zoxide >/dev/null; then info "zoxide already installed ($(zoxide --version))"
  else info "Installing zoxide…"; fetch_zoxide; fi
}

cmd_update() {
  mkdir -p "$BIN"
  # --only-upgrade so update never pulls packages install left out.
  info "Upgrading apt packages (needs sudo)…"
  refresh_apt
  sudo apt-get install --no-remove --only-upgrade -y "${APT[@]}"
  link_command fdfind fd
  link_command batcat bat
  info "Upgrading zoxide…"; fetch_zoxide
}

usage() {
  cat <<'EOF'
usage: ./cli/install.sh [command]
  install     install fzf, fd, ripgrep, bat, zoxide (default; idempotent)
  update      upgrade them to the latest
EOF
}

case "${1:-install}" in
  install) cmd_install ;;
  update)  cmd_update ;;
  help|-h|--help) usage ;;
  *) echo "unknown command: $1" >&2; echo >&2; usage >&2; exit 2 ;;
esac
