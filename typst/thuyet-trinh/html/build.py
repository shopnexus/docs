#!/usr/bin/env python3
"""Build the defense deck into one offline HTML file.

deck.html holds the slides and draw.py the drawings; this script embeds
fonts, images, reveal.js and rough.js, and numbers the pages.
Output: typst/out/thuyet-trinh.html
"""
import base64
import io
import re
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image

from draw import DRAWINGS

HERE = Path(__file__).resolve().parent
TYPST = HERE.parent.parent
ASSETS = TYPST / "common" / "assets"
FONTS = TYPST / "common" / "fonts"
VENDOR = HERE / "vendor"
OUT = TYPST / "out" / "thuyet-trinh.html"

# Latin, Vietnamese, punctuation and the signs the slides use.
UNICODES = ("U+0020-007E,U+00A0-00FF,U+0102-0103,U+0110-0111,U+0128-0129,U+0168-0169,"
            "U+01A0-01A1,U+01AF-01B0,U+0300-0323,U+1EA0-1EF9,U+2000-206F,U+2190-21FF,"
            "U+2212,U+2260,U+2264-2265,U+00D7,U+2713,U+2460-2473")


def b64(data: bytes) -> str:
    return base64.b64encode(data).decode()


def sans_face(name: str, weight: int) -> str:
    src = FONTS / f"BeVietnamPro-{name}.ttf"
    with tempfile.TemporaryDirectory(dir=TYPST / "tmp") as d:
        out = Path(d) / "f.woff"
        subprocess.run(["pyftsubset", str(src), f"--unicodes={UNICODES}", "--flavor=woff",
                        "--layout-features=*", f"--output-file={out}"], check=True)
        data = out.read_bytes()
    return (f"@font-face{{font-family:'Be Vietnam Pro';font-weight:{weight};font-style:normal;"
            f"font-display:block;src:url(data:font/woff;base64,{b64(data)}) format('woff')}}")


def hand_faces() -> str:
    # Patrick Hand ships as Google's per-script woff2 files; inline each one.
    css = (VENDOR / "patrick.css").read_text()
    return re.sub(r"url\((hand/[\w.]+)\)",
                  lambda m: f"url(data:font/woff2;base64,{b64((VENDOR / m.group(1)).read_bytes())})", css)


def image(rel: str, width: int, crop: float | tuple = 0.0, quality: int = 84) -> str:
    im = Image.open(ASSETS / rel)
    if isinstance(crop, tuple):
        im = im.crop(crop)
    elif crop:
        w, h = im.size
        c = int(min(w, h) * crop)
        im = im.crop((c, c, w - c, h - c))
    if im.width > width:
        im = im.resize((width, round(im.height * width / im.width)), Image.Resampling.LANCZOS)
    buf = io.BytesIO()
    if im.mode == "RGBA" and "logo" in rel:
        im.save(buf, "WEBP", quality=90, method=6)
    else:
        im.convert("RGB").save(buf, "WEBP", quality=quality, method=6)
    return f"data:image/webp;base64,{b64(buf.getvalue())}"


def figure_svg(name: str) -> str:
    svg = (ASSETS / "figs" / f"{name}.svg").read_text()
    svg = re.sub(r'\s(width|height)="\d+"', "", svg, count=2)
    return svg.replace("<svg ", '<svg class="sketch fig" data-seed="41" data-fs="solid" ', 1)


def main():
    src = (HERE / "deck.html").read_text()

    fonts = "".join(sans_face(n, w) for n, w in (("Regular", 400), ("Medium", 500), ("SemiBold", 600)))
    src = src.replace("/*{{fonts}}*/", fonts + hand_faces())
    src = src.replace("/*{{reveal-css}}*/",
                      (VENDOR / "reset.min.css").read_text() + (VENDOR / "reveal.min.css").read_text())
    for token, name in (("reveal-js", "reveal.min.js"), ("notes-js", "notes.min.js"), ("rough-js", "rough.js")):
        src = src.replace(f"//{{{{{token}}}}}", (VENDOR / name).read_text())

    src = re.sub(r"\{\{draw:(\w+)\}\}", lambda m: DRAWINGS[m.group(1)](), src)
    src = re.sub(r"\{\{fig:([\w-]+)\}\}", lambda m: figure_svg(m.group(1)), src)

    def img(m):
        rel, width, c = m.group(1), int(m.group(2)), m.group(3) or ""
        # crop is a margin fraction ("0.06") or a box in source pixels ("x0,y0,x1,y1").
        crop = tuple(int(v) for v in c.split(",")) if "," in c else float(c or 0)
        return image(rel, width, crop)
    src = re.sub(r"\{\{img:([\w./-]+)\|(\d+)(?:\|([\d.,]+))?\}\}", img, src)

    total = src.count("{{pg}}")
    n = iter(range(2, total + 2))
    src = re.sub(r"\{\{pg\}\}", lambda _: f"{next(n):02d} / {total + 1:02d}", src)

    left = re.findall(r"\{\{[^}]*\}\}", src)
    if left:
        sys.exit(f"unresolved tokens: {left}")
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(src)
    print(f"{OUT} {OUT.stat().st_size // 1024} KB, {total + 1} slides")


if __name__ == "__main__":
    main()
