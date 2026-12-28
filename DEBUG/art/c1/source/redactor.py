"""REDACTOR, the press: Governor of Memory, fifth of HEXA's six sides.

A printing press that hangs from a rail: cast frame, flywheel, a paper roll,
one huge black roller and two folding arms that end in shears. Its hexagonal
light sits behind a slot. It hangs ahead of the runner and faces left.
Rows: hang 6, roll 4, cut 4, jam 4, down 6, print 6, choke 4, misfile 4.
Rebuild: py DEBUG/art/c1/source/redactor.py
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[3] / "art/global/source"))
from artkit import *
import forge
from forge import Sprite

W, H = 320, 280
forge.W, forge.H, forge.OX, forge.OY = W, H, 0, 0
forge.FLAT = False  # Full round shading, like all of the Governors.
forge.BULGE = .4
MIDDLE = (222, 116)
FAR, NEAR = (208, 158), (184, 160)


def turn(p, about, deg):
    a = radians(deg); x, y = p[0] - about[0], p[1] - about[1]
    return about[0] + x * cos(a) - y * sin(a), about[1] + x * sin(a) + y * cos(a)


def ring(x, y, r, n=6, tilt=0.): return [(x + r * cos(k * 2 * pi / n + tilt), y + r * sin(k * 2 * pi / n + tilt)) for k in range(n)]


class Redactor:
    def __init__(self, **pose):
        # Arms: direction in degrees (180 is left, 90 down), stretch of each link, blade opening, blade direction.
        self.p = dict(dx=0, dy=0, tilt=0, roller=(178, 206), spin=0, web=0., live=1, loose=0, jam=0, ink=0, platen=None, lump=0, hung=1, wheel=1,
                      near=(146, 11, 16, 128), far=(120, 10, 14, 104))
        self.p.update(pose)
        s = self.s = Sprite(); s.pose = {}
        self.iron = s.material("0c1714", "182c26", "28473c", "3f6a59", "68977f", "a9cdb0")
        self.dark = s.material("050a09", "0c1513", "16231f", "24362f", "3a5147")
        self.back = s.material("0a1311", "13211d", "1f332c", "30493f", "48665a")
        self.brass = s.material("33200d", "684618", "a0742c", "d2a245", "f3d071", "fff3bd")
        self.paper = s.material("5b4e38", "95835c", "c6b485", "e6d9ae", "f8f0cf", "fffdee")
        self.black = s.material("040406", "0b0a10", "16141f", "2b2838", "565067", "b0a9c4")
        self.steel = s.material("232d33", "44545b", "72868a", "a5b8b5", "d6e4da", "ffffff")
        self.hot, self.glow, self.core = ("ff3d6e", "ff86a0", "ffe8ec") if self.p["live"] else ("4a2432", "5c3040", "6d404e")

    def body(self, p): x, y = turn(p, (222, 60), self.p["tilt"]); return x + self.p["dx"], y + self.p["dy"]

    def disc(self, m, x, y, r, depth=5, **k): self.s.shape(m, ring(x, y, r, 16), depth, **k)

    def strip(self, points, half, marks=True):
        """A run of paper along a curve, with lines already blacked out."""
        c = forge.curve(points, False); s = self.s; edge = []
        for i, (x, y) in enumerate(c):
            a, b = c[max(0, i - 1)], c[min(len(c) - 1, i + 1)]; n = max(.01, hypot(b[0] - a[0], b[1] - a[1])); edge.append((-(b[1] - a[1]) / n * half, (b[0] - a[0]) / n * half))
        up = [(x + u, y + v) for (x, y), (u, v) in zip(c, edge)]; down = [(x - u, y - v) for (x, y), (u, v) in zip(c, edge)]
        s.shape(self.paper, up + down[::-1], 3, False)
        if marks:
            for i in range(3, len(c) - 3, 6):
                q = lambda j, t: (c[j][0] + edge[j][0] * t, c[j][1] + edge[j][1] * t)
                s.shape(self.black, [q(i, .66), q(i + 2, .66), q(i + 2, -.66 if i % 4 else 0), q(i, -.66 if i % 4 else 0)], 1, False, shadow=0)

    def arm(self, root, pose, back=False):
        """Lazy tongs: crossed links that fold flat or shoot out, then shears."""
        s = self.s; angle, step, opening, aim = pose; m = self.back if back else self.brass; link = 32.
        ux, uy = cos(radians(angle)), sin(radians(angle)); wide = (link * link - step * step) ** .5 / 2
        at = lambda k, v: (root[0] + ux * step * k - uy * wide * v, root[1] + uy * step * k + ux * wide * v)
        for k in range(4):
            a, b = (-1, 1) if k % 2 else (1, -1)
            s.limb(self.back if back else self.iron, [at(k, a) + (3.4,), at(k + 1, b) + (3.4,)])
            s.limb(m, [at(k, b) + (3.2,), at(k + 1, a) + (3.2,)])
        if not back:
            for k in range(4): x, y = at(k + .5, 0); s.shape(self.steel, ring(x, y, 3), 1.5, False)
        hub = at(4, 0); hub = (hub[0] + ux * 5, hub[1] + uy * 5)
        for side in (1, -1):  # Two blades, sharpened on the inside
            t = aim + side * opening; q = lambda x, y: turn((hub[0] + x, hub[1] + y * side), hub, t)
            s.limb(self.dark, [q(-10, 5) + (4,), q(4, 0) + (4,)])
            s.shape(self.back if back else self.steel, [q(-4, 6), q(-4, -3), q(38, -2), q(64, 0), q(44, 8), q(14, 10)], 4, False, 0 if side > 0 else -.1)
            s.light([q(8, -2.4), q(38, -1.6), q(60, 0)], self.hot if not back else "7c2743")
        s.shape(self.back if back else self.brass, ring(*hub, 8), 3, False); s.shape(self.dark, ring(*hub, 4), 1.5, False)
        if not back: s.light([hub, (hub[0] + 1, hub[1])], self.glow)

    def hanger(self):
        s = self.s; s.xf = lambda p: p
        s.limb(self.dark, [(222, 4, 5), (222 + self.p["dx"] * .5, 34, 5), self.body((222, 60)) + (6,)], posed=False)
        for x in (206, 238): s.limb(self.dark, [(x - 5, 5, 4), (x + 5, 5, 4)])  # Wheels, half hidden by the plate
        s.shape(self.iron, [(196, 6), (248, 6), (254, 14), (248, 22), (196, 22), (190, 14)], 4, False)
        s.light([(212, 14), (232, 14)], self.hot)

    def frame(self):
        s = self.s; s.xf = self.body; k = self.p["loose"]
        # The paper roll and the web that feeds the press.
        self.disc(self.paper, 284, 74, 27, 7)
        for r in (21, 15): s.light([(284 + r * cos(t * .22), 74 + r * sin(t * .22)) for t in range(29)], "c6b485")
        self.disc(self.brass, 284, 74, 7, 3); self.disc(self.dark, 284, 74, 3, 2)
        self.strip([(290, 100), (284, 122), (270, 140), (262, 160)], 7, False)
        s.shape(self.iron, [(266, 58), (290, 66), (292, 80), (268, 84)], 4, False)
        # Cast frame: a heavy arch over the roller.
        s.shape(self.dark, [(176, 70), (268, 70), (270, 176), (182, 180)], 8)
        s.shape(self.iron, [(164, 74), (176, 56), (200, 46), (246, 46), (268, 58), (274, 92), (270, 142), (278, 176), (250, 182), (244, 156), (212, 150), (204, 172), (176, 176), (168, 148), (160, 112)], 9)
        s.shape(self.back, [(196, 60), (248, 60), (258, 74), (256, 128), (208, 134), (200, 118)], 4)
        for a, b in (((206, 66), (252, 124)), ((250, 66), (208, 126))): s.limb(self.iron, [a + (3,), b + (3,)])
        for x, y in ((172, 72), (198, 52), (246, 52), (264, 66), (268, 134), (174, 140), (166, 112)): self.disc(self.brass, x, y, 2.6, 1.5)
        s.shape(self.brass, [(186, 42), (260, 42), (266, 50), (260, 56), (188, 56), (180, 50)], 4, False); s.seam([(186, 50), (260, 50)], -2)
        # Six keys along the crown, one for each side of HEXA.
        for i in range(6):
            x = 192 + i * 12; y = 38 - k * (5 + i * 5 % 9); s.shape(self.black if i % 2 else self.steel, [(x, y), (x + 8, y), (x + 9, y + 7), (x - 1, y + 7)], 2, False)
        # Flywheel
        x, y = 236, 112; self.disc(self.dark, x, y, 37, 5); self.disc(self.brass, x, y, 35, 5); self.disc(self.dark, x, y, 28, 4)
        for i in range(5):
            t = i * 2 * pi / 5 + radians(self.p["spin"]); s.limb(self.brass, [(x, y, 4), (x + 15 * cos(t + .16), y + 15 * sin(t + .16), 3), (x + 30 * cos(t), y + 30 * sin(t), 3.4)])
        self.disc(self.iron, x, y, 10, 4); self.disc(self.brass, x, y, 5, 3); t = radians(self.p["spin"] + 40); s.limb(self.steel, [(x + 20 * cos(t), y + 20 * sin(t), 4), (x + 24 * cos(t), y + 24 * sin(t), 4)])

    def light(self):
        """The six-sided light, behind a slotted plate."""
        s = self.s; s.xf = self.body; x, y = 178, 104
        s.shape(self.brass, [(154, 80), (192, 74), (204, 82), (204, 126), (192, 136), (156, 130), (148, 118), (148, 92)], 5, False)
        s.shape(self.black, [(156, 84), (190, 80), (199, 86), (199, 122), (190, 130), (158, 126), (152, 116), (152, 94)], 2, False, shadow=0)
        for r in range(19, 0, -1): h = ring(x - 2, y + 1, r, 6, pi / 6); s.light(h + h[:1], "2c0a1a" if r in (17, 16) or 9 < r < 13 else (self.hot if r > 7 else (self.glow if r > 4 else self.core)))
        for v in (-15, -8, -1, 6, 13):  # Slats
            s.shape(self.iron, [(154, y + v + 4), (198, y + v + 2), (198, y + v + 5), (154, y + v + 7)], 1.2, False, .05, shadow=0)

    def press(self):
        s = self.s; s.xf = self.body; p = self.p; r = p["roller"]
        # Ink rollers and the printed sheet that streams out behind.
        w = p["web"]; g = lambda k: 6 * sin(w + k)
        self.strip([(206, 196), (232, 206 + g(0) * .4), (252, 226 + g(.8)), (276, 238 + g(1.8)), (296 + g(1), 256 + g(2.6) * .6), (306, 262)], 11)
        self.disc(self.black, 216, 188, 14, 5); self.disc(self.brass, 216, 188, 5, 2); self.disc(self.black, 246, 186, 10, 4); self.disc(self.brass, 246, 186, 3.4, 2)
        if r:
            for a in ((196, 156), (168, 150)): s.limb(self.dark, [a + (6,), (r[0] + 2, r[1], 5)]); s.limb(self.iron, [a + (4.4,), ((a[0] + r[0]) / 2, (a[1] + r[1]) / 2, 5), (r[0], r[1], 4.4)])
            x, y = r; self.disc(self.black, x, y, 36, 15); s.light([(x + 32 * cos(t * .05 - 1.35), y + 32 * sin(t * .05 - 1.35)) for t in range(28)], "b0a9c4")
            self.disc(self.dark, x, y, 23, 3); self.disc(self.black, x, y, 20, 6)
            for i in range(6): t = i * pi / 3 + radians(p["spin"]); self.disc(self.dark, x + 13 * cos(t), y + 13 * sin(t), 3.2, 2)
            s.shape(self.brass, ring(x, y, 8), 3, False); h = ring(x, y, 4); s.light(h + h[:1], self.hot); s.light([(x, y), (x + 1, y)], self.core)
            s.limb(self.iron, [(186, 152, 6), ((186 + x) / 2 + 9, (152 + y) / 2, 5.4), (x + 5, y - 5, 4)])
        else:  # Thrown: only the open fork is left
            for a, b in (((196, 156), (198, 214)), ((172, 152), (160, 208))): s.limb(self.iron, [a + (6,), (b[0], (a[1] + b[1]) / 2, 5), b + (4,)]); s.shape(self.brass, ring(*b, 7), 3, False); s.shape(self.dark, ring(*b, 3), 1, False)
        if p["ink"]:
            for i in range(p["ink"]): x, y = 170 + i * 11 % 40, 226 + i * 17 % 38; s.limb(self.black, [(x, y - 5, .8), (x, y, 2.4)])

    def tangle(self):
        """Its own paper, wound round the roller and bursting out."""
        s = self.s; s.xf = self.body; j = self.p["jam"]
        if not j: return
        x, y = self.p["roller"] or (178, 206); rng = random.Random(5)
        for i in range(3 + j * 2):
            a = i * 2.4 + j * .3; r = 18 + (i * 7) % 16
            self.strip([(x + r * cos(a), y + r * sin(a) * .8), (x + (r + 14) * cos(a + .5), y + (r + 12) * sin(a + .5)), (x + (r + 14 + j * 5) * cos(a + 1.1), y + (r + 6 + j * 4) * sin(a + 1.1)), (x + (r + 4 + j * 6) * cos(a + 1.7), y + (r + 8) * sin(a + 1.7))], 7, i % 2 == 0)
        for i in range(j * 4):
            a = rng.uniform(2.2, 6.2); d = rng.uniform(26, 34 + j * 18); q = (x + 20 + d * 1.5 * cos(a), y - 60 + d * sin(a)); t = rng.uniform(0, 90)
            s.shape(self.paper, [turn((q[0] + u, q[1] + v), q, t) for u, v in ((-6, -8), (6, -8), (6, 8), (-6, 8))], 1.5, False); b = [turn((q[0] + u, q[1] + 1), q, t) for u in (-4, 3)]; s.light(b, "16141f")

    def ram(self):
        """The platen: a flat plate full of type on two rods, for printing on the roof."""
        s = self.s; s.xf = self.body; k = self.p["platen"]
        if k is None: return
        x, y = 122, 172 + 62 * k
        s.shape(self.iron, [(104, 150), (176, 140), (178, 154), (106, 164)], 3, False)
        for q in (112, 134): s.shape(self.steel, [(q - 3, 146), (q + 3, 146), (q + 3, y), (q - 3, y)], 1, False)
        s.shape(self.brass, [(x - 26, y), (x + 26, y), (x + 26, y + 10), (x - 26, y + 10)], 2, False); s.shape(self.dark, [(x - 23, y + 10), (x + 23, y + 10), (x + 23, y + 16), (x - 23, y + 16)], 1, False)
        for q in range(-20, 21, 8): s.shape(self.steel, [(x + q - 2, y + 16), (x + q + 2, y + 16), (x + q + 2, y + 20), (x + q - 2, y + 20)], 1, False, shadow=0)
        s.light([(x - 22, y + 13), (x + 22, y + 13)], self.hot)

    def swallowed(self):
        """A crumpled wad of its own paper, stuck under the roller."""
        s = self.s; s.xf = self.body; k = self.p["lump"]
        if not k: return
        x, y = (self.p["roller"] or (178, 206)); x -= 30; y += 16; r = 10 + 5 * k; rng = random.Random(3)
        s.shape(self.paper, [(x + r * (1 + rng.uniform(-.25, .3)) * cos(t * pi / 5), y + r * .8 * (1 + rng.uniform(-.25, .3)) * sin(t * pi / 5)) for t in range(10)], 3, False)
        for a, b in (((-.6, -.2), (.1, .3)), ((.1, .3), (.6, -.3)), ((.1, .3), (0, .7)), ((-.3, -.6), (.1, .3))): s.seam([(x + a[0] * r, y + a[1] * r), (x + b[0] * r, y + b[1] * r)], -2)

    def draw(self):
        s = self.s
        if self.p["hung"]: self.hanger()
        s.xf = self.body; self.arm(FAR, self.p["far"], True); self.frame(); self.press(); self.ram(); self.light(); self.tangle(); self.swallowed(); s.xf = self.body
        self.disc(self.dark, *NEAR, 11, 4); self.arm(NEAR, self.p["near"]); self.disc(self.iron, *NEAR, 9, 4); self.disc(self.brass, *NEAR, 4, 2)
        return s.image(rim="3f7f68")


def frames():
    hang, roll, cut, jam, down, printing, choke, misfile = [[] for _ in range(8)]
    for i in range(6):
        a = i * pi / 3
        hang.append(Redactor(dy=2 * sin(a), tilt=1.2 * cos(a), spin=i * 12, web=a, near=(146 + 3 * sin(a), 11 + 1.5 * cos(a), 16 + 5 * sin(a), 128 + 4 * cos(a)), far=(120 - 3 * sin(a), 10, 14 - 4 * sin(a), 104 - 4 * cos(a))))
    for i, (r, dy, tilt, ink) in enumerate((((176, 226), 2, -2, 3), ((172, 232), 5, -4, 6), (None, -4, 6, 5), ((178, 214), 0, 2, 2))):
        roll.append(Redactor(roller=r, dy=dy, tilt=tilt, ink=ink, spin=i * 30, web=i * 1.4, near=(176, 12, 20, 176), far=(110, 9, 12, 96)))
    for i, (step, op, dx, tilt) in enumerate(((7, 34, 8, 5), (20, 24, -4, -2), (28, 3, -10, -5), (15, 9, -2, -1))):
        cut.append(Redactor(dx=dx, tilt=tilt, spin=i * 25, web=i * 1.5, near=((160, 152, 150, 150)[i], step, op, (178, 180, 184, 170)[i]), far=((150, 158, 158, 140)[i], step * .8, op * .8, (170, 178, 180, 150)[i])))
    for i in range(4):
        jam.append(Redactor(dx=(-3, 4, -2, 3)[i], tilt=(5, -5, 4, -2)[i], loose=(.3, .7, 1, .8)[i], jam=(1, 2, 3, 3)[i], ink=4, spin=(4, -4, 5, 0)[i], web=i * 2.1, near=(100 + i * 6, 9, 30 - i * 5, 90 + i * 5), far=(80, 9, 26 - i * 4, 80)))
    # Its end: two fits on the rail, one hook gives, the drop, the crash, and what is left.
    for i, pose in enumerate((
            dict(dx=-5, tilt=8, jam=3, platen=None, roller=(180, 214), near=(196, 15, 34, 200), far=(150, 16, 30, 150)),
            dict(dx=-8, dy=3, tilt=-9, jam=4, roller=(172, 210), near=(80, 13, 38, 70), far=(110, 18, 34, 120)),
            dict(dx=-16, dy=8, tilt=-22, jam=4, roller=(178, 210), near=(112, 22, 20, 100), far=(100, 20, 24, 96)),
            dict(hung=0, dx=-34, dy=2, tilt=-34, jam=4, roller=None, near=(170, 24, 40, 175), far=(196, 20, 36, 200)),
            dict(hung=0, dy=36, dx=-4, tilt=18, jam=2, roller=None, live=0, near=(150, 22, 30, 168), far=(120, 12, 22, 150)),
            dict(hung=0, dy=40, dx=-4, tilt=14, jam=1, roller=None, live=0, near=(150, 21, 5, 178), far=(124, 11, 8, 160)))):
        down.append(Redactor(**{**dict(loose=1 + i * .35, ink=6, spin=20 + i * 31, web=1 + i), **pose}))
    # Printing on the roof: the platen goes up and down on its rods, the roller stays on the paper.
    for i, k in enumerate((0, .1, .55, 1, .6, .15)):
        printing.append(Redactor(roller=(190, 226), platen=k, dy=2 if k == 1 else 0, tilt=-2 if k == 1 else 0, ink=3, spin=i * 60, web=i * pi / 3, near=(204, 8, 8 + 5 * (i % 2), 214), far=(196, 7, 10, 204)))
    # The wad comes back up the paper: it lifts, bites, locks and bursts.
    for i in range(4):
        choke.append(Redactor(roller=(190, 218 - i * 3), platen=(1, .8, .9, .7)[i], lump=i + 1, tilt=(4, -7, 9, -4)[i], dx=(3, -6, 6, 0)[i], loose=(.2, .6, 1.1, 1.3)[i], jam=(0, 1, 2, 4)[i], ink=6, spin=(0, -8, 6, -3)[i], web=i * 2, near=(204 - i * 16, 9 + i * 3, 12 + i * 8, 214 - i * 12), far=(196 - i * 14, 9 + i * 2, 14 + i * 6, 204 - i * 14)))
    # Reaching up to its own sheet to move what is filed there.
    for i, (angle, step, opening) in enumerate(((186, 13, 26), (192, 19, 22), (194, 20, 5), (188, 15, 14))):
        misfile.append(Redactor(tilt=(1, 3, 2, 0)[i], spin=i * 22, web=i * 1.5, near=(angle, step, opening, angle + 4), far=(150, 10, 12, 150)))
    return [[f.draw() for f in row] for row in (hang, roll, cut, jam, down, printing, choke, misfile)]


if __name__ == "__main__":
    boss_sheet("redactor", frames(), (W, H), "#0d1f1a")
