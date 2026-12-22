#!/usr/bin/env python3
"""Build the defense deck into one offline HTML file.

deck.html holds the slides, draw.py the drawings and ../key-notes.md the speaker
notes; this script embeds fonts, images, the demo videos, reveal.js and rough.js,
draws the SDLC phase rail and numbers the pages.
Output: typst/out/thuyet-trinh.html
"""
import base64
import html
import io
import json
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
VIDEO = HERE / "video"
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


def image_file(path: Path, width: int, quality: int = 84) -> str:
    im = Image.open(path)
    if im.width > width:
        im = im.resize((width, round(im.height * width / im.width)), Image.Resampling.LANCZOS)
    buf = io.BytesIO()
    im.convert("RGB").save(buf, "WEBP", quality=quality, method=6)
    return f"data:image/webp;base64,{b64(buf.getvalue())}"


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
    # A slide-only variant in html/figs wins over the report's figure.
    own = HERE / "figs" / f"{name}.svg"
    svg = (own if own.exists() else ASSETS / "figs" / f"{name}.svg").read_text()
    svg = re.sub(r'\s(width|height)="\d+"', "", svg, count=2)
    return svg.replace("<svg ", '<svg class="sketch fig" data-seed="41" data-fs="solid" ', 1)


PHASES = ("Khảo sát", "Phân tích", "Thiết kế", "Hiện thực", "Kiểm thử", "Triển khai")


def rail(now: int) -> str:
    """SDLC phase rail used as a slide's kicker; 7 marks every phase done."""
    parts = []
    for i, name in enumerate(PHASES, 1):
        if i > 1:
            parts.append(f'<i class="{"done" if i <= now else ""}"></i>')
        if i == now:
            parts.append(f'<b class="now"><em>{i:02d}</em>{name}</b>')
        else:
            parts.append(f'<b class="{"done" if i < now else ""}">{name}</b>')
    if now > len(PHASES):
        parts.append('<i class="done"></i><b class="now">Kết luận</b>')
    return f'<div class="rail">{"".join(parts)}</div>'


def inline(text: str) -> str:
    return re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", html.escape(text, quote=False))


def speaker_notes() -> list[str]:
    # One "### Slide" section of key-notes.md per slide, in order, for the speaker view.
    md = (HERE.parent / "key-notes.md").read_text()
    notes = []
    for sec in re.split(r"^### ", md, flags=re.M)[1:]:
        lines = sec.split("\n")
        out, depth = [f"<p><b>{inline(lines[0])}</b></p>"], 0
        for line in lines[1:]:
            if line.startswith(("## ", "---")):
                break
            m = re.match(r"( *)- (.*)", line)
            want = len(m.group(1)) // 2 + 1 if m else 0
            if m or line.strip():
                out += ["<ul>"] * (want - depth) + ["</ul>"] * (depth - want)
                depth = want
                out.append(f"<li>{inline(m.group(2))}</li>" if m else f"<p>{inline(line.strip())}</p>")
        notes.append("".join(out + ["</ul>"] * depth))
    return notes


def main():
    src = (HERE / "deck.html").read_text()

    notes = speaker_notes()
    assert len(notes) == src.count("{{notes}}"), "key-notes.md needs one ### section per slide"
    for note in notes:
        src = src.replace("{{notes}}", note, 1)

    fonts = "".join(sans_face(n, w) for n, w in (("Regular", 400), ("Medium", 500), ("SemiBold", 600)))
    src = src.replace("/*{{fonts}}*/", fonts + hand_faces())
    src = src.replace("/*{{reveal-css}}*/",
                      (VENDOR / "reset.min.css").read_text() + (VENDOR / "reveal.min.css").read_text())
    for token, name in (("reveal-js", "reveal.min.js"), ("notes-js", "notes.min.js"), ("rough-js", "rough.js")):
        src = src.replace(f"//{{{{{token}}}}}", (VENDOR / name).read_text())

    src = re.sub(r"\{\{phase:(\d)\}\}", lambda m: rail(int(m.group(1))), src)
    videos = []

    def video(m):
        # Demo video inlined as base64 (one offline file); the deck turns it into a blob URL.
        name = m.group(1)
        vid = f"vid-{name}"
        videos.append(f'<script type="application/octet-stream" id="{vid}">'
                      f'{b64((VIDEO / f"{name}.mp4").read_bytes())}</script>'
                      f'<script>deckVideo("{vid}")</script>')
        poster = image_file(VIDEO / f"{name}.png", 1600)
        # Step start times (s) and names, shown as marks on the seek bar.
        chapters = html.escape(json.dumps(json.loads((VIDEO / "chapters.json").read_text()).get(name, []), ensure_ascii=False))
        return (f'<span class="vbox"><video data-b64="{vid}" data-chapters="{chapters}" data-autoplay muted playsinline preload="auto" poster="{poster}"></video>'
                '<span class="vflash"></span>'
                '<span class="vstate"><svg viewBox="0 0 12 12"><path class="i-play" d="M3 1.5v9l7.5-4.5z"/>'
                '<path class="i-pause" d="M2.5 1.5h2.5v9H2.5zM7 1.5h2.5v9H7z"/></svg></span>'
                '<span class="vbar"><span class="vtrack"><span class="vfill"></span><span class="vtip"></span></span>'
                '<span class="vtime"></span></span></span>')
    src = re.sub(r"\{\{video:([\w-]+)\}\}", video, src)
    # Payloads (96% of the file) go last, so the deck starts before they arrive.
    end = "</script>\n</body>"
    assert src.count(end) == 1
    src = src.replace(end, "</script>\n" + "".join(videos) + "\n</body>")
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
