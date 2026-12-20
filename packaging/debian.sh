#!/bin/bash

set -e

cd "$(dirname "$0")"
export DEBIAN_FRONTEND=noninteractive

REPO=https://github.com/nbfc-linux/gnome-shell-extension-nbfc
PROJECT=gnome-shell-extension-nbfc
SRC_DIR=/tmp/gnome-shell-extension-nbfc
OUT_DIR="/root/$(basename "$0" .sh)/packages"

osr=/etc/os-release; [ -r "$osr" ] || osr=/usr/lib/os-release
[ -r "$osr" ] || { echo "Unsupported OS"; exit 1; }
. "$osr"
case " ${ID:-} ${ID_LIKE:-} " in
  *debian*|*ubuntu*) ;;  # Mint 21: ID_LIKE=ubuntu without debian
  *) echo "Not on debian"; exit 1 ;;
esac

apt update

apt install -y --no-install-recommends \
  ca-certificates \
  git \
  make

# With an argument, build that source tree instead of cloning from GitHub.
if [ $# -ge 1 ]; then
  [ -d "$1" ] || { echo "Not a directory: $1"; exit 1; }
  SRC_DIR="$1"
else
  rm -rf "$SRC_DIR"
  git clone "$REPO" "$SRC_DIR"
fi

VERSION="$("$SRC_DIR/get_version.sh")"

BUILD_DIR=/tmp/gnome-shell-extension-nbfc.build

rm -rf "$BUILD_DIR"

make -C "$SRC_DIR" install DESTDIR="$BUILD_DIR"

DEST_DIR=/tmp/gnome-shell-extension-nbfc.deb

rm -rf "$DEST_DIR"

mkdir -p "$DEST_DIR/DEBIAN" "$DEST_DIR/usr/share/doc/$PROJECT"

# fix: lintian E: extended-description-is-empty -- the Description field below
# gained an extended description (Debian Policy 3.4); dpkg control files must
# not contain comment lines, hence this note lives outside the heredoc.
cat > "$DEST_DIR/DEBIAN/control" <<'EOF'
Package: gnome-shell-extension-nbfc
Version: @VERSION@
Architecture: all
Maintainer: Benjamin Abendroth <braph93@gmx.de>
Installed-Size: @INSTALLED_SIZE@
Depends: gnome-shell
Section: gnome
Priority: optional
Homepage: https://github.com/nbfc-linux/gnome-shell-extension-nbfc
Description: GNOME Shell extension for NBFC-Linux
 Shows and controls the fan speeds of the NBFC-Linux fan controller
 daemon from the GNOME top panel.
EOF

cp -a "$BUILD_DIR/usr" "$DEST_DIR/"

cd "$DEST_DIR"

mkdir -p "$DEST_DIR/usr/share/doc/gnome-shell-extension-nbfc"
cat > "$DEST_DIR/usr/share/doc/gnome-shell-extension-nbfc/copyright" <<'EOF'
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: gnome-shell-extension-nbfc
Source: https://github.com/nbfc-linux/gnome-shell-extension-nbfc

Files: *
Copyright: 2026 Benjamin Abendroth
License: GPL-3+
EOF

BUILD_DATE=$(date +%F)
cat > "$DEST_DIR/usr/share/doc/gnome-shell-extension-nbfc/changelog" <<EOF
gnome-shell-extension-nbfc ($VERSION) stable; urgency=medium

  * Package built on $BUILD_DATE.

 -- Benjamin Abendroth <braph93@gmx.de>  $(date -R)
EOF
gzip -9 -n -f "$DEST_DIR/usr/share/doc/gnome-shell-extension-nbfc/changelog"

# md5sums sorted bytewise (LC_ALL=C) like fpm/Ruby.
(cd "$DEST_DIR" && find . -type f -not -path './DEBIAN/*' -printf '%P\n' | LC_ALL=C sort | while IFS= read -r f; do md5sum "$f"; done) > "$DEST_DIR/DEBIAN/md5sums"

INSTALLED_SIZE=$(find "$DEST_DIR" -type f -not -path "$DEST_DIR/DEBIAN/*" -printf '%s\n' | awk '{s+=$1} END {printf "%d\n", s/1024}')

sed -i \
  -e "s|@VERSION@|$VERSION|g" \
  -e "s|@INSTALLED_SIZE@|$INSTALLED_SIZE|g" \
  "$DEST_DIR/DEBIAN/control"

rm -rf "$OUT_DIR"

mkdir -p "$OUT_DIR"

PKG="$OUT_DIR/gnome-shell-extension-nbfc_${VERSION}_all.deb"

dpkg-deb --build --root-owner-group -Zgzip "$DEST_DIR" "$PKG"

apt install -y "$PKG"

test -f /usr/share/gnome-shell/extensions/nbfc-linux@localhost/metadata.json
