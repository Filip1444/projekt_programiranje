"""The city of the endless Run: eight landmark buildings, the towers behind them,
the roof under the runner and the things standing on it. All original.

Backdrops are drawn at half size. The near layer is 960 wide so a building only
comes round again every 1920 screen pixels. Its flat roofs are listed in
rooftop-pursuit/global/city_life.gd ("run"), for the people walking on them.
Rebuild: py SPRITES-suggestions/global/source/city.py
"""
from artkit import *
import artkit

WALL = ["070a1a", "0c1128", "131a3a", "1d2750", "2f3d70", "5265a0"]
BRICK = ["0f0818", "190f28", "27183a", "3a2450", "57376e", "8a5f9c"]
METAL = ["0a1220", "111d30", "1b2c44", "2a4460", "47698a", "86b0c8"]
CYAN = ["0b2a3c", "10475a", "18788c", "28b4c0", "6ff0ec", "d8fffb"]
PINK = ["2c0b2e", "561347", "93205f", "dc3c84", "ff7fae", "ffd9e6"]
AMBER = ["2e1622", "5c2c28", "9c5230", "e08c3c", "ffc868", "fff0b8"]
LEAF = ["08201f", "0e3a30", "186048", "2f9464", "70cf8c", "d2ffd0"]
HAZE = "0a0e24"
# Letters for shop signs, 3x5.
GLYPHS = {"A": "75755", "D": "65556", "E": "74647", "L": "44447", "N": "65555", "O": "75557", "R": "65655", "S": "74717", "Y": "55222", "2": "71747", "4": "55711", "H": "55755", "I": "72227", "T": "72222", "P": "75744", "K": "55655", "M": "57755"}


class Art(artkit.Art):
    def save(self, name): super().save("city", name)

    def word(self, x, y, text, c, down=False):
        for k, ch in enumerate(text):
            ox, oy = (0, k * 7) if down else (k * 4, 0)
            for j, bits in enumerate(GLYPHS.get(ch, "00000")):
                for i in range(3):
                    if int(bits) >> (2 - i) & 1: self.dot(x + ox + i, y + oy + j, c)

    def halo(self, x, y, w, h, c, r=7, strength=70):
        """Neon spill on walls that are already there."""
        for v in range(y - r, y + h + r):
            for u in range(x - r, x + w + r):
                d = max(x - u, u - x - w + 1, y - v, v - y - h + 1, 0)
                if 0 < d <= r and 0 <= v < self.h and self.p[u % self.w, v][3]: self.dot(u, v, c, int(strength * (1 - d / (r + 1))) // 14 * 14)

    def block(self, x, top, w, ramp, t=1):
        """A building's body, lit along its right edge, with a parapet."""
        self.rect(x, top, w, self.h - top, ramp[t]); self.rect(x, top, 4, self.h - top, ramp[t - 1])
        self.rect(x + w - 2, top, 2, self.h - top, ramp[t + 1]); self.rect(x + w - 1, top, 1, self.h - top, ramp[t + 2])
        self.rect(x - 2, top, w + 4, 5, ramp[t + 1]); self.rect(x - 2, top, w + 4, 1, ramp[t + 3]); self.rect(x - 2, top + 5, w + 4, 2, ramp[0])

    def tank(self, x, foot, w=16, ramp=BRICK):
        """Water tank on legs."""
        for k in (1, w // 2, w - 2): self.rect(x + k, foot - 9, 1, 9, ramp[3])
        self.line(x + 1, foot - 1, x + w - 2, foot - 8, ramp[2])
        for k in range(w): self.rect(x + k, foot - 24, 1, 15, ramp[1 + (k > w * .3) + (k > w * .75)])
        for y in (foot - 21, foot - 13): self.rect(x, y, w, 1, ramp[1])
        self.poly([(x - 1, foot - 24), (x + w // 2, foot - 30), (x + w + 1, foot - 24)], ramp[3]); self.line(x + w // 2, foot - 30, x + w, foot - 25, ramp[4])

    def aircon(self, x, y, ramp=METAL):
        self.box(x, y, 11, 8, ramp, 1); self.disc(x + 4.5, y + 4, 2.6, [ramp[0]] * 3 + [ramp[2]] * 3); self.rect(x + 8, y + 2, 2, 1, ramp[3]); self.rect(x + 8, y + 4, 2, 1, ramp[3])

    def mast(self, x, foot, tall, ramp=METAL, lamp="ff5a6e"):
        self.rect(x, foot - tall, 1, tall, ramp[3])
        for k in range(4, tall - 3, 7): self.rect(x - 2, foot - k - 2, 5, 1, ramp[2 + k % 2])
        self.rect(x - 1, foot - tall - 2, 3, 2, lamp)


def window(a, x, y, w, h, glass, rng, blind=True):
    """glass: a ramp for a lit room, or None for a dark one."""
    a.rect(x - 1, y - 1, w + 2, h + 2, WALL[0])
    if glass is None: a.rect(x, y, w, h, "101a35"); a.rect(x + w - 2, y, 1, h // 2, "1b2a4d"); return
    a.rect(x, y, w, h, glass[2]); a.rect(x, y, w, 1, glass[3])
    style = rng.randrange(4)
    if blind and style == 0:
        for j in range(1, h, 2): a.rect(x, y + j, w, 1, glass[1])
    elif style == 1: a.rect(x, y, max(1, w // 3), h, glass[1])
    elif style == 2 and w > 5: a.rect(x + w // 2, y + h - 4, 2, 4, glass[0]); a.dot(x + w // 2, y + h - 5, glass[0])  # Somebody is home
    a.rect(x, y + h - 1, w, 1, glass[1])


# --- Backdrops ---------------------------------------------------------------

def far():
    a = Art(640, 270, True); rng = random.Random(11)
    stops = [(0, "060818"), (60, "0b0f2a"), (110, "171845"), (150, "2c2362"), (182, "4a2f78"), (210, "362460"), (270, "14122f")]
    for y in range(270):
        for x in range(640):
            v = max(0, min(269, int((y + (BAYER[y % 4][x % 4] / 16 - .5) * 9) / 6) * 6))
            for (y0, c0), (y1, c1) in zip(stops, stops[1:]):
                if y0 <= v <= y1: a.dot(x, y, mix(rgb(c0), rgb(c1), (v - y0) / (y1 - y0))); break
    for _ in range(90): a.dot(rng.randrange(640), int(rng.random() ** 1.6 * 120), rng.choice(["39437c", "5a68a8", "a9b8ea"]))
    # A torn moon: the line through it never joins.
    cx, cy = 452, 58
    for y in range(-25, 26):
        for x in range(-25, 26):
            d = hypot(x + .5, y + .5)
            if d <= 24 and not (abs(x * .45 + y - 2) < 1.6 and abs(x) > 3):
                a.dot(cx + x, cy + y, "a99fd6" if x - y > 12 else "8a80bf" if x - y > -8 else "675f9e")
    for ox, oy, r in ((-8, -9, 4), (6, 9, 3), (11, -7, 2), (-12, 7, 2)): a.disc(cx + ox, cy + oy, r, ["5c5592", "5c5592", "766dad", "766dad", "766dad", "766dad"])
    for y, x, w in ((74, 380, 74), (77, 402, 96), (92, 40, 120), (95, 74, 60), (66, 214, 50)): a.rect(x, y, w, 1, "4b4486", 170); a.rect(x + 9, y + 1, w - 24, 1, "3a3570", 150)
    # Two ranks of distant towers.
    for body, edge, lamp, low, high, wide in (("2a2560", "4c4390", "6f62b4", 138, 172, (12, 26)), ("1a1a48", "343678", "5a78b8", 126, 184, (14, 30))):
        x = 0
        while x < 640:
            w = min(rng.randint(*wide), 640 - x); w = 640 - x if 640 - x - w < 9 else w; top = rng.randint(low, high); cap = rng.randrange(5)
            a.rect(x, top, w - 1, 270 - top, body); a.rect(x + w - 2, top, 1, 270 - top, edge); a.rect(x, top, w - 1, 1, edge)
            if cap == 0: a.rect(x + 3, top - 5, w - 7, 5, body); a.rect(x + 3, top - 5, w - 7, 1, edge)
            elif cap == 1: a.rect(x + w // 2, top - 13, 1, 13, edge); a.dot(x + w // 2, top - 14, "ff6f8c")
            elif cap == 2: a.poly([(x, top), (x + w - 1, top - 9), (x + w - 1, top)], body); a.line(x, top, x + w - 2, top - 9, edge)
            for yy in range(top + 5, 226, 4):
                for xx in range(x + 3, x + w - 4, 3):
                    if rng.random() < .2: a.dot(xx, yy, lamp)
            x += w
    # HEXA's spire stands over all of it.
    a.poly([(207, 270), (212, 108), (219, 72), (226, 108), (231, 270)], "15153e"); a.line(219, 73, 226, 108, "5b53a0"); a.line(226, 108, 230, 232, "3b3a7e"); a.rect(219, 58, 1, 16, "5b53a0")
    a.mark(219, 116, 6, "c33f74", "ff8fae"); a.glow(219, 116, 16, "dc3c84", .3)
    for y in range(204, 270): a.rect(0, y, 640, 1, "121331", min(225, (y - 204) * 5))
    a.save("far"); return a


def mid():
    a = Art(640, 270, True); rng = random.Random(29)
    plan = [(0, 62, 128), (66, 44, 92), (114, 78, 140), (196, 50, 106), (250, 70, 132), (324, 40, 84), (368, 84, 144), (456, 52, 112), (512, 66, 136), (582, 52, 98)]
    for k, (x, w, top) in enumerate(plan):
        body, dark, edge = (("141838", "0e1129", "39437c"), ("191636", "110f28", "4c3c7c"))[k % 2]
        a.rect(x, top, w, 270 - top, body); a.rect(x, top, 5, 270 - top, dark); a.rect(x + w - 1, top, 1, 270 - top, edge); a.rect(x - 1, top, w + 2, 3, "232a58"); a.rect(x - 1, top, w + 2, 1, edge)
        kind = k % 5
        if kind == 0:  # Lit floors
            for y in range(top + 9, 236, 9):
                n = rng.randrange(8, w - 16); a.rect(x + 8, y, w - 14, 3, "1e2650"); a.rect(x + 8 + rng.randrange(4), y, n, 3, "2f5a86" if y % 2 else "294a78")
        elif kind == 1:  # Twin light shafts and a crown
            a.rect(x + 8, top - 12, w - 16, 12, body); a.rect(x + 8, top - 12, w - 16, 1, edge); a.rect(x + w // 2, top - 34, 1, 22, edge); a.rect(x + w // 2 - 1, top - 35, 3, 2, "e0587f")
            for q in (w // 3, 2 * w // 3):
                a.rect(x + q, top + 8, 2, 140, "2a7f9a")
                for y in range(top + 8, 230, 11): a.rect(x + q, y, 2, 2, body)
        elif kind == 2:  # Flats
            for y in range(top + 9, 232, 10):
                for q in range(x + 9, x + w - 9, 9): a.rect(q, y, 5, 5, rng.choice(["0d1029", "0d1029", "1f2850", "8a5a48", "35568a", "6c3468"]))
            a.rect(x + 12, top - 8, 15, 8, body); a.rect(x + 12, top - 8, 15, 1, edge)
        elif kind == 3:  # Leaning glass
            a.poly([(x, top), (x + w, top - 16), (x + w, top + 1), (x, top + 1)], body); a.line(x, top, x + w - 1, top - 16, edge)
            for q in range(x + 8, x + w - 4, 8): a.rect(q, top + 5, 1, 160, "26305f")
            for y in range(top + 12, 236, 14): a.rect(x + 5, y, w - 6, 1, "26305f")
            for q, y in ((9, 26), (17, 26), (25, 54), (9, 68), (33, 82)):
                if q < w - 9: a.rect(x + q, top + y + 1, 7, 13, "2b5f86")
        else:  # A screen nobody watches
            a.rect(x + 9, top + 12, w - 18, 30, "0a0c20"); a.rect(x + 10, top + 13, w - 20, 28, "4a2160")
            for y in range(top + 14, top + 41, 3): a.rect(x + 10, y, w - 20, 1, "381a4e")
            m = x + w // 2; a.line(m - 12, top + 27, m - 3, top + 27, "e0587f"); a.line(m - 3, top + 27, m, top + 21, "e0587f"); a.line(m + 3, top + 33, m + 6, top + 27, "e0587f"); a.line(m + 6, top + 27, m + 13, top + 27, "e0587f")
            for y in range(top + 52, 236, 8): a.rect(x + 9, y, w - 18, 2, "20285a")
    for (x0, y0, x1, y1) in ((62, 150, 114, 158), (246, 146, 324, 152), (452, 152, 512, 148)): a.sag(x0, y0, x1, y1, 9, "2f3768")
    for y in range(176, 270): a.rect(0, y, 640, 1, "0d1029", min(215, (y - 176) * 4))
    a.save("mid"); return a


def stacks(a, x, top, rng):
    """Housing: a balcony each, all of them full."""
    w = 112; a.block(x, top, w, BRICK)
    for y in range(top + 14, a.h, 24):
        a.rect(x + 4, y + 17, w - 6, 1, BRICK[0])
        for k in range(4):
            q = x + 9 + k * 26; window(a, q, y, 8, 11, rng.choice([None, None, AMBER, AMBER, CYAN, PINK]), rng); window(a, q + 11, y, 6, 11, rng.choice([None, None, None, AMBER]), rng)
            a.rect(q - 3, y + 12, 23, 2, BRICK[3]); a.rect(q - 3, y + 12, 23, 1, BRICK[4])
            for r in range(0, 23, 3): a.rect(q - 3 + r, y + 7, 1, 5, BRICK[2])
            a.rect(q - 3, y + 7, 23, 1, BRICK[3]); pick = rng.randrange(6)
            if pick == 0: a.aircon(q + 9, y + 4)
            elif pick == 1:  # Washing
                for r, c in ((0, "5b6aa0"), (6, "9a4a72"), (12, "3f7f8c")): a.rect(q + r, y + 8, 4, 6, c); a.rect(q + r, y + 8, 4, 1, "a9b8d8")
            elif pick == 2:
                for r in (1, 5, 13): a.rect(q + r, y + 5, 3, 3, LEAF[2]); a.dot(q + r + 1, y + 4, LEAF[3])
    a.rect(x + 34, top - 14, 26, 14, BRICK[1]); a.rect(x + 33, top - 15, 28, 2, BRICK[3]); a.rect(x + 41, top - 10, 8, 10, BRICK[0]); a.rect(x + 44, top - 13, 3, 1, AMBER[4])
    a.tank(x + 80, top); a.tank(x + 8, top, 14)


def relay(a, x, top, rng):
    """The old relay: a stepped tower still sending into nothing."""
    w = 90
    a.block(x, top + 62, w, WALL); a.block(x + 13, top + 24, w - 26, WALL); a.block(x + 25, top, w - 50, WALL, 2)
    for q in range(x + 20, x + w - 18, 12):
        for y in range(top + 36, a.h, 4): a.rect(q, y, 3, 3, CYAN[2] if (y // 4 + q) % 9 else CYAN[4])
    for y in range(top + 78, a.h, 16):
        for q in (x + 6, x + w - 14): window(a, q, y, 7, 8, rng.choice([None, CYAN, None]), rng)
    for k in range(3): a.rect(x + 30 + k * 11, top + 9, 7, 9, CYAN[1]); a.rect(x + 30 + k * 11, top + 9, 7, 1, CYAN[3])
    a.mast(x + 45, top, 24); a.rect(x + 34, top - 9, 1, 9, METAL[3])
    a.poly([(x + 26, top - 18), (x + 41, top - 10), (x + 35, top - 5), (x + 27, top - 9)], METAL[3]); a.line(x + 26, top - 18, x + 41, top - 10, METAL[5]); a.line(x + 33, top - 14, x + 37, top - 20, METAL[4]); a.dot(x + 37, top - 21, "ff5a6e")
    a.box(x + w - 6, top + 74, 12, 44, WALL, 2); a.rect(x + w - 5, top + 75, 10, 42, CYAN[0]); a.word(x + w - 2, top + 79, "RELAY", CYAN[4], True); a.halo(x + w - 6, top + 74, 12, 44, CYAN[3], 6, 60)


def noodles(a, x, top, rng):
    """The night kitchen, open since before the lamps went out."""
    w = 118; a.block(x, top, w, BRICK, 2)
    for y in range(top + 40, a.h, 26):
        for k in range(5): window(a, x + 10 + k * 21, y, 13, 12, rng.choice([AMBER, None, AMBER, PINK, None]), rng); a.rect(x + 9 + k * 21, y + 13, 15, 1, BRICK[4])
        a.rect(x + 4, y + 19, w - 6, 1, BRICK[1])
    # Sign box along the front.
    a.box(x + 8, top + 11, 72, 17, WALL, 1); a.rect(x + 9, top + 12, 70, 15, PINK[0]); a.word(x + 30, top + 17, "NOODLES", PINK[4]); a.rect(x + 29, top + 24, 28, 1, PINK[3])
    a.poly([(x + 13, top + 19), (x + 25, top + 19), (x + 22, top + 25), (x + 16, top + 25)], AMBER[3]); a.rect(x + 13, top + 19, 12, 1, AMBER[4])
    for k in (16, 19, 22): a.line(x + k, top + 17, x + k + 1, top + 14, AMBER[4])
    for k, c in ((62, 3), (66, 4), (70, 3)): a.rect(x + k, top + 17, 2, 6, CYAN[c])
    a.halo(x + 8, top + 11, 72, 17, PINK[3], 8, 84)
    for k in range(9):  # Striped awning
        c = (PINK, AMBER)[k % 2]; a.poly([(x + 8 + k * 12, top + 32), (x + 20 + k * 12, top + 32), (x + 19 + k * 12, top + 38), (x + 6 + k * 12, top + 38)], c[2]); a.rect(x + 8 + k * 12, top + 32, 12, 1, c[3])
    a.box(x + 88, top + 9, 20, 20, METAL, 1); a.disc(x + 98, top + 19, 7, [METAL[0]] * 3 + [METAL[2]] * 3)
    for k in range(4): a.line(x + 98, top + 19, x + 98 + round(6 * cos(k * pi / 2 + .5)), top + 19 + round(6 * sin(k * pi / 2 + .5)), METAL[3])
    for q, tall in ((90, 24), (98, 16)): a.rect(x + q, top - tall, 6, tall, METAL[2]); a.rect(x + q + 5, top - tall, 1, tall, METAL[4]); a.rect(x + q - 1, top - tall - 2, 8, 3, METAL[3])
    for k, s in enumerate((3, 4, 5, 4)): a.disc(x + 93 + k * 4, top - 30 - k * 6, s, ["1d2348", "1d2348", "262d58", "262d58", "303869", "303869"])
    for k in range(3): a.sag(x + 6 + k * 26, top - 9, x + 32 + k * 26, top - 9, 4, BRICK[3]); a.rect(x + 6 + k * 26, top - 10, 1, 10, BRICK[3]); a.disc(x + 19 + k * 26, top - 3, 2.2, [PINK[2], PINK[3], PINK[3], PINK[4], PINK[4], PINK[5]])
    a.rect(x + 84, top - 10, 1, 10, BRICK[3])


def capsules(a, x, top, rng):
    """Rooms by the hour, bolted on wherever they fitted."""
    w = 88; a.block(x + 6, top, w - 12, METAL)
    a.rect(x + 40, top - 26, 9, 26, METAL[1]); a.rect(x + 48, top - 26, 1, 26, METAL[3]); a.rect(x + 39, top - 27, 11, 2, METAL[4])
    for r, y in enumerate(range(top + 10, a.h, 19)):
        for k in range(3):
            q = x + (1 if r % 2 else 5) + k * 28 + (2 if k == 2 else 0); a.rect(q + 1, y + 16, 26, 1, METAL[0]); a.box(q, y, 26, 16, METAL, 1 + (r * 3 + k) % 4 // 2); a.rect(q + 1, y + 13, 24, 1, METAL[1])
            lit = rng.choice([None, AMBER, CYAN, None, PINK, AMBER]); ramp = lit or ["0a1428", "0f1c36", "142544", "1c3258", "24406a", "24406a"]
            a.disc(q + 10, y + 7.5, 5.6, [METAL[0]] * 5 + [METAL[4]]); a.disc(q + 10, y + 7.5, 4.2, [ramp[1], ramp[1], ramp[2], ramp[2], ramp[3], ramp[3]])
            if lit: a.rect(q + 7, y + 9, 6, 1, ramp[1])
            a.rect(q + 19, y + 4, 4, 1, METAL[4]); a.rect(q + 19, y + 7, 4, 1, METAL[0]); a.dot(q + 22, y + 10, "ff5a6e" if lit else LEAF[4])
    a.box(x + w - 8, top + 26, 12, 49, WALL, 2); a.rect(x + w - 7, top + 27, 10, 47, AMBER[0]); a.word(x + w - 4, top + 31, "SLEEP", AMBER[4], True); a.rect(x + w - 5, top + 67, 6, 1, AMBER[3]); a.halo(x + w - 8, top + 26, 12, 49, AMBER[3], 6, 56)
    a.mast(x + 20, top, 16)


def garage(a, x, top, rng):
    """Open decks of parked haulers, with the ramp down the middle."""
    w = 142; a.block(x, top, w, WALL)
    for r, y in enumerate(range(top + 12, a.h, 25)):
        a.rect(x + 5, y, w - 9, 17, WALL[0]); a.rect(x + 5, y + 17, w - 7, 4, WALL[2]); a.rect(x + 5, y + 17, w - 7, 1, WALL[4])
        for k in range(3): a.rect(x + 16 + k * 44, y, 22, 1, CYAN[4]); a.rect(x + 14 + k * 44, y + 1, 26, 3, CYAN[0]); a.rect(x + 18 + k * 44, y + 4, 18, 4, CYAN[0], 120)
        for k in range(5):
            q = x + 10 + k * 26
            if rng.random() < .68:  # A parked car, nose either way
                c = rng.choice([PINK, METAL, AMBER, BRICK, CYAN]); a.poly([(q + 4, y + 8), (q + 13, y + 8), (q + 17, y + 12), (q + 1, y + 12)], c[1]); a.rect(q, y + 12, 20, 4, c[2]); a.rect(q, y + 12, 20, 1, c[3]); a.rect(q + 5, y + 9, 7, 2, "0a1020")
                a.rect(q, y + 13, 1, 2, "ff5a6e"); a.rect(q + 19, y + 13, 1, 2, "ffe6a8"); a.rect(q + 3, y + 16, 4, 1, "05070f"); a.rect(q + 13, y + 16, 4, 1, "05070f")
        for k in (0, 47, 94, w - 9): a.rect(x + 4 + k, y, 4, 21, WALL[2]); a.rect(x + 7 + k, y, 1, 21, WALL[3])
        a.rect(x + 9, y + 18, 5, 2, AMBER[3 if r % 2 else 2])
    a.box(x + 14, top - 17, 34, 17, WALL, 1); a.rect(x + 18, top - 12, 11, 12, WALL[0]); a.rect(x + 33, top - 12, 11, 5, CYAN[2]); a.rect(x + 33, top - 12, 11, 1, CYAN[4])
    for k in range(66, w - 8, 18): a.rect(x + k, top - 15, 1, 15, WALL[4]); a.rect(x + k - 3, top - 16, 7, 2, WALL[4]); a.rect(x + k - 2, top - 14, 5, 1, CYAN[5])


def billboard(a, x, top, rng):
    """Brick offices under the Breakline: one stroke, interrupted."""
    w = 92; a.block(x, top, w, BRICK)
    for y in range(top + 13, a.h, 22):
        for k in range(4): window(a, x + 11 + k * 20, y, 10, 13, rng.choice([None, AMBER, None, None, CYAN]), rng); a.rect(x + 9 + k * 20, y + 14, 14, 2, BRICK[3]); a.rect(x + 13 + k * 20, y - 4, 6, 1, BRICK[3])
        for q in range(x + 5, x + w - 3, 7): a.rect(q + y % 3, y + 18, 3, 1, BRICK[2])
    for r, y in enumerate(range(top + 32, a.h, 22)):  # Fire escape
        a.rect(x + 48, y, 40, 2, METAL[3]); a.rect(x + 48, y - 6, 40, 1, METAL[2])
        for q in range(48, 89, 5): a.rect(x + q, y - 6, 1, 6, METAL[2])
        s = (52, 84) if r % 2 else (84, 52); a.line(x + s[0], y + 1, x + s[1], y + 21, METAL[3]); a.line(x + s[0] + 2, y + 1, x + s[1] + 2, y + 21, METAL[2])
    for q in (12, 44, 76): a.rect(x + q, top - 12, 3, 12, METAL[2]); a.line(x + q, top - 1, x + q + 9, top - 11, METAL[1])
    a.box(x - 4, top - 54, 100, 43, METAL, 1); a.rect(x - 1, top - 51, 94, 37, "120a26")
    for y in range(top - 50, top - 14, 3): a.rect(x - 1, y, 94, 1, "1d1038")
    for d, c in ((1, PINK[2]), (0, PINK[4])):
        y = top - 32 + d; a.line(x + 6, y, x + 30, y, c); a.line(x + 30, y, x + 41, y - 13, c); a.line(x + 50, y + 13, x + 60, y, c); a.line(x + 60, y, x + 85, y, c)
    a.rect(x + 45, top - 33, 2, 2, CYAN[4]); a.halo(x - 4, top - 11, 100, 1, PINK[3], 9, 70)
    for q in (10, 44, 78): a.rect(x + q, top - 58, 5, 2, METAL[4]); a.rect(x + q + 2, top - 56, 1, 2, METAL[3])


def gardens(a, x, top, rng):
    """A greenhouse on a block of workshops."""
    w = 128; a.block(x, top, w, METAL)
    for y in range(top + 13, a.h, 21):
        a.rect(x + 8, y, w - 15, 11, WALL[0])
        for k in range(8):
            q = x + 9 + k * 14; lit = rng.choice([LEAF, None, None, AMBER, LEAF, None]); a.rect(q, y + 1, 12, 9, lit[1] if lit else "0f1c33"); a.rect(q, y + 1, 12, 1, lit[3] if lit else "1c3050")
            if lit: a.rect(q + 2, y + 6, 8, 3, lit[2])
        a.rect(x + 4, y + 15, w - 6, 1, METAL[0])
    for k in range(4):  # Creepers over the edge
        q = x + 6 + k * 33
        for j in range(rng.randint(9, 24)): a.rect(q + round(sin(j * .7) * 2), top + 2 + j, 3 - j % 2, 1, LEAF[2 + (j % 3 == 0)])
    l, r, hi = x + 14, x + w - 14, top - 30
    a.poly([(l, top), (l, hi + 11), (l + 24, hi), (r - 24, hi), (r, hi + 11), (r, top)], LEAF[1])
    a.rect(l, top - 8, r - l, 8, LEAF[0])
    for k in range(15):
        q = l + 3 + k * 6 + rng.randrange(3); h = rng.randint(6, 17)
        if q > r - 5: continue
        a.rect(q, top - h, 1, h, LEAF[2])
        for j in range(3): a.rect(q - 2 + j % 2, top - h + j * 3, 4, 2, LEAF[3 if (k + j) % 3 else 4])
    for q in range(l, r + 1, 20): a.rect(q, hi + (11 if q in (l, r) else 1), 1, top - hi, METAL[4]) if q < x + w else None
    a.rect(l, hi + 11, r - l, 1, METAL[4]); a.line(l, hi + 11, l + 24, hi, METAL[5]); a.line(r - 24, hi, r, hi + 11, METAL[5]); a.rect(l + 24, hi, r - l - 48, 1, METAL[5]); a.rect(r, hi + 11, 1, 19, METAL[5])
    for q in (l + 9, l + 49, r - 31): a.line(q, hi + 24, q + 9, hi + 14, LEAF[4], 120)
    a.rect(x - 2, top, w + 4, 1, METAL[4])


def bureau(a, x, top, rng):
    """HEXA's records: no windows, one eye."""
    w = 106; a.poly([(x, a.h), (x, top + 18), (x + 18, top), (x + w - 18, top), (x + w, top + 18), (x + w, a.h)], WALL[1])
    a.poly([(x, a.h), (x, top + 18), (x + 18, top), (x + 24, top), (x + 9, top + 20), (x + 9, a.h)], WALL[0])
    a.line(x + 18, top, x + w - 18, top, WALL[5]); a.line(x + w - 18, top, x + w - 1, top + 17, WALL[5]); a.rect(x + w - 1, top + 18, 1, a.h - top, WALL[3])
    for q in range(x + 16, x + w - 8, 10): a.rect(q, top + 6 if x + 20 < q < x + w - 20 else top + 20, 1, a.h, WALL[0]); a.rect(q + 1, top + 6 if x + 20 < q < x + w - 20 else top + 20, 1, a.h, WALL[2])
    for y in range(top + 86, a.h, 24): a.rect(x + 10, y, w - 12, 2, WALL[0]); a.rect(x + 10, y + 2, w - 12, 1, WALL[3])
    m = x + w // 2 + 2; a.hexagon(m, top + 48, 25, WALL[3], WALL[0]); a.hexagon(m, top + 48, 21, PINK[2], PINK[0]); a.hexagon(m, top + 48, 13, PINK[3], PINK[1]); a.hexagon(m, top + 48, 5, PINK[5], PINK[4]); a.glow(m, top + 48, 34, PINK[3], .28)
    for y in range(top + 94, a.h, 24):
        for q in range(x + 18, x + w - 12, 20):
            a.rect(q, y + 2, 9, 2, PINK[2] if rng.random() < .35 else WALL[2])
    for q, tall in ((26, 15), (34, 24), (w - 34, 19)): a.mast(x + q, top, tall, WALL)


# x, roof height, painter. Roof heights go into city_life.gd.
STREET = [(2, 112, stacks), (124, 58, relay), (224, 140, noodles), (352, 84, capsules), (450, 126, garage), (604, 104, billboard), (706, 134, gardens), (846, 70, bureau)]


def near():
    a = Art(960, 330, True); rng = random.Random(7)
    # Low walls fill the alleys, so the street never opens onto nothing.
    for x, w, top in ((108, 20, 206), (212, 16, 222), (340, 18, 214), (436, 18, 200), (590, 18, 210), (694, 16, 196), (832, 18, 212), (950, 14, 204)):
        a.rect(x, top, w, 330 - top, WALL[0]); a.rect(x, top, w, 1, WALL[3])
        for y in range(top + 8, 300, 14): a.rect(x + 7, y, 4, 5, rng.choice([CYAN[1], WALL[1], AMBER[1]]))
    for x, top, draw in STREET: draw(a, x, top, rng)
    for x0, y0, x1, y1, drop in ((112, 124, 126, 130, 4), (212, 150, 226, 148, 5), (338, 150, 360, 128, 6), (432, 146, 452, 140, 5), (588, 138, 606, 130, 5), (692, 128, 708, 146, 6), (832, 146, 848, 120, 6)):
        a.sag(x0, y0, x1, y1, drop, "33406e"); a.sag(x0, y0 + 5, x1, y1 + 4, drop + 3, "232d54")
    # Night haze behind the runner: lights drop away towards the roof line.
    for y in range(165, 330): a.rect(0, y, 960, 1, HAZE, min(236, 30 + int((y - 165) * 1.5)))
    a.save("near"); return a


# --- The roof, drawn at full size ----------------------------------------------

def roof():
    a = Art(192, 200, True); rng = random.Random(3)
    a.rect(0, 0, 192, 200, WALL[1])
    a.rect(0, 0, 192, 3, METAL[4]); a.rect(0, 3, 192, 8, METAL[2]); a.rect(0, 11, 192, 2, METAL[1]); a.rect(0, 13, 192, 5, WALL[0])
    for x in range(0, 192, 32): a.rect(x, 3, 1, 9, METAL[0]); a.rect(x + 1, 3, 1, 8, METAL[3]); a.rect(x + 5, 6, 2, 2, METAL[4]); a.rect(x + 26, 6, 2, 2, METAL[4])
    for x in range(12, 192, 64): a.rect(x, 6, 10, 2, CYAN[2])
    for x in range(0, 192, 48):  # Pilasters and rooms
        a.rect(x, 18, 9, 182, WALL[2]); a.rect(x, 18, 1, 182, WALL[0]); a.rect(x + 8, 18, 1, 182, WALL[3]); a.rect(x - 1, 18, 11, 4, WALL[3]); a.rect(x - 1, 22, 11, 1, WALL[0])
        for y in (34, 92, 150):
            glass = {(48, 34): AMBER, (144, 92): CYAN, (0, 92): AMBER}.get((x, y))
            a.rect(x + 14, y, 28, 32, WALL[0]); a.rect(x + 13, y + 32, 30, 3, WALL[3]); a.rect(x + 13, y + 35, 30, 1, WALL[0])
            for k in (0, 14):
                a.rect(x + 16 + k, y + 2, 11, 28, glass[0] if glass else "0f1832")
                if glass:
                    for j in range(3, 29, 4): a.rect(x + 16 + k, y + j, 11, 1, glass[1])
                else: a.line(x + 18 + k, y + 14, x + 24 + k, y + 5, "1a2748")
        a.rect(x + 9, 78, 39, 2, WALL[0]); a.rect(x + 9, 80, 39, 1, WALL[2]); a.rect(x + 9, 136, 39, 2, WALL[0]); a.rect(x + 9, 138, 39, 1, WALL[2])
    a.rect(105, 18, 4, 182, METAL[1]); a.rect(108, 18, 1, 182, METAL[3])  # Drainpipe
    for y in range(30, 200, 42): a.rect(103, y, 8, 3, METAL[2])
    for y in range(90, 200): a.rect(0, y, 192, 1, "060918", min(190, (y - 90) * 2))
    a.save("roof"); return a


def ledge():
    """Raised decks, tiled sideways. The game may show only the top rows."""
    a = Art(48, 16, True)
    a.rect(0, 0, 48, 16, METAL[2]); a.rect(0, 0, 48, 2, METAL[5]); a.rect(0, 2, 48, 1, METAL[3]); a.rect(0, 13, 48, 3, METAL[0]); a.rect(0, 12, 48, 1, METAL[3])
    for x in range(0, 48, 12): a.line(x, 11, x + 6, 4, METAL[4]); a.line(x + 6, 4, x + 12, 11, METAL[4]); a.line(x + 2, 11, x + 6, 6, METAL[1]); a.line(x + 6, 6, x + 10, 11, METAL[1])
    for x in (0, 24): a.rect(x, 3, 2, 9, METAL[3]); a.dot(x, 4, METAL[5])
    a.save("ledge"); return a


def crate():
    """Rooftop power unit, 48x53."""
    a = Art(48, 53)
    a.box(2, 47, 44, 6, METAL, 1); a.box(3, 7, 42, 41, METAL, 2); a.box(1, 2, 46, 7, METAL, 3); a.rect(2, 9, 44, 2, METAL[0])
    a.rect(7, 14, 21, 21, INK); a.rect(8, 15, 19, 19, METAL[0])
    for y in range(16, 34, 3): a.rect(8, y, 19, 1, METAL[3])
    a.box(31, 14, 11, 13, METAL, 1); a.rect(33, 16, 7, 4, CYAN[2]); a.rect(33, 16, 7, 1, CYAN[4]); a.rect(33, 22, 2, 2, PINK[3]); a.rect(37, 22, 2, 2, LEAF[4])
    for x in range(4, 44, 8): a.poly([(x, 45), (x + 4, 45), (x + 7, 39), (x + 3, 39)], AMBER[3])
    a.rect(4, 38, 40, 1, METAL[0]); a.rect(4, 46, 40, 1, METAL[0]); a.rect(31, 30, 11, 5, METAL[1]); a.rect(31, 30, 11, 1, METAL[4]); a.outline(); a.save("crate"); return a


def duct():
    """Vent housing to slide under, 94x88."""
    a = Art(94, 88)
    a.box(1, 6, 92, 76, METAL, 2); a.box(0, 1, 94, 8, METAL, 3); a.box(0, 78, 94, 10, METAL, 3); a.rect(2, 9, 90, 2, METAL[0])
    for x in range(5, 90, 12): a.poly([(x, 86), (x + 5, 86), (x + 9, 80), (x + 4, 80)], AMBER[3])
    for cx in (25, 69):
        a.box(cx - 19, 16, 38, 38, METAL, 1); a.disc(cx, 35, 16, [METAL[0]] * 5 + [METAL[3]]); a.disc(cx, 35, 14.5, [WALL[0]] * 6)
        for k in range(5):
            t = k * 2 * pi / 5 + (.3 if cx < 50 else .8); u = t + .55
            a.poly([(cx + 3 * cos(t), 35 + 3 * sin(t)), (cx + 13 * cos(t), 35 + 13 * sin(t)), (cx + 13 * cos(u), 35 + 13 * sin(u))], METAL[3])
        a.disc(cx, 35, 3.6, METAL, 2, 5)
        for q in (-16, 15):
            for r in (19, 50): a.rect(cx + q, r, 2, 2, METAL[4])
    a.box(7, 60, 80, 13, METAL, 1)
    for x in range(10, 84, 4): a.rect(x, 62, 2, 9, METAL[0]); a.rect(x + 2, 62, 1, 9, METAL[3])
    a.outline(); a.save("duct"); return a


def billboard_low():
    """An advert hung too low, 94x132. The game lays its own arrow panel over rows 71-104."""
    a = Art(94, 132)
    a.box(0, 0, 94, 132, METAL, 2); a.rect(5, 5, 84, 64, "120a26")
    for y in range(6, 69, 3): a.rect(5, y, 84, 1, "1f1140")
    for d, c in ((1, PINK[2]), (0, PINK[4])):
        a.line(10, 37 + d, 32, 37 + d, c); a.line(32, 37 + d, 43, 20 + d, c); a.line(51, 54 + d, 62, 37 + d, c); a.line(62, 37 + d, 83, 37 + d, c)
    a.rect(46, 36, 2, 2, CYAN[4]); a.rect(5, 5, 84, 1, PINK[2])
    a.rect(5, 70, 84, 36, METAL[0]); a.box(5, 108, 84, 12, METAL, 1)
    for x in range(8, 86, 4): a.rect(x, 110, 2, 8, METAL[0])
    for x in range(5, 90, 12): a.poly([(x, 130), (x + 5, 130), (x + 9, 123), (x + 4, 123)], AMBER[3])
    a.outline(); a.save("billboard"); return a


if __name__ == "__main__":
    for draw in (far, mid, near, roof, ledge, crate, duct, billboard_low): draw()
    # The whole street twice over, to look for seams, with the roof in place.
    folder = ASSETS / "districts/city"; pic = {p.stem: Image.open(p).convert("RGBA") for p in folder.glob("*.png")}
    view = Image.new("RGBA", (1920, 720), "#" + HAZE)
    for name, at in (("far", 0), ("mid", 0), ("near", 0)):
        im = pic[name].resize((pic[name].width * 2, pic[name].height * 2), Image.NEAREST)
        for x in range(0, 1920, im.width): view.alpha_composite(im, (x, at)) if im.height <= 720 else None
    for x in range(0, 1920, 192): view.alpha_composite(pic["roof"], (x, 520))
    for x in range(420, 660, 48): view.alpha_composite(pic["ledge"], (x, 396))
    view.alpha_composite(pic["crate"], (300, 467)); view.alpha_composite(pic["duct"], (1000, 398))
    view.alpha_composite(Image.open(PREVIEWS / "vesper/standing.png").convert("RGBA"), (200, 449))
    view.save(PREVIEWS / "districts/city.png")
