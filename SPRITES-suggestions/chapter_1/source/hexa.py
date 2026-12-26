"""HEXA itself: a shifting heap of six-sided tiles around one blank mask.

Six sides stick out of the heap, each a piece of a beaten Governor: TRACE's
claw, GANTRY's boom, REGISTRAR's ring, CRUCIBLE's furnace door, REDACTOR's
roller and WARDEN's ribs. The sides never move inside the cell, so the game can
draw a dead or a glowing one from sides.png exactly over them.
Rebuild: py SPRITES-suggestions/chapter_1/source/hexa.py
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[2] / "global/source"))
from math import cos, sin, pi, radians, hypot
import random
from PIL import Image
import forge
from forge import Sprite, rgb
from artkit import CHAPTER, boss_sheet, mix

W, H = 360, 400
forge.W, forge.H, forge.OX, forge.OY = W, H, 0, 0
CX, CY = 188, 205
HOT, GLOW, CORE = "ff3566", "ff86a0", "ffe9ec"


def hexagon(x, y, r, tilt=0.):
    return [(x + r * sin(k * pi / 3 + tilt), y - r * cos(k * pi / 3 + tilt)) for k in range(6)]


def ring(points): return points + points[:1]


class Part(Sprite):
    def __init__(self):
        super().__init__(); self.pose = {}
        m = self.material
        self.back = m("07070f", "0c0c1a", "131327", "1d1c38")
        self.tile = m("0d0c1d", "191732", "29254d", "40386e", "655a98", "a096cc")
        self.plum = m("160a20", "2a1238", "451d52", "662d6f", "96498f", "cf86bd")
        self.red = m("2d0820", "5c0f36", "95194b", "d42c5e", "ff6a88", "ffc4ce")
        self.pale = m("5b5476", "8d86a8", "b9b3cb", "d9d5e2", "eeebf2", "ffffff")
        self.iron = m("0c0f1c", "1b2135", "303a54", "4e5d7b", "7f92ad", "bccbd6")
        self.amber = m("6b3512", "b4661a", "eba02e", "ffd05c", "fff0a8")
        self.rust = m("2a1210", "4f221a", "7f3a24", "b05c34", "d98d56", "f7c794")
        self.ink = m("060509", "0d0b12", "17141f", "262233")
        self.green = m("0b1c18", "14342b", "215244", "357862", "62a688", "a6d8bb")


# --- The six sides ----------------------------------------------------------

def trace(s):
    s.limb(s.iron, [(112, 214, 9), (84, 196, 7), (60, 190, 6)])
    a, b = (62, 190), (36, 236); ux, uy = (b[0] - a[0]) / 53, (b[1] - a[1]) / 53
    at = lambda t, v: (a[0] + ux * 53 * t - uy * v, a[1] + uy * 53 * t + ux * v)
    s.shape(s.amber, [at(0, -7), at(1, -6), at(1, 6), at(0, 7)], 3, False)
    for k in range(4): s.shape(s.ink, [at(.05 + k * .25, -7), at(.17 + k * .25, -7), at(.26 + k * .25, 7), at(.14 + k * .25, 7)], 2, False, shadow=0)
    for mid, tip in (((14, 230), (4, 252)), ((22, 258), (12, 280)), ((44, 262), (40, 286))):
        s.limb(s.iron, [(36, 238, 5), mid + (4.5,), tip + (1,)], .08); s.light([mid], GLOW)
    s.shape(s.iron, hexagon(36, 238, 11), 4, False); s.shape(s.plum, hexagon(62, 190, 11), 4, False); s.light([(35, 238), (37, 238)], HOT)


def gantry(s):
    a, b = (128, 118), (26, 34); n = hypot(b[0] - a[0], b[1] - a[1]); ux, uy = (b[0] - a[0]) / n, (b[1] - a[1]) / n
    at = lambda t, v: (a[0] + ux * n * t - uy * v * (1 - .45 * t), a[1] + uy * n * t + ux * v * (1 - .45 * t))
    for k in range(8):
        t = k / 8; s.limb(s.amber, [at(t, -11) + (1.6,), at(t + .125, 11) + (1.6,)], -.2); s.limb(s.amber, [at(t, 11) + (1.6,), at(t + .125, -11) + (1.6,)], -.1)
    for v in (-11, 11): s.limb(s.amber, [at(0, v) + (3,), at(1, v) + (2.4,)])
    s.shape(s.iron, hexagon(26, 34, 10), 3, False)
    s.light([(26, 42), (26, 74)], "7089a0"); s.light([(29, 42), (29, 74)], "3b4d66")
    s.shape(s.amber, [(17, 72), (38, 72), (38, 84), (17, 84)], 3, False); s.seam([(18, 78), (37, 78)], -2)
    s.limb(s.iron, [(28, 84, 3), (28, 93, 3), (36, 99, 3), (31, 108, 3), (20, 104, 1.6)])


def registrar(s):
    pts = [(282 + 47 * cos(k * pi / 12), 78 + 47 * sin(k * pi / 12)) for k in range(25)]
    s.limb(s.pale, [p + (5,) for p in pts], -.1)
    for k in range(8):
        a = k * pi / 4 + .2; s.limb(s.pale, [(282 + 47 * cos(a), 78 + 47 * sin(a), 8), (282.1 + 47 * cos(a), 78 + 47 * sin(a), 8)])
    s.shape(s.plum, hexagon(282, 78, 17), 5, False); s.light(ring(hexagon(282, 78, 9)), HOT); s.light([(282, 78)], CORE)
    for k in range(3): a = k * 2 * pi / 3 + .5; s.limb(s.iron, [(282 + 16 * cos(a), 78 + 16 * sin(a), 2.4), (282 + 43 * cos(a), 78 + 43 * sin(a), 2)])


def crucible(s):
    s.shape(s.rust, hexagon(314, 206, 43), 9, False); s.shape(s.ink, hexagon(314, 206, 29), 3, False)
    for r, c in ((25, "8a2a12"), (22, "c9481a")): s.light(ring(hexagon(314, 206, r)), c)
    for y in range(-18, 19):
        half = int(min(19, (22 - abs(y)) * 1.75))
        if half > 0: s.light([(314 - half, 206 + y), (314 + half, 206 + y)], ("7a2410", "c9481a", "ff8a2e", "ffd06a")[min(3, max(0, (18 - abs(y)) // 5))])
    for x in (301, 309, 319, 327): s.limb(s.rust, [(x, 184, 2.6), (x, 228, 2.6)], -.15)
    for x, y in hexagon(314, 206, 36): s.shape(s.iron, hexagon(x, y, 4), 2, False)


def redactor(s):
    s.shape(s.pale, [(300, 338), (346, 346), (352, 362), (330, 376), (338, 390), (318, 392), (306, 372), (290, 356)], 4, False, -.12)
    for a, b in (((312, 346), (328, 349)), ((334, 351), (344, 354)), ((312, 360), (322, 364)), ((316, 376), (328, 380))): s.light([a, b], "17141f"); s.light([(a[0], a[1] + 1), (b[0], b[1] + 1)], "17141f")
    s.shape(s.green, [(236, 292), (272, 282), (284, 300), (252, 318)], 5, False)
    s.limb(s.ink, [(276, 326, 33), (276.1, 326, 33)], .04); s.limb(s.green, [(276, 326, 20), (276.1, 326, 20)])
    for k in range(6): a = k * pi / 3; s.limb(s.amber, [(276 + 5 * cos(a), 326 + 5 * sin(a), 2), (276 + 17 * cos(a), 326 + 17 * sin(a), 2)])
    s.shape(s.amber, hexagon(276, 326, 7), 3, False)


def warden(s, opened=0.):
    s.shape(s.iron, [(58, 306), (118, 300), (132, 326), (126, 380), (106, 394), (66, 394), (48, 374), (46, 326)], 9, False)
    s.shape(s.ink, [(64, 316), (112, 314), (118, 334), (112, 376), (70, 378), (58, 366), (56, 332)], 4, False)
    if opened:
        for y in range(-20, 21):
            half = int(min(17, (20 - abs(y)) * 1.75))
            if half > 0: s.light([(87 - half, 347 + y), (87 + half, 347 + y)], ("95194b", HOT, GLOW, CORE)[min(3, max(0, (20 - abs(y)) // 5))])
    else: s.shape(s.red, hexagon(87, 347, 13), 4, False)
    out = 20 * opened
    for k in range(4):
        y = 322 + k * 16
        for d in (-1, 1): s.limb(s.pale, [(87 + d * (34 + out * .4), y - 4, 4), (87 + d * (22 + out), y - 1, 4), (87 + d * (4 + out * 1.4), y + 4, 2.6)], -.08)
    s.limb(s.iron, [(56, 310, 7), (87, 302, 8), (120, 306, 7)])


SIDES = [trace, gantry, registrar, crucible, redactor, warden]


def side(k, *args):
    s = Part(); SIDES[k](s, *args); return s.image(rim="8a4a86")


def dead(image):
    """The same piece with its power gone: dark indigo, flat, still readable as a shape."""
    out = image.copy(); p = out.load()
    for y in range(H):
        for x in range(W):
            r, g, b, a = p[x, y]
            if a: v = (r * 3 + g * 6 + b) / 2550; p[x, y] = mix(rgb("0b0a18"), rgb("4a4470"), min(1, v * 1.1)) + (a,)
    return out


# --- The heap ---------------------------------------------------------------

def lattice(r, wide, tall, seed):
    rng = random.Random(seed); out = []
    for row in range(-7, 8):
        for col in range(-6, 7):
            x = (col + (row % 2) / 2) * r * 1.76; y = row * r * 1.53
            if (abs(x) / wide) ** 2.4 + (abs(y) / tall) ** 2.4 <= 1: out.append((x + rng.uniform(-3, 3), y + rng.uniform(-3, 3), r * rng.uniform(.88, 1.12), rng.uniform(0, 6.28), rng.random()))
    return sorted(out, key=lambda t: -hypot(t[0], t[1]) + t[4] * 40)


BACK, FRONT = lattice(23, 150, 176, 4), lattice(20, 118, 148, 9)


def heap(tiles, i, mats, beat=0., flare=0., spread=0., fall=0., live=1.):
    s = Part()
    for n, (x, y, r, ph, k) in enumerate(tiles):
        d = max(1, hypot(x, y)); ox, oy = 3 * sin(beat + ph), 3 * cos(beat + ph * 2)
        push = spread * (12 + 26 * k); ox += x / d * push - flare * 7 * (1 - k); oy += y / d * push
        tilt = spread * (k - .5) * 1.6 + .05 * sin(beat + ph)
        px, py = CX + x + ox, CY + y + oy
        if fall:
            t = max(0., fall - (y + 170) / 340 * -.0 - (1 - (y + 170) / 340) * .35 * (k + .3)); py = min(py + 620 * t * t, H - 8 - 26 * k * (1 - min(1, abs(x) / 170))); px += x * .35 * t; tilt += (k - .5) * 5 * t
        mat = s.back if mats == "back" else (s.red if k < .07 + .16 * flare and live else (s.plum if k < .42 else s.tile))
        s.shape(mat, hexagon(px, py, r, tilt), 4.5, False, .02 if mats == "back" else 0)
        if mats == "back": continue
        s.seam(ring(hexagon(px, py, r * .66, tilt)), -1)
        if not live: continue
        if k > .72:  # Rows of dashes that keep streaming, like figures nobody can read.
            for row in range(-2, 3):
                a = (n * 5 + row * 3 + i * 2) % 9 - 6; w = 3 + (n + row * 2 + i) % 5; lo, hi = max(-8, a), min(8, a + w)
                if hi > lo: s.light([(px + lo, py + row * 4), (px + hi, py + row * 4)], ("b02a54", "e0406a", "7a2350")[(n + row + i) % 3])
        elif k > .6: s.light(ring(hexagon(px, py, r * .8, tilt)), "a8264f")
        elif k < .07: s.light(ring(hexagon(px, py, r * .34, tilt)), GLOW)
    return s


def streams(img, i, live):
    """Columns of dashes glimpsed between the back tiles."""
    if not live: return
    rng = random.Random(2); p = img.load()
    for _ in range(26):
        x = CX + rng.randrange(-140, 140); y0 = CY + rng.randrange(-160, 120); c = rgb(rng.choice(("6a1d42", "95194b", "4a1a4a")))
        for k in range(12):
            y = y0 + (k * 9 + i * 3) % 108; w = 3 + (k * 7 + x) % 6
            for u in range(w):
                for v in (0, 1):
                    if 0 <= x + u < W and 0 <= y + v < H and p[x + u, y + v][3]: p[x + u, y + v] = c + (255,)


def mask(opened=0., tilt=0., crack=0, drop=0., live=1., dx=0.):
    s = Part(); mx, my = CX - 4 + dx, CY - 14 + drop
    spin = lambda x, y, a, d: (mx + d + x * cos(a) - y * sin(a), my + x * sin(a) + y * cos(a))
    for r, m in ((82, s.ink), (70, s.back)): s.shape(m, hexagon(mx, my, r), 8, False)
    if live: s.light(ring(hexagon(mx, my, 75)), HOT if opened else "95194b")
    if opened > .1:
        for y in range(-46, 47):
            half = int(min(38 * opened, (48 - abs(y)) * 1.7 * opened))
            if half > 0: s.light([(mx - half, my + y), (mx + half, my + y)], ("5c0f36", "95194b", HOT)[min(2, (46 - abs(y)) // 9)] if live else "17141f")
        if live:
            s.shape(s.red, hexagon(mx, my, 27 * min(1, opened + .2)), 7, False, .15)
            for r, c in ((19, GLOW), (14, CORE), (13, CORE), (9, HOT), (4, CORE), (3, CORE), (2, CORE)): s.light(ring(hexagon(mx, my, r * min(1, opened + .2))), c)
    # One blank oval that can part down the middle. Nothing on it: no eyes, no mouth.
    side = [(0, -60), (21, -58), (38, -46), (45, -20), (43, 12), (34, 38), (18, 56), (0, 60)]
    if opened < .1: s.shape(s.pale, [spin(x, y, tilt, 0) for x, y in side + [(-x, y) for x, y in side[-2:0:-1]]], 26, True, -.02)
    for d in (-1, 1):
        a = d * .06 * opened + tilt; off = d * 40 * opened; lift = -d * 7 * opened; at = lambda x, y: spin(d * x, y + lift, a, off)
        if opened >= .1: s.shape(s.pale, [at(x, y) for x, y in side] + [at(-.5, y) for y in (40, 20, 0, -20, -40)], 15, False, .0 if d > 0 else -.08)
        s.seam([at(x, y) for x, y in ((35, -40), (39, -14), (36, 14), (27, 38))], -1); s.seam([at(x, y) for x, y in ((9, 52), (20, 44), (27, 38))], -1)
        if crack:
            for path in (((4, -50), (14, -34), (8, -22), (22, -6)), ((30, -20), (20, 4), (28, 18)), ((3, 20), (14, 30), (10, 46)))[:crack]: s.light([at(x, y) for x, y in path], "2a1238" if not live else "ff4f7d")
    if opened < .1:
        s.seam([spin(0, -60, tilt, 0), spin(0, 60, tilt, 0)], -1)
        h = spin(0, -36, tilt, 0); s.shape(s.plum, hexagon(*h, 9), 2, False); s.light(ring(hexagon(*h, 6)), HOT if live else "2a1238"); s.light([h, (h[0] + 1, h[1])], CORE if live else "17141f")
    return s.image(rim="8a4a86")


LIVE = [side(k) for k in range(6)]
DEAD = [dead(image) for image in LIVE]


def frame(i, beat=0., flare=0., spread=0., fall=0., opened=0., tilt=0., crack=0, live=1., drop=0., sides=None, dx=0.):
    img = heap(BACK, i, "back", beat * .5, 0, spread * .7, fall, live).image(rim="2a1238"); streams(img, i, live and not fall)
    # A thin red edge light separates the heap from the night.
    img.alpha_composite(heap(FRONT, i, "front", beat, flare, spread, fall, live).image(rim="b02a64" if live else "2a2450"))
    for k, image in enumerate(sides or LIVE):
        if fall:
            moved = Image.new("RGBA", (W, H)); d = max(0, fall - .06 * k); box = image.getbbox(); y = min(box[1] + int(560 * d * d), H - (box[3] - box[1]) // 2); moved.paste(image.crop(box), (box[0], y)); image = moved
        img.alpha_composite(image)
    img.alpha_composite(mask(opened, tilt, crack, drop, live, dx)); return img


def rows():
    yield [frame(i, i * pi / 3, tilt=.035 * sin(i * pi / 3)) for i in range(6)]
    yield [frame(i, i * .5, flare=f, tilt=t, dx=x) for i, (f, t, x) in enumerate(((.5, -.08, 4), (1, -.14, 8), (1.4, .1, -12), (.6, .04, -5)))]
    yield [frame(i, i * 1.2, flare=.3 * o, opened=o, spread=.1 * o) for i, o in enumerate((.35, .8, 1, .92))]
    yield [frame(i, i * .9, spread=p, opened=o, crack=c, tilt=t) for i, (p, o, c, t) in enumerate(((.3, .3, 1, .1), (1, .7, 2, -.12), (.7, .45, 3, .08), (.3, .15, 2, .03)))]
    yield [frame(i, 1, spread=.25, fall=f, opened=o, crack=3, live=n, drop=d, tilt=t, sides=DEAD) for i, (f, o, n, d, t) in enumerate(((.12, .5, 1, 4, .06), (.4, .3, 0, 26, .14), (.66, .25, 0, 80, .3), (.95, .2, 0, 134, .55)))]


if __name__ == "__main__":
    out = CHAPTER / "districts/blackout"; out.mkdir(parents=True, exist_ok=True)
    # Row 0 alive, row 1 dead, then WARDEN's ribs open.
    sheet = Image.new("RGBA", (W * 7, H * 2))
    for k in range(6): sheet.alpha_composite(LIVE[k], (k * W, 0)); sheet.alpha_composite(DEAD[k], (k * W, H))
    sheet.alpha_composite(side(5, 1.), (6 * W, 0)); sheet.save(out / "sides.png")
    boss_sheet("hexa", list(rows()), (W, H))
