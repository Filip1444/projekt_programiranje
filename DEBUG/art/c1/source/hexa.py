"""HEXA itself: a shifting heap of six-sided tiles around one blank mask.

Six sides stick out of the heap, each a piece of a beaten Governor: TRACE's
claw, GANTRY's boom, REGISTRAR's ring, CRUCIBLE's furnace door, REDACTOR's
roller and WARDEN's ribs. The sides never move inside the cell, so the game can
draw a dead or a glowing one from sides.png exactly over them.
Rebuild: py DEBUG/art/c1/source/hexa.py
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[3] / "art/global/source"))
from math import cos, sin, pi, radians, hypot
import random
from PIL import Image
import forge
from forge import Sprite, rgb
from artkit import CHAPTER, mix, pose_sheet
from hive import Hive, spin, unit

W, H = 360, 400
forge.W, forge.H, forge.OX, forge.OY = W, H, 0, 0
forge.FLAT = False  # Full round shading, like the Governors it is made of.
forge.BULGE = .4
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
        for r, c in ((22, "95194b"), (17, HOT), (12, GLOW), (6, CORE)):
            for y in range(-r, r + 1):
                half = int(min(r * .866, (r - abs(y)) * 1.732))
                if half > 0: s.light([(87 - half, 347 + y), (87 + half, 347 + y)], c)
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
# A hive of solid blocks (hive.py) round a hot heart. Columns stand up behind the mask, roots hang below it,
# and a limb of plates grows out to each of the six pieces.

EGG = (116, 124, 74)
HOLE = 62
FLOOR = H - 8


def dome():
    """Blocks over the front of the egg, like a honeycomb pulled over it. Some stand out, a few are missing."""
    rng = random.Random(7); out = []; step = 31.
    for row in range(-7, 8):
        for col in range(-7, 8):
            x = (col + (row % 2) / 2) * step; y = row * step * .87; d = hypot(x, y)
            if d < HOLE + 8 or d > 215: continue
            t = d / 112; a, b, c = EGG; ux, uy = x / d, y / d; p = (a * sin(min(t, 1.9)) * ux, b * sin(min(t, 1.9)) * uy, c * cos(min(t, 1.9))); k = rng.random()
            if k > .94: continue
            n = (p[0] / a ** 2, p[1] / b ** 2, p[2] / c ** 2); out.append(dict(p=p, n=n, r=17.4 * rng.uniform(.93, 1.05), long=30, k=rng.random(), out=rng.choice((0, 0, 2, 4, 9, 13)), ph=rng.uniform(0, 6.28), roll=pi / 6 + rng.uniform(-.06, .06), d=d))
    return out


def fan(turns, spots, seed):
    """Long columns that all point away from the middle: (angle from straight up, how far out, thickness)."""
    rng = random.Random(seed); return [dict(a=radians(a), far=far, r=r, k=rng.random(), ph=rng.uniform(0, 6.28), z=z) for (a, far, r, z) in spots]


CROWN = fan(0, [(-27, 160, 13, -34), (-13, 176, 15, -26), (2, 184, 17, -20), (15, 171, 15, -28), (28, 154, 12, -36), (-20, 150, 14, -8), (-6, 163, 15, -4), (9, 160, 15, -6), (22, 144, 13, -10),
                (-74, 152, 15, -40), (-60, 164, 12, -44), (-88, 140, 11, -30), (52, 150, 13, -44), (66, 158, 13, -40), (112, 158, 14, -40), (-108, 150, 14, -40), (124, 146, 11, -34)], 3)
ROOTS = fan(180, [(180, 172, 13, -10), (171, 158, 12, -4), (189, 162, 12, -6), (163, 150, 12, -14), (197, 156, 12, -16), (176, 150, 14, 6), (186, 142, 14, 8), (156, 134, 12, -24), (205, 136, 12, -26)], 5)
# Where each piece hangs on, and where its limb leaves the body, from the middle.
LIMBS = [((-92, 4, 10), (-74, 10, 30)), ((-72, -96, 6), (-56, -70, 24)), ((94, -127, 4), (62, -84, 22)), ((104, 2, 8), (84, 2, 28)), ((88, 121, 6), (58, 84, 24)), ((-101, 118, 4), (-66, 84, 24))]


def falls(p, k, fall):
    """Everything comes down, the lower blocks first, and stays lying in a heap."""
    x, y, z = p; t = max(0., fall - (1 - (y + 170) / 340) * .35 * (k + .3)); low = FLOOR - CY - 10 - 74 * k * max(0., 1 - (abs(x) / 185) ** 1.6)
    return (x + x * .30 * t + (k - .5) * 60 * min(1, t * 1.6), min(max(y, y + 620 * t * t), max(low, min(y, low))), z + 40 * (k - .5) * min(1, t)), t


def heap(i, beat=0., flare=0., spread=0., fall=0., live=1., swirl=0., gather=0., whip=0., opened=0., dx=0., drop=0.):
    """swirl turns the blocks round the mask, gather pulls them in, whip throws them to the left, the outer ones last."""
    s = Hive(W, H); lively = live * (1 - min(1, abs(spread)))
    def put(p, n, r, long, mat, k, ph, roll=0., lift=0., mark=0, glow=0., loose=1.):
        x, y, z = p; d = max(1, hypot(x, y)); a = swirl * (1.15 - d / 260) * loose; x, y = (x * cos(a) - y * sin(a)) * (1 - gather * .13 * loose), (x * sin(a) + y * cos(a)) * (1 - gather * .13 * loose)
        n = unit(n); push = spread * (10 + 30 * k) * loose; x += n[0] * push - whip * (.35 + .5 * k) * (.6 + d / 260) * loose + 2 * sin(beat + ph) * loose; y += n[1] * push + 2 * cos(beat + ph) * loose; z += n[2] * push
        if spread or swirl: n = spin(n, (cos(ph), sin(ph), .3), spread * (k - .5) * 1.7 * loose)
        if fall:
            (x, y, z), t = falls((x, y, z), k, fall); n = spin(n, (cos(ph), sin(ph), .5), (k + .4) * 4.2 * min(1.1, t * 1.5)); long = long + (min(long, 26) - long) * min(1, t * 2)
        else: x, y = min(W - CX - r * .8 - 3, max(r * .8 + 3 - CX, x)), min(H - CY - r * .4 - 3, max(r * .4 + 3 - CY, y))  # Nothing is cut off by the edge of its picture.
        s.block((CX + x, CY + y, z), n, r, long, mat if live else "dead", roll, lift, mark if live else min(mark, 1), glow * live)
    if not fall or fall < .4: s.heart((CX, CY, -22), [q * (1 - gather * .1) * (1 - .5 * min(1, max(0, spread))) for q in (96, 104, 62)], min(.62, .25 + .3 * flare + .25 * opened + .12 * sin(beat)) * live)
    for q in CROWN + ROOTS:  # They slide in and out one after the other, like pipes being played.
        pull = 6 * sin(beat + q["ph"]) * lively - min(26 * gather, 26) * (.5 + q["k"]) * (1 if gather > 0 else .35) + 9 * min(1, flare) * q["k"]; far = q["far"] + pull; ax = (sin(q["a"]), -cos(q["a"]), .30)
        put((sin(q["a"]) * far, -cos(q["a"]) * far, q["z"] + 26), ax, q["r"], 92, "red" if q["k"] < .16 * flare else ("plum" if q["k"] < .45 else "tile"), q["k"], q["ph"], mark=2 if q["k"] > .55 else 1, loose=.8 if not spread or fall else .35)
    for n, (end, start) in enumerate(LIMBS):  # The far end stays where its piece is.
        for step in range(5):
            t = (step + .35) / 5; bow = sin(t * pi) * 10; p = [a + (b - a) * t for a, b in zip(start, end)]; p[1] -= bow; ax = [b - a for a, b in zip(start, end)]; ax[2] += 16
            put(p, ax, 17 - 4.5 * t, 13, "iron" if step % 2 else "plum", (n * 3 + step * 7) % 10 / 10, n + step, mark=1, loose=1 - t if not fall else 1, glow=.9)
    for q in dome():
        # A pulse leaves the mask and runs out through the blocks: each one lifts as it goes by.
        pulse = max(0., sin(beat - q["d"] / 26)) ** 3 * lively; hot = q["k"] < .05 + .20 * flare; mat = "red" if hot else ("plum" if q["k"] < .42 else "tile"); mark = 3 if hot else (2 if pulse > .55 or q["k"] > .86 else 1 if q["k"] > .3 else 0)
        put(q["p"], q["n"], q["r"], q["long"], mat, q["k"], q["ph"], q["roll"], q["out"] * (1 + .5 * flare) + pulse * 8 - 3, mark, .75 + .35 * flare + pulse * .5)
    for k in range(12):  # The collar round the mask: twelve plates that lean in, and fold back when it opens.
        a = k * pi / 6 + pi / 12; wide = (HOLE + 7 + 5 * opened + 5 * (k % 2)); ax = (-sin(a) * (.42 - .75 * opened), cos(a) * (.42 - .75 * opened), 1)
        put((sin(a) * wide - 4 + dx * .7, -cos(a) * wide * 1.02 - 14 + drop * .7 * (not fall), 66 - 4 * (k % 2)), ax, 18.5, 34, "iron", (k * 5) % 12 / 12, k, a - pi / 2 + (pi / 6 if k % 2 else 0), mark=2 if k % 2 else 1, glow=1, loose=.3 if not fall else 1)
    return s.image("b02a64" if live else "2a2450", live)


def mask(opened=0., tilt=0., crack=0, drop=0., live=1., dx=0.):
    s = Part(); mx, my = CX - 4 + dx, CY - 14 + drop
    spin = lambda x, y, a, d: (mx + d + x * cos(a) - y * sin(a), my + x * sin(a) + y * cos(a))
    s.shape(s.ink, [(mx + 57 * sin(k * pi / 12), my - 66 * cos(k * pi / 12)) for k in range(24)], 5, False)
    if opened > .1:
        # A shaft of six-sided rings that goes down to the core, brighter the deeper it is.
        for r, c in ((54, "2d0820"), (47, "5c0f36"), (40, "7c1540"), (34, "b3204f")):
            six = hexagon(mx, my, r); wide = 44 * min(1.1, opened)
            for y in range(-r, r + 1):
                half = int(min(wide, r * .866, (r - abs(y)) * 1.732))
                if half > 0: s.light([(mx - half, my + y), (mx + half, my + y)], c if live else ("0d0b12", "131019", "17141f", "1c1826")[(54 - r) // 7])
            if live and wide > r * .866: s.light(ring(hexagon(mx, my, r - 1)), {54: "5c0f36", 47: "95194b", 40: "b3204f", 34: HOT}[r])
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


def frame(sides=None, crack=0, tilt=0., **pose):
    img = heap(**pose); fall, live = pose.get("fall", 0), pose.get("live", 1.)
    for k, image in enumerate(sides or LIVE):
        if fall:
            moved = Image.new("RGBA", (W, H)); d = max(0, fall - .06 * k); box = image.getbbox(); y = min(box[1] + int(560 * d * d), H - (box[3] - box[1]) // 2); moved.paste(image.crop(box), (box[0], y)); image = moved
        img.alpha_composite(image)
    img.alpha_composite(mask(pose.get("opened", 0), tilt, crack, pose.get("drop", 0), live, pose.get("dx", 0))); return img


# --- The moves: twelve frames each. The numbers in blackout.gd count on where a part of one begins. ---

def poses():
    turn_ = [i * pi / 6 for i in range(12)]
    # Hanging there: the pulse goes out twice as slow as the mask nods.
    yield [dict(i=i, beat=a, tilt=.06 * sin(a), dx=4 * sin(a), drop=4 * sin(a) ** 2, swirl=.05 * sin(a)) for i, a in enumerate(turn_)]
    # 0-5 it pulls itself together and winds up, 6-8 lets go to the left, 9-11 swings back.
    keys = ((.1, .05, .1, 2, .05, 0), (.4, .3, .4, 6, .14, 0), (.7, .6, .7, 9, .22, 0), (1., .85, 1., 12, .28, 0), (1.2, 1., 1.15, 13, .30, 0), (1.4, 1.05, 1.2, 13, .31, 0),
            (1.6, -.35, -.5, -20, -.30, 26), (1.5, -.5, -.75, -26, -.34, 34), (1.2, -.4, -.7, -22, -.28, 28), (.8, -.2, -.4, -11, -.13, 13), (.4, .1, -.1, 2, .06, -5), (.2, .05, 0, 1, .02, -2))
    yield [dict(i=i, beat=i * .35, flare=f, gather=g, swirl=s_ * .5, dx=x, tilt=t, whip=w) for i, (f, g, s_, x, t, w) in enumerate(keys)]
    # 0-5 the mask parts, a little too far, and settles. 6-11 is the core beating, and goes round.
    yield [dict(i=i, beat=i * pi / 6, flare=.3 * min(1, o), opened=o, spread=.12 * o, gather=g) for i, (o, g) in enumerate(((.12, .5), (.4, .3), (.8, 0), (1.14, -.3), (1.06, -.1), (.97, 0), (1., 0), (1.06, -.1), (1.1, -.2), (1.05, -.1), (.98, 0), (.95, .05)))]
    # 0-1 the blow lands, 2-5 it is knocked apart, 6-11 the plates are pulled back, past their places, and settle.
    keys = ((.15, .2, 1, .16, 10, 4), (.6, .6, 1, .32, 22, -6), (1.05, .85, 2, .40, 28, -10), (1.25, .8, 3, .30, 24, -4), (1.2, .7, 3, .12, 14, 6), (1., .6, 3, -.10, 4, 12), (.72, .45, 3, -.18, -5, 12), (.42, .3, 3, -.14, -9, 7), (.15, .2, 2, -.04, -6, 2), (-.08, .12, 2, .06, 2, -2), (-.04, .06, 2, .04, 2, 0), (.04, .1, 2, .01, 0, 0))
    yield [dict(i=i, beat=i * .5, spread=p, opened=o, crack=c, tilt=t, dx=x, drop=d, swirl=.35 * p, whip=-10 * max(0, p)) for i, (p, o, c, t, x, d) in enumerate(keys)]
    # It hangs on for a moment, the light goes, and everything comes down and bounces once.
    keys = ((.04, .5, 1, 2, .03), (.10, .6, 1, 0, -.05), (.18, .5, 1, 6, .08), (.28, .4, 0, 14, .13), (.38, .35, 0, 28, .18), (.48, .3, 0, 48, .24), (.58, .28, 0, 72, .30), (.68, .25, 0, 98, .38), (.78, .22, 0, 124, .48), (.88, .2, 0, 138, .58), (.94, .2, 0, 128, .52), (1., .2, 0, 134, .55))
    yield [dict(i=i, beat=1, spread=.25, fall=f, opened=o, crack=3, live=n, drop=d, tilt=t, dead=1) for i, (f, o, n, d, t) in enumerate(keys)]


def paint(pose):
    pose = dict(pose); return frame(sides=DEAD if pose.pop("dead", 0) else None, **pose)


if __name__ == "__main__":
    out = CHAPTER / "districts/blackout"; out.mkdir(parents=True, exist_ok=True)
    # Row 0 alive, row 1 dead, then WARDEN's ribs open.
    sheet = Image.new("RGBA", (W * 7, H * 2))
    for k in range(6): sheet.alpha_composite(LIVE[k], (k * W, 0)); sheet.alpha_composite(DEAD[k], (k * W, H))
    sheet.alpha_composite(side(5, 1.), (6 * W, 0)); sheet.save(out / "sides.png")
    pose_sheet("hexa", list(poses()), (W, H), paint)
