#!/usr/bin/env bash
# zsh + its two plugins (apt), ~/.zshrc linked into the repo, and zsh as the login shell.
#
#   ./zsh/install.sh           install (default; idempotent)
#   ./zsh/install.sh update    upgrade the apt packages, relink
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/setup/lib.sh"

APT=(zsh zsh-autosuggestions zsh-syntax-highlighting)

set_login_shell() {
  local zsh_path current
  zsh_path="$(command -v zsh)"
  grep -qxF "$zsh_path" /etc/shells || echo "$zsh_path" | sudo tee -a /etc/shells >/dev/null
  current="$(getent passwd "$USER" | cut -d: -f7)"
  if [ "$current" != "$zsh_path" ]; then
    info "Setting default shell to zsh (may prompt for password)…"
    chsh -s "$zsh_path" || warn "chsh failed; run: chsh -s $zsh_path"
  fi
}

cmd_install() {
  info "Installing zsh (needs sudo)…"
  refresh_apt
  sudo apt-get install --no-remove -y "${APT[@]}"
  mkdir -p "$HOME/.cache"
  link "$DOTFILES/zsh/.zshrc" "$HOME/.zshrc"
  set_login_shell
}

cmd_update() {
  info "Upgrading zsh (needs sudo)…"
  refresh_apt
  sudo apt-get install --no-remove --only-upgrade -y "${APT[@]}"
  mkdir -p "$HOME/.cache"
  link "$DOTFILES/zsh/.zshrc" "$HOME/.zshrc"
}

usage() {
  cat <<'EOF'
usage: ./zsh/install.sh [command]
  install     install zsh + plugins, link ~/.zshrc, make zsh the login shell (default)
  update      upgrade zsh + plugins, relink ~/.zshrc
EOF
}

case "${1:-install}" in
  install) cmd_install ;;
  update)  cmd_update ;;
  help|-h|--help) usage ;;
  *) echo "unknown command: $1" >&2; echo >&2; usage >&2; exit 2 ;;
esac
