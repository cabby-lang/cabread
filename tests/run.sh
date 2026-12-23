#!/bin/sh
# CabRead's tests: its window run by a script, with no screen, on
# tests/sample.pdf (six pages; a link on the first to the fourth, and one
# to a web address; "cadence" on pages 2 and 5; contents of three), what
# it does printed ($CABREAD_TELL) and checked, and what it keeps.
#
#   tests/run.sh ./cabread [where-to-put-the-pictures]
set -eu
export CABBY_LOOK="$(cd "$(dirname "$0")" && pwd)/look"
READER=${1:-./cabread}
case $READER in /*) ;; *) READER=$PWD/$READER ;; esac
SHOTS=${2:-}
HERE=$(cd "$(dirname "$0")" && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
export HOME=$WORK/home XDG_CONFIG_HOME=$WORK/home/.config CABREAD_TELL=1 LANG=C.UTF-8
mkdir -p "$HOME"
cp "$HERE/sample.pdf" "$WORK/sample.pdf"
PDF=$WORK/sample.pdf
FAILED=0
fail() { echo "FAIL: $*"; echo "--- what it said"; cat "$WORK/out"; exit 1; }
ok() { echo "ok   $*"; }
shot() { [ -n "$SHOTS" ] && echo "shot $SHOTS/$1.png;" || true; }
# (pause: real time, for pages drawn and words looked for on threads of their own)
run() { CABBY_GUI_SCRIPT="wait 100; pause 500; wait 100; $1 close" timeout 60 "$READER" "$2" >"$WORK/out" 2>&1 || fail "the window: $1"; }

# 1000 by 780; the page fitted to the width at 121%, its top left at 241, 89:
# the link to page four at 380, 376
run "$(shot opened) press 1 380 376; wait 100; pause 300; wait 50; $(shot linked)" "$PDF"
grep -q '^opened sample.pdf 6 pages$' "$WORK/out" || fail "opened: six pages"
grep -q '^page 4$' "$WORK/out" || fail "the link on page 1: to page 4"
ok "opened, six pages; a link followed, to page 4"

grep -q "^3	width	$PDF\$" "$XDG_CONFIG_HOME/cabread/places" || fail "its place kept: page 4, fitted to the width ($(cat "$XDG_CONFIG_HOME/cabread/places"))"
run "pause 300; wait 100;" "$PDF"
grep -q '^page 4$' "$WORK/out" || fail "opened again: at page 4"
ok "its place kept, and gone back to as it opens again"

run "key home; wait 50; key ctrl+f; key c; key a; key d; key e; key n; key c; key e; wait 100; pause 600; wait 100; pause 500; wait 100; key enter; wait 300; pause 200; wait 300; $(shot found)" "$PDF"
grep -q '^found 2$' "$WORK/out" || fail "cadence: found twice"
grep -q '^page 2$' "$WORK/out" || fail "cadence: the first, on page 2, gone to"
ok "words found: twice, the first gone to"

run "key ctrl+g; key 6; key enter; wait 100; key ctrl+g; key 3; key enter; wait 100; key end; wait 100; key home; wait 100" "$PDF"
grep -q '^page 6$' "$WORK/out" && grep -q '^page 3$' "$WORK/out" || fail "Ctrl+G: to pages 6 and 3"
ok "Ctrl+G, End, Home: to a page by its number"

# the side: Contents (at 157, 94), its second entry (The cadence: page 2, at 60, 156)
run "press 1 157 94; wait 100; $(shot contents) press 1 60 156; wait 100; pause 100; wait 100" "$PDF"
grep -q '^page 2$' "$WORK/out" || fail "the contents: The cadence, page 2"
ok "the contents at the side: an entry, gone to"

# a finger: drawn up the pages, they scroll down to the next; two
# fingers apart, zoomed (121% half as much again)
run "key home; wait 50; pan 1 0 -400; pan 1 0 -400; pan 1 0 -400; wait 100; pinch 1 500 400 1.5; wait 100; pause 200; wait 100; $(shot pinched)" "$PDF"
grep -q '^page 2$' "$WORK/out" || fail "a finger drawn up: to page 2"
grep -q '^zoomed 182%$' "$WORK/out" || fail "pinched: zoomed to 182% ($(grep zoomed "$WORK/out"))"
grep -qE '^about page ([0-9]+) ([0-9]+) ([0-9]+) now \2 \3$' "$WORK/out" || fail "pinched: about the fingers, what's under them kept there ($(grep about "$WORK/out"))"
ok "a finger's swipe scrolls; a pinch zooms, about the fingers"

printf 'not a PDF\n' >"$WORK/notes.pdf"
run "$(shot not-a-pdf)" "$WORK/notes.pdf"
grep -q "^can't open it:" "$WORK/out" || fail "a file that isn't a PDF: said so"
ok "a file that isn't a PDF: it says why"
echo "all passed"
