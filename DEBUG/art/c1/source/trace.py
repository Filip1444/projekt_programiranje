"""TRACE, the hunter: Governor of Movement, first of HEXA's six sides.

Built from the things that stop people moving: turnstile arms for claws and
ribs, barrier booms for forearms, a permit stamp on its flank. No eyes, only
one six-sided scanner. Six hexagon plates ride its spine.
Rebuild: py DEBUG/art/c1/source/trace.py
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[3] / "art/global/source"))
from math import cos, sin, pi, radians, hypot
from pathlib import Path
import random
from PIL import Image
import forge
from forge import Sprite, rgb

W, H = 224, 144
forge.W, forge.H, forge.OX, forge.OY = W, H, 0, 0
forge.FLAT = False  # Full round shading, like all of the Governors.
forge.BULGE = .4
ROOT = Path(__file__).resolve().parents[3]
OUT = ROOT / "art/c1/bosses"
GAME = ROOT.parent / "NECESSARY/c1/assets/bosses"
CENTRE = (112, 72)
MOVES = [("hover", 6, 9), ("charge", 4, 12), ("strike", 4, 9), ("crash", 4, 9), ("down", 2, 5),
         ("high", 6, 9), ("low", 6, 9), ("aim", 4, 8), ("fall", 8, 5)]
COLUMNS = 8


def turn(p, about, deg):
    a = radians(deg); x, y = p[0] - about[0], p[1] - about[1]
    return about[0] + x * cos(a) - y * sin(a), about[1] + x * sin(a) + y * cos(a)


def hexagon(x, y, r, tilt=0., squash=1.):
    return [turn((x + r * squash * cos(k * pi / 3), y + r * sin(k * pi / 3)), (x, y), tilt) for k in range(6)]


class Trace:
    def __init__(self, **pose):
        self.p = dict(dx=0, dy=0, tilt=0, stretch=1., head=0, jaw=0, flame=0, scan=0., live=1, spread=0,
                      near=((104, 106), (140, 118), 0, .35), far=((126, 100), (160, 106), -8, .35), loose=0, sparks=0, tail=0, leg=0, bare=0, beam=0.)
        self.p.update(pose)
        s = self.s = Sprite(); s.pose = {}
        self.steel = s.material("0c0f1c", "1b2135", "303a54", "4e5d7b", "7f92ad", "bccbd6")
        self.plum = s.material("150b20", "2d173b", "4b2859", "71417c", "a266a0", "d79ac0")
        self.dark = s.material("080a13", "10131f", "1b2030", "2c3347")
        self.amber = s.material("6b3512", "b4661a", "eba02e", "ffd05c", "fff0a8")
        self.ink = s.material("120d18", "1c1522", "2a2030")
        self.back = s.material("0a0c18", "131828", "20273b", "313b53")
        self.hot, self.glow, self.core = ("ff3566", "ff7f9a", "ffe3e0") if self.p["live"] else ("4a1f35", "5d2a40", "6a3a4a")

    def body(self, p):
        q = (CENTRE[0] + (p[0] - CENTRE[0]) * self.p["stretch"], p[1])
        x, y = turn(q, CENTRE, self.p["tilt"]); return x + self.p["dx"], y + self.p["dy"]

    def head(self, p): return self.body(turn(p, (146, 62), self.p["head"]))
    def jaw(self, p): return self.head(turn(p, (156, 73), self.p["jaw"]))
    def tail(self, p): return self.body(turn(p, (66, 66), self.p["tail"]))

    def boom(self, a, b, r0, r1, back):
        """A barrier boom: striped arm with a pale upper edge."""
        s = self.s; dx, dy = b[0] - a[0], b[1] - a[1]; n = hypot(dx, dy); ux, uy = dx / n, dy / n
        at = lambda t, v: (a[0] + ux * n * t - uy * v * (r0 + (r1 - r0) * t), a[1] + uy * n * t + ux * v * (r0 + (r1 - r0) * t))
        s.shape(self.back if back else self.amber, [at(0, -1), at(1, -1), at(1, 1), at(0, 1)], 2.2, False)
        for k in range(4):
            t = .06 + k * .25
            s.shape(self.ink, [at(t, -1), at(t + .11, -1), at(min(1, t + .19), 1), at(t + .08, 1)], 2, False, shadow=0)
        if back:
            for k in range(3): s.light([at(.22 + k * .25, -.3), at(.28 + k * .25, .5)], "7a4a1e")

    def arm(self, shoulder, elbow, wrist, angle, grip, back=False):
        """Folding arm that ends in a turnstile: a hub with three grabbing bars."""
        s = self.s; s.xf = self.body
        metal = self.back if back else self.steel
        s.limb(metal, [shoulder + (6.5,), ((shoulder[0] + elbow[0]) / 2, (shoulder[1] + elbow[1]) / 2, 4.6), elbow + (4.2,)])
        s.limb(self.dark, [turn((shoulder[0], shoulder[1] - 3), shoulder, 0) + (1.4,), (elbow[0] + 2, elbow[1] - 5, 1.4)], shadow=0) if not back else None
        self.boom(elbow, wrist, 4.4, 3.4, back)
        s.limb(metal, [elbow + (5.2,), (elbow[0] + .1, elbow[1], 5.2)])
        if not back: s.shape(self.amber, hexagon(elbow[0], elbow[1], 2.4), 1.5, False)
        for bend in (-1, 0, 1):  # Upper, middle and lower bars of the turnstile.
            root = angle + bend * (22 + 55 * grip)
            mid = turn((wrist[0] + 13, wrist[1]), wrist, root)
            tip = turn((mid[0] + 14, mid[1]), mid, root - bend * (58 - 18 * grip) + (12 if bend == 0 else 0))
            s.limb(metal, [wrist + (3.2,), mid + (2.7,), tip + (.7,)], .06)
            if not back: s.light([mid], self.glow)
        s.shape(metal, hexagon(wrist[0], wrist[1], 6.2, 15), 2.5, False)
        s.light([wrist, (wrist[0] + 1, wrist[1])], self.hot if not back else "7a2544")

    def draw(self):
        s, p = self.s, self.p
        self.arm((132, 78), *p["far"], back=True)
        self.leg(back=True); self.thruster(); self.neck(); self.plates(); self.torso(); self.leg(); self.skull()
        self.arm((120, 84), *p["near"])
        s.shape(self.plum, hexagon(120, 83, 11, 0), 4, False); s.shape(self.steel, hexagon(120, 83, 6.4, 0), 3, False)
        s.light([(119, 83), (121, 83)], self.hot)
        img = s.image(rim="8a4a86")
        return self.sparks(self.flame(img))

    def thruster(self):
        s = self.s; s.xf = self.tail
        for k, (x, r) in enumerate(((66, 11), (56, 9), (47, 7.6))):  # Overlapping armour rings.
            s.limb(self.dark, [(x + 5, 67, r * .7), (x - 5, 67, r * .6)])
            s.shape(self.steel, [(x + 6, 67 - r), (x - 3, 66 - r * .9), (x - 6, 67), (x - 3, 68 + r * .9), (x + 5, 67 + r)], 5, False)
        s.shape(self.plum, [(62, 57), (47, 50), (36, 50), (42, 57), (50, 61)], 3, False)   # One heat vane.
        s.shape(self.dark, [(43, 59), (33, 57), (30, 67), (33, 77), (43, 75)], 4, False)
        s.light([(33, 60), (31, 67), (33, 74)], self.glow)

    def torso(self):
        s = self.s; s.xf = self.body; k = self.p["loose"]
        # Greyhound body: lean waist, deep chest.
        s.shape(self.dark, [(62, 58), (90, 53), (122, 49), (148, 54), (152, 68), (142, 88), (124, 96), (106, 89), (86, 78), (64, 76)], 11)
        for i in range(5):  # Turnstile bars for ribs, lit from inside.
            x = 84 + i * 8
            s.light([(x - 1, 79 + i * 2), (x + 3, 72)], self.hot if i % 2 else "8f2347")
            s.limb(self.steel, [(x + 5, 66, 2.2), (x + 2, 76 + i, 2), (x - 3, 81 + i * 2.4, 1.3)], -.05)
        s.shape(self.steel, [(60, 57), (84, 52), (104, 50), (108, 60), (98, 70), (78, 72), (62, 74)], 7, bias=-.02)
        s.shape(self.plum, [(100, 50), (124, 45), (146, 50), (155, 60), (148, 72), (130, 79), (110, 73), (102, 62)], 9)
        s.shape(self.steel, [(138, 74), (150, 70), (149, 82), (137, 93), (128, 93)], 5, False)  # Chest keel.
        s.seam([(112, 71), (128, 75), (146, 69)], -1); s.seam([(104, 52), (107, 62), (112, 72)], -2); s.seam([(84, 53), (88, 61), (84, 71)], -2)
        # Permit stamp: a hexagon with a bar through it.
        s.seam([(110, 48), (113, 60), (120, 73)], -1); s.seam([(144, 50), (141, 62), (146, 70)], -1)
        for r in (9, 8): h = hexagon(128, 60, r, 0); s.light(h + h[:1], self.hot if r == 9 else "8f2347")
        s.light([(123, 63), (133, 57)], self.glow); s.light([(123, 62), (133, 56)], self.hot)
        for x in (90, 95, 100): s.light([(x - 2, 66), (x + 2, 57)], "b4661a"); s.light([(x - 1, 66), (x + 3, 57)], "eba02e")

    def plates(self):
        """Six overlapping plates along the spine, one for each of HEXA's sides."""
        s = self.s; s.xf = self.body; k = self.p["loose"]
        if self.p["bare"]:  # Torn off: the spine underneath, with six empty clamps.
            s.limb(self.dark, [(66, 58, 4), (96, 52, 5), (126, 48, 5), (146, 53, 4)])
            for x, y in ((70, 55), (82, 52), (95, 49), (110, 47), (126, 45), (140, 48)): s.shape(self.steel, [(x - 3, y + 2), (x - 2, y - 5), (x + 2, y - 5), (x + 3, y + 2)], 1.5, False)
            return
        s.light([(66, 55), (94, 49), (128, 44), (148, 50)], self.hot)
        for i, (x, y, r) in enumerate(((68, 55, 8), (80, 52, 10), (94, 49, 12), (110, 46, 13.5), (127, 45, 13), (141, 49, 10.5))):
            away = k * (7 + 2 * abs(i - 2.5)); ox, oy = (i - 2.5) * k * 3, -away - self.p["spread"] * (1.5 + (i % 2))
            tilt = -14 + i * 4 + k * (11 if i % 2 else -15)
            s.shape(self.steel if i % 2 else self.plum, hexagon(x + ox, y + oy, r, tilt + 30), 4.5, False, .04)
            h = hexagon(x + ox, y + oy, r * .6, tilt + 30); s.seam(h + h[:1], -2)

    def neck(self):
        s = self.s; s.xf = self.body
        s.limb(self.dark, [(136, 64, 12), (148, 62, 9.5), (160, 61, 8)])
        for x in (149, 153, 157): s.seam([(x, 53), (x + 2, 71)], 1)

    def leg(self, back=False):
        """Hind legs trail behind, folded like a hound's in mid-leap."""
        s = self.s; s.xf = self.body; o = -7 if back else 0; m = self.back if back else self.steel; q = self.p["leg"]
        hip = (78 - o, 71); knee = (72 - o * 2 + q, 91 - o * .6); hock = (52 - o * 2.4 + q * (-1 if o == 0 else 1), 93 - o + q * .5); toe = (38 - o * 2.6 - q * 2, 103 - o * .9 + q)
        s.limb(m, [knee + (3.6,), hock + (2.6,)]); s.limb(self.back if back else self.plum, [hip + (9,), ((hip[0] + knee[0]) / 2 + 1, 82 + o * .4, 6.8), knee + (3.8,)])
        s.limb(m, [hock + (2.8,), ((hock[0] + toe[0]) / 2, (hock[1] + toe[1]) / 2 - 1, 2.2), toe + (1.2,)])
        if not back: s.shape(self.amber, hexagon(*knee, 2.4), 1.5, False); s.light([hock], self.glow)

    def skull(self):
        s = self.s; s.xf = self.jaw; k = self.p["scan"]
        s.shape(self.steel, [(155, 70), (168, 74), (183, 76), (187, 79), (180, 83), (164, 81), (154, 76)], 3.5, False, -.05)
        for x in (168, 174, 180): s.shape(self.amber, [(x, 76), (x + 3, 76.5), (x + 3, 72.5)], 1, False, .1)
        s.xf = self.head
        if self.p["jaw"] > 8: s.light([(160, 73), (180, 74)], self.hot); s.light([(162, 72), (176, 73)], self.glow)
        s.shape(self.back, [(166, 48), (158, 36), (149, 28), (151, 41), (156, 52)], 2, False)  # Swept ears.
        s.shape(self.steel, [(146, 60), (150, 51), (160, 47), (174, 51), (187, 53), (188, 72), (172, 74), (155, 73), (147, 68)], 8)
        s.shape(self.plum, [(148, 58), (152, 50), (161, 47), (173, 51), (185, 53.5), (184, 57.5), (170, 58), (158, 63)], 4, False)
        s.shape(self.plum, [(163, 50), (153, 38), (141, 28), (143, 41), (148, 53), (155, 56)], 3, False, .05); s.seam([(156, 52), (150, 43), (146, 35)], -2)
        s.seam([(152, 71), (170, 70), (186, 69)], -1); s.light([(161, 47), (173, 51), (182, 53)], "d79ac0")
        for x in (160, 165, 170): s.light([(x, 68), (x + 3, 63)], "eba02e")
        # The muzzle is one six-sided scanner, turned a little towards us.
        ring = lambda r: hexagon(188, 62.5, r, 0, .62)
        s.shape(self.dark, [(181, 51.5), (189, 50.5), (195, 62.5), (189, 75), (181, 74)], 3, False)
        s.shape(self.steel, ring(13), 2.5, False, .05); s.shape(self.ink, ring(9.6), 1, False, shadow=0)
        h = ring(9.6); s.light(h + h[:1], self.hot)
        if self.p["beam"]:  # Wide open, to take a picture.
            for r_, c in ((8.4, self.hot), (6.2, self.glow), (3.8 * self.p["beam"], self.core)):
                for step in range(int(r_ * 2)): h = ring(r_ - step / 2); s.light(h + h[:1], c)
        elif self.p["live"]:
            y = 62.5 + 5 * k; w = 5 - abs(k) * 2
            s.light([(188 - w, y), (188 + w, y)], self.core)
            for d in (-1, 1): s.light([(188 - w + 1, y + d), (188 + w - 1, y + d)], self.hot)

    def flame(self, img):
        n = self.p["flame"]
        if n <= 0: return img
        layer = Image.new("RGBA", img.size)
        for reach, half, colour, alpha in ((1, 7.5, "a01f5c", 150), (.78, 5.6, "ff3566", 230), (.52, 3.8, "ff9a6a", 255), (.3, 2.2, "fff0d0", 255)):
            for i in range(int(n * reach) + 1):
                t = i / max(1, n * reach); r = half * (1 - t) ** .7 * (1 + .12 * sin(i * 1.3 + n))
                for j in range(-int(r), int(r) + 1):
                    x, y = self.tail((33 - i, 67 + j)); x, y = round(x), round(y)
                    if 0 <= x < W and 0 <= y < H: layer.putpixel((x, y), rgb(colour) + (alpha,))
        layer.alpha_composite(img); return layer

    def sparks(self, img):
        n = self.p["sparks"]
        if not n: return img
        rng = random.Random(9); ox, oy = self.head((199, 64))
        for i in range(26):
            a = rng.uniform(1.9, 4.6); d = rng.uniform(5, 16) * n; size = 2 if i % 3 == 0 and n < 3 else 1
            for k in range(3 if n < 3 else 1):
                x, y = ox + cos(a) * (d - k * 2), oy + sin(a) * (d - k * 2) + n * n * 1.4
                for u in range(size):
                    for v in range(size):
                        q = (round(x) + u, round(y) + v)
                        if 1 <= q[0] < W - 1 and 1 <= q[1] < H - 1: img.putpixel(q, rgb(("fff0a8", "ffb03a", "ff5a5a")[min(2, k + (n > 2))]) + (255,))
        return img


def frames(move):
    if move == "hover":
        for i in range(6):
            a = i * pi / 3
            yield Trace(dy=2 * sin(a), tilt=-1.5 * sin(a), head=3 * cos(a), tail=3 * sin(a - 1), leg=1.5 * sin(a - 1), jaw=2 + 2 * sin(a), flame=(17, 22, 18, 23, 19, 21)[i], scan=sin(a),
                        near=((103 + 1.5 * cos(a), 107 + sin(a)), (139 + 3 * cos(a), 117 + 2.5 * sin(a)), 6 * sin(a + .6), .35 + .12 * sin(a)),
                        far=((127, 101), (161 - 3 * cos(a), 107 - 2 * sin(a)), -8 - 5 * sin(a), .4 - .12 * sin(a)))
    elif move == "charge":
        for i in range(4):
            a = i * pi / 2
            yield Trace(dx=0, dy=sin(a), tilt=2, stretch=1.05, head=-5 + cos(a), jaw=19 + 3 * sin(a), tail=2 * sin(a - 1), leg=5 + sin(a), flame=(30, 26, 31, 27)[i], scan=(-.8, 0, .8, 0)[i], spread=1,
                        near=((122, 111 + sin(a)), (158, 107 + 2 * sin(a)), -6 + 3 * cos(a), .85), far=((140, 96), (172, 90 - 2 * sin(a)), -20 - 3 * cos(a), .85))
    elif move == "strike":
        far = ((127, 101), (158, 108), -4, .3)
        for near, dx, tilt, jaw, flame in ((((90, 104), (76, 116), 52, .1), -5, -5, 6, 12), (((132, 106), (168, 100), -8, 1.), 3, 3, 16, 30),
                                          (((142, 101), (182, 93), -10, .75), 6, 4, 18, 26), (((112, 109), (148, 113), -2, .1), 2, 0, 6, 18)):
            yield Trace(dx=dx, tilt=tilt, head=-tilt, jaw=jaw, flame=flame, near=near, far=far, scan=0, stretch=1.02, tail=-tilt)
    elif move == "crash":
        for i, (dx, tilt, head, stretch, loose) in enumerate(((3, 3, 11, .94, .25), (-3, -7, -13, .95, .9), (-6, -12, -17, .98, 1.5), (-5, -8, -8, 1, 1.9))):
            yield Trace(dx=dx, dy=i * .7, tilt=tilt, head=head, stretch=stretch, loose=loose, jaw=12 + i * 4, flame=(10, 5, 9, 3)[i], sparks=i + 1, scan=(-1, 1, -.5, .6)[i], tail=(-6, 8, 13, 9)[i],
                        near=((102 - i * 2, 105), (134 - i * 3, 114 + i * 2), 15 + i * 14, .9 - i * .12), far=((126, 101), (158 - i * 2, 100 + i * 3), -25 + i * 14, .9 - i * .1))
    elif move == "high":  # The claw goes up over its head, waits there, and comes across.
        far = ((128, 101), (160, 107), -6, .3)
        for near, dx, tilt, jaw, flame in ((((98, 84), (96, 54), -70, .5), -2, -3, 5, 16), (((94, 66), (106, 36), -52, 1.), -5, -7, 8, 13), (((93, 64), (104, 33), -56, 1.), -6, -8, 9, 11),
                                          (((132, 70), (166, 76), 4, 1.), 4, 3, 16, 30), (((142, 82), (182, 87), 6, .7), 7, 4, 18, 26), (((116, 104), (152, 108), 2, .2), 2, 0, 6, 18)):
            yield Trace(dx=dx, tilt=tilt, head=-tilt, jaw=jaw, flame=flame, near=near, far=far, stretch=1.02, tail=-tilt)
    elif move == "low":  # The claw is dragged along the roof behind it, and swept through.
        far = ((126, 96), (156, 92), -24, .3)
        for near, dx, tilt, jaw, flame in ((((98, 104), (82, 112), 120, .4), -2, 3, 5, 16), (((90, 104), (66, 118), 158, .8), -4, 6, 8, 13), (((89, 104), (63, 118), 162, .8), -5, 6, 9, 11),
                                          (((132, 108), (164, 115), 2, .7), 4, 3, 16, 30), (((142, 109), (182, 115), 0, .6), 7, 3, 18, 26), (((114, 108), (150, 114), 0, .2), 2, 0, 6, 18)):
            yield Trace(dx=dx, tilt=tilt, head=-tilt, jaw=jaw, flame=flame, near=near, far=far, stretch=1.02, tail=-tilt)
    elif move == "aim":
        for i in range(4):
            a = i * pi / 2
            yield Trace(dy=sin(a), tilt=-2, head=4 + 2 * cos(a), jaw=0, flame=(12, 14, 11, 15)[i], beam=(.5, .8, 1., .8)[i], tail=2 * sin(a),
                        near=((102, 104), (128, 100), -46, .1), far=((126, 98), (150, 98), -40, .1))
    elif move == "fall":
        reach = dict(near=((146, 92), (190, 88), 0, 1.), far=((128, 104), (150, 116), 40, .3))
        down = dict(bare=1, dy=17, tilt=5, tail=8, leg=-9, stretch=1.02)
        yield Trace(dx=3, tilt=5, head=14, stretch=.93, loose=.7, jaw=16, flame=8, sparks=2, near=((104, 106), (130, 118), 40, .9), far=((128, 100), (158, 98), -30, .9))
        yield Trace(dx=-6, dy=-3, tilt=-13, head=-16, loose=2.6, jaw=24, flame=5, sparks=3, scan=1, tail=14, near=((98, 102), (118, 86), -50, 1.), far=((128, 96), (152, 78), -50, 1.))
        yield Trace(bare=1, dx=4, tilt=3, head=-4, jaw=20, flame=30, scan=0, stretch=1.05, **reach)
        yield Trace(bare=1, dx=7, dy=2, tilt=6, head=-5, jaw=8, flame=9, scan=.4, stretch=1.05, near=((146, 94), (188, 92), 4, .05), far=reach["far"])
        yield Trace(bare=1, dx=2, dy=8, tilt=17, head=8, jaw=14, flame=3, scan=-.6, tail=-14, near=((134, 100), (166, 98), 12, .1), far=((116, 98), (94, 108), 150, .2))
        yield Trace(dx=2, head=12, jaw=16, sparks=2, scan=.6, **{**down, "tilt": 9}, near=((146, 92), (180, 90), 2, .4), far=((112, 94), (88, 99), 172, .3))
        yield Trace(head=4, jaw=10, scan=0, **down, near=((146, 95), (180, 97), 2, .2), far=((112, 94), (88, 100), 174, .1))
        yield Trace(live=0, head=9, jaw=17, **{**down, "dy": 18}, near=((146, 95), (179, 98), 4, .05), far=((112, 94), (88, 100), 174, .05))
    else:
        for i in range(2):
            yield Trace(live=0, dy=-3 - i * 6, tilt=22 + i * 9, head=17 + i * 5, jaw=22 - i * 4, loose=1.1 + i * .2, tail=-16 - i * 5, leg=-6, stretch=.95,
                        near=((101, 104), (116 + i * 4, 115 - i * 3), 52 - i * 14, .1), far=((128, 102), (145, 106), 40, .1))


def dusk(w, h):
    out = Image.new("RGBA", (w, h)); a, b, c = rgb("17102e"), rgb("51244f"), rgb("b0533f")
    for y in range(h):
        t = (y // 6 * 6) / h; u, v, k = (a, b, t / .6) if t < .6 else (b, c, (t - .6) / .4)
        out.paste(tuple(int(m + (n - m) * k) for m, n in zip(u, v)) + (255,), (0, y, w, y + 1))
    return out


def main():
    OUT.mkdir(exist_ok=True); GAME.mkdir(parents=True, exist_ok=True)
    sheet = Image.new("RGBA", (W * COLUMNS, H * len(MOVES))); film, waits = [], []; first = None
    for row, (name, count, fps) in enumerate(MOVES):
        cells = [t.draw() for t in frames(name)]; assert len(cells) == count
        first = first or cells[0]
        if name in ("low", "fall"): print(name, "lowest pixel", [cell.getbbox()[3] for cell in cells])
        for i, cell in enumerate(cells): sheet.paste(cell, (i * W, row * H))
        for cell in cells * {"hover": 3, "charge": 4, "strike": 2, "crash": 1, "down": 3, "high": 2, "low": 2, "aim": 3, "fall": 1}[name]:
            view = dusk(W, H); view.alpha_composite(cell); film.append(view.convert("RGB").resize((W * 2, H * 2), 0)); waits.append(1000 // fps)
    sheet.save(GAME / "trace.png")
    film[0].save(OUT / "trace.gif", save_all=True, append_images=film[1:], duration=waits, loop=0)
    vesper = Image.open(ROOT / "art/global/vesper/standing.png").convert("RGBA"); vesper = vesper.crop(vesper.getbbox())
    view = dusk(330, 160); view.alpha_composite(first, (4, 4)); view.alpha_composite(vesper, (262, 150 - vesper.height))
    view.resize((990, 480), 0).save(OUT / "trace.png")


if __name__ == "__main__":
    main()
