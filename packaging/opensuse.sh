#!/bin/bash

DEST_DIR=/tmp/gnome-shell-extension-nbfc.build

set -e

SOURCE="$(cd "$(dirname "$0")/.." && pwd)"

grep -i suse /etc/os-release || {
  echo "Not on Open Suse";
  exit 1
}

zypper -n --gpg-auto-import-keys install --no-recommends \
  ruby \
  rpm-build

export PATH="$(ruby -r rubygems -e 'print Gem.user_dir')/bin:$PATH"

type fpm || {
  gem install --user-install fpm
}

VERSION=$("$SOURCE/get_version.sh")

cd "$SOURCE"

rm -rf "$DEST_DIR"

mkdir -p "$DEST_DIR/usr/share/gnome-shell/extensions/nbfc-linux@localhost"

cp "$SOURCE/metadata.json" \
   "$SOURCE/extension.js" \
   "$SOURCE/service.js" \
   "$SOURCE/README.md" \
   "$SOURCE/LICENSE" \
   "$DEST_DIR/usr/share/gnome-shell/extensions/nbfc-linux@localhost"

fpm -s dir -t rpm \
  -n gnome-shell-extension-nbfc \
  -v "$VERSION" \
  -a noarch \
  --license "GPL-3.0-or-later" \
  --maintainer "Benjamin Abendroth (braph93@gmx.de)" \
  --description "GNOME Shell extension for NBFC-Linux fan control" \
  --depends "gnome-shell" \
  --prefix / \
  -C "$DEST_DIR" \
  usr

zypper -n install --allow-unsigned-rpm ./gnome-shell-extension-nbfc-*.rpm