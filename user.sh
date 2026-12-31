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

  # Homebrew has no rustup-init
  if [ "$(uname -s)" = Darwin ]; then
    echo "[dotfile] installing rust"
    installer=$(curl -fsSL https://sh.rustup.rs)
    sh -c "$installer" sh -y --no-modify-path
    return
  fi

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

install_node() {
  export NVM_DIR=~/.nvm
  if [ -d ~/.nvm/versions/node ]; then return; fi

  if [ "$(uname -s)" = Darwin ]; then
    nvm=/opt/homebrew/opt/nvm/nvm.sh
  else
    nvm=~/.nvm/nvm.sh
    if [ ! -e "$nvm" ]; then
      echo "[dotfile] installing nvm"
      git clone --quiet --depth 1 --branch v0.42.0 -c advice.detachedHead=false \
        https://github.com/nvm-sh/nvm.git ~/.nvm
    fi
  fi

  echo "[dotfile] installing node"
  mkdir -p ~/.nvm
  bash -c '. "$0" --no-use && nvm install --lts' "$nvm"
}

# On FreeBSD, node comes from system.sh and bun has no build.
# On macOS, bun comes from the Brewfile.
if [ "$PERSONAL" = yes ]; then
  install_rust
  case $(uname -s) in
    Linux)  install_node; install_bun ;;
    Darwin) install_node ;;
  esac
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
