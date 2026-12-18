#!/usr/bin/env bash
# Neovim (latest stable release, as a user binary) + wl-clipboard, and the config dir
# linked to ~/.config/nvim.
#
#   ./nvim/install.sh           install (default; idempotent)
#   ./nvim/install.sh update    re-fetch the latest Neovim, upgrade wl-clipboard, relink
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/setup/lib.sh"

# curl fetches the release, git is what vim.pack clones plugins with; wl-clipboard backs
# clipboard=unnamedplus on Wayland. Listed here too so the unit works run alone.
APT=(curl ca-certificates git wl-clipboard)

# The apt neovim (0.9.x) is too old for this config (needs 0.12+ / vim.pack), so install
# the latest stable release tarball under ~/.local/nvim.
fetch_nvim() (
  local nvim_arch stage dest="$HOME/.local/nvim"
  # Replace only a release we installed (marker, or the ~/.local/bin/nvim link older
  # versions of this script made). Never unpack into an unrelated directory.
  if [ -L "$dest" ] || { [ -e "$dest" ] && [ ! -f "$dest/.dotfiles-installed" ] \
       && [ "$(readlink "$BIN/nvim")" != "$dest/bin/nvim" ]; }; then
    warn "Existing Neovim directory $dest left unchanged."
    return
  fi
  if [ -e "$BIN/nvim" ] || [ -L "$BIN/nvim" ]; then
    if [ "$(readlink "$BIN/nvim")" != "$dest/bin/nvim" ]; then
      warn "Existing executable $BIN/nvim left unchanged."
      return
    fi
  fi
  case "$(dpkg --print-architecture)" in
    amd64) nvim_arch=x86_64 ;;
    arm64) nvim_arch=arm64 ;;
    *) warn "No Neovim build for this arch; skipping (see https://github.com/neovim/neovim/releases)"; return ;;
  esac
  mkdir -p "$BIN"
  stage="$(mktemp -d "$HOME/.local/nvim.XXXXXXXX")"
  trap 'rm -rf -- "$stage"' EXIT
  mkdir "$stage/new"
  curl -fL "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${nvim_arch}.tar.gz" \
    -o "$stage/nvim.tar.gz"
  tar -xzf "$stage/nvim.tar.gz" -C "$stage/new" --strip-components=1
  [ -x "$stage/new/bin/nvim" ] || die "Neovim release is missing bin/nvim"
  touch "$stage/new/.dotfiles-installed"
  if [ -d "$dest" ]; then mv "$dest" "$stage/previous"; fi
  if ! mv "$stage/new" "$dest"; then
    if [ -d "$stage/previous" ]; then trap - EXIT; mv "$stage/previous" "$dest"; fi
    die "Could not install Neovim"
  fi
  if [ ! -L "$BIN/nvim" ]; then ln -sT "$dest/bin/nvim" "$BIN/nvim"; fi
)

cmd_install() {
  info "Installing apt packages (needs sudo)…"
  refresh_apt
  sudo apt-get install --no-remove -y "${APT[@]}"
  # The regex accepts 0.12+ and any 1.x.
  if [ -x "$BIN/nvim" ] && "$BIN/nvim" --version | head -1 \
       | grep -qE 'v(0\.(1[2-9]|[2-9][0-9]|[0-9]{3,})|[1-9][0-9]*\.)'; then
    info "neovim already installed ($("$BIN/nvim" --version | head -1))"
  else
    info "Installing Neovim…"; fetch_nvim
  fi
  link "$DOTFILES/nvim" "$HOME/.config/nvim"
}

cmd_update() {
  info "Upgrading apt packages (needs sudo)…"
  refresh_apt
  sudo apt-get install --no-remove --only-upgrade -y "${APT[@]}"
  info "Upgrading Neovim…"; fetch_nvim
  link "$DOTFILES/nvim" "$HOME/.config/nvim"
}

usage() {
  cat <<'EOF'
usage: ./nvim/install.sh [command]
  install     install Neovim + wl-clipboard, link ~/.config/nvim (default; idempotent)
  update      re-fetch the latest Neovim, upgrade wl-clipboard, relink
EOF
}

case "${1:-install}" in
  install) cmd_install ;;
  update)  cmd_update ;;
  help|-h|--help) usage ;;
  *) echo "unknown command: $1" >&2; echo >&2; usage >&2; exit 2 ;;
esac
