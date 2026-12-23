# CabRead

PDFs read, quickly, in [Cabby](https://github.com/cabby-lang/cabby).

```sh
cabread score.pdf
```

The pages are shown one under another, fitted to the window's width. Each is drawn on a thread of its own as it comes into view, so the window never waits. Until a page is drawn at the size it's shown, it's shown at the last size it was drawn, stretched, or as plain paper. Pages drawn are kept, a few ahead drawn before they're reached, so going back and forth doesn't draw them again (a scanned PDF's take a while): up to 400 MB of them (a phone's, a third of that), the farthest let go of first. Thumbnails of every page sit at the side, or the PDF's contents if it has them. Words are found through the whole of it, and links are followed. It's in the desktop's look: cards apart, in Cabpatch's Cabby style.

It remembers where you were in each PDF, and its size, for next time.

## Using it

| | |
|---|---|
| The wheel, **Up**, **Down**, **j**, **k** | scroll |
| **Space**, **Page Down**, **Shift+Space**, **Page Up** | a screenful down or up |
| **n**, **p**, **Left**, **Right** | the next page, the one before (Left and Right scroll sideways when the page is wider than the window) |
| **Home**, **End** | the first page, the last |
| **Ctrl+G**, or click the page number | go to a page: type its number, **Enter** |
| **Ctrl+F**, **/** | find: type the words (found through every page as you type); **Enter** or **F3** the next, **Shift+Enter** the one before, **Escape** stops |
| **Ctrl+wheel**, **Ctrl+plus**, **Ctrl+minus** | zoom in and out (25% to 800%) |
| **Ctrl+0** | fit the width; **Ctrl+9** fit the whole page; **Ctrl+1** 100% |
| A link | followed: to a page in it, or a web address opened in your browser |
| **F9**, **Ctrl+B** | the side: thumbnails, or the contents (its tabs choose) |
| **Ctrl+O** | open another (CabRider's chooser), or drop one on the window |
| **Ctrl+P** | print it |
| **Ctrl+W**, **Ctrl+Q** | close |

It keeps its settings in `~/.config/cabread/settings` (whether the side's shown, and what it shows) and where each PDF was left in `~/.config/cabread/places` (the last 300).

## Building it

```sh
make                # cabread
make test           # its tests (tests/run.sh)
sudo make install   # with a .desktop file, so it opens PDFs (sudo make uninstall takes it out again)
```

It needs Cabby 1.111.0 or newer (`use pdfs`, and a canvas's density, for pages drawn sharp on a high-density screen). It also needs Poppler, which reads the PDFs: `libpoppler-glib8t64` on Debian, `poppler-glib` on Arch, `poppler` from Homebrew.

To make it the desktop's PDF reader:

```sh
xdg-mime default cabread.desktop application/pdf
```

### On Android

`make apk` makes `cabread.apk`: CabRead on a phone. It's offered in "Open
with" for PDFs (from Files, Downloads or a mail), and opens the PDF it's
given. It needs Cabby with #176 (`use pdfs` on a phone, with Android's own
PDF renderer, and `--app-opens`), built for Android (Cabby's
`android/README.md`). Pages are drawn on every phone; finding words and
links need Android 15 or newer, and a PDF's contents aren't shown there.
A finger drawn up or down scrolls the pages (and flings), two fingers
pinch to zoom (about where they are, so what's under them stays there), and the side starts put away: its button brings it, and
picking a page puts it away again. (A touch screen on a computer
scrolls and zooms the same way.)
CI builds it and opens a PDF with it in Android's emulator.

## Still to come

It's for reading, quickly, for now. These can come in later without changing what's there:

- forms filled in;
- highlights and notes;
- a view for music on a stand: two pages side by side, and big page turns (a tap, or a pedal's key);
- text selected and copied.
