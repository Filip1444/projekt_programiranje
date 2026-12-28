"""GANTRY, the builder: Governor of Structure. A tower crane that learned to walk.

Four girder legs, a slewing cab, a long boom and a hook. The crew's safety
yellow is still on it; HEXA only added the light. It faces left.
Each move is a few key poses with the frames between them worked out by mix().
The first six rows come three times: whole, the cab hit once by its own load, and
hit twice. The bolts in the boom are the game's to draw: see BOOMS, printed at the end.
Rebuild: py DEBUG/art/c1/source/gantry.py
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[3] / "art/global/source"))
from math import cos, hypot, pi, radians, sin
import random
import forge
from forge import Sprite, rgb
from artkit import pose_sheet

W, H = 352, 320
OX, OY = 14, 32  # The design is 320x288. The rest is room for the boom to whip about in.
forge.W, forge.H, forge.OX, forge.OY = W, H, OX, OY
forge.FLAT = False  # Full round shading, like all of the Governors.
forge.BULGE = .4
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
        self.p = dict(dy=0, tilt=0, boom=25., hook=62, swing=0, feet=((0, 0),) * 4, live=1, scan=0., sparks=0, loose=0., slack=0, cable=1, hurt=0, bent=0, dx=0, splay=0., mast=0., crack=0)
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
        x, y = turn(q, CENTRE, self.p["tilt"]); return x + self.p["dx"], y + self.p["dy"]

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
        s = self.s; top = self.body(hip); bend *= 1 + self.p["splay"]; s.xf = self.plain; metal, trim = (self.back, self.gold) if back else (self.steel, self.yellow)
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
        s = self.s; top = self.body(turn((236, 22), (232, 104), self.p["mast"])); self.top = top
        self.truss(self.body((250, 104)), top, 9, 4, 5, self.gold, self.back, 2.6); self.truss(self.body((216, 100)), top, 6, 3, 4, self.yellow, self.gold, 2.6)
        s.xf = self.plain; s.shape(self.slate, hexagon(top[0], top[1], 7, 30), 3, False); s.light([(top[0], top[1] - 9), (top[0], top[1] - 14)], "82adc8"); s.light([(top[0], top[1] - 15), (top[0] + 1, top[1] - 15)], self.glow)

    def counterweight(self):
        s = self.s; s.xf = self.body; k = self.p["loose"]
        for i in range(3):
            if i > 2 - self.p["hurt"]: continue  # Lying somewhere on the deck
            x, y = 262 + i * 15, 88 + k * i * 5 + (4 * i if self.p["hurt"] else 0)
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
            if i >= 4 - self.p["loose"] * 2 or i < self.p["hurt"]: s.shape(self.ink, hexagon(x, 176, 4), 1, False); continue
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

        if self.p["hurt"]:  # A panel off its hinges, and the wiring behind it
            s.shape(self.ink, [(216, 90), (250, 89), (250, 132), (216, 132)], 1, False, shadow=0)
            for a, b, c in (((220, 96), (246, 104), "ffb93a"), ((220, 112), (238, 100), self.hot), ((224, 126), (247, 118), "82adc8"), ((232, 92), (228, 130), "ffb93a")): s.light([a, ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2 + 5), b], c)
            s.shape(self.steel, [(248, 90), (258, 96), (266, 138), (255, 134)], 3, False); s.seam([(254, 102), (260, 128)], -2)
            for a, b in (((166, 100), (176, 110)), ((176, 110), (172, 120)), ((176, 110), (188, 106))): s.light([a, b], "ffe6e2" if self.p["live"] else "6a3c4a")
        if self.p["hurt"] > 1:  # The roof stove in down to the frame, and the wall under it with it
            s.shape(self.ink, [(186, 64), (250, 62), (258, 82), (240, 84), (232, 98), (222, 86), (212, 102), (203, 87), (190, 90)], 1, False, shadow=0)
            s.limb(self.yellow, [(182, 72, 3), (200, 84, 3), (222, 80, 3), (238, 90, 3)]); s.limb(self.gold, [(236, 92, 2.4), (252, 74, 2.4)])
            s.limb(self.steel, [(210, 98, 2), (208, 78, 2)]); s.limb(self.steel, [(228, 96, 2), (232, 74, 2)])
            for a, b in (((190, 122), (178, 115)), ((178, 115), (182, 130)), ((178, 115), (164, 124)), ((164, 124), (166, 130))): s.light([a, b], "ffe6e2" if self.p["live"] else "6a3c4a")
            s.shape(self.ink, [(170, 128), (184, 126), (190, 137), (168, 137)], 1, False, shadow=0)
        if self.p["crack"]:  # The lamp is out: only splinters in the frame
            for a, b in (((166, 104), (190, 128)), ((190, 102), (168, 126)), ((178, 97), (178, 133))): s.light([a, b], "0b1220")

    def arm(self):
        """Boom, tie cables, hook."""
        s, p = self.s, self.p; root = self.body(PIVOT); a = radians(p["boom"] + -p["tilt"]); tip = (root[0] - REACH * cos(a), root[1] - REACH * sin(a)); self.tip = tip
        s.xf = self.plain
        for t, drop in ((.98, 0), (.6, 3)):
            q = lerp(root, tip, t); m = lerp(self.top, q, .5)
            if p["bent"] and drop: s.light([q, (q[0] + 6, q[1] + 16), (q[0] + 3, q[1] + 30)], "82adc8"); continue  # Snapped
            if p["cable"]: s.light([self.top, (m[0], m[1] + p["slack"] + drop), q], "82adc8")
        self.truss(root, tip, 10, 5, 9, self.yellow, self.gold, 3.2)
        if p["bent"]:  # Bent where the bolts used to be
            q, r = lerp(root, tip, .52), lerp(root, tip, .66); s.limb(self.ink, [q + (4,), r + (4,)], shadow=0); s.limb(self.gold, [(q[0], q[1] - 6, 2.6), ((q[0] + r[0]) / 2, (q[1] + r[1]) / 2 + 3, 2.6), (r[0], r[1] - 4, 2.6)])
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
                    x, y = round(ox + cos(a) * (d - k * 2)) + OX, round(oy + sin(a) * (d - k * 2) + n * n) + OY
                    for u in range(2):
                        for v in range(2):
                            if 0 <= x + u < W and 0 <= y + v < H: img.putpixel((x + u, y + v), rgb(("fff5bd", "ffb93a", "ff6a5a")[k]) + (255,))
        return img


def mix(a, b, t):
    if isinstance(a, dict): return {k: mix(a.get(k, b.get(k)), b.get(k, a.get(k)), t) for k in {**a, **b}}
    if isinstance(a, tuple): return tuple(mix(p, q, t) for p, q in zip(a, b))
    return a + (b - a) * t


def step(a):
    """One leg through a stride: planted for half of it, lifted for the rest."""
    return 9 * cos(a), max(0, 13 * sin(a))


STAND = ((0, 0), (0, 0), (0, 0), (0, 0))
REST = dict(dy=0, dx=0, tilt=0, boom=25., hook=62, swing=0, scan=0., slack=0, loose=0., feet=STAND)


def keys(count, *stops, **more):
    """count frames through the key poses: stops are (frame, pose)."""
    out = []
    for i in range(count):
        pose = {**REST, **stops[-1][1]}
        for (f0, a), (f1, b) in zip(stops, stops[1:]):
            if f0 <= i <= f1: t = (i - f0) / max(1, f1 - f0); pose = mix({**REST, **a}, {**REST, **b}, t * t * (3 - 2 * t)); break
        pose.update(more); out.append(pose)
    return out


def moves(hurt):
    """The six rows it has whole, and again with its cab stove in once and twice."""
    hurt = dict(hurt=hurt)
    walk = []
    for i in range(8):  # A stride: the weight goes over the planted legs, the boom and the hook come after it.
        a = i * pi / 4; b = a - .7
        walk.append(dict(REST, dy=3 * sin(2 * a), dx=2.5 * cos(a), tilt=1.7 * sin(a), boom=25 + 2.5 * sin(b), hook=62 + 3 * cos(2 * b), swing=10 * sin(b - .5), scan=sin(a), slack=2 + 2 * sin(2 * b), feet=(step(a), step(a + pi), step(a + pi), step(a)), **hurt))
    high = dict(dy=-6, dx=6, tilt=6, boom=33, hook=24, swing=-6, scan=-.8, feet=((-16, 62), (6, 0), (0, 0), (4, 0)))
    slam = keys(8, (0, dict(dy=2, tilt=-1)), (2, high), (3, dict(high, dy=-8, tilt=7, feet=((-18, 66), (6, 0), (0, 0), (4, 0)))), (4, dict(dy=2, dx=-5, tilt=-2, boom=24, hook=70, scan=-1, feet=((-20, 20), (2, 0), (0, 0), (0, 0)))), (5, dict(dy=12, dx=-10, tilt=-6, boom=14, hook=92, slack=9, scan=-1, feet=((-20, 0), (0, 0), (-4, 0), (0, 0)))), (6, dict(dy=8, dx=-7, tilt=-3, boom=22, hook=70, slack=5, feet=((-14, 0), (0, 0), (-3, 0), (0, 0)))), (7, dict(dy=2, tilt=0)), **hurt)
    back = dict(dy=-5, dx=9, tilt=6, boom=35, hook=16, scan=.8, feet=((4, 0), (8, 0), (0, 0), (6, 0)))
    down = dict(dy=8, dx=-9, tilt=-5, boom=-47, hook=0, scan=-1, feet=((-12, 0), (0, 0), (-7, 0), (0, 0)))
    sweep = keys(8, (0, dict(dy=1, hook=40)), (2, back), (3, dict(back, dx=11, boom=36)), (4, dict(dy=2, dx=-2, tilt=-1, boom=-4, hook=0, scan=-.6, feet=((-6, 0), (0, 0), (-3, 0), (0, 0)))), (5, down), (6, dict(down, dy=6, dx=-6, tilt=-3)), (7, dict(dy=2, dx=-1, boom=6, hook=0)), **hurt)
    for pose in sweep[4:]: pose["hook"] = 0
    # Hauling: legs wide, weight thrown back. The last four lean with what swings on the cable.
    wide = ((-20, 0), (16, 0), (-14, 0), (14, 0))
    haul = keys(4, (0, dict(boom=27, hook=0)), (2, dict(boom=27, tilt=5, dx=7, dy=6, scan=.5, feet=wide)), (3, dict(boom=27, tilt=2, dx=2, dy=7, scan=0, feet=wide)), **hurt)
    haul += [dict(REST, boom=27, tilt=t, dx=t * 1.3, dy=8 - abs(t) * .5, scan=-t / 5, slack=3 - t * .5, feet=wide, **hurt) for t in (4.5, 1.5, -1.5, -4.5)]
    for pose in haul: pose["hook"] = 0
    # Its own load in its own cab.
    struck = keys(6, (0, dict(boom=34, tilt=10, dx=15, dy=-2, scan=1, slack=12, loose=.4, feet=((-14, 34), (10, 0), (-8, 24), (12, 0)))), (1, dict(boom=20, tilt=13, dx=18, dy=4, scan=1, slack=16, loose=.6, feet=((-8, 46), (14, 0), (0, 34), (14, 0)))), (3, dict(boom=16, tilt=-7, dx=4, dy=14, scan=-1, slack=10, loose=.5, feet=((-18, 0), (12, 0), (-12, 0), (10, 0)))), (5, dict(boom=25, tilt=-2, dx=0, dy=5, loose=.1, feet=((-8, 0), (6, 0), (-6, 0), (6, 0)))), **hurt)
    for i, pose in enumerate(struck): pose.update(hook=0, sparks=(2, 3, 1, 2, 3, 0)[i])
    strain = [dict(REST, boom=25 - k, tilt=-4 - k, dx=-4 - 3 * k, dy=8 + 2 * k, hook=0, scan=-1, slack=6, sparks=1 + k, feet=((-16 - 5 * k, 0), (10 - 4 * k, 0), (-12, 0), (8, 0)), **hurt) for k in range(2)]
    # A bolt gone: the boom whips up, everything that hung on it lets go, and it catches itself.
    stagger = keys(8, (0, dict(tilt=6, boom=37, dx=10, dy=-4, loose=.2, swing=20, slack=14)), (1, dict(tilt=11, boom=46, dx=14, dy=2, loose=.5, swing=34, slack=18, feet=((-10, 26), (8, 0), (-6, 14), (8, 0)))), (3, dict(tilt=-8, boom=2, dx=-6, dy=14, loose=.6, swing=-14, slack=20, feet=((-20, 0), (6, 0), (-12, 0), (6, 0)))), (5, dict(tilt=5, boom=20, dx=6, dy=9, loose=.4, swing=18, slack=9, feet=((-10, 0), (8, 0), (-8, 0), (8, 0)))), (7, dict(tilt=0, boom=24, dy=4, loose=.2, swing=-6, slack=4, feet=((-4, 0), (4, 0), (-4, 0), (4, 0)))), **hurt)
    for i, pose in enumerate(stagger): pose.update(hook=54, sparks=(1, 2, 3, 4, 1, 2, 3, 0)[i])
    return [walk, slam, sweep, haul, struck + strain, stagger]


def ending():
    """Two rows: it goes down on its knees, and then everything above them comes down too."""
    knees = ((-34, 0), (16, 0), (-24, 0), (18, 0))
    fall = keys(8, (0, dict(tilt=8, boom=38, dx=9, dy=-3, loose=.5, swing=22, slack=14, feet=((-8, 18), (8, 0), (-4, 8), (8, 0)))), (2, dict(tilt=-6, boom=8, dx=-4, dy=16, loose=.8, swing=-16, feet=((-24, 0), (8, 0), (-14, 0), (8, 0)))), (4, dict(tilt=-11, boom=-8, dx=-8, dy=34, loose=1, splay=1., swing=8, feet=knees)), (5, dict(tilt=-14, boom=-20, dx=-9, dy=52, loose=1.1, splay=2., feet=knees)), (7, dict(tilt=-9, boom=-22, dx=-9, dy=60, loose=1.1, splay=2.4, feet=knees)), hurt=2, bent=1)
    for i, pose in enumerate(fall): pose.update(cable=int(i < 2), hook=44 if i < 4 else 0, sparks=(2, 3, 4, 1, 2, 4, 2, 1)[i])
    low = dict(tilt=-9, boom=-22, dx=-9, dy=60, loose=1.1, splay=2.4, feet=knees)
    wreck = keys(8, (0, low), (2, dict(low, tilt=-6, boom=-24, dy=62, mast=30, loose=1.6)), (3, dict(low, tilt=-13, boom=-26, dy=70, mast=74, loose=2, splay=2.9)), (4, dict(low, tilt=-11, boom=-25, dy=67, mast=68, loose=2, splay=2.7)), (5, dict(low, tilt=-12, boom=-26, dy=70, mast=76, loose=2, splay=2.9)), (7, dict(low, tilt=-12, boom=-26, dy=70, mast=76, loose=2, splay=2.9)), hurt=2, bent=1, cable=0, hook=0)
    for i, pose in enumerate(wreck): pose.update(live=int(i < 3), crack=int(i > 2), sparks=(0, 2, 3, 4, 2, 1, 0, 0)[i])
    return [fall, wreck]


def poses(): return moves(0) + moves(1) + moves(2) + ending()


def paint(pose): return Gantry(**pose).draw()


def boom(pose):
    """Where the boom begins and ends in the cell, for what the game hangs on it."""
    g = Gantry(**pose); root = g.body(PIVOT); a = radians(pose["boom"] - pose["tilt"]); return round(root[0]) + OX, round(root[1]) + OY, round(root[0] - REACH * cos(a)) + OX, round(root[1] - REACH * sin(a)) + OY


if __name__ == "__main__":
    rows = poses(); pose_sheet("gantry", rows, (W, H), paint, "#14243c")
    for name, row in (("walk", 0), ("slam", 1), ("sweep", 2), ("haul", 3), ("struck", 4), ("stagger", 5), ("fall", 18), ("wreck", 19)): print(f'\t"{name}": [' + ", ".join("Rect2(%d, %d, %d, %d)" % (x, y, u - x, v - y) for x, y, u, v in map(boom, rows[row])) + "],")
