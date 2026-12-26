"""CRUCIBLE, the walking furnace: Governor of the Foundry, fourth of HEXA's sides.

A round iron belly on four squat legs, chimneys for a spine, and two crane
arms carrying ladles. Its furnace door is a hexagon, and the only light it has.
It walks ahead of the runner and faces left.
Rebuild: py SPRITES-suggestions/chapter_1/source/crucible.py
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[2] / "global/source"))
from math import cos, sin, pi, radians, hypot
import random
from PIL import Image
import forge
from forge import Sprite, rgb
from artkit import boss_sheet, ROOT

W, H = 304, 224
forge.W, forge.H, forge.OX, forge.OY = W, H, 0, 0
C = (166, 124)
DOOR = (124, 140)
FLOOR = 222


def turn(p, about, deg):
    a = radians(deg); x, y = p[0] - about[0], p[1] - about[1]
    return about[0] + x * cos(a) - y * sin(a), about[1] + x * sin(a) + y * cos(a)


def hexagon(x, y, r, tilt=30., squash=1.):
    out = []
    for k in range(6):
        px, py = turn((x + r * cos(k * pi / 3), y + r * sin(k * pi / 3)), (x, y), tilt); out.append((x + (px - x) * squash, py))
    return out


class Crucible:
    def __init__(self, **pose):
        self.p = dict(dx=0, dy=0, tilt=0, walk=0., stride=11, open=0., heat=.5, cracks=0, live=1, puff=0, steam=0, stream=0, sparks=0, splay=0, wound=0,
                      near=((112, 66), (70, 98), 0), far=((92, 48), (38, 76), 0)); self.p.update(pose)
        s = self.s = Sprite(); s.pose = {}
        self.iron = s.material("100b0f", "1f171b", "34282b", "4f3f3f", "74605a", "a58d7c", "dcc4a4")
        self.back = s.material("0c0809", "191112", "271b1b", "382826", "4c3730")
        self.rust = s.material("260d0a", "4a1c12", "78321b", "a84f26", "d67d3c", "f6b46c")
        self.brass = s.material("4a2412", "7e4218", "b86e22", "e8a238", "ffd778")
        self.ink = s.material("0b0607")
        hot = ("7a1c08", "c23c0a", "f06a14", "ff9a2a", "ffcf5c", "fff4b8") if self.p["live"] else ("1c0f0e", "2a1512", "3c1c15", "4c241a", "5a2c1e", "6a3624")
        self.hot = hot; self.flat = [s.material(c) for c in hot]
        self.ring, self.ringlit = ("ff3566", "ff8f9c") if self.p["live"] else ("4a1f2c", "5d2a34")

    def body(self, p):
        x, y = turn(p, C, self.p["tilt"]); return x + self.p["dx"], y + self.p["dy"]

    # --- Limbs ---------------------------------------------------------------
    def leg(self, hip, foot, phase, back):
        s = self.s; s.xf = lambda p: p; a = self.p["walk"] + phase; metal = self.back if back else self.iron
        hx, hy = self.body(hip); fx = foot[0] + cos(a) * self.p["stride"] + (foot[0] - 166) * self.p["splay"]; fy = FLOOR - 9 - max(0, sin(a)) * self.p["stride"] * .75
        out = -1 if foot[0] < 166 else 1; kx, ky = (hx + fx) / 2 + out * (11 + self.p["dy"] * .35), (hy + fy) / 2 - 6
        s.limb(metal, [(hx, hy, 13), (kx, ky, 11)]); s.limb(metal, [(kx, ky, 9.5), (fx, fy - 2, 8)])
        if not back:
            s.shape(self.rust, hexagon(kx, ky, 10), 4, False); s.shape(self.iron, hexagon(kx, ky, 5), 2, False)
            s.limb(self.brass, [(hx + out * 9, hy + 4, 2), (fx + out * 3, fy - 8, 2)])
        s.shape(metal, [(fx - 17, fy + 9), (fx - 14, fy - 1), (fx - 7, fy - 6), (fx + 8, fy - 6), (fx + 14, fy - 1), (fx + 16, fy + 9)], 5, False)
        if not back:
            s.shape(self.rust, [(fx - 17, fy + 9), (fx - 16, fy + 4), (fx + 15, fy + 4), (fx + 16, fy + 9)], 2, False, shadow=0)
            for d in (-9, 0, 9): s.light([(fx + d, fy + 1)], "a58d7c")

    def arm(self, shoulder, elbow, wrist, angle, back):
        s = self.s; s.xf = self.body; metal = self.back if back else self.iron; trim = self.back if back else self.rust
        s.limb(metal, [shoulder + (13,), ((shoulder[0] + elbow[0]) / 2, (shoulder[1] + elbow[1]) / 2 - 4, 10.5), elbow + (9,)])
        s.limb(metal, [elbow + (9,), ((elbow[0] + wrist[0]) / 2, (elbow[1] + wrist[1]) / 2 - 2, 7.5), wrist + (6,)])
        if not back:  # Hydraulic ram along the top, hazard bands on the forearm
            s.limb(self.brass, [(shoulder[0] - 8, shoulder[1] - 15, 2.6), (elbow[0] + 12, elbow[1] - 9, 2.6)]); s.limb(self.iron, [(shoulder[0] - 2, shoulder[1] - 14, 4), ((shoulder[0] + elbow[0]) / 2, (shoulder[1] + elbow[1]) / 2 - 13, 4)])
            for t in (.3, .5, .7):
                x, y = elbow[0] + (wrist[0] - elbow[0]) * t, elbow[1] + (wrist[1] - elbow[1]) * t; n = hypot(wrist[0] - elbow[0], wrist[1] - elbow[1]); ux, uy = (wrist[0] - elbow[0]) / n, (wrist[1] - elbow[1]) / n
                s.shape(self.brass, [(x - uy * 8 - ux * 3, y + ux * 8 - uy * 3), (x + uy * 8 - ux * 1, y - ux * 8 - uy * 1), (x + uy * 8 + ux * 4, y - ux * 8 + uy * 4), (x - uy * 8 + ux * 2, y + ux * 8 + uy * 2)], 5, False, shadow=0)
        for (x, y), r in ((elbow, 12), (shoulder, 15)):
            s.shape(trim, hexagon(x, y, r, 0), 5, False); s.shape(metal, hexagon(x, y, r * .55, 0), 3, False)
            if not back: s.light([(x + 1, y - 1)], "dcc4a4")
        self.ladle(wrist, angle, back)

    def ladle(self, wrist, angle, back):
        """Bucket on a yoke. It hangs level unless poured, whatever the body does."""
        s = self.s; w = self.body(wrist); s.xf = lambda p: turn((p[0] + w[0], p[1] + w[1]), w, angle); metal = self.back if back else self.iron
        for x in (-1, 1): s.limb(metal, [(0, 0, 3.2), (x * 21, 10, 2.8), (x * 23, 22, 3)])
        s.shape(self.flat[3 if back else 4], [(-21, 13), (-12, 10), (12, 10), (21, 13), (20, 19), (-20, 19)], 3, False)
        s.shape(metal, [(-24, 17), (24, 17), (21, 40), (14, 50), (-14, 50), (-21, 40)], 15, False)
        s.shape(self.back if back else self.rust, [(-27, 14), (-20, 16), (24, 16), (24, 21), (-24, 21)], 2.4, False)
        if not back:
            s.shape(self.rust, [(-22.5, 33), (22.5, 33), (21.5, 38), (-21.5, 38)], 2.4, False, shadow=0)
            for x in (-16, -8, 0, 8, 16): s.light([(x, 35)], "f6b46c")
            for x, n in ((-15, 15), (-5, 8), (9, 11)): s.light([(x, 17), (x, 17 + n)], self.hot[3]); s.light([(x + 1, 17), (x + 1, 14 + n)], self.hot[4])
        s.light([(-18, 13), (18, 13)], self.hot[5 if not back else 4]); s.shape(metal, hexagon(0, 0, 7, 0), 3, False)
        self.lip = s.xf((-27, 14))

    # --- Body ----------------------------------------------------------------
    def stack(self): return (246, 50) if self.p["wound"] > 1 else (224, 34)

    def chimneys(self):
        s = self.s; s.xf = self.body
        for k, (x, y, tx, ty, r, m) in enumerate(((226, 104, 252, 62, 9, self.back), (182, 74, 188, 21, 12, self.rust), (209, 84) + self.stack() + (10.5, self.rust))):
            s.limb(m, [(x, y, r + 2.5), ((x + tx) / 2, (y + ty) / 2, r + .5), (tx, ty, r)]); n = hypot(tx - x, ty - y); ux, uy = (tx - x) / n, (ty - y) / n
            for t in (.35, .68): qx, qy = x + (tx - x) * t, y + (ty - y) * t; s.limb(self.iron, [(qx + uy * (r + .5), qy - ux * (r + .5), 2.6), (qx - uy * (r + .5), qy + ux * (r + .5), 2.6)])
            qx, qy = tx + ux * 4, ty + uy * 4; s.limb(self.iron, [(qx + uy * r, qy - ux * r, 4.4), (qx - uy * r, qy + ux * r, 4.4)])
            qx, qy = tx + ux * 9, ty + uy * 9
            for d, c in ((0, 2), (1, 4)): s.light([(qx + uy * (r - d * 3) - ux * d, qy - ux * (r - d * 3) - uy * d), (qx - uy * (r - d * 3) - ux * d, qy + ux * (r - d * 3) - uy * d)], self.hot[c])

    def belly(self):
        s = self.s; s.xf = self.body; round_ = lambda rx, ry, a0=0, a1=360, n=36: [(C[0] + rx * cos(radians(a0 + (a1 - a0) * k / n)), C[1] + ry * sin(radians(a0 + (a1 - a0) * k / n))) for k in range(n + 1)]
        s.shape(self.iron, round_(67, 62)[:-1], 48, contrast=.95)
        for a in (-62, -28, 28, 62):  # Riveted plates, following the curve
            pts = [(C[0] + 67 * sin(radians(a)) * cos(radians(b)), C[1] + 62 * sin(radians(b))) for b in range(-80, 81, 8)]
            s.seam(pts, -1); s.seam([(x + 1, y) for x, y in pts], 1)
        for lo, hi, mat in ((-6, 8, self.rust), (34, 43, self.iron)):  # Girdles
            top = [(C[0] + 68 * cos(radians(a)) * (1 - (lo / 62) ** 2) ** .5, C[1] + lo + 7 * sin(radians(a))) for a in range(0, 181, 9)]; bot = [(C[0] + 68 * cos(radians(a)) * (1 - (hi / 62) ** 2) ** .5, C[1] + hi + 7 * sin(radians(a))) for a in range(180, -1, -9)]
            s.shape(mat, top + bot, 4, False)
            for a in range(15, 100, 17): s.light([(C[0] + 68 * cos(radians(a)) * (1 - (lo / 62) ** 2) ** .5, C[1] + (lo + hi) / 2 + 7 * sin(radians(a)))], "f6b46c")
        # Collar and lid
        s.shape(self.iron, [(126, 76), (132, 62), (150, 56), (182, 56), (200, 62), (206, 76), (186, 82), (146, 82)], 8); s.shape(self.rust, [(128, 73), (145, 78), (187, 78), (204, 73), (204, 79), (187, 85), (145, 85), (128, 79)], 3, False)
        lid = [(142, 58), (147, 47), (160, 42), (174, 42), (187, 47), (190, 58), (166, 62)]
        if self.p["wound"] > 1:  # Knocked loose: the fire shows under it
            s.shape(self.ink, [(146, 48), (188, 54), (188, 62), (146, 62)], 1, False, shadow=0); s.shape(self.flat[3], [(149, 52), (180, 57), (180, 61), (149, 61)], 1, False, shadow=0); lid = [turn((x, y - 7), (188, 54), 15) for x, y in lid]
        s.shape(self.iron, lid, 7)
        for x in (150, 158, 166, 174, 182): s.light([(x, 66), (x, 71)], self.hot[3]); s.light([(x + 1, 66), (x + 1, 71)], self.hot[1])
        # Pressure gauge and pipes on the flank
        if not self.p["wound"]: s.limb(self.brass, [(196, 86, 3), (214, 98, 3), (218, 122, 3), (212, 146, 3)])
        else:  # Burst with the first tank: both ends hang open
            s.limb(self.brass, [(196, 86, 3), (208, 92, 3), (222, 88, 3.6)]); s.limb(self.brass, [(226, 126, 3.8), (217, 134, 3), (212, 146, 3)])
            for q in ((223, 88), (227, 125)): s.shape(self.ink, hexagon(*q, 3.4, 0), 1, False, shadow=0)
        s.shape(self.brass, hexagon(198, 104, 9, 0), 3, False); s.shape(self.ink, hexagon(198, 104, 5.5, 0), 1, False, shadow=0); s.light([(198, 104), (201, 101)], self.hot[4])
        for y in (142, 147, 152): s.light([(188, y + 3), (206, y - 1)], self.hot[1]); s.light([(189, y + 2), (205, y - 2)], self.hot[3])
        if self.p["wound"] > 1:  # The second tank bent a plate out of the casing
            s.shape(self.ink, [(130, 90), (152, 84), (172, 94), (166, 112), (142, 114)], 1, False, shadow=0)
            for q in ((138, 94, 160, 90), (141, 101, 166, 98), (145, 108, 163, 106)): s.light([q[:2], q[2:]], self.hot[2]); s.light([(q[0], q[1] + 1), (q[2], q[3] + 1)], self.hot[1])
            s.shape(self.iron, [(130, 89), (152, 83), (158, 72), (136, 73)], 5, False, .12); s.light([(130, 90), (152, 84)], "dcc4a4")
        if self.p["cracks"]:
            lines = [[(148, 112), (160, 104), (158, 92), (168, 84)], [(160, 104), (174, 108), (184, 100)], [(150, 154), (164, 160), (170, 172), (182, 178)], [(164, 160), (178, 154), (186, 162), (200, 158)], [(112, 104), (118, 92), (112, 84)], [(150, 132), (166, 136), (176, 130), (190, 134)]]
            for d, c in ((-1, 1), (1, 1), (0, 4 if self.p["cracks"] == 1 else 5)):
                for l in lines: s.light([(x, y + d) for x, y in l], self.hot[c])

    def door(self):
        s = self.s; s.xf = self.body; x, y = DOOR; q = .86; k = self.p["open"]
        s.shape(self.iron, hexagon(x, y, 39, 30, q), 6, False); s.shape(self.rust, hexagon(x, y, 34, 30, q), 4, False)
        for px, py in hexagon(x, y, 36, 0, q): s.light([(px, py), (px + 1, py)], "f6b46c")
        s.shape(self.ink, hexagon(x, y, 29, 30, q), 1, False, shadow=0); h = hexagon(x, y, 28, 30, q)
        heat = self.p["heat"]
        for r, c in ((27, 0), (24, 1), (20 + heat * 3, 2), (14 + heat * 4, 3), (9 + heat * 4, 4), (4 + heat * 5, 5)): s.shape(self.flat[c], hexagon(x, y, r, 30, q), 1, False, shadow=0)
        if k < 1:  # Six shutters close to a smaller hexagon
            gap = 11 + 17 * k
            outer, inner = hexagon(x, y, 28.5, 30, q), hexagon(x, y, gap, 30, q)
            for i in range(6): j = (i + 1) % 6; s.shape(self.iron, [outer[i], outer[j], inner[j], inner[i]], 3, False, .02 if i % 2 else -.06)
            for i in range(6): s.seam([outer[i], inner[i]], -2)
            hh = hexagon(x, y, gap, 30, q); s.light(hh + hh[:1], self.ring); hh = hexagon(x, y, gap + 1, 30, q); s.light(hh + hh[:1], self.ring)
        else:
            s.light(h + h[:1], self.ring); h = hexagon(x, y, 27, 30, q); s.light(h + h[:1], self.ringlit)
        s.shape(self.iron, [(x + 26, y - 20), (x + 35, y - 18), (x + 35, y - 8), (x + 27, y - 9)], 3, False); s.shape(self.iron, [(x + 27, y + 9), (x + 35, y + 8), (x + 35, y + 18), (x + 26, y + 20)], 3, False)

    # --- Fire, drawn over the shaded sprite ------------------------------------
    def over(self, img):
        p = self.p; px = img.load(); rng = random.Random(3)
        def put(x, y, c, a=255):
            x, y = round(x), round(y)
            if 0 <= x < W and 0 <= y < H:
                old = px[x, y]; c = rgb(c); a = max(a, 0)
                if old[3]: c = tuple(round(o + (n - o) * a / 255) for o, n in zip(old, c)); a = 255
                px[x, y] = c + (a,)
        def blob(cx, cy, r, c, a=255):
            for y in range(int(cy - r), int(cy + r) + 1):
                for x in range(int(cx - r), int(cx + r) + 1):
                    if (x - cx) ** 2 + (y - cy) ** 2 <= r * r: put(x, y, c, a)
        if p["live"]:  # Firelight from the door on the iron around it
            x, y = self.body(DOOR); reach = 46 + 26 * p["open"]
            for j in range(int(y - reach), int(y + reach)):
                for i in range(int(x - reach), int(x + reach)):
                    d = hypot(i - x, j - y) / reach
                    if .5 < d < 1 and 0 <= i < W and 0 <= j < H and px[i, j][3]: put(i, j, "ff7a1c", int(int((1 - d) * 8) / 4 * (45 + 60 * p["open"])))
        if p["puff"]:
            for k, (tx, ty) in enumerate(((191, 10), (self.stack()[0] + 4, self.stack()[1] - 10), (258, 52))):
                x, y = self.body((tx, ty)); n = (p["puff"] + k * 2) % 6
                for c, r in (("5a2c1c", 7), ("a04a1e", 5), ("f08a2c", 3)): blob(x + n * 1.6, y - n * 1.4, max(1, r - n * .6), c, 230 - n * 22)
        if p["stream"]:
            x, y = self.lip
            for j in range(int(y), H):
                w = 3 + (j - y) * .02 + p["stream"] * .8; o = -min(9, (j - y) * .22)
                for i in range(int(-w), int(w) + 1): put(x + o + i, j, self.hot[2 if abs(i) > w - 1.5 else 3 if abs(i) > w - 3 else 5])
            for k in range(26): r = rng.uniform(0, 1); put(x - 9 + rng.uniform(-30, 26) * r, H - 2 - rng.uniform(0, 20) * (1 - r), self.hot[rng.choice((3, 4, 5))])
            for k in range(7): blob(x - 9 + (k - 3) * 6, H - 2, 6 - abs(k - 3), self.hot[3]); blob(x - 9 + (k - 3) * 5, H - 1, 4 - abs(k - 3), self.hot[5])
        if p["steam"]:
            x, y = self.body((DOOR[0] - 30, DOOR[1] + 4))
            for c, m in (("8a5a48", 1), ("c89a78", .74), ("fff0d8", .42)):
                for k in range(7):
                    if k <= p["steam"] * 2: blob(x - k * 9, y + sin(k * 2.1 + p["steam"]) * 5, (5 + k * 1.7) * m, c, 235)
        if p["wound"] and p["live"]:
            x, y = self.body((226, 84))
            for c, m in (("6a4a40", 1), ("b89a88", .72), ("f0e4d4", .4)):
                for k in range(4): blob(x + 2 + k * 5, y - k * 6 - sin(p["walk"] + k) * 3, (3 + k * 1.5) * m, c, 230)
        n = p["sparks"]
        for k in range(24 if n else 0):
            a = rng.uniform(2.2, 5.6); d = rng.uniform(6, 20) * n; x, y = self.body((C[0] - 10, C[1] - 20)); x += cos(a) * (40 + d); y += sin(a) * (34 + d) + n * n
            for u in range(2): put(x + u, y, "ffcf5c"); put(x + u, y + 1, "f06a14")
        return img

    def draw(self):
        p = self.p; self.lip = (0, 0)
        self.arm((148, 78), *p["far"], back=True)
        self.leg((146, 172), (146, 0), pi, True); self.leg((192, 172), (196, 0), 0, True)
        self.chimneys(); self.leg((206, 168), (228, 0), pi, False); self.belly(); self.leg((132, 172), (112, 0), 0, False); self.door()
        self.arm((176, 84), *p["near"], back=False)
        return self.over(self.s.image(rim="a8481c"))


def walk(i, n, **more):
    a = i * 2 * pi / n
    pose = dict(walk=a, dy=1.8 * sin(2 * a), tilt=1.2 * sin(a), heat=.5 + .4 * sin(a), puff=i % 6 + 1, near=((112, 64 + sin(a)), (68 + 2 * cos(a), 94 + 2 * sin(a)), 5 * sin(a)), far=((94, 46 - sin(a)), (40 - 2 * cos(a), 70 - 2 * sin(a)), -5 * sin(a)))
    pose.update(more); return Crucible(**pose)


def main():
    pour = [dict(near=((110, 54), (66, 78), 4), tilt=2), dict(near=((108, 72), (68, 118), -28), tilt=-3, heat=.9), dict(near=((108, 78), (70, 130), -66), tilt=-6, stream=2, heat=1), dict(near=((108, 78), (70, 128), -58), tilt=-6, stream=1, heat=1)]
    vent = [dict(near=((116, 48), (76, 40), 6), tilt=3, open=.1), dict(near=((118, 42), (80, 26), 10), far=((96, 34), (40, 34), 8), tilt=5, open=.3, heat=.9, steam=1), dict(near=((118, 42), (80, 26), 12), far=((96, 34), (40, 34), 10), tilt=5, open=.35, heat=1, steam=2), dict(near=((118, 44), (80, 30), 8), far=((96, 34), (40, 36), 6), tilt=4, open=.3, heat=.9, steam=3)]
    raised = dict(near=((122, 52), (74, 66), 12), far=((98, 38), (38, 50), -10), dy=22, stride=0, splay=.22, cracks=2, open=1., wound=2)
    rows = [[walk(i, 6) for i in range(6)], [walk(i, 4, puff=0, **q) for i, q in enumerate(pour)], [walk(i, 4, puff=i + 1, **q) for i, q in enumerate(vent)],
            [walk(0, 4, cracks=1, wound=2), walk(2, 4, cracks=1, wound=2), Crucible(heat=.6, sparks=1, **raised), Crucible(heat=1., sparks=2, puff=3, **raised)],
            [Crucible(live=0, cracks=1, wound=2, dy=26 + i * 3, tilt=-9 - i * 3, stride=0, splay=.35 + i * .06, heat=.2, near=((106, 92), (72, 134 - i * 6), 38), far=((92, 72), (50, 104), -30), sparks=3 - i) for i in range(2)]]
    # One set for every tank it has lost, then the same with the fire showing.
    for hurt in (dict(wound=1), dict(wound=2), dict(wound=2, cracks=1)):
        rows += [[walk(i, 6, **hurt) for i in range(6)], [walk(i, 4, puff=0, **q, **hurt) for i, q in enumerate(pour)], [walk(i, 4, puff=i + 1, **q, **hurt) for i, q in enumerate(vent)]]
    if __name__ != "__main__": return rows
    boss_sheet("crucible", [[c.draw() for c in row] for row in rows], (W, H), "#2a1512")


if __name__ == "__main__": main()
