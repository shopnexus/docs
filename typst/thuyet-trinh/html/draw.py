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

PHASES = [("01", "Khảo sát", "hệ thống tương tự"), ("02", "Phân tích", "tác nhân, yêu cầu"),
          ("03", "Thiết kế", "kiến trúc, AI harness"), ("04", "Hiện thực", "ứng dụng, AI"),
          ("05", "Kiểm thử", "kiểm thử tải"), ("06", "Triển khai", "demo")]


def agenda():
    # SDLC cycle: six phases clockwise on an ellipse, the last loops back to the first.
    d = S("agenda", 1136, 470)
    cx, cy, rx, ry = 568, 235, 430, 168
    angles = [-120, -60, 0, 60, 120, 180]
    pos = [(cx + rx * math.cos(math.radians(a)), cy + ry * math.sin(math.radians(a))) for a in angles]
    w, h = 220, 92
    for i in range(6):
        (x1, y1), (x2, y2) = pos[i], pos[(i + 1) % 6]
        a1, a2 = math.radians(angles[i] + 17), math.radians(angles[(i + 1) % 6] - 17 + (360 if i == 5 else 0))
        p1 = (cx + rx * math.cos(a1), cy + ry * math.sin(a1))
        p2 = (cx + rx * math.cos(a2), cy + ry * math.sin(a2))
        am = (a1 + a2) / 2
        k = 1.16
        c = (cx + rx * k * math.cos(am), cy + ry * k * math.sin(am))
        last = i == 5
        d.arrow([p1, p2], curve=c, color=MUTED if last else INK, sw=2.2, dash="6 8" if last else None)
    for i, ((x, y), (n, name, sub)) in enumerate(zip(pos, PHASES)):
        d.box(x, y, w, h, fill=WHITE, fs="solid", r=14, sw=2)
        d.circle(x - w / 2 + 30, y, 19, fill=TEAL, fs="solid", stroke=TEAL)
        d.text(x - w / 2 + 30, y + 1, n, 19, WHITE, hand=False, weight=600)
        d.text(x + 18, y - 13, name, 30)
        d.text(x + 18, y + 20, sub, 19, MUTED)
    return d.render()


def context():
    # On classifieds only listing and chat are on the platform; shipping is done by hand outside it.
    d = S("ctx", 1136, 390)
    d.rect(20, 110, 450, 220, r=18, stroke=TEAL, sw=2.2)
    d.text(245, 84, "Trên nền tảng", 26, TEAL)
    d.rect(490, 110, 626, 220, r=18, stroke=MUTED, sw=2, dash="9 8")
    d.text(803, 84, "Ngoài nền tảng, người dùng tự làm", 26, MUTED)
    steps = [(130, "Đăng tin", MINT2), (360, "Trò chuyện,\nchốt giá", MINT2),
             (595, "Tạo đơn vận chuyển\ntrên ứng dụng hãng", GREY2), (803, "Gửi mã vận đơn\nqua tin nhắn", GREY2),
             (1011, "Tự theo dõi đơn", GREY2)]
    for k, (x, label, fill) in enumerate(steps):
        d.node(x, 220, 190, 120, label, fill=fill, size=24)
        if k < len(steps) - 1:
            d.arrow([(x + 97, 220), (steps[k + 1][0] - 97, 220)])
    d.text(568, 362, "Giá đã chốt, vận đơn và tiền thu hộ không được ghi nhận ở cùng một nơi", 24, INK)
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
    d = S("cod", 1136, 520)
    d.phone(568, 72, 1.05)
    d.text(568, 140, "Hệ thống", 26)
    d.person(150, 300, 1.25, "Người bán", size=28)
    d.parcel(250, 330, 1.1)
    d.person(990, 300, 1.25, "Người mua", size=28)
    d.truck(568, 436, 1.25)
    d.text(568, 500, "Hãng vận chuyển", 26)
    d.arrow([(925, 215), (616, 72)], curve=(800, 90))
    d.text(836, 175, "① mua hàng\n(yêu cầu COD)", 24, anchor="end")
    d.arrow([(205, 215), (520, 72)], curve=(330, 90))
    d.text(300, 175, "② chấp nhận đơn\n(tạo vận đơn)", 24, anchor="start")
    d.arrow([(568, 170), (568, 380)], color=MUTED)
    d.text(584, 270, "vận đơn trên tài khoản\nhãng của người bán", 20, MUTED, anchor="start")
    d.arrow([(290, 350), (480, 412)], curve=(370, 400))
    d.text(330, 440, "③ lấy hàng", 24, anchor="end")
    d.arrow([(660, 412), (915, 300)], color=TEAL, sw=3, curve=(820, 410))
    d.text(790, 470, "④ giao hàng,\nthu tiền COD", 24, TEAL, anchor="start")
    return d.render()


def orders():
    d = S("ord", 1136, 490)
    d.circle(40, 190, 9, fill=INK, fs="solid")
    d.node(200, 190, 210, 64, "Chờ tạo đơn", r=32)
    d.node(540, 190, 190, 64, "Đang giao", fill=MINT, fs="hachure", r=32)
    d.node(910, 80, 210, 64, "Hoàn tất", fill=TEAL, color=WHITE, r=32)
    d.node(910, 300, 230, 64, "Giao không thành", r=32)
    d.node(540, 410, 170, 58, "Đã hủy", fill=GREY2, r=29, dash="6 6")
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
    d.text(215, 330, "hủy, quá hạn", 22, MUTED, "start")
    d.arrow([(540, 222), (540, 381)], color=MUTED, dash="6 6")
    d.text(556, 300, "hãng không lấy", 22, MUTED, "start")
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
    d = S("agt", 1136, 500)
    d.person(110, 300, 1.25, "Nhân viên", size=26)
    d.bubble(260, 120, 360, 56, "Kiểm tra nội dung tin đăng này", "left", fill=MINT2, size=22)
    d.rect(370, 200, 250, 200, r=18, fill=None, dash="9 7", stroke=MUTED, sw=2)
    d.text(495, 226, "sandbox", 22, MUTED)
    d.robot(495, 310, 1.4)
    d.arrow([(625, 300), (735, 300)])
    d.text(680, 274, "mỗi lệnh", 22, MUTED)
    d.server(810, 300, 1.0)
    d.lock(860, 250, 0.9)
    d.text(740, 214, "quyền của agent\nvà của nhân viên", 21)
    d.arrow([(860, 300), (958, 300)])
    d.db(1020, 300, 70, 54)
    d.text(1020, 368, "dữ liệu", 22)
    d.rect(370, 420, 330, 70, r=12, fill=SUN, fs="solid")
    d.text(445, 455, "Ẩn tin?", 26)
    d.chip(565, 455, "Duyệt", fill=TEAL, color=WHITE, stroke=TEAL, size=20)
    d.chip(650, 455, "Từ chối", fill=WHITE, size=20)
    d.arrow([(790, 345), (705, 440)], curve=(770, 430))
    d.arrow([(366, 455), (170, 380)], curve=(220, 460))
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
    # The general shape of a harness: a loop around the model, commands run in a sandbox,
    # tool calls handed back to the server.
    d = S("hrn", 1136, 480)
    d.person(56, 250, 0.9, "Nhân viên", size=22)
    d.arrow([(92, 240), (118, 240)])
    d.node(220, 240, 190, 100, "Máy chủ", "dữ liệu, quyền", size=28)
    d.rect(370, 20, 520, 440, r=18, fill=MINT2, fs="solid", sw=2)
    d.text(392, 52, "AI harness den", 28, anchor="start")
    top, left, right = (630, 130), (500, 330), (760, 330)
    d.node(*top, 220, 76, "Gọi mô hình", fill=WHITE, size=26)
    d.node(*left, 210, 86, "Chạy lệnh", "trong sandbox", fill=WHITE, size=26)
    d.node(*right, 210, 86, "Đọc kết quả", fill=WHITE, size=26)
    d.arrow([(540, 170), (480, 284)], curve=(480, 200))
    d.arrow([(608, 330), (652, 330)])
    d.arrow([(780, 284), (720, 170)], curve=(780, 200))
    d.text(630, 245, "lặp đến khi\ncó câu trả lời", 21, MUTED)
    d.text(630, 425, "ngữ cảnh: chỉ dẫn, lịch sử, danh sách công cụ", 20, MUTED)
    d.arrow([(392, 340), (320, 340), (250, 292)], both=True)
    d.text(220, 380, "lời gọi công cụ,\nmáy chủ thực hiện", 20, MUTED)
    d.arrow([(315, 200), (400, 130), (518, 130)])
    d.text(370, 112, "câu hỏi", 20, MUTED)
    d.node(1025, 130, 200, 90, "Mô hình AI", "qua cổng Bifrost", fill=WHITE, size=26)
    d.arrow([(742, 130), (923, 130)], both=True)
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
    d = S("res", 1136, 510)
    ccu = [3500, 4000, 4500, 5000, 5500]
    rps = [728, 832, 935, 1060, 1136]
    p95 = [9, 39, 13, 18, 207]  # listing screen, the first to miss its target
    top, bot, lo, hi, peak = 104, 356, 3000, 6000, 5000

    def vn(n):
        return f"{n:,}".replace(",", ".")

    def panel(x0, x1, name, title, ys, ymax, ticks, labels, limit=None):
        X = lambda c: x0 + (c - lo) / (hi - lo) * (x1 - x0)
        Y = lambda v: bot - min(v, ymax) / ymax * (bot - top)
        d.text((x0 + x1) / 2, top - 46, name, 24, INK)
        # y-axis label, read bottom to top beside the ticks
        d.text(x0 - 66, (top + bot) / 2, title, 20, MUTED, rotate=-90)
        # past the last step that met every target
        d.rect(X(peak), top - 10, X(hi) - X(peak), bot - top + 10, r=0, stroke="none", fill=GREY2, fs="solid")
        for t in ticks:
            d.line(x0, Y(t), x1, Y(t), stroke=GREY, sw=1, rough=0.3)
            d.text(x0 - 12, Y(t), vn(t), 18, MUTED, anchor="end")
        for c in range(lo, hi + 1, 1000):
            d.text(X(c), bot + 24, vn(c), 18, MUTED)
        d.line(x0, bot, x1, bot, sw=1.6, rough=0.4)
        if limit:
            d.line(x0, Y(limit), x1, Y(limit), stroke=INK, sw=1.6, dash="7 7", rough=0.3)
            d.text(x0 + 8, Y(limit) - 16, f"ngưỡng {limit} ms", 18, anchor="start")
        pts = [(X(c), Y(v)) for c, v in zip(ccu, ys)]
        d.path("M" + " L".join(f"{x:.1f} {y:.1f}" for x, y in pts), stroke=TEAL, sw=2.6, rough=0.5)
        for (x, y), c, v in zip(pts, ccu, ys):
            d.circle(x, y, 7, stroke=TEAL, fill=SUN if c == peak else WHITE, fs="solid", sw=2.2, rough=0.4)
            if c in labels:
                dx, anchor = labels[c]
                d.text(x + dx, y - 22, vn(v) + ("" if limit is None else " ms"), 19, anchor=anchor)
        if limit:
            d.text((X(peak) + x1) / 2, bot - 18, "vượt ngưỡng", 18, MUTED)
        return X

    d.text(568, 22, "Đạt mọi ngưỡng đến 5.000 người dùng đồng thời, không có yêu cầu lỗi", 26)
    panel(110, 520, "Thông lượng theo số người dùng", "Thông lượng (yêu cầu/giây)", rps, 1200, [0, 400, 800, 1200],
          {5000: (-8, "end"), 5500: (6, "start")})
    panel(680, 1090, "Độ trễ mở tin đăng", "Độ trễ p95 (ms)", p95, 300, [0, 100, 200, 300],
          {5000: (-6, "end"), 5500: (-10, "end")}, limit=200)
    d.text(315, bot + 52, "Số người dùng đồng thời", 20, MUTED)
    d.text(885, bot + 52, "Số người dùng đồng thời", 20, MUTED)
    # test environment: dev stack data on 19/12/2026
    env = [("Dữ liệu", "109.869 tin đăng"), ("Phần cứng", "1 máy, 8 nhân, 32 GB RAM")]
    w, gap, y = 560, 16, 432
    for i, (label, value) in enumerate(env):
        x = i * (w + gap)
        d.rect(x, y, w, 74, fill=WHITE, fs="solid", r=10, sw=1.4, rough=0.5)
        d.text(x + 22, y + 37, label, 20, MUTED, anchor="start")
        d.text(x + 150, y + 37, value, 26, anchor="start")
    return d.render()

def conclusion():
    d = S("end", 1136, 500)
    cols = [(196, MINT2, -1.5, "Kết luận", ["Nền tảng C2C\ngiao dịch COD", "AI harness có sandbox\nvà phê duyệt", "5.000 người dùng\nđồng thời"]),
            (568, WHITE, 1, "Hạn chế", ["Hãng vận chuyển\ncòn giả lập", "Kiểm thử trợ lý\ndùng runtime giả", "Chạy trên\nmột máy chủ"]),
            (940, SUN, -1, "Đề xuất", ["Kết nối thật\nGHN, GHTK", "Đánh giá trợ lý với\ncông cụ thật", "Mở rộng ra\nnhiều máy chủ"])]
    for x, fill, rot, head, items in cols:
        d.g(f"rotate({rot} {x} 250)")
        d.rect(x - 170, 20, 340, 460, r=6, fill=fill, fs="solid", sw=1.4)
        d.text(x, 70, head, 34)
        d.line(x - 120, 100, x + 120, 100, sw=1.6, stroke=MUTED)
        for i, t in enumerate(items):
            yy = 180 + i * 110
            d.text(x - 140, yy - 12 * t.count("\n"), "•", 24, anchor="start")
            d.text(x - 120, yy, t, 24, anchor="start")
        d.end()
    return d.render()


def requirements():
    # One lane per actor: users follow the item's journey, staff work on the console.
    d = S("req", 1136, 450)
    x0, x1 = 175, 1116

    # users: the journey of one item
    y, h, tip = 10, 150, 24
    steps = [("Tài khoản\nvà định danh", "điện thoại, Google,\nliên kết hãng"), ("Đăng bán", "ảnh, video,\nAI điền tin"),
             ("Khám phá", "tìm bằng câu,\nbằng ảnh"), ("Trao đổi\nvà giao dịch", "trả giá, COD,\ncảnh báo lừa đảo"),
             ("Hậu giao dịch", "đánh giá hai chiều")]
    w = (x1 - x0 - 4 * 4) / 5
    for i, (t, sub) in enumerate(steps):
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
    for y, role, boxes in rows:
        for i, (t, sub) in enumerate(boxes):
            cx = x0 + i * (bw + 14) + bw / 2
            d.node(cx, y + 50, bw, 100, t, sub, fill=SUN, fs="solid", size=24)
    # actor labels at the head of each lane
    for y, h, label in ((10, 150, "Người dùng"), (200, 100, "Điều phối viên"), (340, 100, "Quản trị viên")):
        d.person(40, y + h / 2 - 8, 0.6, head=MINT2 if y == 10 else SUN)
        d.text(40, y + h / 2 + 44, label, 20)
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
    # V-model: each development step on the left is checked by the test level facing it.
    d = S("test", 1136, 470)
    dev = ["Phân tích\nyêu cầu", "Thiết kế\nhệ thống", "Thiết kế\nkiến trúc", "Thiết kế\nmodule"]
    test = [("Kiểm thử chấp nhận", "UAT"), ("Kiểm thử hệ thống", "E2E test"),
            ("Kiểm thử tích hợp", "Integration test"), ("Kiểm thử đơn vị", "Unit test")]
    y0, h, pitch, step, w = 24, 70, 88, 50, 230
    s = step * h / pitch
    for i in range(4):
        y = y0 + i * pitch
        lx = 120 + step * i
        rx = 1016 - step * i
        d.poly([(lx, y), (lx + w, y), (lx + w + s, y + h), (lx + s, y + h)], fill=MINT, fs="solid", sw=1.8)
        d.text(lx + w / 2 + s / 2, y + h / 2, dev[i], 22)
        d.poly([(rx - w, y), (rx, y), (rx - s, y + h), (rx - w - s, y + h)], fill=SUN, fs="solid", sw=1.8)
        t, sub = test[i]
        d.text(rx - w / 2 - s / 2, y + h / 2 - 12, t, 22)
        d.text(rx - w / 2 - s / 2, y + h / 2 + 15, sub, 18, MUTED)
        d.arrow([(lx + w + s / 2 + 14, y + h / 2), (rx - w - s / 2 - 14, y + h / 2)], both=True, sw=2)
    yb = y0 + 4 * pitch
    l, r = 120 + step * 4, 1016 - step * 4
    d.poly([(l - w * 0 , yb), (r, yb), (r - s, yb + h), (l + s, yb + h)], fill=TEAL, fs="solid", sw=1.8)
    d.text(568, yb + h / 2, "Lập trình", 26, WHITE)
    # phase arrows along the outer edges of the V
    d.arrow([(78, 30), (300, 440)], sw=2)
    d.text(160, 262, "Giai đoạn phát triển", 22, MUTED, rotate=61.5)
    d.arrow([(836, 440), (1058, 30)], sw=2)
    d.text(976, 262, "Giai đoạn kiểm thử", 22, MUTED, rotate=-61.5)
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

DRAWINGS = {
    "agenda": agenda, "context": context,
    "actors": actors, "cod": cod, "orders": orders,
    "coordination": coordination, "durable": durable, "ai": ai_overview, "search": search,
    "videofill": videofill, "scam": scam, "agent": agent, "chotot": chotot, "harness": harness, "sandbox": sandbox,
    "context_layers": context_layers, "harness_eval": harness_eval, "results": results, "conclusion": conclusion,
    "requirements": requirements, "implementation": implementation, "testing": testing, "deploy": deploy,
}
