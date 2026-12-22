# CabRead: PDFs read, quickly, in Cabby.
#
#   make            cabread, compiled
#   make check      type- and ownership-check it, and its style
#   make test       its tests (tests/run.sh): its window run by a script
#                   with no screen, on tests/sample.pdf
#   make install    into $(PREFIX)/bin, with a .desktop file (it opens PDFs)
#   make uninstall  takes them out again
#
# Needs Cabby 1.111.0 or newer (use pdfs; a canvas's density), and Poppler
# (libpoppler-glib8t64 on Debian, poppler-glib on Arch, poppler from Homebrew).

CABBY   ?= cabby
PREFIX  ?= /usr/local
SOURCES := $(wildcard src/*.cby)

all: cabread

cabread: $(SOURCES)
	$(CABBY) -c src/cabread.cby -o $@

check:
	$(CABBY) --check src/cabread.cby
	$(CABBY) --style src/cabread.cby

test: cabread
	tests/run.sh ./cabread

install: cabread
	install -d $(DESTDIR)$(PREFIX)/bin $(DESTDIR)$(PREFIX)/share/applications $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps
	install -m 755 cabread $(DESTDIR)$(PREFIX)/bin/cabread
	install -m 644 cabread.desktop $(DESTDIR)$(PREFIX)/share/applications/cabread.desktop
	install -m 644 data/cabread.svg $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cabread.svg

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/cabread $(DESTDIR)$(PREFIX)/share/applications/cabread.desktop \
		$(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cabread.svg

.PHONY: all check test install uninstall
