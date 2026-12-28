"""Skybridge: one fortified bridge in a storm, and a dark district at its far end.

Cold teal-grey and black. White is searchlight, pink is warning lamps and HEXA,
teal light belongs to Parity's memorial lamps.
Rebuild: py DEBUG/art/c1/source/skybridge.py   (--look writes a contact sheet)
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[3] / "art/global/source"))
from artkit import *
import artkit

STORM = ["0a1218", "15242c", "263a43", "3f5962", "6d8a90", "b6cfcf"]
HULL = ["10191f", "1e2d35", "334850", "506a71", "829da0", "cfe2df"]
PALE = ["28303e", "4a5564", "7b8995", "abb9c0", "d8e2e3", "ffffff"]
TEAL = ["06282c", "0c464a", "157072", "22a39c", "55dcc8", "d0fff0"]
RUBBER = ["0b0f14", "141b22", "202a33", "2f3c46", "465661", "667a84"]
BEAM = "dcf2f4"
BLACK = "05090c"


class Art(artkit.Art):
    def save(self, name): super().save("skybridge", name)


def shade(c, d, t): return mix(rgb(c) if isinstance(c, str) else c, rgb(d) if isinstance(d, str) else d, t)


def rivets(a, points, ramp=HULL):
    for x, y in points: a.dot(x, y, ramp[5]); a.dot(x - 1, y + 1, ramp[0])


def hazard(a, x, y, w, h, step=14, c=None):
    """Warning stripes, leaning right."""
    a.rect(x, y, w, h, INK)
    for j in range(h):
        for i in range(w):
            if (i + j) % step < step // 2: a.dot(x + i, y + j, (c or GOLD)[4 if j == 0 else 3])


# --- Backdrops, drawn at half size -----------------------------------------

def bank(a, seed, y, tone, lit, count, big=(10, 26), flash=()):
    """A shelf of storm cloud: rounded tops, a flat torn base, light only where lightning is."""
    rng = random.Random(seed); height = [0.] * 640
    for _ in range(count):
        cx, r = rng.randrange(640), rng.randrange(*big)
        for d in range(-r, r + 1): x = (cx + d) % 640; height[x] = max(height[x], (r * r - d * d) ** .5 * .62)
    for x in range(640):
        near = max([0] + [1 - min(abs(x - fx), 640 - abs(x - fx)) / reach for fx, reach in flash])
        top = round(y - height[x]); foot = round(y + 13 + 3 * sin(x * 2 * pi / 640 * 9) + 2 * sin(x * 2 * pi / 640 * 23))
        for j in range(top, foot):
            t = (j - top) / max(1, foot - top) + (BAYER[j % 4][x % 4] / 16 - .5) * .22
            k = (.62 if t < .1 else .36 if t < .3 else .14 if t < .55 else 0) + near * (.7 if t < .2 else .45 if t < .5 else .2 if t < .75 else 0)
            a.dot(x, j, shade(tone, lit, min(1, round(k * 6) / 6)))


def bolt(a, x, y0, y1, seed, c="f4ffff", rim="8fc6d2"):
    rng = random.Random(seed); y = y0
    while y < y1:
        nx, ny = x + rng.randrange(-6, 7), min(y1, y + rng.randrange(5, 11))
        for d, col, al in ((-1, rim, 130), (1, rim, 130), (0, c, 255)): a.line(x + d, y, nx + d, ny, col, al)
        if rng.random() < .35: a.line(nx, ny, nx + rng.choice((-1, 1)) * rng.randrange(6, 14), ny + rng.randrange(7, 13), rim, 170)
        x, y = nx, ny


def far():
    a = gradient(640, 270, [(0, "060b10"), (.14, "0a141a"), (.28, "122229"), (.40, "1f363e"), (.50, "355059"), (.57, "4b6a70"), (.64, "2a4149"), (.78, "111d23"), (1, "0a1116")]); a.wrap = True
    flash = ((366, 86), (60, 46)); bank(a, 3, 98, "1a2d35", "8fb8bf", 36, (8, 20), flash)
    bolt(a, 366, 94, 141, 5); bolt(a, 58, 98, 138, 11, "cfe8ec", "5f8f9a")
    for r, k in ((70, .10), (42, .16)): a.glow(366, 104, r, "bfe6ea", k)
    bank(a, 8, 72, "101c23", "6b929b", 34, (12, 28), ((366, 100), (60, 40))); bank(a, 21, 42, "0b151b", "38545d", 32, (14, 32), ((366, 60),)); bank(a, 30, 14, "070d12", "22363e", 30, (12, 30))
    rng = random.Random(12)  # Lit city, left and right; between them one district without a single light.
    for x0, x1, tone, edge, lamps in ((470, 830, "1c2f37", "3d5a63", True), (190, 470, "070c10", "070c10", False)):
        x = x0
        while x < x1:
            w = min(rng.choice((9, 13, 17, 22)), x1 - x); mid_ = 1 - abs((x - (x0 + x1) / 2) / ((x1 - x0) / 2)); top = rng.randrange(134, 148) - (0 if lamps else 8) - int(26 * max(0, mid_) ** 1.5 * (1.25 if not lamps else .3))
            a.rect(x, top, w, 270 - top, tone); a.rect(x, top, w, 1, edge); a.rect(x + w - 1, top, 1, 270 - top, edge)
            if not lamps and rng.random() < .5: a.rect(x + w // 2, top - rng.randrange(5, 12), 1, 12, tone)
            if lamps:
                for _ in range(w // 3): a.rect(x + rng.randrange(1, max(2, w - 2)), top + rng.randrange(4, 34), 2, 1, rng.choice(("8fb0b2", "b9cfc6", "6b8c92")), 190)
            x += w
    a.poly([(612, 104), (621, 95), (630, 104), (630, 270), (612, 270)], "20343c"); a.rect(629, 104, 1, 166, "56757c"); a.mark(621, 114, 6, ALARM[2], ALARM[3])
    for y in range(166, 270):  # Black water, and mist lying on it
        t = min(1, (y - 166) / 22)
        for x in range(640):
            v = sin(x * 2 * pi / 640 * 11 + y * .9) + sin(x * 2 * pi / 640 * 29 - y * 1.7)
            a.dot(x, y, shade("17272e", "0a1116", min(1, (y - 166) / 60)) if v < 1.3 else "28424a", int(255 * t) if t < 1 else 255)
    a.save("skybridge", "far"); return a


def cone(a, x, y, deg, length, half, strength=70):
    """Searchlight: soft white wedge, brightest at the lamp."""
    t0 = radians(deg)
    for j in range(max(0, int(y - length)), min(270, int(y + length))):
        for i in range(int(x - length), int(x + length)):
            dx, dy = i - x, j - y; along = dx * cos(t0) - dy * sin(t0)
            if not 0 < along < length: continue
            side = abs(dx * sin(t0) + dy * cos(t0)); w = 2 + along * half
            if side < w:
                k = (1 - along / length) * (1.25 if side < w * .45 else .75) + (BAYER[j % 4][i % 4] / 16 - .5) * .12
                if k > 0: a.dot(i, j, BEAM, int(strength * int(k * 7 + .5) / 7) or 1)


def pylon_tower(a, x, top, w, wall, edge, foot=270):
    """Bridge tower: two battered legs with armored cross beams."""
    for y in range(top, foot):
        s = w / 2 + (y - top) * .05
        for l in (x - s, x + s - 9): a.rect(l, y, 10, 1, wall); a.rect(l, y, 1, 1, shade(wall, BLACK, .5)); a.rect(l + 7, y, 1, 1, shade(wall, edge, .25)); a.rect(l + 9, y, 1, 1, edge)
    for y, h in ((top - 4, 12), (top + 34, 9), (top + 74, 10)):
        s = w / 2 + (y - top) * .05; a.rect(x - s - 2, y, s * 2 + 5, h, shade(wall, BLACK, .15)); a.rect(x - s - 2, y, s * 2 + 5, 1, edge); a.rect(x - s - 2, y + h - 1, s * 2 + 5, 1, shade(wall, BLACK, .55))
        for k in range(int(x - s + 2), int(x + s), 6): a.rect(k, y + 4, 2, 2, shade(wall, BLACK, .5))
    s = w / 2
    for d in (0, 1): a.line(x - s + 10, top + 43 + d, x + s - 8, top + 73 + d, wall); a.line(x + s - 8, top + 43 + d, x - s + 10, top + 73 + d, wall)
    for lx in (x - s + 3, x + s - 5): a.rect(lx, top - 13, 3, 9, wall); a.rect(lx - 1, top - 15, 5, 3, ALARM[3]); a.rect(lx, top - 15, 3, 1, ALARM[5]);


def mid():
    a = Art(640, 270, True); wall, edge = "14232a", "4d6c74"
    for x, deg in ((104, 118), (232, 58), (424, 122), (552, 64)): cone(a, x, 104, deg, 150, .13, 58)
    # Main cables: they hang between towers 320 apart, so the layer tiles.
    for x0 in (168, 488):
        low = {}
        for off, c in ((0, "1d3139"), (1, "10191f"), (-1, "56757c")):
            for d in range(321):
                y = 60 + 74 * (1 - ((d - 160) / 160) ** 2) + off; low[d] = y - off
                a.dot(x0 + d, y, c); a.dot(x0 + d, y + 1, c if off != -1 else "1d3139")
        for d in range(10, 320, 10): a.rect(x0 + d, low[d] + 2, 1, max(0, 140 - low[d]), "20353d")
    for x in (168, 488): pylon_tower(a, x, 62, 44, wall, edge)
    a.rect(0, 139, 640, 12, "15252c"); a.rect(0, 139, 640, 1, "5e8088"); a.rect(0, 141, 640, 1, "0c161b"); a.rect(0, 150, 640, 1, "2f474f")  # Upper deck
    for x in range(0, 640, 16): a.rect(x, 143, 1, 6, "0c161b"); a.rect(x + 7, 145, 3, 1, "7d9ca0" if x % 48 else ALARM[3])
    for x in range(0, 640, 20): a.line(x, 151, x + 10, 166, "15252c"); a.line(x + 10, 166, x + 20, 151, "15252c"); a.line(x + 1, 151, x + 11, 166, "2a4048")
    a.rect(0, 166, 640, 3, "15252c"); a.rect(0, 166, 640, 1, "2f474f")
    for x in (104, 232, 424, 552):  # Searchlight posts on the deck
        a.rect(x - 2, 108, 4, 31, wall); a.rect(x + 1, 108, 1, 31, edge); a.rect(x - 6, 100, 12, 9, "22363e"); a.rect(x - 6, 100, 12, 1, edge); a.rect(x - 4, 99, 8, 3, "f6ffff"); a.glow(x, 101, 12, "f6ffff", .4)
    for x in (24, 330): a.rect(x - 14, 118, 28, 21, "1a2b33"); a.rect(x - 14, 118, 28, 1, edge); a.rect(x + 13, 118, 1, 21, edge); a.mark(x, 128, 6, ALARM[2], ALARM[4])
    for y in range(158, 270): a.rect(0, y, 640, 1, "0a1318", min(235, (y - 158) * 6))
    a.save("mid"); return a


def near():
    a = Art(640, 270, True)
    for i, x in enumerate(range(0, 640, 80)):  # Eight closed gates, eight bays, one wall
        wall = ("0e181d", "0c151a")[i % 2]; edge = "36505a"; top = 146 if i % 4 else 134
        a.rect(x, top, 80, 270 - top, wall); a.rect(x, top, 80, 4, "15242b"); a.rect(x, top, 80, 1, edge)
        for m in range(x + 3, x + 78, 11): a.rect(m, top - 4, 6, 4, "121e24"); a.rect(m, top - 4, 6, 1, edge); a.rect(m + 5, top - 4, 1, 4, edge)  # Parapet
        a.rect(x, top - 6 if i % 4 else top - 12, 13, 270, "101b21"); a.rect(x + 12, top - 5, 1, 270, "22343c"); a.rect(x, top - 6, 1, 270, "070c10"); a.rect(x - 1, top - 7, 15, 2, "1a2b33"); a.rect(x - 1, top - 7, 15, 1, edge)  # Buttress
        a.poly([(x + 24, 270), (x + 24, 180), (x + 31, 172), (x + 62, 172), (x + 69, 180), (x + 69, 270)], "070d11")
        for y in range(176, 270, 7): a.rect(x + 27, y, 40, 5, "0b1418"); a.rect(x + 27, y, 40, 1, "101c22")
        a.rect(x + 45, 172, 2, 98, "060a0d"); a.line(x + 24, 180, x + 31, 172, "1d2d35"); a.rect(x + 31, 171, 31, 1, "1d2d35")
        a.rect(x + 41, 161, 10, 5, "1a2b33"); a.rect(x + 42, 162, 8, 3, ALARM[2 if i % 2 else 1]); a.rect(x + 44, 162, 4, 1, ALARM[4 if i % 2 else 2])
        if i % 2: a.glow(x + 46, 164, 13, ALARM[3], .20)
        if i % 4 == 0:  # Guard room, white slit windows
            for w in (22, 38, 54): a.rect(x + w, 142, 10, 3, "b9d3d4"); a.rect(x + w, 142, 10, 1, "f0ffff"); a.rect(x + w + 4, 142, 1, 3, wall)
        if i % 4 == 2:  # Antenna and coiled wire
            a.rect(x + 50, 116, 2, 27, "15242b"); a.rect(x + 51, 116, 1, 27, edge)
            for y, w in ((120, 9), (126, 13), (132, 7)): a.rect(x + 51 - w // 2, y, w, 1, "2a4048")
            a.rect(x + 50, 114, 2, 2, ALARM[4])
    for x in range(0, 640, 6):  # Razor wire along the top of the lower bays
        if (x // 80) % 4: a.line(x, 141, x + 3, 137, "2a4048"); a.line(x + 3, 137, x + 6, 141, "2a4048")
    a.save("near"); return a


def deep():
    """What shows through a hole in the deck: fog, stays and black water."""
    a = Art(96, 180, True)
    for y in range(180):
        for x in range(96):
            t = max(0, min(1, y / 150 + (BAYER[y % 4][x % 4] / 16 - .5) * .12)); a.dot(x, y, mix(rgb("070c10"), rgb("223a43"), (int(t * 9) / 9) ** 1.6))
    for x in (20, 68): a.rect(x, 0, 6, 156, "0a1216"); a.rect(x + 5, 30, 1, 126, "2b434c")
    a.line(26, 60, 68, 118, "0a1216"); a.line(26, 61, 68, 119, "2b434c")
    for y in range(152, 180):
        for x in range(96):
            v = sin(x * 2 * pi / 96 * 3 + y * .8) + sin(x * 2 * pi / 96 * 7 - y * .5) * .7; a.dot(x, y, "0b151a" if v < .8 else "3d5c65" if v > 1.35 else "1b2e36")
    a.save("deep"); return a


def roof():
    a = Art(96, 200, True)
    for y in range(200):
        for x in range(96):
            t = max(0, min(1, (y - 34) / 166 + (BAYER[y % 4][x % 4] / 16 - .5) * .08)); a.dot(x, y, mix(rgb("0a1217"), rgb("1d333b"), int(t * 9) / 9))
    a.rect(0, 0, 96, 2, "d6eceb"); a.rect(0, 2, 96, 2, "7ea0a5"); a.rect(0, 4, 96, 9, HULL[2])  # Wet steel deck
    for x in range(0, 96, 8): a.line(x, 11, x + 5, 6, HULL[3]); a.line(x + 1, 11, x + 6, 6, HULL[1])
    a.rect(0, 13, 96, 1, HULL[0]); a.rect(0, 14, 96, 18, HULL[2]); a.rect(0, 14, 96, 1, HULL[4]); a.rect(0, 31, 96, 1, HULL[0]); a.rect(0, 32, 96, 2, HULL[3]); a.rect(0, 34, 96, 1, BLACK)
    for x in (0, 48): a.rect(x, 14, 1, 18, HULL[0]); a.rect(x + 47, 14, 1, 18, HULL[3])
    rivets(a, [(x, y) for x in range(5, 96, 12) for y in (17, 28)]); a.rect(12, 21, 24, 5, HULL[1]); a.rect(12, 25, 24, 1, HULL[3])
    a.rect(66, 20, 12, 7, INK); a.rect(68, 21, 8, 4, ALARM[2]); a.rect(70, 21, 5, 2, ALARM[4]); a.glow(72, 23, 11, ALARM[3], .22)  # Deck lamp
    for x, h in ((9, 9), (41, 14), (57, 7), (88, 12)): a.rect(x, 32, 1, h, "5d7d84", 150)  # Runoff
    for x0, y0, x1, y1 in ((4, 34, 48, 100), (92, 34, 48, 100), (48, 110, 4, 176), (48, 110, 92, 176)):
        for d in range(-3, 5): a.line(x0 + d, y0, x1 + d, y1, "182830" if d < 3 else "3d5760")
    for y in (100, 176):
        a.rect(0, y, 96, 10, "1a2b33"); a.rect(0, y, 96, 1, "4d6c74"); a.rect(0, y + 9, 96, 1, "0a1216"); rivets(a, [(x, y + 4) for x in range(8, 96, 16)], STORM)
    a.rect(-6, 34, 12, 166, "15242b"); a.rect(5, 34, 1, 166, "41606a"); a.rect(-6, 34, 1, 166, "070c10")
    a.poly([(38, 92), (59, 92), (66, 105), (59, 118), (38, 118), (31, 105)], "22363e"); a.rect(38, 92, 21, 1, "6d8a90"); a.rect(38, 117, 21, 1, "0a1216"); rivets(a, ((41, 96), (56, 96), (36, 105), (62, 105), (41, 113), (56, 113)), STORM)
    for x in (22, 74): a.rect(x, 34, 2, 166, "0c161b"); a.rect(x + 1, 34, 1, 166, "2b434c")  # Conduits
    a.save("roof"); return a


# --- Things to jump, 48x53 --------------------------------------------------

def block():
    """Concrete barrier block, chipped, with a lifting eye."""
    a = Art(48, 53); a.poly([(9, 8), (39, 8), (42, 30), (47, 44), (47, 53), (1, 53), (1, 44), (6, 30)], HULL[3])
    rng = random.Random(3)
    for y in range(8, 53):
        for x in range(48):
            if a.p[x, y][3] and rng.random() < .07: a.dot(x, y, HULL[2] if rng.random() < .6 else HULL[4])
    a.poly([(9, 8), (14, 8), (11, 30), (6, 44), (6, 53), (1, 53), (1, 44), (6, 30)], HULL[2]); a.poly([(35, 8), (39, 8), (42, 30), (47, 44), (47, 53), (42, 53), (42, 44), (38, 30)], HULL[4])
    a.rect(9, 8, 30, 3, HULL[5]); a.rect(9, 11, 30, 1, HULL[4]); a.rect(2, 44, 44, 1, HULL[4]); a.rect(1, 50, 46, 3, HULL[1])
    for y in range(18, 29):  # Painted band
        for x in range(9, 40):
            if (x + y) % 12 < 6 and a.p[x, y][3]: a.dot(x, y, GOLD[3 if x < 34 else 4])
            elif a.p[x, y][3]: a.dot(x, y, RUBBER[1])
    a.rect(18, 1, 12, 3, HULL[4]); a.rect(18, 1, 3, 8, HULL[3]); a.rect(27, 1, 3, 8, HULL[4]); a.rect(18, 1, 12, 1, HULL[5])
    for p in ([(12, 33), (17, 38), (15, 44), (20, 49)], [(33, 34), (29, 40), (32, 46)]):
        for q, r in zip(p, p[1:]): a.line(*q, *r, HULL[1]); a.line(q[0] + 1, q[1], r[0] + 1, r[1], HULL[4])
    a.poly([(38, 8), (39, 14), (33, 8)], HULL[1]); a.outline(); a.save("block"); return a


def spikes():
    """Steel hedgehog: crossed girders with sharpened ends."""
    a = Art(48, 53); a.rect(3, 48, 42, 5, HULL[1]); a.rect(3, 48, 42, 1, HULL[3])
    def girder(x0, y0, x1, y1, ramp):
        n = hypot(x1 - x0, y1 - y0); ux, uy = (x1 - x0) / n, (y1 - y0) / n; px, py = -uy, ux
        if py > 0: px, py = -px, -py
        for w, t in ((5.5, 0), (4.5, 2)): a.poly([(x0 + px * w, y0 + py * w), (x1 + px * w, y1 + py * w), (x1 + ux * 4, y1 + uy * 4), (x1 - px * w, y1 - py * w), (x0 - px * w, y0 - py * w)], ramp[t] if t else INK)
        for d, t in ((3.4, 5), (2.2, 4), (-1, 1), (-3.4, 1)): a.line(x0 + px * d, y0 + py * d, x1 + px * d, y1 + py * d, ramp[t])
    girder(24, 50, 24, 6, HULL); girder(43, 48, 7, 11, HULL); girder(5, 48, 41, 11, PALE)
    for x, y, s in ((2, 5, -1), (46, 5, 1), (24, 0, 0)):  # Points, warning paint
        a.poly([(x, y), (24 + s * 14 - 5, 12 if s else 8), (24 + s * 14 + 5, 14 if s else 8)], ALARM[3]); a.line(x, y, 24 + s * 15 + 2, 12 if s else 8, ALARM[5])
    a.box(16, 25, 16, 12, HULL, 3); rivets(a, ((19, 28), (28, 28), (19, 34), (28, 34)))
    for x in range(5, 44, 6): a.poly([(x - 2, 52), (x + 1, 44), (x + 4, 52)], HULL[4]); a.line(x + 1, 44, x + 3, 51, HULL[5])
    a.outline(); a.save("spikes"); return a


def crate():
    """Garrison supply case."""
    a = Art(48, 53); a.box(1, 5, 46, 47, STORM, 2); a.rect(2, 6, 44, 2, STORM[4]); a.rect(2, 6, 44, 1, STORM[5]); a.rect(4, 18, 40, 2, INK); a.rect(4, 20, 40, 1, STORM[4])
    for x in (4, 37): a.box(x, 5, 7, 47, HULL, 3); rivets(a, ((x + 3, 10), (x + 3, 27), (x + 3, 46)))
    a.box(18, 13, 12, 11, PALE, 3); a.rect(22, 17, 4, 4, INK)  # One hasp: two of them looked back at you
    for y in range(28, 47, 4): a.rect(13, y, 22, 2, STORM[1]); a.rect(13, y + 2, 22, 1, STORM[3])
    a.rect(17, 30, 14, 14, STORM[1]); a.mark(24, 37, 6, ALARM[3], ALARM[4]); a.rect(14, 1, 20, 3, HULL[3]); a.rect(14, 1, 20, 1, HULL[5]); a.rect(14, 1, 3, 5, HULL[3]); a.rect(31, 1, 3, 5, HULL[4])
    a.rect(3, 50, 42, 2, INK); a.glow(24, 37, 11, ALARM[3], .18); a.outline(); a.save("crate"); return a


def mine():
    """Dropped hexagonal mine: spring legs, contact horns, one red core."""
    a = Art(48, 53)
    for s in (-1, 1):
        for d in range(4): a.line(24 + s * 13, 34 + d, 24 + s * 20, 49 + d // 2, HULL[(1, 3, 4, 2)[d]])
        a.rect(24 + s * 19 - 4, 50, 9, 3, HULL[3]); a.rect(24 + s * 19 - 4, 50, 9, 1, HULL[5])
    for t in range(-60, 61, 30): x, y = 24 + 23 * sin(radians(t)), 27 - 24 * cos(radians(t)); [a.line(24 + d, 27, x + d, y, HULL[4 if d > 0 else 2]) for d in (-1, 0, 1)]; a.disc(x + .5, y + 1.5, 2.6, ALARM, 2, 5)
    a.hexagon(24, 28, 19, INK, HULL[2]); a.hexagon(24, 28, 18, HULL[4]); a.poly([(24, 10), (40, 19), (40, 28), (24, 28)], HULL[3]); a.line(24, 10, 40, 19, HULL[5]); a.line(24, 11, 40, 20, HULL[5]); a.line(8, 37, 24, 46, HULL[1])
    a.hexagon(24, 28, 12, INK, ALARM[0]); a.hexagon(24, 28, 11, ALARM[2]); a.hexagon(24, 28, 7, ALARM[3], ALARM[3]); a.hexagon(24, 28, 3, ALARM[5], ALARM[5]); rivets(a, ((12, 22), (36, 22), (12, 35), (36, 35), (24, 13), (24, 44)))
    a.glow(24, 28, 17, ALARM[3], .28); a.outline(); a.save("mine"); return a


# --- Things to slide under, 94x166 ------------------------------------------

def gate():
    """Portcullis. The game slides it down between the posts of frame.png."""
    a = Art(94, 166)
    for x in (8, 80): a.rect(x, 0, 6, 80, HULL[2]); a.rect(x + 4, 0, 1, 80, HULL[4]); a.rect(x, 0, 1, 80, HULL[0]); [a.rect(x + 1, y, 4, 2, HULL[1]) for y in range(4, 78, 7)]  # Racks
    for y in (14, 44): a.box(8, y, 78, 7, HULL, 2); rivets(a, [(x, y + 3) for x in range(18, 80, 14)])
    for d in range(3): a.line(16, 21 + d, 78, 43 + d, HULL[3 - d]); a.line(78, 21 + d, 16, 43 + d, HULL[3 - d])
    a.box(1, 78, 92, 76, HULL, 1)
    for k, x in enumerate(range(5, 90, 12)): a.box(x, 82, 8, 64, HULL, 2); a.rect(x + 5, 83, 2, 62, HULL[4]); a.rect(x + 6, 83, 1, 62, HULL[5]); a.rect(x + 9, 82, 3, 64, INK)
    for y in (80, 104, 130): a.box(1, y, 92, 9, HULL, 3); rivets(a, [(x, y + 4) for x in range(8, 92, 12)])
    a.rect(30, 97, 34, 36, HULL[2]); a.rect(30, 97, 34, 1, HULL[5]); a.rect(63, 97, 1, 36, HULL[4]); a.rect(30, 132, 34, 1, HULL[0]); a.hexagon(47, 114, 14, INK, INK); a.mark(47, 114, 12, ALARM[3], ALARM[4]); a.hexagon(47, 114, 11, ALARM[2]); a.glow(47, 114, 21, ALARM[3], .22)
    hazard(a, 2, 142, 90, 10); a.rect(1, 152, 92, 2, HULL[4])
    for x in range(2, 90, 13): a.poly([(x, 154), (x + 11, 154), (x + 6, 166), (x + 5, 166)], HULL[3]); a.line(x + 10, 154, x + 6, 164, HULL[5]); a.line(x + 1, 154, x + 5, 164, HULL[1])
    a.outline(); a.save("gate"); return a


def frame():
    """Gate house: two posts, a winch housing, and the pink lock at shooting height."""
    a = Art(146, 240)
    for x in (0, 124):
        a.box(x + 2, 30, 18, 210, HULL, 2); a.rect(x + 14, 32, 3, 206, HULL[3]); a.rect(x + 17, 32, 1, 206, HULL[5]); a.rect(x + 5, 40, 5, 190, HULL[1]); rivets(a, [(x + 12, y) for y in range(46, 230, 18)])
        a.box(x, 226, 22, 14, HULL, 3); hazard(a, x + 2, 230, 18, 6, 10)
    a.box(0, 4, 146, 32, HULL, 2); a.rect(1, 5, 144, 2, HULL[4]); a.rect(1, 5, 144, 1, HULL[5]); a.rect(1, 30, 144, 5, INK); a.box(44, 0, 58, 26, STORM, 3)
    for x in range(48, 98, 7): a.rect(x, 9, 4, 12, INK); a.rect(x + 4, 9, 1, 12, STORM[5])
    for x in (20, 126): a.rect(x - 7, 13, 14, 9, INK); a.rect(x - 5, 14, 10, 6, ALARM[2]); a.rect(x - 3, 14, 6, 3, ALARM[4]); a.glow(x, 17, 16, ALARM[3], .3)
    a.outline(); a.save("frame"); return a


def lock(live):
    a = Art(26, 40); a.box(1, 1, 24, 38, HULL, 3); a.rect(2, 2, 22, 1, HULL[5]); a.rect(4, 5, 18, 26, INK); ramp = ALARM if live else TEAL
    a.hexagon(12, 17, 9, ramp[3], ramp[0]); a.hexagon(12, 17, 8, ramp[2]); a.hexagon(12, 17, 4, ramp[4], ramp[4]); a.dot(12, 17, ramp[5])
    for x in (6, 12, 18): a.rect(x, 33, 3, 3, ramp[3])
    a.glow(12, 17, 14, ramp[3], .3); a.outline(); a.save("lock" if live else "lock_open"); return a


def searchlight():
    """Armored lamp drum on a gantry, looking down the bridge."""
    a = Art(94, 166); a.rect(0, 1, 94, 9, HULL[2]); a.rect(0, 1, 94, 1, HULL[5]); a.rect(0, 2, 94, 1, HULL[4]); a.rect(0, 9, 94, 1, INK); rivets(a, [(x, 5) for x in range(6, 94, 12)])
    for x in (30, 57): a.box(x, 9, 7, 62, HULL, 2); a.rect(x + 5, 10, 1, 60, HULL[4])
    for y in range(12, 64, 18): a.line(37, y, 57, y + 15, HULL[3]); a.line(57, y, 37, y + 15, HULL[2])
    a.box(24, 62, 46, 10, HULL, 3); rivets(a, [(x, 66) for x in range(30, 68, 8)])
    for d in range(6): a.line(26 + d, 70, 4 + d, 104, HULL[(0, 2, 2, 3, 4, 5)[d]]); a.line(67 - d, 70, 89 - d, 104, HULL[(0, 5, 4, 3, 2, 2)[d]])
    for y in range(78, 166):  # Drum
        half = 41 if 86 < y < 158 else 41 - max(86 - y, y - 158) * .9
        for x in range(round(47 - half), round(47 + half)):
            u = (x - 47) / half; t = 1 if u < -.7 else 2 if u < 0 else 3 if u < .5 else 4 if u < .85 else 3; a.dot(x, y, HULL[t if y % 11 else max(0, t - 1)])
    a.disc(47, 122, 38, [INK] * 6); a.disc(47, 122, 37, HULL, 2, 5); a.disc(47, 122, 32, [INK] * 6)
    for r, c in ((31, "4f7780"), (28, "8db5ba"), (23, "c4e2e3"), (16, "eefcfb"), (9, "ffffff")): a.disc(47, 122, r, [c] * 6)
    for d in (-20, -7, 6, 19): a.rect(46 + d, 92, 2, 61, HULL[1]); a.rect(48 + d, 92, 1, 61, HULL[3])
    a.rect(15, 121, 64, 2, HULL[1])
    for x, y in ((14, 92), (80, 92), (14, 152), (80, 152)): a.rect(x - 3, y - 2, 6, 4, ALARM[2]); a.rect(x - 1, y - 2, 3, 2, ALARM[4])
    a.outline(); a.save("searchlight"); return a


def pylon():
    """Lattice power arm, sagging across the deck with live insulators."""
    a = Art(94, 166); a.rect(0, 1, 94, 7, HULL[2]); a.rect(0, 1, 94, 1, HULL[5]); a.rect(0, 7, 94, 1, INK)
    for x in (10, 47, 84): a.rect(x - 1, 8, 3, 74, RUBBER[1]); a.rect(x + 1, 8, 1, 74, RUBBER[4])
    for x in (10, 47, 84):
        for y in range(34, 78, 8): a.rect(x - 6, y, 13, 5, INK); a.rect(x - 5, y, 11, 4, PALE[2]); a.rect(x - 5, y, 11, 1, PALE[4]); a.rect(x + 2, y, 3, 3, PALE[4]); a.rect(x - 5, y + 3, 11, 1, PALE[1])
    a.rect(1, 78, 92, 88, "0b151a")
    for y in (78, 154): a.box(0, y, 94, 12, HULL, 3); a.rect(1, y + 1, 92, 1, HULL[5]); rivets(a, [(x, y + 6) for x in range(6, 92, 10)])
    for x in (0, 42, 84): a.box(x, 78, 10, 88, HULL, 2); a.rect(x + 7, 80, 1, 84, HULL[4])
    for x in (10, 52):
        for d in range(5): a.line(x, 90 + d, x + 31, 149 + d, HULL[(5, 4, 3, 2, 0)[d]]); a.line(x + 31, 90 + d, x, 149 + d, HULL[(4, 3, 2, 1, 0)[d]])
        a.box(x + 9, 114, 14, 14, HULL, 3); rivets(a, ((x + 12, 117), (x + 19, 117), (x + 12, 124), (x + 19, 124)))
    for k, (x, y) in enumerate(((26, 98), (67, 101), (26, 144), (68, 142))):  # Arcs
        for d in range(3): t = d * 7; a.line(x - 9 + t, y + (3 if d % 2 else -2), x - 2 + t, y + (-3 if d % 2 else 3), ALARM[4 if k % 2 else 5])
        a.glow(x, y, 12, ALARM[3], .3)
    hazard(a, 10, 156, 74, 7); a.outline(); a.save("pylon"); return a


# --- Pad, tower, memorial lamp ------------------------------------------------

def spring():
    """The counterweight of a gate, let go: coils under a steel plate."""
    a = Art(150, 64); a.box(3, 54, 144, 10, HULL, 2); rivets(a, [(x, 58) for x in range(10, 144, 14)])
    for cx in (26, 75, 124):
        a.rect(cx - 3, 20, 6, 36, RUBBER[2]); a.rect(cx + 1, 20, 1, 36, RUBBER[5])
        for k, y in enumerate(range(22, 52, 7)):
            for d in range(4): a.line(cx - 15, y + 4 + d, cx + 15, y + d, TEAL[(4, 3, 2, 0)[d]])
            a.rect(cx + 13, y - 1, 4, 6, TEAL[4]); a.rect(cx - 16, y + 3, 4, 6, TEAL[1])
    for x in (46, 95): a.box(x, 22, 9, 34, HULL, 2); a.rect(x + 6, 23, 1, 32, HULL[4]); a.box(x - 2, 40, 13, 5, HULL, 3)
    a.box(1, 12, 148, 10, PALE, 2); a.rect(1, 12, 148, 2, PALE[5]); a.rect(1, 14, 148, 1, PALE[3]); a.rect(1, 21, 148, 1, INK)
    for x in range(8, 146, 22): a.rect(x, 16, 12, 3, TEAL[3]); a.rect(x, 16, 12, 1, TEAL[4])
    a.outline(); a.save("spring"); return a


def turret():
    """Guard turret on an armored mast: twin barrels, no crew."""
    a = Art(70, 230); a.poly([(17, 60), (53, 60), (60, 214), (10, 214)], HULL[2]); a.poly([(43, 60), (53, 60), (60, 214), (47, 214)], HULL[3]); a.poly([(17, 60), (22, 60), (16, 214), (10, 214)], HULL[1])
    a.line(52, 60, 59, 213, HULL[5])
    for y in (78, 118, 158, 194): w = 36 + (y - 60) * .09; a.rect(35 - w / 2 - 1, y, w + 2, 6, HULL[2]); a.rect(35 - w / 2 - 1, y, w + 2, 1, HULL[5]); a.rect(35 - w / 2 - 1, y + 5, w + 2, 1, HULL[0]); rivets(a, [(35 + d, y + 3) for d in (-14, -5, 4, 13)])
    for y in range(90, 116, 5): a.rect(25, y, 18, 3, INK); a.rect(25, y + 3, 18, 1, HULL[4])
    a.rect(23, 128, 24, 26, HULL[1]); a.rect(23, 128, 24, 1, HULL[0]); a.rect(46, 128, 1, 26, HULL[4]); a.mark(35, 141, 9, ALARM[3], ALARM[4]); a.glow(35, 141, 16, ALARM[3], .22)
    for y in range(166, 192, 8): a.rect(28, y, 13, 2, HULL[5]); a.rect(28, y + 2, 13, 1, HULL[0])
    a.box(12, 48, 46, 14, HULL, 3); a.rect(13, 49, 44, 1, HULL[5]); a.rect(14, 57, 42, 3, INK)
    for y in (22, 33): a.rect(0, y, 30, 7, RUBBER[2]); a.rect(0, y, 30, 1, RUBBER[5]); a.rect(0, y + 1, 30, 1, RUBBER[4]); a.rect(0, y - 1, 5, 9, HULL[3]); a.rect(0, y - 1, 5, 1, HULL[5]); a.rect(0, y + 2, 2, 3, ALARM[3])
    a.poly([(18, 46), (14, 28), (21, 12), (50, 8), (66, 18), (68, 38), (58, 48)], HULL[3]); a.poly([(50, 8), (66, 18), (68, 38), (58, 48), (50, 48)], HULL[4]); a.poly([(18, 46), (14, 28), (21, 24), (24, 47)], HULL[1]); a.line(21, 12, 50, 8, HULL[5]); a.line(50, 8, 66, 18, HULL[5]); a.line(21, 13, 50, 9, HULL[5])
    a.hexagon(36, 28, 9, INK, INK); a.hexagon(36, 28, 7, ALARM[3], ALARM[2]); a.hexagon(36, 28, 3, ALARM[5], ALARM[5]); a.glow(36, 28, 15, ALARM[3], .25); rivets(a, ((26, 16), (54, 15), (61, 24), (62, 38), (28, 42), (54, 43)))
    a.rect(58, 0, 2, 16, HULL[4]); a.rect(57, 0, 4, 3, ALARM[4]); a.box(1, 212, 68, 18, HULL, 2); hazard(a, 2, 217, 66, 9)
    a.outline(); a.save("turret"); return a


def lantern(a, cx, cy, r, lit):
    """Six panes in a steel ring, and the light of one courier."""
    ramp = TEAL if lit else STORM
    a.hexagon(cx, cy, r + 3, HULL[1], INK); a.hexagon(cx, cy, r + 2, HULL[4], HULL[3]); a.hexagon(cx, cy, r + 1, HULL[1], HULL[1]); a.hexagon(cx, cy, r, ramp[2 if lit else 1], ramp[2] if lit else STORM[0])
    if lit:
        for q, c in ((.82, 3), (.62, 4), (.38, 5)): a.hexagon(cx, cy, max(1, round(r * q)), TEAL[c], TEAL[c])


def door(lit):
    """Memorial lamp: a gate post cut off and set on a plinth, wings folded round the light on top of it.
    The number of whoever it is for is on the plate, and their strap hangs from it."""
    a = Art(64, 96); ramp = TEAL if lit else STORM
    a.box(6, 87, 52, 9, HULL, 1); a.box(10, 80, 44, 8, HULL, 2); a.box(15, 74, 34, 7, HULL, 3)
    for y, x0, x1 in ((88, 7, 57), (81, 11, 53), (75, 16, 48)): a.rect(x0, y, x1 - x0, 1, HULL[5 if y == 75 else 4])
    rivets(a, ((10, 91), (52, 91), (14, 84), (48, 84)))
    # The post still has the rack of the gate it held.
    a.box(22, 47, 20, 28, HULL, 2); a.rect(23, 48, 3, 26, HULL[1]); a.rect(38, 48, 3, 26, HULL[4])
    for y in range(49, 73, 4): a.rect(20, y, 3, 2, HULL[3]); a.rect(41, y, 3, 2, HULL[4])
    a.rect(26, 52, 12, 18, INK); a.rect(27, 53, 10, 16, ramp[1] if lit else STORM[0]); a.rect(27, 53, 10, 1, ramp[4 if lit else 2])
    for d in range(5): a.rect(33 - d // 2, 55 + d, 2, 1, ramp[5 if lit else 3]); a.rect(31 - d // 2, 61 + d, 2, 1, ramp[5 if lit else 3])  # The broken line
    # Wings, one feather for every bridge they crossed.
    for side in (-1, 1):
        for k, (reach, top, low) in enumerate(((28, 8, 24), (25, 17, 32), (21, 26, 39), (16, 34, 45))):
            X = lambda v: 32 + side * v - (side < 0); tone = PALE[(3, 3, 2, 2)[k] + (side > 0)]
            a.poly([(X(9), low - 6), (X(reach - 5), top + 2), (X(reach), top), (X(reach - 2), top + 7), (X(12), low + 4)], tone); a.line(X(9), low - 6, X(reach), top, PALE[5] if side > 0 or lit else PALE[4]); a.line(X(12), low + 4, X(reach - 2), top + 7, PALE[1])
    lantern(a, 32, 26, 15, lit)
    if lit: a.poly([(32, 13), (37, 25), (32, 38), (27, 25)], TEAL[5]); a.poly([(32, 18), (34, 26), (32, 34), (29, 26)], "ffffff")
    else: a.line(24, 18, 31, 25, STORM[3]); a.line(31, 25, 28, 33, STORM[2]); a.line(31, 25, 38, 28, STORM[2]); a.rect(30, 34, 5, 2, STORM[2])
    a.box(25, 43, 14, 5, HULL, 3); a.rect(26, 44, 12, 1, HULL[5]); a.box(29, 6, 6, 5, HULL, 3)
    # The strap, over the collar and down, with its tag.
    c = CLAY; a.poly([(37, 44), (44, 43), (49, 58), (47, 74), (42, 65)], c[3 if lit else 1]); a.line(44, 43, 49, 58, c[5 if lit else 2]); a.line(49, 58, 47, 73, c[5 if lit else 2]); a.rect(36, 43, 9, 4, c[4 if lit else 2]); a.rect(43, 61, 5, 6, GOLD[4 if lit else 1]); a.rect(44, 63, 3, 1, GOLD[1 if lit else 0])
    if lit: a.glow(32, 26, 44, TEAL[4], .30); a.glow(32, 80, 26, TEAL[3], .22)
    a.outline(); a.save("door_lit" if lit else "door"); return a


def parcel():
    """A courier's winged tag."""
    a = Art(20, 16)
    for k, w in enumerate((8, 7, 5)): a.rect(9 - w, 3 + k * 3, w, 2, TEAL[4 - k]); a.rect(11, 3 + k * 3, w, 2, TEAL[4 - k]); a.rect(9 - w, 3 + k * 3, w, 1, TEAL[5 if k == 0 else 4]); a.rect(11, 3 + k * 3, w, 1, TEAL[5 if k == 0 else 4])
    a.hexagon(9, 8, 5, TEAL[5], TEAL[2]); a.rect(9, 6, 1, 5, TEAL[5]); a.outline(); a.save("parcel"); return a


# --- WARDEN's weapons ---------------------------------------------------------

def bands(d, e):
    """Flat steps of light: white in the middle, dark pink at the edge. None outside."""
    for part, c in ((.26, "ffffff"), (.46, ALARM[5]), (.68, ALARM[4]), (.88, ALARM[3]), (1, ALARM[2])):
        if d <= e * part: return c


def beam():
    """Cannon fire, 96x64 a row: four frames at full strength, then two in which it runs dry.
    beam_head is its rounded front, beam_root the burst it comes out of."""
    a = Art(96, 64 * 6, True)
    for f in range(6):
        for x in range(96):
            p = x // 4 * 4 * 2 * pi / 96; e = (27 + 2.5 * sin(p * 2 + f * pi / 2) + 1.8 * sin(p * 6 - f * pi / 2)) * (1, 1, 1, 1, .55, .2)[f]
            for y in range(64):
                c = bands(abs(y - 31.5), e)
                if c: a.dot(x, f * 64 + y, c)
        if f < 4:
            for k in range(6): a.rect(k * 16 + f * 4, f * 64 + 12 + k % 3 * 19, 10, 2, "ffffff")
    a.save("beam")
    a = Art(64, 64)
    for x in range(64):
        e = 28 * (1 - ((64 - x // 2 * 2) / 64) ** 2.2) ** .5
        for y in range(64):
            c = bands(abs(y - 31.5), e)
            if c: a.dot(x, y, c)
    a.save("beam_head")
    a = Art(72 * 4, 96)
    for f, k in enumerate((1, .9, .6, .3)):  # The muzzle is at (60, 48)
        for y in range(96):
            for x in range(72):
                dx, dy = x + .5 - 58, y - 47.5; t = atan2(dy, dx); r = (39 + 9 * (int((t + pi) / (2 * pi) * 14 + f * .5) % 2)) * k; r *= 1 if dx < 0 else .34
                c = bands(hypot(dx, dy), max(r, .1)) if dx < 0 else bands(hypot(dx * 2.6, dy), max(1, 34 * k))
                if c: a.dot(f * 72 + x, y, c)
    a.save("beam_root"); return a


def wave():
    """Four frames of shockwave along the deck, 96x44 each."""
    a = Art(96, 176, True)
    for f in range(4):
        for x in range(96):
            u = ((x + f * 8) % 32) / 32; crest = 10 + 30 * (u ** 1.8 if u < .8 else (.8 ** 1.8) * (1 - u) / .2)
            for y in range(int(44 - crest), 44): d = (y - 44 + crest) / crest; a.dot(x, f * 44 + y, "ffffff" if d < .10 else ALARM[5] if d < .22 else ALARM[4] if d < .42 else ALARM[3] if d < .72 else ALARM[2])
        for k in range(9): x = (k * 23 + f * 11) % 96; y = 6 + k * 7 % 22; a.box(x, f * 44 + y, 4, 3, HULL, 3)
    a.save("wave"); return a


def pull():
    """Pull beam: hexagons drawn in towards the open ribcage. Scrolled by the game."""
    a = Art(96, 64, True)
    for y in range(3, 61):
        for x in range(96): a.dot(x, y, ALARM[2], 60 if 8 < y < 55 else 110)
    for y in (3, 60): a.rect(0, y, 96, 1, ALARM[4])
    for cx in (24, 72):
        for d, c, al in ((0, ALARM[4], 255), (1, ALARM[3], 235), (2, ALARM[3], 190), (5, ALARM[2], 170)): a.line(cx - 8 + 0 - d, 6, cx + 8 - d, 31, c, al); a.line(cx + 8 - d, 32, cx - 8 - d, 57, c, al)
    a.save("pull"); return a


# --- The shield as a weapon ------------------------------------------------------

DISC, TURNS = 100, 8


def disc():
    """WARDEN's shoulder shield, thrown: eight steps of a full turn, 100x100. The first row is the
    whole plate, the other two are the halves it breaks into. In the middle is what a shot has to hit."""
    plate = [(-24, -46), (12, -49), (32, -36), (40, 0), (32, 34), (6, 48), (-22, 44), (-36, 20), (-38, -14)]
    inner = [(x * .84, y * .86) for x, y in plate]; strip = Image.new("RGBA", (DISC * TURNS, DISC * 3))
    crack = [(-60, -7), (-20, 5), (-6, -5), (10, 7), (24, -4), (60, 6)]
    def clip(pts, row):
        """The part of a shape above or below the crack."""
        if row == 0: return pts
        out = []; side = lambda p: (p[1] < edge(p[0])) == (row == 1)
        for p, q in zip(pts, pts[1:] + pts[:1]):
            for k in range(24):
                m = (p[0] + (q[0] - p[0]) * k / 24, p[1] + (q[1] - p[1]) * k / 24)
                if side(m): out.append(m)
        xs = [x for x, _ in out]; lo, hi = min(xs), max(xs); mid_ = [p for p in crack if lo < p[0] < hi]
        # Follow the crack back from where the outline left it.
        at = max(range(len(out)), key=lambda k: hypot(out[k][0] - out[(k + 1) % len(out)][0], out[k][1] - out[(k + 1) % len(out)][1]))
        tail = sorted(mid_, key=lambda p: p[0], reverse=out[at][0] > out[(at + 1) % len(out)][0]); return out[:at + 1] + tail + out[at + 1:]
    def edge(x):
        for (x0, y0), (x1, y1) in zip(crack, crack[1:]):
            if x0 <= x <= x1: return y0 + (y1 - y0) * (x - x0) / (x1 - x0)
        return 0
    for row in range(3):
        for f in range(TURNS):
            a = Art(DISC, DISC); t = -2 * pi * f / TURNS
            off = (0, 22, -20)[row]; put = lambda pts: [(50 + x * cos(t) - (y + off) * sin(t), 50 + x * sin(t) + (y + off) * cos(t)) for x, y in pts]  # A half turns about its own middle
            reach = 47 if row == 0 else 41
            for k in range(3):  # Streaks of the turn, so that it reads as a wheel
                for step in range(26):
                    g = t + k * 2 * pi / 3 + step * .035
                    for r in (reach, reach + 1): a.dot(50 + r * cos(g), 50 + r * sin(g), PALE[2 + step // 9])
            a.poly(put(clip(plate, row)), PALE[4]); a.poly(put(clip([(x * .93, y * .94) for x, y in plate], row)), PALE[1]); a.poly(put(clip(inner, row)), PALE[3])
            if row != 1: a.poly(put([(-26, 24), (28, 22), (25, 33), (-23, 35)]), INK)
            if row != 1:
                for x in range(-22, 24, 12): a.poly(put([(x, 34), (x + 5, 24), (x + 10, 24), (x + 5, 34)]), ALARM[3])
            if row:  # Gold where it broke
                cut_ = [p for p in crack if -40 < p[0] < 40]; cut_ = [(-36, -1)] + cut_ + [(36, 1)]
                for p, q in zip(cut_, cut_[1:]): (x0, y0), (x1, y1) = put([p, q]); a.line(x0, y0, x1, y1, GOLD[4]); a.line(x0, y0 + 1, x1, y1 + 1, GOLD[3])
            mid2 = put([(0, (0, -22, 14)[row])])[0]; a.hexagon(*mid2, 13, INK, INK); a.hexagon(*mid2, 11, ALARM[3], ALARM[0]); a.hexagon(*mid2, 7, ALARM[4], ALARM[3]); a.hexagon(*mid2, 3, "ffffff", "ffffff")
            a.outline(); strip.paste(a.im, (f * DISC, row * DISC))
    a.im = strip; a.save("disc"); return a


def charge():
    """The clock on WARDEN's chest while its ribs stand open: six bars of a hexagon. Dark, lit, and white hot."""
    strip = Image.new("RGBA", (128 * 3, 128)); r = 58
    pts = [(64 + r * cos(radians(60 * k - 90)), 64 + r * sin(radians(60 * k - 90))) for k in range(7)]
    for n, (edge_, fill, core) in enumerate(((INK, HULL[1], HULL[2]), (INK, ALARM[3], ALARM[4]), (ALARM[3], ALARM[5], "ffffff"))):
        a = Art(128, 128)
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            p = lambda u, v: (x0 + (x1 - x0) * u + (64 - x0 - (x1 - x0) / 2) / r * v, y0 + (y1 - y0) * u + (64 - y0 - (y1 - y0) / 2) / r * v)
            a.poly([p(.05, -2), p(.95, -2), p(.89, 12), p(.11, 12)], edge_); a.poly([p(.09, 0), p(.91, 0), p(.86, 10), p(.14, 10)], fill); a.poly([p(.13, 1), p(.87, 1), p(.84, 5), p(.16, 5)], core)
        strip.paste(a.im, (128 * n, 0))
    a.im = strip; a.save("charge"); return a


def pieces():
    """What comes off WARDEN when it falls: the ring with its keys, the cannon, a bar."""
    a = Art(84, 96)
    for y in range(84):
        for x in range(84):
            d = hypot(x + .5 - 42, y + .5 - 42); t = (atan2(y - 42, x - 42) + 2 * pi) % (2 * pi)
            if 30 <= d <= 37 and not 5.3 < t < 5.9: a.dot(x, y, HULL[5] if d > 35.6 and x > 30 and y < 50 else HULL[4] if d > 32 else HULL[2])
    for x, y in ((8, 52), (24, 72), (62, 70)): a.rect(x, y, 3, 17, GOLD[4]); a.rect(x + 3, y + 14, 5, 3, GOLD[4]); a.rect(x + 3, y + 9, 4, 2, GOLD[3])
    a.outline(); a.save("ring")
    a = Art(104, 48)
    a.poly([(50, 5), (78, 6), (94, 12), (94, 36), (78, 42), (50, 43)], PALE[1]); a.poly([(50, 5), (78, 6), (94, 12), (94, 16), (50, 10)], PALE[3]); a.rect(20, 10, 32, 28, HULL[3]); a.rect(20, 10, 32, 3, HULL[5])
    for x in (24, 33, 42): a.rect(x, 9, 4, 30, HULL[0])
    a.box(5, 6, 15, 36, PALE, 3); a.rect(3, 12, 4, 24, INK); a.rect(4, 17, 2, 14, ALARM[1])
    for x in (60, 68, 76): a.rect(x, 17, 3, 14, ALARM[1])
    a.line(94, 20, 101, 14, GOLD[4]); a.line(94, 28, 102, 33, ALARM[3]); a.outline(); a.save("barrel")
    a = Art(10, 56); a.box(2, 2, 6, 52, PALE, 3); a.rect(2, 2, 6, 3, GOLD[4]); a.outline(); a.save("bar"); return a


def cell():
    """The cell WARDEN drops around a runner, seen from the side: bars behind, a lid, the
    door in front with its locks, and the wall that closes in from behind. The game puts it together."""
    dim = [mix(rgb(c), rgb(BLACK), .42) for c in HULL]; tall = 226
    a = Art(48, tall)  # Bars, a tile
    for x in (6, 30): a.rect(x, 0, 10, tall, INK); a.rect(x + 1, 0, 8, tall, dim[2]); a.rect(x + 5, 0, 2, tall, dim[3]); a.rect(x + 7, 0, 1, tall, dim[4])
    for y in (34, 118, 200): a.rect(0, y, 48, 11, INK); a.rect(0, y + 1, 48, 9, dim[2]); a.rect(0, y + 1, 48, 1, dim[4]); [a.rect(x, y + 4, 3, 3, dim[4]) for x in (10, 34)]
    a.save("cell_bars")
    a = Art(384, 44)  # Lid
    a.box(0, 16, 384, 26, HULL, 2); a.rect(1, 17, 382, 2, HULL[4]); a.rect(1, 17, 382, 1, HULL[5]); hazard(a, 4, 27, 376, 9); a.rect(1, 38, 382, 3, HULL[1])
    for x in (14, 128, 240, 356): a.box(x, 10, 14, 8, HULL, 3)
    a.box(352, 2, 26, 16, HULL, 3); a.disc(365, 9, 6, [INK] * 6); a.disc(365, 9, 5, GOLD, 2, 5); a.disc(365, 9, 2.4, [INK] * 6)  # The eye the chain goes through
    a.outline(); a.save("cell_lid")
    a = Art(40, tall)  # Door, edge on
    a.box(6, 0, 30, tall, HULL, 2); a.rect(29, 1, 4, tall - 2, HULL[3]); a.rect(33, 1, 2, tall - 2, HULL[5]); a.rect(8, 6, 14, tall - 12, HULL[1]); a.rect(8, 6, 1, tall - 12, INK)
    for y in range(12, tall - 8, 22): a.rect(24, y, 3, 3, HULL[5]); a.rect(24, y + 3, 3, 1, INK)
    for y in (0, 78, 150): a.box(3, y, 35, 10, HULL, 3)
    a.box(3, tall - 6, 35, 6, HULL, 3); a.outline(); a.save("cell_door")
    a = Art(56, tall)  # The wall behind, with teeth
    a.box(0, 0, 34, tall, HULL, 1); hazard(a, 4, 4, 10, tall - 8, 14); a.rect(16, 2, 14, tall - 4, HULL[2]); a.rect(27, 2, 3, tall - 4, HULL[4])
    for y in range(4, tall - 16, 24): a.poly([(33, y), (33, y + 19), (54, y + 9)], ALARM[2]); a.poly([(33, y), (33, y + 9), (54, y + 9)], ALARM[4]); a.line(34, y + 1, 53, y + 9, "ffffff"); a.box(29, y - 1, 6, 21, HULL, 3)
    a.outline(); a.save("cell_wall")
    # Locks: waiting, lit, broken. One for the gun, one for the top of a jump.
    for name, h in (("cell_lock", 20), ("cell_lock_tall", 52)):
        strip = Image.new("RGBA", (28 * 3, h))
        for k in range(3):
            a = Art(28, h); a.box(0, 0, 27, h, HULL, 3 if k < 2 else 1); a.rect(1, 1, 25, 1, HULL[5]); a.rect(3, 3, 21, h - 6, INK); mid_ = h // 2; r = 8 if h < 30 else 10; ramp = ALARM if k == 1 else HULL
            if k < 2:
                if h > 30: [a.rect(6, y, 15, 3, ramp[3]) for y in (6, h - 9)]
                a.disc(13, mid_, r, [ramp[1]] * 6); a.hexagon(13, mid_, r - 1, ramp[3], ramp[0]); a.hexagon(13, mid_, r - 3, ramp[4] if k else ramp[2]); a.dot(13, mid_, ramp[5]); a.rect(12, mid_ - 1, 3, 3, ramp[5])
            else:
                for p, q in (((4, 4), (12, mid_)), ((12, mid_), (8, h - 4)), ((22, 5), (15, mid_ + 2)), ((15, mid_ + 2), (21, h - 5))): a.line(*p, *q, TEAL[4])
                a.rect(11, mid_ - 2, 6, 4, TEAL[5])
            strip.paste(a.im, (28 * k, 0))
        a.im = strip; a.save(name)


def contact():
    view = Image.new("RGBA", (1280, 1240), "#1b2a30"); view.alpha_composite(backdrop_check("skybridge"), (0, 0)); x = 4
    im = lambda n: Image.open(CHAPTER / f"districts/skybridge/{n}.png").convert("RGBA")
    big = Image.new("RGBA", (1280, 540))
    for l in ("far", "mid", "near"): big.alpha_composite(im(l).resize((1280, 540), 0))
    view.paste(big, (0, 275))
    for k in range(12): view.alpha_composite(im("roof"), (k * 96, 795))
    view.paste(im("deep"), (1152, 795))
    for n in ("block", "spikes", "crate", "mine", "door", "door_lit", "spring", "frame", "turret", "searchlight", "pylon", "lock", "lock_open", "parcel"):
        p = im(n); view.alpha_composite(p, (x, 795 - p.height))
        if n == "frame": view.alpha_composite(im("gate"), (x + 26, 795 - 200)); view.alpha_composite(im("lock"), (x - 2, 795 - 60))
        x += p.width + 10
    x = 4
    for n in ("block", "spikes", "crate", "mine", "parcel", "door", "door_lit"): p = im(n); p = p.resize((p.width * 3, p.height * 3), 0).crop((0, 0, p.width * 3, 240)); view.alpha_composite(p, (x, 1000)); x += p.width + 6
    for n in ("beam", "wave", "pull"): p = im(n); view.alpha_composite(p.crop((0, 0, 96, min(64, p.height))), (1180, 1000 + ("beam", "wave", "pull").index(n) * 70))
    out = ROOT / "artifacts/work/skybridge"; out.mkdir(parents=True, exist_ok=True); view.convert("RGB").save(out / "contact.png")


if __name__ == "__main__":
    import sys
    for draw in (far, mid, near, deep, roof, block, spikes, crate, mine, gate, frame, searchlight, pylon, spring, turret, parcel, beam, wave, pull, disc, charge, pieces, cell): draw()
    door(False); door(True); lock(True); lock(False)
    if "--look" in sys.argv: contact()
