datadir = /usr/share

extdir = $(datadir)/gnome-shell/extensions/nbfc-linux@localhost

FILES = metadata.json extension.js service.js README.md LICENSE

all:
	@echo 'Targets: install uninstall clean'

install:
	install -d $(DESTDIR)$(extdir)
	install -m 644 $(FILES) $(DESTDIR)$(extdir)/

uninstall:
	rm -f $(addprefix $(DESTDIR)$(extdir)/,$(FILES))

clean:
	rm -rf __pycache__ tools/__pycache__

.PHONY: all install uninstall clean