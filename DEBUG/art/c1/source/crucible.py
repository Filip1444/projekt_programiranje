"""CRUCIBLE, the walking furnace: Governor of the Foundry, fourth of HEXA's sides.

A round iron belly on four squat legs, chimneys for a spine, and two crane
arms carrying ladles. Its furnace door is a hexagon, and the only light it has.
It walks ahead of the runner and faces left.
Each move is a few key poses with the frames between them worked out by mix().
Rebuild: py DEBUG/art/c1/source/crucible.py
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[3] / "art/global/source"))
from math import cos, sin, pi, radians, hypot
import random
from PIL import Image
import forge
from forge import Sprite, rgb
from artkit import pose_sheet

W, H = 304, 224
forge.W, forge.H, forge.OX, forge.OY = W, H, 0, 0
forge.FLAT = False  # Full round shading, like all of the Governors.
C = (166, 124)
DOOR = (124, 140)
# Two windows in the belly. The game fills them with fire: that is how hot it is.
WINDOWS = ((177, 153), (205, 151))
# Without its tanks the front tears open: a bare heart, and six jaws that clench over it.
# Every hit tears one off, in this order, and it never grows back.
JAWS = (210, 330, 90, 150, 270, 30)
RIM = 44
FLOOR = 222


def turn(p, about, deg):
    a = radians(deg); x, y = p[0] - about[0], p[1] - about[1]
    return about[0] + x * cos(a) - y * sin(a), about[1] + x * sin(a) + y * cos(a)


def mix(a, b, t):
    """The pose a part t of the way from a to b. What cannot be measured changes halfway."""
    if isinstance(a, dict): return {k: mix(a.get(k, b.get(k)), b.get(k, a.get(k)), t) for k in {**a, **b}}
    if isinstance(a, tuple): return tuple(mix(p, q, t) for p, q in zip(a, b))
    if isinstance(a, str) or isinstance(b, str): return b if t >= .5 else a
    return a + (b - a) * t


def hexagon(x, y, r, tilt=30., squash=1.):
    out = []
    for k in range(6):
        px, py = turn((x + r * cos(k * pi / 3), y + r * sin(k * pi / 3)), (x, y), tilt); out.append((x + (px - x) * squash, py))
    return out


class Crucible:
    def __init__(self, **pose):
        self.p = dict(dx=0, dy=0, tilt=0, walk=0., stride=11, open=0., heat=.5, cracks=0, live=1, stream=0, sparks=0, splay=0, wound=0, swell=0., splat=0., topple=0., fill=0., heart=0, grow=1., lost=0, jam=0, nearhold="ladle", farhold="ladle", 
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
        hold = self.p["farhold" if back else "nearhold"]
        if hold == "ladle": self.ladle(wrist, angle, back)
        elif hold == "mold": self.mold(wrist, angle)
        else: self.clamp(wrist, angle, back)

    def clamp(self, wrist, angle, back):
        """An empty hand: two jaws. The game hangs the coolant tank in the near one."""
        s = self.s; w = self.body(wrist); s.xf = lambda p: turn((p[0] + w[0], p[1] + w[1]), w, angle); metal = self.back if back else self.iron
        for x in (-1, 1): s.limb(metal, [(0, 0, 4), (x * 11, 7, 3.6), (x * 8, 17, 2.6)])
        s.shape(self.back if back else self.rust, hexagon(0, 0, 8, 0), 3, False)

    def mold(self, wrist, angle):
        """A trough with the shape of a slab in it, filling up."""
        s = self.s; w = self.body(wrist); s.xf = lambda p: turn((p[0] + w[0], p[1] + w[1]), w, angle)
        for x in (-1, 1): s.limb(self.iron, [(0, 0, 3), (x * 25, 9, 2.8), (x * 27, 20, 3)])
        s.shape(self.ink, [(-29, 14), (29, 14), (27, 24), (-27, 24)], 1, False, shadow=0); k = self.p["fill"]
        if k > .05:
            for c, d in ((2, 0), (4, 2), (5, 4)): s.shape(self.flat[c], [(-27, 24 - 8 * k + d), (27, 24 - 8 * k + d), (26, 25), (-26, 25)], 1, False, shadow=0)
        s.shape(self.iron, [(-33, 18), (33, 18), (28, 44), (-28, 44)], 6, False); s.shape(self.rust, [(-35, 17), (35, 17), (34, 23), (-34, 23)], 2.4, False)
        s.shape(self.ink, hexagon(0, 33, 7, 0), 1, False, shadow=0)
        if k > .3: h = hexagon(0, 33, 6, 0); s.light(h + h[:1], self.hot[3])
        s.shape(self.iron, hexagon(0, 0, 7, 0), 3, False)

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
            if self.p["topple"] and k != 0:  # Off its seat and over the side
                (tx, ty), (ax, ay) = turn((tx, ty), (x, y), self.p["topple"] * (38 if k == 1 else 62)), (x, y)
            s.limb(m, [(x, y, r + 2.5), ((x + tx) / 2, (y + ty) / 2, r + .5), (tx, ty, r)]); n = hypot(tx - x, ty - y); ux, uy = (tx - x) / n, (ty - y) / n
            for t in (.35, .68): qx, qy = x + (tx - x) * t, y + (ty - y) * t; s.limb(self.iron, [(qx + uy * (r + .5), qy - ux * (r + .5), 2.6), (qx - uy * (r + .5), qy + ux * (r + .5), 2.6)])
            qx, qy = tx + ux * 4, ty + uy * 4; s.limb(self.iron, [(qx + uy * r, qy - ux * r, 4.4), (qx - uy * r, qy + ux * r, 4.4)])
            qx, qy = tx + ux * 9, ty + uy * 9
            for d, c in ((0, 2), (1, 4)): s.light([(qx + uy * (r - d * 3) - ux * d, qy - ux * (r - d * 3) - uy * d), (qx - uy * (r - d * 3) - ux * d, qy + ux * (r - d * 3) - uy * d)], self.hot[c])

    def belly(self):
        s = self.s; s.xf = self.body; more = self.p["swell"]; round_ = lambda rx, ry, a0=0, a1=360, n=36: [(C[0] + rx * cos(radians(a0 + (a1 - a0) * k / n)), C[1] + ry * sin(radians(a0 + (a1 - a0) * k / n))) for k in range(n + 1)]
        s.shape(self.iron, round_(67 + more, 62 + more * .8)[:-1], 48, contrast=.95)
        for a in (-62, -28, 28, 62):  # Riveted plates, following the curve
            pts = [(C[0] + (67 + more) * sin(radians(a)) * cos(radians(b)), C[1] + (62 + more * .8) * sin(radians(b))) for b in range(-80, 81, 8)]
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
        # A coolant pipe over the shoulder
        if not self.p["wound"]: s.limb(self.brass, [(196, 86, 3), (212, 94, 3), (221, 112, 3)])
        else:  # Burst with the first tank: both ends hang open
            s.limb(self.brass, [(196, 86, 3), (208, 92, 3), (222, 88, 3.6)]); s.limb(self.brass, [(230, 122, 3.8), (222, 126, 3)])
            for q in ((223, 88), (231, 121)): s.shape(self.ink, hexagon(*q, 3.4, 0), 1, False, shadow=0)
        if self.p["heart"]: self.ribs(); return
        # The pressure gauge
        s.shape(self.brass, hexagon(198, 104, 9, 0), 3, False); s.shape(self.ink, hexagon(198, 104, 5.5, 0), 1, False, shadow=0); s.light([(198, 104), (201, 101)], self.hot[4])
        if self.p["wound"] > 1 and not self.p["heart"]:  # The second tank bent a plate out of the casing
            s.shape(self.ink, [(130, 90), (152, 84), (172, 94), (166, 112), (142, 114)], 1, False, shadow=0)
            for q in ((138, 94, 160, 90), (141, 101, 166, 98), (145, 108, 163, 106)): s.light([q[:2], q[2:]], self.hot[2]); s.light([(q[0], q[1] + 1), (q[2], q[3] + 1)], self.hot[1])
            s.shape(self.iron, [(130, 89), (152, 83), (158, 72), (136, 73)], 5, False, .12); s.light([(130, 90), (152, 84)], "dcc4a4")
        if self.p["cracks"]:
            lines = [[(148, 112), (160, 104), (158, 92), (168, 84)], [(160, 104), (174, 108), (184, 100)], [(150, 154), (164, 160), (170, 172), (182, 178)], [(164, 160), (178, 154), (186, 162), (200, 158)], [(112, 104), (118, 92), (112, 84)], [(150, 132), (166, 136), (176, 130), (190, 134)]]
            for d, c in ((-1, 1), (1, 1), (0, 4 if self.p["cracks"] == 1 else 5)):
                for l in lines: s.light([(x, y + d) for x, y in l], self.hot[c])
        for k, (x, y) in enumerate(WINDOWS): self.window(x, y, self.p["cracks"] and k)

    def ribs(self):
        """Where the windows were: the casing is gone, and the fire shows between its ribs."""
        s = self.s; hot = self.p["heat"] > .85
        s.shape(self.ink, [(150, 134), (214, 133), (221, 146), (210, 166), (184, 181), (150, 182)], 1, False, shadow=0)
        for c, d in ((0, 3), (hot, 7), (1 + hot * 2, 12)): s.shape(self.flat[c], [(150, 134 + d), (212 - d, 133 + d), (219 - d, 146), (209 - d, 166 - d * .5), (183 - d, 180 - d), (150, 181 - d)], 1, False, shadow=0)
        for top, mid, low in (((178, 132), (184, 156), (177, 182)), ((194, 131), (200, 153), (191, 177)), ((209, 131), (215, 148), (206, 169))): s.limb(self.iron, [top + (4,), mid + (4.4,), low + (3.4,)])
        for a, b in (((160, 133), (166, 126)), ((186, 131), (190, 124)), ((213, 132), (222, 126)), ((219, 150), (227, 147)), ((205, 170), (212, 175))): s.light([a, b], self.hot[2 + hot])
        for l in ([(140, 98), (148, 88), (146, 78)], [(158, 108), (170, 100), (172, 88), (182, 82)], [(170, 100), (186, 104), (196, 96)]):
            for d, c in ((-1, 1), (1, 1), (0, 5 if hot else 3)): s.light([(x, y + d) for x, y in l], self.hot[c])

    def heart(self):
        """The bare fire and the jaws around it. open 0 is clenched, 1 is spread like a flower."""
        s = self.s; s.xf = self.body; x, y = DOOR; q = .88; k, g, heat = self.p["open"], self.p["grow"], self.p["heat"]
        def at(r, side, deg): a = radians(deg); return x + (r * cos(a) - side * sin(a)) * q, y + r * sin(a) + side * cos(a)
        s.shape(self.back, [at(RIM + (8 if i % 2 else 2 + i % 3), 0, i * 20 + 6) for i in range(18)], 7, False)  # Torn casing
        s.shape(self.rust, hexagon(x, y, RIM, 30, q), 3, False); s.shape(self.ink, hexagon(x, y, RIM - 4, 30, q), 1, False, shadow=0)
        for r, c in ((38, 0), (34, 1), (27 + heat * 4, 2), (20 + heat * 5, 3), (13 + heat * 5, 4), (6 + heat * 6, 5)): s.shape(self.flat[c], hexagon(x, y, r * (.5 + .5 * g), 30, q), 1, False, shadow=0)
        for r, c in ((RIM - 4, self.ring), (RIM - 5, self.ringlit)): h = hexagon(x, y, r, 30, q); s.light(h + h[:1], c)
        for i, deg in enumerate(JAWS):
            if i < self.p["lost"]:  # Torn out by the root
                s.shape(self.ink, [at(RIM - 5, -9, deg), at(RIM - 1, -4, deg), at(RIM - 6, 1, deg), at(RIM, 8, deg), at(RIM + 7, 7, deg), at(RIM + 5, -8, deg)], 1, False, shadow=0)
                s.light([at(RIM + 1, -5, deg), at(RIM + 3, 0, deg), at(RIM + 2, 5, deg)], self.hot[3]); s.light([at(RIM + 2, -4, deg), at(RIM + 4, 0, deg)], self.hot[1]); continue
            if g < .1: continue
            tip = RIM - (RIM - 7 - 64 * k) * g
            while tip > RIM and s.xf(at(tip + 2, 0, deg))[1] > FLOOR: tip -= 1  # Not into the roof
            mid = RIM + (tip - RIM) * .48; out = tip > RIM; wide = 12 if out else 11.5
            s.shape(self.iron, [at(RIM + 3, -14, deg), at(RIM + 3, 14, deg), at(mid, wide, deg), at(tip, 1.5, deg), at(tip, -1.5, deg), at(mid, -wide, deg)], 7, False, .04)
            s.light([at(RIM - 3, 0, deg), at(tip + (3 if tip < RIM else -3), 0, deg)], "dcc4a4"); s.light([at(mid, wide - 1, deg), at(tip, 1, deg)], self.hot[3]); s.light([at(mid, 1 - wide, deg), at(tip, -1, deg)], self.hot[2])
            s.shape(self.brass, [at(RIM + 9 - 9 * out, -11, deg), at(RIM + 9 - 9 * out, 11, deg), at(RIM + 1 - 5 * out, 13, deg), at(RIM + 1 - 5 * out, -13, deg)], 3, False)
            for d in (-7, 7): s.light([at(RIM + 5 - 7 * out, d, deg)], "fff5bd")

    def window(self, x, y, shut):
        """A black pane in a brass frame. They go with the last tank."""
        s = self.s; pane = lambda w, h, c: [(x - w + c, y - h), (x + w - c, y - h), (x + w, y - h + c), (x + w, y + h), (x - w, y + h), (x - w, y - h + c)]
        s.shape(self.ink, pane(14, 18, 6), 1, False, shadow=0); s.shape(self.brass, pane(13, 17, 6), 2.2, False, -.12, 0)
        s.shape(self.ink, pane(9, 13, 3), 1, False, shadow=0)
        if shut:
            s.shape(self.iron, pane(12, 15, 1), 2, False, .05); s.seam([(x - 11, y + 11), (x + 11, y - 11)], -2)
            for a, b in ((-9, -10), (8, -10), (-9, 10), (8, 10)): s.light([(x + a, y + b), (x + a + 1, y + b)], "dcc4a4")
        else: s.light([(x - 5, y + 3), (x + 1, y - 7)], "2c2024")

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
            if self.p["jam"]:  # Hit too early: one shutter is bent across the hole, and nothing glows
                s.shape(self.ink, hexagon(x, y, gap, 30, q), 1, False, shadow=0)
                s.shape(self.iron, [(x - 24, y - 12), (x - 17, y - 20), (x + 23, y + 9), (x + 15, y + 19)], 3, False, .12); s.light([(x - 17, y - 19), (x + 22, y + 9)], "dcc4a4")
                return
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
                    if .5 < d < 1 and 0 <= i < W and 0 <= j < H and px[i, j][3]: put(i, j, "ff7a1c", int(int((1 - d) * 8) / 4 * (45 if p["heart"] else 45 + 60 * p["open"])))
        if p["stream"]:
            x, y = self.lip
            for j in range(int(y), int(p.get("pool", H))):
                w = 3 + (j - y) * .02 + p["stream"] * .8; o = -min(9, (j - y) * .22)
                for i in range(int(-w), int(w) + 1): put(x + o + i, j, self.hot[2 if abs(i) > w - 1.5 else 3 if abs(i) > w - 3 else 5])
            if "pool" not in p:
              for k in range(26): r = rng.uniform(0, 1); put(x - 9 + rng.uniform(-30, 26) * r, H - 2 - rng.uniform(0, 20) * (1 - r), self.hot[rng.choice((3, 4, 5))])
              for k in range(7): blob(x - 9 + (k - 3) * 6, H - 2, 6 - abs(k - 3), self.hot[3]); blob(x - 9 + (k - 3) * 5, H - 1, 4 - abs(k - 3), self.hot[5])
        if p["splat"] > 0:  # Its own metal, back in its face: runs down the front of the belly
            k = p["splat"]; x, y = self.body((112, 112))
            for q, (dx, dy, r) in enumerate(((0, 0, 15), (17, -15, 11), (-7, 18, 10), (20, 14, 9), (36, -6, 7), (4, -24, 7), (30, 30, 6))):
                for c, m in ((2, 1), (3, .78), (4, .55), (5, .3)): blob(x + dx, y + dy, r * m * (.55 + .45 * k), self.hot[c])
                for j in range(int((26 + q * 5 % 17) * (1.25 - k))):
                    for i in (-2, -1, 0, 1, 2): put(x + dx + i, y + dy + r * .6 + j, self.hot[3 if abs(i) > 1 else 5 if i == 0 and j % 3 else 4])
            for q in range(16):
                a_ = rng.uniform(2.4, 5.2); d = rng.uniform(16, 46) * (1.5 - k)
                for i in range(3):
                    for j in range(3): put(x + cos(a_) * d + i, y + sin(a_) * d * .8 + j, self.hot[4 if i == j else 3])
        n = p["sparks"]
        for k in range(24 if n else 0):
            a = rng.uniform(2.2, 5.6); d = rng.uniform(6, 20) * n; x, y = self.body((C[0] - 10, C[1] - 20)); x += cos(a) * (40 + d); y += sin(a) * (34 + d) + n * n
            for u in range(2): put(x + u, y, "ffcf5c"); put(x + u, y + 1, "f06a14")
        return img

    def draw(self):
        p = self.p; self.lip = (0, 0)
        self.arm((148, 78), *p["far"], back=True)
        self.leg((146, 172), (146, 0), pi, True); self.leg((192, 172), (196, 0), 0, True)
        self.chimneys(); self.leg((206, 168), (228, 0), pi, False); self.belly(); self.leg((132, 172), (112, 0), 0, False); self.heart() if p["heart"] else self.door()
        self.arm((176, 84), *p["near"], back=False)
        return self.over(self.s.image(rim="a8481c"))


NEAR, FAR = ((112, 64), (68, 94), 0), ((94, 46), (40, 70), 0)
REST = dict(near=NEAR, far=FAR, tilt=0, dx=0, dy=0, heat=.6, open=0., swell=0., stride=6, walk=.6)


def walk(i, n, **more):
    """Four short legs under a great weight: it drops onto each step and swings behind it."""
    a = i * 2 * pi / n
    pose = dict(walk=a, dy=2.6 * sin(2 * a) + 1, dx=1.6 * sin(a), tilt=2.2 * sin(a - .5), heat=.5 + .4 * sin(a), near=((112 + 2 * sin(a), 64 + 2 * sin(a)), (68 + 6 * cos(a - .6), 94 + 4 * sin(a - .6)), 11 * sin(a - .9)), far=((94, 46 - 2 * sin(a)), (40 - 6 * cos(a - .6), 70 - 4 * sin(a - .6)), -11 * sin(a - .9)))
    pose.update(more); return pose


def keys(count, *stops, **more):
    """count frames through the key poses: stops are (frame, pose)."""
    out = []
    for i in range(count):
        for (f0, a), (f1, b) in zip(stops, stops[1:]):
            if f0 <= i <= f1: t = (i - f0) / max(1, f1 - f0); pose = {**REST, **mix({**REST, **a}, {**REST, **b}, t * t * (3 - 2 * t))}; break
        if i > stops[-1][0]: pose = {**REST, **stops[-1][1]}
        pose.update(more); out.append(pose)
    return out


def moves(**hurt):
    """The five rows it has in every state of repair."""
    up = dict(near=((110, 50), (62, 70), 6), tilt=4, dy=-2)
    pour = keys(6, (0, REST), (1, up), (3, dict(near=((106, 82), (66, 132), -68), tilt=-8, dy=4, stream=2, heat=1)), (4, dict(near=((108, 80), (68, 130), -62), tilt=-7, dy=3, stream=2, heat=1)), (5, dict(near=((110, 74), (68, 112), -30), tilt=-3)), **hurt)
    for i in (1, 2, 5): pour[i]["stream"] = 0
    brace = dict(near=((120, 40), (84, 22), 14), far=((98, 34), (54, 34), 10))
    vent = keys(6, (0, dict(tilt=-2)), (2, dict(**brace, tilt=9, dx=8, dy=-3, open=.05, heat=.8, swell=4)), (3, dict(**brace, tilt=-7, dx=-7, dy=4, open=.3, heat=1, swell=0)), (4, dict(**brace, tilt=-5, dx=-4, dy=3, open=.28, heat=1)), (5, dict(tilt=-1, open=.05)), **hurt)
    tilted = dict(near=((114, 62), (80, 98), -64), far=((84, 92), (66, 142), 0), tilt=-3, dy=2, heat=.9, farhold="mold")
    cast = keys(6, (0, dict(near=((112, 52), (72, 64), 4), far=((82, 72), (50, 108), 8), farhold="mold", tilt=2)), (1, dict(tilted, near=((114, 58), (80, 88), -40))), (4, dict(tilted, fill=1.)), (5, dict(near=((114, 54), (74, 70), -10), far=((100, 60), (76, 90), 14), tilt=8, dx=5, fill=1., farhold="mold")), **hurt)
    for i in (2, 3, 4): cast[i].update(stream=1.2, pool=156 + cast[i]["dy"]); cast[i]["fill"] = (i - 1) / 3
    lay = keys(2, (0, dict(near=((114, 60), (76, 80), 0), far=((84, 98), (32, 150), -10), tilt=-9, dx=-8, dy=6)), (1, dict(near=((112, 64), (70, 92), 4), far=((90, 74), (38, 112), -5), tilt=-4, dx=-3, dy=2)), **hurt)
    fling = keys(2, (0, dict(near=((114, 64), (76, 92), 6), far=((90, 42), (44, 32), 20), tilt=7, dx=4, dy=-3)), (1, dict(far=((92, 40), (38, 38), 8), tilt=3, dy=-1)), **hurt)
    for pose in lay + fling: pose["farhold"] = "hand"
    thrown = dict(near=((130, 48), (96, 40), 36), far=((104, 38), (60, 36), 30), tilt=12, dx=14, dy=-4, splat=1., heat=1, open=.1)
    splash = keys(4, (0, thrown), (1, dict(thrown, tilt=14, dx=17, dy=3)), (3, dict(tilt=-3, dx=2, dy=3, splat=.35, heat=.9)), **hurt)
    cool = keys(4, (0, dict(near=((122, 44), (92, 30), 0), tilt=3, open=0., heat=1)), (2, dict(near=((104, 74), (40, 112), 0), tilt=-4, dy=5, open=0., heat=1, splay=.06)), (3, dict(near=((104, 76), (40, 116), 0), tilt=-4, dy=7, open=0., heat=.8, splay=.08)), **hurt)
    for pose in cool: pose["nearhold"] = "hand"
    return [[walk(i, 8, **hurt) for i in range(8)], pour + fling, vent, cast + lay, splash + cool]


def poses():
    rows = []
    for hurt in ({}, dict(wound=1), dict(wound=2)): rows += moves(**hurt)  # One set for every tank it has lost
    full = dict(near=((120, 46), (80, 40), 10), far=((98, 36), (56, 42), 6))
    low = dict(stride=0, splay=.2)  # Down on its knees, so that the door is in front of the gun
    intake = keys(4, (0, dict(low, dy=16)), (3, dict(low, **full, tilt=5, dx=6, dy=20, swell=8, heat=1)), wound=2)
    held = dict(low, **full, tilt=5, dx=6, dy=20, swell=8, heat=1, wound=2)
    gate = [{**REST, **held, "open": .12}, {**REST, **held, "open": .32}, {**REST, **held, "open": 1.}, {**REST, **held, "open": 1., "swell": 10, "dy": 19}, {**REST, **held, "open": .3, "jam": 1, "swell": 9}]
    backfire = keys(4, (0, dict(**full, tilt=-10, dx=-10, dy=4, swell=10, heat=1, open=.6)), (1, dict(near=((132, 48), (102, 38), 38), far=((106, 38), (64, 34), 30), tilt=14, dx=16, dy=-4, swell=2, heat=1, open=1., sparks=2)), (3, dict(tilt=3, dx=3, dy=3, open=.3)), wound=2)
    return rows + [intake + backfire, gate]


def second():
    """Its second stage: six rows for every number of jaws lost, then the change itself and the end."""
    rows = []; up = dict(near=((122, 52), (74, 66), 12), far=((98, 38), (38, 50), -10))
    raised = dict(up, dy=22, stride=0, splay=.22, open=1.)
    burst = dict(raised, near=((134, 44), (108, 28), 44), far=((106, 34), (68, 24), 36))
    for lost in range(6):
        torn = dict(wound=2, heart=1, lost=lost); part = moves(**torn)
        for i, pose in enumerate(part[0]): pose["open"] = .07 + .06 * sin(i * pi / 2)  # The jaws breathe
        # Too hot: it goes down, and the jaws strain against the fire until they give.
        strain = [{**REST, **torn, **up, "stride": 0, "splay": .08 + .035 * i, "dy": 8 + 4 * i, "tilt": (3, -2, 2, -1)[i], "dx": (0, 3, -2, 2)[i], "swell": 3 + 2 * i, "heat": 1, "open": (.02, .16, .1, .3)[i]} for i in range(4)]
        open_ = [dict(raised, heat=.6 + .4 * sin(i * pi / 2), open=.94 + .06 * sin(i * pi / 2), dy=22 + 1.5 * sin(i * pi / 2), near=((122, 52 + 2 * sin(i * pi / 2)), (74, 66 + 3 * sin(i * pi / 2)), 12)) for i in range(4)]
        kneel = [dict(raised, dy=20, tilt=3, open=.55, heat=1), dict(raised, dy=26, tilt=-2, open=.9, heat=1)]
        hurt = [dict(raised, dx=12, tilt=9, dy=19, sparks=1, heat=1), dict(raised, dx=6, tilt=4, dy=24, sparks=2, heat=1)]
        rows += part[:4] + [part[4][:4] + strain, [{**REST, **torn, **pose} for pose in open_ + kneel + hurt]]
    change = keys(8, (0, dict(up, tilt=10, dx=12, dy=2, open=.1, swell=3)), (1, dict(raised, tilt=-4, dy=10, open=.7, swell=10, heat=1)), (2, dict(burst, tilt=12, dx=14, dy=8, grow=0., heat=.3)), (3, dict(burst, tilt=8, dx=9, dy=12, grow=.45, heat=.8)),
        (4, dict(burst, tilt=3, dx=3, dy=16, grow=1., heat=1)), (5, dict(burst, tilt=1, dx=0, dy=18, grow=1., heat=1, swell=6)), (6, dict(up, tilt=-8, dx=-6, dy=9, splay=.1, open=0., heat=.6)), (7, dict(up, tilt=-3, dx=-2, dy=4, splay=.04, open=.12, heat=.5)), wound=2, cracks=2, stride=0)
    for i, pose in enumerate(change): pose.update(heart=int(i > 1), sparks=(1, 2, 3, 2, 0, 0, 2, 0)[i])
    dying = dict(raised, near=((106, 88), (72, 120), 38), far=((92, 72), (50, 104), -30)); gone = dict(wound=2, heart=1, lost=6, stride=0)
    down = keys(8, (0, dict(raised, tilt=10, dx=12, dy=14)), (1, dict(burst, tilt=13, dx=15, dy=12)), (2, dict(burst, tilt=9, dx=11, dy=10, swell=9)), (4, dict(dying, tilt=-2, dx=0, dy=22, splay=.28, topple=.12, swell=4)), (6, dict(dying, tilt=-12, dx=-6, dy=32, splay=.4, topple=.9)), (7, dict(dying, tilt=-13, dx=-6, dy=33, splay=.42, topple=1., heat=.7)), **gone)
    for i, pose in enumerate(down): pose["sparks"] = (1, 2, 3, 0, 0, 1, 3, 0)[i]
    limp = dict(dying, near=((106, 92), (76, 118), 60), far=((92, 80), (52, 114), -40), tilt=-14, dx=-6, dy=33, splay=.42, topple=1.)
    out = [{**REST, **limp, **gone, **more} for more in (dict(heat=.35), dict(heat=0.), dict(live=0), dict(live=0, dy=35, tilt=-16))]
    return rows + [change, down, out]


def parts():
    """What flies off: one jaw, and the whole furnace door, each in a cell of its own."""
    out = []
    for kind in range(2):
        c = Crucible(wound=2, open=.35); s = c.s; s.xf = lambda p: (p[0] - DOOR[0] + 48, p[1] - DOOR[1] + 48)
        if kind:
            c.body = s.xf; c.door()
        else:
            x, y = DOOR
            s.shape(c.iron, [(x - 14, y - 20), (x + 14, y - 20), (x + 11, y), (x + 2, y + 20), (x - 2, y + 20), (x - 11, y)], 7, False, .04); s.light([(x, y - 14), (x, y + 17)], "dcc4a4")
            s.light([(x + 10, y), (x + 1, y + 20)], c.hot[3]); s.shape(c.brass, [(x - 11, y - 26), (x + 11, y - 26), (x + 13, y - 18), (x - 13, y - 18)], 3, False)
        out.append(s.image(rim="a8481c").crop((0, 0, 96, 96)))
    sheet = Image.new("RGBA", (192, 96)); sheet.paste(out[0], (0, 0)); sheet.paste(out[1], (96, 0)); return sheet


def paint(pose): return Crucible(**pose).draw()


def main():
    rows = poses(); pose_sheet("crucible", rows, (W, H), paint, "#2a1512"); pose_sheet("crucible_two", second(), (W, H), paint, "#2a1512")
    parts().save(pathlib.Path(__file__).resolve().parents[4] / "NECESSARY/c1/assets/bosses/crucible_parts.png")
    # How each cell has moved, turned and lies: x, y and degrees, for the game to hang things on it.
    named = (("stoke", 0, 0, 8), ("pour", 1, 0, 6), ("fling", 1, 6, 2), ("vent", 2, 0, 6), ("cast", 3, 0, 6), ("lay", 3, 6, 2), ("splash", 4, 0, 4), ("cool", 4, 4, 4), ("intake", 15, 0, 4), ("backfire", 15, 4, 4), ("gate", 16, 0, 5))
    print("const LEANS := {" + ", ".join('"%s": [%s]' % (name, ", ".join("Vector3(%g, %g, %g)" % tuple(round(pose.get(k, 0), 1) for k in ("dx", "dy", "tilt")) for pose in rows[row][first:first + count])) for name, row, first, count in named) + "}")


if __name__ == "__main__": main()
