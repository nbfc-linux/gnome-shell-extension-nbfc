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

| Operating System        | Download                       | Command                                                                            |
|-------------------------|--------------------------------|------------------------------------------------------------------------------------
| Arch Linux              | [1.1.0](https://github.com/nbfc-linux/gnome-shell-extension-nbfc/releases/download/1.1.0/arch-linux-gnome-shell-extension-nbfc-git-1.1.0-1-any.pkg.tar.zst)       | `sudo pacman -U ./arch-linux-gnome-shell-extension-nbfc-git-1.1.0-1-any.pkg.tar.zst`                                             |
| Debian Trixie           | [1.1.0](https://github.com/nbfc-linux/gnome-shell-extension-nbfc/releases/download/1.1.0/debian-trixie-gnome-shell-extension-nbfc_1.1.0_all.deb)   | `sudo apt install ./debian-trixie-gnome-shell-extension-nbfc_1.1.0_all.deb`                                       |
| Debian Bookworm         | [1.1.0](https://github.com/nbfc-linux/gnome-shell-extension-nbfc/releases/download/1.1.0/debian-bookworm-gnome-shell-extension-nbfc_1.1.0_all.deb) | `sudo apt install ./debian-bookworm-gnome-shell-extension-nbfc_1.1.0_all.deb`                                     |
| Ubuntu Resolute         | [1.1.0](https://github.com/nbfc-linux/gnome-shell-extension-nbfc/releases/download/1.1.0/ubuntu-resolute-gnome-shell-extension-nbfc_1.1.0_all.deb) | `sudo apt install ./ubuntu-resolute-gnome-shell-extension-nbfc_1.1.0_all.deb`                                     |
| Ubuntu Noble            | [1.1.0](https://github.com/nbfc-linux/gnome-shell-extension-nbfc/releases/download/1.1.0/ubuntu-noble-gnome-shell-extension-nbfc_1.1.0_all.deb)    | `sudo apt install ./ubuntu-noble-gnome-shell-extension-nbfc_1.1.0_all.deb`                                        |
| Ubuntu Jammy            | [1.1.0](https://github.com/nbfc-linux/gnome-shell-extension-nbfc/releases/download/1.1.0/ubuntu-jammy-gnome-shell-extension-nbfc_1.1.0_all.deb)    | `sudo apt install ./ubuntu-jammy-gnome-shell-extension-nbfc_1.1.0_all.deb`                                        |
| Linux Mint 22 (Wilma)   | [1.1.0](https://github.com/nbfc-linux/gnome-shell-extension-nbfc/releases/download/1.1.0/linux-mint-22-gnome-shell-extension-nbfc_1.1.0_all.deb)   | `sudo apt install ./linux-mint-22-gnome-shell-extension-nbfc_1.1.0_all.deb`                                       |
| Linux Mint 21 (Vanessa) | [1.1.0](https://github.com/nbfc-linux/gnome-shell-extension-nbfc/releases/download/1.1.0/linux-mint-21-gnome-shell-extension-nbfc_1.1.0_all.deb)   | `sudo apt install ./linux-mint-21-gnome-shell-extension-nbfc_1.1.0_all.deb`                                       |
| Fedora 45               | [1.1.0](https://github.com/nbfc-linux/gnome-shell-extension-nbfc/releases/download/1.1.0/fedora-45-gnome-shell-extension-nbfc-1.1.0-1.noarch.rpm)       | `sudo dnf install ./fedora-45-gnome-shell-extension-nbfc-1.1.0-1.noarch.rpm`                                           |
| Fedora 44               | [1.1.0](https://github.com/nbfc-linux/gnome-shell-extension-nbfc/releases/download/1.1.0/fedora-44-gnome-shell-extension-nbfc-1.1.0-1.noarch.rpm)       | `sudo dnf install ./fedora-44-gnome-shell-extension-nbfc-1.1.0-1.noarch.rpm`                                           |
| Fedora 43               | [1.1.0](https://github.com/nbfc-linux/gnome-shell-extension-nbfc/releases/download/1.1.0/fedora-43-gnome-shell-extension-nbfc-1.1.0-1.noarch.rpm)       | `sudo dnf install ./fedora-43-gnome-shell-extension-nbfc-1.1.0-1.noarch.rpm`                                           |
| OpenSuse (Tumbleweed)   | [1.1.0](https://github.com/nbfc-linux/gnome-shell-extension-nbfc/releases/download/1.1.0/opensuse-gnome-shell-extension-nbfc-1.1.0-1.noarch.rpm)        | `sudo zypper install ./opensuse-gnome-shell-extension-nbfc-1.1.0-1.noarch.rpm`                                         |
| Void Linux              | [1.1.0](https://github.com/nbfc-linux/gnome-shell-extension-nbfc/releases/download/1.1.0/void-gnome-shell-extension-nbfc-1.1.0_1.x86_64.xbps)            | `sudo xbps-rindex -a ./void-gnome-shell-extension-nbfc-1.1.0_1.x86_64.xbps && sudo xbps-install -y -R . void-gnome-shell-extension-nbfc-1.1.0_1.x86_64.xbps` |
| Alpine Linux            | [1.1.0](https://github.com/nbfc-linux/gnome-shell-extension-nbfc/releases/download/1.1.0/alpine-gnome-shell-extension-nbfc-1.1.0-r0.apk)          | `sudo apk add --allow-untrusted ./alpine-gnome-shell-extension-nbfc-1.1.0-r0.apk`                                |

- AUR (Arch Linux): Install package: `yay -S gnome-shell-extension-nbfc`

## License

GPL-3.0-or-later, see LICENSE.
