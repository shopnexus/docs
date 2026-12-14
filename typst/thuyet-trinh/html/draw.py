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
    def __init__(self, uid: str, w: int, h: int):
        self.uid, self.w, self.h = uid, w, h
        self.parts: list[str] = []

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

    def text(self, x, y, s, size=22, color=INK, anchor="middle", hand=True, weight=None, rotate=None):
        lines = s.split("\n")
        lh = 1.18
        first = -(len(lines) - 1) * lh / 2
        fam = "h" if hand else "c"
        w = f' font-weight="{weight}"' if weight else ""
        rot = f' transform="rotate({rotate} {x} {y})"' if rotate is not None else ""
        spans = "".join(f'<tspan x="{x}" dy="{first if i == 0 else lh}em">{html.escape(t)}</tspan>'
                        for i, t in enumerate(lines))
        self.parts.append(f'<text class="{fam}" x="{x}" y="{y}" font-size="{size}" fill="{color}"'
                          f' text-anchor="{anchor}" dominant-baseline="central"{w}{rot}>{spans}</text>')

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

    def bag(self, x, y, s=1.0):
        k = s
        self.path(f"M{x - 14 * k},{y - 30 * k} Q{x},{y - 22 * k} {x + 14 * k},{y - 30 * k} L{x + 8 * k},{y - 16 * k} Q{x + 38 * k},{y + 2 * k} {x + 28 * k},{y + 26 * k} Q{x},{y + 38 * k} {x - 28 * k},{y + 26 * k} Q{x - 38 * k},{y + 2 * k} {x - 8 * k},{y - 16 * k} Z",
                  fill=SUN, fs="hachure", gap=5)
        self.text(x, y + 8 * k, "đ", size=int(30 * k))

    def gavel(self, x, y, s=1.0):
        k = s
        self.g(f"rotate(-32 {x} {y})")
        self.rect(x - 30 * k, y - 26 * k, 60 * k, 24 * k, r=5, fill=SUN, fs="hachure", gap=5)
        self.line(x, y - 2 * k, x, y + 40 * k, sw=5)
        self.end()
        self.rect(x - 34 * k, y + 34 * k, 68 * k, 12 * k, r=3, fill=GREY, fs="solid")

    def cross(self, x, y, r=40, color=INK):
        self.line(x - r, y - r, x + r, y + r, stroke=color, sw=4)
        self.line(x + r, y - r, x - r, y + r, stroke=color, sw=4)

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

    def render(self, cls="sketch") -> str:
        return (f'<svg class="{cls}" data-seed="{sum(map(ord, self.uid))}" viewBox="0 0 {self.w} {self.h}"'
                f' xmlns="http://www.w3.org/2000/svg" role="img">' + "".join(self.parts) + "</svg>")


# ---- slides -------------------------------------------------------------

def agenda():
    d = S("agenda", 1136, 440)
    d.path("M30,300 C150,300 180,215 290,215 S440,320 570,300 S760,205 860,215 S1010,300 1110,290",
           stroke=MUTED, sw=2.2, dash="2 10")
    stops = [(150, 270, "01", "Đặt vấn đề"), (430, 270, "02", "Phân tích, thiết kế"),
             (710, 255, "03", "AI trong hệ thống"), (990, 270, "04", "Đánh giá, kết luận")]
    for i, (x, y, n, t) in enumerate(stops):
        d.circle(x, y, 54, fill=MINT if i in (1, 2) else WHITE, fs="hachure" if i in (1, 2) else "solid", sw=2.2, gap=6)
        d.text(x, y + 2, n, 40)
        d.text(x, y + 96, t, 30)
    for x, t in ((430, "Demo 1"), (710, "Demo 2")):
        d.line(x + 40, 205, x + 40, 110, sw=2.2)
        d.poly([(x + 40, 110), (x + 140, 124), (x + 40, 140)], fill=SUN, fs="solid")
        d.text(x + 78, 126, t, 22)
    d.text(150, 160, "?", 64, MUTED)
    return d.render()


def context():
    d = S("ctx", 1136, 500)
    d.person(140, 300, 1.35, "Người mua", size=28)
    d.person(996, 300, 1.35, "Người bán", size=28)
    d.bubble(680, 70, 400, 64, "Chuyển cọc 500k trước nha", "right", size=26)
    d.bubble(430, 160, 370, 64, "Hàng còn như hình không?", "left", fill=MINT2, size=26)
    d.bubble(690, 250, 430, 64, "Bấm link này để xác nhận đơn", "right", size=26)
    d.parcel(560, 420, 1.7)
    d.text(560, 330, "?", 64, MUTED)
    d.text(680, 430, "mỗi món một tình trạng", 26, TEAL, "start")
    d.arrow([(675, 430), (640, 420)], color=TEAL)
    d.warn(80, 450, 0.9)
    d.text(115, 452, "ai trả tiền trước,\nngười đó chịu rủi ro", 26, TEAL, "start")
    d.text(60, 40, "giá, đơn chốt qua tin nhắn rời", 26, TEAL, "start")
    d.arrow([(200, 60), (255, 145)], color=TEAL, curve=(250, 80))
    return d.render()


def survey():
    d = S("map", 1136, 500)
    ox, oy = 110, 440
    d.arrow([(ox, oy), (1110, oy)], sw=2.2)
    d.arrow([(ox, oy), (ox, 22)], sw=2.2)
    d.text(1100, 474, "người mua được bảo vệ", 26, MUTED, "end")
    d.text(70, 240, "đăng nhanh, trả giá tự do", 26, MUTED, rotate=-90)
    d.line(610, 40, 610, oy, stroke=GREY, sw=1.4, dash="4 8")
    d.line(ox, 240, 1100, 240, stroke=GREY, sw=1.4, dash="4 8")
    for x, y, t in ((250, 110, "Chợ Tốt"), (330, 180, "Facebook")):
        d.circle(x, y, 11, fill=INK, fs="solid")
        d.text(x + 22, y, t, 30, anchor="start")
    d.circle(930, 380, 11, fill=INK, fs="solid")
    d.text(952, 380, "Shopee", 30, anchor="start")
    d.text(952, 412, "giữ tiền, phân xử", 22, MUTED, "start")
    d.star(860, 100, 30)
    d.text(902, 92, "Đề tài", 36, TEAL, "start")
    d.text(902, 128, "COD đồng kiểm", 24, TEAL, "start")
    d.arrow([(430, 150), (820, 104)], color=TEAL, curve=(620, 60), dash="7 7")
    d.text(620, 132, "giữ: đăng nhanh, trả giá", 22, TEAL)
    d.arrow([(925, 352), (875, 142)], color=TEAL, curve=(960, 240), dash="7 7")
    d.text(968, 282, "bỏ: giữ tiền", 22, TEAL, "start")
    return d.render()


def constraints():
    d = S("cons", 1136, 470)
    d.bag(170, 95, 1.5)
    d.cross(170, 95, 52)
    d.text(170, 185, "Không giữ tiền", 30)
    d.gavel(170, 300, 1.2)
    d.cross(170, 318, 52)
    d.text(170, 415, "Không phân xử", 30)
    d.arrow([(320, 240), (450, 240)], sw=3.2)
    cells = [(620, 110, "COD đồng kiểm"), (920, 110, "Uy tín bằng số liệu"),
             (620, 330, "AI hỗ trợ"), (920, 330, "Thu phí đẩy tin")]
    for x, y, t in cells:
        d.circle(x, y, 62, fill=MINT2, fs="solid", stroke=GREY)
        d.text(x, y + 92, t, 28)
    d.parcel(608, 122, 1.2)
    d.eye(640, 76, 0.8)
    d.star(920, 110, 34, fill=SUN)
    d.robot(620, 336, 1.1)
    d.listing(910, 340, 1.1)
    d.arrow([(950, 360), (950, 290)], color=TEAL, sw=3)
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
    d.text(1010, 290, "SePay", 24)
    d.robot(1010, 400, 1.0)
    d.text(1010, 450, "Dịch vụ AI", 24)
    for a, b in (((160, 130), (436, 190)), ((240, 360), (436, 270)), ((450, 375), (510, 307)),
                 ((690, 375), (626, 307)), ((940, 95), (700, 190)), ((965, 245), (700, 235)), ((965, 390), (700, 280))):
        d.line(*a, *b, stroke=MUTED, sw=1.6)
    return d.render()


def cod():
    d = S("cod", 1136, 520)
    d.phone(568, 72, 1.05)
    d.text(568, 140, "Hệ thống", 26)
    d.person(150, 300, 1.25, "Người bán", size=28)
    d.parcel(250, 330, 1.1)
    d.person(990, 300, 1.25, "Người mua", size=28)
    d.truck(568, 436, 1.25)
    d.text(568, 500, "Hãng vận chuyển", 26)
    # information and parcel
    d.arrow([(925, 215), (616, 72)], curve=(800, 90))
    d.text(836, 185, "① yêu cầu COD", 24, anchor="end")
    d.arrow([(205, 215), (520, 72)], curve=(330, 90))
    d.text(300, 185, "② bấm gửi hàng", 24, anchor="start")
    d.arrow([(568, 170), (568, 380)])
    d.text(584, 258, "③ tạo vận đơn trên\ntài khoản người bán", 22, anchor="start")
    d.arrow([(290, 350), (480, 412)], curve=(370, 400))
    d.text(300, 410, "④ lấy hàng", 22, anchor="end")
    d.arrow([(660, 412), (915, 300)], curve=(820, 410))
    d.text(800, 340, "⑤ giao, mở kiện kiểm", 22, anchor="end")
    # money
    d.arrow([(990, 388), (670, 470)], color=TEAL, sw=3, curve=(940, 485))
    d.text(930, 500, "⑥ trả tiền hàng", 24, TEAL)
    d.arrow([(470, 470), (150, 390)], color=TEAL, sw=3, curve=(190, 485))
    d.text(210, 500, "⑦ tiền thu hộ", 24, TEAL)
    d.sticky(950, 60, 260, 82, "Tiền hàng không\nđi qua hệ thống", rot=2, size=26)
    d.sticky(150, 60, 250, 82, "Sai mô tả → từ chối,\nkiện quay về", fill=MINT2, rot=-2, size=24)
    return d.render()


def orders():
    d = S("ord", 1136, 490)
    d.circle(40, 190, 9, fill=INK, fs="solid")
    d.node(200, 190, 210, 64, "Chờ tạo đơn", r=32)
    d.node(540, 190, 190, 64, "Đã gửi", fill=MINT, fs="hachure", r=32)
    d.node(910, 80, 210, 64, "Hoàn tất", fill=TEAL, color=WHITE, r=32)
    d.node(910, 300, 230, 64, "Giao không thành", r=32)
    d.node(540, 410, 170, 58, "Đã huỷ", fill=GREY2, r=29, dash="6 6")
    d.arrow([(50, 190), (95, 190)])
    d.arrow([(305, 190), (445, 190)])
    d.text(375, 160, "gửi hàng", 24)
    d.clock(345, 226, 13)
    d.text(366, 227, "3 ngày", 22, MUTED, "start")
    d.arrow([(630, 172), (805, 92)])
    d.text(700, 108, "người mua nhận", 24, anchor="end")
    d.text(760, 150, "hoặc tự động sau 3 ngày", 20, MUTED, "start")
    d.arrow([(630, 208), (795, 290)])
    d.text(722, 222, "từ chối, thất lạc", 24, anchor="start")
    d.arrow([(200, 222), (200, 410), (455, 410)], color=MUTED, dash="6 6")
    d.text(215, 330, "huỷ, quá hạn", 22, MUTED, "start")
    d.arrow([(540, 222), (540, 381)], color=MUTED, dash="6 6")
    d.text(556, 300, "hãng không lấy", 22, MUTED, "start")
    d.sticky(160, 448, 260, 62, "Chốt giá ≠ giữ hàng", rot=-2, size=26)
    d.sticky(930, 430, 300, 82, "Gửi cho ai,\ntin giữ cho người đó", fill=MINT2, rot=2, size=26)
    return d.render()


def modules():
    d = S("mod", 1136, 500)
    d.rect(30, 40, 770, 430, r=24, fill=GREY2, fs="solid", stroke=MUTED)
    d.text(60, 72, "Một chương trình máy chủ", 28, anchor="start")
    cells = [(160, 170, "Tài khoản"), (415, 170, "Tin đăng"), (670, 170, "Trả giá, COD"),
             (160, 360, "Vận chuyển"), (415, 360, "Tìm kiếm")]
    for x, y, t in cells:
        d.box(x, y, 200, 120, fill=WHITE, fs="solid", r=14)
        d.text(x, y - 26, t, 26)
        d.db(x + 52, y + 26, 46, 30)
    d.box(670, 360, 200, 120, fill=None, r=14, dash="7 7", stroke=MUTED)
    d.text(670, 360, "AI", 30, MUTED)
    d.arrow([(570, 170), (515, 170)])
    d.text(542, 94, "hợp đồng", 20, MUTED)
    d.arrow([(415, 230), (415, 300)], dash="6 6")
    d.envelope(452, 265, 0.6)
    d.text(470, 265, "sự kiện", 20, MUTED, "start")
    d.rect(880, 250, 220, 220, r=28, fill=MINT, fs="hachure", gap=8)
    d.text(990, 282, "cụm k3s", 24, TEAL)
    d.node(990, 375, 150, 90, "AI", fill=WHITE, size=32)
    d.arrow([(770, 345), (915, 360)], color=TEAL, sw=3, curve=(840, 300))
    d.text(990, 218, "tách ra, cùng hợp đồng", 22, TEAL)
    d.sticky(985, 120, 250, 120, "Mỗi module:\ndữ liệu riêng,\nkhông transaction chung", rot=2, size=24)
    return d.render()


def coordination():
    d = S("crd", 1136, 520)
    # three ways
    d.phone(140, 80, 0.6)
    d.phone(250, 80, 0.6)
    d.arrow([(165, 70), (225, 70)])
    d.arrow([(225, 92), (165, 92)])
    d.text(195, 150, "Gọi đồng bộ", 28)
    d.text(195, 182, "cần kết quả ngay", 22, MUTED)
    d.envelope(568, 80, 1.1)
    d.text(568, 150, "Sự kiện", 28)
    d.text(568, 182, "chỉ báo: đã thay đổi", 22, MUTED)
    for i in range(3):
        d.rect(900 + i * 44, 64, 34, 34, r=6, fill=MINT if i < 2 else WHITE, fs="solid")
    d.arrow([(934, 81), (944, 81)])
    d.arrow([(978, 81), (988, 81)])
    d.text(945, 150, "Quy trình bền", 28)
    d.text(945, 182, "nhiều bước, qua sự cố", 22, MUTED)
    d.line(40, 225, 1096, 225, stroke=GREY, sw=1.6, dash="4 8")
    # outbox
    d.rect(30, 290, 420, 170, r=20, fill=None, stroke=TEAL, dash="8 8", sw=2)
    d.text(240, 270, "cùng một transaction", 24, TEAL)
    d.node(130, 375, 150, 80, "Module", "ghi thay đổi", fill=MINT2)
    d.rect(280, 330, 140, 90, r=6, fill=WHITE, fs="solid")
    for i in range(1, 4):
        d.line(280, 330 + i * 22.5, 420, 330 + i * 22.5, sw=1.2, stroke=MUTED)
    d.text(350, 440, "bảng sự kiện", 22, MUTED)
    d.arrow([(205, 375), (276, 375)])
    d.node(580, 375, 150, 70, "Event bus")
    d.node(790, 375, 160, 70, "Durable\nruntime", size=22)
    d.arrow([(424, 375), (503, 375)])
    d.arrow([(655, 375), (708, 375)])
    for t, y in (("Trả giá", 290), ("Thông báo", 375), ("Tìm kiếm…", 460)):
        d.node(1030, y, 150, 56, t, size=22)
        d.arrow([(872, 375), (952, y)])
    d.path("M880,450 a20,20 0 1,1 26,18", stroke=TEAL, sw=2.2)
    d.head(895, 472, 906, 468, TEAL, 2.2, 10)
    d.text(870, 494, "thử lại riêng", 20, TEAL)
    return d.render()


def durable():
    d = S("dur", 1136, 480)
    y, W, H = 210, 190, 84
    xs = [110, 336, 562, 788, 1014]
    steps = [("Kiểm đơn", None), ("Giữ tin", None), ("Gọi hãng", "mã = mã đơn"),
             ("Lưu “đã gửi”", None), ("Hẹn giờ", "lấy hàng 3 ngày")]
    for i, (x, (t, s)) in enumerate(zip(xs, steps)):
        d.node(x, y, W, H, t, s, fill=MINT2 if i < 3 else WHITE, size=26)
        if i < 4:
            d.arrow([(x + W / 2, y), (xs[i + 1] - W / 2 - 2, y)])
        if i < 3:
            d.text(x, y + 72, "✓ đã ghi nhật ký", 21, TEAL)
    cx = (xs[2] + xs[3]) / 2
    d.line(cx, y - 70, cx, y + 70, sw=2.4, dash="3 7")
    d.bolt(cx, y - 96, 1.1)
    d.text(cx + 26, y - 96, "máy chủ sập", 24, anchor="start")
    d.arrow([(cx - 18, y - 70), (xs[0], y - H / 2 - 6)], dash="8 7", curve=(300, 40))
    d.text(250, 70, "chạy lại: bước đã ghi lấy kết quả cũ", 24, anchor="middle")
    d.sticky(290, 410, 440, 96, "Lỗi hạ tầng → chạy lại, đi tiếp.\nGọi hãng lần nữa: hãng trả vận đơn cũ", fill=MINT2, rot=-1.5, size=23)
    d.sticky(830, 410, 430, 96, "Lỗi nghiệp vụ → bù trừ (Saga).\nHãng từ chối → trả lại tin", rot=1.5, size=23)
    return d.render()


def ai_overview():
    d = S("ai", 1136, 500)
    cols = [(160, "Điền tin từ video", "lỗi → tự điền"), (430, "Tìm bằng câu, ảnh", "lỗi → câu gốc"),
            (706, "Cảnh báo lừa đảo", "không tự phạt"), (976, "Trợ lý nhân viên", "người duyệt")]
    for x, t, f in cols:
        d.circle(x, 100, 66, fill=MINT2, fs="solid", stroke=GREY)
        d.text(x, 208, t, 28)
        d.chip(x, 256, f, fill=SUN, size=20)
        d.arrow([(x, 280), (568 + (x - 568) * 0.45, 368)], color=MUTED, sw=1.6)
    d.camera(160, 100, 1.2)
    d.magnifier(432, 102, 1.4)
    d.bubble(690, 92, 86, 54, "", "left", fill=WHITE)
    d.shield(730, 112, 0.9)
    d.robot(966, 110, 1.1)
    d.person(1018, 128, 0.55)
    d.node(568, 410, 380, 84, "Cổng AI", "ngân sách riêng · mô hình dự phòng", fill=MINT2, size=30)
    d.arrow([(758, 410), (900, 410)])
    d.cloud(980, 410, 1.0)
    d.text(980, 412, "mô hình", 24)
    return d.render()


def search():
    d = S("src", 800, 480)
    d.bubble(130, 56, 230, 66, "xe đạp thể thao\ncũ dưới 5 triệu", "left", size=21)
    d.robot(400, 62, 1.0)
    d.text(400, 122, "mô hình đọc câu", 22)
    d.text(400, 148, "tối đa 4 giây", 20, MUTED)
    d.arrow([(250, 56), (360, 56)])
    d.arrow([(440, 56), (520, 56)])
    d.chip(590, 36, "xe đạp", fill=MINT2)
    d.chip(700, 36, "dưới 5tr", fill=MINT2)
    d.chip(610, 80, "đã dùng", fill=MINT2)
    d.text(700, 80, "tắt được", 20, MUTED, "start")
    bus1, bus2 = 196, 330
    lists = [(95, "Từ khoá"), (290, "Vector chữ"), (485, "Vector ảnh"), (680, "Điểm cộng")]
    d.path(f"M640,104 L640,{bus1}", sw=2)
    d.line(95, bus1, 680, bus1, sw=2)
    for x, t in lists:
        d.node(x, 262, 170, 60, t, fill=WHITE, size=24)
        d.arrow([(x, bus1), (x, 230)])
        d.line(x, 293, x, bus2, sw=2)
    d.line(95, bus2, 680, bus2, sw=2)
    d.node(290, 410, 230, 70, "Gộp RRF", "một truy vấn", fill=MINT2, size=26)
    d.node(610, 410, 190, 64, "Kết quả", fill=TEAL, color=WHITE, size=26)
    d.arrow([(290, bus2), (290, 373)])
    d.arrow([(406, 410), (513, 410)])
    d.arrow([(130, 100), (130, bus1 - 4)], dash="6 6", color=MUTED)
    d.text(144, 150, "AI lỗi:\ncâu gốc", 20, MUTED, "start")
    return d.render()


def scam():
    d = S("scam", 820, 500)
    d.bubble(200, 44, 360, 60, "Cọc 500k vào TK 0123 456 nha", "left", size=22)
    d.arrow([(200, 82), (200, 118)])
    d.bubble(200, 152, 360, 60, "Cọc 500k vào TK [số TK]", "left", fill=GREY2, size=22)
    d.text(400, 152, "che dữ liệu\ncá nhân", 20, MUTED, "start")
    d.arrow([(200, 190), (200, 226)])
    d.robot(200, 278, 1.0)
    d.magnifier(250, 296, 0.6)
    d.chip(470, 240, "đòi chuyển tiền trước", fill=SUN, size=20)
    d.chip(470, 284, "kéo ra ngoài ứng dụng", fill=SUN, size=20)
    d.chip(470, 328, "tài khoản < 7 ngày", fill=GREY2, size=20)
    d.arrow([(258, 270), (322, 270)], color=MUTED, sw=1.6)
    d.arrow([(200, 330), (200, 372)])
    d.rect(60, 380, 280, 66, r=14, fill=SUN, fs="solid")
    d.warn(100, 412, 0.7)
    d.text(214, 413, "Có thể là lừa đảo", 24)
    d.eye(420, 400, 0.9)
    d.text(450, 400, "người nhận thấy", 22, TEAL, "start")
    d.eye(420, 455, 0.9, crossed=True)
    d.text(450, 455, "người gửi không thấy", 22, MUTED, "start")
    return d.render()


def agent():
    d = S("agt", 1136, 500)
    d.person(110, 300, 1.25, "Nhân viên", size=26)
    d.bubble(250, 120, 290, 66, "Kiểm tra tin này,\nnếu sai thì ẩn", "left", fill=MINT2, size=22)
    d.rect(370, 200, 250, 200, r=18, fill=None, dash="9 7", stroke=MUTED, sw=2)
    d.text(495, 226, "sandbox", 22, MUTED)
    d.robot(495, 310, 1.4)
    d.arrow([(625, 300), (735, 300)])
    d.text(680, 274, "mỗi lệnh", 22, MUTED)
    d.server(810, 300, 1.0)
    d.lock(860, 250, 0.9)
    d.text(760, 222, "quyền của nhân viên", 22)
    d.arrow([(860, 300), (958, 300)])
    d.db(1020, 300, 70, 54)
    d.text(1020, 368, "dữ liệu", 22)
    d.rect(370, 420, 330, 70, r=12, fill=SUN, fs="solid")
    d.text(445, 455, "Ẩn tin?", 26)
    d.chip(565, 455, "Duyệt", fill=TEAL, color=WHITE, stroke=TEAL, size=20)
    d.chip(650, 455, "Từ chối", fill=WHITE, size=20)
    d.arrow([(790, 345), (705, 440)], curve=(770, 430))
    d.arrow([(366, 455), (170, 380)], curve=(220, 460))
    d.text(860, 465, "chạy dưới tên người duyệt,\nghi nhật ký", 22, MUTED, "start")
    return d.render()


def results():
    d = S("res", 1136, 480)
    base, top = 390, 130
    hpx = base - top
    d.text(290, 24, "Truy vấn văn bản", 28)
    d.rect(80, 52, 20, 20, r=3, fill=TEAL, fs="hachure", stroke=TEAL)
    d.text(108, 62, "có diễn giải", 22, anchor="start")
    d.rect(270, 52, 20, 20, r=3, fill=GREY, fs="hachure", stroke=MUTED)
    d.text(298, 62, "câu gốc", 22, anchor="start")
    groups = [(180, "Recall@10", 1.0, 0.933), (420, "nDCG@10", 1.0, 0.875)]
    for x, name, a, b in groups:
        for dx, v, f, st in ((-40, a, TEAL, TEAL), (40, b, GREY, MUTED)):
            h = v * hpx
            d.rect(x + dx - 34, base - h, 68, h, r=4, fill=f, fs="hachure", stroke=st, gap=7)
            d.text(x + dx, base - h - 20, f"{v:.3f}".replace(".", ","), 24)
        d.text(x, base + 30, name, 24, MUTED)
    d.line(60, base, 540, base, sw=2.2)
    d.text(840, 24, "Kiểm thử tải", 28)
    for x, y, big, small in ((720, 160, "2,5×", "mức tải đỉnh"), (960, 160, "0 lỗi", "42.819 yêu cầu"),
                             (840, 340, "100 ms", "độ trễ p95")):
        d.circle(x, y, 92, fill=MINT2, fs="solid", stroke=TEAL, sw=2.2)
        d.text(x, y - 12, big, 44)
        d.text(x, y + 32, small, 22, MUTED)
    d.text(568, 462, "bộ mẫu tìm kiếm nhỏ, đã chạm trần · tải đo trên một máy", 22, MUTED)
    return d.render()


def conclusion():
    d = S("end", 1136, 500)
    cols = [(196, MINT2, -1.5, "Đã làm được", ["COD đồng kiểm, không giữ tiền", "Máy chủ module hoá",
                                               "Quy trình bền qua sự cố", "AI ở bốn chỗ, có dự phòng",
                                               "Android, web, trang điều hành"]),
            (568, GREY2, 1, "Hạn chế", ["Hãng vận chuyển, SePay: giả lập", "Chưa có iOS",
                                         "Mỗi tin nhắn: một lời gọi AI", "Bộ đánh giá tìm kiếm nhỏ"]),
            (940, SUN, -1, "Hướng phát triển", ["Tách tìm kiếm, trò chuyện", "Mô hình lừa đảo riêng",
                                                "Bộ đánh giá khó hơn", "Ứng dụng iOS"])]
    for x, fill, rot, head, items in cols:
        d.g(f"rotate({rot} {x} 250)")
        d.rect(x - 170, 20, 340, 460, r=6, fill=fill, fs="solid", sw=1.4)
        d.text(x, 70, head, 34)
        d.line(x - 120, 100, x + 120, 100, sw=1.6, stroke=MUTED)
        for i, t in enumerate(items):
            d.text(x - 140, 150 + i * 66, "• " + t, 25, anchor="start")
        d.end()
    return d.render()


DRAWINGS = {
    "agenda": agenda, "context": context, "survey": survey, "constraints": constraints,
    "actors": actors, "cod": cod, "orders": orders, "modules": modules,
    "coordination": coordination, "durable": durable, "ai": ai_overview, "search": search,
    "scam": scam, "agent": agent, "results": results, "conclusion": conclusion,
}
