#!/bin/bash

set -e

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

rm -rf /tmp/gnome-shell-extension-nbfc

runuser -u nobody -- git clone "$REPO" /tmp/gnome-shell-extension-nbfc

cd /tmp/gnome-shell-extension-nbfc/pkgbuilds/gnome-shell-extension-nbfc-git

runuser -u nobody -- makepkg -d

PKG=$(ls | grep pkg.tar.zst | grep -v debug)

rm -rf "$OUT_DIR"

mkdir -p "$OUT_DIR"

cp "$PKG" "$OUT_DIR/"

pacman -U --noconfirm "$OUT_DIR/$PKG"
