#!/bin/sh
# What CabRead's tests need, on Arch: Cabby's build (with SDL 3 for gui), a
# font, and Poppler (to read PDFs).
set -eu
pacman -Syu --noconfirm --needed base-devel clang llvm git libffi pkgconf sdl3 ttf-dejavu poppler-glib procps-ng
