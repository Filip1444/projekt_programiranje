"""Things that move behind and around the runner: people, aircraft, falling landmarks,
smoke, the market flood, and the inspection arch on Skybridge's carriers.

The sheets in assets/effects/life/ are greys; city_life.gd tints them per district.
Rebuild: py SPRITES-suggestions/global/source/life.py
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[2] / "chapter_1/source"))
from artkit import *
from skybridge import HULL, PALE, TEAL, rivets, hazard

G = ["2a2a2a", "4a4a4a", "707070", "9a9a9a", "c8c8c8", "ffffff"]
LIFE = ASSETS / "effects/life"


def sheet(cells, path):
    """cells: [[image]], one row per kind."""
    w, h = cells[0][0].size; out = Image.new("RGBA", (w * max(map(len, cells)), h * len(cells)))
    for y, row in enumerate(cells):
        for x, im in enumerate(row): out.paste(im, (x * w, y * h))
    path.parent.mkdir(parents=True, exist_ok=True); out.save(path); return out


# --- People: 14x18, feet on the last row --------------------------------------

# Drawn by hand: # body, + second tone, o rim light, * brightest. Rows 0-17.
HEADS = {0: ["  ###   ", " ####o  ", " ####o  ", "  ##o   "], 3: [" #####  ", " ######o", " ##+***  ", "  ###o  "], 4: ["  +oo   ", " +o**o  ", " +o**o  ", "  +oo   "]}
COAT = [" ####o  ", "######o ", "######o ", "#+####o ", "#+####o ", " +####o ", " #####o ", " #####o "]
JACKET = [" ####o  ", "######o ", "#+###+o ", "#+###+o ", "#+###o  ", " ####o  ", " ####o  ", " ####   "]
ARMOR = ["######oo", "#######o", "##+###+o", "#+####+o", "#+####o ", " #####o ", " ####o  ", " #####  "]
LEGS = [["  #  #o  ", " ##  ##  ", " #    #o ", "##    ##o"], ["  ###o   ", "  ## #   ", "  #  #o  ", "  ## ##o "], ["  ## #o  ", "  #  ##  ", " ##   #o ", " ##   ##o"], ["  ###o   ", "  ###o   ", "  # #o   ", "  ####o  "], ["  # #o   ", "  # #o   ", "  # #o   ", "  ####o  "]]


def person(kind, k):
    """Frames 0-3 walk, 4-5 stand. Everyone faces right."""
    a = Art(14, 18); up = 1 if k in (1, 3) else 0; low = 1 if k == 5 else 0; tones = {"#": "363636", "+": "565656", "o": "c4c4c4", "*": "ffffff"}
    def put(rows, x, y):
        for j, row in enumerate(rows):
            for n, c in enumerate(row):
                if c in tones: a.dot(x + n, y + j, tones[c])
    put(LEGS[min(k, 4)], 2, 14)
    body = COAT if kind in (0, 1, 4) else ARMOR if kind == 3 else JACKET
    put(body, 3, 6 - up + low); put(HEADS.get(kind, HEADS[0]), 3, 2 - up + low); y = 6 - up + low
    if kind == 1:  # Umbrella
        a.rect(10, 1, 1, 8, "8a8a8a"); put(["   ####   ", " ######oo ", "#########o"], 4, 0); a.dot(9, y + 3, "c4c4c4")
    elif kind == 2:  # Carrying a box
        a.rect(8, y + 1, 6, 5, "565656"); a.rect(8, y + 1, 6, 1, "ffffff"); a.rect(13, y + 1, 1, 5, "c4c4c4"); a.rect(10, y + 2, 1, 4, "363636")
    elif kind == 3: a.rect(11, y + 3, 1, 7, "8a8a8a")
    elif kind == 5:  # Waving
        hand = (0, 1, 2, 1, 0, 2)[k]; a.line(9, y + 1, 11, y - 1, "565656"); a.line(11, y - 1, 11 + hand // 2, y - 4 + hand // 2, "c4c4c4"); a.rect(11 + hand // 2, y - 5 + hand // 2, 2, 1, "ffffff")
    return a.im


# --- Aircraft: 84x34, nose right ----------------------------------------------

def craft(kind, k):
    a = Art(84, 34)
    if kind == 0:  # Shuttle
        a.poly([(20, 18), (28, 11), (52, 11), (64, 18), (58, 22), (24, 22)], G[2]); a.rect(28, 11, 25, 1, G[4]); a.poly([(47, 13), (54, 13), (60, 18), (48, 18)], G[5])
        a.poly([(18, 9), (24, 9), (30, 16), (20, 17)], G[3]); a.rect(26, 21, 30, 2, G[1])
        for x in (30, 35, 40): a.rect(x, 15, 3, 2, G[5])
    elif kind == 1:  # Hauler with containers underneath
        a.poly([(8, 12), (14, 6), (62, 6), (74, 11), (72, 15), (8, 15)], G[2]); a.rect(14, 6, 49, 1, G[4]); a.rect(64, 9, 8, 3, G[5])
        for x in range(14, 60, 12): a.rect(x, 15, 11, 9, G[1]); a.rect(x, 15, 11, 1, G[3]); a.rect(x + 10, 16, 1, 8, G[2])
        for x in (6, 62): a.rect(x, 14, 9, 5, G[3]); a.rect(x + 1, 19, 7, 2 + k % 2, G[5])
    elif kind == 2:  # Rotor patrol
        a.poly([(26, 16), (34, 11), (50, 12), (58, 18), (50, 24), (32, 23)], G[2]); a.rect(34, 11, 16, 1, G[4]); a.poly([(47, 14), (52, 14), (56, 18), (47, 19)], G[5])
        a.poly([(6, 13), (28, 15), (28, 19), (8, 16)], G[1]); a.rect(5, 9, 3, 8, G[3]); a.rect(41, 7, 2, 5, G[3])
        half = 26 if k % 2 == 0 else 11; a.rect(42 - half, 6, half * 2, 1, G[4]); a.rect(34, 26, 20, 1, G[3]); a.rect(38, 23, 1, 3, G[2]); a.rect(48, 23, 1, 3, G[2])
    else:  # Airship with a screen along its side
        for y in range(3, 25):
            half = int(37 * (1 - ((y - 13.5) / 11.5) ** 2) ** .5); t = 4 if y < 7 else 3 if y < 12 else 2 if y < 19 else 1; a.rect(42 - half, y, half * 2, 1, G[t])
        a.poly([(1, 5), (10, 11), (10, 17), (1, 22)], G[1]); a.rect(24, 10, 36, 8, G[0]); a.rect(25, 11, 34, 6, G[1])
        for x in range(27 + k % 2 * 2, 57, 5): a.rect(x, 13, 3, 2, G[5])
        a.rect(32, 25, 20, 4, G[2]); a.rect(34, 26, 16, 1, G[5])
    return a.im


# --- Landmarks that come down: 180x120, foot at (65, 104) ------------------------

ANGLES = (0, 3, 9, 19, 34, 52, 70, 84)


def landmark(kind):
    a = Art(180, 120); b = 104
    if kind == 0:  # Water tank
        for x in (54, 73): a.rect(x, b - 24, 3, 24, G[1])
        a.line(55, b - 4, 75, b - 20, G[2]); a.line(75, b - 4, 55, b - 20, G[1])
        for x in range(48, 83): a.rect(x, b - 52, 1, 29, G[1 if x % 5 == 0 else 2 if x < 66 else 3 if x < 77 else 4])
        for y in (b - 46, b - 30): a.rect(47, y, 37, 1, G[0])
        a.poly([(45, b - 52), (65, b - 64), (86, b - 52)], G[1]); a.line(65, b - 64, 86, b - 52, G[4])
    elif kind == 1:  # Crane
        for y in range(b - 74, b, 9): a.line(61, y, 69, y + 9, G[2]); a.line(69, y, 61, y + 9, G[1])
        for x, t in ((60, 2), (69, 4)): a.rect(x, b - 78, 2, 78, G[t])
        a.rect(24, b - 80, 84, 3, G[2]); a.rect(24, b - 80, 84, 1, G[4]); a.rect(26, b - 78, 11, 9, G[1]); a.line(65, b - 94, 26, b - 80, G[2]); a.line(65, b - 94, 106, b - 80, G[3]); a.rect(64, b - 94, 3, 16, G[3]); a.rect(98, b - 77, 1, 22, G[3]); a.rect(96, b - 55, 5, 4, G[4])
    elif kind == 2:  # Portrait screen
        for x in (50, 78): a.rect(x, b - 26, 3, 26, G[1])
        a.rect(38, b - 78, 56, 54, G[1]); a.rect(38, b - 78, 56, 1, G[4]); a.rect(93, b - 78, 1, 54, G[4]); a.rect(41, b - 75, 50, 48, G[2])
        for y in range(b - 72, b - 28): half = int(13 * max(0, 1 - ((y - b + 51) / 20) ** 2) ** .5); a.rect(66 - half, y, half * 2, 1, G[5])
        a.line(44, b - 74, 60, b - 40, G[0]); a.line(60, b - 40, 56, b - 28, G[0])
    elif kind == 3:  # Chimney
        for y in range(b - 88, b):
            half = 8 + (y - b + 88) // 22; a.rect(65 - half, y, half * 2, 1, G[2]); a.rect(65 - half, y, 3, 1, G[1]); a.rect(65 + half - 4, y, 3, 1, G[3]); a.rect(65 + half - 1, y, 1, 1, G[4])
            if y % 6 == 0: a.rect(65 - half, y, half * 2, 1, G[1])
        a.rect(54, b - 92, 22, 5, G[3]); a.rect(54, b - 92, 22, 1, G[5]); a.rect(56, b - 62, 19, 4, G[4])
    elif kind == 4:  # Radio mast
        for y in range(b - 90, b, 10): a.line(63, y, 67, y + 10, G[3]); a.line(67, y, 63, y + 10, G[2])
        for x in (62, 68): a.rect(x, b - 90, 1, 90, G[3])
        for y, half in ((b - 86, 9), (b - 74, 13), (b - 60, 7)): a.rect(65 - half, y, half * 2, 2, G[2]); a.rect(65 - half, y, half * 2, 1, G[4])
        a.disc(74, b - 44, 7, G, 1, 5); a.rect(64, b - 98, 2, 9, G[5]); a.rect(58, b - 5, 15, 5, G[1])
    else:  # Stack of drawers
        for n, (x, w) in enumerate(((46, 38), (48, 34), (45, 38), (49, 34))):
            y = b - 19 * (n + 1); a.rect(x, y, w, 19, G[2]); a.rect(x, y, w, 1, G[4]); a.rect(x + w - 1, y, 1, 19, G[3])
            for q in range(3): a.rect(x + 2 + q * (w // 3), y + 3, w // 3 - 2, 13, G[1]); a.rect(x + 5 + q * (w // 3), y + 8, 4, 1, G[5])
    return [a.im.rotate(-angle, Image.NEAREST, center=(65, b)) for angle in ANGLES]


def blast(k):
    a = Art(44, 44); rng = random.Random(4); size = (7, 13, 17, 18, 17, 14)[k]; heat = ["fff6cf", "ffd75a", "ff9a3c", "d9502e", "7a3a3a", "4a3440"]
    for n in range(11):
        t = n / 11 * 6.28 + rng.random(); d = size * (.2 + rng.random() * .75); r = max(1, size * (.52 - k * .035) * (.6 + rng.random() * .6))
        if k > 3 and n % 3 == 0: continue
        c = heat[min(5, k // 2 + (2 if n % 3 == 0 else 1 if n % 2 else 0) + (k > 3))]; a.disc(22 + cos(t) * d, 23 + sin(t) * d * .8, r, [c] * 6)
    if k < 3: a.disc(22, 23, size * (.6 - k * .12), [heat[0]] * 6)
    for n in range(9):
        t = n / 9 * 6.28 + .3; d = 6 + k * 4; a.rect(22 + cos(t) * d, 22 + sin(t) * d, 2, 2, heat[min(4, k // 2 + 1)], 255)
    return a.im


def plume(k):
    """Smoke that leans with the wind. Four frames join into a loop."""
    a = Art(48, 90); rng = random.Random(9)
    puffs = [(n, rng.random(), rng.random()) for n in range(14)]
    for n, p, q in sorted(puffs, reverse=True):
        t = ((n + k / 4) % 14) / 14; r = 2.5 + t * 9; x = 13 + t * 22 + (p - .5) * 5; y = 86 - t * 78
        for yy in range(int(y - r), int(y + r) + 1):
            for xx in range(int(x - r), int(x + r) + 1):
                d = hypot(xx - x, yy - y) / r
                if d > 1 or (t > .45 and BAYER[yy % 4][xx % 4] < (t - .45) * 26): continue
                a.dot(xx, yy, G[4] if (xx - x) - (yy - y) > r * .55 else G[3] if (xx - x) - (yy - y) > -r * .2 else G[2])
    return a.im


# --- The market flood ----------------------------------------------------------

DEEP = ["1f1030", "331a40", "4a2549", "6b3350", "a04f50", "e0885a", "ffc48a", "fff0d8"]


def waves(w, h, count, low, high, k, seed, dark=0):
    """Steep on the left, long on the right: they run towards the runner."""
    a = Art(w, h, True); rng = random.Random(seed); humps = []; x = 0
    for n in range(count):
        wide = w / count; humps.append((n * wide + rng.uniform(-.12, .12) * wide, wide, rng.uniform(low, high)))
    top = []
    for x in range(w):
        best = low * .45
        for at, wide, tall in humps:
            d = (x - at) % w
            rise = 1 - (d / (wide * 1.15)) ** .8 if d < wide * 1.15 else 0; e = (w - d) / (wide * .16)
            if e < 1: rise = max(rise, (1 - e) ** 1.4)
            best = max(best, low * .45 + (tall - low * .45) * max(0, rise))
        top.append(h - best + sin(x / w * 6.283 * 6 + k * 1.57) * 1.2)
    ramp = DEEP[:]
    if dark: ramp = [mix(rgb(c), rgb("2a1434"), dark) for c in DEEP]
    for x in range(w):
        t = round(top[x]); steep = top[(x - 3) % w] - top[(x + 3) % w]
        for y in range(max(0, t), h):
            d = y - t; band = 3 if d < 3 else 2 if d < 11 else 1 if d < 30 else 0
            streak = (x * 2 + y * 5 + int(6 * sin(x / w * 6.283 * 4 + y * .5)) + k * 9) % 47
            if d > 2 and streak < 5 and (y + k) % 4 == 0: band += 2
            a.dot(x, y, ramp[band])
        a.dot(x, t, ramp[6]); a.dot(x, t + 1, ramp[5]); a.dot(x, t + 2, ramp[4])
    for at, wide, tall in humps:  # The crest breaks: a lip of foam, and drops thrown off it
        cx = round(at); size = tall / 9
        for n in range(int(tall * 1.1)):
            u = rng.random(); x = cx - size * 1.7 + u * wide * .55; y = top[round(x) % w] + rng.uniform(-1, 2 + (1 - u) * size); r = rng.uniform(.8, 1.2 + (1 - u) * size * .42)
            if (n + k) % 5: a.disc(x + (k % 2), y, r, [ramp[7 if n % 3 else 6]] * 6)
        for n in range(9): u = (rng.random() + k / 4) % 1; a.rect(cx - 2 - u * 24, top[cx % w] - 2 - rng.uniform(.4, 1) * u * (1 - u) * tall * .9 + u * u * tall * .3, 2, 2, ramp[7 if n % 2 else 6])
    return a.im


def bore(k):
    """The front of the flood, seen once as it comes past."""
    a = Art(210, 150); rng = random.Random(3)
    for x in range(20, 210):
        u = (x - 20) / 190; top = 150 - (118 * (min(1, u / .16) ** .55) * (1 - max(0, u - .2) * 1.0)) + sin(x * .13 + k * 1.57) * 2
        for y in range(round(top), 150):
            d = y - top; a.dot(x, y, DEEP[3 if d < 5 else 2 if d < 26 else 1])
            if (x + int(9 * sin(d * .16 + x * .02)) + (d // 3) * 23 + k * 6) % 53 < 9 and d % 9 == 3 and d > 8: a.dot(x, y, DEEP[4 if d < 40 else 3])
        for d in range(3): a.dot(x, top + d, DEEP[6 - d])
    for n in range(150):  # Curling head
        t = rng.random(); r = rng.uniform(2, 7); x = 20 + t * 62 + rng.uniform(-6, 6); y = 150 - 118 * min(1, (t * 62 / 190 + .02) / .16) ** .55 + rng.uniform(-7, 12 + t * 8)
        if (n + k) % 6: a.disc(x + (n + k) % 3, y, r * (1 - t * .35), [DEEP[7 if n % 3 else 6 if n % 2 else 5]] * 6)
    for n in range(46): a.disc(20 + rng.uniform(-14, 16), 150 - rng.random() ** 1.3 * 60, rng.uniform(3, 8), [DEEP[7 if n % 3 else 6 if n % 2 else 5]] * 6)
    for n in range(60):
        u = (rng.random() + k / 4) % 1; reach = rng.uniform(.2, 1); a.rect(40 - u * 38 * reach, 30 + rng.random() * 96 - 40 * u * (1 - u) * reach, 2 + n % 2, 2 + n % 2, DEEP[7 if n % 2 else 6])
    return a.im


def spray(k):
    a = Art(76, 52)
    for n in range(34):
        t = ((n * 13 % 34) / 34 + k / 4) % 1; side = -1 if n % 4 else 1; go = 14 + (n * 7) % 26
        x = 46 + side * t * go * (1 if side < 0 else .55); y = 50 - (4 * t * (1 - t)) * (16 + (n * 11) % 32); s = 3 if t < .35 else 2
        a.rect(x, y, s, s, DEEP[7 if n % 3 == 0 else 6 if n % 2 else 5])
    for n in range(7): a.disc(46 - n * 5 + k % 2 * 2, 50 - (n + k) % 3, 3.4 - n * .3, [DEEP[7 if (n + k) % 2 else 6]] * 6)
    return a.im


def loose():
    """What else was in the market. Too small and too dark to be mistaken for something to jump."""
    out = []
    def new(): return Art(48, 40)
    a = new(); a.box(10, 12, 26, 20, WOOD, 2); a.line(11, 13, 34, 30, WOOD[4]); a.line(34, 13, 11, 30, WOOD[1]); a.rect(10, 12, 26, 2, WOOD[4]); out.append(a)
    a = new(); a.poly([(4, 24), (24, 8), (44, 24)], CLAY[3]); a.poly([(24, 8), (30, 24), (44, 24)], CLAY[4]); a.poly([(4, 24), (24, 8), (18, 24)], CREAM[4]); a.rect(24, 22, 1, 14, IRON[4]); out.append(a)
    a = new(); a.disc(24, 22, 11, CLAY, 1, 5); a.rect(18, 9, 13, 3, WOOD[1]); a.rect(18, 32, 13, 3, WOOD[1]); a.glow(24, 22, 10, "ffc85c", .5); out.append(a)
    a = new(); a.rect(9, 10, 30, 4, WOOD[3]); a.rect(9, 10, 30, 1, WOOD[5]); a.line(13, 14, 8, 32, WOOD[2]); a.line(34, 14, 39, 32, WOOD[4]); a.line(11, 25, 37, 25, WOOD[2]); out.append(a)
    a = new()
    for x, y in ((14, 24), (22, 20), (31, 25), (26, 28), (18, 29)): a.disc(x, y, 4, GOLD if x % 2 else CLAY, 1, 5); a.dot(x, y - 4, "8fb85e")
    out.append(a)
    a = new(); a.box(6, 11, 36, 18, CREAM, 2); a.rect(9, 14, 30, 12, CREAM[1]); a.rect(12, 17, 18, 2, CLAY[3]); a.rect(12, 21, 11, 2, CLAY[2]); a.rect(8, 7, 2, 5, IRON[3]); a.rect(38, 7, 2, 5, IRON[3]); out.append(a)
    a = new(); a.poly([(5, 18), (43, 14), (43, 22), (5, 26)], WOOD[2]); a.line(5, 18, 43, 14, WOOD[5]); a.rect(14, 12, 3, 13, WOOD[1]); out.append(a)
    a = new()
    for y in range(12, 33): half = 9 + (2 if 17 < y < 28 else 0); [a.dot(x, y, WOOD[min(4, 1 + (x - 24 + half) * 4 // (half * 2))]) for x in range(24 - half, 24 + half)]
    for y in (15, 28): a.rect(14, y, 20, 2, IRON[3])
    out.append(a)
    rows = []
    for a in out: a.outline(); rows.append([a.im.rotate(t, Image.NEAREST) for t in (-14, 0, 14)])
    return rows


# --- Skybridge: the arch every carrier has to pass under -----------------------------

def arch(k):
    """An inspection arch bolted to the deck. The runner passes in front of its posts and
    under its eye. The eye is what hits you: x 34-94, from 34 to 122 above the deck."""
    a = Art(128, 170); deck = 170; lip = deck - 34
    for x, w in ((8, 12), (108, 12)):  # Posts, braces and feet
        a.box(x, 44, w, deck - 44, HULL, 2); a.rect(x + w - 4, 46, 1, deck - 50, HULL[4]); a.rect(x + 3, 60, 4, 78, INK)
        for y in range(62, 136, 8): a.rect(x + 3, y, 4, 4, TEAL[3 if (y // 8 + k) % 3 else 5])
        a.box(x - 6, deck - 9, w + 12, 9, HULL, 3); hazard(a, x - 5, deck - 6, w + 10, 5, 8)
    for d in range(5): a.line(20, 92 + d, 36, 74 + d, HULL[(5, 4, 3, 2, 0)[d]]); a.line(107, 92 + d, 91, 74 + d, HULL[(4, 3, 2, 1, 0)[d]])
    a.box(2, 30, 124, 16, HULL, 3); a.rect(3, 31, 122, 2, HULL[5]); rivets(a, [(x, 39) for x in range(8, 124, 12)])
    a.poly([(18, 30), (30, 20), (98, 20), (110, 30)], HULL[2]); a.line(30, 20, 98, 20, HULL[5])
    for x in (38, 84):  # Cables up to the housing, and a beacon at each end
        for d in range(3): a.sag(x, 24 + d, x + 8, 50 + d, 3, HULL[(1, 4, 0)[d]])
    for n, x in enumerate((22, 102)):
        on = (k + n) % 2 == 0; a.rect(x, 12, 6, 9, ALARM[4 if on else 1]); a.rect(x + 3, 13, 2, 6, ALARM[5 if on else 2]); a.rect(x - 1, 20, 8, 3, HULL[3])
        if on: a.glow(x + 3, 16, 10, ALARM[3], .4)
    a.poly([(38, 48), (90, 48), (95, 56), (95, lip - 13), (87, lip - 5), (41, lip - 5), (33, lip - 13), (33, 56)], HULL[1])  # Armored housing
    a.poly([(40, 50), (88, 50), (93, 57), (93, lip - 14), (86, lip - 7), (42, lip - 7), (35, lip - 14), (35, 57)], PALE[2])
    a.poly([(66, 50), (88, 50), (93, 57), (93, lip - 14), (86, lip - 7), (72, lip - 7)], PALE[3]); a.line(40, 50, 88, 50, PALE[5]); a.line(93, 57, 93, lip - 14, PALE[4])
    for x in (36, 84): a.rect(x, 62, 8, 1, PALE[1]); a.rect(x, 66, 8, 1, PALE[1]); a.rect(x, 70, 8, 1, PALE[1])
    a.poly([(47, 56), (81, 56), (86, 64), (86, 104), (78, 112), (50, 112), (42, 104), (42, 64)], INK)  # H.E.X.A's eye behind glass
    a.hexagon(64, 84, 22, ALARM[1], "1c0a18"); a.hexagon(64, 84, 21, ALARM[2]); a.hexagon(64, 84, (15, 14, 13, 14)[k], ALARM[3]); a.hexagon(64, 84, 8, ALARM[4], ALARM[3]); a.hexagon(64, 84, 3, ALARM[5], ALARM[5])
    sweep = 62 + (k * 11); a.rect(46, sweep, 36, 1, ALARM[4]); a.rect(46, sweep + 1, 36, 1, ALARM[2]); a.glow(64, 84, 24, ALARM[3], .28)
    a.line(50, 60, 58, 60, "ffffff"); a.line(50, 61, 54, 61, PALE[4])
    for x in (38, 88): a.rect(x, 80, 3, 9, ALARM[2 + (k % 2)]); a.rect(x + 1, 80, 1, 8, ALARM[5])
    hazard(a, 36, lip - 14, 56, 6, 10); a.rect(34, lip - 8, 60, 8, INK)  # The edge to stay under
    for x in range(36, 92, 7): a.rect(x, lip - 7, 5, 4, ALARM[4 if (x // 7 + k) % 2 else 3]); a.rect(x, lip - 7, 5, 1, ALARM[5])
    a.rect(34, lip - 2, 60, 2, ALARM[3]); a.rect(34, lip - 1, 60, 1, ALARM[5])
    a.outline(); return a.im


def main():
    looks = {}
    looks["folk"] = sheet([[person(n, k) for k in range(6)] for n in range(6)], LIFE / "folk.png")
    looks["air"] = sheet([[craft(n, k) for k in range(2)] for n in range(4)], LIFE / "air.png")
    looks["falls"] = sheet([landmark(n) for n in range(6)], LIFE / "falls.png")
    looks["blast"] = sheet([[blast(k) for k in range(6)]], LIFE / "blast.png")
    looks["plume"] = sheet([[plume(k) for k in range(4)]], LIFE / "plume.png")
    low = CHAPTER / "districts/lowline"
    looks["swell"] = sheet([[waves(256, 96, 2, 44, 84, k, 2, .45)] for k in range(4)], low / "swell.png")
    looks["wash"] = sheet([[waves(256, 60, 3, 24, 48, k, 8, .12)] for k in range(4)], low / "wash.png")
    looks["foam"] = sheet([[waves(256, 26, 5, 11, 20, k, 5)] for k in range(4)], low / "foam.png")
    looks["bore"] = sheet([[bore(k) for k in range(4)]], low / "bore.png")
    looks["spray"] = sheet([[spray(k) for k in range(4)]], low / "spray.png")
    looks["loose"] = sheet(loose(), low / "loose.png")
    looks["arch"] = sheet([[arch(k) for k in range(4)]], CHAPTER / "districts/skybridge/arch.png")
    return looks


if __name__ == "__main__":
    import sys
    looks = main()
    if "--look" in sys.argv:
        (ROOT / "artifacts/life").mkdir(parents=True, exist_ok=True)
        for name, im in looks.items():
            z = 3 if name in ("folk", "blast", "air") else 2 if name in ("arch", "loose", "foam", "spray", "plume") else 1; v = Image.new("RGB", (im.width * z, im.height * z), "#3a3050"); big = im.resize(v.size, 0); v.paste(big, (0, 0), big); v.save(ROOT / f"artifacts/life/{name}.png")
