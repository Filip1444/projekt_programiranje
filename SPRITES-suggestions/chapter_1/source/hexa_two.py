"""HEXA's second form. The heap has watched six runners and copies all of them at
once: a giant built from its tiles, with the blank mask for a head, a trailing
scarf and five stolen colours running through it. The hands are separate, so
the game can swing them across the roof.
Rebuild: py SPRITES-suggestions/chapter_1/source/hexa_two.py
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[2] / "global/source"))
from math import cos, exp, hypot, pi, sin
import random
from PIL import Image
import hexa
from hexa import CORE, GLOW, H, HOT, Part, W, dead, hexagon, ring
from artkit import ROOT, CHAPTER, boss_sheet
import forge

VEINS = ["ff7a66", "f6b73c", "d58bff", "ff8a2e", "4fd3cc"]
CHEST = (172, 218)


def inside(x, y):
    """Outline of the figure: sloping shoulders, deep chest, a waist that frays."""
    if y < 128 or y > 392: return False
    if y < 178: half = 40 + (y - 128) * 2.05
    elif y < 250: half = 142 - (y - 178) * .62
    else: half = 97 - (y - 250) * .42
    return abs(x - 184) < half


def tiles():
    rng = random.Random(21); out = []
    r = 17
    for row in range(0, 17):
        for col in range(-6, 14):
            x, y = (col + (row % 2) / 2) * r * 1.74, 128 + row * r * 1.5
            fray = max(0, (y - 320) / 80)
            if inside(x, y) and rng.random() > fray * .55: out.append((x + rng.uniform(-2, 2), y + rng.uniform(-2, 2), r * rng.uniform(.9, 1.12) * (1 - fray * .25), rng.random()))
    return sorted(out, key=lambda t: -abs(t[0] - 172) - abs(t[1] - 215) * .6 + t[3] * 26)


TILES = tiles()


def mask(s, x, y, tilt, crack, live, size=.68):
    at = lambda px, py: (x + (px * cos(tilt) - py * sin(tilt)) * size, y + (px * sin(tilt) + py * cos(tilt)) * size)
    side = [(0, -62), (22, -59), (39, -46), (46, -18), (42, 14), (31, 42), (14, 60), (0, 64)]
    s.shape(s.ink, [at(px * 1.2, py * 1.13) for px, py in side + [(-a, b) for a, b in side[-2:0:-1]]], 8)
    s.shape(s.pale, [at(px, py) for px, py in side + [(-a, b) for a, b in side[-2:0:-1]]], 18, True, -.02)
    s.seam([at(0, -62), at(0, 64)], -1)
    for d in (-1, 1): s.seam([at(d * 35, -40), at(d * 39, -14), at(d * 35, 16), at(d * 24, 40)], -1)
    # Five colours where the first mask was blank: one line for each runner it copied.
    for k, c in enumerate(VEINS): s.light([at(-20 + k * 10, -44 + abs(k - 2) * 4), at(-20 + k * 10, -26 + abs(k - 2) * 2)], c if live else "2a1238")
    for path in (((4, -20), (15, -4), (8, 10), (21, 26)), ((-30, -16), (-18, 6), (-25, 24)), ((2, 24), (-10, 36), (-4, 54)))[:crack]: s.light([at(*p) for p in path], HOT if live else "2a1238")


def body(i, beat=0., lean=0., opened=0., crack=0, live=1., spread=0., fall=0., flare=0.):
    s = Part(); s.xf = lambda p: p
    # Scarf of loose tiles, then the arc of shards behind the head.
    for k in range(9):
        x, y = 224 + k * 14, 146 - k * 2 + 9 * sin(beat - k * .75) * (k / 6) + fall * fall * (260 + k * 10)
        if y < H - 6: s.shape(s.red if live and k % 3 == 0 else s.plum, hexagon(x, min(y, H - 12), 13 - k * .8, .3 * k + beat * .1), 3.5, False)
    head = (150 + lean * 20, 88 + 2 * sin(beat) + fall * 246)
    for k in range(6):
        a = -pi * .98 + k * pi * .194; far = 66 + 3 * sin(beat + k) + spread * 20
        x, y = head[0] + far * cos(a), min(H - 12, head[1] + far * sin(a) + fall * 90 * (k % 3))
        s.shape(s.iron, hexagon(x, y, 9.5, a), 3, False); s.light(ring(hexagon(x, y, 5, a)), (VEINS + [HOT])[k] if live else "2a2450")
    for n, (x, y, r, k) in enumerate(TILES):
        d = max(1, hypot(x - CHEST[0], y - CHEST[1])); breath = 1.6 * sin(beat + (y - 128) / 60)
        px = x + (x - CHEST[0]) / d * spread * (10 + 24 * k) + lean * (330 - y) * .10; py = y + (y - CHEST[1]) / d * spread * (8 + 20 * k) + breath
        if fall: t = max(0, fall - .25 * k); py = min(py + 560 * t * t, H - 8 - 34 * k * max(0, 1 - abs(x - 184) / 150)); px += (x - 184) * .3 * t
        edge = abs(x - 184) > (70 if y > 178 else 58)
        mat = s.red if live and k < .05 + .16 * flare else (s.iron if edge and k > .45 else (s.plum if k < .42 else s.tile))
        s.shape(mat, hexagon(px, py, r, .06 * sin(beat + k * 6) + (k - .5) * (spread + fall * 3)), 4.5, False); s.seam(ring(hexagon(px, py, r * .62)), -1)
        if live and .45 < k < .56 and not fall:
            for row in (-3, 1, 5): w = 3 + (n + row + i) % 5; s.light([(px - 5, py + row), (px - 5 + w, py + row)], "b02a54")
    if not fall:
        # The stolen colours run from the core to the shoulders, neck and hands.
        for k, (c, path) in enumerate(zip(VEINS, (((150, 200), (112, 190), (74, 172), (56, 186)), ((158, 192), (128, 160), (96, 150)), ((172, 188), (168, 160), (156, 140)), ((188, 192), (216, 162), (258, 154)), ((196, 202), (240, 194), (286, 176), (304, 192))))):
            for off in (0, 1): s.light([(x + lean * (330 - y) * .1, y + off + 1.6 * sin(beat + (y - 128) / 60)) for x, y in path], c if live else "2a2450")
    cx, cy = CHEST[0] + lean * 11, CHEST[1] + fall * 130
    s.shape(s.iron, hexagon(cx, cy, 45), 7, False); s.shape(s.ink, hexagon(cx, cy, 36), 5, False)
    if opened > .15 and live:
        for r, m in ((31 * opened, s.red),): s.shape(m, hexagon(cx, cy, r), 8, False, .15)
        for r, c in ((22, GLOW), (15, CORE), (14, CORE), (9, HOT), (4, CORE), (3, CORE), (2, CORE)): s.light(ring(hexagon(cx, cy, r * opened)), c)
    for k in range(6):  # Six shutters that slide apart.
        a = k * pi / 3 + pi / 6; out = 26 * opened; x, y = cx + (17 + out) * cos(a), cy + (17 + out) * sin(a)
        s.shape(s.pale if k % 2 else s.iron, hexagon(x, y, 13 - 3 * opened, 0), 3, False, -.08)
    if opened <= .15: s.light(ring(hexagon(cx, cy, 5)), HOT if live else "2a1238")
    s.limb(s.ink, [(head[0] + 8, head[1] + 30, 17), (170, min(150 + fall * 230, H - 20), 20)])
    mask(s, *head, -.06 + lean * .22 + .03 * sin(beat) + fall * .8, crack, live)
    return s.image(rim="b02a64" if live else "2a2450")


def hand(kind, live=True):
    """Palm for the high sweep, fist for the low one, facing left. 150x130."""
    old = forge.W, forge.H; forge.W, forge.H = 150, 130
    s = Part()
    s.limb(s.tile, [(140, 66, 17), (112, 66, 21)]); s.shape(s.iron, hexagon(122, 66, 25), 5, False); s.light(ring(hexagon(122, 66, 15)), HOT)
    if kind == "fist":
        for k, (x, y) in enumerate(((88, 42), (92, 66), (88, 90))): s.shape(s.plum if k % 2 else s.tile, hexagon(x, y, 21), 6, False)
        for k, y in enumerate((30, 53, 77, 99)):
            s.shape(s.iron, hexagon(66, y, 15, .1), 5, False); s.shape(s.pale, hexagon(47, y + 1, 12.5, .1), 4, False, -.06); s.light([(45, y - 4), (45, y + 6)], VEINS[k])
        s.limb(s.iron, [(94, 104, 10), (70, 113, 9), (52, 110, 7)]); s.light([(66, 112), (56, 111)], VEINS[4])
    else:
        s.shape(s.tile, hexagon(88, 50, 22), 6, False); s.shape(s.plum, hexagon(86, 80, 22), 6, False); s.shape(s.iron, hexagon(70, 64, 19), 5, False); s.light(ring(hexagon(76, 65, 11)), HOT)
        spread = 1. if kind == "palm" else .45
        for k, dy in enumerate((-40, -15, 11, 36)):
            y = 65 + dy * spread; mid = (44, 65 + dy * spread * 1.15); tip = (14 + abs(dy) * .18, 65 + dy * spread * 1.2)
            s.limb(s.iron, [(66, 65 + dy * .7, 10), mid + (8.4,)]); s.limb(s.pale, [mid + (7.6,), tip + (3.2,)], -.05); s.shape(s.plum, hexagon(*mid, 7), 2.5, False); s.light([(mid[0] - 6, mid[1]), (tip[0] + 5, tip[1])], VEINS[k])
        s.limb(s.iron, [(92, 96, 10), (72, 112, 8), (56, 120, 4)]); s.light([(76, 109), (62, 117)], VEINS[4])
    im = s.image(rim="b02a64"); forge.W, forge.H = old; return im


def rows():
    yield [body(i, i * pi / 3) for i in range(6)]                                                                       # stand
    yield [body(i, i * .5, lean=l, flare=f) for i, (l, f) in enumerate(((.3, .4), (.5, .8), (-1., 1.3), (-.4, .5)))]    # attack
    yield [body(i, i * 1.1, opened=o, flare=.3) for i, o in enumerate((.4, .8, 1., .9))]                                # open
    yield [body(i, i * .9, lean=l, opened=o, crack=c, spread=p) for i, (l, o, c, p) in enumerate(((.5, .8, 1, .4), (1., .6, 2, 1.), (.7, .4, 3, .6), (.2, .1, 2, .2)))]   # hurt
    yield [body(i, 1, lean=.2, opened=o, crack=3, live=n, spread=.3, fall=f) for i, (f, o, n) in enumerate(((.12, .5, 1), (.45, .2, 0), (.72, .1, 0), (1., 0, 0)))]        # collapse


if __name__ == "__main__":
    boss_sheet("hexa_two", list(rows()), (W, H))
    sheet = Image.new("RGBA", (450, 130))
    for k, kind in enumerate(("rest", "palm", "fist")): sheet.alpha_composite(hand(kind), (k * 150, 0))
    sheet.save(CHAPTER / "districts/blackout/hands.png")
    view = Image.open(CHAPTER / "bosses/hexa_two.png"); look = Image.new("RGBA", (1440, 1330), "#12142a")
    for k, (x, y) in enumerate(((0, 0), (2, 1), (2, 2), (1, 3))): look.alpha_composite(view.crop((x * W, y * H, x * W + W, y * H + H)), (k * W, 0))
    for k in range(4): look.alpha_composite(view.crop((k * W, 4 * H, k * W + W, 5 * H)), (k * W, 410))
    look.alpha_composite(sheet.resize((1350, 390), 0), (40, 850)); look.save(ROOT / "artifacts/hexa_two.png")
