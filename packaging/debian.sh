#!/bin/bash

DEST_DIR=/tmp/gnome-shell-extension-nbfc.build

set -e

SOURCE="$(cd "$(dirname "$0")/.." && pwd)"

command -v apt-get >/dev/null || {
  echo "Not on a Debian family distro";
  exit 1
}

apt update

apt install -y \
  make \
  ruby \
  binutils

export PATH="$(ruby -r rubygems -e 'print Gem.user_dir')/bin:$PATH"

type fpm || {
  gem install --user-install fpm
}

VERSION=$("$SOURCE/get_version.sh")

cd "$SOURCE"

rm -rf "$DEST_DIR"

make -C "$SOURCE" install DESTDIR="$DEST_DIR"

rm -f "$SOURCE"/gnome-shell-extension-nbfc_*.deb

fpm -s dir -t deb \
  -n gnome-shell-extension-nbfc \
  -v "$VERSION" \
  -a all \
  --license "GPL-3.0-or-later" \
  --maintainer "Benjamin Abendroth (braph93@gmx.de)" \
  --description "GNOME Shell extension for NBFC-Linux" \
  --depends "gnome-shell" \
  --prefix / \
  -C "$DEST_DIR" \
  usr

apt install -y ./gnome-shell-extension-nbfc_*.deb