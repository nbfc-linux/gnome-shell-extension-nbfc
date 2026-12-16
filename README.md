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

## License

GPL-3.0-or-later, see LICENSE.
