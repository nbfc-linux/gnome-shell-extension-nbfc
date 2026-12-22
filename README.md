# gnome-shell-extension-nbfc

GNOME Shell extension that makes NBFC-Linux (Notebook Fan Control) operable
from the top panel: show fan speeds, set them manually, toggle auto mode.
Modeled on the behavior of `nbfc-xfce4-tray`.

## Requirements

- GNOME Shell 45–51
- `nbfc-linux` installed and the daemon (`nbfc.service`) running

The extension drives the daemon's client CLI:

- `nbfc status --json` for the status display
- `nbfc set --speed N --fan I` for manual speeds
- `nbfc set --auto --fan I` for auto mode

## Installing

    sudo make install

installs system-wide into `/usr/share/gnome-shell/extensions/`; override with
`datadir=` or `DESTDIR=` (e.g. `make install DESTDIR=$HOME/.local` for a
per-user install); removal via `sudo make uninstall`. Activation stays per
user:

    gnome-extensions enable nbfc-linux@localhost

## Prebuilt packages

- Debian:
  - [Download Latest Version 1.1.0](https://github.com/nbfc-linux/gnome-shell-extension-nbfc/releases/download/1.1.0/ubuntu-resolute-gnome-shell-extension-nbfc_1.1.0_all.deb)
  - Install package: `sudo apt install ./ubuntu-resolute-gnome-shell-extension-nbfc_1.1.0_all.deb`
- Fedora:
  - [Download Latest Version 1.1.0](https://github.com/nbfc-linux/gnome-shell-extension-nbfc/releases/download/1.1.0/fedora-45-gnome-shell-extension-nbfc-1.1.0-1.noarch.rpm)
  - Install package: `sudo dnf install ./fedora-45-gnome-shell-extension-nbfc-1.1.0-1.noarch.rpm`
- openSUSE:
  - [Download Latest Version 1.1.0](https://github.com/nbfc-linux/gnome-shell-extension-nbfc/releases/download/1.1.0/opensuse-gnome-shell-extension-nbfc-1.1.0-1.noarch.rpm)
  - Install package: `sudo zypper install ./opensuse-gnome-shell-extension-nbfc-1.1.0-1.noarch.rpm`
- Arch Linux:
  - [Download Latest Version 1.1.0](https://github.com/nbfc-linux/gnome-shell-extension-nbfc/releases/download/1.1.0/arch-linux-gnome-shell-extension-nbfc-git-1.1.0-1-any.pkg.tar.zst)
  - Install package: `sudo pacman -U ./arch-linux-gnome-shell-extension-nbfc-git-1.1.0-1-any.pkg.tar.zst`
- AUR (Arch Linux):
  - Install package: `yay -S gnome-shell-extension-nbfc`
- Void Linux:
  - [Download Latest Version 1.1.0](https://github.com/nbfc-linux/gnome-shell-extension-nbfc/releases/download/1.1.0/void-gnome-shell-extension-nbfc-1.1.0_1.x86_64.xbps)
  - Install package: `sudo xbps-rindex -a ./void-gnome-shell-extension-nbfc-1.1.0_1.x86_64.xbps && sudo xbps-install -y -R . void-gnome-shell-extension-nbfc-1.1.0_1.x86_64.xbps`
- Alpine Linux:
  - [Download Latest Version 1.1.0](https://github.com/nbfc-linux/gnome-shell-extension-nbfc/releases/download/1.1.0/alpine-gnome-shell-extension-nbfc-1.1.0-r0.apk)
  - Install package: `sudo apk add --allow-untrusted ./alpine-gnome-shell-extension-nbfc-1.1.0-r0.apk`

## License

GPL-3.0-or-later, see LICENSE.
