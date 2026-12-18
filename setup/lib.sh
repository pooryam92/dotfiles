#!/usr/bin/env bash
# Shared helpers for every unit's install.sh — sourced, never run directly: logging,
# paths, the link/copy helpers and the sudo keepalive. Per-tool steps live in the units.

LIBDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"   # …/setup
DOTFILES="$(dirname "$LIBDIR")"                           # repo root
BIN="$HOME/.local/bin"

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!! \033[0m %s\n' "$*"; }
die()  { printf '\033[1;31mxx \033[0m %s\n' "$*" >&2; exit 1; }

# A long run (the full install, keyd's source build) can outlast sudo's timeout and
# surprise-prompt mid-run, so authenticate once and keep the timestamp fresh. Call early.
keep_sudo_fresh() {
  sudo -v || return 1
  local main_pid=$$
  ( while kill -0 "$main_pid" 2>/dev/null; do sudo -n true; sleep 60; done ) 2>/dev/null &
}

# A full run refreshes once. Standalone units refresh their own package index.
refresh_apt() {
  if [ "${DOTFILES_APT_READY:-}" != 1 ]; then sudo apt-get update -y; fi
}

# --- config links ----------------------------------------------------------
link() {
  local src="$1" dst="$2" backup
  [ -e "$src" ] || { warn "source missing, skipping: $src"; return; }
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then return 0; fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    backup="$dst.bak.$(date +%s%N)"
    mv -T "$dst" "$backup"
    warn "backed up existing $dst -> $backup"
  fi
  ln -sT "$src" "$dst"
  info "linked $dst -> $src"
}

# VS Code owns its settings after the initial copy.
copy_config() {
  local src="$1" dst="$2"
  [ -e "$src" ] || { warn "source missing, skipping: $src"; return; }
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    info "kept existing $dst (move it aside and re-run to re-seed)"
    return
  fi
  mkdir -p "$(dirname "$dst")"
  cp "$src" "$dst"
  info "seeded $dst <- $src"
}
