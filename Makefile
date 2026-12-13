PREFIX  ?= /usr
DESTDIR ?=

BINDIR  = $(DESTDIR)$(PREFIX)/bin
UNITDIR = $(DESTDIR)$(PREFIX)/lib/systemd/system
TMPDIR_ = $(DESTDIR)$(PREFIX)/lib/tmpfiles.d
APPDIR  = $(DESTDIR)$(PREFIX)/share/applications
LICDIR  = $(DESTDIR)$(PREFIX)/share/licenses/placa-led
DOCDIR  = $(DESTDIR)$(PREFIX)/share/doc/placa-led

.PHONY: all check install uninstall

all: check

check:
	python3 -m py_compile bin/placa-efectos bin/placa-led bin/placa-led-gui
	rm -rf bin/__pycache__

install:
	install -Dm755 bin/placa-efectos  $(BINDIR)/placa-efectos
	install -Dm755 bin/placa-led      $(BINDIR)/placa-led
	install -Dm755 bin/placa-led-gui  $(BINDIR)/placa-led-gui
	install -Dm644 data/placa-efectos.service $(UNITDIR)/placa-efectos.service
	install -Dm644 data/placa-led.tmpfiles    $(TMPDIR_)/placa-led.conf
	install -Dm644 data/placa-led.desktop     $(APPDIR)/placa-led.desktop
	install -Dm644 LICENSE   $(LICDIR)/LICENSE
	install -Dm644 README.md $(DOCDIR)/README.md

uninstall:
	rm -f $(BINDIR)/placa-efectos $(BINDIR)/placa-led $(BINDIR)/placa-led-gui \
	      $(UNITDIR)/placa-efectos.service $(TMPDIR_)/placa-led.conf \
	      $(APPDIR)/placa-led.desktop
	rm -rf $(LICDIR) $(DOCDIR)
