"""Hand-drawn slide drawings.

Each function returns one SVG. Shapes are plain SVG with colours as
attributes; at load time the deck redraws every shape with rough.js, so
the look is sketched while the geometry stays exact here.
"""
import html
import math

INK = "#1E2B28"
MUTED = "#66716D"
TEAL = "#0B6B5D"
MINT = "#9ED3C5"
MINT2 = "#DDF0EA"
SUN = "#FFE39A"
GREY = "#C9CCC5"
GREY2 = "#ECECE7"
WHITE = "#FFFFFF"


class S:
    def __init__(self, uid: str, w: int, h: int, loop: float = 0):
        """loop: tokens run this many times slower and the whole flow replays once it is all shown."""
        self.uid, self.w, self.h, self.loop = uid, w, h, loop
        self.parts: list[str] = []
        self.opened = False

    # ---- primitives -------------------------------------------------
    def _st(self, stroke, sw, fill, fs, dash, rough, gap=None):
        a = f' stroke="{stroke}" stroke-width="{sw}" fill="{fill or "none"}"'
        if fill:
            a += f' data-fs="{fs}"'
        if gap:
            a += f' data-gap="{gap}"'
        if dash:
            a += f' stroke-dasharray="{dash}"'
        if rough != 1:
            a += f' data-r="{rough}"'
        return a

    def rect(self, x, y, w, h, stroke=INK, fill=None, fs="hachure", r=10, sw=1.8, dash=None, rough=1, gap=None):
        self.parts.append(f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="{r}"'
                          + self._st(stroke, sw, fill, fs, dash, rough, gap) + "/>")

    def box(self, cx, cy, w, h, **k):
        self.rect(cx - w / 2, cy - h / 2, w, h, **k)

    def circle(self, cx, cy, r, stroke=INK, fill=None, fs="hachure", sw=1.8, dash=None, rough=1, gap=None):
        self.parts.append(f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{r}"'
                          + self._st(stroke, sw, fill, fs, dash, rough, gap) + "/>")

    def ellipse(self, cx, cy, rx, ry, stroke=INK, fill=None, fs="hachure", sw=1.8, dash=None):
        self.parts.append(f'<ellipse cx="{cx:.1f}" cy="{cy:.1f}" rx="{rx}" ry="{ry}"'
                          + self._st(stroke, sw, fill, fs, dash, 1) + "/>")

    def line(self, x1, y1, x2, y2, stroke=INK, sw=1.8, dash=None, rough=1):
        self.parts.append(f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}"'
                          + self._st(stroke, sw, None, "", dash, rough) + "/>")

    def path(self, d, stroke=INK, fill=None, fs="hachure", sw=1.8, dash=None, rough=1, gap=None):
        self.parts.append(f'<path d="{d}"' + self._st(stroke, sw, fill, fs, dash, rough, gap) + "/>")

    def poly(self, pts, stroke=INK, fill=None, fs="hachure", sw=1.8, rough=1):
        p = " ".join(f"{x:.1f},{y:.1f}" for x, y in pts)
        self.parts.append(f'<polygon points="{p}"' + self._st(stroke, sw, fill, fs, None, rough) + "/>")

    def text(self, x, y, s, size=22, color=INK, anchor="middle", hand=True, weight=None, rotate=None, attrs=""):
        lines = s.split("\n")
        lh = 1.18
        first = -(len(lines) - 1) * lh / 2
        fam = "h" if hand else "c"
        w = f' font-weight="{weight}"' if weight else ""
        rot = f' transform="rotate({rotate} {x} {y})"' if rotate is not None else ""
        spans = "".join(f'<tspan x="{x}" dy="{first if i == 0 else lh}em">{html.escape(t)}</tspan>'
                        for i, t in enumerate(lines))
        self.parts.append(f'<text class="{fam}" x="{x}" y="{y}" font-size="{size}" fill="{color}"'
                          f' text-anchor="{anchor}" dominant-baseline="central"{w}{rot}{attrs}>{spans}</text>')

    def g(self, transform):
        self.parts.append(f'<g transform="{transform}">')

    def end(self):
        self.parts.append("</g>")

    # ---- arrows -------------------------------------------------------
    def head(self, px, py, ex, ey, color, sw, size=15):
        a = math.atan2(ey - py, ex - px)
        h1 = (ex - size * math.cos(a - 0.45), ey - size * math.sin(a - 0.45))
        h2 = (ex - size * math.cos(a + 0.45), ey - size * math.sin(a + 0.45))
        self.path(f"M{h1[0]:.1f},{h1[1]:.1f} L{ex:.1f},{ey:.1f} L{h2[0]:.1f},{h2[1]:.1f}", stroke=color, sw=sw)
        self.parts[-1] = self.parts[-1].replace("<path ", '<path data-head="1" ', 1)

    def arrow(self, pts, color=INK, sw: float = 2, dash=None, both=False, curve=None):
        """Polyline through pts, or a quadratic curve bent through `curve`."""
        if curve:
            (x1, y1), (x2, y2) = pts[0], pts[-1]
            cx, cy = curve
            self.path(f"M{x1:.1f},{y1:.1f} Q{cx:.1f},{cy:.1f} {x2:.1f},{y2:.1f}", stroke=color, sw=sw, dash=dash)
            self.head(cx, cy, x2, y2, color, sw)
            if both:
                self.head(cx, cy, x1, y1, color, sw)
            return
        d = "M" + " L".join(f"{x:.1f},{y:.1f}" for x, y in pts)
        self.path(d, stroke=color, sw=sw, dash=dash)
        self.head(*pts[-2], *pts[-1], color, sw)
        if both:
            self.head(*pts[1], *pts[0], color, sw)

    # ---- icons (centred on x, y) -------------------------------------
    def person(self, x, y, s=1.0, label=None, color=INK, head=MINT2, size=24):
        self.circle(x, y - 54 * s, 14 * s, stroke=color, fill=head, fs="solid")
        self.line(x, y - 40 * s, x, y, stroke=color, sw=2)
        self.path(f"M{x - 22 * s},{y - 10 * s} L{x},{y - 30 * s} L{x + 22 * s},{y - 10 * s}", stroke=color, sw=2)
        self.path(f"M{x - 17 * s},{y + 34 * s} L{x},{y} L{x + 17 * s},{y + 34 * s}", stroke=color, sw=2)
        if label:
            self.text(x, y + 34 * s + 24, label, size)

    def parcel(self, x, y, s=1.0, fill=SUN):
        k = s
        self.rect(x - 24 * k, y - 14 * k, 48 * k, 36 * k, r=2, fill=fill, fs="hachure", gap=5)
        self.poly([(x - 24 * k, y - 14 * k), (x - 10 * k, y - 28 * k), (x + 38 * k, y - 28 * k), (x + 24 * k, y - 14 * k)], fill=fill, fs="solid")
        self.poly([(x + 24 * k, y - 14 * k), (x + 38 * k, y - 28 * k), (x + 38 * k, y + 8 * k), (x + 24 * k, y + 22 * k)], fill=fill, fs="solid")
        self.line(x + 7 * k, y - 28 * k, x - 7 * k, y - 14 * k, sw=1.4)

    def truck(self, x, y, s=1.0):
        k = s
        self.rect(x - 62 * k, y - 36 * k, 80 * k, 48 * k, r=4, fill=MINT, gap=6)
        self.path(f"M{x + 18 * k},{y - 24 * k} L{x + 42 * k},{y - 24 * k} L{x + 58 * k},{y - 6 * k} L{x + 58 * k},{y + 12 * k} L{x + 18 * k},{y + 12 * k} Z", fill=WHITE, fs="solid")
        self.path(f"M{x + 26 * k},{y - 18 * k} L{x + 40 * k},{y - 18 * k} L{x + 50 * k},{y - 6 * k} L{x + 26 * k},{y - 6 * k} Z", fill=MINT2, fs="solid", sw=1.4)
        self.circle(x - 38 * k, y + 15 * k, 10 * k, fill=INK, fs="solid")
        self.circle(x + 36 * k, y + 15 * k, 10 * k, fill=INK, fs="solid")

    def phone(self, x, y, s=1.0):
        k = s
        self.rect(x - 28 * k, y - 48 * k, 56 * k, 96 * k, r=10, fill=WHITE, fs="solid")
        self.rect(x - 21 * k, y - 38 * k, 42 * k, 68 * k, r=4, fill=MINT2, fs="solid", sw=1.2)
        self.circle(x, y + 39 * k, 3.5 * k, fill=INK, fs="solid", sw=1)

    def server(self, x, y, s=1.0, fill=WHITE):
        for i in range(3):
            yy = y - 39 * s + i * 27 * s
            self.rect(x - 46 * s, yy, 92 * s, 23 * s, r=4, fill=fill, fs="solid")
            self.circle(x - 32 * s, yy + 11.5 * s, 3.5 * s, fill=TEAL, fs="solid", sw=1)
            self.line(x - 18 * s, yy + 11.5 * s, x + 30 * s, yy + 11.5 * s, sw=1.2, stroke=MUTED)

    def db(self, x, y, w=56, h=44, fill=MINT2):
        self.path(f"M{x - w / 2},{y - h / 2} L{x - w / 2},{y + h / 2} Q{x},{y + h / 2 + 16} {x + w / 2},{y + h / 2} L{x + w / 2},{y - h / 2}",
                  fill=fill, fs="solid")
        self.ellipse(x, y - h / 2, w / 2, 8, fill=fill, fs="solid")

    def robot(self, x, y, s=1.0, fill=MINT):
        k = s
        self.line(x, y - 24 * k, x, y - 36 * k)
        self.circle(x, y - 40 * k, 4.5 * k, fill=SUN, fs="solid")
        self.rect(x - 30 * k, y - 24 * k, 60 * k, 46 * k, r=12, fill=fill, fs="hachure", gap=5)
        self.circle(x - 12 * k, y - 4 * k, 5.5 * k, fill=INK, fs="solid", sw=1)
        self.circle(x + 12 * k, y - 4 * k, 5.5 * k, fill=INK, fs="solid", sw=1)
        self.path(f"M{x - 10 * k},{y + 10 * k} Q{x},{y + 16 * k} {x + 10 * k},{y + 10 * k}", sw=1.6)

    def magnifier(self, x, y, s=1.0, fill=MINT2):
        self.circle(x - 6 * s, y - 6 * s, 19 * s, fill=fill, fs="solid", sw=2.2)
        self.line(x + 8 * s, y + 8 * s, x + 26 * s, y + 26 * s, sw=5)

    def shield(self, x, y, s=1.0, fill=MINT):
        k = s
        self.path(f"M{x},{y - 28 * k} L{x + 24 * k},{y - 18 * k} L{x + 24 * k},{y + 2 * k} Q{x + 22 * k},{y + 20 * k} {x},{y + 30 * k} Q{x - 22 * k},{y + 20 * k} {x - 24 * k},{y + 2 * k} L{x - 24 * k},{y - 18 * k} Z",
                  fill=fill, fs="hachure", gap=5)
        self.path(f"M{x - 9 * k},{y} L{x - 2 * k},{y + 8 * k} L{x + 11 * k},{y - 8 * k}", sw=2.6, stroke=TEAL)

    def warn(self, x, y, s=1.0):
        self.poly([(x, y - 24 * s), (x + 27 * s, y + 20 * s), (x - 27 * s, y + 20 * s)], fill=SUN, fs="solid")
        self.text(x, y + 5 * s, "!", size=int(28 * s), hand=False, weight=700)

    def star(self, x, y, r=26, fill=TEAL):
        pts = []
        for i in range(10):
            rr = r if i % 2 == 0 else r * 0.45
            a = -math.pi / 2 + i * math.pi / 5
            pts.append((x + rr * math.cos(a), y + rr * math.sin(a)))
        self.poly(pts, fill=fill, fs="solid", stroke=fill if fill == TEAL else INK)

    def clock(self, x, y, r=14):
        self.circle(x, y, r, fill=WHITE, fs="solid")
        self.line(x, y, x, y - r * 0.65, sw=1.6)
        self.line(x, y, x + r * 0.5, y + r * 0.15, sw=1.6)

    def envelope(self, x, y, s=1.0):
        self.rect(x - 28 * s, y - 19 * s, 56 * s, 38 * s, r=3, fill=WHITE, fs="solid")
        self.path(f"M{x - 28 * s},{y - 19 * s} L{x},{y + 3 * s} L{x + 28 * s},{y - 19 * s}", sw=1.6)

    def eye(self, x, y, s=1.0, crossed=False):
        self.path(f"M{x - 24 * s},{y} Q{x},{y - 20 * s} {x + 24 * s},{y} Q{x},{y + 20 * s} {x - 24 * s},{y} Z", fill=WHITE, fs="solid")
        self.circle(x, y, 7 * s, fill=INK, fs="solid", sw=1)
        if crossed:
            self.line(x - 22 * s, y + 18 * s, x + 22 * s, y - 18 * s, sw=3)

    def lock(self, x, y, s=1.0):
        self.path(f"M{x - 10 * s},{y - 4 * s} L{x - 10 * s},{y - 13 * s} Q{x},{y - 30 * s} {x + 10 * s},{y - 13 * s} L{x + 10 * s},{y - 4 * s}", sw=2.4)
        self.rect(x - 16 * s, y - 5 * s, 32 * s, 24 * s, r=4, fill=SUN, fs="solid")

    def bolt(self, x, y, s=1.0):
        self.poly([(x + 4 * s, y - 30 * s), (x - 14 * s, y + 4 * s), (x, y + 4 * s), (x - 6 * s, y + 30 * s),
                   (x + 16 * s, y - 6 * s), (x + 2 * s, y - 6 * s)], fill=SUN, fs="solid")

    def camera(self, x, y, s=1.0):
        self.rect(x - 32 * s, y - 20 * s, 64 * s, 44 * s, r=8, fill=MINT2, fs="solid")
        self.rect(x - 12 * s, y - 28 * s, 24 * s, 10 * s, r=3, fill=WHITE, fs="solid", sw=1.4)
        self.circle(x, y + 2 * s, 13 * s, fill=WHITE, fs="solid")
        self.circle(x, y + 2 * s, 6 * s, fill=TEAL, fs="solid", sw=1)

    def cloud(self, x, y, s=1.0, fill=GREY2):
        k = s
        self.path(f"M{x - 50 * k},{y + 22 * k} Q{x - 74 * k},{y + 20 * k} {x - 64 * k},{y - 2 * k} Q{x - 62 * k},{y - 26 * k} {x - 34 * k},{y - 22 * k} Q{x - 22 * k},{y - 50 * k} {x + 6 * k},{y - 40 * k} Q{x + 34 * k},{y - 52 * k} {x + 44 * k},{y - 22 * k} Q{x + 74 * k},{y - 18 * k} {x + 64 * k},{y + 10 * k} Q{x + 62 * k},{y + 24 * k} {x + 44 * k},{y + 22 * k} Z",
                  fill=fill, fs="solid")

    def card(self, x, y, s=1.0):
        self.rect(x - 34 * s, y - 22 * s, 68 * s, 44 * s, r=6, fill=MINT2, fs="solid")
        self.line(x - 34 * s, y - 8 * s, x + 34 * s, y - 8 * s, sw=5, stroke=INK)
        self.rect(x - 24 * s, y + 4 * s, 18 * s, 10 * s, r=2, fill=SUN, fs="solid", sw=1.2)

    def listing(self, x, y, s=1.0):
        self.rect(x - 26 * s, y - 30 * s, 52 * s, 60 * s, r=6, fill=WHITE, fs="solid")
        self.rect(x - 19 * s, y - 23 * s, 38 * s, 26 * s, r=3, fill=MINT2, fs="solid", sw=1.2)
        self.line(x - 19 * s, y + 12 * s, x + 14 * s, y + 12 * s, sw=1.6, stroke=MUTED)
        self.line(x - 19 * s, y + 21 * s, x + 4 * s, y + 21 * s, sw=1.6, stroke=MUTED)

    def bubble(self, x, y, w, h, s, tail="left", fill=WHITE, size=22, color=INK):
        self.rect(x - w / 2, y - h / 2, w, h, r=16, fill=fill, fs="solid")
        if tail == "left":
            self.path(f"M{x - w / 2 + 22},{y + h / 2 - 1} L{x - w / 2 + 8},{y + h / 2 + 16} L{x - w / 2 + 40},{y + h / 2 - 1}", fill=fill, fs="solid")
        elif tail == "right":
            self.path(f"M{x + w / 2 - 22},{y + h / 2 - 1} L{x + w / 2 - 8},{y + h / 2 + 16} L{x + w / 2 - 40},{y + h / 2 - 1}", fill=fill, fs="solid")
        self.text(x, y, s, size, color)

    def sticky(self, x, y, w, h, s, fill=SUN, size=24, rot: float = -2, anchor="middle"):
        self.g(f"rotate({rot} {x} {y})")
        self.rect(x - w / 2, y - h / 2, w, h, r=4, fill=fill, fs="solid", sw=1.4)
        tx = x if anchor == "middle" else x - w / 2 + 22
        self.text(tx, y, s, size, anchor=anchor)
        self.end()

    def chip(self, x, y, s, fill=WHITE, size=20, color=INK, stroke=INK):
        w = len(s) * size * 0.46 + 28
        self.rect(x - w / 2, y - 18, w, 36, r=18, fill=fill, fs="solid", stroke=stroke, sw=1.5)
        self.text(x, y, s, size, color)
        return w

    def node(self, cx, cy, w, h, title, sub=None, fill=WHITE, fs="solid", r=12, color=INK, dash=None, size=24):
        self.box(cx, cy, w, h, fill=fill, fs=fs, r=r, dash=dash, stroke=INK if not dash else MUTED)
        if sub:
            self.text(cx, cy - 12, title, size, color)
            self.text(cx, cy + 15, sub, 18, MUTED if color == INK else color)
        else:
            self.text(cx, cy, title, size, color)

    def at(self, t, cls="in", dw=None, style=""):
        """Start a build step: what follows shows at t seconds after the slide opens.
        Strokes draw themselves in dw seconds (0.7 by default)."""
        if self.opened:
            self.parts.append("</g>")
        extra = (f";--dw:{dw}s" if dw else "") + (f";{style}" if style else "")
        self.parts.append(f'<g class="{cls}" style="--d:{t:.2f}s{extra}">')
        self.opened = True

    def click(self, n):
        """A step shown on the n-th click; times inside it count from that click."""
        if self.opened:
            self.parts.append("</g>")
        self.parts.append(f'<g class="fragment stp" data-fragment-index="{n}">')
        self.opened = True

    def grp(self, cls, t=None, style=""):
        """A nested group with its own motion; close it with end()."""
        st = (f"--d:{t:.2f}s;" if t is not None else "") + style
        self.parts.append(f'<g class="{cls}" style="{st}">')

    def ping(self, t, draw):
        """A ring that flashes once at t, drawn by draw() (e.g. a node's outline)."""
        self.grp("ping", t)
        draw()
        self.end()

    def tok(self, d, t, dur, kind="dot", rep=1, pause=0.0):
        """A token that travels path d from t for dur seconds (crisp, not redrawn by rough.js).
        pause: share of each cycle spent waiting at the end before the next lap."""
        shapes = {
            "dot": f'<circle r="15" fill="{TEAL}" opacity=".18"/><circle r="8.5" fill="{TEAL}" stroke="#fff" stroke-width="3"/>',
            "small": f'<circle r="6" fill="{TEAL}" stroke="#fff" stroke-width="2"/>',
            "sun": f'<circle r="15" fill="{SUN}" opacity=".45"/><circle r="9" fill="{SUN}" stroke="{TEAL}" stroke-width="3"/>',
            "parcel": f'<g transform="rotate(-6)"><rect x="-15" y="-12" width="30" height="24" rx="3" fill="{SUN}" stroke="{INK}" stroke-width="2"/>'
                      f'<path d="M-15,-3 H15 M0,-12 V12" stroke="{INK}" stroke-width="1.6"/></g>',
            "coin": f'<circle r="14" fill="{SUN}" stroke="{INK}" stroke-width="2"/><text y="1" font-size="17" text-anchor="middle"'
                    f' dominant-baseline="central" fill="{INK}" font-family="Be Vietnam Pro" font-weight="700">₫</text>',
            "msg": f'<path d="M-24,-15 H24 Q28,-15 28,-11 V9 Q28,13 24,13 H-8 L-18,22 L-16,13 H-24 Q-28,13 -28,9 V-11 Q-28,-15 -24,-15 Z"'
                   f' fill="{MINT2}" stroke="{INK}" stroke-width="2"/><path d="M-17,-6 H17 M-17,3 H8" stroke="{INK}" stroke-width="2" stroke-linecap="round"/>',
            "cmd": f'<rect x="-17" y="-12" width="34" height="24" rx="6" fill="{INK}"/><text x="0" y="1" font-size="14" text-anchor="middle"'
                   f' dominant-baseline="central" fill="#9BE3CF" font-family="monospace" font-weight="700">&gt;_</text>',
        }
        self.parts.append(f'<g class="tok" opacity="0" data-path="{d}" data-at="{t:.2f}" data-dur="{dur:.2f}"'
                          f' data-rep="{rep}" data-pause="{pause}">{shapes[kind]}</g>')

    def render(self, cls="sketch") -> str:
        if self.opened:
            self.parts.append("</g>")
            self.opened = False
        return (f'<svg class="{cls}" data-seed="{sum(map(ord, self.uid))}" viewBox="0 0 {self.w} {self.h}"'
                f'{f' data-loop="{self.loop}"' if self.loop else ""} xmlns="http://www.w3.org/2000/svg" role="img">' + "".join(self.parts) + "</svg>")


# ---- slides -------------------------------------------------------------

PHASES = [("01", "Khảo sát", "hệ thống tương tự"), ("02", "Phân tích", "tác nhân, yêu cầu"),
          ("03", "Thiết kế", "kiến trúc, AI harness"), ("04", "Hiện thực", "ứng dụng, AI"),
          ("05", "Kiểm thử", "kiểm thử tải"), ("06", "Triển khai", "demo")]


def agenda():
    # SDLC cycle: six phases clockwise on an ellipse, the last loops back to the first.
    # Once drawn, a dot runs the whole cycle and each phase lights as it arrives.
    d = S("agenda", 1136, 470)
    cx, cy, rx, ry = 568, 235, 430, 168
    angles = [-120, -60, 0, 60, 120, 180]
    pos = [(cx + rx * math.cos(math.radians(a)), cy + ry * math.sin(math.radians(a))) for a in angles]
    w, h = 220, 92

    def curve(i):
        a1, a2 = math.radians(angles[i] + 17), math.radians(angles[(i + 1) % 6] - 17 + (360 if i == 5 else 0))
        p1 = (cx + rx * math.cos(a1), cy + ry * math.sin(a1))
        p2 = (cx + rx * math.cos(a2), cy + ry * math.sin(a2))
        am = (a1 + a2) / 2
        c = (cx + rx * 1.16 * math.cos(am), cy + ry * 1.16 * math.sin(am))
        return p1, p2, c

    def link(i):
        p1, p2, c = curve(i)
        last = i == 5
        d.arrow([p1, p2], curve=c, color=MUTED if last else INK, sw=2.2, dash="6 8" if last else None)

    for i, ((x, y), (n, name, sub)) in enumerate(zip(pos, PHASES)):
        d.at(0.15 + 0.17 * i)
        if i:
            link(i - 1)
        d.box(x, y, w, h, fill=WHITE, fs="solid", r=14, sw=2)
        d.circle(x - w / 2 + 30, y, 19, fill=TEAL, fs="solid", stroke=TEAL)
        d.text(x - w / 2 + 30, y + 1, n, 19, WHITE, hand=False, weight=600)
        d.text(x + 18, y - 13, name, 30)
        d.text(x + 18, y + 20, sub, 19, MUTED)
    d.at(0.15 + 0.17 * 6)
    link(5)
    # the lap
    start, hop = 1.75, 0.42
    for i in range(6):
        p1, p2, c = curve(i)
        t = start + hop * i
        d.tok(f"M{p1[0]:.1f},{p1[1]:.1f} Q{c[0]:.1f},{c[1]:.1f} {p2[0]:.1f},{p2[1]:.1f}", t, hop - 0.04)
        x, y = pos[(i + 1) % 6]
        d.ping(t + hop - 0.06, lambda x=x, y=y: d.box(x, y, w + 6, h + 6, stroke=TEAL, sw=3.2, r=16))
    return d.render()



def context():
    # On classifieds only listing and chat are on the platform; shipping is done by hand outside it.
    # Steps on the platform land neatly; the ones outside drop in crooked.
    d = S("ctx", 1136, 345)
    d.at(0.1)
    d.rect(20, 110, 450, 220, r=18, stroke=TEAL, sw=2.2)
    d.text(245, 84, "Trên nền tảng", 26, TEAL)
    d.at(0.8)
    d.rect(490, 110, 626, 220, r=18, stroke=MUTED, sw=2, dash="9 8")
    d.text(803, 84, "Ngoài nền tảng, người dùng tự làm", 26, MUTED)
    steps = [(130, "Đăng tin", MINT2), (360, "Trò chuyện,\nchốt giá", MINT2),
             (595, "Tạo đơn vận chuyển\ntrên ứng dụng hãng", GREY2), (803, "Gửi mã vận đơn\nqua tin nhắn", GREY2),
             (1011, "Tự theo dõi đơn", GREY2)]
    tilt = [0, 0, -7, 6, -5]
    for k, (x, label, fill) in enumerate(steps):
        out = k >= 2
        d.at(0.3 + 0.22 * k + (0.4 if out else 0), "in drop" if out else "in", style=f"--r:{tilt[k]}deg")
        if k:
            d.arrow([(steps[k - 1][0] + 97, 220), (x - 97, 220)], color=MUTED if out else INK, dash="5 7" if out else None)
        d.node(x, 220, 190, 120, label, fill=fill, size=24)
    return d.render()


def actors():
    d = S("act", 1136, 520)
    d.box(568, 230, 260, 150, fill=MINT, fs="hachure", r=18, gap=7)
    d.rect(468, 196, 200, 68, r=10, fill=WHITE, fs="solid", stroke=WHITE, sw=0.1)
    d.text(568, 230, "Hệ thống", 40)
    d.person(110, 150, 1.0, "Khách")
    d.text(150, 72, "?", 40, MUTED)
    d.person(110, 390, 1.1, "Người dùng")
    d.chip(205, 335, "mua", fill=MINT2)
    d.chip(205, 377, "bán", fill=SUN)
    d.person(450, 450, 0.9, None)
    d.text(450, 504, "Điều phối viên", 24)
    d.person(690, 450, 0.9, None)
    d.text(690, 504, "Quản trị viên", 24)
    d.rect(438, 424, 24, 10, r=3, fill=TEAL, fs="solid", stroke=TEAL)
    d.rect(678, 424, 24, 10, r=3, fill=TEAL, fs="solid", stroke=TEAL)
    d.truck(1010, 80, 0.9)
    d.text(1010, 140, "Hãng vận chuyển", 24)
    d.card(1010, 245)
    d.text(1010, 290, "Hệ thống thanh toán", 24)
    d.robot(1010, 400, 1.0)
    d.text(1010, 450, "Dịch vụ AI", 24)
    for a, b in (((160, 130), (436, 190)), ((240, 360), (436, 270)), ((450, 375), (510, 307)),
                 ((690, 375), (626, 307)), ((940, 95), (700, 190)), ((965, 245), (700, 235)), ((965, 390), (700, 280))):
        d.line(*a, *b, stroke=MUTED, sw=1.6)
    return d.render()


def cod():
    # All four parties show at once; each click adds one step of the deal.
    d = S("cod", 1136, 520, loop=2)
    d.at(0.1)
    d.phone(568, 72, 1.05)
    d.text(568, 140, "Hệ thống", 26)
    d.at(0.25)
    d.person(150, 300, 1.25, "Người bán", size=28)
    d.parcel(250, 330, 1.1)
    d.at(0.35)
    d.person(990, 300, 1.25, "Người mua", size=28)
    d.at(0.45)
    d.truck(568, 436, 1.25)
    d.text(568, 500, "Hãng vận chuyển", 26)
    sysring = lambda: d.box(568, 72, 78, 118, stroke=TEAL, sw=3.2, r=14)
    # 1 · the buyer orders with COD
    d.click(0)
    d.arrow([(925, 215), (616, 72)], curve=(800, 90))
    d.text(836, 175, "① mua hàng\n(yêu cầu COD)", 24, anchor="end")
    d.tok("M925,215 Q800,90 616,72", 0.05, 0.6)
    d.ping(0.65, sysring)
    # 2 · the seller accepts; the waybill opens on the seller's own carrier account
    d.click(1)
    d.arrow([(205, 215), (520, 72)], curve=(330, 90))
    d.text(300, 175, "② chấp nhận đơn\n(tạo vận đơn)", 24, anchor="start")
    d.tok("M205,215 Q330,90 520,72", 0.05, 0.6)
    d.ping(0.65, sysring)
    d.grp("sub", 0.75)
    d.arrow([(568, 170), (568, 380)], color=MUTED)
    d.text(584, 270, "vận đơn trên tài khoản\nhãng của người bán", 20, MUTED, anchor="start")
    d.end()
    d.tok("M568,170 L568,380", 0.8, 0.55, "small")
    # 3 · the carrier picks the parcel up
    d.click(2)
    d.arrow([(290, 350), (480, 412)], curve=(370, 400))
    d.text(330, 440, "③ lấy hàng", 24, anchor="end")
    d.tok("M250,330 L290,350 Q370,400 480,412", 0.1, 0.75, "parcel")
    d.ping(0.85, lambda: d.box(568, 430, 180, 92, stroke=TEAL, sw=3.2, r=14))
    # 4 · delivery, the buyer checks and pays the driver
    d.click(3)
    d.arrow([(660, 412), (915, 300)], color=TEAL, sw=3, curve=(820, 410))
    d.text(790, 470, "④ giao hàng,\nthu tiền COD", 24, TEAL, anchor="start")
    d.tok("M660,412 Q820,410 915,300", 0.1, 0.8, "parcel")
    d.ping(0.9, lambda: d.box(990, 290, 120, 170, stroke=TEAL, sw=3.2, r=18))
    d.tok("M915,300 Q820,410 660,412", 1.1, 0.75, "coin")
    return d.render()



def orders():
    # Breadth-first over the states: the first state shows on open, each click adds the next
    # level, its states drawn together and a dot running every edge into them at once.
    d = S("ord", 1136, 490)
    d.at(0.1)
    d.circle(40, 190, 9, fill=INK, fs="solid")
    d.arrow([(50, 190), (95, 190)])
    d.node(200, 190, 210, 64, "Chờ tạo đơn", r=32)
    d.tok("M40,190 L95,190", 0.15, 0.35)
    d.ping(0.5, lambda: d.box(200, 190, 222, 76, stroke=TEAL, sw=3.2, r=38))
    # level 2 · out of "Chờ tạo đơn": shipped within 3 days, or cancelled
    d.click(0)
    d.arrow([(305, 190), (445, 190)])
    d.text(375, 160, "gửi hàng", 24)
    d.circle(345, 226, 13, fill=WHITE, fs="solid")
    d.grp("tick", 0.3, "transform-origin:345px 226px")
    d.line(345, 226, 345, 226 - 13 * 0.65, sw=1.6)
    d.line(345, 226, 345 + 13 * 0.5, 226 + 13 * 0.15, sw=1.6)
    d.end()
    d.text(366, 227, "3 ngày", 22, MUTED, "start")
    d.arrow([(200, 222), (200, 410), (455, 410)], color=MUTED, dash="6 6")
    d.text(215, 330, "hủy, quá hạn", 22, MUTED, "start")
    d.grp("lv", 0.45)
    d.node(540, 190, 190, 64, "Đang giao", fill=MINT, fs="hachure", r=32)
    d.node(540, 410, 170, 58, "Đã hủy", fill=GREY2, r=29, dash="6 6")
    d.end()
    d.tok("M305,190 L445,190", 0.05, 0.6)
    d.tok("M200,222 L200,410 L455,410", 0.05, 0.6)
    d.ping(0.65, lambda: d.box(540, 190, 202, 76, stroke=TEAL, sw=3.2, r=38))
    d.ping(0.65, lambda: d.box(540, 410, 182, 70, stroke=TEAL, sw=3.2, r=35))
    # level 3 · out of "Đang giao": delivered, or not
    d.click(1)
    d.arrow([(630, 172), (805, 92)])
    d.text(700, 108, "người mua nhận", 24, anchor="end")
    d.text(760, 150, "hoặc tự động sau 3 ngày", 20, MUTED, "start")
    d.arrow([(630, 208), (795, 290)])
    d.text(722, 222, "từ chối, thất lạc", 24, anchor="start")
    d.grp("lv", 0.45)
    d.node(910, 80, 210, 64, "Hoàn tất", fill=TEAL, color=WHITE, r=32)
    d.node(910, 300, 230, 64, "Giao không thành", r=32)
    d.end()
    d.tok("M630,172 L805,92", 0.05, 0.55)
    d.tok("M630,208 L795,290", 0.05, 0.55)
    d.ping(0.6, lambda: d.box(910, 80, 226, 80, stroke=TEAL, sw=3.4, r=40))
    d.ping(0.6, lambda: d.box(910, 300, 246, 80, stroke=TEAL, sw=3.2, r=40))
    return d.render()



def coordination():
    # Three ways modules talk, each with when to use it and one example.
    d = S("crd", 1136, 440)
    cols = [(196, "Sequential call", "trên Restate", "Sau khi chốt đơn, module đơn hàng\nyêu cầu module tin đăng khóa tin\nđể người dùng khác không vô tình\ntrả giá tiếp tin đăng đó"),
            (568, "Durable workflow", "trên Restate", "Luồng tạo đơn bị lỗi ở bước\ntạo vận đơn, khi chạy lại sẽ\nkhông tạo dữ liệu trùng"),
            (940, "Message queue", "thêm kỹ thuật transactional outbox", "Module tin đăng báo cho\ncác module khác tin đã bị ẩn\nmà không cần gọi từng module")]
    for x, name, when, ex in cols:
        d.text(x, 190, name, 32)
        d.text(x, 240, when, 22, MUTED)
        d.box(x, 365, 340, 130, fill=MINT2, fs="solid", r=12)
        d.text(x, 365, ex, 22)
    d.box(146, 90, 60, 60, fill=WHITE, fs="solid", r=8)
    d.box(246, 90, 60, 60, fill=WHITE, fs="solid", r=8)
    d.arrow([(180, 80), (212, 80)])
    d.arrow([(212, 100), (180, 100)])
    # publisher -> queue of messages -> fan-out to each subscriber
    d.box(832, 90, 44, 44, fill=WHITE, fs="solid", r=6)
    d.arrow([(856, 90), (874, 90)])
    d.box(928, 90, 100, 44, fill=WHITE, fs="solid", r=8)
    for i in range(3):
        d.box(900 + i * 26, 90, 18, 30, fill=MINT, fs="solid", r=3, sw=1.4)
    for y in (56, 90, 124):
        d.arrow([(982, 90), (1034, y)])
        d.box(1050, y, 26, 26, fill=WHITE, fs="solid", r=5)
    for i in range(3):
        d.box(508 + i * 60, 90, 44, 44, fill=MINT if i < 2 else WHITE, fs="solid", r=6)
    d.arrow([(531, 90), (542, 90)])
    d.arrow([(591, 90), (602, 90)])
    return d.render()


def durable():
    d = S("dur", 1136, 320)
    y, W, H = 210, 190, 84
    xs = [110, 336, 562, 788, 1014]
    steps = [("Kiểm đơn", None), ("Giữ chỗ tin", None), ("Gọi hãng", "mã = mã đơn"),
             ("Lưu “đang giao”", None), ("Hẹn giờ", None)]
    for i, (x, (t, s)) in enumerate(zip(xs, steps)):
        d.node(x, y, W, H, t, s, fill=MINT2 if i < 3 else WHITE, size=26)
        if i < 4:
            d.arrow([(x + W / 2, y), (xs[i + 1] - W / 2 - 2, y)])
        if i < 3:
            d.text(x, y + 72, "✓ đã ghi nhật ký", 21, TEAL)
    cx = (xs[2] + xs[3]) / 2
    d.line(cx, y - 70, cx, y + 70, sw=2.4, dash="3 7")
    d.bolt(cx, y - 96, 1.1)
    d.text(cx + 26, y - 96, "sự cố máy chủ", 24, anchor="start")
    d.arrow([(cx - 18, y - 70), (xs[0], y - H / 2 - 6)], dash="8 7", curve=(300, 40))
    d.text(250, 70, "thực thi lại: bước đã ghi dùng kết quả cũ", 24, anchor="middle")
    return d.render()


def ai_overview():
    d = S("ai", 1136, 360)
    cols = [(160, "Điền tin từ video", "cho người bán"), (430, "Tìm bằng câu, ảnh", "cho người mua"),
            (706, "Cảnh báo lừa đảo", "trong trò chuyện"), (976, "Trợ lý AI", "cho nhân viên")]
    for x, t, f in cols:
        d.circle(x, 110, 80, fill=MINT2, fs="solid", stroke=GREY)
        d.text(x, 240, t, 30)
        d.chip(x, 296, f, fill=SUN, size=22)
    d.camera(160, 110, 1.4)
    d.magnifier(432, 112, 1.6)
    d.bubble(690, 100, 96, 60, "", "left", fill=WHITE)
    d.shield(736, 124, 1.0)
    d.robot(966, 120, 1.25)
    d.person(1022, 140, 0.6)
    return d.render()


def search():
    d = S("src", 800, 480)
    d.bubble(130, 56, 230, 66, "xe đạp thể thao\ncũ dưới 5 triệu", "left", size=21)
    d.robot(400, 62, 1.0)
    d.text(400, 122, "mô hình diễn giải", 22)
    d.arrow([(250, 56), (360, 56)])
    d.arrow([(440, 56), (520, 56)])
    d.chip(590, 36, "xe đạp", fill=MINT2)
    d.chip(700, 36, "dưới 5tr", fill=MINT2)
    d.chip(610, 80, "đã dùng", fill=MINT2)
    bus1, bus2 = 196, 330
    lists = [(95, "BM25"), (388, "Vector văn bản"), (680, "Vector ảnh")]
    d.path(f"M640,104 L640,{bus1}", sw=2)
    d.line(95, bus1, 680, bus1, sw=2)
    for x, t in lists:
        d.node(x, 262, 170, 60, t, fill=WHITE, size=24)
        d.arrow([(x, bus1), (x, 230)])
        d.line(x, 293, x, bus2, sw=2)
    d.line(95, bus2, 680, bus2, sw=2)
    d.node(330, 410, 350, 70, "Hợp nhất kết quả bằng RRF", fill=MINT2, size=26)
    d.node(650, 410, 190, 64, "Kết quả", fill=TEAL, color=WHITE, size=26)
    d.arrow([(330, bus2), (330, 373)])
    d.arrow([(505, 410), (553, 410)])
    return d.render()


def videofill():
    d = S("vfill", 820, 500)
    d.node(130, 56, 220, 70, "Ảnh", "ảnh món hàng", fill=MINT2)
    d.node(500, 56, 280, 70, "Video 3–35 giây", "quay món hàng, nói kèm", fill=MINT2)
    d.node(390, 196, 250, 70, "Tối đa 8 khung hình", "chọn ảnh rõ nét", fill=WHITE)
    d.node(670, 196, 270, 70, "Giọng nói → văn bản", "nếu có giọng nói", fill=WHITE)
    d.arrow([(130, 92), (130, 318), (350, 318)])
    d.path("M500,92 L500,120")
    d.arrow([(500, 120), (390, 120), (390, 160)])
    d.arrow([(500, 120), (670, 120), (670, 160)])
    d.robot(400, 318, 1.0)
    d.text(400, 378, "LLM viết tin", 22)
    d.arrow([(390, 232), (390, 270)])
    d.arrow([(670, 232), (450, 300)], curve=(650, 290))
    d.arrow([(452, 330), (500, 330)])
    d.chip(565, 318, "Tiêu đề", fill=MINT2, size=20)
    d.chip(665, 318, "Mô tả", fill=MINT2, size=20)
    d.path("M565,336 L565,348 L665,348 L665,336")
    d.arrow([(615, 348), (615, 364)])
    d.chip(625, 382, "Danh mục", fill=MINT2, size=20)
    d.arrow([(400, 392), (400, 422)])
    d.rect(140, 428, 520, 62, r=14, fill=SUN, fs="solid")
    d.text(400, 460, "Người bán đối chiếu thông tin", 24)
    return d.render()


def scam():
    d = S("scam", 820, 500)
    d.bubble(200, 44, 360, 60, "Cọc 500k vào VCB 1036 2849 57 nha", "left", size=22)
    d.arrow([(200, 82), (200, 118)])
    d.bubble(200, 152, 360, 60, "Cọc 500k vào VCB [số tài khoản]", "left", fill=GREY2, size=22)
    d.text(400, 152, "che dữ liệu\ncá nhân", 20, MUTED, "start")
    d.arrow([(200, 190), (200, 226)])
    d.robot(200, 278, 1.0)
    d.magnifier(250, 296, 0.6)
    d.chip(470, 250, "yêu cầu chuyển tiền trước", fill=SUN, size=20)
    d.chip(470, 294, "trao đổi ngoài ứng dụng", fill=SUN, size=20)
    d.arrow([(258, 270), (322, 270)], color=MUTED, sw=1.6)
    d.arrow([(200, 330), (200, 372)])
    d.rect(60, 380, 280, 66, r=14, fill=SUN, fs="solid")
    d.warn(100, 412, 0.7)
    d.text(214, 413, "Có thể là lừa đảo", 24)
    return d.render()


def agent():
    # Told as a story, one step after another: the request reaches the agent, its command
    # carries the staff's rights, a read goes through, a write waits for the staff's approval.
    d = S("agt", 1136, 500, loop=1)
    srv = lambda: d.box(810, 300, 116, 104, stroke=TEAL, sw=3, r=14)
    db = lambda: d.box(1020, 304, 96, 92, stroke=TEAL, sw=3, r=14)
    d.at(0.1)
    d.person(110, 300, 1.25, "Nhân viên", size=26)
    d.at(0.35, "in typing")
    d.bubble(260, 120, 360, 56, "Kiểm tra nội dung tin đăng này", "left", fill=MINT2, size=22)
    # 1 · the request reaches the agent in its sandbox
    d.at(1.6)
    d.rect(370, 200, 250, 200, r=18, fill=None, dash="9 7", stroke=MUTED, sw=2)
    d.text(495, 226, "sandbox", 22, MUTED)
    d.grp("bob", style="--p:2.3s")
    d.robot(495, 310, 1.4)
    d.end()
    d.tok("M240,150 Q400,160 450,285", 2.4, 1.1, "msg")
    d.ping(3.5, lambda: d.box(495, 300, 262, 212, stroke=TEAL, sw=3, r=20))
    # 2 · each command goes out with the agent's and the staff's rights
    d.at(3.6)
    d.arrow([(625, 300), (735, 300)])
    d.text(680, 274, "mỗi lệnh", 22, MUTED)
    d.server(810, 300, 1.0)
    d.text(740, 214, "quyền của agent\nvà của nhân viên", 21)
    d.tok("M560,300 L735,300", 4.3, 0.9, "cmd")
    d.ping(5.2, srv)
    d.grp("snap", 5.2)
    d.lock(860, 250, 0.9)
    d.end()
    # 3 · a read goes straight through
    d.at(5.6)
    d.arrow([(860, 300), (958, 300)])
    d.db(1020, 300, 70, 54)
    d.text(1020, 368, "database", 22)
    d.tok("M860,300 L958,300", 6.3, 0.7, "small")
    d.ping(7.0, db)
    # 4 · a write waits for the staff to approve it
    d.at(7.4)
    d.arrow([(790, 345), (705, 440)], curve=(770, 430))
    d.rect(370, 420, 330, 70, r=12, fill=SUN, fs="solid")
    d.text(445, 455, "Ẩn tin?", 26)
    d.grp("press", style="transform-origin:565px 455px;--p:10.4s")
    d.chip(565, 455, "Duyệt", fill=TEAL, color=WHITE, stroke=TEAL, size=20)
    d.end()
    d.chip(650, 455, "Từ chối", fill=WHITE, size=20)
    d.at(8.4)
    d.arrow([(366, 455), (170, 380)], curve=(220, 460))
    d.tok("M366,455 Q220,460 170,380", 9.0, 0.9)
    d.ping(9.9, lambda: d.circle(110, 230, 30, stroke=TEAL, sw=3))
    d.ping(10.4, lambda: d.box(565, 455, 96, 48, stroke=TEAL, sw=3, r=24))
    # 5 · once approved, the write goes through
    d.tok("M705,440 Q770,430 790,345", 11.0, 0.8, "sun")
    d.ping(11.8, srv)
    d.tok("M860,300 L958,300", 12.0, 0.7, "sun")
    d.ping(12.7, db)
    return d.render()



def chotot():
    # Link by a code in the Chợ Tốt bio, bring listings over, then an hourly check.
    d = S("cht", 1136, 480)
    # 1 · profile card with the code in its bio
    d.rect(86, 22, 220, 116, r=12, fill=WHITE, fs="solid")
    d.circle(128, 62, 22, fill=MINT2, fs="solid")
    d.line(162, 54, 280, 54, sw=5)
    d.line(162, 74, 250, 74, sw=1.6, stroke=MUTED)
    d.chip(196, 110, "SN-7K4Q2M", fill=SUN, size=20)
    # 2 · Chợ Tốt listing -> model -> listing here
    d.listing(468, 70, 1.1)
    d.text(468, 124, "Chợ Tốt", 20, MUTED)
    d.arrow([(506, 70), (530, 70)])
    d.robot(568, 82, 1.0)
    d.arrow([(606, 70), (630, 70)])
    d.listing(668, 70, 1.1)
    d.text(668, 124, "tin đăng mới", 20, MUTED)
    # 3 · hourly check
    d.clock(940, 78, 40)
    d.arrow([(990, 46), (962, 128)], curve=(1030, 112))
    cols = [(196, "1 · Liên kết", "bằng mã, không cần mật khẩu", "Ghi mã vào phần\ngiới thiệu trên Chợ Tốt"),
            (568, "2 · Mang tin sang", "chọn tối đa 20 tin", "AI viết tin, chép ảnh\nrồi đăng"),
            (940, "3 · Kiểm tra mỗi giờ", "người bán bật tắt từng việc", "Đổi giá, ẩn tin đã gỡ,\nmang tin mới sang")]
    for x, name, sub, body in cols:
        d.text(x, 190, name, 32)
        d.text(x, 232, sub, 22, MUTED)
        d.box(x, 320, 340, 100, fill=MINT2, fs="solid", r=12)
        d.text(x, 320, body, 24)
    d.arrow([(368, 320), (396, 320)])
    d.arrow([(740, 320), (768, 320)])
    d.rect(276, 410, 584, 58, r=14, fill=SUN, fs="solid")
    d.text(568, 439, "Chỉ đọc Chợ Tốt, không lấy thông tin liên lạc", 23)
    return d.render()



def harness():
    # For a lay audience: a question goes in, the AI thinks, acts, looks at the result
    # and goes round again until it can answer. Once drawn, the question runs the loop twice.
    d = S("hrn", 1136, 480, loop=2.5)
    d.at(0.1)
    d.person(130, 250, 1.1, "Nhân viên", size=24)
    d.bubble(250, 80, 300, 60, "Tin này có lừa đảo không?", size=24)
    d.at(0.35)
    d.rect(470, 30, 560, 420, r=18, fill=MINT2, fs="solid", sw=2)
    d.text(494, 64, "AI harness", 28, anchor="start")
    top, left, right = (750, 135), (610, 350), (890, 350)
    d.at(0.6)
    d.arrow([(175, 225), (632, 128)], curve=(420, 120))
    d.text(340, 150, "câu hỏi", 22, MUTED)
    d.node(*top, 230, 84, "Suy nghĩ", "hỏi mô hình AI", fill=WHITE, size=28)
    d.at(0.85)
    d.arrow([(670, 177), (610, 304)], curve=(610, 210))
    d.node(*left, 230, 88, "Làm", "tra dữ liệu, chạy lệnh", fill=WHITE, size=28)
    d.at(1.05)
    d.arrow([(725, 350), (772, 350)])
    d.node(*right, 230, 88, "Xem kết quả", fill=WHITE, size=28)
    d.at(1.25)
    d.arrow([(890, 304), (830, 177)], curve=(890, 210))
    d.text(750, 255, "lặp lại đến khi\ncó câu trả lời", 22, MUTED)
    d.at(1.55)
    d.arrow([(632, 160), (185, 290)], curve=(430, 320))
    d.text(330, 328, "câu trả lời", 22, TEAL)
    # the run
    ring = {"top": lambda: d.box(*top, 242, 96, stroke=TEAL, sw=3.2, r=14),
            "left": lambda: d.box(*left, 242, 100, stroke=TEAL, sw=3.2, r=14),
            "right": lambda: d.box(*right, 242, 100, stroke=TEAL, sw=3.2, r=14),
            "you": lambda: d.circle(130, 191, 26, stroke=TEAL, sw=3.2)}
    T = 2.2
    d.tok("M175,225 Q420,120 632,128", T, 0.6)
    d.ping(T + 0.6, ring["top"])
    for k in range(2):
        b = T + 0.7 + k * 1.6
        d.tok("M670,177 Q610,210 610,304", b, 0.45)
        d.ping(b + 0.45, ring["left"])
        d.tok("M725,350 L772,350", b + 0.55, 0.3)
        d.ping(b + 0.85, ring["right"])
        d.tok("M890,304 Q890,210 830,177", b + 0.95, 0.45)
        d.ping(b + 1.4, ring["top"])
    end = T + 0.7 + 2 * 1.6
    d.tok("M632,160 Q430,320 185,290", end, 0.6, "sun")
    d.ping(end + 0.6, ring["you"])
    return d.render()



def sandbox():
    # Data can carry an instruction; the sandbox has three ways out and holds nothing worth taking.
    d = S("sbx", 1136, 500)
    d.listing(70, 120, 1.3)
    d.bubble(210, 40, 300, 58, "“chạy pip install sn-helper”", "left", fill=SUN, size=21)
    d.text(70, 186, "nội dung\nngười dùng", 20, MUTED)
    d.arrow([(118, 140), (300, 210)], curve=(200, 210))
    d.rect(300, 110, 340, 330, r=18, fill=MINT2, fs="solid", dash="9 7", stroke=INK, sw=2)
    d.text(470, 150, "Sandbox của lượt hỏi", 26)
    d.robot(470, 236, 1.3)
    d.text(470, 340, "không mạng\nkhông giữ khóa", 22, MUTED)
    exits = [(100, "Broker", "máy chủ gọi API với quyền nhân viên", SUN, None),
             (260, "Proxy gói", "chặn gói mới phát hành dưới 7 ngày", WHITE, None),
             (420, "Proxy Internet", "chỉ tên miền được duyệt", WHITE, "8 6")]
    for y, name, sub, fill, dash in exits:
        d.arrow([(640, 260 + (y - 260) * 0.25), (742, y)], dash=dash)
        d.box(930, y, 370, 96, fill=fill, fs="solid", r=12, dash=dash, stroke=INK if not dash else MUTED)
        d.text(930, y - 16, name, 26)
        d.text(930, y + 20, sub, 19, MUTED)
    d.text(655, 468, "khi quản trị\nviên bật", 18, MUTED)
    return d.render()


def context_layers():
    # What the model reads: a fixed system prompt, then a history that only grows.
    d = S("ctx", 1136, 500)
    d.text(250, 16, "Mô hình đọc", 24, MUTED)
    layers = [("Chỉ dẫn của agent", "quản trị viên", SUN), ("Quy ước trang điều hành", "máy chủ", WHITE),
              ("Cách dùng sandbox", "den", MINT2), ("Danh sách công cụ", "den", MINT2), ("Kỹ năng", "den", MINT2)]
    for i, (t, who, fill) in enumerate(layers):
        y = 64 + i * 50
        d.rect(40, y - 22, 420, 44, r=8, fill=fill, fs="solid", sw=1.6)
        d.text(60, y, t, 22, anchor="start")
        d.text(440, y, who, 18, MUTED, anchor="end")
    d.text(500, 164, "system\nprompt", 18, MUTED, anchor="start")
    d.path("M478,46 Q490,46 490,60 L490,264 Q490,278 478,278", sw=1.6)
    for i, t in enumerate(["câu hỏi", "lệnh", "kết quả", "…", "bước mới"]):
        y = 334 + i * 36
        d.rect(40 + i * 18, y - 15, 220, 30, r=6, fill=WHITE if i < 4 else TEAL, fs="solid", sw=1.4,
               stroke=INK if i < 4 else TEAL)
        d.text(150 + i * 18, y, t, 19, INK if i < 4 else WHITE)
    d.path("M370,316 Q382,316 382,330 L382,454 Q382,468 370,468", sw=1.6)
    d.text(396, 392, "lịch sử chỉ thêm\nvào cuối, prompt\ncache dùng lại", 18, MUTED, anchor="start")
    rows = [(96, "Đầu ra dài", "quá 4 KB thì lưu ra tệp,\nmô hình đọc đầu, cuối rồi tìm"),
            (250, "Dữ liệu cá nhân", "số điện thoại, tài khoản ngân hàng\nđọc thành [hidden: PHONE_1]"),
            (404, "Trò chuyện dài", "mô hình tóm tắt phần cũ,\nlịch sử gốc vẫn được lưu")]
    for y, t, sub in rows:
        d.box(870, y, 420, 120, fill=WHITE, fs="solid", r=12)
        d.text(870, y - 28, t, 26)
        d.text(870, y + 18, sub, 19, MUTED)
    return d.render()


def harness_eval():
    # Experiment 0009 (den repo, runs E0009-r3 before and E0009-r4 after): 7 models x 5 trials.
    d = S("hev", 1136, 500)
    for i, t in enumerate(["Chạy trước", "Thay đổi harness", "Chạy sau"]):
        x = 240 + i * 330
        d.box(x, 56, 260, 72, fill=SUN if i == 1 else MINT2, fs="solid", r=12)
        d.text(x, 56, t, 26)
        if i < 2:
            d.arrow([(x + 132, 56), (x + 196, 56)])
    d.text(640, 150, "Lệnh hủy đơn không trả nội dung · 7 mô hình × 5 lần", 21, MUTED)
    # bar chart: share of 35 trials read right
    x0, x1, top, bot = 200, 1080, 190, 430
    Y = lambda v: bot - v / 35 * (bot - top)
    for t in (0, 35):
        d.line(x0, Y(t), x1, Y(t), stroke=GREY, sw=1, rough=0.3)
    d.text(x0 - 12, Y(35), "35/35", 18, MUTED, anchor="end")
    d.text(x0 - 12, Y(0), "0", 18, MUTED, anchor="end")
    groups = [(420, "Lệnh hủy đã xong", 11, 33), (860, "Lệnh hủy đang chờ", 17, 33)]
    for cx, name, before, after in groups:
        for dx, v, fill, stroke in ((-70, before, WHITE, INK), (70, after, TEAL, TEAL)):
            d.rect(cx + dx - 52, Y(v), 104, bot - Y(v), r=4, fill=fill, fs="solid" if fill == TEAL else "hachure",
                   stroke=stroke, sw=1.8, rough=0.6)
            d.text(cx + dx, Y(v) - 20, f"{v}/35", 22)
        d.text(cx, bot + 30, name, 24)
    d.rect(560, 470, 22, 22, r=3, fill=WHITE, fs="hachure", rough=0.5)
    d.text(592, 481, "trước", 20, anchor="start")
    d.rect(680, 470, 22, 22, r=3, fill=TEAL, fs="solid", stroke=TEAL, rough=0.5)
    d.text(712, 481, "sau", 20, anchor="start")
    d.text(x0 - 60, (top + bot) / 2, "lượt đọc đúng", 20, MUTED, rotate=-90)
    return d.render()


def results():
    # k6 capacity runs, 19/12/2026: 3500-5000 from one run, 5500 from the next; p95 per step hold.
    # The line draws itself; each step pops as the pen reaches it, the last one breaks the target.
    d = S("res", 1136, 510)
    ccu = [3500, 4000, 4500, 5000, 5500]
    p95 = [9, 39, 13, 18, 207]  # listing screen, the first to miss its target
    top, bot, lo, hi, peak, limit, ymax = 110, 410, 3000, 6000, 5000, 200, 300
    x0, x1 = 110, 700

    def vn(n):
        return f"{n:,}".replace(",", ".")

    X = lambda c: x0 + (c - lo) / (hi - lo) * (x1 - x0)
    Y = lambda v: bot - min(v, ymax) / ymax * (bot - top)
    pts = [(X(c), Y(v)) for c, v in zip(ccu, p95)]
    seg = [math.dist(a, b) for a, b in zip(pts, pts[1:])]
    run = [sum(seg[:i]) / sum(seg) for i in range(len(pts))]
    t0, dw = 0.75, 1.5
    over = t0 + dw + 0.1
    d.at(0.1)
    d.text(568, 22, "Đạt mọi ngưỡng đến 5.000 người dùng đồng thời, không có yêu cầu lỗi", 26)
    d.text((x0 + x1) / 2, top - 42, "Độ trễ p95 khi mở tin đăng", 24, INK)
    d.text(x0 - 66, (top + bot) / 2, "Độ trễ p95 (ms)", 20, MUTED, rotate=-90)
    # past the last step that met every target
    d.at(over)
    d.rect(X(peak), top - 10, X(hi) - X(peak), bot - top + 10, r=0, stroke="none", fill=GREY2, fs="solid")
    d.at(0.3)
    for t in [0, 100, 200, 300]:
        d.line(x0, Y(t), x1, Y(t), stroke=GREY, sw=1, rough=0.3)
        d.text(x0 - 12, Y(t), vn(t), 18, MUTED, anchor="end")
    for c in range(lo, hi + 1, 500):
        d.text(X(c), bot + 24, vn(c), 18, MUTED)
    d.line(x0, bot, x1, bot, sw=1.6, rough=0.4)
    d.text((x0 + x1) / 2, bot + 56, "Số người dùng đồng thời", 20, MUTED)
    d.line(x0, Y(limit), x1, Y(limit), stroke=INK, sw=1.6, dash="7 7", rough=0.3)
    d.text(x0 + 8, Y(limit) - 16, f"ngưỡng {limit} ms", 18, anchor="start")
    d.at(t0, dw=dw, style="--ease:linear")
    d.path("M" + " L".join(f"{x:.1f} {y:.1f}" for x, y in pts), stroke=TEAL, sw=2.6, rough=0.5)
    for (x, y), c, v, f in zip(pts, ccu, p95, run):
        t = t0 + dw * f
        d.at(t, "popin")
        d.circle(x, y, 7, stroke=TEAL, fill=SUN if c == peak else WHITE, fs="solid", sw=2.2, rough=0.4)
        if c >= peak:
            d.text(x - 10, y - 22, f"{v} ms", 19, anchor="end")
        if c == peak:
            d.ping(t + 0.1, lambda x=x, y=y: d.circle(x, y, 16, stroke=TEAL, sw=3))
        if c > peak:
            d.ping(t + 0.1, lambda x=x, y=y: d.circle(x, y, 18, stroke=INK, sw=3))
    d.at(over + 0.1)
    d.text((X(peak) + x1) / 2, bot - 18, "vượt ngưỡng", 18, MUTED)
    # load at the peak step and the test environment, dev stack data on 19/12/2026
    tiles = [("Tải ở 5.000 người", "1.060 yêu cầu/giây", 1060, "{} yêu cầu/giây"),
             ("Dữ liệu", "109.869 tin đăng", 109869, "{} tin đăng"),
             ("Phần cứng, 1 máy", "8 nhân, 32 GB RAM", None, None)]
    x, w, h, gap = 790, 340, 122, 22
    for i, (label, value, n, fmt) in enumerate(tiles):
        t = over + 0.25 + 0.15 * i
        d.at(t, "in slide")
        y = 80 + i * (h + gap)
        d.rect(x, y, w, h, fill=WHITE, fs="solid", r=10, sw=1.4, rough=0.5)
        d.text(x + 24, y + 30, label, 20, MUTED, anchor="start")
        attrs = f' data-count="{n}" data-fmt="{fmt}" data-at="{t + 0.2:.2f}"' if n else ""
        d.text(x + 24, y + 78, value, 28, anchor="start", attrs=attrs)
    return d.render()


def conclusion():
    # Three notes slap onto the board, then each point is written on its note.
    d = S("end", 1136, 500)
    cols = [(196, MINT2, -1.5, "Kết luận", ["Nền tảng C2C\ngiao dịch COD", "AI harness có sandbox\nvà phê duyệt", "5.000 người dùng\nđồng thời"]),
            (568, WHITE, 1, "Hạn chế", ["Hãng vận chuyển\ncòn giả lập", "Chi phí AI\ncòn cao", "Chạy trên\nmột máy chủ"]),
            (940, SUN, -1, "Đề xuất", ["Kết nối thật\nGHN, GHTK", "Tự finetune\nmột mô hình SLM riêng", "Mở rộng ra\nnhiều máy chủ"])]
    for k, (x, fill, rot, head, items) in enumerate(cols):
        t = 0.15 + 0.3 * k
        d.at(t, "in slap", style=f"--r:{-rot * 5}deg")
        d.g(f"rotate({rot} {x} 250)")
        d.rect(x - 170, 20, 340, 460, r=6, fill=fill, fs="solid", sw=1.4)
        d.text(x, 70, head, 34)
        d.line(x - 120, 100, x + 120, 100, sw=1.6, stroke=MUTED)
        d.end()
        for i, txt in enumerate(items):
            d.at(1.05 + 0.3 * k + 0.16 * i)
            d.g(f"rotate({rot} {x} 250)")
            yy = 180 + i * 110
            d.text(x - 140, yy - 12 * txt.count("\n"), "•", 24, anchor="start")
            d.text(x - 120, yy, txt, 24, anchor="start")
            d.end()
    return d.render()



def requirements():
    # One lane per actor: users follow the item's journey, staff work on the console.
    d = S("req", 1136, 450)
    x0, x1 = 175, 1116

    # users: the journey of one item
    y, h, tip = 10, 150, 24
    steps = [("Tài khoản\nvà định danh", "điện thoại,\nGoogle"), ("Đăng bán", "ảnh, video,\nAI điền tin"),
             ("Khám phá", "tìm bằng câu,\nbằng ảnh"), ("Trao đổi\nvà giao dịch", "trả giá, COD,\ncảnh báo lừa đảo"),
             ("Hậu giao dịch", "đánh giá hai chiều")]
    w = (x1 - x0 - 4 * 4) / 5
    for i, (t, sub) in enumerate(steps):
        d.at(0.2 + 0.13 * i, "in slide")
        x = x0 + i * (w + 4)
        pts = [(x, y), (x + w - tip, y), (x + w, y + h / 2), (x + w - tip, y + h), (x, y + h)]
        if i:
            pts.append((x + tip, y + h / 2))
        d.poly(pts, fill=MINT2 if i % 2 == 0 else WHITE, fs="solid", sw=1.8)
        tx = x + w / 2 + (6 if i else -6)
        d.text(tx, y + 44, t, 24)
        d.text(tx, y + 110, sub, 18, MUTED)

    # staff: two roles on the console
    rows = [(200, "Điều phối viên", [("Xử lý báo cáo vi phạm", "ẩn tin, tạm khóa tài khoản"),
                                     ("Phiếu hỗ trợ, góp ý", "trả lời người dùng"),
                                     ("Trợ lý AI", "hỏi trên từng ca, duyệt đề xuất")]),
            (340, "Quản trị viên", [("Tài khoản điều phối viên", "tạo, phân quyền"),
                                    ("Nhật ký kiểm toán", "tra cứu thao tác"),
                                    ("Cài đặt AI", "mô hình, ngân sách")])]
    bw = (x1 - x0 - 2 * 14) / 3
    for r, (y, role, boxes) in enumerate(rows):
        for i, (t, sub) in enumerate(boxes):
            d.at(1.05 + 0.4 * r + 0.1 * i, "in flip")
            cx = x0 + i * (bw + 14) + bw / 2
            d.node(cx, y + 50, bw, 100, t, sub, fill=SUN, fs="solid", size=24)
    # actor labels at the head of each lane
    for y, h, label in ((10, 150, "Người dùng"), (200, 100, "Điều phối viên"), (340, 100, "Quản trị viên")):
        d.at({10: 0.1, 200: 0.95, 340: 1.35}[y])
        d.person(40, y + h / 2 - 8, 0.6, head=MINT2 if y == 10 else SUN)
        d.text(40, y + h / 2 + 44, label, 20)
    d.at(0.9)
    d.line(20, 180, x1, 180, stroke=GREY, sw=1.4, dash="6 6", rough=0.3)
    return d.render()


def implementation():
    # Contract first: one OpenAPI spec, every side checked or generated from it.
    d = S("impl", 1136, 490)
    d.path("M488,24 L628,24 L656,52 L656,150 L488,150 Z", fill=SUN, fs="solid", sw=2)
    d.path("M628,24 L628,52 L656,52", sw=1.6)
    for yy in (78, 98, 118):
        d.line(510, yy, 630, yy, stroke=MUTED, sw=1.4)
    d.text(572, 52, "OpenAPI", 24)
    cols = [(150, "Máy chủ", "Go", "kiểm mọi yêu cầu\ntheo đặc tả", MINT),
            (420, "Ứng dụng Android", "Kotlin,\nJetpack Compose", "mã gọi API\nsinh tự động", MINT2),
            (700, "Website", "Astro, React", "kiểu dữ liệu\nsinh tự động", MINT2),
            (975, "Trang điều hành", "React", "gọi cùng\nHTTP API", GREY2)]
    for x, t, tech, how, fill in cols:
        d.arrow([(572 + (x - 572) * 0.18, 205), (x, 268)], color=MUTED, sw=1.8, curve=(x + (572 - x) * 0.25, 218))
        d.box(x, 340, 236, 136, fill=fill, fs="solid", r=12)
        d.text(x, 300, t, 27)
        d.text(x, 354, tech, 20, MUTED)
        d.text(x, 440, how, 21, TEAL)
    return d.render()


def testing():
    # Functional tests in brief: the deal flow end to end, then how the tests are set up.
    d = S("test", 1136, 440)
    d.at(0.1)
    d.text(568, 18, "Kịch bản đầu cuối theo vòng đời giao dịch, tất cả đều đạt", 26)
    steps = ["Đăng nhập", "Đăng tin", "Tìm kiếm", "Trả giá", "Đơn COD", "Đánh giá"]
    w, gap, y, iy = 150, 47, 172, 98
    xs = [w / 2 + 2 + i * (w + gap) for i in range(len(steps))]
    icons = [lambda x: d.lock(x, iy + 4, 1.25), lambda x: d.parcel(x - 6, iy + 2, 0.85),
             lambda x: d.magnifier(x, iy, 0.9), lambda x: d.bubble(x, iy - 4, 70, 46, "₫", "left", fill=MINT2, size=26, color=TEAL),
             lambda x: d.truck(x, iy + 2, 0.52), lambda x: d.star(x, iy, 24, fill=SUN)]
    for i, (x, t) in enumerate(zip(xs, steps)):
        t0 = 0.3 + 0.2 * i
        d.at(t0)
        if i:
            d.arrow([(xs[i - 1] + w / 2 + 6, y), (x - w / 2 - 6, y)])
        icons[i](x)
        d.node(x, y, w, 64, t, fill=MINT2, r=32)
        d.at(t0 + 0.15, "popin")
        cx, cy = x + w / 2 - 14, y - 30
        d.circle(cx, cy, 14, stroke=TEAL, fill=WHITE, fs="solid", sw=2)
        d.path(f"M{cx - 7},{cy} L{cx - 2},{cy + 6} L{cx + 8},{cy - 7}", stroke=TEAL, sw=2.6)
    cards = [("Cơ sở dữ liệu thật", lambda x, y: d.db(x, y + 4, 50, 38)),
             ("Giả lập dịch vụ ngoài", lambda x, y: d.robot(x, y + 8, 0.85)),
             ("Gây lỗi có chủ đích", lambda x, y: d.bolt(x, y, 1.0))]
    for i, (head, icon) in enumerate(cards):
        d.at(1.95 + 0.15 * i, "in flip")
        x = 196 + i * 372
        d.box(x, 362, 340, 140, fill=WHITE, fs="solid", r=12, sw=1.6)
        icon(x, 335)
        d.text(x, 395, head, 28)
    d.at(1.55, "stamp")
    d.g("rotate(-8 1062 20)")
    d.rect(992, -4, 140, 48, r=10, stroke=TEAL, sw=3.2, rough=1.6)
    d.text(1062, 21, "ĐẠT 6/6", 26, TEAL, hand=False, weight=700)
    d.end()
    return d.render()


def deploy():
    # Push to main deploys dev through Argo CD; only a tagged release reaches prod.
    d = S("dep", 1136, 400)
    d.person(60, 210, 1.05)
    d.text(60, 290, "git push", 24, MUTED)
    d.node(300, 200, 260, 110, "GitHub Actions", "kiểm tra, dựng image", fill=WHITE, size=28)
    d.node(590, 200, 200, 110, "Argo CD", fill=MINT2, size=28)
    d.arrow([(112, 200), (166, 200)], sw=2.4)
    d.arrow([(432, 200), (486, 200)], sw=2.4)
    d.rect(770, 20, 350, 360, r=16, fill=MINT, fs="hachure", gap=9, sw=2)
    d.rect(792, 34, 120, 34, r=8, fill="#F7F6F2", fs="solid", stroke="#F7F6F2", sw=0.1)
    d.text(852, 51, "Cụm k3s", 25)
    d.node(945, 130, 290, 90, "Stack dev", fill=WHITE, size=28)
    d.node(945, 290, 290, 90, "Stack prod", fill=WHITE, size=28)
    d.arrow([(692, 185), (797, 136)], sw=2.4)
    d.text(722, 128, "mỗi lần đẩy", 20, MUTED)
    d.arrow([(692, 215), (797, 284)], sw=2.4)
    d.text(716, 286, "chỉ bản\ngắn thẻ", 20, MUTED)
    d.text(590, 290, "zero-downtime", 20, MUTED)
    return d.render()

def ai_io():
    # Each AI feature as what the user gives -> what AI returns, from the app mockups
    # (ai-crops.mjs). Teal rings pair a part of the input with the part of the output it made.
    import json
    from pathlib import Path
    marks = json.loads((Path(__file__).parent / "evidence" / "ai-marks.json").read_text())
    d = S("aiio", 1136, 532)
    cols = [("ai-sell", "Ảnh người bán chụp", "Điền tin từ ảnh, video", "người bán xem lại rồi mới đăng"),
            ("ai-search", "Câu người mua gõ", "Tìm bằng câu tự nhiên", "BM25 và vector, hợp nhất bằng RRF"),
            ("ai-scam", "Tin nhắn người mua nhận", "Cảnh báo lừa đảo", "AI nêu dấu hiệu, người dùng tự quyết")]
    W, IN, OUT = 352, (30, 130), (222, 250)
    d.parts.append("<defs>" + "".join(
        f'<clipPath id="aiio-{k}-{io}"><rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="10"/></clipPath>'
        for k, io, x, y, w, h in _ai_boxes(cols, marks, W, IN, OUT)) + "</defs>")
    boxes = {(k, io): (x, y, w, h) for k, io, x, y, w, h in _ai_boxes(cols, marks, W, IN, OUT)}
    for i, (key, given, name, sub) in enumerate(cols):
        cx = W / 2 + i * (W + 40)
        if i:
            d.click(i - 1)
        else:
            d.at(0)
        # One beat at a time: input, its ring, AI, output, its rings, caption.
        for io, t, ring in (("in", 0.0, 0.8), ("out", 2.2, 3.0)):
            k = f"{key}-{io}"
            x, y, w, h = boxes[(key, io)]
            d.grp("rise", t)
            if io == "in":
                d.text(cx, 12, given, 22, MUTED)
            d.parts.append(f'<image href="{{{{img:../../thuyet-trinh/html/evidence/{k}.png|900}}}}" x="{x:.1f}" y="{y:.1f}"'
                           f' width="{w:.1f}" height="{h:.1f}" clip-path="url(#aiio-{key}-{io})"/>')
            d.rect(x - 2, y - 2, w + 4, h + 4, r=12, sw=1.6)
            d.end()
            k_ = w / marks[k]["w"]
            for j, (mx, my, mw, mh) in enumerate(marks[k]["marks"]):
                d.grp("", ring + 0.5 * j, "--dw:1s;")
                if key == "ai-sell" and io == "in":
                    # a photo has no words: ring the part the text names
                    d.ellipse(x + (mx + mw / 2) * k_, y + (my + mh / 2) * k_, mw * k_ / 2 + 8, mh * k_ / 2 + 8, stroke=TEAL, sw=3)
                else:
                    d.rect(x + mx * k_ - 5, y + my * k_ - 3, mw * k_ + 10, mh * k_ + 6, stroke=TEAL, sw=2.6, r=8)
                d.end()
        d.grp("", 1.6)
        d.arrow([(cx, 170), (cx, 214)], TEAL, sw=2.6)
        d.path(_sparkle(cx + 30, 190, 10), stroke=TEAL, fill=TEAL, fs="solid", sw=1)
        d.text(cx + 46, 191, "AI", 24, TEAL, anchor="start")
        d.end()
        d.grp("", 3.8)
        d.text(cx, 498, name, 28)
        d.text(cx, 524, sub, 17, MUTED, hand=False)
        d.end()
    return d.render()


def _ai_boxes(cols, marks, W, IN, OUT):
    """Each crop fitted into its column's in or out band, centred."""
    for i, (key, *_) in enumerate(cols):
        x0 = i * (W + 40)
        for io, (top, bh) in (("in", IN), ("out", OUT)):
            m = marks[f"{key}-{io}"]
            k = min(W / m["w"], bh / m["h"])
            w, h = m["w"] * k, m["h"] * k
            yield key, io, x0 + (W - w) / 2, top + (bh - h) / 2, w, h


def _sparkle(x, y, r):
    q = r * 0.28
    return (f"M{x},{y - r} Q{x + q},{y - q} {x + r},{y} Q{x + q},{y + q} {x},{y + r}"
            f" Q{x - q},{y + q} {x - r},{y} Q{x - q},{y - q} {x},{y - r} Z")


DRAWINGS = {
    "agenda": agenda, "context": context,
    "actors": actors, "cod": cod, "orders": orders,
    "coordination": coordination, "durable": durable, "ai": ai_overview, "search": search,
    "videofill": videofill, "scam": scam, "agent": agent, "chotot": chotot, "harness": harness, "sandbox": sandbox,
    "context_layers": context_layers, "harness_eval": harness_eval, "results": results, "conclusion": conclusion,
    "requirements": requirements, "implementation": implementation, "testing": testing, "ai_io": ai_io, "deploy": deploy,
}
