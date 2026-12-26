"""WARDEN, the jailer of Skybridge, sixth of HEXA's sides.

Built from the same porcelain shells as Parity, four times over: a blank dome
for a head, a jailer's ring behind it, a riot shield for a shoulder, and a barred
ribcage with its hexagon locked inside. The far arm is a cannon, the near arm a
ram. It walks ahead of the runner and faces left. From its fourth piece of armor
on it has lost the shield, and the gold shows through.
Rebuild: py SPRITES-suggestions/chapter_1/source/warden_mk5.py
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[2] / "global/source"))
from math import cos, sin, pi, radians, hypot
import random
import forge
from forge import Sprite, rgb
from artkit import boss_sheet

W, H = 304, 264
forge.W, forge.H, forge.OX, forge.OY = W, H, 0, 0
C = (166, 130)
CHEST = (142, 134)
FLOOR = 262
PINK = ("4a0c2a", "8f1746", "d92a5e", "ff4f7d", "ff9ab0", "fff0f3")
DEAD = ("12161c", "1b222a", "27313b", "34414c", "42515d", "566873")


def turn(p, about, deg):
    a = radians(deg); x, y = p[0] - about[0], p[1] - about[1]
    return about[0] + x * cos(a) - y * sin(a), about[1] + x * sin(a) + y * cos(a)


def ngon(x, y, r, tilt=30., squash=1., n=6):
    out = []
    for k in range(n):
        a = 2 * pi * k / n + radians(tilt); out.append((x + r * cos(a) * squash, y + r * sin(a)))
    return out


def along(a, b, t, off=0.):
    n = hypot(b[0] - a[0], b[1] - a[1]) or 1; ux, uy = (b[0] - a[0]) / n, (b[1] - a[1]) / n
    return a[0] + (b[0] - a[0]) * t - uy * off, a[1] + (b[1] - a[1]) * t + ux * off


class Warden:
    def __init__(self, **pose):
        self.p = dict(dx=0, dy=0, tilt=0, walk=0., stride=9, splay=0., open=0., heat=.4, broken=0, worn=0, live=1, charge=0, blast=0, slam=0, sparks=0, head=0,
                      cannon=((88, 128), 24), ram=((212, 156), (180, 196), 14)); self.p.update(pose)
        s = self.s = Sprite(); s.pose = {}
        self.shell = s.material("1a2029", "303945", "4e5a67", "75838f", "a2b0b7", "d0dbdc", "f8fcfa")
        self.farshell = s.material("12171e", "202832", "343f4b", "4c5a66", "687883", "8798a0")
        self.joint = s.material("06090d", "0e141a", "1a232b", "2a3640", "40515d", "62767f")
        self.steel = s.material("0e161b", "1e2d35", "334850", "506a71", "829da0", "cfe2df")
        self.ink = s.material("05070a"); self.gold = s.material("7e4218", "c87f28", "f0b040", "ffe28a")
        self.hot = PINK if self.p["live"] else DEAD; self.flat = [s.material(c) for c in self.hot]

    def body(self, p):
        x, y = turn(p, C, self.p["tilt"]); return x + self.p["dx"], y + self.p["dy"]

    # --- Limbs ---------------------------------------------------------------
    def leg(self, hip, foot, phase, back):
        s = self.s; s.xf = lambda p: p; a = self.p["walk"] + phase; metal = self.farshell if back else self.shell; low = self.p["dy"]
        hx, hy = self.body(hip); fx = foot + cos(a) * self.p["stride"] + (foot - 166) * self.p["splay"]; fy = FLOOR - 10 - max(0, sin(a)) * self.p["stride"] * .7
        bend = -1 if back or low < 30 else 1
        kx, ky = (hx + fx) / 2 + bend * (7 + low * .52), (hy + fy) / 2 - 3 - low * .24
        s.limb(self.joint, [(hx, hy, 13), (kx, ky, 11), (fx, fy - 4, 9)])
        n = 1.0 if not back else .92
        s.limb(metal, [along((hx, hy), (kx, ky), .05) + (15 * n,), along((hx, hy), (kx, ky), .72) + (12.5 * n,)])  # Thigh shell
        s.limb(metal, [along((kx, ky), (fx, fy), .2) + (12 * n,), along((kx, ky), (fx, fy), .55) + (14 * n,), along((kx, ky), (fx, fy), .86) + (10 * n,)])  # Greave
        s.shape(self.steel, ngon(kx, ky, 10 * n, 0), 5, False); s.shape(metal, ngon(kx, ky, 5.5 * n, 0), 3, False)
        s.shape(metal, [(fx - 24, fy + 10), (fx - 21, fy + 1), (fx - 9, fy - 7), (fx + 9, fy - 7), (fx + 16, fy + 1), (fx + 17, fy + 10)], 7, False)
        s.shape(self.steel, [(fx - 24, fy + 10), (fx - 23, fy + 5), (fx + 16, fy + 5), (fx + 17, fy + 10)], 2.4, False, shadow=0)
        if not back:
            for d in (-14, -4, 6): s.light([(fx + d, fy + 7)], "cfe2df")
            if self.p["broken"]: self.crack([[along((kx, ky), (fx, fy), .3, -7), along((kx, ky), (fx, fy), .5, 1), along((kx, ky), (fx, fy), .62, -4), along((kx, ky), (fx, fy), .85, 3)]], False)

    def cannon(self):
        """Far arm: the forearm is the barrel."""
        s = self.s; s.xf = self.body; sh = (124, 100); el, deg = self.p["cannon"]
        s.limb(self.joint, [sh + (12,), el + (10,)]); s.limb(self.farshell, [along(sh, el, .1) + (13,), along(sh, el, .7) + (11,)])
        w = self.body(el); s.xf = lambda p: turn((p[0] + w[0], p[1] + w[1]), w, -deg)
        s.limb(self.steel, [(14, -13, 4), (-24, -14, 4)]); s.limb(self.steel, [(10, 12, 3), (-30, 12, 3)])
        s.shape(self.farshell, [(20, -13), (10, -18), (-18, -17), (-24, -12), (-24, 12), (-18, 17), (10, 18), (20, 12)], 12, False)
        s.shape(self.steel, [(-22, -13), (-50, -12), (-50, 12), (-22, 13)], 12, False)
        for x in (-28, -36, -44): s.shape(self.joint, [(x, -13.5), (x + 4, -13.5), (x + 4, 13.5), (x, 13.5)], 6, False)
        s.shape(self.shell, [(-48, -16), (-60, -17), (-63, -12), (-63, 12), (-60, 17), (-48, 16)], 12, False)
        s.shape(self.ink, ngon(-62, 0, 13, 0, .42), 1, False, shadow=0); c = self.p["charge"]
        for r, k in ((10, 1), (8, 2), (5.5, 3 + (c > 0)), (3, 5 if c else 4)): s.shape(self.flat[k], ngon(-62, 0, r, 0, .42), 1, False, shadow=0)
        for x in (-12, -4, 4): s.light([(x, -6), (x, 6)], self.hot[2 + (c > 1)]); s.light([(x + 1, -6), (x + 1, 6)], self.hot[3 + (c > 1)])
        self.muzzle = s.xf((-64, 0))

    def ram(self):
        """Near arm: a pile driver on a piston."""
        s = self.s; s.xf = self.body; sh = (200, 104); el, fist, deg = self.p["ram"]
        s.limb(self.joint, [sh + (15,), el + (12,)]); s.limb(self.shell, [along(sh, el, .25) + (16,), along(sh, el, .8) + (14,)])
        s.limb(self.steel, [along(el, fist, 0) + (8,), along(el, fist, 1) + (7,)]); s.limb(self.steel, [along(el, fist, .05, 9) + (3,), along(el, fist, .9, 9) + (3,)]); s.limb(self.steel, [along(el, fist, .05, -9) + (3,), along(el, fist, .9, -9) + (3,)])
        s.limb(self.shell, [along(el, fist, .06) + (14,), along(el, fist, .5) + (16.5,)])
        s.shape(self.steel, ngon(*el, 13, 0), 6, False); s.shape(self.shell, ngon(*el, 7.5, 0), 4, False); s.light([el], self.hot[3])
        w = self.body(fist); s.xf = lambda p: turn((p[0] + w[0], p[1] + w[1]), w, deg)
        s.shape(self.steel, [(-17, -16), (17, -16), (22, -10), (22, 8), (-22, 8), (-22, -10)], 7, False)
        s.shape(self.shell, [(-20, -7), (20, -7), (26, 0), (26, 18), (20, 24), (-20, 24), (-26, 18), (-26, 0)], 8, False)
        s.shape(self.ink, [(-26, 6), (26, 6), (26, 13), (-26, 13)], 1, False, shadow=0)
        for x in range(-24, 24, 10): s.shape(self.flat[3 if self.p["live"] else 2], [(x, 13), (x + 5, 6), (x + 9, 6), (x + 4, 13)], 1, False, shadow=0)
        for x in (-15, -5, 5, 15): s.shape(self.steel, [(x - 4, 23), (x + 4, 23), (x + 3, 29), (x - 3, 29)], 2.4, False)
        for x in (-18, 18): s.light([(x, 0)], "f8fcfa")

    # --- Body ----------------------------------------------------------------
    def halo(self):
        """The jailer's ring, with its keys. Broken once the shield is gone."""
        s = self.s; s.xf = self.body; cx, cy, r = 160, 54, 31; gap = (300, 338) if self.p["broken"] else (400, 401)
        arc = [(cx + r * cos(radians(a)), cy - r * sin(radians(a))) for a in range(-20, 341, 12) if not gap[0] < a % 360 < gap[1] - 0 and not (self.p["broken"] and 24 < a < 60)]
        part = []
        for p in arc + [None]:
            if p is None or part and hypot(p[0] - part[-1][0], p[1] - part[-1][1]) > 12:
                if len(part) > 1: s.limb(self.steel, [q + (3.1,) for q in part]); s.light([(x, y - 1) for x, y in part[len(part) // 3:]], "cfe2df") if len(part) > 4 else None
                part = []
            if p: part.append(p)
        for a, l in ((8, 17), (-8, 13), (70, 11), (118, 11)):  # Keys
            x, y = cx + r * cos(radians(a)), cy - r * sin(radians(a)); s.limb(self.gold, [(x, y, 2), (x + 3, y + l, 2)]); s.limb(self.gold, [(x + 3, y + l, 1.6), (x + 8, y + l, 1.6)]); s.limb(self.gold, [(x + 2, y + l - 5, 1.4), (x + 6, y + l - 5, 1.4)])

    def head(self):
        s = self.s; s.xf = self.body; d = self.p["head"]; x, y = 144 + d * .4, 58 + d
        s.limb(self.joint, [(150, 88, 12), (x + 2, y + 10, 10)]); s.limb(self.steel, [(136, 84, 4), (162, 82, 4)])
        s.shape(self.shell, [(x + 19 * cos(k * pi / 10), y + 21 * sin(k * pi / 10)) for k in range(20)], 19, contrast=.9)
        s.seam([(x + 5 + 12 * sin(k * pi / 12), y - 21 + k * 3.4) for k in range(13)], -1); s.seam([(x + 6 + 12 * sin(k * pi / 12), y - 21 + k * 3.4) for k in range(13)], 1)
        s.shape(self.steel, [(x - 13, y + 13), (x + 9, y + 15), (x + 6, y + 23), (x - 8, y + 22)], 4, False)
        if self.p["broken"]: self.crack([[(x - 4, y - 21), (x - 9, y - 11), (x - 3, y - 4), (x - 8, y + 5), (x - 5, y + 13)], [(x - 9, y - 11), (x - 16, y - 7)]])

    def crack(self, lines, wide=True):
        s = self.s
        for l in lines:
            if wide: s.light([(x + 1, y) for x, y in l], "9a5a1c")
            s.light(l, "ffc24a" if self.p["live"] else "a87a34")

    def torso(self):
        s = self.s; s.xf = self.body
        s.limb(self.joint, [(168, 160, 24), (164, 184, 19)])
        for y in (172, 180, 188): s.limb(self.steel, [(146, y, 3.4), (164, y + 4, 3.8), (184, y, 3.4)])
        s.shape(self.shell, [(136, 188), (164, 194), (192, 186), (198, 200), (176, 212), (150, 212), (132, 202)], 9)  # Pelvis
        s.shape(self.steel, ngon(164, 201, 7, 0), 4, False); s.light([(164, 201)], self.hot[3])
        s.shape(self.shell, [(112, 100), (132, 84), (166, 78), (200, 84), (218, 104), (220, 132), (206, 160), (178, 176), (146, 176), (122, 164), (110, 140), (106, 118)], 34, contrast=.95)
        for l in ([(170, 80), (178, 104), (178, 150), (168, 176)], [(178, 122), (220, 118)], [(178, 146), (212, 146)]): s.seam(l, -2); s.seam([(x + 1, y + 1) for x, y in l], 1)
        for k in range(4): s.shape(self.ink, [(190, 128 + k * 4), (210, 126 + k * 4), (210, 128 + k * 4), (190, 130 + k * 4)], 1, False, shadow=0)
        if self.p["broken"]: self.crack([[(172, 84), (184, 96), (180, 108), (194, 120), (190, 134)], [(194, 120), (210, 114), (218, 120)], [(180, 108), (170, 114)], [(184, 160), (196, 150), (208, 152)]] + ([[(130, 86), (138, 94), (150, 90)], [(150, 172), (160, 164), (174, 170)]] if self.p["broken"] > 1 else []))

    def ribs(self):
        s = self.s; s.xf = self.body; x, y = CHEST; k = self.p["open"]; heat = self.p["heat"]
        rim = [(116, 104), (138, 96), (160, 100), (172, 114), (173, 152), (160, 168), (136, 171), (118, 162), (111, 142), (110, 120)]
        s.shape(self.steel, rim, 6, False); hole = [(x + (px - x) * .85, y + (py - y) * .87) for px, py in rim]
        s.shape(self.ink, hole, 1, False, shadow=0)
        for r, c in ((26, 0), (23, 1)): s.shape(self.flat[c], ngon(x, y, r * (.86 + .14 * k), 30, .92), 1, False, shadow=0) if self.p["live"] else None
        r = 14 + 6 * k; s.shape(self.flat[2], ngon(x, y, r + 3 * heat, 30, .92), 1, False, shadow=0); s.shape(self.ink, ngon(x, y, r - 1, 30, .92), 1, False, shadow=0)
        for q, c in ((.72, 3), (.52, 4), (.30, 5)): s.shape(self.flat[c], ngon(x, y, r * (q + .1 * heat), 30, .92), 1, False, shadow=0)
        h = ngon(x, y, r + 3 * heat, 30, .92); s.light(h + h[:1], self.hot[4 if k else 3])
        # Bars: closed they cross the light; open they fold against the rim.
        for i, bx in enumerate((-21, -10.5, 0, 10.5, 21)):
            side = -1 if i < 2 or i == 2 and False else 1; gone = side * (31 + 3.5 * abs(i - 2 - side * .5) * 1.2); at = bx + (gone - bx) * k; bulge = -5 * (1 - abs(bx) / 34) * (1 - k) - 9 * k * (side < 0) + 5 * k * (side > 0)
            tall = 33 - abs(bx) * .22; s.limb(self.shell if i % 2 else self.steel, [(x + at + 1, y - tall, 2.5), (x + at + bulge, y - tall * .4, 3.1), (x + at + bulge, y + tall * .45, 3.1), (x + at + 1, y + tall + 1, 2.5)])
        if k < .5:
            for dy in (-15, 17): s.limb(self.steel, [(x - 27, y + dy + 1, 2.6), (x - 4, y + dy + 2, 3), (x + 28, y + dy - 1, 2.6)])
            s.shape(self.steel, [(x - 6, y + 10), (x + 6, y + 10), (x + 7, y + 25), (x - 7, y + 25)], 3, False); s.light([(x, y + 15), (x, y + 19)], "05070a"); s.light([(x + 1, y + 15), (x + 1, y + 17)], "05070a")  # Lock

    def shield_near(self):
        s = self.s; s.xf = self.body
        if self.p["broken"]:
            s.shape(self.joint, ngon(202, 102, 17, 0), 6, False); s.shape(self.steel, ngon(202, 102, 11, 0), 5, False); s.light([(202, 102), (203, 102)], self.hot[3]); self.crack([[(186, 92), (194, 88), (206, 90), (216, 98)]]); return
        if self.p["worn"]: self.shield_worn(self.p["worn"]); return
        s.shape(self.shell, [(182, 66), (212, 58), (238, 70), (247, 104), (240, 142), (222, 166), (194, 164), (180, 140), (174, 100)], 15, False)
        s.shape(self.steel, [(188, 73), (212, 66), (232, 76), (239, 104), (233, 138), (218, 157), (198, 156), (187, 136), (182, 101)], 4, False); s.shape(self.shell, [(191, 77), (212, 70), (229, 79), (235, 104), (229, 136), (216, 153), (200, 152), (190, 134), (186, 102)], 12, False, .02)
        s.shape(self.ink, [(193, 84), (225, 81), (228, 95), (191, 98)], 2, False, shadow=0); s.light([(196, 94), (204, 86)], "506a71"); s.light([(199, 94), (207, 86)], "334850")
        s.shape(self.ink, [(189, 128), (232, 124), (230, 134), (191, 138)], 1, False, shadow=0)
        for x in range(190, 226, 11): s.shape(self.flat[3], [(x, 137 - (x - 190) * .09), (x + 5, 128 - (x - 190) * .09), (x + 10, 127.5 - (x - 190) * .09), (x + 5, 136.5 - (x - 190) * .09)], 1, False, shadow=0)
        for p in ((198, 74), (224, 74), (239, 104), (180, 104), (201, 159), (219, 159)): s.light([p], "f8fcfa")

    def shield_worn(self, worn):
        """One plate gone: the top corner is bitten off. Two: the foot as well, and gold in the cracks."""
        s = self.s; low = worn > 1
        s.shape(self.shell, [(182, 66), (208, 59), (212, 74), (224, 78), (226, 87), (243, 90), (247, 104), (240, 142)] + ([(227, 160), (214, 150), (206, 155), (200, 141), (180, 132)] if low else [(222, 166), (194, 164), (180, 140)]) + [(174, 100)], 15, False)
        s.shape(self.steel, [(188, 73), (205, 68), (208, 80), (220, 84), (222, 93), (237, 96), (239, 104), (233, 138)] + ([(224, 151), (214, 142), (207, 146), (203, 133), (186, 125)] if low else [(218, 157), (198, 156), (187, 136)]) + [(182, 101)], 4, False)
        s.shape(self.shell, [(191, 77), (202, 74), (205, 84), (217, 88), (219, 97), (234, 100), (235, 104), (229, 136)] + ([(221, 145), (214, 137), (208, 140), (205, 127), (190, 120)] if low else [(216, 153), (200, 152), (190, 134)]) + [(186, 102)], 12, False, .02)
        s.shape(self.ink, [(193, 84), (203, 83), (206, 90), (216, 93), (217, 96), (191, 98)], 2, False, shadow=0)
        if not low: s.shape(self.ink, [(189, 128), (232, 124), (230, 134), (191, 138)], 1, False, shadow=0)
        for x in range(212 if low else 190, 226, 11): s.shape(self.flat[3], [(x, 137 - (x - 190) * .09), (x + 5, 128 - (x - 190) * .09), (x + 10, 127.5 - (x - 190) * .09), (x + 5, 136.5 - (x - 190) * .09)], 1, False, shadow=0)
        lines = [[(211, 76), (205, 92), (212, 104), (204, 116)], [(212, 104), (226, 110), (236, 106)]] + ([[(204, 116), (194, 122)], [(204, 116), (216, 124), (213, 138)], [(226, 110), (230, 122)], [(194, 98), (199, 110), (190, 116)]] if low else [])
        for l in lines: s.light([(x + 1, y + 1) for x, y in l], "f8fcfa"); s.light(l, "05070a")
        if low: self.crack(lines[:4], False)

    def shield_far(self):
        s = self.s; s.xf = self.body
        s.shape(self.farshell, [(98, 74), (118, 66), (136, 74), (138, 96), (128, 116), (108, 118), (96, 102)], 11, False); s.shape(self.ink, [(103, 82), (128, 79), (129, 88), (103, 91)], 1, False, shadow=0)
        for p in ((104, 77), (128, 73), (110, 111), (127, 108)): s.light([p], "cfe2df")

    # --- Light and sparks, over the shaded sprite ------------------------------
    def over(self, img):
        p = self.p; px = img.load(); rng = random.Random(4)
        def put(x, y, c, a=255):
            x, y = round(x), round(y)
            if 0 <= x < W and 0 <= y < H:
                old = px[x, y]; c = rgb(c)
                if old[3]: c = tuple(round(o + (n - o) * a / 255) for o, n in zip(old, c)); a = 255
                px[x, y] = c + (a,)
        def halo(x, y, reach, power, inner=.35):
            for j in range(int(y - reach), int(y + reach)):
                for i in range(int(x - reach), int(x + reach)):
                    d = hypot(i - x, j - y) / reach
                    if inner < d < 1 and 0 <= i < W and 0 <= j < H and px[i, j][3]: put(i, j, "ff4f7d", int(int((1 - d) * 8) / 4 * power))
        if p["live"]:
            halo(*self.body(CHEST), 44 + 26 * p["open"], 26 + 50 * p["open"], .55)
            if p["charge"]:
                x, y = self.muzzle; halo(x, y, 16 + 12 * p["charge"], 40, 0)
                for k in range(8 + p["charge"] * 5): a = rng.uniform(1.6, 4.7); d = rng.uniform(5, 9 + 6 * p["charge"]); put(x + cos(a) * d, y + sin(a) * d, PINK[rng.choice((3, 4, 5))])
            if p["blast"]:
                x, y = self.muzzle
                for r, c in ((26, 2), (22, 3), (16, 4), (10, 5)):
                    r *= 1 if p["blast"] > 1 else .62
                    for j in range(int(-r), int(r) + 1):
                        for i in range(int(-r * 1.5), 5):
                            spike = 1 + .35 * abs(sin(3 * (j / r) * pi + .4))
                            if (i / (r * 1.1 * spike)) ** 2 + (j / r) ** 2 <= 1: put(x + i, y + j, PINK[c])
        if p["slam"]:
            fx, _ = self.body(self.p["ram"][1])
            for k in range(46):
                side = rng.choice((-1, 1)); d = rng.uniform(18, 34 + 22 * p["slam"]); h = rng.uniform(0, 1) * (30 - d * .3) * (1.2 if p["slam"] == 1 else .7); n = rng.choice((2, 2, 3))
                for u in range(n):
                    for v in range(n): put(fx + side * d + u, H - 2 - h - v, PINK[rng.choice((3, 4, 5))] if k % 2 else ("829da0", "cfe2df", "506a71")[k % 3])
        for k in range(26 if p["sparks"] else 0):
            a = rng.uniform(0, 2 * pi); d = rng.uniform(20, 34) + p["sparks"] * 10; x, y = self.body(CHEST)
            for u in range(2): put(x + 12 + cos(a) * d * 1.4 + u, y + sin(a) * d, ("ffc24a", "ff9ab0", "fff0f3")[k % 3])
        return img

    def draw(self):
        self.halo(); self.cannon(); self.leg((148, 200), 134, pi, True); self.shield_far(); self.torso(); self.leg((186, 198), 200, 0, False)
        self.head(); self.ribs(); self.ram(); self.shield_near()
        return self.over(self.s.image(rim="4f8f9c"))


def walk(i, n, **more):
    a = i * 2 * pi / n
    pose = dict(walk=a, dy=1.6 * sin(2 * a), tilt=1.1 * sin(a), heat=.4 + .4 * sin(a), head=sin(a), cannon=((88, 128 + 2 * sin(a)), 24 + 3 * cos(a)), ram=((213 + cos(a), 156), (184 - 5 * cos(a), 196 + 2 * sin(a)), 14 - 5 * cos(a)))
    pose.update(more); return Warden(**pose)


# Barrel level with the high lane (about 67 px over the deck) when it fires.
CANNON = [dict(cannon=((92, 150), 10), dy=12, tilt=-1, charge=1), dict(cannon=((94, 166), 0), dy=31, tilt=-3, charge=3, heat=.9, splay=.2), dict(cannon=((104, 166), 0), dy=31, tilt=3, blast=2, heat=1, splay=.2), dict(cannon=((100, 166), 0), dy=31, tilt=1, blast=1, heat=.7, splay=.2)]
RAM = [dict(ram=((222, 90), (200, 48), 190), dy=2, tilt=4), dict(ram=((222, 74), (186, 34), 204), dy=-3, tilt=8, heat=.9, head=3), dict(ram=((150, 150), (104, 200), 14), dy=26, tilt=-12, slam=1, heat=1, splay=.3, head=4), dict(ram=((152, 154), (105, 202), 12), dy=26, tilt=-11, slam=2, heat=.8, splay=.3, head=4)]
LOW = dict(dy=56, tilt=-4, stride=0, splay=.42, head=4, cannon=((92, 128), -14), ram=((226, 142), (232, 176), -8))
OPEN = [dict(heat=.6), dict(heat=.8, open=.5), dict(heat=.6, open=1.), dict(heat=1., open=1.)]
DOWN = dict(live=0, broken=2, dy=58, stride=0, splay=.5, head=13)


def main():
    rows = []
    for broken in (0, 1):
        rows += [[walk(i, 6, broken=broken) for i in range(6)], [walk(0, 4, stride=6, broken=broken, **q) for q in CANNON], [walk(0, 4, stride=6, broken=broken, **q) for q in RAM], [Warden(broken=broken * 2, **LOW, **q) for q in OPEN]]
        if not broken: rows.append([Warden(tilt=-9, cannon=((90, 132), -26), ram=((222, 150), (214, 182), 20), sparks=1, **DOWN), Warden(**{**DOWN, "dy": 62, "head": 18}, tilt=-17, cannon=((94, 124), -34), ram=((220, 146), (206, 180), 26), sparks=2)])
    for worn in (1, 2):  # The shield with one plate of armor gone, and with two
        rows += [[walk(i, 6, worn=worn) for i in range(6)], [walk(0, 4, stride=6, worn=worn, **q) for q in CANNON], [walk(0, 4, stride=6, worn=worn, **q) for q in RAM], [Warden(worn=worn, **LOW, **q) for q in OPEN]]
    boss_sheet("warden_mk5", [[c.draw() for c in row] for row in rows], (W, H), "#16242a")


if __name__ == "__main__": main()
