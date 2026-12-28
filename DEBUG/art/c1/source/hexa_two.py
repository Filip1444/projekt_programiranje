"""HEXA's second form. The heap has watched six runners and copies all of them at
once: a giant built from its tiles, with the blank mask for a head, a trailing
scarf and five stolen colours running through it. The hands are separate, so
the game can swing them across the roof.
Rebuild: py DEBUG/art/c1/source/hexa_two.py
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[3] / "art/global/source"))
from math import cos, exp, hypot, pi, sin
import random
from PIL import Image
import hexa
from hexa import CORE, GLOW, H, HOT, Part, W, dead, hexagon, ring
from artkit import ROOT, CHAPTER, pose_sheet
import forge
forge.FLAT, forge.BULGE = True, 0.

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


def frame(beat=0., lean=0., roll=0., heave=0.):
    """How the figure stands: a function that bends a point of it. Leaning grows from the waist up, a roll lifts
    the near shoulder, a heave lifts both, and what hangs below the waist swings after the rest."""
    def bend(x, y):
        k = max(0., (330 - y) / 180); u = max(0., (y - 240) / 60)
        return (x + lean * 19 * k + (x - 184) * .028 * sin(beat) * k + (sin(beat - u) + sin(u) - .9 * lean) * 7 * u,
                y + roll * (x - 184) * .17 * min(1, k) - heave * 15 * k - 5 * sin(beat) * min(1.2, k))
    return bend


def body(i, beat=0., lean=0., opened=0., crack=0, live=1., spread=0., fall=0., flare=0., roll=0., heave=0., nod=0.):
    s = Part(); s.xf = lambda p: p; bend = frame(beat, lean, roll, heave)
    # Scarf of loose tiles, then the arc of shards behind the head.
    root = bend(224, 146)
    for k in range(9):
        x, y = root[0] + k * (14 - lean * 1.6), root[1] - k * 2 + 12 * sin(beat - k * .75) * (k / 6) + lean * k * 2.2 + fall * fall * (260 + k * 10)
        if y < H - 6: s.shape(s.red if live and k % 3 == 0 else s.plum, hexagon(x, min(y, H - 12), 13 - k * .8, .3 * k + .25 * sin(beat - k * .75)), 3.5, False)
    neck = bend(158, 130); head = (neck[0] - 8 + lean * 8 + nod * 60, neck[1] - 42 + abs(nod) * 14 + fall * 246)
    for k in range(6):
        a = -pi * .98 + k * pi * .194 + .10 * sin(beat) + nod * .8; far = 66 + 4 * sin(beat + k) + spread * 26
        x, y = head[0] + far * cos(a), max(11, min(H - 12, head[1] + far * sin(a) + fall * 90 * (k % 3)))
        s.shape(s.iron, hexagon(x, y, 9.5, a), 3, False); s.light(ring(hexagon(x, y, 5, a)), (VEINS + [HOT])[k] if live else "2a2450")
    for n, (x, y, r, k) in enumerate(TILES):
        d = max(1, hypot(x - CHEST[0], y - CHEST[1])); pulse = max(0., sin(beat - d / 34)) ** 3 * live * (0 if fall or i is None else 1); bx, by = bend(x, y)
        px = bx + (x - CHEST[0]) / d * (spread * (12 + 34 * k)); py = by + (y - CHEST[1]) / d * (spread * (10 + 28 * k))
        if fall: t = max(0, fall - .25 * k); py = min(py + 560 * t * t, H - 8 - 34 * k * max(0, 1 - abs(x - 184) / 150)); px += (x - 184) * .3 * t
        edge = abs(x - 184) > (70 if y > 178 else 58)
        mat = s.red if live and k < .05 + .16 * flare else (s.iron if edge and k > .45 else (s.plum if k < .42 else s.tile))
        tilt = .06 * sin(beat + k * 6) - .06 * sin(k * 6) + (k - .5) * (spread * 1.6 + fall * 3) + roll * .12
        s.shape(mat, hexagon(px, py, r, tilt), 4.5, False); s.seam(ring(hexagon(px, py, r * .62, tilt)), -1)
        if pulse > .55: s.light(ring(hexagon(px, py, r * .84, tilt)), "ff5c80" if pulse > .85 else "b02a54")
        if live and .45 < k < .56 and not fall:
            for row in (-3, 1, 5): w = 3 + (n + row + i) % 6; s.light([(px - 5, py + row), (px - 5 + w, py + row)], "b02a54")
    if not fall:
        # The stolen colours run from the core to the shoulders, neck and hands.
        for k, (c, path) in enumerate(zip(VEINS, (((150, 200), (112, 190), (74, 172), (56, 186)), ((158, 192), (128, 160), (96, 150)), ((172, 188), (168, 160), (156, 140)), ((188, 192), (216, 162), (258, 154)), ((196, 202), (240, 194), (286, 176), (304, 192))))):
            pts = [bend(x, y) for x, y in path]
            for off in (0, 1): s.light([(x, y + off) for x, y in pts], c if live else "2a2450")
    cx, cy = bend(*CHEST); cy += fall * 130
    s.shape(s.iron, hexagon(cx, cy, 45), 7, False); s.shape(s.ink, hexagon(cx, cy, 36), 5, False)
    if opened > .15 and live:
        for r, m in ((31 * opened, s.red),): s.shape(m, hexagon(cx, cy, r), 8, False, .15)
        for r, c in ((22, GLOW), (15, CORE), (14, CORE), (9, HOT), (4, CORE), (3, CORE), (2, CORE)): s.light(ring(hexagon(cx, cy, r * opened)), c)
    for k in range(6):  # Six shutters that slide apart, turning a little as they go.
        a = k * pi / 3 + pi / 6 + .5 * opened * (1 - min(1, opened)); out = 26 * opened; x, y = cx + (17 + out) * cos(a), cy + (17 + out) * sin(a)
        s.shape(s.pale if k % 2 else s.iron, hexagon(x, y, 13 - 3 * min(1, opened), 0), 3, False, -.08)
    if opened <= .15: s.light(ring(hexagon(cx, cy, 5)), HOT if live else "2a1238")
    foot = bend(170, 150); s.limb(s.ink, [(head[0] + 8, head[1] + 30, 17), (foot[0], min(foot[1] + fall * 230, H - 20), 20)])
    mask(s, *head, -.06 + lean * .12 + nod + .04 * sin(beat) + fall * .8, crack, live)
    return s.image(rim="b02a64" if live else "2a2450")


FRAMES = 20

def build(i):
    """It puts itself together: a core in the air, plates that come in and lock from the chest outwards,
    the stolen colours running out along them, and at last the mask coming down on the neck."""
    b = (i + 1) / FRAMES; rng = random.Random(5); s = Part(); s.xf = lambda p: p; far = 190
    part = lambda from_, long: max(0., min(1., (b - from_) / long)); soft = lambda t: t * t * (3 - 2 * t)
    for k in range(9):
        t = part(.66 + k * .022, .10)
        if t: s.shape(s.red if t < 1 or k % 3 == 0 else s.plum, hexagon(224 + k * 14 + 60 * (1 - t), 146 - k * 2, (13 - k * .8) * (.5 + .5 * t), .3 * k + (1 - t) * 3), 3.5, False)
    head = (150, 88 - 150 * (1 - part(.72, .14)) ** 2)
    for k in range(6):
        t = part(.86, .10); a = -pi * .98 + k * pi * .194
        if t: x, y = head[0] + 66 * t * cos(a), head[1] + 66 * t * sin(a); s.shape(s.iron, hexagon(x, y, 9.5, a), 3, False); s.light(ring(hexagon(x, y, 5, a)), (VEINS + [HOT])[k])
    late = []
    for n, (x, y, r, k) in enumerate(TILES):
        d = max(1, hypot(x - CHEST[0], y - CHEST[1])); lands = .10 + .56 * min(1, d / far) + rng.uniform(-.03, .03); t = part(lands, .13)
        if not t: continue
        e = 1 - (1 - t) ** 3; a = (1 - e) * 1.5; ux, uy = (x - CHEST[0]) / d, (y - CHEST[1]) / d; out = 95 * (1 - e)  # Swings in on an arc
        px, py = x + (ux * cos(a) - uy * sin(a)) * out, y + (ux * sin(a) + uy * cos(a)) * out + 40 * (1 - e); fresh = b - lands - .13
        mat = s.red if t < 1 else s.pale if fresh < .05 else s.red if fresh < .11 or k < .05 else (s.iron if abs(x - 184) > (70 if y > 178 else 58) and k > .45 else (s.plum if k < .42 else s.tile))
        late.append((t, mat, px, py, r * (.55 + .45 * e), (1 - e) * 4 + (k - .5) * .1))
    for t, mat, px, py, r, turn_ in sorted(late, key=lambda q: -q[0]): s.shape(mat, hexagon(px, py, r, turn_), 4.5, False); s.seam(ring(hexagon(px, py, r * .62, turn_)), -1)
    for k, (c, path) in enumerate(zip(VEINS, (((150, 200), (112, 190), (74, 172), (56, 186)), ((158, 192), (128, 160), (96, 150)), ((172, 188), (168, 160), (156, 140)), ((188, 192), (216, 162), (258, 154)), ((196, 202), (240, 194), (286, 176), (304, 192))))):
        t = part(.46 + k * .03, .20) * (len(path) - 1); at = [path[0]]
        for j, (p, q) in enumerate(zip(path, path[1:])):
            u = max(0., min(1., t - j))
            if u: at.append((p[0] + (q[0] - p[0]) * u, p[1] + (q[1] - p[1]) * u))
        if len(at) > 1: [s.light([(x, y + off) for x, y in at], c) for off in (0, 1, 2)[:3 if t < len(path) - 1 else 2]]
    cx, cy = CHEST; grow = soft(part(0, .14)); opened = 1.25 - 1.25 * soft(part(.62, .22)); beat = 1 + .08 * (i % 2)
    s.shape(s.iron, hexagon(cx, cy, 45 * grow), 7, False); s.shape(s.ink, hexagon(cx, cy, 36 * grow), 5, False)
    if opened > .15:
        o = min(1.15, opened) * grow * beat; s.shape(s.red, hexagon(cx, cy, 31 * o), 8, False, .15)
        for r, c in ((22, GLOW), (15, CORE), (14, CORE), (9, HOT), (4, CORE), (3, CORE), (2, CORE)): s.light(ring(hexagon(cx, cy, r * o)), c)
    for k in range(6):
        a = k * pi / 3 + pi / 6 + (1 - grow) * 2; x, y = cx + (17 + 26 * opened) * cos(a) * grow, cy + (17 + 26 * opened) * sin(a) * grow; s.shape(s.pale if k % 2 else s.iron, hexagon(x, y, max(3, (13 - 3 * min(1, opened)) * grow), 0), 3, False, -.08)
    if opened <= .15: s.light(ring(hexagon(cx, cy, 5)), HOT)
    if part(.64, .1): s.limb(s.ink, [(158, 118 + 26 * (1 - part(.64, .1)), 17), (170, 150, 20)])
    if b > .72: mask(s, *head, -.06 - .5 * (1 - part(.72, .16)), 0, b > .93)
    return s.image(rim="b02a64")


def hand(kind):
    """Facing left, 150x130. Palm for the high sweep, fist for the low one, three frames of an idle hand
    whose fingers move one after another, and the half-closed one between them."""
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
        spread, curl = {"palm": (1., 0.), "half": (.62, 1.), "rest0": (.45, .15), "rest1": (.52, .3), "rest2": (.6, .45)}[kind]; step = {"rest1": 1, "rest2": 2}.get(kind, 0)
        for k, dy in enumerate((-40, -15, 11, 36)):
            bow = curl + (.35 * sin(step * 1.6 - k * .9) if step else 0); y = 65 + dy * spread
            mid = (44 + 6 * bow, 65 + dy * spread * 1.15 - 5 * bow); tip = (14 + abs(dy) * .18 + 24 * bow, 65 + dy * spread * 1.2 + 15 * bow)
            s.limb(s.iron, [(66, 65 + dy * .7, 10), mid + (8.4,)]); s.limb(s.pale, [mid + (7.6,), tip + (3.2,)], -.05); s.shape(s.plum, hexagon(*mid, 7), 2.5, False); s.light([(mid[0] - 6, mid[1]), (tip[0] + 5, tip[1])], VEINS[k])
        s.limb(s.iron, [(92, 96, 10), (72, 112 - 4 * curl, 8), (56 + 6 * curl, 120 - 10 * curl, 4)]); s.light([(76, 109 - 4 * curl), (62 + 4 * curl, 117 - 9 * curl)], VEINS[4])
    im = s.image(rim="b02a64"); forge.W, forge.H = old; return im


def poses():
    """The same twelve steps as the first form has, see hexa.py."""
    yield [dict(i=i, beat=i * pi / 6, nod=.05 * sin(i * pi / 6)) for i in range(12)]
    keys = ((.3, .2, .2, .02, .3), (.8, .6, .5, .05, .5), (1.2, 1., .8, .09, .7), (1.5, 1.25, 1., .12, .9), (1.65, 1.35, 1.1, .13, 1.1), (1.7, 1.4, 1.1, .13, 1.3),
            (-1.2, -.9, -.4, -.16, 1.6), (-2.1, -1.5, -.9, -.24, 1.5), (-1.9, -1.35, -.8, -.20, 1.2), (-1.1, -.7, -.4, -.10, .8), (-.3, -.1, 0, 0, .4), (.15, .1, .1, .02, .2))
    yield [dict(i=i, beat=0, lean=l, roll=r, heave=h, nod=n, flare=f) for i, (l, r, h, n, f) in enumerate(keys)]
    yield [dict(i=i, beat=max(0, i - 6) * pi / 3, opened=o, heave=h, nod=n, lean=l, flare=.3) for i, (o, h, n, l) in enumerate(((.1, -.3, -.05, -.2), (.4, 0, 0, 0), (.8, .5, .06, .3), (1.12, .8, .10, .5), (1.05, .7, .09, .45), (.98, .6, .08, .4), (1., .6, .08, .4), (1.05, .65, .08, .4), (1.08, .7, .09, .42), (1.04, .65, .08, .4), (.98, .6, .08, .4), (.96, .58, .08, .4)))]
    keys = ((.8, .9, 1, .15, -.6, -.4, .16), (1.7, .8, 1, .65, -1.1, .2, .34), (2.2, .7, 2, 1.05, -1.3, .6, .44), (2.2, .6, 3, 1.2, -1.1, .6, .40), (1.8, .5, 3, 1.1, -.7, .3, .26), (1.2, .4, 3, .9, -.2, -.2, .06), (.5, .3, 3, .6, .3, -.6, -.12), (-.1, .2, 3, .32, .5, -.7, -.18), (-.4, .12, 2, .12, .4, -.5, -.12), (-.3, .08, 2, -.05, .2, -.2, -.04), (-.1, .05, 2, -.02, .05, 0, .02), (0, .1, 2, .03, 0, 0, 0))
    yield [dict(i=i, beat=0, lean=l, opened=o, crack=c, spread=p, roll=r, heave=h, nod=n) for i, (l, o, c, p, r, h, n) in enumerate(keys)]
    keys = ((.04, .5, 1, .3, 0), (.10, .6, 1, .1, .1), (.18, .4, 1, .3, -.05), (.28, .2, 0, .5, .08), (.40, .1, 0, .4, .1), (.52, 0, 0, .3, .1), (.64, 0, 0, .2, .06), (.76, 0, 0, .1, 0), (.88, 0, 0, 0, 0), (1.02, 0, 0, 0, .05), (.97, 0, 0, 0, -.04), (1., 0, 0, 0, 0))
    yield [dict(i=i, beat=0, lean=l, opened=o, crack=3, live=n, spread=.3, fall=f, nod=q) for i, (f, o, n, l, q) in enumerate(keys)]


def paint(pose): return body(**pose)


def raise_it():
    """hexa_build.png: the twenty frames of build(), five to a row."""
    from multiprocessing import Pool
    with Pool(6) as pool: frames = pool.map(build, range(FRAMES))
    sheet = Image.new("RGBA", (W * 5, H * 4))
    for i, im in enumerate(frames): sheet.paste(im, (i % 5 * W, i // 5 * H))
    sheet.save(CHAPTER / "bosses/hexa_build.png")


if __name__ == "__main__":
    if "build" in sys.argv or len(sys.argv) < 2: raise_it()
    if "build" in sys.argv: sys.exit()
    pose_sheet("hexa_two", list(poses()), (W, H), paint)
    sheet = Image.new("RGBA", (900, 130))
    for k, kind in enumerate(("rest0", "palm", "fist", "rest1", "rest2", "half")): sheet.alpha_composite(hand(kind), (k * 150, 0))
    sheet.save(CHAPTER / "districts/blackout/hands.png")
    view = Image.open(CHAPTER / "bosses/hexa_two.png"); look = Image.new("RGBA", (1440, 1330), "#12142a")
    for k, (x, y) in enumerate(((0, 0), (7, 1), (7, 2), (2, 3))): look.alpha_composite(view.crop((x * W, y * H, x * W + W, y * H + H)), (k * W, 0))
    for k in range(4): look.alpha_composite(view.crop((k * 3 * W, 4 * H, k * 3 * W + W, 5 * H)), (k * W, 410))
    look.alpha_composite(sheet.resize((1350, 195), 0), (40, 950)); look.save(ROOT / "artifacts/hexa_two.png")
