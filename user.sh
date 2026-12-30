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
