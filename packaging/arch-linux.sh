#!/bin/bash

set -e

cd "$(dirname "$0")"

REPO=https://github.com/nbfc-linux/gnome-shell-extension-nbfc
OUT_DIR="/root/$(basename "$0" .sh)/packages"

osr=/etc/os-release; [ -r "$osr" ] || osr=/usr/lib/os-release
[ -r "$osr" ] || { echo "Unsupported OS"; exit 1; }
. "$osr"
case " ${ID:-} ${ID_LIKE:-} " in
  *arch*) ;;
  *) echo "Not on arch"; exit 1 ;;
esac

pacman -Sy

pacman -S --noconfirm --needed \
  git \
  base-devel

# With an argument, build that source tree instead of cloning from GitHub.
if [ $# -ge 1 ]; then
  [ -d "$1" ] || { echo "Not a directory: $1"; exit 1; }
  SRC="$1"
  # makepkg runs as nobody and fetches the PKGBUILD's git+ source itself, so
  # hand it the local tree via git+file:// and let nobody own it. Note that
  # git only sees the tree's committed HEAD, not uncommitted changes.
  chown -R nobody "$SRC"
  sed -i "s|git+\${url}\.git|git+file://$SRC|" "$SRC/pkgbuilds/gnome-shell-extension-nbfc-git/PKGBUILD"
else
  rm -rf /tmp/gnome-shell-extension-nbfc
  runuser -u nobody -- git clone "$REPO" /tmp/gnome-shell-extension-nbfc
  SRC=/tmp/gnome-shell-extension-nbfc
fi

cd "$SRC/pkgbuilds/gnome-shell-extension-nbfc-git"

runuser -u nobody -- makepkg -d

PKG=$(ls | grep pkg.tar.zst | grep -v debug)

rm -rf "$OUT_DIR"

mkdir -p "$OUT_DIR"

cp "$PKG" "$OUT_DIR/"

pacman -U --noconfirm "$OUT_DIR/$PKG"

test -f /usr/share/gnome-shell/extensions/nbfc-linux@localhost/metadata.json
