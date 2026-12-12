"""Typeset the article and add running heads and folios to the print PDF."""
from io import BytesIO
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

import reportlab
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfgen.canvas import Canvas
from reportlab.lib.units import mm
from reportlab.lib.colors import HexColor
from pypdf import PdfReader, PdfWriter

HERE = Path(__file__).resolve().parent
TITLE = "Non-freeness of rational two-parabolic groups"
AUTHOR = "wingsyuyi-satori"
VERSION = "v1.0.0"
OUT = HERE / ("lyndon-ullman-" + VERSION + ".pdf")


def compose(body):
    reader = PdfReader(body)
    writer = PdfWriter(clone_from=reader)
    pdfmetrics.registerFont(TTFont("Vera", str(Path(reportlab.__file__).parent / "fonts" / "Vera.ttf")))
    for page_no, page in enumerate(writer.pages, 1):
        width, height = float(page.mediabox.width), float(page.mediabox.height)
        buf = BytesIO()
        c = Canvas(buf, pagesize=(width, height), invariant=1, initialFontName="Vera")
        x0, x1 = 27 * mm, width - 27 * mm
        c.setFont("Vera", 8)
        c.setFillColor(HexColor("#476074"))
        c.setStrokeColor(HexColor("#B4C5CC"))
        c.setLineWidth(0.45)
        if page_no > 1:
            c.drawString(x0, height - 15.3 * mm, AUTHOR)
            c.drawRightString(x1, height - 15.3 * mm, TITLE)
            c.line(x0, height - 18.6 * mm, x1, height - 18.6 * mm)
        c.line(x0, 18.5 * mm, x1, 18.5 * mm)
        c.drawString(x0, 13.2 * mm, "Preprint   /   " + VERSION)
        c.setFillColor(HexColor("#09685F"))
        c.drawRightString(x1, 13.2 * mm, f"{page_no}   /   {len(reader.pages)}")
        c.showPage()
        c.save()
        page.merge_page(PdfReader(buf).pages[0])
    writer.add_metadata({
        "/Title": TITLE, "/Author": AUTHOR,
        "/Creator": "pdfLaTeX and ReportLab", "/Producer": "pypdf",
        "/Subject": "A finite counting proof with formal verification in Lean 4",
        "/Keywords": "group theory, two parabolic matrices, rational numbers, free groups, Lean 4",
        "/CreationDate": "D:20261212000000Z",
    })
    with OUT.open("wb") as dest:
        writer.write(dest)
    print(f"Wrote {OUT.name}, {len(reader.pages)} pages")


def main():
    env = dict(os.environ, SOURCE_DATE_EPOCH="1797033600", FORCE_SOURCE_DATE="1")
    with tempfile.TemporaryDirectory(prefix="lu-paper-") as folder:
        tmp = Path(folder)
        shutil.copyfile(HERE / "main.tex", tmp / "main.tex")
        for _ in range(3):
            result = subprocess.run(
                ["pdflatex", "-halt-on-error", "-no-shell-escape", "-interaction=nonstopmode", "main.tex"],
                cwd=tmp, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
            )
            if result.returncode:
                print(result.stdout[-2800:].decode(errors="replace"))
                raise SystemExit(result.returncode)
        for line in (tmp / "main.log").read_text(errors="replace").splitlines():
            if "full " in line or "Warning" in line:
                print(line)
        compose(tmp / "main.pdf")


if __name__ == "__main__":
    main()
