#!/bin/sh

set -e

PROJECT=gnome-shell-extension-nbfc
FAMILY=opensuse
REPO=https://github.com/nbfc-linux/gnome-shell-extension-nbfc

die() {
  echo "$0: $1" >&2
  exit 1
}

usage() {
  cat <<EOF
Usage: $0 [OPTION]...

Builds the $PROJECT package for the $FAMILY family.

Options:
  --source <DIR>       Build the source tree in <DIR> instead of cloning
                       $REPO. The tree is copied into the build directory;
                       the original is never modified.
  --package-dir <DIR>  Copy the built package to <DIR>
                       (default: current working directory).
  --no-os-check        Build even when the OS is not of the $FAMILY family.
  --install            Install the built package after building.
  --test               Test the installed package (requires --install).
  --help               Show this help and exit.
EOF
}

SOURCE=
PACKAGE_DIR=$(pwd)
OS_CHECK=yes
INSTALL=
TEST=

while [ $# -gt 0 ]; do
  case "$1" in
    --help)
      usage
      exit 0
      ;;
    --source=*)
      SOURCE=${1#--source=}
      ;;
    --source)
      [ $# -ge 2 ] || die "--source needs a value"
      SOURCE=$2
      shift
      ;;
    --package-dir=*)
      PACKAGE_DIR=${1#--package-dir=}
      ;;
    --package-dir)
      [ $# -ge 2 ] || die "--package-dir needs a value"
      PACKAGE_DIR=$2
      shift
      ;;
    --no-os-check)
      OS_CHECK=no
      ;;
    --install)
      INSTALL=yes
      ;;
    --test)
      TEST=yes
      ;;
    *)
      die "unknown option: $1 (see --help)"
      ;;
  esac
  shift
done

if [ -n "$TEST" ] && [ -z "$INSTALL" ]; then
  die "--test requires --install"
fi

if [ "$(id -u)" -ne 0 ]; then
  die "must run as root"
fi

if [ "$OS_CHECK" = yes ]; then
  osr=/etc/os-release
  [ -r "$osr" ] || osr=/usr/lib/os-release
  [ -r "$osr" ] || die "cannot read os-release; use --no-os-check"
  . "$osr"
  case " ${ID:-} ${ID_LIKE:-} " in
    *opensuse*) ;;
    *) die "not an opensuse-family system; use --no-os-check" ;;
  esac
fi

BUILD_DIR="${TMPDIR:-/tmp}/${PROJECT}.${FAMILY}.build"
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

SRC_DIR="$BUILD_DIR/src"




zypper -n --gpg-auto-import-keys install --no-recommends git make rpm-build

# Source tree: --source copies it into the build directory (the original is
# never modified); without --source the project is cloned from GitHub.
if [ -n "$SOURCE" ]; then
  [ -d "$SOURCE" ] || die "not a directory: $SOURCE"
  cp -a "$SOURCE" "$SRC_DIR"
else
  git clone "$REPO" "$SRC_DIR"
fi

VERSION="$("$SRC_DIR/get_version.sh")"

BUILD_DIR="$BUILD_DIR/gnome-shell-extension-nbfc.rpm"

rm -rf "$BUILD_DIR"

mkdir -p "$BUILD_DIR/BUILD" "$BUILD_DIR/RPMS" "$BUILD_DIR/SOURCES" "$BUILD_DIR/SPECS" "$BUILD_DIR/SRPMS"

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


mkdir -p "$PACKAGE_DIR"
rm -f "$PACKAGE_DIR"/gnome-shell-extension-nbfc-*.rpm

cp "$BUILD_DIR"/RPMS/noarch/gnome-shell-extension-nbfc-$VERSION-1.noarch.rpm "$PACKAGE_DIR/"

if [ -n "$INSTALL" ]; then
  zypper -n install --allow-unsigned-rpm "$PACKAGE_DIR"/gnome-shell-extension-nbfc-*.rpm
fi
if [ -n "$TEST" ]; then
  test -f /usr/share/gnome-shell/extensions/nbfc-linux@localhost/metadata.json
fi
