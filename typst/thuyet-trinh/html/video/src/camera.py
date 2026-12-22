"""Composite a recorded session frame by frame: per-pane camera (zoom), dim of the idle
pane, caption bands and the fast-forward badge; pipes RGB frames into ffmpeg.

python3 -I camera.py <work dir>   (reads <work>/job.json written by compose.mjs)
"""
import bisect
import json
import os
import subprocess
import sys

from PIL import Image

work = sys.argv[1]
job = json.load(open(os.path.join(work, "job.json")))
tl, boxes, FPS = job["tl"], job["boxes"], job["fps"]
end = tl["end"] / 1000
W, H = 1920, 1080
ZOOM_IN, ZOOM_OUT, DIM_T, DIM_A = 0.8, 0.7, 0.45, 0.5


def ease(x):
    x = min(1.0, max(0.0, x))
    return 4 * x * x * x if x < 0.5 else 1 - (-2 * x + 2) ** 3 / 2


def glide(keys, t):
    """Value at t of keys (t, target tuple, seconds): each key eases from wherever the last one had got to."""
    frm, to, at, dur = keys[0][1], keys[0][1], 0.0, 0.0
    for kt, target, d in keys[1:]:
        if kt > t:
            break
        k = ease((kt - at) / dur) if dur else 1.0
        frm = tuple(a + (b - a) * k for a, b in zip(frm, to))
        to, at, dur = target, kt, d
    k = ease((t - at) / dur) if dur else 1.0
    return tuple(a + (b - a) * k for a, b in zip(frm, to))


class Pane:
    def __init__(self, name, p):
        self.name, self.vw, self.vh = name, p["width"], p["height"]
        self.dir = os.path.join(job["raw"], name)
        self.times = [f["t"] / 1000 for f in p["frames"]]
        self.files = [f["file"] for f in p["frames"]]
        self.cache = (None, None)
        self.box = boxes[name]
        # Camera keys: (t, rect in CSS px, seconds to get there).
        full = (0.0, 0.0, float(self.vw), float(self.vh))
        self.keys = [(0.0, full, 0.0)]
        for e in tl["events"]:
            if e.get("pane") != name:
                continue
            if e["type"] == "zoom":
                self.keys.append((e["t"] / 1000, self.fit(e["box"], e.get("max", 1.8)), e.get("dur", ZOOM_IN)))
            elif e["type"] == "unzoom":
                self.keys.append((e["t"] / 1000, full, e.get("dur", ZOOM_OUT)))

    def fit(self, b, zmax):
        aspect = self.vw / self.vh
        w, h = b["w"], b["h"]
        if w / h > aspect:
            h = w / aspect
        else:
            w = h * aspect
        z = min(zmax, self.vw / w)
        z = max(1.0, z)
        w, h = self.vw / z, self.vh / z
        cx, cy = b["x"] + b["w"] / 2, b["y"] + b["h"] / 2
        x = min(max(0.0, cx - w / 2), self.vw - w)
        y = min(max(0.0, cy - h / 2), self.vh - h)
        return (x, y, w, h)

    def rect(self, t):
        return glide(self.keys, t)

    def image(self, t):
        i = max(0, bisect.bisect_right(self.times, t) - 1)
        f = self.files[i]
        if self.cache[0] != f:
            self.cache = (f, Image.open(os.path.join(self.dir, f)).convert("RGB"))
        return self.cache[1]

    def render(self, t):
        img = self.image(t)
        s = img.width / self.vw
        x, y, w, h = self.rect(t)
        return img.resize((self.box["w"], self.box["h"]), Image.LANCZOS if w < self.vw - 1 else Image.BICUBIC,
                          box=(x * s, y * s, (x + w) * s, (y + h) * s))


panes = [Pane(n, p) for n, p in tl["panes"].items()]
acts = [(e["t"] / 1000, e["pane"]) for e in tl["events"] if e["type"] == "act"]
dual = len(panes) > 1


def dim(name, t):
    """Opacity of the paper veil on a pane: up while another pane is the active one."""
    if not dual:
        return 0.0
    keys = [(0.0, (0.0,), 0.0)] + [(at, (DIM_A if pn != name else 0.0,), DIM_T) for at, pn in acts]
    return glide(keys, t)[0]


bg = Image.open(os.path.join(work, "bg.png")).convert("RGB")
fg = Image.open(os.path.join(work, "fg.png")).convert("RGBA")
paper = tuple(int(job["paper"][i:i + 2], 16) for i in (1, 3, 5))
caps = [(c["t"], c["until"], Image.open(c["file"]).convert("RGBA")) for c in job["caps"]]
ffimg = Image.open(os.path.join(work, "ff.png")).convert("RGBA") if job["ffWin"] else None
veils = {p.name: Image.new("RGB", (p.box["w"], p.box["h"]), paper) for p in panes}

enc = subprocess.Popen(
    ["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}",
     "-r", str(FPS), "-i", "-", "-vf", "scale=out_color_matrix=bt709:out_range=tv,format=yuv420p",
     "-c:v", "libx264", "-crf", "14", "-preset", "medium", "-colorspace", "bt709", "-color_primaries", "bt709",
     "-color_trc", "bt709", "-color_range", "tv", os.path.join(work, "main.mp4")], stdin=subprocess.PIPE)

n = int(end * FPS)
for k in range(n):
    t = k / FPS
    frame = bg.copy()
    for p in panes:
        im = p.render(t)
        a = dim(p.name, t)
        if a > 0.004:
            im = Image.blend(im, veils[p.name], a)
        frame.paste(im, (p.box["x"], p.box["y"]))
    frame.paste(fg, (0, 0), fg)
    for ct, until, band in caps:
        if ct <= t < until + 0.3:
            al = min(1.0, (t - ct) / 0.3)
            if al < 1:
                b2 = band.copy()
                b2.putalpha(b2.getchannel("A").point(lambda v: int(v * al)))
                frame.paste(b2, (0, job["bandY"]), b2)
            else:
                frame.paste(band, (0, job["bandY"]), band)
    if ffimg and any(a <= t <= b for a, b in job["ffWin"]):
        frame.paste(ffimg, (0, 0), ffimg)
    enc.stdin.write(frame.tobytes())
    if k % 300 == 0:
        print(f"frame {k}/{n}", flush=True)
enc.stdin.close()
sys.exit(enc.wait())
