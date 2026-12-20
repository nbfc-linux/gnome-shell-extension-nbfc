#!/bin/bash

set -e

cd "$(dirname "$0")"

REPO=https://github.com/nbfc-linux/gnome-shell-extension-nbfc
SRC_DIR=/tmp/gnome-shell-extension-nbfc
OUT_DIR="/root/$(basename "$0" .sh)/packages"

osr=/etc/os-release; [ -r "$osr" ] || osr=/usr/lib/os-release
[ -r "$osr" ] || { echo "Unsupported OS"; exit 1; }
. "$osr"
case " ${ID:-} ${ID_LIKE:-} " in
  *opensuse*) ;;
  *) echo "Not on opensuse"; exit 1 ;;
esac

zypper -n --gpg-auto-import-keys install --no-recommends git make rpm-build

# With an argument, build that source tree instead of cloning from GitHub.
if [ $# -ge 1 ]; then
  [ -d "$1" ] || { echo "Not a directory: $1"; exit 1; }
  SRC_DIR="$1"
else
  rm -rf "$SRC_DIR"
  git clone "$REPO" "$SRC_DIR"
fi

VERSION="$("$SRC_DIR/get_version.sh")"

BUILD_DIR=/tmp/gnome-shell-extension-nbfc.rpm

rm -rf "$BUILD_DIR"

mkdir -p "$BUILD_DIR"/{BUILD,RPMS,SOURCES,SPECS,SRPMS}

tar -czf "$BUILD_DIR/SOURCES/gnome-shell-extension-nbfc-$VERSION.tar.gz" \
  -C "$SRC_DIR" --transform "s,^\./,gnome-shell-extension-nbfc-$VERSION/," --exclude .git --exclude __pycache__ .

cat > "$BUILD_DIR/SPECS/gnome-shell-extension-nbfc.spec" <<'EOF'
Name: gnome-shell-extension-nbfc
Version: @VERSION@
Release: 1
Summary: GNOME Shell extension for NBFC-Linux
License: GPL-3.0-or-later
URL: https://github.com/nbfc-linux/gnome-shell-extension-nbfc
Packager: Benjamin Abendroth <braph93@gmx.de>
BuildArch: noarch
Requires: gnome-shell
Source0: gnome-shell-extension-nbfc-@VERSION@.tar.gz

%description
GNOME Shell extension for NBFC-Linux

%prep
%setup -q

%install
make install DESTDIR=%{buildroot}

%files
%{_datadir}/gnome-shell/extensions/nbfc-linux@localhost/*
EOF

sed -i \
  -e "s|@VERSION@|$VERSION|g" \
  "$BUILD_DIR/SPECS/gnome-shell-extension-nbfc.spec"

cat >> "$BUILD_DIR/SPECS/gnome-shell-extension-nbfc.spec" <<EOF
%changelog
* $(LC_ALL=C date '+%a %b %d %Y') Benjamin Abendroth <braph93@gmx.de> - $VERSION-1
- Update to $VERSION
EOF

rpmbuild --define "_topdir $BUILD_DIR" -bb "$BUILD_DIR/SPECS/gnome-shell-extension-nbfc.spec"

rm -rf "$OUT_DIR"

mkdir -p "$OUT_DIR"

cp "$BUILD_DIR"/RPMS/noarch/gnome-shell-extension-nbfc-$VERSION-1.noarch.rpm "$OUT_DIR/"

zypper -n install --allow-unsigned-rpm "$OUT_DIR"/gnome-shell-extension-nbfc-*.rpm

test -f /usr/share/gnome-shell/extensions/nbfc-linux@localhost/metadata.json
