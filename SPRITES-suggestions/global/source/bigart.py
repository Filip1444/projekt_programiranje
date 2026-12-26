"""Big pictures of everyone, in the pixels of their speaking portraits.

The head and collar are the portrait itself, drawn by the same code at the same
size; the picture goes on where the portrait is cut off. So the pixels are large
and square, the tones are few, and nothing is ever smoothed or blurred.
Rebuild: py SPRITES-suggestions/global/source/bigart.py [name ...]
"""
from math import cos, radians, sin
from pathlib import Path
import random, sys
from PIL import Image
import forge
W, H = 96, 120
forge.W, forge.H, forge.OX, forge.OY = W, H, 23, 8  # Points are in portrait coordinates: x -23 to 72, y -8 to 111.
import busts, contacts
from busts import INK, STEEL
from forge import rgb

OUT, SCALE = Path(__file__).resolve().parents[1] / "bigart", 12


class Big(busts.Bust):
    def __init__(self): super().__init__("calm", 0, None); self.only_head = False

    def head(self, who):
        """The portrait, without the shoulders and belongings that the picture draws for itself."""
        self.only_head = True
        if who == "dispatch":
            kept = []; old = contacts.bust; contacts.bust = lambda draw: kept.append(draw) or Image.new("RGBA", (48, 48)); contacts.dispatch(0); contacts.bust = old; kept[0](self)
        else: getattr(busts, who)(self, 0)
        self.only_head = False

    def shape(self, mat, points, depth=4., *a, **k):
        if self.only_head and ((depth == 7 and points[0][1] >= 50) or min(p[1] for p in points) >= 42 or points[0] == (12, 33)): return
        return super().shape(mat, points, depth, *a, **k)
    def limb(self, mat, points, *a, **k):
        if self.only_head and (points[0][1] >= 52 or min(p[0] for p in points) <= -5): return
        return super().limb(mat, points, *a, **k)
    def light(self, points, color):
        if self.only_head and min(p[1] for p in points) >= 40: return
        super().light(points, color)

    # --- Bodies ---
    def folds(self, *lines, change=-1):
        for l in lines: self.seam(l, change)
    def legs(self, mat, near=0., far=-.12):
        self.limb(mat, [(33, 86, 9), (36, 100, 9), (38, 118, 8)], far); self.limb(mat, [(16, 86, 10), (14, 100, 10), (11, 118, 9)], near)
        self.folds([(20, 90), (14, 95), (8, 96)], [(30, 91), (36, 95), (42, 95)], [(12, 104), (10, 112)])
    def trunk(self, mat, bias=0.):
        self.shape(mat, [(8, 46), (24, 40), (40, 46), (41, 58), (37, 70), (38, 82), (40, 92), (8, 92), (11, 82), (12, 70), (7, 58)], 9, True, bias)
        self.folds([(24, 62), (24, 86)], [(16, 70), (18, 78), (15, 86)], [(33, 70), (31, 78), (34, 86)])
    def hand(self, mat, x, y, angle, fan=16, thumb=-60, size=1., bias=.06, flip=1):
        """An open glove. `angle` is where the fingers point."""
        go = lambda px, py, a, l: (px + cos(radians(a)) * l, py + sin(radians(a)) * l)
        t = go(x, y, angle, 1.5 * size); u = go(*t, angle + thumb * flip, 4 * size); self.limb(mat, [t + (1.5,), u + (1.4,), go(*u, angle + thumb * flip * .5, 2.6 * size) + (1.1,)], bias, 0)
        for i in range(4):
            a = angle + (i - 1.5) * fan * flip; k = go(x, y, angle, 4.6 * size); k = go(*k, angle + 90 * flip, (i - 1.5) * 2.05 * size); m = go(*k, a, 3.4 * size); self.limb(mat, [k + (1.25,), m + (1.15,), go(*m, a + 6 * flip, (2.6, 3.2, 2.8, 1.8)[i] * size) + (.95,)], bias - .05 * (i % 2), 1)
        e = go(x, y, angle, 4.4 * size); self.limb(mat, [(x, y, 3.2 * size), e + (3.7 * size,)], bias, 0)
    def fist(self, mat, x, y, bias=.06, turn=1):
        """Closed on something that runs up and down through it."""
        self.shape(mat, [(x - 4.4, y - 3.6), (x + 3, y - 4.4), (x + 4.8, y - 1), (x + 4.4, y + 3.6), (x - 3, y + 4.4), (x - 4.8, y + 1)], 3, True, bias)
        for j in (-2, 0, 2): self.seam([(x - 1 * turn, y + j), (x + 4 * turn, y + j)], -1 if j else 1)
        self.seam([(x - 1 * turn, y - 3), (x - 1 * turn, y + 3)], -1)


class Scene:
    """Flat rectangles, one pixel at a time. In picture coordinates, 0 to 96 and 0 to 120."""
    def __init__(self, c): self.im = Image.new("RGBA", (W, H), rgb(c) + (255,))
    def rect(self, x, y, w, h, c): self.im.paste(rgb(c) + (255,), (int(x), int(y), int(x + w), int(y + h))) if w >= 1 and h >= 1 else None
    def dot(self, x, y, c):
        if 0 <= x < W and 0 <= y < H: self.im.putpixel((int(x), int(y)), rgb(c) + (255,))
    def line(self, x0, y0, x1, y1, c, wide=1):
        n = int(max(abs(x1 - x0), abs(y1 - y0), 1))
        for i in range(n + 1): self.rect(round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n), wide, wide, c)
    def disc(self, x, y, r, c):
        for j in range(-r, r + 1):
            for i in range(-r, r + 1):
                if i * i + j * j <= r * r + r * .6: self.dot(x + i, y + j, c)
    def mix(self, x, y, c, t):
        if 0 <= x < W and 0 <= y < H: self.im.putpixel((x, y), tuple(int(a + (b - a) * t) for a, b in zip(self.im.getpixel((x, y))[:3], rgb(c))) + (255,))


def put(w, s, who, change=None):
    im = s.image(rim=busts.RIM.get(who, "2b6f8c"))
    if change: change(im)
    w.im.alpha_composite(im); return w.im.convert("RGB")


# --- Vesper: the Lowline at dusk, and the packet nobody else may hold. --------

def vesper():
    w = Scene("3a1a44"); rng = random.Random(4); w.rect(0, 0, W, 14, "2a1436"); w.rect(0, 30, W, 14, "4c2048"); w.rect(0, 44, W, 20, "6a2c4c")
    w.disc(78, 38, 15, "c85a44"); w.disc(78, 38, 13, "f0944a")
    for y, t in ((37, 1), (41, 1), (45, 2), (49, 3)): w.rect(60, y, 36, t, "6a2c4c" if y > 43 else "4c2048")
    for x, y, wide in ((0, 44, 14), (14, 52, 10), (66, 50, 12), (80, 56, 16)):
        w.rect(x, y, wide, 90, "341640"); w.rect(x, y, wide, 1, "7a3a5c")
        for j in range(y + 3, H, 5):
            for i in range(x + 2, x + wide - 2, 3):
                if rng.random() < .3: w.rect(i, j, 1, 2, "a84a4a")
    for x, y, wide in ((-3, 66, 25), (22, 80, 20), (70, 74, 30)):
        w.rect(x, y, wide, 90, "190c28"); w.rect(x, y, wide, 1, "5a2c58"); w.rect(x + 6, y - 6, 1, 6, "190c28"); w.rect(x + 4, y - 5, 5, 1, "190c28")
        for j in range(y + 5, H, 8):
            for i in range(x + 4, x + wide - 4, 6): w.rect(i, j, 3, 5, "e08a4a" if rng.random() < .28 else "2c1640"); w.rect(i, j + 5, 3, 1, "3a1a48")
    for a, b, n in (((0, 22), (30, 27), 3), ((66, 18), (95, 10), 4), ((0, 9), (22, 4), 2)):
        w.line(*a, *b, "190c28")
        for k in range(n):
            t = (k + .5) / n; x, y = int(a[0] + (b[0] - a[0]) * t), int(a[1] + (b[1] - a[1]) * t); w.rect(x - 2, y + 1, 5, 6 - k % 2, ("a04a6a", "4a6a9c", "c8744a", "a89aa8")[(k + a[1]) % 4]); w.rect(x - 2, y + 1, 1, 6 - k % 2, "2a1436")
    s = Big(); ink = s.material(*INK); steel = s.material(*STEEL); bone = s.material("4b4660", "847d92", "bdb5b8", "e8e0d4", "fffaf0"); red = s.material("5c1230", "a01f3c", "e63b46", "ff7a66"); cyan = s.material("0e4a5c", "1a7f96", "3ef4f2", "d8ffff")
    s.limb(red, [(14, 41, 3), (3, 44, 3.4), (-8, 52, 3), (-17, 49, 3), (-27, 55, 2)], -.12); s.limb(red, [(14, 36, 3.2), (2, 32, 3.6), (-9, 39, 3.2), (-18, 34, 3), (-28, 38, 2)], .05)
    s.folds([(8, 34), (0, 32), (-9, 39), (-20, 34)], [(4, 44), (-8, 52), (-20, 50)])
    s.limb(bone, [(39, 48, 6), (47, 58, 5.2), (51, 70, 5), (47, 79, 4.2)], -.12); s.folds([(42, 54), (47, 57), (52, 56)], [(46, 66), (51, 69), (55, 68)], [(46, 72), (50, 74)])
    s.legs(ink); s.trunk(ink); s.shape(ink, [(8, 86), (40, 86), (40, 91), (8, 91)], 2, False, .16); s.shape(steel, [(22, 85), (30, 85), (30, 92), (22, 92)], 2, False); s.shape(red, [(24, 87), (28, 87), (28, 90), (24, 90)], 1.2, False)
    s.shape(bone, [(5, 50), (12, 42), (25, 39), (38, 42), (44, 50), (41, 60), (38, 71), (30, 73), (20, 77), (10, 80), (9, 70), (7, 60)], 8, True, -.04)
    s.folds([(13, 52), (15, 62), (12, 74)], [(39, 56), (36, 64), (37, 70)], [(31, 48), (30, 60), (27, 72)]); s.folds([(16, 50), (18, 62)], change=1)
    for t in (0, 1, 2): s.light([(41 - t, 44), (12 - t, 74)], ("2b3560", "1a2140", "0e1328")[t])
    s.shape(steel, [(24, 56), (28, 54), (31, 57), (27, 61)], 1.6, False); s.head("vesper")
    s.shape(steel, [(22, 68), (43, 66), (45, 83), (24, 85)], 2.4, False, -.05); s.light([(24, 71), (43, 69)], "39455f"); s.light([(25, 82), (44, 80)], "39455f")
    for x in (33, 37, 41): s.light([(x, 73), (x, 78)], "3ef4f2"); s.light([(x + 1, 73), (x + 1, 78)], "d8ffff")
    s.light([(26, 69), (28, 69)], "e63b46"); s.light([(40, 67), (40, 67)], "ffe6a0"); s.light([(42, 67), (42, 67)], "ffe6a0")
    s.limb(ink, [(47, 80, 2.8), (43, 84, 2.8), (37, 85.6, 1.8)], .12)
    s.limb(bone, [(8, 49, 6.6), (2, 61, 6), (0, 74, 5.2), (5, 82, 5), (16, 81, 4.4)], .05); s.folds([(-2, 58), (4, 60), (8, 58)], [(-4, 71), (1, 73), (5, 70)], [(1, 84), (4, 79), (6, 75)], [(10, 85), (11, 78)])
    for y, c in ((62, "ff7a66"), (63, "e63b46"), (64, "e63b46"), (65, "a01f3c")): s.light([(-4, y), (7, y + 1)], c)
    s.limb(ink, [(17, 81, 4.4), (20, 81, 4.4)], .1); s.hand(ink, 21, 79, -14, 7, -62, 1.1, .26)
    return put(w, s, "vesper")


# --- Tether: high on the unfinished Span, holding on. ------------------------

def tether():
    w = Scene("1c2430"); w.rect(0, 0, W, 30, "141c2a"); w.rect(0, 30, W, 26, "1a2432"); w.disc(22, 21, 6, "8a94a4"); w.disc(21, 20, 5, "a9b4c0"); rng = random.Random(6)
    for x in range(0, W, 7): t = rng.randrange(6, 26); w.rect(x, 100 - t, 6, 40, "141b28"); [w.dot(x + 1 + rng.randrange(4), 102 - t + rng.randrange(t), "c8924a") for _ in range(2)]
    for x0, y0, c, e in ((0, 40, "33302e", "4a4036"),):
        w.rect(0, y0, W, 3, c); w.rect(0, y0, W, 1, e); w.rect(0, y0 + 22, W, 3, c); w.rect(0, y0 + 22, W, 1, e)
        for x in range(-6, W, 16): w.line(x, y0 + 3, x + 8, y0 + 21, c, 2); w.line(x + 16, y0 + 3, x + 8, y0 + 21, c, 2)
    for y in (4, 92): w.rect(0, y, W, 6, "6a4a2c"); w.rect(0, y, W, 1, "9a6c38"); w.rect(0, y + 5, W, 1, "3a2a1e"); [w.dot(x, y + 3, "c8924a") for x in range(3, W, 7)]
    w.rect(74, 0, 8, H, "5a4028"); w.rect(81, 0, 1, H, "9a6c38"); w.rect(74, 0, 1, H, "3a2a1e")
    for y in range(12, 90, 16): w.line(75, y, 80, y + 8, "3a2a1e"); w.line(80, y + 8, 75, y + 16, "3a2a1e")
    for x, y, c in ((88, 86, "fff0a8"), (89, 87, "ffffff"), (88, 88, "ffe08a"), (86, 90, "ffb03a"), (91, 84, "ffb03a"), (92, 89, "ffe08a"), (85, 94, "cf6a25"), (90, 96, "ffb03a"), (93, 99, "cf6a25"), (87, 102, "cf6a25")): w.dot(x, y, c)
    s = Big(); ink = s.material(*INK); steel = s.material(*STEEL); canvas = s.material("171c2c", "2c3546", "4b5764", "74827f", "a3ad98"); ochre = s.material("4a2418", "8a4a1c", "cf8425", "f6b73c", "ffe08a"); rope = s.material("4a3424", "8a6844", "c8a870", "f0dca8")
    for y in range(-8, 112): s.light([(-12, y)], "a3b1c6" if y % 4 < 2 else "66748f"); s.light([(-13, y)], "39455f")
    s.limb(canvas, [(39, 48, 6.6), (48, 59, 5.6), (51, 67, 5.4), (50, 72, 4.8)], -.12); s.folds([(43, 53), (48, 57), (53, 56)], [(47, 65), (52, 68), (56, 66)]); s.shape(steel, [(46, 65), (57, 65), (56, 75), (47, 75)], 3, False); s.light([(50, 69), (54, 69)], "ffbe51")
    for y in range(80, 90): s.light([(51 + (y % 4 < 2), y)], "a3b1c6" if y % 2 else "66748f")
    s.shape(steel, [(48, 88), (55, 88), (55, 92), (48, 92)], 1.6, False)
    for a, b in (((51, 92), (52, 95)), ((52, 95), (57, 98)), ((57, 98), (57, 102)), ((57, 102), (54, 105)), ((54, 105), (49, 105)), ((49, 105), (46, 102)), ((46, 102), (46, 99))): s.light([a, b], "f6b73c"); s.light([(a[0] + 1, a[1]), (b[0] + 1, b[1])], "ffe08a"); s.light([(a[0] - 1, a[1] + 1), (b[0] - 1, b[1] + 1)], "8a4a1c")
    s.fist(ink, 51, 79, .1); s.legs(canvas); s.trunk(canvas); s.shape(ink, [(8, 85), (40, 85), (40, 91), (8, 91)], 2, False, .16)
    s.shape(steel, [(22, 84), (30, 84), (30, 92), (22, 92)], 2, False); s.light([(25, 87), (27, 87)], "0c1122"); s.light([(25, 88), (27, 88)], "0c1122"); s.shape(ink, [(33, 90), (41, 90), (42, 100), (33, 100)], 2, False, .1); s.light([(34, 93), (41, 93)], "cf8425")
    s.shape(ochre, [(5, 50), (12, 42), (25, 39), (38, 42), (44, 50), (41, 60), (38, 70), (37, 78), (28, 80), (18, 80), (11, 78), (10, 68), (7, 59)], 8, True, -.03)
    s.folds([(25, 50), (25, 79)], [(12, 70), (20, 72)], [(30, 72), (37, 70)], [(38, 54), (35, 62)]); s.shape(ochre, [(29, 63), (36, 62), (36, 69), (29, 70)], 1.6, False, .06); s.shape(ochre, [(13, 63), (21, 64), (21, 71), (14, 70)], 1.6, False, .02)
    for a, b in (((13, 43), (25, 60)), ((38, 44), (25, 60))): [s.light([(a[0] + t, a[1]), (b[0] + t, b[1])], c) for t, c in ((0, "2c1a20"), (1, "4a2a22"))]
    s.shape(steel, [(22, 57), (28, 57), (28, 63), (22, 63)], 2.4); s.light([(25, 60), (25, 60)], "2c1a20"); s.head("tether")
    for d in (0, 4, 8):  # The coil, slung from shoulder to hip
        s.limb(rope, [(11 + d, 43 - d * .2, 1.8), (13 + d, 56, 1.8), (24 + d, 72, 1.8), (37 + d * .4, 80 - d * .6, 1.8)], .05)
        for j in range(8): t = j / 7; x, y = 12 + d + 24 * t * t + t * 3, 45 + 36 * t; s.seam([(x - 1, y), (x + 1, y + 1)], -1)
    s.limb(canvas, [(8, 49, 7), (-2, 55, 6.4), (-10, 58, 5.8), (-12, 48, 5), (-12, 38, 4.6)], .04); s.folds([(0, 50), (-1, 57), (1, 62)], [(-6, 63), (-8, 57), (-6, 52)], [(-17, 52), (-11, 51)]); s.shape(ochre, [(5, 43), (13, 44), (13, 54), (4, 56), (0, 50)], 3.4, True, .03)
    s.shape(steel, [(-18, 34), (-6, 34), (-7, 45), (-17, 45)], 3, False, .03); s.light([(-15, 39), (-9, 39)], "ffbe51"); s.fist(ink, -12, 29, .14)
    return put(w, s, "tether")


# --- Hush: the ward's wall of people, one short. -----------------------------

def hush():
    w = Scene("0d1428")
    for row in range(9):
        for col in range(8):
            x, y = 1 + col * 12, 1 + row * 14; gone = (row, col) == (1, 6)
            w.rect(x, y, 10, 12, "1a2748" if not gone else "05080f"); w.rect(x, y, 10, 1, "2c3f6c"); w.rect(x + 2, y + 10, 6 if not gone else 0, 1, "2c3f6c")
            if gone: w.rect(x, y + 5, 10, 1, "d9479c"); w.rect(x, y + 7, 6, 1, "5a1f48"); w.rect(x, y, 10, 1, "d9479c"); continue
            c = "33477a" if (row * 5 + col * 3) % 4 else "4a639c"; w.rect(x + 3 + (row + col) % 2, y + 2, 3, 4, c); w.rect(x + 2, y + 7, 7, 2, c)
    s = Big(); ink = s.material(*INK); cloak = s.material("1c1440", "33246a", "523a9c", "7a5cc8", "ae92f0"); lining = s.material("4a1450", "96277f", "e24fae", "ff9ad6"); inner = s.material("2a0c34", "4a1450", "701a62")
    s.shape(inner, [(6, 46), (42, 46), (50, 80), (56, 116), (-8, 116), (0, 80)], 6, True)
    s.legs(ink, -.02); s.trunk(ink); s.folds([(16, 58), (24, 62), (34, 58)])
    crack = [(27, 50), (24, 55), (27, 60), (23, 66), (26, 72), (24, 80), (26, 87)]; s.light([(x + 1, y) for x, y in crack], "e24fae"); s.light(crack, "ffd0ec"); s.light([(24, 55), (20, 57)], "e24fae"); s.light([(27, 60), (31, 62)], "e24fae"); s.light([(26, 72), (30, 74)], "e24fae")
    s.shape(ink, [(9, 86), (39, 86), (39, 90), (9, 90)], 2, False, .16); s.shape(lining, [(22, 85), (29, 85), (29, 91), (22, 91)], 2)
    s.shape(lining, [(33, 46), (38, 60), (42, 80), (45, 100), (46, 116), (54, 116), (50, 90), (46, 60)], 3, True, -.06); s.shape(lining, [(17, 46), (14, 62), (12, 84), (8, 116), (1, 116), (6, 80), (10, 56)], 3, True, -.14)
    s.shape(cloak, [(36, 40), (44, 47), (50, 64), (56, 86), (63, 118), (50, 118), (48, 96), (43, 74), (38, 56), (33, 45)], 6, True, -.05); s.folds([(43, 52), (48, 72), (54, 100), (56, 114)], [(41, 58), (47, 84)]); s.folds([(46, 56), (52, 80)], change=1)
    s.shape(cloak, [(14, 40), (6, 45), (0, 58), (-5, 78), (-12, 100), (-15, 118), (5, 118), (9, 96), (13, 76), (17, 58), (20, 45)], 7, True, .02); s.folds([(8, 50), (4, 70), (-3, 96), (-5, 114)], [(14, 52), (9, 76), (4, 100)], [(1, 62), (-4, 84)]); s.folds([(11, 50), (7, 72), (1, 98)], [(5, 52), (0, 70)], change=1)
    s.head("hush")
    s.limb(ink, [(45, 58, 5), (54, 67, 4.6), (59, 62, 4.2), (59, 52, 3.4)], .1); s.shape(cloak, [(38, 46), (47, 51), (54, 62), (55, 74), (47, 71), (41, 60)], 4, True, .04); s.folds([(43, 52), (49, 66)])
    s.limb(lining, [(59, 56, 3.8), (59, 51, 3.6)], .02); s.hand(lining, 59, 48, -92, 17, 62, 1.1, .1)
    for x, y, z, c in ((58, 28, 3, "ffd0ec"), (63, 24, 2, "ff9ad6"), (55, 22, 2, "e24fae"), (60, 18, 2, "ae92f0"), (66, 30, 2, "e24fae"), (52, 30, 1, "ff9ad6"), (64, 15, 1, "ffd0ec"), (57, 12, 1, "e24fae")): [s.light([(x, y + j), (x + z - 1, y + j)], c) for j in range(z)]
    return put(w, s, "hush", scatter)

def scatter(im):
    """The side the power failed on comes off in blocks, as in the portrait."""
    rng = random.Random(9); p = im.load()
    for y in range(12, H, 3):
        edge = next((x for x in range(W) if p[x, y][3]), None)
        if edge is None: continue
        for n in range(3 + y // 40):
            if rng.random() < .42: continue
            x = edge + n * 3; block = im.crop((x, y, x + 3, y + 3)); im.paste((0, 0, 0, 0), (x, y, x + 3, y + 3)); away = rng.randrange(2, 9) + n % 3; size = 2 if away > 6 else 3
            if x - away >= 0: im.paste(block.crop((0, 0, size, size)), (x - away, y - n % 3))


# --- Cinder: in front of the furnace, with some of it in hand. ---------------

def cinder():
    w = Scene("240c12"); rng = random.Random(3); w.rect(0, 0, W, 14, "1a090f"); w.rect(0, 5, W, 4, "3a1a1c"); w.rect(0, 5, W, 1, "6a2c24"); [w.rect(x, 0, 5, 14, "3a1a1c") or w.rect(x + 4, 0, 1, 14, "6a2c24") for x in (8, 40, 78)]
    for y in range(15, H, 13):
        heights = [1 + (x * 5 + y * 3 + (x // 3) * 4) % 7 for x in range(W)]
        for x, t in enumerate(heights): w.rect(x, y + 10 - t, 1, t, "7a1e14"); w.rect(x, y + 10 - t // 2, 1, t // 2, "d8481c")
        w.rect(0, y + 9, W, 1, "ffa02e"); w.rect(0, y + 10, W, 3, "14080e"); w.rect(0, y + 10, W, 1, "4a1a18")
    for x in range(5, W, 17): w.rect(x, 14, 3, H, "14080e"); w.rect(x + 2, 14, 1, H, "4a1a18")
    for _ in range(26): w.dot(rng.randrange(W), rng.randrange(H), rng.choice(("ffd070", "ff8a2e")))
    s = Big(); ink = s.material(*INK); coal = s.material("17131f", "2c2638", "474054", "6c6480", "a49cbc"); rust = s.material("3d0f1c", "7a1e24", "bf3a2a", "f06a35", "ffb068")
    s.limb(rust, [(39, 48, 6.6), (48, 60, 6), (54, 68, 5.4), (58, 62, 4.6)], -.08); s.folds([(43, 54), (48, 58), (53, 56)], [(47, 66), (52, 66), (56, 70)])
    s.legs(coal, -.04); s.trunk(coal); s.folds([(14, 78), (24, 80), (34, 78)])
    s.shape(rust, [(9, 86), (20, 88), (22, 100), (18, 118), (0, 118), (4, 100)], 4, True, .02); s.shape(rust, [(30, 88), (40, 86), (46, 102), (50, 118), (36, 118), (33, 102)], 4, True, -.1); s.folds([(12, 92), (9, 108), (8, 116)], [(17, 94), (15, 112)], [(37, 92), (42, 114)])
    s.shape(coal, [(8, 83), (40, 83), (40, 90), (8, 90)], 2.4, False, .1); s.shape(rust, [(21, 82), (30, 82), (30, 91), (21, 91)], 2, False, .1); s.light([(24, 85), (27, 85)], "ffe48a"); s.light([(24, 87), (27, 87)], "ffb02e")
    s.shape(rust, [(4, 50), (12, 42), (25, 39), (38, 42), (45, 50), (41, 59), (37, 68), (35, 74), (36, 80), (12, 80), (13, 74), (11, 68), (7, 59)], 8, True, -.02); s.folds([(25, 48), (25, 76)], [(12, 66), (20, 70)], [(38, 62), (30, 69)], [(39, 52), (36, 60)]); s.head("cinder")
    for j in range(9):  # Rounds, on the belt across the chest
        x, y = 40 - j * 3.4, 47 + j * 3.2; s.light([(x - 1, y + 1), (x + 3, y + 5)], "14080e"); s.light([(x, y), (x + 1, y + 2)], "f2c14e"); s.light([(x + 1, y), (x + 2, y + 2)], "a8702a"); s.light([(x, y - 1), (x + 1, y - 1)], "ffe48a")
    s.limb(rust, [(8, 50, 7.2), (-2, 59, 6.6), (-9, 69, 5.8), (-5, 78, 5), (2, 83, 4.6)], .04); s.folds([(0, 52), (1, 59), (5, 63)], [(-8, 61), (-3, 65), (1, 67)]); s.limb(coal, [(-8, 72, 6.4), (-4, 79, 6), (4, 84, 5.2)], .02)
    for a, b, c in (((-13, 75), (-3, 71), "ffb02e"), ((-9, 82), (0, 76), "f2611d"), ((-2, 87), (4, 79), "a82a12")): s.light([a, b], c)
    s.fist(coal, 9, 87, .08); s.limb(coal, [(55, 69, 5.4), (59, 62, 5), (60, 55, 4.4)], .02); s.light([(55, 64), (63, 66)], "ffb02e"); s.light([(56, 60), (64, 61)], "f2611d")
    s.limb(coal, [(53, 47, 1.6), (56, 51, 2.4)], .1); s.limb(coal, [(67, 46, 1.6), (64, 50, 2.4)], .14); s.limb(coal, [(56, 51, 2.6), (64, 51, 2.6)], .1); s.limb(coal, [(57, 48, 1.4), (57, 50, 1.6)], .16); s.limb(coal, [(62, 48, 1.4), (62, 50, 1.6)], .16)
    for wide, tall, c, x0 in ((6, 34, "bf3a2a", 60), (5, 27, "f2611d", 60), (3.6, 19, "ffb02e", 60), (2, 11, "fff0a0", 60)):
        for j in range(tall): t = j / tall; half = wide * (1 - t) ** .8 * (1 if t > .15 else .75); bend = round(sin(j * .42) * 2.4 * t * 1.6); s.light([(round(x0 + bend - half), 48 - j), (round(x0 + bend + half), 48 - j)], c)
    for x, y, c in ((53, 24, "ffb02e"), (67, 20, "f2611d"), (56, 10, "ffb02e"), (65, 8, "bf3a2a"), (69, 32, "ffb02e"), (62, 3, "f2611d")): s.light([(x, y), (x, y + 1)], c)
    return put(w, s, "cinder")


# --- Parity: on the Skybridge, among the lamps they light for the others. -----

def parity():
    w = Scene("0c2028"); w.rect(0, 0, W, 26, "10262e"); w.rect(0, 26, W, 30, "143038"); rng = random.Random(8)
    for x in range(-8, W, 24): w.line(x, 0, x + 12, 28, "1e444c", 2); w.line(x + 24, 0, x + 12, 28, "1e444c", 2)
    w.rect(0, 28, W, 4, "2c5c62"); w.rect(0, 28, W, 1, "4f8a8c"); w.rect(0, 31, W, 1, "163a40")
    for x in range(0, W, 9): t = rng.randrange(8, 30); w.rect(x, 104 - t, 8, 40, "0a1a22"); w.dot(x + 3, 107 - t, "2a7a78")
    w.rect(0, 104, W, 16, "1a3c44"); w.rect(0, 104, W, 1, "4f8a8c"); [w.rect(x, 84, 1, 20, "2c5c62") for x in range(4, W, 10)]; w.rect(0, 83, W, 2, "4f8a8c"); w.rect(0, 85, W, 1, "163a40")
    for x, y in ((3, 36), (14, 44), (73, 40), (85, 34), (4, 62), (84, 60)):
        w.rect(x + 3, 32, 1, y - 32, "2c5c62"); w.rect(x + 2, y - 1, 3, 1, "4f8a8c"); w.rect(x, y, 7, 1, "4f8a8c"); w.rect(x, y + 1, 7, 9, "123c42"); w.rect(x + 1, y + 2, 5, 7, "1f9a98"); w.rect(x + 2, y + 3, 3, 5, "2ab8b0"); w.rect(x + 3, y + 4, 1, 3, "b8fff0"); w.rect(x, y + 10, 7, 1, "4f8a8c")
    s = Big(); ink = s.material(*INK); shell = s.material("3c4a74", "7484ae", "aebcd8", "dfe8f6", "ffffff"); gold = s.material("6e3d16", "b87a26", "f2c14e", "fff0a8"); cloth = s.material("0c2f3c", "125463", "1b8f98", "4fd3cc"); teal = s.material("125463", "1f9a98", "4fd3cc", "b8fff0", "ffffff")
    s.limb(ink, [(39, 49, 5), (46, 60, 4.6), (50, 70, 4.2), (51, 82, 3.6)], .06); s.shape(shell, [(37, 43), (45, 46), (49, 54), (46, 60), (39, 57)], 4, True, -.06); s.shape(shell, [(46, 66), (55, 65), (55, 79), (48, 80)], 3.4, True, -.02); s.light([(53, 67), (51, 71), (53, 75)], "f2c14e")
    s.legs(ink); s.trunk(ink, .02)
    for y in (68, 73, 78): s.seam([(14, y), (36, y)], 1)
    s.shape(shell, [(8, 96), (17, 91), (25, 97), (23, 118), (4, 118), (6, 104)], 5, True, .02); s.shape(shell, [(29, 95), (38, 92), (45, 100), (47, 118), (32, 118)], 5, True, -.08); s.light([(19, 95), (16, 101), (19, 106), (17, 112)], "f2c14e"); s.light([(39, 98), (41, 104), (39, 110)], "f2c14e"); s.folds([(8, 104), (22, 104)], [(32, 104), (45, 104)])
    s.shape(shell, [(9, 82), (39, 82), (41, 91), (30, 94), (25, 97), (19, 94), (8, 91)], 4, True, -.02); s.folds([(25, 84), (25, 95)])
    s.shape(shell, [(5, 50), (12, 43), (25, 41), (38, 43), (44, 50), (41, 60), (35, 66), (25, 68), (15, 66), (8, 60)], 7, True, .02); s.folds([(25, 50), (25, 67)], [(11, 60), (19, 63)], [(31, 63), (39, 58)])
    for c in ([(38, 46), (35, 51), (37, 55), (33, 60), (34, 64)], [(35, 51), (31, 52)], [(37, 55), (41, 57)]): s.light(c, "f2c14e")
    s.head("parity")
    s.shape(cloth, [(11, 35), (17, 33), (44, 80), (37, 83)], 2.4, False, .06); s.seam([(13, 36), (38, 80)], -1)
    s.shape(cloth, [(36, 82), (44, 82), (48, 98), (50, 112), (44, 109), (41, 112), (38, 98)], 2.4, True, .02); s.folds([(41, 86), (44, 106)]); s.shape(gold, [(36, 78), (44, 78), (44, 86), (36, 86)], 2, False); s.light([(39, 81), (41, 81)], "6e3d16"); s.light([(39, 83), (42, 83)], "6e3d16")
    # The lamp for the next one: carried low, by its ring.
    for a, b in (((47, 92), (51, 86)), ((57, 92), (53, 86))): s.light([a, b], "a3b1c6")
    s.shape(ink, [(45, 91), (59, 91), (59, 110), (45, 110)], 1.6, False, .1); s.shape(teal, [(47, 94), (57, 94), (57, 107), (47, 107)], 5, True, .2); s.light([(45, 92), (58, 92)], "4f8a8c"); s.light([(45, 109), (58, 109)], "4f8a8c"); s.light([(52, 93), (52, 108)], "125463"); s.fist(ink, 51, 85, .14)
    # The other hand on the break in the chest.
    s.limb(ink, [(8, 50, 5.4), (0, 62, 5), (-1, 72, 4.6), (8, 74, 4), (18, 68, 3.4)], .08); s.shape(shell, [(12, 42), (3, 43), (-3, 51), (-2, 60), (6, 61), (13, 54)], 4.4, True, .05); s.light([(4, 45), (6, 50), (3, 54), (5, 59)], "f2c14e")
    s.limb(shell, [(3, 76, 5), (9, 74.6, 4.8), (14, 71, 4.2)], .03); s.light([(6, 72), (9, 76), (7, 79)], "f2c14e"); s.hand(ink, 20, 67, -28, 9, -58, 1.05, .16)
    return put(w, s, "parity")


# --- Switch, seen: carrying the light down a street that has none. ------------

def switch():
    w = Scene("0a0a1e"); rng = random.Random(12); [w.dot(rng.randrange(W), rng.randrange(30), "2c2450") for _ in range(24)]
    for x, y, wide in ((0, 26, 20), (20, 38, 16), (36, 30, 14), (50, 42, 18), (68, 32, 28)):
        w.rect(x, y, wide, H, "100e26"); w.rect(x, y, wide, 1, "2c2450")
        for j in range(y + 4, 108, 7):
            for i in range(x + 3, x + wide - 3, 5): w.rect(i, j, 2, 4, "1a1638")
    for x, y in ((3, 37), (72, 57), (87, 43), (23, 63), (8, 86)): w.rect(x, y, 2, 4, "f2a02e"); w.rect(x, y, 2, 1, "ffd76a")
    w.rect(0, 108, W, 12, "14122e"); w.rect(0, 108, W, 1, "3a2f62")
    for step, t in ((0, .13), (6, .14), (12, .16)):  # The street lamp's cone and the lantern's reach, in hard steps
        for y in range(16, H):
            half = 6 + (y - 16) * .34 - step * .3 * y / 40
            for x in range(W):
                if abs(x + .5 - 65) < half: w.mix(x, y, "ffc85c", t)
    s = Big(); ink = s.material(*INK); steel = s.material(*STEEL); rose = s.material("3a1238", "7c2a62", "c44c8c", "f48abc", "ffd3e8"); lining = s.material("1d1238", "37246a", "5a3f9c", "8a6fd0"); lamp = s.material("a8501c", "f2a02e", "ffd76a", "fff6cf")
    s.limb(steel, [(-15, 114, 2.4), (-15, 60, 2.2), (-14, 20, 2), (-7, 4, 1.9), (8, -3, 1.8), (26, -2.6, 1.7), (39, 2, 1.5)], -.02); s.shape(steel, [(-20, 100), (-10, 100), (-9, 114), (-21, 114)], 2.4, False, -.04)
    s.limb(rose, [(39, 48, 6.4), (48, 57, 6), (55, 62, 5.4), (60, 58, 5)], -.05); s.folds([(43, 53), (48, 56), (51, 52)], [(50, 66), (54, 61), (52, 57)])
    s.legs(ink); s.trunk(ink)
    s.shape(rose, [(36, 74), (42, 82), (47, 98), (52, 118), (39, 118), (34, 96), (30, 80)], 5, True, -.08); s.shape(rose, [(12, 74), (22, 78), (20, 96), (17, 118), (-3, 118), (3, 96), (7, 82)], 5, True, .02); s.folds([(12, 84), (9, 100), (6, 114)], [(17, 86), (14, 108)], [(38, 84), (43, 104), (45, 114)]); s.light([(22, 82), (20, 98), (18, 111)], "8a6fd0"); s.light([(31, 84), (34, 98), (37, 111)], "5a3f9c")
    s.shape(rose, [(4, 50), (12, 42), (25, 39), (38, 42), (44, 50), (42, 62), (38, 72), (39, 82), (28, 86), (18, 86), (9, 82), (10, 70), (7, 60)], 8, True, .0); s.folds([(26, 50), (25, 85)], [(11, 60), (15, 70), (12, 80)], [(39, 56), (35, 66), (37, 78)]); s.folds([(27, 50), (26, 85)], change=1)
    s.shape(ink, [(8, 76), (40, 76), (40, 80), (8, 80)], 1.8, False, .14); s.shape(steel, [(22, 75), (29, 75), (29, 81), (22, 81)], 1.6, False)
    for n in range(7): s.light([(30 + n % 4 * 2, 60 + n // 4 * 2)] * 2, "ffd76a" if n == 3 else "7c2a62")  # Seven, one lit
    s.head("switch"); s.shape(lining, [(20, 46), (28, 39), (33, 45), (30, 60), (26, 57), (22, 61)], 2.4, False, .04); s.folds([(27, 42), (26, 56)])
    s.limb(rose, [(8, 49, 7), (1, 61, 6.4), (-1, 74, 5.6), (4, 85, 5.2), (9, 90, 4.8)], .05); s.folds([(-3, 58), (3, 60), (8, 57)], [(-6, 72), (0, 74), (5, 70)], [(-2, 83), (3, 81), (7, 77)]); s.shape(rose, [(4, 86), (17, 87), (17, 91), (4, 91)], 1.8, False, .1)
    # The lantern: held out, so that others can see.
    for y in range(62, 67): s.light([(62, y)] * 2, "a3b1c6")
    for a, b in (((56, 72), (62, 66)), ((68, 72), (62, 66))): s.light([a, b], "a3b1c6")
    s.shape(steel, [(55, 71), (69, 71), (69, 75), (55, 75)], 1.8, False); s.shape(lamp, [(56, 75), (68, 75), (68, 89), (56, 89)], 5, True, .28); s.shape(steel, [(55, 89), (69, 89), (69, 92), (55, 92)], 1.6, False, -.1); s.light([(56, 75), (56, 89)], "66748f"); s.light([(68, 75), (68, 89)], "66748f"); s.light([(62, 78), (62, 84)], "ffffff"); s.light([(61, 80), (61, 83)], "ffffff")
    s.limb(ink, [(61, 57, 3.4), (62, 58, 3.4)], .1); s.fist(ink, 62, 58, .16)
    return put(w, s, "switch")


# --- Dispatch: among the drawers, with the last copy. -------------------------

def dispatch():
    w = Scene("071421"); rng = random.Random(7)
    for y in range(2, H, 9):
        for x in range(1, W, 12):
            lit = rng.random(); tone = "0d2a3c" if lit < .66 else ("14506a" if lit < .92 else "2aa6bd"); w.rect(x, y, 10, 7, tone); w.rect(x, y, 10, 1, {"0d2a3c": "143a50", "14506a": "1c6a86", "2aa6bd": "72effe"}[tone]); w.rect(x + 3, y + 3, 4, 2, "071421"); w.rect(x + 3, y + 3, 4, 1, "1c4558")
    w.rect(74, 0, 2, H, "3a2a1e"); w.rect(88, 0, 2, H, "3a2a1e"); w.rect(75, 0, 1, H, "a8702a"); w.rect(89, 0, 1, H, "a8702a"); [w.rect(76, y, 12, 2, "5a3516") or w.rect(76, y, 12, 1, "a8702a") for y in range(8, H, 14)]
    w.rect(2, 74, 16, 3, "14506a"); w.rect(2, 77, 16, 5, "0a2030"); [w.rect(x, 71, 1, 4, c) for x, c in ((4, "c8fbff"), (6, "72effe"), (7, "c8fbff"), (10, "e8b04a"), (13, "72effe"))]  # A drawer left open
    s = Big(); coat = s.material("08121f", "10273a", "1c4558", "2f6d7d", "58a3a8"); brass = s.material("5a3516", "a8702a", "e8b04a", "ffe6a0"); ink = s.material(*INK); shell = s.material("26364a", "4a6379", "7f9dac", "b9d2d4", "eefaf2"); paper = s.material("3f6a78", "7fb4b8", "c8e8e0", "f4fff8")
    s.legs(ink, -.04); s.trunk(ink)
    s.shape(coat, [(32, 60), (40, 70), (45, 90), (52, 118), (38, 118), (33, 92), (28, 72)], 6, True, -.06); s.shape(coat, [(14, 60), (22, 70), (21, 92), (18, 118), (-6, 118), (1, 92), (7, 72)], 6, True, .02); s.folds([(11, 76), (7, 96), (2, 114)], [(17, 80), (13, 110)], [(38, 76), (43, 98), (46, 114)])
    s.shape(coat, [(4, 50), (12, 42), (25, 39), (38, 42), (44, 50), (42, 62), (37, 74), (28, 80), (18, 78), (10, 74), (7, 60)], 8, True, .01); s.folds([(27, 48), (24, 78)], [(12, 58), (16, 70)], [(39, 56), (35, 68)]); s.folds([(28, 48), (25, 78)], change=1); [s.light([(29, y), (30, y)], "e8b04a") or s.light([(29, y + 1), (30, y + 1)], "a8702a") for y in (54, 62)]
    s.head("dispatch")
    # The key, on its chain.
    s.light([(26, 41), (24, 47), (22, 50)], "a8702a"); s.light([(30, 41), (24, 49)], "e8b04a"); s.shape(brass, [(19, 50), (25, 50), (26, 55), (22, 57.4), (18, 55)], 2); s.light([(21, 53), (23, 53)], "10273a"); s.light([(22, 57), (22, 64)], "e8b04a"); s.light([(23, 57), (23, 64)], "a8702a"); s.light([(24, 61), (25, 61)], "e8b04a"); s.light([(24, 63), (25, 63)], "e8b04a")
    # The file nobody else kept.
    s.shape(paper, [(24, 62), (45, 58), (47, 76), (26, 80)], 1.4, False, .02); s.shape(coat, [(21, 66), (43, 62), (46, 82), (24, 86)], 2, False, .1); s.light([(24, 69), (32, 67)], "72effe"); s.light([(25, 72), (36, 70)], "2aa6bd"); s.light([(38, 66), (41, 65)], "e8b04a"); s.light([(38, 67), (41, 66)], "a8702a")
    s.limb(coat, [(39, 48, 6.4), (48, 60, 6), (52, 72, 5.6), (49, 80, 5), (43, 82, 4.4)], -.03); s.folds([(43, 54), (48, 58), (53, 56)], [(47, 68), (52, 70), (56, 67)], [(46, 77), (52, 82)]); s.shape(ink, [(40, 77), (46, 77), (46, 87), (40, 86)], 2, True, .14); s.hand(ink, 39, 82, 190, 8, 60, 1., .16)
    # A hand to the headset: listening.
    s.limb(coat, [(8, 49, 7), (-1, 57, 6.6), (-9, 60, 6), (-7, 48, 5.2), (-2, 38, 4.8)], .05); s.folds([(1, 51), (0, 58), (3, 63)], [(-7, 66), (-7, 58), (-3, 53)], [(-12, 50), (-6, 47)]); s.limb(ink, [(-2, 38, 5), (0, 35, 4.8)], .14); s.hand(ink, 2, 31, -56, 6, 58, 1.05, .16)
    return put(w, s, "dispatch")


CAST = ("vesper", "tether", "hush", "cinder", "parity", "switch", "dispatch")


def main():
    OUT.mkdir(exist_ok=True); names = sys.argv[1:] or CAST; sheet = []
    for name in names:
        im = globals()[name](); sheet.append(im); im.resize((W * SCALE, H * SCALE), Image.NEAREST).save(OUT / f"{name}.png", optimize=True)
    if len(sheet) == len(CAST):
        out = Image.new("RGB", (len(sheet) * (W + 2) - 2, H), rgb("05070f")); [out.paste(im, (i * (W + 2), 0)) for i, im in enumerate(sheet)]; out.resize((out.width * 4, H * 4), Image.NEAREST).save(OUT / "everyone.png", optimize=True)


if __name__ == "__main__": main()
