"""Three directions for a new Switch, for choosing between. Not used by the game.

None of them wears a mask, and none of them has eyes or a mouth.
A, The Lamp: the head is the street lamp they used to light.
B, The Seventh: the head is seven tiles, the six runners' and their own.
C, The Live Wire: nothing is left of the head but the current.
Rebuild: py SPRITES-suggestions/global/source/switch_concepts.py
"""
from math import cos, hypot, pi, radians, sin
import random, sys
from PIL import Image
import bigart, forge
W, H = 136, 172
forge.W, forge.H, forge.OX, forge.OY = W, H, 44, 18; bigart.W, bigart.H = W, H  # Points: x -44 to 91, y -18 to 153
from bigart import Big, Scene, INK, STEEL, OUT, rgb

NIGHT = ("0a0918", "161430", "26224c", "3e3874", "6c62aa"); ROSE = ("3a1238", "7c2a62", "c44c8c", "f48abc", "ffd3e8"); BRASS = ("4a2a14", "8a5a24", "d09a3c", "ffd878", "fff6cf")
FLOOR = 150


class Figure(Big):
    def trim(self, points, light, dark=None):
        """An edge two pixels thick: the lit one above the dark one."""
        if dark: self.light([(x, y + 1) for x, y in points], dark)
        self.light(points, light)
    def stitch(self, points, color, gap=3):
        for i, (x, y) in enumerate(self._path(self.at(points))):
            if i % gap == 0: self.light([(x - forge.OX, y - forge.OY)], color)
    def dots(self, points, color, under=None):
        for x, y in points:
            self.light([(x, y)], color)
            if under: self.light([(x, y + 1)], under)
    def bolt(self, points, wide=1, colors=("ffffff", "ff9ad6", "c44c8c")):
        """Current: white in the middle, colour on both sides."""
        path = self._path(self.at(points)); put = lambda x, y, c, over: self.fixed.update({(x, y): rgb(c)}) if 0 <= x < W and 0 <= y < H and (over or (x, y) not in self.fixed) else None
        for ring in range(wide, -1, -1):
            for x, y in path:
                for d in range(-ring, ring + 1): put(x + d, y, colors[ring], ring < 2)
    def warm(self, x, y, reach, by=1, above=0):
        """What stands near a light is a tone brighter on the side that faces it."""
        X, Y = x + forge.OX, y + forge.OY
        for j in range(max(0, int(Y - reach)), min(H, int(Y + reach))):
            for i in range(max(0, int(X - reach)), min(W, int(X + reach))):
                if self.ramp[j, i] >= 0 and hypot(i - X, j - Y) < reach and self.tone[j, i] >= above: self.tone[j, i] = min(len(self.ramps[self.ramp[j, i]]) - 1, self.tone[j, i] + by)
    def tile(self, colors, x, y, r):
        """One seat of The H.E.X.A: a flat-topped hexagon, bevelled, with a smaller one cut into it."""
        x, y = round(x), round(y); tall = round(r * .87); half = lambda j, q, t: round(q - abs(j) * (q * .5) / max(t, 1)); inner, low = r * .55, round(r * .5)
        for j in range(-tall - 1, tall + 2): h = half(min(tall, abs(j)), r, tall) + (abs(j) <= tall); self.light([(x - h, y + j), (x + h, y + j)], "0a0814")
        for j in range(-tall, tall + 1):
            h = half(j, r, tall); self.light([(x - h, y + j), (x + h, y + j)], colors[2]); self.light([(x - h, y + j)], colors[1]); self.light([(x + h, y + j)], colors[4] if j < 0 else colors[3])
            if abs(j) == tall: self.light([(x - h, y + j), (x + h, y + j)], colors[4] if j < 0 else colors[0])
            if r > 4 and abs(j) <= low: q = half(j, inner, low); self.light([(x - q, y + j), (x + q, y + j)], colors[1] if j > -low else colors[0])
    def stand(self, cloth, boot, trim_, sole, near=((17, 86), (10, 115), (7, 141)), far=((32, 86), (43, 113), (45, 140))):
        for (hip, knee, ankle), b, side in ((far, -.12, 1), (near, .02, 0)):
            self.limb(cloth, [hip + (8.4,), ((hip[0] + knee[0]) / 2 + (1 if side else -1), (hip[1] + knee[1]) / 2, 7.8), knee + (5.6,), ((knee[0] + ankle[0]) / 2 - 1, (knee[1] * .6 + ankle[1] * .4), 5.9), ankle + (3.8,)], b)
            self.folds([(hip[0] - 5, hip[1] + 12), (hip[0] + 2, hip[1] + 15)], [(knee[0] - 5, knee[1] - 3), (knee[0] + 3, knee[1] - 1)], [(knee[0] - 4, knee[1] + 3), (knee[0] + 4, knee[1] + 2)])
            x, y = ankle; k = (knee[0] * .55 + x * .45, knee[1] * .55 + y * .45)
            self.shape(boot, [(k[0] - 6.4, k[1] - 2), (k[0] + 6.6, k[1] - 3.4), (x + 5, y - 2), (x + 7, y + 2), (x + 14, y + 6), (x + 15.4, FLOOR), (x - 5.6, FLOOR), (x - 5.4, y)], 4, False, b + .03)
            self.trim([(k[0] - 6, k[1] - 2), (k[0] + 6, k[1] - 3)], *trim_)
            for d in (.34, .62): cx, cy = k[0] + (x - k[0]) * d, k[1] + (y - k[1]) * d; self.light([(cx - 5.4, cy + 1), (cx + 5, cy)], "05070f"); self.light([(cx + 2, cy), (cx + 3, cy)], trim_[0])
            self.seam([(x - 3, y + 4), (x + 6, y + 4)], -1); self.seam([(x + 1, k[1] + 4), (x + 1, y + 2)], 1); self.light([(x - 5, FLOOR), (x + 15, FLOOR)], sole)


def street(k):
    """Blackout, with its one working lamp's worth of light. The same street behind all three."""
    w = Scene("0a0a1e"); rng = random.Random(12); w.rect(0, 0, W, 40, "080818"); [w.dot(rng.randrange(W), rng.randrange(50), "2c2450") for _ in range(34)]
    for x, y, wide in ((0, 40, 22), (22, 58, 18), (40, 34, 16), (56, 52, 22), (78, 44, 18), (96, 62, 16), (112, 38, 26)):
        w.rect(x, y, wide, H, "100e26"); w.rect(x, y, wide, 1, "2c2450"); w.rect(x + wide - 1, y, 1, H, "0a0a1e")
        for j in range(y + 5, FLOOR + 14, 8):
            for i in range(x + 3, x + wide - 4, 5): w.rect(i, j, 3, 5, "17143a"); w.rect(i, j, 3, 1, "201a4a")
    w.rect(0, FLOOR + 18, W, 4, "1a1638"); w.rect(0, FLOOR + 18, W, 1, "4a3c7c"); [w.rect(x, FLOOR + 19, 1, 3, "0a0a1e") for x in range(6, W, 17)]
    for x in range(W):
        for y in range(H):
            d = hypot((x - k[0]) * 1., (y - k[1]) * .85)
            for reach in (62, 46, 31):
                if d < reach: w.mix(x, y, k[2], .10)
    return w


def finish(w, s, rim):
    im = s.image(rim=rim); w.im.alpha_composite(im); return w.im.convert("RGB")


# --- A: the head is the lamp ---------------------------------------------------

def lamp():
    w = street((70, 34, "ffb45c")); s = Figure(); ink = s.material(*INK); steel = s.material(*STEEL); night = s.material(*NIGHT); rose = s.material(*ROSE); brass = s.material(*BRASS); iron = s.material("0c0c18", "1c1c30", "34344e", "585874", "9090aa")
    glass = s.material("1a0c24", "3a1a3c", "6a2c48"); glow = s.material("f2a02e", "ffd76a", "fff6cf")
    # The coat behind: its lining is the only colour left in the district.
    s.shape(rose, [(8, 70), (40, 70), (50, 100), (60, 128), (54, 140), (47, 130), (40, 143), (33, 126), (16, 126), (6, 142), (-2, 132), (-14, 146), (-22, 136), (-12, 112), (2, 90)], 6, True, -.16); s.folds([(4, 92), (-8, 126), (-14, 142)], [(12, 96), (4, 134)], [(42, 92), (48, 118), (52, 134)], [(34, 94), (39, 134)])
    s.limb(rose, [(12, 40, 3.4), (-2, 38, 4), (-14, 45, 3.8), (-26, 40, 3.4), (-39, 47, 2)], .02); s.limb(rose, [(12, 44, 3), (0, 48, 3.6), (-12, 57, 3.2), (-23, 55, 2.8), (-33, 63, 1.4)], -.14)  # Scarf
    s.folds([(8, 39), (-2, 37), (-14, 44), (-30, 41)], [(2, 47), (-12, 56), (-26, 56)]); s.stitch([(-30, 42), (-37, 47)], "ffd3e8", 2); s.stitch([(-26, 56), (-32, 62)], "f48abc", 2)
    s.limb(night, [(39, 48, 6.6), (49, 58, 5.8), (57, 66, 5.4), (63, 60, 4.6)], -.06); s.folds([(43, 53), (48, 58), (53, 54)], [(51, 68), (55, 64), (54, 59)], [(47, 63), (52, 66)])
    s.stand(ink, night, ("ffd878", "8a5a24"), "ffd878")
    # Front skirts of the coat, with their brass edge.
    s.shape(night, [(34, 78), (41, 84), (48, 104), (56, 124), (47, 130), (41, 122), (35, 104), (29, 86)], 5, True, -.06); s.trim([(31, 86), (36, 104), (42, 122), (47, 129)], "d09a3c", "4a2a14"); s.folds([(37, 84), (43, 104), (50, 124)], [(40, 90), (47, 108)])
    s.shape(night, [(11, 78), (22, 82), (19, 102), (12, 122), (4, 134), (-3, 126), (-13, 137), (-17, 126), (-7, 104), (5, 88)], 6, True, .02); s.trim([(22, 84), (18, 103), (11, 122), (5, 133)], "d09a3c", "4a2a14"); s.folds([(12, 86), (4, 106), (-3, 124)], [(17, 88), (11, 110), (5, 126)], [(5, 92), (-7, 118), (-13, 132)]); s.folds([(9, 88), (0, 110)], change=1)
    for j, c in enumerate(("e63b46", "f6b73c", "9a7be0", "ff8a2e", "4fd3cc", "72effe")): s.light([(-14 + j * 4, 126 - j * 1.4 - (j % 2)), (-13 + j * 4, 126 - j * 1.4 - (j % 2))], c)  # Six stitches, one for each of them
    s.shape(night, [(4, 50), (12, 43), (25, 40), (38, 43), (44, 50), (41, 60), (37, 70), (37, 80), (38, 87), (11, 87), (12, 78), (11, 68), (7, 60)], 8, True, .0)
    s.folds([(12, 58), (16, 70), (13, 82)], [(39, 58), (35, 68), (37, 82)]); s.seam([(27, 50), (26, 86)], -2); s.seam([(28, 50), (27, 86)], 1); s.dots([(22, y) for y in (58, 65, 72)] + [(32, y) for y in (58, 65, 72)], "fff6cf", "8a5a24"); [s.light([(23, y), (23, y)], "d09a3c") for y in (58, 65, 72)]; [s.light([(33, y), (33, y)], "d09a3c") for y in (58, 65, 72)]
    s.trim([(18, 52), (24, 58)], "3e3874"); s.shape(ink, [(9, 78), (40, 78), (40, 84), (9, 84)], 2, False, .12); s.shape(brass, [(23, 77), (31, 77), (31, 85), (23, 85)], 2, False); s.light([(26, 80), (28, 80)], "4a2a14"); s.light([(26, 82), (28, 82)], "4a2a14")
    for j in range(7):  # Seven fuses on the belt; one still works
        x = 10 + j * 1.9 if j < 6 else 35; s.light([(x, 79), (x, 82)], ("7c2a62", "3a1238")[j % 2] if j < 6 else "fff6cf"); s.light([(36, 79), (36, 82)], "ffd76a")
    # Where the seventh tile was torn out, the light comes through.
    s.tile(("0c0c18", "1c1c30", "34344e", "585874", "9090aa"), 34, 53, 6); s.shape(glow, [(31, 53), (32.6, 50), (35.6, 50), (37, 53), (35.6, 56), (32.6, 56)], 2, False, .1); s.light([(39, 55), (41, 59), (40, 62)], "ffd76a"); s.light([(30, 56), (28, 59)], "f2a02e")
    # Shoulder cape and a collar that keeps the wind off the flame.
    s.shape(night, [(14, 40), (4, 43), (-3, 52), (-4, 63), (2, 61), (6, 66), (11, 60), (16, 62), (20, 50)], 5, True, .06); s.trim([(-3, 63), (2, 61), (6, 65), (11, 60), (16, 61)], "d09a3c", "4a2a14"); s.folds([(6, 46), (3, 58)], [(12, 45), (9, 58)]); s.shape(night, [(34, 41), (43, 43), (49, 50), (51, 58), (46, 57), (42, 60), (38, 52)], 4, True, -.04); s.trim([(38, 54), (42, 59), (46, 57), (50, 58)], "d09a3c", "4a2a14")
    s.limb(iron, [(25, 32, 4.4), (25, 42, 6)], .06); [s.light([(20, y), (30, y)], "0c0c18") for y in (36, 39)]
    s.shape(night, [(4, 45), (7, 32), (12, 27), (18, 35), (27, 44), (21, 51), (8, 51)], 4, True, .08); s.shape(night, [(45, 45), (44, 34), (39, 29), (34, 36), (27, 44), (32, 51), (42, 50)], 3, True, -.05); s.trim([(12, 28), (18, 36), (27, 44)], "ffd878", "8a5a24"); s.trim([(39, 30), (34, 37), (28, 44)], "d09a3c", "4a2a14"); s.folds([(9, 34), (12, 46)], [(41, 36), (38, 46)])
    s.shape(rose, [(9, 41), (18, 44), (27, 48), (35, 45), (42, 41), (42, 46), (34, 50), (27, 53), (17, 50), (9, 47)], 3, True, .04); s.folds([(11, 44), (19, 47), (27, 50), (34, 48)], [(24, 48), (26, 53)])
    # The head. An old street lamp: iron cap, four panes, and somebody at home.
    s.shape(iron, [(15, 27), (35, 27), (33, 33), (17, 33)], 3, False, .05); s.trim([(15, 28), (35, 28)], "ffd878", "8a5a24")
    s.shape(glass, [(9, 6), (41, 6), (36, 27), (14, 27)], 3, False, -.1)
    for y in range(7, 27):  # The panes hold the light: brightest around the flame
        a, b = 10 + (y - 6) * .24, 40 - (y - 6) * .24
        for x in range(int(a) + 1, int(b)):
            d = hypot((x - 29) + (y - 16) * .55, (y - 16) * .6); c = "f2a02e" if d < 4 else "d8602c" if d < 7 else "a8385a" if d < 11 else "6a2456" if d < 16 else None
            if c: s.light([(x, y)], c)
    flame = lambda pts, c: [s.light([(a, y), (b, y)], c) for y, a, b in pts]
    flame([(8, 34, 34), (9, 33, 35), (10, 32, 35), (11, 31, 35), (12, 31, 34), (13, 30, 34), (14, 30, 32), (15, 30, 30)], "fff6cf"); flame([(10, 33, 34), (11, 32, 34), (12, 32, 33), (13, 31, 32)], "ffffff")  # The breakline, burning: still two halves
    flame([(17, 27, 27), (18, 26, 28), (19, 25, 29), (20, 24, 29), (21, 24, 29), (22, 24, 28), (23, 25, 27)], "fff6cf"); flame([(19, 26, 28), (20, 25, 28), (21, 25, 28), (22, 25, 27)], "ffffff"); s.light([(16, 25), (34, 25)], "34344e"); s.light([(25, 24), (27, 24)], "9090aa")
    for a, b in (((9, 6), (14, 27)), ((41, 6), (36, 27)), ((17, 6), (20, 27))): s.light([a, b], "34344e"); s.light([(a[0] + 1, a[1]), (b[0] + 1, b[1])], "0c0c18" if a[0] != 41 else "585874")
    s.light([(12, 8), (14, 13), (13, 16), (16, 21)], "f48abc"); s.light([(14, 13), (17, 14)], "f48abc")  # A crack in one pane
    s.shape(iron, [(5, 5.4), (45, 5.4), (43, 8.4), (7, 8.4)], 2, False, .1); s.shape(iron, [(9, 5), (13, -2), (20, -6), (30, -6), (37, -2), (41, 5)], 5, True, .08); s.trim([(6, 6), (44, 6)], "ffd878", "8a5a24"); s.seam([(18, -5), (15, 4)], -1); s.seam([(31, -5), (34, 4)], -1); [s.light([(x, 1), (x + 2, 1)], "f2a02e") for x in (18, 24, 30)]
    s.shape(iron, [(20, -5), (30, -5), (28, -10), (22, -10)], 2, False, .1); s.limb(brass, [(25, -10, 1.6), (25, -13, 2.4)], .1); s.limb(iron, [(9, 4, 1), (4, -2, 1), (3, -9, 1), (8, -14, 1), (14, -14, 1)], .16)  # A bent bracket: they pulled free of the post
    s.warm(28, 18, 34, 1, 1)
    # The lamplighter's pole.
    s.limb(steel, [(67, 150, 1.3), (65, 60, 1.3), (63, 2, 1.3)], .02); [s.shape(brass, [(63 + d, y), (68 + d, y), (68 + d, y + 3), (63 + d, y + 3)], 1.4, False) for y, d in ((12, -2), (40, -1), (84, 0), (118, 1))]
    s.limb(brass, [(63, 2, 1.4), (66, -5, 1.4), (73, -6, 1.3), (75, 0, 1.2), (72, 3, 1)], .04); s.limb(brass, [(63, 3, 2), (61, -4, 1.6)], .05); flame([(-14, 60, 60), (-13, 60, 61), (-12, 59, 61), (-11, 59, 62), (-10, 58, 62), (-9, 58, 62), (-8, 58, 62), (-7, 59, 61)], "ffb02e"); flame([(-11, 60, 60), (-10, 60, 61), (-9, 59, 61), (-8, 60, 61)], "fff6cf")
    s.shape(rose, [(57, 60), (64, 54), (68, 58), (61, 65)], 2, False, .05); s.fist(ink, 65, 55, .16); s.light([(62, 52), (68, 52)], "ffd878")
    # Near hand in the pocket, as if none of this were a hurry.
    s.limb(night, [(8, 50, 6.4), (0, 63, 6), (-2, 74, 5.4), (4, 84, 5), (9, 88, 4.6)], .05); s.folds([(-4, 62), (2, 65), (6, 61)], [(-7, 73), (-1, 75), (4, 71)], [(-1, 84), (3, 81)]); s.shape(rose, [(3, 84), (15, 86), (14, 91), (3, 90)], 2, False, .06); s.shape(night, [(14, 40), (4, 43), (-3, 52), (-5, 62), (1, 60), (6, 65), (11, 59), (15, 61), (19, 50)], 5, True, .07); s.trim([(-4, 62), (1, 60), (6, 64), (11, 59), (15, 60)], "ffd878", "8a5a24"); s.folds([(6, 46), (2, 57)], [(12, 45), (8, 57)])
    for x, y in ((14, 92), (16, 96), (18, 93)): s.light([(12, 91), (x, y)], "8a5a24"); s.light([(x, y), (x, y + 3)], "ffd878")  # Keys
    for x, y, c in ((47, -4, "ffd76a"), (52, 6, "ff9ad6"), (4, 14, "ffd76a"), (-4, 24, "ff9ad6"), (54, -14, "f2a02e"), (72, -14, "ffd76a")): s.light([(x, y)], c)
    return finish(w, s, "a8583c")


# --- B: the head is seven seats ------------------------------------------------

CREW = dict(vesper=("5c1230", "a01f3c", "e63b46", "ff7a66", "ffc0b0"), tether=("4a2418", "8a4a1c", "cf8425", "f6b73c", "ffe08a"), hush=("1c1440", "33246a", "6549ab", "9a7be0", "d0b8ff"), cinder=("3d0f1c", "7a1e24", "d8481c", "ff8a2e", "ffd070"), parity=("3c4a74", "7484ae", "aebcd8", "dfe8f6", "ffffff"), dispatch=("0c2f3c", "125463", "1b8f98", "4fd3cc", "b8fff0"))

def seventh():
    w = street((70, 34, "ff7ac0")); s = Figure(); ink = s.material(*INK); steel = s.material(*STEEL); m = {k: s.material(*v) for k, v in CREW.items()}; glow = s.material("ff9ad6", "ffd3e8", "ffffff"); gold = s.material("6e3d16", "b87a26", "f2c14e", "fff0a8"); coal = s.material("17131f", "2c2638", "474054", "6c6480", "a49cbc"); coat = s.material("0d0b18", "1b1828", "302b42", "4e4764", "80789a")
    pink = lambda *lines: [s.light(l, "ff9ad6") for l in lines]
    # Hush: the cloak, still coming apart. Vesper: the ribbon.
    s.shape(m["hush"], [(12, 44), (2, 52), (-6, 74), (-16, 100), (-26, 132), (-12, 126), (-4, 138), (8, 124), (20, 128), (30, 124), (22, 60)], 7, True, -.06); s.folds([(4, 58), (-6, 90), (-16, 122)], [(10, 60), (4, 96), (-2, 128)], [(16, 70), (12, 118)]); s.folds([(6, 60), (-3, 92)], change=1)
    rng = random.Random(5)
    for _ in range(46): x, y = rng.randrange(-36, 0), rng.randrange(84, 146); z = rng.choice((1, 2, 2, 3)); (x + (146 - y) * .35 < 2) and [s.light([(x, y + j), (x + z - 1, y + j)], ("6549ab", "9a7be0", "33246a", "ff9ad6")[(x + y) % 4]) for j in range(z)]
    s.limb(m["vesper"], [(12, 40, 3.2), (-2, 36, 3.8), (-14, 43, 3.4), (-26, 37, 3), (-40, 43, 1.6)], .05); s.limb(m["vesper"], [(12, 45, 2.8), (0, 48, 3.4), (-12, 56, 3), (-24, 53, 2.4), (-34, 60, 1.2)], -.12); s.folds([(8, 38), (-2, 35), (-14, 42), (-32, 39)])
    # Far arm: Cinder's, with the furnace still in it.
    s.limb(m["cinder"], [(39, 49, 6.6), (48, 60, 6), (54, 70, 5.6)], -.1); s.folds([(43, 54), (48, 58), (53, 56)]); s.limb(coal, [(53, 67, 6.4), (58, 76, 6), (61, 86, 5)], .04)
    for a, b, c in (((48, 71), (59, 66), "ffd070"), ((52, 77), (64, 72), "ff8a2e"), ((55, 83), (66, 79), "ffd070")): s.light([a, b], c); s.light([(a[0], a[1] + 1), (b[0], b[1] + 1)], "7a1e24")
    s.hand(coal, 62, 88, 78, 15, 60, 1.25, .12); [s.light([(x, y)], c) for x, y, c in ((60, 104, "ffd070"), (67, 106, "ff8a2e"), (63, 110, "d8481c"), (70, 101, "ffd070"), (57, 108, "ff8a2e"))]
    s.stand(ink, coat, ("f48abc", "7c2a62"), "ff9ad6")
    # Legs: Parity's mended plates on one, Tether's steel on the other.
    s.shape(m["parity"], [(10, 94), (20, 92), (21, 104), (16, 110), (8, 108), (7, 100)], 4, True, .02); s.light([(17, 94), (13, 99), (16, 103), (12, 108)], "f2c14e"); s.light([(13, 99), (9, 100)], "f2c14e"); s.shape(m["parity"], [(4, 111), (15, 109), (16, 118), (10, 122), (4, 118)], 3, True, .06); s.light([(11, 111), (9, 116), (11, 120)], "f2c14e")
    s.shape(steel, [(35, 109), (47, 107), (49, 116), (44, 121), (36, 118)], 3, False, -.02); s.light([(38, 113), (46, 112)], "f6b73c"); s.light([(36, 97), (44, 94)], "f6b73c"); s.light([(36, 98), (44, 95)], "8a4a1c")
    # Dispatch: the long coat, cut open.
    s.shape(m["dispatch"], [(32, 78), (41, 82), (48, 100), (54, 122), (46, 126), (39, 112), (32, 94)], 5, True, -.12); s.shape(m["dispatch"], [(10, 78), (22, 80), (18, 98), (10, 116), (2, 122), (-4, 114), (4, 94)], 5, True, -.08); s.folds([(38, 86), (46, 112)], [(14, 84), (7, 104), (3, 118)], [(9, 88), (1, 110)]); pink([(22, 82), (18, 99), (10, 116), (3, 121)], [(33, 92), (39, 112), (46, 125)])
    # Chest: one side Parity's porcelain, one side everyone's dark cloth. Sewn with light.
    s.shape(coat, [(4, 50), (12, 43), (25, 40), (38, 43), (44, 50), (41, 60), (37, 70), (37, 80), (38, 86), (11, 86), (12, 78), (11, 68), (7, 60)], 8, True, .02); s.folds([(12, 60), (16, 72), (13, 82)], [(37, 68), (34, 78)])
    s.shape(m["parity"], [(26, 44), (38, 43), (44, 50), (41, 60), (37, 69), (36, 78), (25, 78), (23, 64), (26, 54)], 3, False, .02); [s.light(c, "f2c14e") for c in ([(38, 46), (35, 51), (38, 55), (34, 60), (35, 64)], [(35, 51), (30, 52)], [(38, 55), (42, 56)], [(34, 60), (29, 62)], [(35, 64), (32, 69), (34, 73), (31, 77)])]; s.folds([(25, 70), (37, 69)])
    s.shape(m["tether"], [(6, 46), (21, 44), (22, 53), (21, 60), (9, 56)], 2, False, -.04); s.folds([(8, 51), (21, 54)]); s.shape(m["tether"], [(10, 62), (21, 65), (21, 69), (12, 67)], 1.6, False, .02); s.shape(steel, [(16, 63), (20, 64), (20, 70), (16, 69)], 1.4, False)
    for y in range(47, 86, 3): x = 24 - (2 if 52 < y < 64 else 0); s.light([(x - 2, y), (x + 1, y + 1)], "ff9ad6"); s.light([(x, y + 2)], "ffffff")
    s.seam([(14, 72), (35, 72)], -1); s.stitch([(12, 70), (36, 70)], "c44c8c", 3)
    s.shape(ink, [(9, 78), (40, 78), (40, 84), (9, 84)], 2, False, .12); [s.light([(12 + j * 4.4, 80), (13 + j * 4.4, 80)], c) or s.light([(12 + j * 4.4, 81), (13 + j * 4.4, 81)], c) for j, c in enumerate(("e63b46", "f6b73c", "9a7be0", "ff8a2e", "dfe8f6", "4fd3cc"))]; s.light([(38, 80), (39, 80)], "ffffff"); s.light([(38, 81), (39, 81)], "ffffff")
    # Collar, with nothing in it.
    s.shape(ink, [(12, 38), (20, 34), (32, 34), (39, 38), (34, 44), (18, 44)], 4, True, -.1)
    s.shape(coat, [(3, 46), (6, 33), (11, 28), (17, 36), (27, 45), (21, 52), (7, 52)], 4, True, .1); s.shape(m["dispatch"], [(46, 46), (45, 35), (40, 30), (35, 37), (27, 45), (32, 52), (43, 51)], 3, True, -.1); s.folds([(8, 36), (11, 48)], [(42, 37), (38, 48)]); pink([(11, 29), (17, 37), (27, 45)], [(40, 31), (35, 38), (28, 45)])
    s.shape(m["vesper"], [(8, 42), (18, 45), (27, 49), (35, 46), (43, 42), (43, 46), (34, 51), (27, 54), (17, 50), (8, 47)], 2.8, True, .04); s.folds([(11, 45), (19, 48), (27, 51), (35, 48)])
    # The head: six seats that chose to sit together, round the one that said no.
    order = ("vesper", "parity", "dispatch", "cinder", "tether", "hush"); cx, cy = 26, 12
    spots = []
    for i, who in enumerate(order):
        a = -90 + 60 * i; r = 12.4 + (0, 1.6, 0, 0, 0, 3)[i]; spots.append((cx + cos(radians(a)) * r, cy + sin(radians(a)) * r))
    for i, (x, y) in enumerate(spots): s.bolt([(cx, cy), ((cx + x) / 2 + (1, -2)[i % 2], (cy + y) / 2 + (2, -1)[i % 2]), (x, y)], 1)
    s.bolt([(26, 32), (23, 35), (27, 38), (25, 42)], 1); s.bolt([(31, 30), (33, 35), (30, 40)], 0)
    for i, who in enumerate(order): x, y = spots[i]; s.tile(CREW[who], x, y, 6)
    s.tile(("f48abc", "ffffff", "ffffff", "ffffff", "ffffff"), cx, cy, 6); [s.light([(x + t, y), (x2 + t, y2)], "c44c8c") for t in (0, 1) for x, y, x2, y2 in ((28, cy - 4, 26, cy - 1), (24, cy + 1, 22, cy + 4))]
    for x, y, r, who in ((3, -2, 2.6, "hush"), (-3, 8, 1.8, "hush"), (48, 2, 2.4, "parity"), (53, 10, 1.6, "parity"), (17, -11, 1.8, "vesper")): s.tile(CREW[who], x, y, r)  # Chips
    s.warm(26, 16, 34, 1, 1)
    # Near arm: Tether's, hook and all.
    s.limb(m["tether"], [(8, 50, 7), (0, 61, 6.4), (-4, 70, 5.8)], .02); s.folds([(-4, 60), (1, 63), (6, 59)], [(-7, 67), (-2, 69)]); s.shape(steel, [(-11, 68), (3, 70), (3, 84), (-10, 84)], 4, False, .04); s.light([(-8, 73), (0, 74)], "f6b73c"); s.light([(-8, 78), (0, 79)], "39455f"); [s.light([(x, 81)], "e6eef6") for x in (-7, -3, 1)]
    s.fist(ink, -3, 88, .16); [s.light([(-3 + (y % 4 < 2), y)], "a3b1c6" if y % 2 else "66748f") for y in range(93, 102)]
    for a, b in (((-3, 102), (-2, 105)), ((-2, 105), (3, 108)), ((3, 108), (2, 113)), ((2, 113), (-5, 114)), ((-5, 114), (-8, 110))): s.light([a, b], "f6b73c"); s.light([(a[0] + 1, a[1]), (b[0] + 1, b[1])], "ffe08a"); s.light([(a[0] - 1, a[1] + 1), (b[0] - 1, b[1] + 1)], "8a4a1c")
    s.shape(steel, [(1, 45), (12, 43), (13, 55), (3, 58), (-3, 52)], 4, True, .05); s.light([(2, 51), (10, 50)], "f6b73c"); s.light([(1, 48), (11, 46)], "39455f")
    return finish(w, s, "a03c80")


# --- C: the head is the current -------------------------------------------------

def wire():
    w = street((62, 30, "ff5ab0")); s = Figure(); ink = s.material(*INK); steel = s.material(*STEEL); black = s.material("06060e", "10101e", "1e1d34", "35335a", "6a689a"); rose = s.material(*ROSE); rubber = s.material("0c0c16", "1e1e2e", "363648", "5c5c74"); copper = s.material("4a1c14", "8a3c20", "d07a3c", "ffc07a"); void = s.material("020206", "06050f", "0c0a1c"); hot = s.material("c44c8c", "ff7ac0", "ffc0e4", "ffffff"); rng = random.Random(21)
    # Torn mains, for a coat: they pulled themselves out of the wall.
    tails = [[(12, 62), (0, 78), (-14, 92), (-30, 98)], [(12, 68), (2, 88), (-10, 108), (-28, 118)], [(14, 72), (6, 96), (-4, 120), (-20, 136)], [(18, 76), (12, 100), (6, 124), (-6, 144)], [(36, 74), (42, 94), (52, 112), (62, 120)], [(34, 76), (39, 100), (50, 124), (58, 138)]]
    for i, t in enumerate(tails):
        s.limb((rubber, black, rose)[i % 3], [t[0] + (3.6,), t[1] + (3.2,), t[2] + (2.8,), t[3] + (2.2,)], (-.02, .06, -.1)[i % 3])
        for q in range(1, 9): u = q / 9; k = min(2, int(u * 3)); v = u * 3 - k; x, y = t[k][0] + (t[k + 1][0] - t[k][0]) * v, t[k][1] + (t[k + 1][1] - t[k][1]) * v; s.seam([(x - 2, y - 1), (x + 2, y + 1)], -1)
        x, y = t[3]; d = -1 if x < 20 else 1; [s.light([(x + d, y + j), (x + d * (4 + abs(j)), y + j * 2.2)], ("d07a3c", "ffc07a", "8a3c20")[j % 3]) for j in (-1, 0, 1)]; s.bolt([(x + d * 5, y), (x + d * 8, y + 3), (x + d * 9, y - 1), (x + d * 13, y + 2)], 0)
    s.limb(black, [(39, 49, 6.2), (48, 60, 5.6), (56, 68, 5), (62, 62, 4.2)], -.02); s.folds([(43, 54), (48, 58), (53, 55)]); s.light([(42, 46), (51, 57), (58, 63)], "ff9ad6"); s.light([(43, 46), (52, 57), (59, 63)], "7c2a62")
    s.stand(black, black, ("ff9ad6", "7c2a62"), "ff9ad6")
    for pts in ([(14, 90), (8, 104), (11, 114), (5, 126), (8, 138)], [(35, 90), (42, 104), (40, 114), (46, 126), (44, 138)]): s.light([(x + 1, y) for x, y in pts], "7c2a62"); s.light(pts, "ff9ad6")  # Current under the cloth
    for x, y in ((8, 114), (43, 112)): s.shape(steel, [(x - 5, y - 4), (x + 5, y - 5), (x + 6, y + 2), (x + 1, y + 6), (x - 5, y + 3)], 2.4, False, .02); s.light([(x - 2, y), (x + 2, y - 1)], "ff9ad6")
    # Short jacket, open over a chest of wiring.
    s.shape(rubber, [(8, 48), (24, 42), (40, 48), (40, 60), (36, 70), (38, 86), (11, 86), (13, 70), (8, 60)], 8, True, .06)
    for j in range(8): y = 54 + j * 4; s.limb((copper, rose, rubber)[j % 3], [(14, y, 1.5), (24, y + 2.4, 1.7), (36, y - .4, 1.5)], .08, 1)
    s.bolt([(28, 50), (24, 57), (28, 60), (22, 69), (26, 71), (23, 80)], 1)
    s.shape(black, [(4, 50), (12, 43), (21, 41), (23, 52), (19, 64), (20, 74), (11, 77), (11, 68), (7, 60)], 6, True, .06); s.shape(black, [(32, 41), (39, 43), (45, 50), (42, 60), (38, 68), (38, 75), (32, 75), (33, 62), (30, 52)], 5, True, -.02); s.light([(22, 44), (23, 52), (19, 64), (20, 74)], "ff9ad6"); s.light([(31, 44), (30, 52), (33, 62), (32, 74)], "c44c8c"); s.folds([(10, 56), (15, 68)], [(41, 56), (36, 68)])
    s.shape(steel, [(9, 56), (16, 55), (16, 60), (10, 61)], 1.4, False); s.light([(11, 58), (14, 58)], "3a1238"); s.stitch([(12, 74), (19, 73)], "c44c8c", 2)
    s.shape(ink, [(9, 80), (40, 80), (40, 86), (9, 86)], 2, False, .14); s.shape(steel, [(21, 78), (31, 78), (31, 88), (21, 88)], 2, False); s.shape(rose, [(24, 80), (28, 80), (28, 86), (24, 86)], 1.4, False); s.light([(25, 81), (27, 81)], "ffffff"); s.light([(25, 82), (27, 82)], "ffd3e8")  # A breaker, thrown to ON
    [(s.shape(rubber, [(x, 82), (x + 4, 82), (x + 4, 91), (x, 91)], 1.4, False, .1), s.light([(x + 1, 84), (x + 2, 84)], c)) for x, c in ((11, "ff9ad6"), (16, "7c2a62"), (34, "7c2a62"))]
    # The hood and collar are only there to keep it in.
    s.shape(black, [(8, 40), (3, 28), (4, 14), (9, 5), (17, 4), (14, 14), (15, 26), (20, 36), (28, 44), (18, 48)], 5, True, .08); s.folds([(8, 12), (8, 28), (14, 40)], [(12, 8), (10, 20)]); s.light([(17, 5), (14, 14), (15, 26), (20, 36), (28, 44)], "ff9ad6"); s.light([(16, 5), (13, 14), (14, 26), (19, 36), (27, 44)], "7c2a62")
    # The head: a dark place in the air, and what lives in it.
    mane = [[(18, 23), (7, 25), (10, 21), (-6, 23), (-2, 18), (-19, 21)], [(17, 17), (5, 16), (9, 12), (-9, 11), (-4, 6), (-27, 7)], [(20, 11), (8, 6), (12, 3), (-5, -2), (0, -5), (-20, -8)], [(24, 7), (14, -1), (19, -3), (7, -10), (12, -12), (-2, -16)], [(29, 6), (24, -3), (29, -5), (22, -13), (27, -14), (23, -17)], [(33, 7), (34, 0), (38, -2), (37, -9)]]
    for t in mane:
        n = len(t); p = [(x, y, max(.7, 4.2 - 3.6 * i / (n - 1))) for i, (x, y) in enumerate(t)]; s.limb(hot, p, -.42, 1)
    for t in mane: s.light(t, "ffffff"); s.light([(t[-1][0], t[-1][1]), (t[-1][0] - 3, t[-1][1] + 1)], "ff7ac0")
    s.shape(hot, [(16, 14), (21, 5), (30, 3), (37, 8), (39, 17), (35, 27), (27, 32), (19, 28), (15, 21)], 4, True, .0); s.shape(void, [(18.4, 15), (22.6, 7.4), (30, 5.6), (35.4, 9.6), (36.8, 17), (33.4, 25.6), (27, 29.4), (20.6, 26), (17.4, 20.6)], 4, True, -.05)
    s.bolt([(33, 8), (30, 12), (32, 12), (28, 17)], 1, ("ffffff", "ff7ac0")); s.bolt([(26, 19), (23, 23), (25, 23), (22, 27)], 1, ("ffffff", "ff7ac0"))  # The breakline: the same bolt, never touching itself
    for a in ([(35, 11), (40, 12), (39, 15), (45, 17)], [(33, 26), (38, 29), (37, 32), (43, 34)], [(22, 28), (21, 33), (25, 35), (23, 40)], [(30, 30), (32, 35), (29, 37), (31, 42)]): s.bolt(a, 0); s.light([(a[-1][0] + 1, a[-1][1])], "ff7ac0")
    s.shape(black, [(46, 47), (45, 34), (40, 29), (35, 36), (28, 44), (32, 51), (43, 51)], 3, True, .02); s.light([(40, 30), (35, 37), (28, 44)], "ff9ad6"); s.folds([(42, 36), (38, 47)]); s.warm(26, 16, 32, 1, 1)
    # Far hand open, with a street's worth of power over it.
    s.shape(steel, [(55, 62), (61, 57), (66, 62), (60, 68)], 2.4, False, .05); s.limb(ink, [(62, 60, 3.8), (64, 55, 3.6)], .14); s.hand(ink, 64, 53, -84, 18, 60, 1.1, .16)
    for b in ([(58, 38), (62, 33), (59, 30), (64, 24), (61, 20)], [(68, 37), (66, 31), (70, 28), (67, 21)], [(58, 38), (63, 35), (68, 37)]): s.bolt(b, 1)
    for x, y in ((56, 26), (72, 32), (74, 22), (60, 14), (69, 13)): s.light([(x, y), (x, y + 1)], "ffc0e4")
    # Near arm hangs; the glove has burned through at the fingers.
    s.limb(black, [(8, 50, 6.6), (-1, 62, 6), (-6, 74, 5.2), (-8, 84, 4.4)], .08); s.folds([(-5, 61), (1, 64), (5, 60)], [(-10, 72), (-4, 74), (0, 71)]); s.light([(5, 46), (-5, 60), (-10, 74), (-12, 82)], "ff9ad6"); s.light([(6, 46), (-4, 60), (-9, 74), (-11, 82)], "7c2a62"); s.shape(steel, [(-13, 76), (-2, 77), (-3, 87), (-13, 86)], 3, False, .04); s.light([(-11, 80), (-5, 81)], "ff9ad6"); s.light([(-11, 83), (-5, 84)], "39455f")
    s.hand(ink, -9, 90, 98, 14, -58, 1.15, .18); [s.bolt([(x, 102), (x - 2, 106), (x + 1, 108), (x - 1, 112 + d)], 0) for x, d in ((-13, 0), (-9, 3), (-6, 1))]
    return finish(w, s, "a03c80")


LETTERS = {"A": ("0110", "1001", "1111", "1001", "1001"), "B": ("1110", "1001", "1110", "1001", "1110"), "C": ("0111", "1000", "1000", "1000", "0111")}
CONCEPTS = (("A", lamp, "lamp"), ("B", seventh, "seventh"), ("C", wire, "wire"))


def main():
    folder = OUT / "switch-concepts"; folder.mkdir(parents=True, exist_ok=True); sheet = Image.new("RGB", (W * 3 + 8, H), rgb("05070f"))
    for i, (letter, draw, name) in enumerate(CONCEPTS):
        im = draw(); im.resize((W * 8, H * 8), Image.NEAREST).save(folder / f"{letter}-{name}.png", optimize=True); tag = im.copy()
        for y, row in enumerate(LETTERS[letter]):
            for x, on in enumerate(row):
                if on == "1": tag.paste(rgb("ffd3e8"), (4 + x * 2, 4 + y * 2, 6 + x * 2, 6 + y * 2))
        sheet.paste(tag, (i * (W + 4), 0))
    sheet.resize((sheet.width * 5, H * 5), Image.NEAREST).save(folder / "all-three.png", optimize=True)


if __name__ == "__main__": main()
