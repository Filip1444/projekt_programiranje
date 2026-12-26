"""The runners as Dispatch is drawn: not their running figure blown up, but a bust of
its own. A large head, a tall collar, one thing each of them never takes off, the
place they come from behind them, and something that is always moving.

Nobody shows a face. The broken line of light is their mark and carries the mood.
moods.py puts these in the sheets. Rebuild: py SPRITES-suggestions/global/source/moods.py
"""
from math import cos, radians, sin
import random
from PIL import Image
from forge import Sprite, OX, OY, rgb

SIZE = 48
INK = ("05070f", "0c1122", "182040", "2b3a68", "4a5c94")
STEEL = ("1b2338", "39455f", "66748f", "a3b1c6", "e6eef6")
TURN = {"calm": (0,) * 4, "angry": (7,) * 4, "sad": (13,) * 4, "surprised": (-9,) * 4, "panicked": (-6, 3, -4, 5)}
RIM = {"vesper": "6a4a8c", "tether": "6a5a3c", "hush": "3f5a9c", "cinder": "8c3a3a", "parity": "2b7f8c", "switch": "7a3a8c"}


class Bust(Sprite):
    def __init__(self, mood, k, glow):
        super().__init__(); self.pose = {}; self.mood, self.k, self.glow = mood, k, glow
        a = radians(TURN[mood][k]); c, s = cos(a), sin(a); down = 3 if mood == "sad" else 0
        self.xf = lambda p: (26 + (p[0] - 26) * c - (p[1] - 46) * s, 46 + (p[0] - 26) * s + (p[1] - 46) * c + down)

    def line(self, upper, lower, colors, edge=None):
        """The breakline: two strokes, never joined. Two pixels wide, like all their light."""
        for n, points in enumerate((upper, lower)):
            color = colors[n] if self.mood == "calm" else self.glow[self.mood][n]
            if self.mood == "panicked" and self.k == (1, 3)[n]: continue
            (ax, ay), (bx, by) = points
            if self.mood == "sad": ax, ay = (ax + bx) / 2, (ay + by) / 2     # Half gone out
            if self.mood == "surprised": (ax, ay), (bx, by) = ((ax + (ax - bx) * .3, ay + (ay - by) * .3), (bx, by)) if n == 0 else ((ax, ay), (bx + (bx - ax) * .3, by + (by - ay) * .3))  # Longer, still broken
            # Rounded once, so that both pixels of the stroke stay side by side.
            path = self._path(self.at([(ax, ay), (bx, by)]))
            for t, c in ((-1, edge), (2, edge), (0, color), (1, color)):
                if c and (c == color or self.mood != "calm"): self.fixed.update({(x - t, y): rgb(c) for x, y in path})


class Wall:
    """What is behind them, in flat rectangles."""
    def __init__(self, c): self.im = Image.new("RGBA", (SIZE, SIZE), rgb(c) + (255,))
    def rect(self, x, y, w, h, c): self.im.paste(rgb(c) + (255,), (int(x), int(y), int(x + w), int(y + h)))
    def line(self, x0, y0, x1, y1, c, wide=1):
        n = int(max(abs(x1 - x0), abs(y1 - y0), 1))
        for i in range(n + 1): self.rect(round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n), wide, wide, c)


# --- Vesper: the Lowline at dusk. The ribbon never hangs still. --------------

def vesper_wall(k):
    w = Wall("2a1436"); w.rect(0, 0, 48, 9, "3a1a44"); w.rect(0, 9, 48, 7, "331740")
    for x, y, wide in ((0, 17, 11), (11, 24, 12), (34, 13, 14), (25, 21, 9)):
        w.rect(x, y, wide, 40, "190c28"); w.rect(x, y, wide, 1, "5a2c58")
        for j in range(y + 4, 48, 6):
            for i in range(x + 2, x + wide - 2, 4): w.rect(i, j, 2, 3, "e08a4a" if (i * 7 + j * 3) % 5 == 0 else "2c1640")
    w.line(0, 10, 47, 6, "5a2c58")
    for x, c, tall in ((3, "a04a6a", 5), (40, "4a6a9c", 5), (44, "c8744a", 4)): w.rect(x, 10 - x // 12 + (k + x) % 4 // 2, 3, tall, c)
    return w.im

def vesper(s, k):
    ink = s.material(*INK); bone = s.material("4b4660", "847d92", "bdb5b8", "e8e0d4", "fffaf0"); steel = s.material(*STEEL)
    red = s.material("5c1230", "a01f3c", "e63b46", "ff7a66"); glass = s.material("04060f", "0a1022", "162040", "31487a")
    wave = (0, 1.6, .6, -1.2)[k]
    s.limb(red, [(16, 34, 3), (7, 32 + wave, 3), (0, 29 - wave, 2.4), (-6, 31 + wave, 1.6)], .05)
    s.limb(red, [(15, 37, 2.6), (7, 38 - wave, 2.4), (1, 36 + wave, 1.8), (-5, 38 - wave, 1)], -.12)
    s.shape(bone, [(2, 51), (5, 41), (14, 36), (24, 35), (35, 36), (43, 41), (47, 51)], 7, True, -.06)
    s.limb(ink, [(24, 26, 6), (24, 35, 7)], -.1)
    s.shape(bone, [(3.5, 13), (12, 6.5), (22, 2.5), (31, 4), (36, 10), (36, 20), (32, 28), (24, 31), (16, 28), (11.5, 20)], 9)
    s.shape(glass, [(21, 9), (34, 8.5), (38.4, 14), (37, 22), (32, 29.4), (25, 29), (20, 20)], 4, True, .02)
    s.seam([(9, 12), (18, 7), (27, 5)], -1); s.seam([(18, 8), (17, 26)], -1)
    for y in (17, 18): s.light([(11, y), (15, y)], "e63b46")
    for n, (y, x) in enumerate(((13, 34), (18, 30), (24, 33))):  # The street goes by.
        at = x - (k * 4 + n * 5) % 13; s.light([(at, y), (min(35, at + 3), y)], "2f5c8c")
    s.line([(34, 11), (32, 15)], [(29, 21), (26, 27)], ("9ffcff", "3ef4f2"))
    # Storm collar, the relay ribbon wound round it, and the strap of the bag.
    s.shape(bone, [(7, 41), (10, 29), (15, 26), (20, 32), (28, 39), (23, 48), (8, 49)], 4, True, .02)
    s.shape(bone, [(42, 43), (41, 33), (37, 29), (33, 33), (28, 39), (31, 47), (40, 48)], 3, True, -.1)
    s.shape(red, [(9, 34), (18, 36), (27, 39.6), (35, 36), (41.6, 34), (41.6, 38), (34, 41), (27, 44), (17, 41), (8, 38.6)], 2.4, True, .04)
    for t in (0, 1): s.light([(36, 41 + t), (16, 52 + t)], "1a2140" if t else "2b3560")
    s.shape(steel, [(25, 44), (31, 42), (32.4, 46), (26.4, 48)], 1.6, False); s.light([(28, 45), (29, 45)], "ffc85c" if k != 2 else "fff0a8")


# --- Tether: unfinished bridges. A welder's plate and a rope over the shoulder. ---

def tether_wall(k):
    w = Wall("1c2430"); w.rect(0, 0, 48, 16, "2b3440"); w.rect(0, 16, 48, 10, "242d3a")
    for x in (-4, 20, 44):
        for a, b in ((x, x + 24), (x + 24, x)): w.line(a, 2, b, 26, "4a3a2c", 2)
    for y in (0, 25): w.rect(0, y, 48, 4, "6a4a2c"); w.rect(0, y, 48, 1, "9a6c38")
    for x in range(2, 48, 8): w.rect(x, 2, 1, 1, "c8924a"); w.rect(x, 27, 1, 1, "c8924a")
    w.rect(3, 4, 4, 44, "5a4028"); w.rect(6, 4, 1, 44, "8a6034"); w.line(47, 6, 36, 47, "10151e")
    if k in (0, 1):  # Somebody is still welding, far below.
        w.rect(42, 34, 2, 2, "fff0a8"); w.rect(41 - k, 33 + k * 4, 1, 1, "ffb03a"); w.rect(45, 37 - k * 3, 1, 1, "ffb03a")
    return w.im

def tether(s, k):
    ink = s.material(*INK); steel = s.material("26304a", "4a5878", "7484a4", "a9b8d0", "e4edf8"); canvas = s.material("171c2c", "2c3546", "4b5764", "74827f", "a3ad98")
    ochre = s.material("4a2418", "8a4a1c", "cf8425", "f6b73c", "ffe08a"); rope = s.material("4a3424", "8a6844", "c8a870", "f0dca8")
    s.shape(canvas, [(1, 51), (4, 40), (13, 35), (24, 34), (36, 35), (44, 40), (48, 51)], 7)
    s.limb(ink, [(24, 26, 6), (24, 35, 7)], -.1)
    s.shape(canvas, [(9, 16), (12, 7), (21, 2.5), (30, 3), (34, 9), (33, 24), (26, 30), (16, 29), (10, 23)], 8, True, .05)
    # The plate: flat, hard-edged, tipped down over everything.
    s.shape(steel, [(20, 8), (34, 6), (39, 11), (38, 24), (32, 31), (23, 30), (19, 21)], 3, False, .02)
    s.seam([(20, 9), (24, 12), (24, 25), (23, 29)], -1); s.seam([(24, 12), (38, 10)], 1); s.seam([(25, 26), (36, 25)], -1)
    s.shape(ochre, [(9, 9), (21, 7.4), (36, 4.6), (37, 8.4), (22, 12), (9.4, 13.4)], 2, False)
    s.shape(ochre, [(12, 15), (17, 14), (19, 18.5), (16, 22.6), (11.6, 21), (10.4, 18)], 2.4); s.light([(14, 18), (15, 18)], "4a2418"); s.light([(14, 19), (15, 19)], "4a2418")
    s.line([(35, 13), (33, 17)], [(29, 22), (27, 27)], ("ffe08a", "f6b73c"))
    if k in (0, 1): s.light([(36, 22 + k)], "ffffff"); s.light([(35, 23 - k)], "ffe08a")  # The weld, in the steel.
    s.shape(ochre, [(5, 43), (9, 32), (15, 28), (20, 33), (28, 39.6), (23, 49), (6, 50)], 4, True, .04)
    s.shape(ochre, [(44, 44), (42, 34), (37, 30), (33, 34), (28, 39.6), (31, 48), (42, 50)], 3, True, -.1)
    s.seam([(10, 37), (16, 35), (25, 42)], -1); s.seam([(41, 38), (34, 40)], -1)
    # A coil of cable, and the hook that goes with it.
    for d in (0, 3.4, 6.8): s.limb(rope, [(5 + d, 52, 1.5), (7 + d, 43, 1.5), (13 + d, 36.6, 1.5)], .1)
    for d in (0, 3.4, 6.8):
        for j in range(3): s.light([(6.4 + d + j * 1.6, 46.6 - j * 3.2)], "6a4c30")
    s.light([(34, 40), (34, 42)], "e4edf8"); s.shape(steel, [(32, 42), (37, 42), (37.6, 46.4), (34.6, 49), (31.4, 46.6)], 1.4, True, .1); s.light([(34, 45), (35, 45), (35, 46)], "0c1122")


# --- Hush: the ward's wall of faces, all blank. Half of them is not here. ------

def hush_wall(k):
    w = Wall("0d1428")
    for row in range(5):
        for col in range(5):
            x, y = 1 + col * 10, 1 + row * 11; gone = (row, col) == (1, 4)  # Number nine
            w.rect(x, y, 8, 9, "1a2748" if not gone else "0a0f20"); w.rect(x, y, 8, 1, "2c3f6c")
            if gone: w.rect(x, y + (k * 2 + 1), 8, 1, "d9479c"); continue
            w.rect(x + 3, y + 2, 2, 3, "4a639c"); w.rect(x + 2, y + 6, 4, 3, "4a639c")
    return w.im

def hush(s, k):
    void = s.material("020308", "04060f", "080b1a"); cloak = s.material("1c1440", "33246a", "523a9c", "7a5cc8", "ae92f0"); inner = s.material("0e0926", "1c1244", "33246a")
    lining = s.material("4a1450", "96277f", "e24fae", "ff9ad6")
    s.shape(cloak, [(2, 51), (6, 39), (14, 33), (25, 32), (36, 34), (43, 40), (47, 51)], 7, True, -.08)
    s.shape(cloak, [(4.5, 6.6), (13, 4), (23, 1.4), (32, 3), (38, 9), (39.6, 19), (36.6, 29), (28, 35), (16, 34), (9.6, 26), (9, 14)], 9)
    s.shape(inner, [(20, 9), (30, 6.4), (36, 12), (37, 21), (33, 30), (26, 32), (20, 26), (17.8, 17)], 2.6, True, -.1)
    s.shape(void, [(22, 11), (30, 8.6), (34.6, 13.4), (35.4, 21), (31.6, 28.6), (26.4, 30), (21.6, 25), (19.8, 17.4)], 3)
    s.seam([(9, 7), (17, 6), (24, 4)], 1); s.seam([(15, 9), (13, 20), (17, 31)], -1); s.seam([(17, 13), (16, 26)], -1)
    s.line([(32, 12), (30, 16)], [(27, 21), (25, 26)], ("ffd0ec", "e24fae"))
    s.shape(cloak, [(5, 43), (9, 33), (15, 29.4), (21, 34), (29, 39), (24, 48), (7, 50)], 4, True, .06)
    s.shape(cloak, [(43, 44), (42, 35), (37, 31), (33, 34.6), (29, 39), (31, 47), (41, 49)], 3, True, -.1)
    s.shape(lining, [(20, 47), (28.6, 39.4), (33, 46), (32, 52), (21, 52)], 2, False, -.1); s.light([(28, 41), (28, 42)], "ffd0ec"); s.light([(29, 41), (29, 42)], "ffd0ec")

def hush_loose(im, k):
    """The side the power failed on comes off in blocks, and never lands."""
    rng = random.Random(9); p = im.load()
    for y in range(4, SIZE, 3):
        edge = next((x for x in range(SIZE) if p[x, y][3]), None)
        if edge is None: continue
        for n in range(3):
            if rng.random() < .45: continue
            x = edge + n * 3; block = im.crop((x, y, x + 3, y + 3)); im.paste((0, 0, 0, 0), (x, y, x + 3, y + 3))
            away = rng.randrange(2, 7) + (k * 2 + n) % 5; size = 2 if away > 5 else 3
            if x - away >= 0: im.paste(block.crop((0, 0, size, size)), (x - away, y - (k + n) % 3))


# --- Cinder: the furnace, from the front. -----------------------------------

def cinder_wall(k):
    w = Wall("240c12"); rng = random.Random(3)
    w.rect(0, 0, 48, 5, "3a1a1c"); w.rect(0, 5, 48, 1, "6a2c24")
    for y in range(8, 48, 8):  # The grate, and the fire behind it
        for x in range(0, 48):
            tall = 1 + (x * 5 + y * 3 + k * 3 + (x // 3) * 4) % 5
            w.rect(x, y + 6 - tall, 1, tall, "7a1e14"); w.rect(x, y + 6 - tall // 2, 1, tall // 2, "d8481c")
        w.rect(0, y + 5, 48, 1, "ffa02e"); w.rect(0, y + 6, 48, 2, "14080e")
    for x in range(4, 48, 10): w.rect(x, 6, 2, 42, "14080e")
    for n in range(7):
        x, y = rng.randrange(SIZE), (rng.randrange(SIZE) - k * 12) % SIZE; w.rect(x, y, 1, 1, "ffd070")
    return w.im

def cinder(s, k):
    ink = s.material(*INK); coal = s.material("17131f", "2c2638", "474054", "6c6480", "a49cbc"); rust = s.material("3d0f1c", "7a1e24", "bf3a2a", "f06a35", "ffb068")
    glass = s.material("3a0e12", "8a2414", "e0561c", "ff9a34", "ffe48a")
    s.shape(rust, [(1, 51), (4, 40), (13, 35), (24, 34), (36, 35), (44, 40), (48, 51)], 7)
    s.limb(coal, [(14, 9, 4), (5, 14, 4), (1, 25, 3.8), (3, 38, 3.6), (9, 47, 3.4)], -.05)  # Air hose
    for a, b in (((8, 7), (11, 15)), ((2, 11), (7, 17)), ((-3, 18), (5, 20)), ((-3, 25), (5, 25)), ((-2, 32), (6, 31)), ((0, 38), (7, 36))): s.seam([a, b], -1)
    s.limb(ink, [(24, 26, 6), (24, 35, 7)], -.1)
    s.shape(coal, [(9, 15), (12, 6), (21, 2), (32, 2.4), (39, 5.6), (36, 20), (31, 28), (23, 31), (14, 28), (9.6, 22)], 8, True, .04)
    s.shape(glass, [(21, 9.6), (35, 7.6), (38.6, 13), (37, 21), (32, 27), (25, 25.4), (20, 18)], 4, True, .04)
    for n in range(5):  # The fire is in front of them, wherever they look.
        x = 24 + n * 2.6; tall = 2 + (n * 3 + k * 2) % 4; s.light([(x, 23), (x, 23 - tall)], "ffe48a" if (n + k) % 2 else "ffc04a")
    s.shape(coal, [(12, 5), (24, 1.4), (35, 1.6), (42, 6), (36, 9), (22, 9.6), (13, 11)], 3, True, .14); s.seam([(15, 9), (24, 8), (38, 7)], -1)
    s.line([(36, 10), (34, 14)], [(30, 19), (28, 23)], ("fffbe0", "fff0a8"))
    s.shape(coal, [(17, 22), (24, 21.4), (31, 25), (32, 30), (27, 34), (20, 32.6), (16, 27)], 3.4, True, .06)  # Respirator
    for j in range(3): s.light([(21 + j * 3, 26 + j * .6), (21 + j * 3, 29 + j * .6)], "ff8a2e" if (k + j) % 4 else "7a2a14")
    s.shape(rust, [(6, 43), (9, 34), (15, 30), (20, 34.6), (28, 40), (23, 49), (7, 50)], 4, True, .05)
    s.shape(rust, [(44, 44), (42, 35), (37, 31), (33, 35), (28, 40), (31, 48), (42, 50)], 3, True, -.1)
    s.seam([(10, 38), (16, 36), (24, 43)], -1)
    for j in range(4):  # Rounds, on the belt across the chest
        x, y = 31 + j * 4, 47 - j * 2.6; s.light([(x, y), (x, y + 3)], "f2c14e"); s.light([(x + 1, y), (x + 1, y + 3)], "a8702a"); s.light([(x, y - 1), (x + 1, y - 1)], "ffe48a")


# --- Parity: their own memorial lamps. Porcelain, mended with gold. ----------

def parity_wall(k):
    w = Wall("0c2028"); w.rect(0, 0, 48, 14, "143038")
    for x in range(-3, 48, 12): w.line(x, 0, x + 6, 14, "1e444c"); w.line(x + 12, 0, x + 6, 14, "1e444c")
    w.rect(0, 14, 48, 2, "2c5c62")
    for n, (x, y) in enumerate(((1, 19), (10, 23), (34, 23), (41, 19))):
        w.rect(x, y, 6, 1, "4f8a8c"); w.rect(x + 2, y - 1, 2, 1, "4f8a8c"); w.rect(x, y + 1, 6, 7, "123c42")
        w.rect(x + 1, y + 2, 4, 5, "1f9a98" if n != k else "2ab8b0"); w.rect(x + 2, y + 2 + (n + k) % 2, 2, 4, "b8fff0"); w.rect(x, y + 8, 6, 1, "4f8a8c"); w.rect(x + 2, y + 9, 2, 40, "2c5c62")
    return w.im

def parity(s, k):
    ink = s.material(*INK); shell = s.material("3c4a74", "7484ae", "aebcd8", "dfe8f6", "ffffff"); gold = s.material("6e3d16", "b87a26", "f2c14e", "fff0a8"); cloth = s.material("0c2f3c", "125463", "1b8f98", "4fd3cc")
    # The ring WARDEN hung on them. A piece is missing and they left it so.
    s.limb(shell, [(16, 1.6, 1.5), (7, 6, 1.7), (3, 16, 1.7), (5, 26, 1.6), (10, 31.6, 1.1)], -.05); s.limb(gold, [(29, -.4, 1.2), (37, 2, 1.4), (42.6, 8, 1.2)], .1)
    if k < 3: s.light([(43 + k % 2, 11 + k), (43 + k % 2, 11 + k)], "ffd76a")
    s.shape(shell, [(1, 51), (4, 41), (13, 36), (24, 35), (36, 36), (44, 41), (48, 51)], 7, True, -.05)
    s.limb(ink, [(24, 27, 5), (24, 37, 6)], .05)
    for y in (32, 34): s.seam([(18, y), (30, y)], -1)
    s.shape(shell, [(10, 15), (14, 7), (22, 3.4), (31, 4.6), (37, 11), (37.4, 20), (32.6, 28), (26, 32), (17, 28.6), (11.4, 22)], 11, True, .03)
    s.seam([(18, 5), (15, 14), (17, 27)], -1); s.seam([(20, 28), (28, 29), (35, 24)], -1)
    s.shape(ink, [(12, 15), (15, 14), (16.4, 18), (14, 21.6), (11.4, 19.4)], 1.6, True, .1); s.light([(13, 17), (13, 18)], "4fd3cc" if k % 2 else "b8fff0")
    for crack in ([(27, 4), (25, 8), (28, 11)], [(19, 30.4), (18, 26), (20, 23.6)], [(37, 16), (34, 18)]): s.light(crack, "f2c14e")
    s.line([(33, 10), (31, 14)], [(28, 20), (26, 26)], ("fff0a0", "f2c14e") if k != 1 else ("fff0a0", "ffd76a"), "5a6a94")
    s.shape(shell, [(5, 43), (9, 34.6), (15, 31), (20, 35), (28, 40), (23, 49), (6, 50)], 4, True, .06)
    s.shape(shell, [(44, 44), (42, 35), (37, 31), (33, 35), (28, 40), (31, 48), (42, 50)], 3, True, -.1)
    s.light([(38, 33), (37, 37), (39, 40)], "f2c14e"); s.light([(10, 38), (13, 40), (12, 44)], "f2c14e")
    s.shape(cloth, [(12, 33), (17, 32.4), (37, 50), (28, 51)], 2, False, .06)  # The courier's sash they were given
    s.shape(gold, [(23.6, 42), (28.4, 42), (28.4, 47), (23.6, 47)], 1.4, False); s.light([(25, 44), (26, 44)], "6e3d16"); s.light([(25, 45), (27, 45)], "6e3d16")


# --- Switch, seen: the only lit street in a dark district. -------------------

def switch_wall(k):
    w = Wall("0a0a1e")
    for x, y, wide in ((0, 12, 13), (13, 20, 11), (24, 16, 10), (34, 24, 14)):
        w.rect(x, y, wide, 40, "14122e"); w.rect(x, y, wide, 1, "2c2450")
        for j in range(y + 3, 48, 6):
            for i in range(x + 2, x + wide - 2, 4): w.rect(i, j, 2, 3, "f2a02e" if (i, j) in ((2, 21), (2, 33), (40, 33)) else "201a42")
    if k == 3: return w.im  # The lamp goes out for a blink.
    for step, t in ((0, .10), (5, .12), (10, .16)):  # Its cone, in hard steps
        for y in range(7, SIZE):
            half = 5 + (y - 7) * .42 - step * .3 * (y / 24)
            for x in range(SIZE):
                if abs(x + .5 - 42) < half: w.im.putpixel((x, y), tuple(int(v + (c - v) * t) for v, c in zip(w.im.getpixel((x, y))[:3], rgb("ffc85c"))) + (255,))
    return w.im

def switch(s, k):
    steel = s.material(*STEEL); rose = s.material("3a1238", "7c2a62", "c44c8c", "f48abc", "ffd3e8"); lining = s.material("1d1238", "37246a", "5a3f9c", "8a6fd0")
    ink = s.material(*INK); glass = s.material("05040e", "0e0a20", "1e1638", "44356c"); lamp = s.material("a8501c", "f2a02e", "ffd76a", "fff6cf")
    s.limb(steel, [(3, 52, 1.6), (2.4, 30, 1.6), (4, 13, 1.6), (12, 3, 1.6), (26, .8, 1.5), (39, 2.4, 1.4)], .02)
    s.shape(steel, [(36, 6), (39, 2), (45, 2), (48, 6)], 2, False, .1)
    for y in (6, 7): s.light([(38 + y - 6, y), (46 - y + 6, y)], ("fff6cf", "ffd76a")[y - 6] if k != 3 else "5a4630")
    s.shape(rose, [(2, 51), (5, 41), (14, 36), (24, 35), (36, 36), (43, 41), (47, 51)], 7, True, -.05)
    s.limb(ink, [(24, 26, 6), (24, 35, 7)], -.1)
    s.shape(rose, [(9, 17), (13, 8.6), (22, 5), (31, 6), (36, 12), (36, 21), (32, 28.6), (24, 31.4), (15, 28.6), (10, 23)], 9)
    s.shape(glass, [(20.6, 11), (33.6, 10.4), (38, 15.6), (37, 23), (32, 29.4), (25, 29.4), (19.6, 21.6)], 4, True, .02)
    s.seam([(12, 12), (18, 8.6), (26, 7)], -1); s.seam([(17.6, 10), (16.6, 27)], -1)
    for n in range(7):  # Seven tiles in the glass. One is lit.
        x, y = 24 + n % 4 * 3 - (n > 3) * 0, 24 + n // 4 * 2; s.light([(x, y)], "ffd76a" if n == 3 and k != 2 else "44356c")
    s.line([(34, 13), (32, 17)], [(29, 21), (27, 24)], ("fff6cf", "ffd76a"))
    s.shape(lining, [(20, 45), (28, 37), (34, 45), (31, 52), (22, 52)], 2, False, .05)
    s.shape(rose, [(6, 42), (9, 32), (14, 27.6), (20, 33), (28, 39.6), (23, 49), (7, 50)], 4, True, .08)
    s.shape(rose, [(43, 43), (42, 34), (37, 29.6), (33, 34), (28, 39.6), (31, 48), (41, 50)], 3, True, -.06)
    s.shape(lamp, [(24, 43), (31, 43), (31, 49), (24, 49)], 1.6, False, .1); s.light([(24, 42), (31, 42)], "66748f"); s.light([(27, 40), (28, 40)], "a3b1c6")

def bust(who, mood, k, glow):
    """The wall, and whoever stands before it on a clear picture of their own."""
    s = Bust(mood, k, glow); globals()[who](s, k)
    im = s.image(rim=RIM[who]).crop((OX, OY, OX + SIZE, OY + SIZE))
    if who == "hush": hush_loose(im, k)
    return globals()[who + "_wall"](k), im
