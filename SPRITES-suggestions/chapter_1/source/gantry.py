"""GANTRY, the builder: Governor of Structure. A tower crane that learned to walk.

Four girder legs, a slewing cab, a long boom and a hook. The crew's safety
yellow is still on it; HEXA only added the light. It faces left.
Rebuild: py SPRITES-suggestions/chapter_1/source/gantry.py
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[2] / "global/source"))
from math import cos, hypot, pi, radians, sin
import random
import forge
from forge import Sprite, rgb
from artkit import boss_sheet

W, H = 320, 288
forge.W, forge.H, forge.OX, forge.OY = W, H, 0, 0
CENTRE = (208, 160)
PIVOT = (212, 84)
REACH = 182


def turn(p, about, deg):
    a = radians(deg); x, y = p[0] - about[0], p[1] - about[1]
    return about[0] + x * cos(a) - y * sin(a), about[1] + x * sin(a) + y * cos(a)


def hexagon(x, y, r, tilt=0., squash=1.):
    return [turn((x + r * squash * cos(k * pi / 3), y + r * sin(k * pi / 3)), (x, y), tilt) for k in range(6)]


def lerp(p, q, t): return p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t


class Gantry:
    # feet: (forward, lift) for near front, near back, far front, far back.
    def __init__(self, **pose):
        self.p = dict(dy=0, tilt=0, boom=25., hook=62, swing=0, feet=((0, 0),) * 4, live=1, scan=0., sparks=0, loose=0., slack=0, cable=1)
        self.p.update(pose); s = self.s = Sprite(); s.pose = {}
        self.steel = s.material("0c1526", "1a2c47", "2f4d72", "4d779e", "82adc8", "cde4ec")
        self.slate = s.material("0b111d", "182334", "2a3a50", "455c74", "7089a0", "aec4d0")
        self.yellow = s.material("3a240f", "7a5012", "bd8317", "ecb524", "ffdb60", "fff5bd")
        self.dark = s.material("070b14", "0f1725", "1a2536", "293749")
        self.back = s.material("0a1120", "142135", "20334d", "2f4865")
        self.gold = s.material("2a1c12", "4e3614", "7a5617", "a3781f")
        self.ink = s.material("0c0d14", "15171f", "20232c")
        self.hot, self.glow, self.core = ("ff3566", "ff7f9a", "ffe6e2") if self.p["live"] else ("4a2036", "5a2c40", "6a3c4a")

    def body(self, q):
        x, y = turn(q, CENTRE, self.p["tilt"]); return x, y + self.p["dy"]

    def plain(self, q): return q

    def truss(self, a, b, wa, wb, n, main, brace, thick=3.):
        """Lattice girder from a to b, in finished coordinates."""
        s = self.s; s.xf = self.plain; dx, dy = b[0] - a[0], b[1] - a[1]; d = hypot(dx, dy); nx, ny = -dy / d, dx / d
        at = lambda t, v: (a[0] + dx * t + nx * v * (wa + (wb - wa) * t), a[1] + dy * t + ny * v * (wa + (wb - wa) * t))
        for k in range(n):
            t0, t1 = k / n, (k + 1) / n; v = 1 if k % 2 else -1
            s.limb(brace, [at(t0, v) + (1.5,), at(t1, -v) + (1.5,)], shadow=0); s.limb(brace, [at(t1, 1) + (1.3,), at(t1, -1) + (1.3,)], shadow=0)
        for v in (1, -1): s.limb(main, [at(0, v) + (thick,), at(1, v) + (thick * .8,)])

    def leg(self, hip, foot, bend, back):
        s = self.s; top = self.body(hip); s.xf = self.plain; metal, trim = (self.back, self.gold) if back else (self.steel, self.yellow)
        mid = lerp(top, foot, .48); knee = (mid[0] + bend, mid[1] - 6); k = .8 if back else 1.; ankle = (foot[0], foot[1] - 14)
        s.limb(self.dark, [(top[0] - bend * .3, top[1] + 4, 3), (knee[0] - bend * .65, knee[1] - 2, 2.4)], shadow=0)  # Ram behind the thigh
        s.limb(metal, [top + (13 * k,), lerp(top, knee, .5) + (10.5 * k,), knee + (9 * k,)])
        # Shin: a yellow box girder with black bands.
        dx, dy = ankle[0] - knee[0], ankle[1] - knee[1]; d = hypot(dx, dy); nx, ny = -dy / d, dx / d
        at = lambda t, v: (knee[0] + dx * t + nx * v * (9 - 1.5 * t) * k, knee[1] + dy * t + ny * v * (9 - 1.5 * t) * k)
        s.shape(trim, [at(0, -1), at(1, -1), at(1, 1), at(0, 1)], 3.5, False)
        for t in (.34, .62): s.shape(self.ink, [at(t, -1), at(t + .13, -1), at(t + .25, 1), at(t + .12, 1)], 2, False, shadow=0)
        s.shape(metal, hexagon(*knee, 13 * k, 10), 4, False); s.shape(trim, hexagon(*knee, 7 * k, 10), 2.5, False)
        # Foot: a wide outrigger plate.
        x, y = foot; w = 23 * k
        s.shape(metal, [(x - 9, y - 21), (x + 9, y - 21), (x + 14, y - 8), (x - 14, y - 8)], 3.5, False)
        s.shape(self.slate if not back else self.back, [(x - w + 4, y - 10), (x + w - 4, y - 10), (x + w, y - 1), (x + w, y + 1), (x - w, y + 1), (x - w, y - 1)], 3, False)
        if not back:
            for q in (-13, 13): s.light([(x + q, y - 5), (x + q + 1, y - 5)], "cde4ec")
            s.light([(top[0] - 1, top[1]), (top[0] + 1, top[1])], "cde4ec")

    def draw(self):
        s, p = self.s, self.p; f = p["feet"]; ground = 285
        self.leg((158, 168), (128 + f[2][0], ground - 7 - f[2][1]), -11, True); self.leg((262, 168), (274 + f[3][0], ground - 7 - f[3][1]), 9, True)
        self.mast(); self.counterweight(); self.chassis(); self.cab(); self.arm()
        self.leg((146, 172), (102 + f[0][0], ground - f[0][1]), -15, False); self.leg((270, 172), (290 + f[1][0], ground - f[1][1]), 11, False)
        return self.sparks(s.image(rim="4a6fa0"))

    def mast(self):
        s = self.s; top = self.body((236, 22)); self.top = top
        self.truss(self.body((250, 104)), top, 9, 4, 5, self.gold, self.back, 2.6); self.truss(self.body((216, 100)), top, 6, 3, 4, self.yellow, self.gold, 2.6)
        s.xf = self.plain; s.shape(self.slate, hexagon(top[0], top[1], 7, 30), 3, False); s.light([(top[0], top[1] - 9), (top[0], top[1] - 14)], "82adc8"); s.light([(top[0], top[1] - 15), (top[0] + 1, top[1] - 15)], self.glow)

    def counterweight(self):
        s = self.s; s.xf = self.body; k = self.p["loose"]
        for i in range(3):
            x, y = 262 + i * 15, 88 + k * i * 5
            s.shape(self.slate, [(x, y), (x + 13, y - 2), (x + 13, y + 45), (x, y + 43)], 3.5, False); s.seam([(x + 3, y + 10), (x + 10, y + 10)], -2); s.seam([(x + 3, y + 32), (x + 10, y + 32)], -2)
        s.shape(self.yellow, [(250, 124), (310, 124), (306, 135), (250, 137)], 3, False)

    def chassis(self):
        s = self.s; s.xf = self.body; k = self.p["loose"]
        s.shape(self.dark, [(166, 134), (246, 134), (250, 150), (162, 150)], 4, False)  # Slewing ring
        for x in range(170, 246, 7): s.light([(x, 141), (x, 145)], "2f4d72")
        s.shape(self.steel, [(126, 150), (292, 148), (300, 158), (294, 182), (276, 192), (144, 192), (122, 182), (118, 160)], 8, False)
        s.shape(self.yellow, [(134, 154), (286, 153), (288, 164), (132, 165)], 3, False)
        for x in range(138, 280, 18): s.shape(self.ink, [(x, 154), (x + 9, 154), (x + 3, 165), (x - 6, 165)], 2, False, shadow=0)
        s.shape(self.dark, [(172, 172), (244, 172), (238, 187), (178, 187)], 3, False)
        for x in range(180, 238, 8): s.light([(x, 175), (x - 2, 184)], self.hot if self.p["live"] and x % 16 else "3a2440")
        for x in (164, 252): s.seam([(x, 166), (x, 190)], -2); s.seam([(x + 1, 166), (x + 1, 190)], 1)
        # The bolts that Tether's crew put in. Four of them hold everything.
        for i, x in enumerate((130, 158, 258, 286)):
            if i >= 4 - self.p["loose"] * 2: s.shape(self.ink, hexagon(x, 176, 4), 1, False); continue
            s.shape(self.yellow, hexagon(x, 176, 5), 2, False); s.light([(x, 176), (x + 1, 175)], "fff5bd")

    def cab(self):
        s = self.s; s.xf = self.body
        s.shape(self.steel, [(178, 78), (244, 76), (254, 86), (254, 136), (168, 137), (162, 118)], 7, False)
        s.shape(self.yellow, [(184, 70), (246, 68), (256, 80), (252, 86), (174, 88)], 4, False)
        s.shape(self.slate, [(222, 94), (246, 93), (246, 127), (222, 128)], 3, False)
        for y in range(99, 125, 5): s.seam([(225, y), (243, y)], -2)
        s.seam([(214, 88), (214, 135)], -2); s.seam([(215, 88), (215, 135)], 1)
        # A six-sided lamp where a driver should sit.
        for r, m in ((25, self.dark), (22, self.slate), (17, self.ink)): s.shape(m, hexagon(178, 115, r, 30, .92), 3.5, False, shadow=1)
        for r, c in ((17, self.hot), (16, self.hot), (11, "8f2347" if self.p["live"] else "3a2036")): h = hexagon(178, 115, r, 30, .92); s.light(h + h[:1], c)
        if self.p["live"]:
            x, y = 178 + self.p["scan"] * 4, 115
            for r, c in ((6, self.hot), (5, self.hot), (4, self.glow), (3, self.glow), (2, self.core), (1, self.core), (0, self.core)):
                h = hexagon(x, y, r, 30, .92); s.light(h + h[:1], c)

    def arm(self):
        """Boom, tie cables, hook."""
        s, p = self.s, self.p; root = self.body(PIVOT); a = radians(p["boom"] + -p["tilt"]); tip = (root[0] - REACH * cos(a), root[1] - REACH * sin(a)); self.tip = tip
        s.xf = self.plain
        for t, drop in ((.98, 0), (.6, 3)):
            q = lerp(root, tip, t); m = lerp(self.top, q, .5)
            if p["cable"]: s.light([self.top, (m[0], m[1] + p["slack"] + drop), q], "82adc8")
        self.truss(root, tip, 10, 5, 9, self.yellow, self.gold, 3.2)
        s.shape(self.slate, hexagon(*root, 15, 10), 5, False); s.shape(self.yellow, hexagon(*root, 8, 10), 3, False)
        s.shape(self.slate, hexagon(*tip, 10, 30), 3.5, False); s.light([tip, (tip[0] + 1, tip[1])], self.glow)
        if p["hook"] <= 0: return
        x, y = tip[0] + p["swing"], tip[1] + p["hook"]
        for d in (-3, 3): s.light([(tip[0] + d, tip[1] + 8), (x + d, y - 8)], "aec4d0")
        s.shape(self.yellow, [(x - 12, y - 8), (x + 12, y - 8), (x + 14, y + 8), (x + 8, y + 14), (x - 8, y + 14), (x - 14, y + 8)], 4, False)
        s.shape(self.ink, [(x - 12, y + 2), (x + 13, y + 2), (x + 13, y + 6), (x - 13, y + 6)], 1, False, shadow=0)
        s.limb(self.slate, [(x, y + 14, 4), (x + 1, y + 20, 4), (x + 9, y + 26, 4.6), (x + 5, y + 36, 5), (x - 6, y + 36, 4.4), (x - 11, y + 28, 1.6)])

    def sparks(self, img):
        n = self.p["sparks"]
        if not n: return img
        rng = random.Random(4)
        for ox, oy in (self.body((158, 172)), self.body((258, 172)), self.tip):
            for i in range(20):
                a = rng.uniform(0, 2 * pi); d = rng.uniform(4, 13) * n
                for k in range(3):
                    x, y = round(ox + cos(a) * (d - k * 2)), round(oy + sin(a) * (d - k * 2) + n * n)
                    for u in range(2):
                        for v in range(2):
                            if 0 <= x + u < W and 0 <= y + v < H: img.putpixel((x + u, y + v), rgb(("fff5bd", "ffb93a", "ff6a5a")[k]) + (255,))
        return img


def step(a):
    """One leg through a stride: planted for half of it, lifted for the rest."""
    return 9 * cos(a), max(0, 13 * sin(a))


def walk():
    for i in range(6):
        a = i * pi / 3; yield Gantry(dy=2 * sin(2 * a), tilt=.8 * sin(a), boom=25 + 1.5 * sin(a), hook=62 + 2 * cos(a), swing=5 * sin(a), scan=sin(a), feet=(step(a), step(a + pi), step(a + pi), step(a)))


def slam():
    yield Gantry(dy=-3, tilt=3, boom=28, hook=26, scan=-.5, feet=((-8, 40), (3, 0), (0, 0), (0, 0)))
    yield Gantry(dy=1, tilt=-1, boom=26, hook=120, scan=-1, feet=((-12, 16), (0, 0), (0, 0), (0, 0)))
    yield Gantry(dy=8, tilt=-4, boom=22, hook=196, scan=-1, slack=5, feet=((-12, 0), (0, 0), (0, 0), (0, 0)))
    yield Gantry(dy=4, tilt=-1, boom=24, hook=120, scan=0, feet=((-5, 0), (0, 0), (0, 0), (0, 0)))


def sweep():
    yield Gantry(dy=-3, tilt=2, boom=27, hook=20, scan=.6, feet=((0, 0), (4, 0), (0, 0), (3, 0)))
    yield Gantry(dy=2, tilt=-2, boom=-8, hook=0, scan=-.6, feet=((-4, 0), (0, 0), (0, 0), (0, 0)))
    yield Gantry(dy=7, tilt=-4, boom=-48, hook=0, scan=-1, slack=0, feet=((-9, 0), (0, 0), (-5, 0), (0, 0)))
    yield Gantry(dy=3, tilt=-1, boom=-6, hook=0, scan=0, feet=((-4, 0), (0, 0), (0, 0), (0, 0)))


def stagger():
    for i, (dy, tilt, boom, loose, swing) in enumerate(((2, 5, 27, .25, 22), (7, -6, 14, .5, -20), (11, 6, 4, .5, 16), (6, 2, 16, .25, -8))):
        yield Gantry(dy=dy, tilt=tilt, boom=boom, hook=54, swing=swing, slack=8 + i * 3, scan=(-1, 1, -1, .5)[i], loose=loose, sparks=(1, 2, 3, 4)[i], feet=((-10, 8 * (i == 0)), (6, 0), (-4, 0), (4, 6 * (i == 1))))


def fall():
    yield Gantry(live=0, dy=16, tilt=-8, boom=-12, hook=44, swing=8, cable=0, loose=1.4, sparks=2, feet=((-18, 0), (8, 0), (-10, 0), (6, 0)))
    yield Gantry(live=0, dy=30, tilt=-15, boom=-30, hook=0, cable=0, loose=2, sparks=4, feet=((-24, 0), (12, 4), (-18, 0), (10, 8)))


if __name__ == "__main__":
    boss_sheet("gantry", [[g.draw() for g in move()] for move in (walk, slam, sweep, stagger, fall)], (W, H), "#14243c")
