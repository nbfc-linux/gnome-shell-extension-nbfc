#!/bin/bash

DEST_DIR=/tmp/gnome-shell-extension-nbfc.build

set -e

SOURCE="$(cd "$(dirname "$0")/.." && pwd)"

cat /etc/fedora-release || {
  echo "Not on fedora";
  exit 1
}

dnf install -y \
  make \
  ruby \
  rpm-build

export PATH="$(ruby -r rubygems -e 'print Gem.user_dir')/bin:$PATH"

type fpm || {
  gem install --user-install fpm
}

VERSION=$("$SOURCE/get_version.sh")

cd "$SOURCE"

rm -rf "$DEST_DIR"

make -C "$SOURCE" install DESTDIR="$DEST_DIR"

rm -f "$SOURCE"/gnome-shell-extension-nbfc-*.rpm

fpm -s dir -t rpm \
  -n gnome-shell-extension-nbfc \
  -v "$VERSION" \
  -a noarch \
  --license "GPL-3.0-or-later" \
  --maintainer "Benjamin Abendroth (braph93@gmx.de)" \
  --description "GNOME Shell extension for NBFC-Linux" \
  --depends "gnome-shell" \
  --prefix / \
  -C "$DEST_DIR" \
  usr

dnf install -y ./gnome-shell-extension-nbfc-*.rpm