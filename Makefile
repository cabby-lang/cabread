# CabRead: PDFs read, quickly, in Cabby.
#
#   make            cabread, compiled
#   make check      type- and ownership-check it, and its style
#   make test       its tests (tests/run.sh): its window run by a script
#                   with no screen, on tests/sample.pdf
#   make install    into $(PREFIX)/bin, with a .desktop file (it opens PDFs)
#   make uninstall  takes them out again
#   make apk        cabread.apk, an Android app (offered in "Open with" for
#                   PDFs; Cabby's android/README.md says what that needs)
#
# Needs Cabby 1.111.0 or newer (use pdfs; a canvas's density), and Poppler
# (libpoppler-glib8t64 on Debian, poppler-glib on Arch, poppler from Homebrew).

CABBY   ?= cabby
PREFIX  ?= /usr/local
SOURCES := $(wildcard src/*.cby)

all: cabread

cabread: $(SOURCES)
	$(CABBY) -c src/cabread.cby -o $@

apk: $(SOURCES)
	$(CABBY) -c src/cabread.cby --android --app-name CabRead --app-id org.cabby.cabread --app-opens "application/pdf" -o cabread.apk

check:
	$(CABBY) --check src/cabread.cby
	$(CABBY) --style src/cabread.cby

test: cabread
	tests/run.sh ./cabread

# CabRead as a Mac app (CabRead.app: its icon in Launchpad, the Dock and
# Spotlight), made by Cabby's cabby-mac-app; make install on a Mac puts it
# in /Applications (APPLICATIONS=~/Applications: your own alone)
APPLICATIONS ?= /Applications
# (beside the cabby it's built with, if that's Cabby's own folder; else installed)
CABBY_MAC_APP ?= $(if $(wildcard $(dir $(CABBY))tools/cabby-mac-app),$(dir $(CABBY))tools/cabby-mac-app,cabby-mac-app)
CabRead.app: cabread data/cabread.svg
	$(CABBY_MAC_APP) CabRead ./cabread data/cabread.svg --files "To open and save your files there."

install: cabread
	install -d $(DESTDIR)$(PREFIX)/bin $(DESTDIR)$(PREFIX)/share/applications $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps
	install -m 755 cabread $(DESTDIR)$(PREFIX)/bin/cabread
	install -m 644 cabread.desktop $(DESTDIR)$(PREFIX)/share/applications/cabread.desktop
	install -m 644 data/cabread.svg $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cabread.svg
ifeq ($(shell uname -s),Darwin)
	@# (on a Mac: CabRead.app in Applications, opened from Launchpad and the Dock)
	@# (with a Cabby that has cabby-mac-app, 1.114 or newer: else said, and left)
	@if command -v $(CABBY_MAC_APP) > /dev/null 2>&1; then \
		$(MAKE) CabRead.app && mkdir -p $(DESTDIR)$(APPLICATIONS) && rm -rf $(DESTDIR)$(APPLICATIONS)/CabRead.app && \
		cp -R CabRead.app $(DESTDIR)$(APPLICATIONS)/CabRead.app && \
		echo "CabRead is in $(APPLICATIONS): open it from Launchpad or Spotlight (and keep it in the Dock)"; \
	else echo "No CabRead.app: this Cabby hasn't cabby-mac-app (it's in 1.114 and newer)"; fi
endif

uninstall:
	rm -rf $(DESTDIR)$(APPLICATIONS)/CabRead.app
	rm -f $(DESTDIR)$(PREFIX)/bin/cabread $(DESTDIR)$(PREFIX)/share/applications/cabread.desktop \
		$(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cabread.svg

.PHONY: all apk check test install uninstall clean

clean:
	rm -f cabread cabread.apk
	rm -rf shots CabRead.app

# A newer Cabby: the programs built again with it. Each carries Cabby's
# runtime inside it, so a fix in Cabby (a library's, the gui's) reaches a
# program only when it's built again, not when only Cabby is.
CABBY_BUILT := $(firstword $(shell command -v $(CABBY) 2>/dev/null))
cabread apk: $(CABBY_BUILT)
