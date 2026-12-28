"""The map of Lychnus: seven districts grown together into one city.

The outline is still roughly a hexagon, but the borders are crooked, as they are where
quarters grew into each other. A ravine runs where another city has its river: in from the
west between the Span and the Lowline, all the way round Blackout, and out to the south.
Every district has streets of its own kind. 480x270, shown at 4 times the size like the
introductions. Light falls from the upper right; pink-red is only The H.E.X.A.
Writes NECESSARY/WIP/city-map/: city_map.png with names and the route, city_map_clean.png without.
Rebuild: py DEBUG/art/global/source/city_map.py
"""
from artkit import *
from functools import lru_cache
from math import floor

CITY = "Lychnus"
OUT = PREVIEWS.parents[2] / "NECESSARY/WIP/city-map"
W, H, SCALE = 480, 270, 4

# Ramps, dark to light, after the district scripts.
CLOUD = (["1f1230", "2f1a3f", "47264e", "6d3a5c"], ["111a33", "1a2745", "27395b", "41597a"], ["0f1f2a", "172d39", "23414c", "3c6068"])
LOW = ["170b20", "26122f", "3a1b3e", "5b2947", "a04a45", "f0914c"]
SPAN = ["101c33", "1f3150", "35506f", "56758f", "8aa9bd", "cfe6ee"]
SAFE = ["6e4a12", "b27a14", "eab321", "ffe58a"]
WARD = ["2f2d47", "494666", "6e6a8f", "9490b2", "c6c2dc", "ffffff"]
FIRE = ["160c0c", "2a1614", "47231a", "6f3422", "a64d24", "d98a50"]
MOLT = ["c23c0a", "ff7d1a", "ffc04a", "fff4b8"]
FILE = ["07130f", "10261e", "1c4031", "2d5f49", "4f8f6f", "a5cfa8"]
PAPER = ["8f6829", "cdbb88", "fdf6d8"]
STORM = ["0a1218", "17272f", "2b404a", "46606a", "7896a0", "cfe2df"]
DEAD = ["04050d", "090b1a", "0f1228", "171b38", "242a52", "3a4274"]
LAMP = ["7a5426", "e0a040", "ffd98a", "fff6e0"]
HEXA = ["5a1236", "c51f55", "ff3d6e", "ffb0c0"]
LINE = ["0b2030", "6fe6f2", "e8ffff"]  # The Breakline
WASH = ["d8574a", "e9d3b0", "5f8fb4", "d99a3c", "8a62a8"]
PALETTE = [c for ramp in (*CLOUD, LOW, SPAN, SAFE, WARD, FIRE, MOLT, FILE, PAPER, STORM, DEAD, LAMP, HEXA, LINE, WASH, ["7a3547"]) for c in ramp]

def along(pts):
    """Every pixel on a line through the points, once."""
    out = []
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = max(abs(x1 - x0), abs(y1 - y0), 1)
        for i in range(n + 1):
            q = (round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n))
            if not out or out[-1] != q: out.append(q)
    return out


# Where each district began, and how far it pushes its neighbours away.
SEEDS = {"lowline": (108, 190, 0), "span": (112, 74, 0), "signal_ward": (226, 44, -4), "foundry": (362, 72, 2),
    "archive": (374, 186, 2), "skybridge": (236, 246, -2), "blackout": (243, 131, -14)}
RAVINE = {frozenset(("lowline", "span")): 17, frozenset(("archive", "skybridge")): 15}
# The way the packet goes, along the avenues. The rail is part of it.
WAY = [(100, 212), (106, 200), (100, 178), (120, 160), (124, 136), (122, 112), (140, 94), (166, 84), (196, 76), (226, 80), (262, 74), (292, 82), (326, 92), (352, 88), (378, 98)]
RAIL = [(378, 98), (402, 98), (416, 118), (412, 146), (396, 160), (374, 168)]
ON = [(374, 168), (356, 186), (344, 204), (326, 216), (296, 228), (262, 226), (240, 230), (240, 141)]
LAVA = [[(346, 74), (340, 84), (322, 100), (314, 124)], [(378, 82), (388, 90), (380, 108), (350, 114), (318, 112)]]


def noise(x, y, size, seed):
    """Smooth hills between -1 and 1."""
    x, y = x / size, y / size; i, j = floor(x), floor(y); u, v = x - i, y - j; u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
    n = lambda p, q: chance(p, q, seed) * 2 - 1
    return (n(i, j) * (1 - u) + n(i + 1, j) * u) * (1 - v) + (n(i, j + 1) * (1 - u) + n(i + 1, j + 1) * u) * v


def chance(*key):
    """The same number between 0 and 1 for the same key, on every computer."""
    h = 2166136261
    for k in key: h = ((h ^ (int(k) & 0xffff)) * 16777619) & 0xffffffff; h ^= h >> 13
    return ((h * 1274126177 & 0xffffffff) >> 8) / 0xffffff


def curve(pts):
    """The corners of a line worn round."""
    for _ in range(3):
        new = [pts[0]]
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]): new += [(x0 * .75 + x1 * .25, y0 * .75 + y1 * .25), (x0 * .25 + x1 * .75, y0 * .25 + y1 * .75)]
        pts = new + [pts[-1]]
    return along([(round(x), round(y)) for x, y in pts])


@lru_cache(None)
def plan():
    """land: whose every pixel is. border: the avenues between two districts."""
    land, border = {}, set()
    for y in range(H):
        for x in range(W):
            wx = x + noise(x, y, 30, 1) * 13 + noise(x, y, 11, 2) * 4; wy = y + noise(x, y, 30, 3) * 13 + noise(x, y, 11, 4) * 4
            dx, dy = abs(x - 240 + noise(x, y, 26, 5) * 9 + noise(x, y, 9, 6) * 3) / 212, abs(y - 136 + noise(x, y, 26, 7) * 7 + noise(x, y, 9, 8) * 2) / 114
            if dy > 1 or dx + dy * .5 > 1: continue
            near = sorted((hypot(wx - sx, wy - sy) - push, n) for n, (sx, sy, push) in SEEDS.items()); apart = near[1][0] - near[0][0]; a, b = near[0][1], near[1][1]
            gap = 17 if "blackout" in (a, b) else RAVINE.get(frozenset((a, b)), 0)
            if apart < gap: continue
            if ((wx - 240) / 52) ** 2 + ((wy - 186) / 27) ** 2 < 1: continue  # The wide part, under Skybridge
            land[x, y] = a
            if apart < 4: border.add((x, y))
    # Nothing smaller than a street corner may float on its own.
    left = set(land)
    while left:
        todo = [left.pop()]; part = set(todo)
        while todo:
            x, y = todo.pop()
            for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if q in left: left.remove(q); part.add(q); todo.append(q)
        if len(part) < 700: [land.pop(q) for q in part]
    return land, border & set(land)


# --- Streets and houses -------------------------------------------------------

# angle, block, street, lot, heights, how crooked, share of empty lots
STREETS = {"lowline": (24, (22, 16), 3, (6, 7), (2, 4), 5, .04), "span": (-14, (26, 20), 4, (8, 8), (2, 6), 1, .3), "signal_ward": (0, (16, 13), 4, (12, 9), (3, 3), 0, 0),
    "foundry": (14, (26, 18), 4, (11, 14), (3, 5), 1, .04), "archive": (-24, (32, 13), 4, (9, 9), (3, 6), 1, .04), "skybridge": (0, (23, 13), 3, (20, 10), (4, 4), 0, 0), "blackout": (0, (0, 0), 3, (0, 0), (2, 4), 0, .03)}


@lru_cache(None)
def lot(name, x, y):
    """Which house stands here: a key, or None in the street."""
    angle, (bw, bh), road, (lw, lh), _, bent, _ = STREETS[name]
    if name == "blackout":  # The oldest quarter: rings round one lamp
        r, t = hypot(x - 240, (y - 139) * 1.25), atan2((y - 139) * 1.25, x - 240) / (2 * pi) + .5
        if r < 13: return None
        ring = int((r - 13) // 13); n = 8 + ring * 5; k = t * n
        return None if (r - 13) % 13 < 3 or (k % 1) * 2 * pi * r / n < 2 else (ring, int(k), 0, 0)
    if bent: x, y = x + noise(x, y, 34, 11) * bent, y + noise(x, y, 34, 12) * bent
    c, s = cos(radians(angle)), sin(radians(angle)); u, v = x * c + y * s, -x * s + y * c; i, j = floor(u / bw), floor(v / bh)
    if name in ("lowline", "archive"): u += j % 2 * bw * .5; i = floor(u / bw)  # Blocks do not line up
    u -= i * bw; v -= j * bh
    return None if u < road or v < road else (i, j, int((u - road) // lw), int((v - road) // lh))


#        ground, street, avenue, side of the rock, edge
FLOOR = {"lowline": (LOW[1], LOW[1], "7a3547", LOW[0], LOW[4]), "span": (SPAN[1], SPAN[1], SPAN[3], SPAN[0], SPAN[4]), "signal_ward": (WARD[1], WARD[1], WARD[3], WARD[0], WARD[4]), "foundry": (FIRE[1], FIRE[1], FIRE[3], FIRE[0], FIRE[4]),
    "archive": (FILE[1], FILE[1], FILE[3], FILE[0], FILE[4]), "skybridge": (STORM[1], STORM[1], STORM[3], STORM[0], STORM[4]), "blackout": (DEAD[2], DEAD[2], DEAD[3], DEAD[0], DEAD[4])}
#        roofs, wall, lit edge of the roof
HOUSE = {"lowline": ((LOW[3], LOW[3], LOW[2]), LOW[1], LOW[4]), "span": ((SPAN[2], SPAN[2], SPAN[3]), SPAN[0], SPAN[4]), "signal_ward": ((WARD[4],), WARD[2], WARD[5]), "foundry": ((FIRE[3], FIRE[2], FIRE[3]), FIRE[1], FIRE[4]),
    "archive": ((FILE[3], FILE[2], FILE[3]), FILE[1], FILE[4]), "skybridge": ((STORM[3],), STORM[2], STORM[5]), "blackout": ((DEAD[3], DEAD[3], DEAD[2]), DEAD[0], DEAD[4])}


def wall(name, x, up, key):
    """Windows, drawers and doors: a colour, or None for bare wall."""
    luck = chance(x // 2, up // 3, *key, 5)
    if name == "lowline": return (LOW[5] if luck < .4 else LAMP[2] if luck < .5 else None) if x % 3 == 0 and up % 3 else None
    if name == "span": return SPAN[3] if x % 4 == 0 or up % 4 == 0 else SAFE[2] if luck < .05 else None
    if name == "signal_ward": return WARD[1] if up % 2 == 0 else None
    if name == "foundry": return MOLT[1] if x % 4 == 0 and up in (2, 3) and luck < .5 else None
    if name == "archive": return PAPER[0] if x % 3 == 0 and up % 3 == 1 and luck < .8 else FILE[0] if up % 3 == 0 else None
    if name == "skybridge": return STORM[5] if up == 3 and x % 3 == 0 else STORM[0] if up < 3 and x % 5 < 2 else None


def houses(land, clear):
    """{(x, y): (key, height)} for every pixel a house stands on."""
    out = {}
    for (x, y), name in land.items():
        if (x, y) in clear: continue
        key = lot(name, x, y)
        if key is None or chance(*key, 7) < STREETS[name][6]: continue
        low, high = STREETS[name][4]; out[x, y] = ((name,) + key, low + int(chance(*key, 9) * (high - low + 1)))
    size = {}
    for key, _ in out.values(): size[key] = size.get(key, 0) + 1
    return {q: v for q, v in out.items() if size[v[0]] >= 14}


def draw_row(a, y, row, built):
    for x, (key, high) in row:
        name = key[0]; roofs, side, edge = HOUSE[name]; same = lambda i, j: built.get((x + i, y + j), (None,))[0] == key
        if not same(0, 1):  # The wall that faces us
            for up in range(high): a.dot(x, y - up, wall(name, x, up, key[1:]) or side)
        c = roofs[int(chance(*key[1:], 3) * len(roofs))]
        if not same(0, 1) or not same(1, 0): c = edge
        elif name == "span" and (x + y) % 4 == 0: c = SPAN[1]
        elif name == "foundry" and (x - y // 3) % 4 == 0: c = FIRE[2]
        a.dot(x, y - high, c)


# --- The things you would know each district by --------------------------------

def landmarks(a):
    def stalls():
        for i, (x, y) in enumerate(((122, 183), (132, 186), (142, 189), (125, 193), (135, 196))):
            a.rect(x, y - 2, 8, 4, LOW[0]); a.rect(x + 1, y, 6, 1, (LAMP[2], WASH[3])[i % 2]); [a.rect(x + j, y - 5, 1, 3, WASH[0] if j % 4 < 2 else WASH[1]) for j in range(8)]
    def tank(x, y): a.rect(x, y - 3, 1, 4, LOW[0]); a.rect(x + 3, y - 3, 1, 4, LOW[0]); a.rect(x, y - 8, 4, 5, LOW[2]); a.rect(x + 3, y - 8, 1, 5, LOW[4]); a.rect(x + 1, y - 9, 2, 1, LOW[4])
    def line(x0, y0, x1, y1, k):
        ys = a.sag(x0, y0, x1, y1, 1, LOW[4]); [a.rect(i, ys[i] + 1, 2, 2 + i % 2, WASH[(i // 3 + k) % 5]) for i in range(x0 + 2, x1 - 2, 3)]
    def hall():
        x, y = 226, 66; a.rect(x - 13, y - 24, 27, 25, WARD[3]); a.rect(x + 13, y - 24, 1, 25, WARD[4]); a.rect(x - 13, y - 29, 27, 5, WARD[4]); a.rect(x - 13, y - 24, 27, 1, WARD[5]); a.rect(x - 9, y - 22, 19, 21, WARD[1])
        for j, half in enumerate((2, 4, 5, 5, 6, 6, 6, 6, 6, 6, 6, 5, 5, 4, 3, 2)): a.rect(x - half, y - 20 + j, half * 2 + 1, 1, WARD[5])
        a.rect(x - 9, y - 12, 19, 1, HEXA[2]); a.rect(x - 4, y - 2, 9, 3, WARD[0])
    def queue(): [(a.rect(x, y, 1, 2, WARD[0]), a.dot(x, y - 1, WARD[5])) for y in (71,) for x in range(200, 254, 4)]
    def furnace(x, y):
        for j in range(22):
            half = 5 + j * 4 // 22; a.rect(x - half, y - 21 + j, half * 2 + 1, 1, FIRE[2 if j % 6 else 1]); a.rect(x + half - 1, y - 21 + j, 2, 1, FIRE[4])
        a.rect(x - 6, y - 23, 13, 2, FIRE[4]); a.rect(x - 4, y - 25, 9, 2, MOLT[1]); a.rect(x - 2, y - 25, 5, 1, MOLT[2]); [a.rect(x + i, y - 9, 2, 2, MOLT[2]) for i in range(-6, 7, 4)]
        a.rect(x - 4, y - 5, 9, 6, MOLT[0]); a.rect(x - 3, y - 4, 7, 5, MOLT[1]); a.rect(x - 2, y - 3, 5, 4, MOLT[2]); a.rect(x - 1, y - 1, 3, 2, MOLT[3])
    def chimney(x, y, h, n):
        balls = [(x + 1 + round(i * 1.7 + i * i * .06), y - h - 2 - round(i * 1.5), 1.2 + i * .3) for i in range(n)]
        for t, move in ((3, 0), (2, 1)):
            for px, py, r in balls: [a.dot(px + q - move, py + j - move, FIRE[t]) for j in range(-6, 7) for q in range(-6, 7) if hypot(q, j) <= r - move * .8]
        a.rect(x, y - h, 3, h + 1, FIRE[2]); a.rect(x + 2, y - h, 1, h, FIRE[4]); a.rect(x - 1, y - h, 5, 1, FIRE[5]); a.rect(x, y - h + 3, 3, 1, FIRE[4])
    def reading(x, y):
        a.rect(x + 2, y - 12, 1, 13, PAPER[0]); a.rect(x - 1, y - 13, 4, 1, PAPER[0]); a.rect(x - 4, y - 12, 5, 1, FILE[4]); a.rect(x - 5, y - 11, 7, 1, FILE[5]); a.rect(x - 3, y - 10, 3, 1, PAPER[2])
        for px, py, c in light(a, x - 2, y, 7, 2, (FILE[3], FILE[4], FILE[5])): a.dot(px, py, c)
    def lamp():
        for x, y, c in light(a, 240, 141, 13, 6, (DEAD[4], LAMP[0], LAMP[1])): a.dot(x, y, c)
        a.rect(240, 128, 1, 14, DEAD[5]); a.rect(239, 141, 3, 1, DEAD[5]); a.rect(238, 122, 5, 1, DEAD[5]); a.rect(239, 123, 3, 4, LAMP[2]); a.rect(240, 123, 1, 4, LAMP[3])
        [a.dot(x, y, LAMP[1]) for x, y in ((236, 124), (244, 124), (237, 120), (243, 120), (236, 128), (244, 128))]
    return [(196, stalls), (174, lambda: tank(74, 174)), (226, lambda: tank(128, 226)), (206, lambda: tank(168, 200)), (212, lambda: line(108, 204, 126, 206, 0)), (171, lambda: line(140, 166, 160, 168, 2)), (218, lambda: line(140, 213, 158, 210, 4)),
        (180, lambda: tower(a, 146, 178, 11, 34, LOW)), (74, lambda: tower(a, 128, 74, 11, 36, SPAN)), (100, lambda: crane(a, 88, 100, 42, 24, -1)), (52, lambda: crane(a, 144, 52, 32, 20, -1)), (114, lambda: crane(a, 160, 114, 30, 20, -1)),
        (43, lambda: tower(a, 226, 44, 13, 36, WARD)), (66, hall), (72, queue), (70, lambda: furnace(346, 72)), (79, lambda: furnace(378, 80)), (57, lambda: tower(a, 330, 58, 11, 40, FIRE, 3)),
        (40, lambda: chimney(308, 40, 18, 8)), (44, lambda: chimney(350, 44, 20, 9)), (64, lambda: chimney(364, 64, 22, 9)), (92, lambda: chimney(400, 92, 22, 9)), (112, lambda: chimney(418, 112, 20, 8)),
        (170, lambda: tower(a, 334, 170, 11, 38, FILE)), (200, lambda: reading(372, 200)), (226, lambda: reading(334, 230)), (196, lambda: reading(322, 196)), (150, lambda: reading(430, 150)), (141, lamp)]


def broken(a):
    """The bridge out of town that stops in mid-air."""
    a.rect(8, 100, 72, 2, SPAN[4])
    for x in range(10, 78): a.dot(x, 102 + (x % 6 if x % 6 < 3 else 5 - x % 6), SPAN[2])
    a.rect(10, 106, 68, 1, SPAN[1]); a.rect(4, 101, 3, 1, SPAN[3]); a.dot(2, 100, SPAN[3])
    for k in range(5): a.line(45, 70 + k * 4, 45 - 7 * (k + 1), 99, SPAN[2]); a.line(48, 70 + k * 4, 48 + 6 * (k + 1), 99, SPAN[2])
    for x in (44, 48): a.rect(x, 64, 2, 52, SPAN[2]); a.rect(x + 1, 64, 1, 52, SPAN[4])
    for y in (64, 76): a.rect(44, y, 6, 2, SPAN[3])
    a.dot(47, 61, SAFE[3]); a.rect(46, 62, 2, 2, SPAN[2]); [a.dot(x, 99, SAFE[3]) for x in range(14, 78, 9)]


def crane(a, x, y, h, reach, side):
    for j in range(h): a.dot(x, y - j, SAFE[1]); a.dot(x + 2, y - j, SAFE[2]); a.dot(x + 1, y - j, SAFE[1] if j % 3 == 0 else SPAN[0])
    top = y - h; a.rect(min(x, x + side * reach), top, reach + 3, 1, SAFE[2])
    for i in range(0, reach, 2): a.dot(x + 1 + side * (i + 2), top + 1, SAFE[1])
    a.rect(min(x + 1, x + 1 - side * 9), top, 10, 1, SAFE[2]); a.rect(x + 1 - side * 9 - 1, top + 1, 3, 3, SPAN[4])
    a.rect(x, top - 5, 2, 5, SAFE[1]); a.dot(x, top - 6, SAFE[3]); a.line(x + 1, top - 5, x + 1 + side * (reach - 6), top - 1, SAFE[0]); a.line(x, top - 5, x - side * 8, top - 1, SAFE[0])
    hook = x + side * (reach - 5); a.rect(hook, top + 1, 1, 9, SPAN[4]); a.rect(hook - 1, top + 10, 3, 2, SAFE[2]); a.dot(x + side * reach, top - 1, HEXA[2])


# --- Clouds -----------------------------------------------------------------

def air(x, y, tone):
    """Dusk on the left, night in the middle, the storm on the right."""
    t = x / W * 2.6 - .3 + (BAYER[y % 4][x % 4] / 16 - .5) * .22
    return CLOUD[0 if t < .5 else 1 if t < 1.5 else 2][tone]


def cloud(a, cx, foot, wide, seed, lit=2):
    """One cloud with a flat foot, seen from above and in front. The right side of every puff is lit."""
    rng = random.Random(seed); tops = {}; x = cx - wide // 2
    while x < cx + wide // 2:
        t = 1 - abs(x - cx) / (wide / 2 + 1); r = max(3, round(wide * (.1 + .13 * t) * rng.uniform(.8, 1.2)))
        for d in range(-r, r + 1): tops[x + d] = min(tops.get(x + d, foot), round(foot - (r * r - d * d) ** .5 * (.55 + .5 * t)))
        x += max(3, int(r * rng.uniform(.8, 1.2)))
    for x, top in tops.items():
        ahead = tops.get(x + 2, foot)
        for y in range(top, foot):
            d = y - top; tone = lit if d < 1 and ahead >= top else lit - 1
            if d < 4 and ahead > top + 1: tone = lit
            a.dot(x, y, air(x, y, tone))


def sky():
    a = Art(W, H); rng = random.Random(17)
    for y in range(H):
        for x in range(W): a.dot(x, y, air(x, y, 0))
    for row, foot in enumerate(range(12, 296, 17)):
        for k in range(8): cloud(a, k * 68 + row % 2 * 34 + rng.randint(-16, 16), foot + rng.randint(-5, 5), rng.choice((22, 32, 44, 56)), row * 10 + k)
    return a


# --- Shared shapes ----------------------------------------------------------

def zone(x, y, w, h): return {(i, j) for i in range(x, x + w) for j in range(y, y + h)}


def tower(a, x, y, w, h, ramp, t=2):
    """The H.E.X.A's tower: a pointed slab with the mark on it. One in every district."""
    half = w // 2
    for j in range(h):
        k = min(half, j + 1) if j < half else half
        a.rect(x - k, y - h + 1 + j, k * 2 + 1, 1, ramp[t]); a.dot(x - k, y - h + 1 + j, ramp[t - 1]); a.rect(x + k - 1, y - h + 1 + j, 2, 1, ramp[t + 1]); a.dot(x + k, y - h + 1 + j, ramp[t + 2])
    for j in range(half + 13, h - 2, 4): a.rect(x - half + 2, y - h + 1 + j, w - 5, 1, ramp[t - 1])
    mark(a, x, y - h + half + 6)


def mark(a, x, y):
    a.hexagon(x, y, 4, HEXA[1], HEXA[0]); a.rect(x, y - 1, 1, 3, HEXA[2]); a.rect(x - 1, y, 3, 1, HEXA[2]); a.dot(x, y, HEXA[3])


def light(a, cx, cy, rx, ry, steps):
    """A flat pool of light in hard rings. steps: colours from the outside in."""
    for k, c in enumerate(steps):
        f = 1 - k / len(steps)
        for y in range(round(cy - ry * f), round(cy + ry * f) + 1):
            for x in range(round(cx - rx * f), round(cx + rx * f) + 1):
                if ((x - cx) / (rx * f)) ** 2 + ((y - cy) / (ry * f)) ** 2 <= 1: yield x, y, c


def gates(a):
    """The towers and cables of the bridge, in front of whoever crosses it."""
    def portal(y, h, half, sign):
        """One of the towers the road goes through."""
        for s in (-1, 1):
            x = 240 + s * half - 2; a.rect(x, y - h, 5, h + 12, STORM[2]); a.rect(x, y - h, 1, h + 12, STORM[1]); a.rect(x + 3, y - h, 1, h + 10, STORM[3]); a.rect(x + 4, y - h, 1, h + 10, STORM[4])
            a.rect(x - 1, y - h - 1, 7, 2, STORM[4]); a.rect(x + 2, y - h - 4, 1, 3, STORM[3]); a.rect(x + 2, y - h - 5, 1, 1, HEXA[2])
        for j in ((h - 3), (h - 13)): a.rect(240 - half + 3, y - j, half * 2 - 5, 3, STORM[3]); a.rect(240 - half + 3, y - j, half * 2 - 5, 1, STORM[5])
        if sign: mark(a, 240, y - h + 9)
    def cables(y0, h0, w0, y1, h1, w1, drop):
        for s in (-1, 1):
            n = 40; old = None
            for i in range(n + 1):
                t = i / n; x, y = round(240 + s * (w0 + (w1 - w0) * t)), round(y0 - h0 + (y1 - h1 - y0 + h0) * t + drop * 4 * t * (1 - t)); foot = round(y0 + (y1 - y0) * t)
                if (x, y) != old: a.dot(x, y, STORM[4])
                if i % 5 == 0: a.rect(x, y + 1, 1, max(0, foot - y - 1), STORM[2])
                old = (x, y)
    cables(158, 6, 9, 172, 24, 13, 3); portal(172, 25, 13, False)
    cables(172, 25, 13, 200, 30, 16, 7); portal(200, 31, 16, True); cables(200, 31, 16, 215, 6, 26, 1)


def city(way=False):
    """The whole picture. way: with the packet's route on it, under what stands in front of it."""
    a = sky(); land, border = plan(); roads, rails, on = curve(WAY), curve(RAIL), along(ON[:1] + curve(ON[:-1]) + ON[-2:]); path = [q for q in roads + rails + on]
    broken(a)
    wide = lambda pts, r: {(x + i, y + j) for x, y in pts for i in range(-r, r + 1) for j in range(-r, r + 1)}
    lava = [curve(p) for p in LAVA]; river = {(x + i, y + j) for p in lava for x, y in p for i in (-1, 0, 1, 2) for j in (0, 1)} & set(land); avenue = wide(path, 2)
    # Rock: every edge that faces us drops into the clouds.
    for (x, y), name in land.items():
        if (x, y + 1) in land: continue
        deep = 15 if all((x, y + j) not in land for j in range(1, 40)) else 8
        for d in range(1, deep + 1):
            if (x, y + d) in land: break
            c = FLOOR[name][3] if (x // 5 + d // 4) % 3 else FLOOR[name][0]
            if d == 1: c = FLOOR[name][2]
            if d > deep - 2: c = "0a0a16"
            if (x, y) in river: c = MOLT[2 if (x * 3 + d) % 5 else 3]
            a.dot(x, y + d, c)
    edge = {(x, y) for x, y in land if any((x + i, y + j) not in land for i, j in ((0, 1), (0, -1), (1, 0), (-1, 0)))}
    for (x, y), name in land.items():
        g = FLOOR[name]; a.dot(x, y, g[4] if (x, y) in edge else g[2] if (x, y) in avenue or (x, y) in border else g[1])
    for x, y in river:
        inner = (x + 1, y) in river and (x - 1, y) in river; a.dot(x, y, MOLT[2] if inner and (x * 3 + y * 5) % 9 else MOLT[1] if not inner else MOLT[3])
    # Where the way leaves the ground there is a bridge.
    for x, y in path:
        if (x, y) not in land and not (abs(x - 240) < 4 and y < 214): a.rect(x - 3, y - 2, 7, 5, STORM[3]); a.dot(x - 3, y, STORM[5]); a.dot(x + 3, y, STORM[5])
    for x, y in rails: a.rect(x - 1, y - 1, 4, 4, STORM[1])
    for x, y in rails[::3]: a.rect(x - 1, y, 4, 1, PAPER[0])
    for x, y in rails: a.dot(x, y, STORM[4]); a.dot(x + 1, y + 1, STORM[4])
    road(a)
    square = zone(118, 176, 38, 22) | zone(196, 64, 60, 12) | {(x, y) for x, y in land if hypot(x - 240, (y - 141) * 2) < 14}
    clear = wide(edge, 1) | border | avenue | wide(river, 1) | square; built = houses(land, clear); rows = {}
    for (x, y), v in sorted(built.items()): rows.setdefault(y, []).append((x, v))
    things = sorted(landmarks(a), key=lambda t: t[0])
    for y in range(H):
        draw_row(a, y, rows.get(y, ()), built)
        while things and things[0][0] <= y: things.pop(0)[1]()
    if way: route(a, path)
    gates(a); train(a, rails)
    for x, foot, w, k in ((30, 196, 40, 70), (70, 252, 60, 71), (444, 190, 44, 73), (420, 250, 60, 74), (150, 270, 60, 77), (330, 274, 60, 78), (240, 276, 60, 79), (20, 150, 40, 80), (464, 120, 36, 81)): cloud(a, x, foot, w, k, 3 if k % 3 == 0 else 2)
    return a


def road(a):
    """Skybridge itself: the only way into Blackout, wider towards us."""
    for y in range(152, 218):
        half = 7 + max(0, y - 157) // 14; a.rect(240 - half, y, half * 2 + 1, 1, STORM[2] if y % 5 else STORM[1]); a.dot(240 - half, y, STORM[4]); a.dot(240 + half, y, STORM[5])
        if y % 9 == 0: a.dot(240 - half, y, HEXA[2]); a.dot(240 + half, y, HEXA[2])


def train(a, rails):
    """The armoured freight, on its way to the Archive."""
    for k in range(5):
        x, y = rails[len(rails) - 22 - k * 7]; a.rect(x - 2, y - 4, 6, 6, FILE[3]); a.rect(x - 2, y - 4, 6, 2, FILE[5]); a.rect(x - 2, y + 1, 6, 1, FILE[0]); a.dot(x + 1, y - 1, LAMP[2] if k == 0 else HEXA[2] if k == 2 else PAPER[0])


GLYPHS = dict(zip("ABCDEFGHIJKLMNOPQRSTUVWXYZ1234567-", (
    ".##.#..######..##..#", "###.#..####.#..####.", ".####...#...#....###", "###.#..##..##..####.", "#####...###.#...####", "#####...###.#...#...",
    ".####...#.###..#.###", "#..##..######..##..#", "#####", "..##...#...##..#.##.", "#..##.#.##..#.#.#..#", "#...#...#...#...####",
    "#...###.###.#.##...##...#", "#..###.##.###..##..#", ".##.#..##..##..#.##.", "###.#..####.#...#...", ".##.#..##..##.#..#.#", "###.#..####.#.#.#..#",
    ".####....##....####.", "###.#..#..#..#.", "#..##..##..##..#.##.", "#...##...#.#.#..#.#...#..", "#...##...##.#.###.###...#", "#..##..#.##.#..##..#", "#.##.#.#..#..#.", "####...#.##.#...####",
    ".#.##..#..#.###", "###....#.##.#...####", "###....#.##....####.", "#..##..#####...#...#", "#####...###....####.", ".##.#...###.#..#.##.", "####...#..#..#...#..", "......###......")))


def text(a, x, y, words, c, shade="0a0a16", big=1):
    """Five pixels high (times big) with a dark edge. Returns where it ended."""
    dots = []
    for ch in words.upper():
        if ch == " ": x += 3 * big; continue
        g = GLYPHS[ch]; w = len(g) // 5; dots += [(x + i % w * big + p, y + i // w * big + q) for i, k in enumerate(g) if k == "#" for p in range(big) for q in range(big)]; x += (w + 1) * big
    solid = set(dots)
    for i, j in dots: [a.dot(i + p, j + q, shade) for p in (-1, 0, 1) for q in (-1, 0, 1) if (i + p, j + q) not in solid]
    for i, j in dots: a.dot(i, j, c)
    return x - 1


def width(words): return sum(3 if ch == " " else len(GLYPHS[ch]) // 5 + 1 for ch in words.upper()) - 1


def label(a, cx, y, n, words, c):
    x = cx - (width(words) + 12) // 2
    a.rect(x, y - 2, 9, 9, "0a0a16"); a.rect(x + 1, y - 1, 7, 7, c); g = GLYPHS[n]; w = len(g) // 5
    for i, k in enumerate(g):
        if k == "#": a.dot(x + 1 + (8 - w) // 2 + i % w, y + i // w, "0a0a16")
    text(a, x + 12, y, words, c)


def route(a, whole):
    """The Breakline itself: a broken line of light."""
    whole = along(whole); lit = [q for i, q in enumerate(whole) if i % 9 < 6]
    for x, y in lit: [a.dot(x + i, y + j, LINE[0]) for i in (-1, 0, 1, 2) for j in (-1, 0, 1, 2)]
    for x, y in lit: [a.dot(x + i, y + j, LINE[1]) for i in (0, 1) for j in (0, 1)]
    for x, y in lit: a.dot(x + 1, y, LINE[2])
    x, y = whole[0]; a.disc(x + 1, y + 1, 4.5, [LINE[0]] * 6); a.disc(x + 1, y + 1, 3.5, [LINE[1]] * 6); a.disc(x + 1, y + 1, 1.5, [LINE[2]] * 6)


def names(a):
    label(a, 124, 224, "1", "The Lowline", LOW[5]); label(a, 112, 86, "2", "The Span", SAFE[2]); label(a, 226, 92, "3", "Signal Ward", WARD[5])
    label(a, 362, 108, "4", "The Foundry", MOLT[1]); label(a, 384, 206, "5", "The Archive", FILE[5]); label(a, 240, 238, "6", "Skybridge", STORM[5]); label(a, 240, 112, "7", "Blackout", "7680b0")
    w = width(CITY) * 2 + 16; a.rect(8, 8, w, 22, "0a0a16")
    for x, y, i, j in ((8, 8, w, 1), (8, 29, w, 1), (8, 8, 1, 22), (7 + w, 8, 1, 22)): a.rect(x, y, i, j, WARD[2])
    text(a, 16, 14, CITY, LAMP[2], big=2)


def snap(im):
    """Only colours from the ramps above."""
    ramp = [rgb(c) for c in dict.fromkeys(PALETTE + ["0a0a16", "7680b0"])]; near = {}
    im = im.convert("RGB"); p = im.load()
    for y in range(H):
        for x in range(W):
            c = p[x, y]
            if c not in near: near[c] = min(ramp, key=lambda q: sum((i - j) ** 2 for i, j in zip(c, q)))
            p[x, y] = near[c]
    return im


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for name in ("city_map_clean", "city_map"):
        a = city(name == "city_map")
        if name == "city_map": names(a)
        im = snap(a.im); im.save(OUT / f"{name}_native.png"); im.resize((W * SCALE, H * SCALE), 0).save(OUT / f"{name}.png")
        print(name, im.size, len(im.getcolors(1 << 16)), "colours")
