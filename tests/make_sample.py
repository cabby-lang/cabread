# Makes tests/sample.pdf, the PDF CabRead's tests open: six A4 pages, each
# saying its number, "cadence" on pages 2 and 5, a link on page 1 to page 4
# and one to a web address, a title, and contents of three entries.
N = 6
objs = {}
font = 1
objs[font] = "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>"
PAGES = 2
first_page = 3              # pages 3..3+N-1, their contents after
content0 = first_page + N
link1 = content0 + N
link2 = link1 + 1
outlines = link2 + 1
items = [outlines + 1, outlines + 2, outlines + 3]
catalog = items[-1] + 1
info = catalog + 1
for i in range(N):
    text = "BT /F1 36 Tf 72 740 Td (Page %d) Tj ET\nBT /F1 14 Tf 72 690 Td (A page of the sample, for CabRead.) Tj ET" % (i + 1)
    if i in (1, 4):
        text += "\nBT /F1 14 Tf 72 640 Td (The cadence comes here.) Tj ET"
    if i == 0:
        text += "\nBT /F1 14 Tf 72 600 Td (Go to page four) Tj ET\nBT /F1 14 Tf 72 570 Td (Cabby on the web) Tj ET"
    objs[content0 + i] = "<< /Length %d >>\nstream\n%s\nendstream" % (len(text), text)
    annots = " /Annots [%d 0 R %d 0 R]" % (link1, link2) if i == 0 else ""
    objs[first_page + i] = "<< /Type /Page /Parent %d 0 R /MediaBox [0 0 595 842] /Contents %d 0 R /Resources << /Font << /F1 %d 0 R >> >>%s >>" % (PAGES, content0 + i, font, annots)
objs[PAGES] = "<< /Type /Pages /Kids [%s] /Count %d >>" % (" ".join("%d 0 R" % (first_page + i) for i in range(N)), N)
objs[link1] = "<< /Type /Annot /Subtype /Link /Rect [72 595 240 615] /Border [0 0 0] /Dest [%d 0 R /XYZ 0 842 0] >>" % (first_page + 3)
objs[link2] = "<< /Type /Annot /Subtype /Link /Rect [72 565 240 585] /Border [0 0 0] /A << /S /URI /URI (https://cabby-lang.github.io/) >> >>"
objs[outlines] = "<< /Type /Outlines /First %d 0 R /Last %d 0 R /Count 3 >>" % (items[0], items[2])
titles = [("Beginning", 0), ("The cadence", 1), ("The end", 5)]
for k, (t, pg) in enumerate(titles):
    prev = " /Prev %d 0 R" % items[k - 1] if k > 0 else ""
    nxt = " /Next %d 0 R" % items[k + 1] if k < 2 else ""
    objs[items[k]] = "<< /Title (%s) /Parent %d 0 R%s%s /Dest [%d 0 R /XYZ 0 842 0] >>" % (t, outlines, prev, nxt, first_page + pg)
objs[catalog] = "<< /Type /Catalog /Pages %d 0 R /Outlines %d 0 R >>" % (PAGES, outlines)
objs[info] = "<< /Title (A sample for CabRead) /Author (Thomas Paul Whalan) >>"
out = b"%PDF-1.4\n"
offsets = {}
for n in sorted(objs):
    offsets[n] = len(out)
    out += ("%d 0 obj\n%s\nendobj\n" % (n, objs[n])).encode("latin-1")
x = len(out)
count = max(objs) + 1
out += ("xref\n0 %d\n0000000000 65535 f \n" % count).encode()
for n in range(1, count):
    out += ("%010d 00000 n \n" % offsets[n]).encode()
out += ("trailer\n<< /Size %d /Root %d 0 R /Info %d 0 R >>\nstartxref\n%d\n%%%%EOF\n" % (count, catalog, info, x)).encode()
open(__import__("os").path.join(__import__("os").path.dirname(__file__), "sample.pdf"), "wb").write(out)
