#!/bin/sh
set -eu

[ "$(id -u)" -eq 0 ] || { echo "[dotfile] must be root" >&2; exit 1; }

# --personal: also install development tools and databases, not meant for servers
case ${1:-} in
  --personal) PERSONAL=yes ;;
  "")         PERSONAL=no ;;
  *) echo "usage: $0 [--personal]" >&2; exit 1 ;;
esac

freebsd() {
  PACKAGES="doas zsh git vim tmux htop bat gh"
  PACKAGES="$PACKAGES cowsay sl cmatrix asciiquarium"
  if [ "$PERSONAL" = yes ]; then
    PACKAGES="$PACKAGES cmake sdl3 rustup-init"
    PACKAGES="$PACKAGES postgresql18-server postgresql18-pgvector redis"
  fi

  echo "[dotfile] installing packages"
  pkg install -y $PACKAGES

  echo "[dotfile] setting up procfs"
  grep --quiet --extended-regexp '^[^#]*[[:space:]]/proc[[:space:]]' /etc/fstab \
  || printf 'proc\t/proc\tprocfs\trw\t0\t0\n' >> /etc/fstab
  [ -e /proc/curproc ] || mount /proc

  if [ "$PERSONAL" = yes ]; then
    echo "[dotfile] setting up databases"
    sysrc postgresql_enable=YES redis_enable=YES
    [ -e /var/db/postgres/data18/PG_VERSION ] || service postgresql initdb
    service postgresql status || service postgresql start
    service redis status || service redis start
  fi
}

fedora() {
  PACKAGES="util-linux zsh git vim-enhanced tmux htop bat gh"
  PACKAGES="$PACKAGES cowsay sl cmatrix asciiquarium fortune-mod"
  if [ "$PERSONAL" = yes ]; then
    PACKAGES="$PACKAGES gcc gcc-c++ cmake SDL3-devel rustup unzip"
    PACKAGES="$PACKAGES postgresql-server pgvector valkey valkey-compat-redis"
  fi

  echo "[dotfile] setting up RPM Fusion"
  FUSION=https://mirrors.rpmfusion.org
  VERSION=$(rpm -E %fedora)
  dnf install -y \
    "$FUSION/free/fedora/rpmfusion-free-release-$VERSION.noarch.rpm" \
    "$FUSION/nonfree/fedora/rpmfusion-nonfree-release-$VERSION.noarch.rpm"

  echo "[dotfile] installing packages"
  dnf install -y $PACKAGES

  if [ "$PERSONAL" = yes ]; then
    echo "[dotfile] setting up databases"
    [ -e /var/lib/pgsql/data/PG_VERSION ] || postgresql-setup --initdb
    systemctl enable --now postgresql valkey
  fi
}

case $(uname -s) in
  FreeBSD) OS=freebsd ;;
  Linux)   OS=$(. /etc/os-release && echo "$ID") ;;
  *)       OS=$(uname -s) ;;
esac

case $OS in
  freebsd) freebsd;;
  fedora) fedora;;
  *) echo "[dotfile] not supported OS" >&2; exit 1;;
esac
