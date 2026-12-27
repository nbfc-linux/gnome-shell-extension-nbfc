# Testing

## Distributions

Test on every distribution nbfc-linux ships packages for:

- Arch Linux
- Debian Bookworm
- Debian Trixie
- Ubuntu Jammy
- Ubuntu Noble
- Ubuntu Resolute
- Linux Mint 21
- Linux Mint 22
- Fedora 43
- Fedora 44
- Fedora 45
- openSUSE Tumbleweed
- Void Linux
- Alpine Linux

## Fake NBFC

If no "real" nbfc is installed (or the machine has no supported hardware),
use the fake client/server stack from the
[nbfc-lib](https://github.com/nbfc-linux/nbfc-lib) repository (`fake/`).
Its Makefile installs it into PATH under the real names:

    git clone https://github.com/nbfc-linux/nbfc-lib.git
    make -C nbfc-lib install-fake   # installs `nbfc` + `nbfc_service`; honors PREFIX/DESTDIR

Afterwards `nbfc start`, `nbfc status` and `nbfc set ...` work without
hardware or root, and this frontend finds them exactly like the real
package. Usage and deliberate deviations: docstring of `fake/nbfc.py`.

## Extension behaviour

- `gnome-extensions enable nbfc-linux@localhost` succeeds; the extension loads
  without errors (check `journalctl` / Looking Glass, `lg`).
- The top panel shows one entry per fan the daemon reports (`<name> <speed>%`,
  or auto state) and it refreshes while the daemon state changes.
- Setting a fan speed from the extension reaches the daemon (verify with
  `nbfc status` or the fake daemon's state).
- Toggling auto mode per fan reaches the daemon and is reflected in the UI.
- With the daemon stopped the extension reports offline/error instead of
  crashing the shell, and recovers once the daemon is back.

## Display servers

GNOME Shell runs on Wayland by default; test the extension there and, where
the distribution still offers an X11 session (e.g. older Mint/Ubuntu), there
too: panel section renders, menus open, values update.

## Packaging

- Install the package on each distribution above; the extension files land in
  `/usr/share/gnome-shell/extensions/`, the extension enables and the panel
  section appears without further configuration.
- `sudo make install` / `make install DESTDIR=...` from the source tree works
  on each distribution too.