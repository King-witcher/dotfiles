#!/bin/sh
set -eu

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
