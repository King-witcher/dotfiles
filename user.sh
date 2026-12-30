#!/bin/sh
set -eu

# --personal: also install development tools, not meant for servers
case ${1:-} in
  --personal) PERSONAL=yes ;;
  "")         PERSONAL=no ;;
  *) echo "usage: $0 [--personal]" >&2; exit 1 ;;
esac

DOTFILES=$(cd "$(dirname "$0")" && pwd)

# link <file>: symlinks home/<file> to ~/<file>, backing up what is there
link() {
  src="$DOTFILES/home/$1"
  dst="$HOME/$1"

  [ "$(readlink "$dst")" = "$src" ] && return

  if [ -e "$dst" ] || [ -L "$dst" ]; then
    backup="$dst.bak.$(date +%Y%m%d%H%M%S)"
    echo "[dotfile] backing up $dst to $backup"
    mv "$dst" "$backup"
  fi

  echo "[dotfile] linking $dst"
  ln -s "$src" "$dst"
}

link .zshrc
link .zshrc.d

install_rust() {
  if [ -x ~/.cargo/bin/rustup ]; then return; fi
  command -v rustup-init >/dev/null \
  || { echo "[dotfile] rustup-init not found, run system.sh --personal first" >&2; exit 1; }
  echo "[dotfile] installing rust"
  rustup-init -y --no-modify-path
}

install_bun() {
  if [ -x ~/.bun/bin/bun ]; then return; fi
  echo "[dotfile] installing bun"
  installer=$(curl -fsSL https://bun.sh/install)
  # SHELL=/bin/sh keeps the installer from editing .zshrc
  SHELL=/bin/sh bash -c "$installer"
}

if [ "$PERSONAL" = yes ]; then
  install_rust
  # no FreeBSD build, and macOS gets it from Homebrew
  if [ "$(uname -s)" = Linux ]; then install_bun; fi
fi

# /etc/shells lists the shells chsh accepts
case ${SHELL:-} in
  */zsh) ;;
  *)
    zsh=$(grep '/zsh$' /etc/shells | head -n 1)
    [ -n "$zsh" ] || { echo "[dotfile] zsh not installed, run system.sh first" >&2; exit 1; }
    echo "[dotfile] setting default shell to $zsh"
    chsh -s "$zsh"
    ;;
esac
