#!/usr/bin/env bash
# keyd (system-level key remapper) built from source, with keyd/default.conf pushed live.
# See keyd/README.md.
#
#   ./keyd/install.sh           build keyd if missing, sync the config (default)
#   ./keyd/install.sh update    pull + rebuild keyd, sync the config
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/setup/lib.sh"

# keyd remaps at the evdev layer, so it works under any compositor, X11 and the TTY.
# Not packaged for Pop!_OS 24.04, so build from source.
build_keyd() {
  if [ "${DOTFILES_APT_READY:-}" != 1 ]; then keep_sudo_fresh; fi
  refresh_apt
  sudo apt-get install --no-remove -y build-essential git
  local src="${SRC_DIR:-$HOME/src}/keyd"
  if [ -d "$src/.git" ]; then
    case "$(git -C "$src" remote get-url origin)" in
      https://github.com/rvaiya/keyd|https://github.com/rvaiya/keyd.git) ;;
      *) die "Unrelated checkout at $src. Choose another SRC_DIR for keyd." ;;
    esac
    git -C "$src" pull --ff-only
  else
    git clone https://github.com/rvaiya/keyd "$src"
  fi
  ( cd "$src" && make && sudo make install )
}

# /etc is root-owned and keyd starts at boot (before $HOME may be mounted), so the
# config is copied, not symlinked. Re-run this script after editing default.conf.
sync_config() {
  # keyd check prints its errors to stdout, so show them rather than exit silently.
  local out
  out="$(keyd check "$DOTFILES/keyd/default.conf")" || die "keyd rejected keyd/default.conf: $out"
  info "Installing keyd config…"
  if ! cmp -s "$DOTFILES/keyd/default.conf" /etc/keyd/default.conf; then
    sudo install -Dm644 --backup=numbered "$DOTFILES/keyd/default.conf" /etc/keyd/default.conf
  fi
  sudo systemctl enable keyd
  # Restart rather than `keyd reload`: keyd v2.6.0's reload frees configs without clearing
  # active_kbd, so a mouse click/scroll before the next keypress segfaults the daemon.
  sudo systemctl restart keyd
  info "keyd: CapsLock = Esc/Ctrl; Alt/Shift/Ctrl = composable one-shot; Right Ctrl = Super."
}

cmd_install() {
  if command -v keyd >/dev/null; then
    info "keyd already installed ($(keyd --version 2>/dev/null | head -1))"
  else
    info "Installing keyd (key remapper; needs sudo)…"; build_keyd
  fi
  sync_config
}

cmd_update() {
  info "Rebuilding keyd from the latest source (needs sudo)…"; build_keyd
  sync_config
}

usage() {
  cat <<'EOF'
usage: ./keyd/install.sh [command]
  install     build keyd if missing, push default.conf to /etc/keyd (default)
  update      pull + rebuild keyd, push default.conf
EOF
}

case "${1:-install}" in
  install) cmd_install ;;
  update)  cmd_update ;;
  help|-h|--help) usage ;;
  *) echo "unknown command: $1" >&2; echo >&2; usage >&2; exit 2 ;;
esac
