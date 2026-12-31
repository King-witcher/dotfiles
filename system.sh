#!/bin/sh
set -eu

# Homebrew refuses to run as root, everything else needs it
case $(uname -s)-$(id -u) in
  Darwin-0)     echo "[dotfile] must not be root on macOS" >&2; exit 1 ;;
  Darwin-*|*-0) ;;
  *)            echo "[dotfile] must be root" >&2; exit 1 ;;
esac

# packages with the same name on every system
COMMON="tmux htop bat gh cowsay sl cmatrix asciiquarium"
COMMON_PERSONAL="cmake"

# --personal: also install development tools and databases, not meant for servers
case ${1:-} in
  --personal) PERSONAL=yes; COMMON="$COMMON $COMMON_PERSONAL" ;;
  "")         PERSONAL=no ;;
  *) echo "usage: $0 [--personal]" >&2; exit 1 ;;
esac

# freebsd_enable <service>: starts it now and on every boot
freebsd_enable() {
  sysrc "$1_enable=YES"
  service "$1" status || service "$1" start
}

freebsd() {
  PACKAGES="$COMMON zsh git vim doas dbus"
  if [ "$PERSONAL" = yes ]; then
    PACKAGES="$PACKAGES sdl3 rustup-init node npm"
    PACKAGES="$PACKAGES postgresql18-server postgresql18-pgvector redis"
  fi

  echo "[dotfile] installing packages"
  pkg install -y $PACKAGES

  echo "[dotfile] setting up procfs"
  grep --quiet --extended-regexp '^[^#]*[[:space:]]/proc[[:space:]]' /etc/fstab \
  || printf 'proc\t/proc\tprocfs\trw\t0\t0\n' >> /etc/fstab
  [ -e /proc/curproc ] || mount /proc

  echo "[dotfile] setting up dbus"
  freebsd_enable dbus

  if [ ! -e /usr/local/etc/doas.conf ]; then
    echo "[dotfile] setting up doas"
    # the last matching rule wins
    cat > /usr/local/etc/doas.conf <<EOF
permit :wheel
permit nopass :wheel as root cmd shutdown
permit nopass :wheel as root cmd poweroff
permit nopass :wheel as root cmd reboot
permit nopass :wheel as root cmd halt
EOF
    chmod 600 /usr/local/etc/doas.conf
  fi

  if [ "$PERSONAL" = yes ]; then
    echo "[dotfile] setting up databases"
    [ -e /var/db/postgres/data18/PG_VERSION ] || service postgresql oneinitdb
    freebsd_enable postgresql
    freebsd_enable redis
  fi
}

fedora() {
  PACKAGES="$COMMON zsh git vim-enhanced util-linux fortune-mod"
  if [ "$PERSONAL" = yes ]; then
    PACKAGES="$PACKAGES gcc gcc-c++ SDL3-devel rustup unzip"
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

# zsh, git and vim already come with macOS
macos() {
  if ! command -v brew >/dev/null; then
    echo "[dotfile] installing Homebrew"
    installer=$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)
    /bin/bash -c "$installer"
    PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
  fi

  echo "[dotfile] installing packages"
  export HOMEBREW_NO_INSTALL_UPGRADE=1
  brew install $COMMON fortune
  if [ "$PERSONAL" = yes ]; then
    brew bundle install --no-upgrade --file="$(dirname "$0")/Brewfile"
  fi
}

case $(uname -s) in
  FreeBSD) OS=freebsd ;;
  Darwin)  OS=macos ;;
  Linux)   OS=$(. /etc/os-release && echo "$ID") ;;
  *)       OS=$(uname -s) ;;
esac

case $OS in
  freebsd) freebsd;;
  fedora) fedora;;
  macos) macos;;
  *) echo "[dotfile] not supported OS" >&2; exit 1;;
esac
