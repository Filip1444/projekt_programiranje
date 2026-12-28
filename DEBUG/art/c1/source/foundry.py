"""The Foundry: where HEXA melts the city's records. Backdrops, roof and props.

Black iron and brick under a brown sky. The light comes from below, from the
rivers of metal; props still catch a little from the upper right so they match
the runners. Pink-red stays reserved for HEXA's mark.
Rebuild: py DEBUG/art/c1/source/foundry.py
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[3] / "art/global/source"))
from artkit import *
import artkit

SOOT = ["120b0c", "221716", "382824", "564037", "82634f", "bd9570"]
RUST = ["2a100c", "4c1d13", "78321b", "a64d24", "d17638", "f4ad64"]
BRICK = ["230f0e", "431a16", "672a20", "8b3e2b", "b15d3c", "dc905c"]
MOLT = ["7a1c08", "c23c0a", "f06a14", "ff9a2a", "ffcf5c", "fff4b8"]
BLACK = "0d0708"


class Art(artkit.Art):
    def save(self, name): super().save("foundry", name)


def shade(c, d, t): return mix(rgb(c) if isinstance(c, str) else c, rgb(d), t)


# --- Backdrops, drawn at half size -----------------------------------------

def smoke(a, x, y, seed, tone, lit, size=5, count=11, drift=5):
    """A plume that widens as it climbs. Each puff is lit on its underside."""
    rng = random.Random(seed); puffs = []
    for k in range(count): puffs.append((x + k * drift + rng.randrange(-2, 3), y - k * (size * .8) - k * k * .1, size + k * 1.15))
    for cx, cy, r in reversed(puffs):
        fade = max(.12, 1 - (y - cy) / 95)
        for j in range(int(-r), int(r) + 1):
            for i in range(int(-r), int(r) + 1):
                if i * i + j * j > r * r: continue
                under = (j - i * .25) / r + (BAYER[int(cy + j) % 4][int(cx + i) % 4] / 16 - .5) * .35
                if cy + j >= 0: a.dot(cx + i, cy + j, shade(tone, lit, .55 * fade if under > .5 else (.22 * fade if under > .05 else 0)))


def stack(a, x, top, w, wall, edge, bands=(), base=270):
    """Tapered chimney."""
    for y in range(top, base):
        half = w / 2 + (y - top) * .025; l, r = round(x - half), round(x + half)
        a.rect(l, y, r - l, 1, wall); a.rect(l, y, 1, 1, shade(wall, BLACK, .5)); a.rect(r - 1, y, 1, 1, edge)
    a.rect(x - w // 2 - 1, top, w + 3, 3, shade(wall, BLACK, .3)); a.rect(x - w // 2 - 1, top, w + 3, 1, edge)
    for y in bands: a.rect(x - w // 2, top + y, w + 1, 2, shade(wall, BLACK, .4)); a.rect(x - w // 2, top + y + 2, w + 1, 1, shade(wall, edge, .3))


def far():
    a = Art(640, 270, True)
    stops = [(0, "0e090b"), (40, "1a0e0f"), (72, "331512"), (98, "5c2413"), (120, "93400f"), (140, "c9661a"), (156, "e58b30"), (180, "a8481a"), (270, "3a140c")]
    for y in range(270):
        for x in range(640):
            v = max(0, min(269, int((y + (BAYER[y % 4][x % 4] / 16 - .5) * 10) / 7) * 7))
            for (y0, c0), (y1, c1) in zip(stops, stops[1:]):
                if y0 <= v <= y1: a.dot(x, y, mix(rgb(c0), rgb(c1), (v - y0) / (y1 - y0))); break
    # Smog shelves, lit from the fires underneath.
    rng = random.Random(4)
    for _ in range(26):
        x, y, w = rng.randrange(640), rng.randrange(24, 104), rng.randrange(50, 150)
        for k in range(3): a.rect(x + k * 8, y - k, w - k * 20 if w > 60 else w - k * 14, 1, "1a0c0c", 120)
        a.rect(x + 6, y + 1, w - 14, 1, "c25a20", 34 + (y - 24) // 2)
    for layer, (tone, edge, lo, hi, seed) in enumerate((("6e2f16", "b85a22", 96, 122, 8), ("451b11", "8c3c1a", 108, 136, 9))):
        rng = random.Random(seed); x = 0
        for cx, top, w in (((70, 62, 9), (92, 72, 8), (266, 54, 10), (398, 66, 9), (420, 58, 9), (590, 70, 10)) if not layer else ((164, 66, 12), (330, 78, 11), (352, 70, 11), (508, 58, 13))):
            smoke(a, cx + 1, top - 3, cx, "271211" if layer else "3a1712", "d8702a", 4, 9, 4); stack(a, cx, top, w, tone, edge, (8, 13, 34))
        while x < 640:
            w = min(rng.choice((22, 30, 38, 46)), 640 - x); top = rng.randrange(lo, hi)
            a.rect(x, top, w, 270 - top, tone); a.rect(x + w - 1, top, 1, 270 - top, edge); a.rect(x, top, w, 1, shade(tone, edge, .5))
            if rng.random() < .55:  # Saw-tooth sheds
                for k in range(0, w - 10, 11): a.poly([(x + k, top), (x + k + 10, top - 7), (x + k + 10, top)], tone); a.rect(x + k + 9, top - 6, 1, 6, edge)
            for _ in range(4): a.rect(x + rng.randrange(2, max(3, w - 5)), top + rng.randrange(6, 40), 3, 1, "f0943a", 150)
            x += w
    # HEXA took the tallest shaft for itself.
    a.poly([(462, 58), (476, 48), (490, 58), (490, 270), (462, 270)], "50201a"); a.rect(488, 58, 2, 212, "a04a20")
    for y in range(92, 170, 12): a.rect(465, y, 22, 1, "2a100e")
    a.mark(476, 72, 7, "d04a56", "f08a80")
    # The river of metal, seen between the works.
    for y in range(150, 172):
        for x in range(640):
            wave = sin((x * 2 * pi / 640) * 3) * 4 + sin((x * 2 * pi / 640) * 7) * 2
            d = abs(y - 160 - wave * .5)
            if d < 6: a.dot(x, y, MOLT[4 if d < 1.5 else (3 if d < 3.5 else 2)], 215)
    for y in range(176, 270): a.rect(0, y, 640, 1, "1c0c0b", min(230, (y - 176) * 6))
    a.save("far"); return a


def furnace(a, x, top, w, wall, edge):
    """Blast furnace: waisted tower with ring mains and hot slits."""
    h = 190 - top
    prof = lambda t: w * (.30 + .16 * min(1, t * 2.2)) if t < .5 else w * (.46 - .10 * (t - .5) * 2)
    for y in range(top, 270):
        half = prof(min(1, (y - top) / h)); l, r = round(x - half), round(x + half); a.rect(l, y, r - l, 1, wall)
        a.rect(l, y, 2, 1, shade(wall, BLACK, .45)); a.rect(r - round(half * .5), y, round(half * .3), 1, shade(wall, edge, .14)); a.rect(r - 1, y, 1, 1, edge)
    for y in range(top + 10, 186, 15):
        half = prof((y - top) / h); a.rect(x - half - 1, y, half * 2 + 2, 2, shade(wall, BLACK, .45)); a.rect(x - half - 1, y + 2, half * 2 + 2, 1, shade(wall, edge, .5))
    for k in range(-2, 3): a.rect(x + k * 7 - 1, top + 45, 3, 7, "f08a2c"); a.rect(x + k * 7 - 1, top + 45, 3, 3, "c24e14")
    a.rect(x - w * .36, top - 5, w * .72, 5, shade(wall, BLACK, .3)); a.rect(x - w * .36, top - 5, w * .72, 1, edge)
    a.line(x + w * .3, top - 3, x + w * .62, top + 34, wall); a.line(x + w * .3 + 1, top - 3, x + w * .62 + 1, top + 34, wall); a.line(x + w * .3 + 2, top - 3, x + w * .62 + 2, top + 34, edge)


def bricks(a, x, y, w, h, wall, seed):
    rng = random.Random(seed); dark = shade(wall, BLACK, .28); lit = shade(wall, "d86a2c", .13)
    for j in range(int(y), int(y + h), 4):
        for i in range(int(x), int(x + w) - 6, 8):
            k = rng.random()
            if k < .22: a.rect(i + (4 if (j // 4) % 2 else 0), j, min(6, x + w - i - 2), 2, dark if k < .12 else lit)


def mid():
    a = Art(640, 270, True); rng = random.Random(17); walls = ("2c1512", "341914", "26110f")
    for x, top, s in ((38, 66, 1), (208, 58, 2), (222, 74, 3), (372, 62, 4), (556, 70, 5)): smoke(a, x + 1, top - 3, s, "1e1010", "c05a20", 5, 10, 5)
    for x, top, w in ((38, 66, 13), (208, 58, 14), (226, 74, 11), (372, 62, 15), (556, 70, 13)): stack(a, x, top, w, "35180f", "a04a1e", (6, 11, 30, 52))
    for x, w, top in ((0, 74, 128), (110, 50, 136), (170, 88, 122), (300, 40, 134), (346, 78, 126), (470, 52, 138), (530, 84, 124)):
        wall = walls[(x // 10) % 3]; edge = shade(wall, "e87a30", .42)
        a.rect(x, top, w, 270 - top, wall); bricks(a, x + 2, top + 5, w - 4, 60, wall, x)
        a.rect(x, top, 2, 270 - top, shade(wall, BLACK, .5)); a.rect(x + w - 1, top, 1, 270 - top, edge); a.rect(x - 1, top, w + 2, 3, shade(wall, BLACK, .3)); a.rect(x - 1, top, w + 2, 1, edge)
        for wx in range(x + 8, x + w - 10, 13):  # Arched windows, full of firelight
            lit = rng.random() < .62; c = "e0782a" if lit else shade(wall, BLACK, .4)
            a.rect(wx, top + 14, 7, 13, c); a.rect(wx + 1, top + 13, 5, 1, c); a.rect(wx + 3, top + 13, 1, 14, shade(wall, BLACK, .2)); a.rect(wx, top + 20, 7, 1, shade(wall, BLACK, .2))
            if lit: a.rect(wx, top + 24, 3, 3, "ffbe58"); a.rect(wx + 4, top + 24, 3, 3, "ffbe58")
    furnace(a, 92, 84, 52, "2f1712", "b4541f"); furnace(a, 284, 92, 44, "2a1410", "a84c1c"); furnace(a, 446, 80, 56, "2f1712", "b4541f")
    # Metal falling from spouts into the river.
    for x, y in ((144, 118), (326, 112), (506, 116), (628, 114)):
        a.rect(x - 10, y - 5, 14, 5, "1c0e0d"); a.rect(x - 10, y - 5, 14, 1, "8a3e1a"); a.rect(x - 9, y - 6, 12, 1, "ff9a2a")
        for j in range(y - 4, 176): w = 3 + (j - y) // 26; a.rect(x + 4 - w // 2, j, w, 1, "f07a1c"); a.dot(x + 4, j, "ffd870")
        a.glow(x + 4, 150, 34, "ff7a1c", .26); a.glow(x + 4, y, 14, "ff9a2a", .22)
    for y in range(170, 270): a.rect(0, y, 640, 1, "170b0b", min(220, (y - 170) * 7))
    a.save("mid"); return a


def belt(a, x0, x1, y, seed):
    """Conveyor bridge carrying drives to the fire."""
    rng = random.Random(seed)
    a.rect(x0, y, x1 - x0, 7, "1c100f"); a.rect(x0, y, x1 - x0, 1, "8a4422"); a.rect(x0, y + 6, x1 - x0, 1, "b8571f")
    for x in range(x0 + 3, x1 - 2, 7): a.rect(x, y + 2, 3, 3, "3a2019"); a.dot(x + 2, y + 2, "7a3c20")
    for x in range(x0, x1 - 8, 18): a.line(x, y + 7, x + 9, y + 15, "1c100f"); a.line(x + 9, y + 15, x + 18, y + 7, "1c100f")
    a.rect(x0, y + 15, x1 - x0, 1, "1c100f"); a.rect(x0, y + 16, x1 - x0, 1, "6e3218")
    x = x0 + 6
    while x < x1 - 12:
        w, h = rng.choice(((8, 5), (6, 6), (9, 7), (7, 4))); c = rng.choice(("5a3628", "6e4630", "4a2a22", "77503a"))
        a.rect(x, y - h, w, h, c); a.rect(x, y - h, w, 1, shade(c, "f0a060", .4)); a.rect(x + w - 1, y - h, 1, h, shade(c, "f0a060", .3)); a.rect(x, y - h, 1, h, shade(c, BLACK, .4)); a.rect(x + 2, y - h + 2, w - 4, 1, shade(c, BLACK, .45)); x += w + rng.choice((5, 9, 16))


def near():
    a = Art(640, 270, True)
    blocks = [(0, 86, 146), (86, 70, 166), (156, 98, 138), (254, 82, 168), (336, 92, 142), (428, 76, 164), (504, 88, 140), (592, 48, 168)]
    for x, top, w in ((30, 104, 17), (196, 96, 19), (218, 112, 14), (384, 100, 18), (548, 98, 17)): stack(a, x, top, w, "1b0e0e", "7a381b", (5, 11, 26)); bricks(a, x - w // 2 + 2, top + 16, w - 3, 34, "1b0e0e", x)
    for i, (x, w, top) in enumerate(blocks):
        wall = ("180c0d", "1b0e0e", "150a0b")[i % 3]; edge = shade(wall, "f0803a", .38)
        a.rect(x, top, w, 270 - top, wall); a.rect(x, top, 2, 270 - top, "0e0708"); a.rect(x - 2, top, w + 4, 4, "211211"); a.rect(x - 2, top, w + 4, 1, edge); a.rect(x + w - 1, top + 4, 1, 20, shade(wall, "f0803a", .18))
        bricks(a, x + 3, top + 8, w - 6, 24, wall, i)
        for wx in range(x + 12, x + w - 18, 26):  # Dead furnace arches, barely there.
            a.rect(wx, 200, 14, 40, "110809"); a.rect(wx + 2, 198, 10, 2, "110809"); a.rect(wx, 240, 14, 1, "24120f"); a.rect(wx + 13, 202, 1, 38, "1f100e")
        a.rect(x + 4, 188, w - 8, 3, "120809"); a.rect(x + 4, 191, w - 8, 1, "22120f")
        if top < 150:
            for wx in (x + 48, x + 60): a.rect(wx, top + 9, 7, 9, "5a2412"); a.rect(wx, top + 14, 7, 4, "b85a20"); a.rect(wx + 3, top + 9, 1, 9, "2a1210")
    belt(a, 86, 158, 134, 1); belt(a, 252, 338, 132, 2); belt(a, 426, 506, 134, 3); belt(a, 590, 642, 134, 4)
    # Overhead crane rails and chains.
    for x0, x1, y, drop in ((40, 190, 110, 9), (205, 378, 106, 12), (392, 542, 108, 10), (556, 666, 106, 8)): a.sag(x0, y, x1, y, drop, "241312")
    for x, y in ((122, 119), (290, 117), (470, 118)):
        a.rect(x, y, 1, 7, "3a1e18"); a.poly([(x - 5, y + 7), (x + 6, y + 7), (x + 4, y + 13), (x - 3, y + 13)], "2a1512"); a.rect(x - 4, y + 7, 9, 1, "f08a2c")
    a.save("near"); return a


def molten(a, y0, y1, dim=0.):
    """River surface filling rows y0 to y1, tiling at 96."""
    for y in range(y0, y1):
        t = (y - y0) / (y1 - y0)
        for x in range(a.w):
            v = sin(x * 2 * pi / 96 * 2 + y * .5) + sin(x * 2 * pi / 96 * 5 - y * .33) * .7 + (BAYER[y % 4][x % 4] / 16 - .5) * .7
            a.dot(x, y, shade(MOLT[max(0, min(5, int(2.2 + t * 1.4 + v * .75)))], BLACK, dim))


def melt():
    """What shows through a hole in the gantry."""
    a = Art(96, 180, True)
    for y in range(180):
        for x in range(96):
            t = max(0, min(1, y / 150 + (BAYER[y % 4][x % 4] / 16 - .5) * .10)); t = int(t * 9) / 9
            a.dot(x, y, mix(rgb("1a0b0a"), rgb("a83c10"), t ** 1.7))
    for x in (12, 60): a.rect(x, 0, 7, 158, "160a0a"); a.rect(x + 6, 40, 1, 118, "7a2e10")
    a.line(18, 70, 60, 128, "160a0a"); a.line(18, 71, 60, 129, "160a0a"); a.line(18, 72, 60, 130, "6a280e")
    molten(a, 152, 180); a.rect(0, 151, 96, 1, "e8701c"); a.save("melt"); return a


def roof():
    a = Art(96, 200, True)
    for y in range(200):
        for x in range(96):
            t = max(0, min(1, (y - 26) / 174 + (BAYER[y % 4][x % 4] / 16 - .5) * .08)); a.dot(x, y, mix(rgb("1c0c0a"), rgb("8a320f"), int(t * 10) / 10 * .8))
    molten(a, 184, 200, .32); a.rect(0, 183, 96, 1, "a44a16")
    # Deck: bright lip, then an open grating with firelight behind it.
    a.rect(0, 0, 96, 2, "ffc070"); a.rect(0, 2, 96, 2, "b85f2c"); a.rect(0, 4, 96, 2, SOOT[1]); a.rect(0, 6, 96, 13, "93380f"); a.rect(0, 12, 96, 7, "c45a18")
    for x in range(0, 96, 6): a.rect(x, 6, 3, 13, SOOT[1]); a.rect(x + 2, 6, 1, 13, SOOT[3])
    a.rect(0, 11, 96, 2, SOOT[1]); a.rect(0, 19, 96, 5, SOOT[2]); a.rect(0, 19, 96, 1, SOOT[4]); a.rect(0, 23, 96, 1, "7a3416"); a.rect(0, 24, 96, 1, BLACK)
    for x in range(4, 96, 12): a.dot(x, 21, SOOT[5]); a.dot(x, 22, SOOT[0])
    # Trusses: dark iron, with their undersides lit by the river.
    for x0, y0, x1, y1 in ((4, 26, 48, 82), (92, 26, 48, 82), (48, 90, 4, 150), (48, 90, 92, 150)):
        for d in range(-2, 4): a.line(x0 + d, y0, x1 + d, y1, "1b0f0e" if d < 3 else "6e3116")
    for y in (82, 150):
        a.rect(0, y, 96, 8, "1f1211"); a.rect(0, y, 96, 1, "45281f"); a.rect(0, y + 7, 96, 1, "b04e1a" if y > 100 else "843a17")
        for x in range(6, 96, 14): a.dot(x, y + 3, "5a382b")
    a.rect(-5, 24, 10, 176, "170c0c"); a.rect(4, 24, 1, 176, "7a3617"); a.rect(-5, 24, 1, 176, "3a1e18")
    a.poly([(38, 76), (59, 76), (64, 90), (59, 98), (38, 98), (33, 90)], "2a1815"); a.rect(38, 76, 21, 1, "5c382a"); a.rect(37, 97, 23, 1, "b04e1a")
    for x, y in ((41, 80), (55, 80), (41, 93), (55, 93)): a.rect(x, y, 2, 2, "6e4433")
    a.rect(0, 114, 96, 7, "2a1310"); a.rect(0, 114, 96, 1, "50281c"); a.rect(0, 120, 96, 1, "984316")  # Service pipe
    for x in (22, 70): a.rect(x, 112, 5, 11, "382019"); a.rect(x + 4, 112, 1, 11, "7a3e22")
    a.save("roof"); return a


# --- Things to jump, 48x53 --------------------------------------------------

def rivets(a, points, ramp=SOOT):
    for x, y in points: a.dot(x, y, ramp[5]); a.dot(x - 1, y + 1, ramp[0])


def ingot(a, x, y, w, h, ramp):
    a.poly([(x + 2, y), (x + w - 2, y), (x + w, y + h), (x, y + h)], ramp[2]); a.rect(x + 2, y, w - 4, 3, ramp[4]); a.rect(x + 2, y, w - 4, 1, ramp[5])
    a.line(x + w - 2, y + 1, x + w - 1, y + h - 1, ramp[4]); a.line(x + 1, y + 1, x, y + h - 1, ramp[1]); a.rect(x + 1, y + h - 1, w - 2, 1, ramp[1]); a.rect(x + 5, y + 6, w - 10, 3, ramp[1]); a.rect(x + 5, y + 9, w - 10, 1, ramp[3])


def ingots():
    """A stack still cooling: hottest on top."""
    a = Art(48, 53); a.box(1, 48, 46, 4, SOOT, 2)
    for x in (4, 20, 36): a.rect(x, 50, 8, 3, SOOT[0])
    for x in (1, 24): ingot(a, x, 33, 22, 14, RUST)
    ingot(a, 1, 18, 22, 14, [RUST[1], RUST[2], CLAY[3], MOLT[2], MOLT[3], MOLT[4]]); ingot(a, 24, 18, 22, 14, RUST); ingot(a, 12, 3, 23, 14, MOLT)
    a.glow(23, 12, 24, "ff9a2a", .22); a.outline(); a.save("ingots"); return a


def heat(k):
    """The colours of a casting: 0 straight from the ladle, 4 set. Nothing hot is left in the last."""
    return ([MOLT[1], MOLT[2], MOLT[3], MOLT[4], MOLT[5], "ffffff"], [MOLT[0], MOLT[1], MOLT[2], MOLT[3], MOLT[4], MOLT[5]], [RUST[0], MOLT[0], MOLT[1], MOLT[2], MOLT[3], MOLT[4]],
            [SOOT[0], RUST[1], RUST[2], MOLT[1], MOLT[2], MOLT[3]], [SOOT[0], SOOT[1], SOOT[2], SOOT[3], SOOT[4], SOOT[5]])[k]


def slab_at(a, x, k):
    """A casting the size of a crate, with The H.E.X.A's stamp in it."""
    c = heat(k); a.poly([(x + 3, 6), (x + 45, 6), (x + 47, 12), (x + 47, 50), (x + 44, 53), (x + 4, 53), (x + 1, 50), (x + 1, 12)], c[2])
    a.rect(x + 2, 8, 44, 5, c[4]); a.rect(x + 4, 6, 40, 2, c[5]); a.rect(x + 1, 13, 46, 1, c[1]); a.rect(x + 1, 14, 3, 34, c[1]); a.rect(x + 44, 14, 3, 34, c[3]); a.rect(x + 3, 47, 42, 5, c[1]); a.rect(x + 4, 51, 40, 2, c[0])
    a.hexagon(x + 24, 31, 13, c[0], c[1]); a.hexagon(x + 24, 31, 11, c[3], c[2]); a.hexagon(x + 24, 31, 5, c[4], c[4])
    for q, h in ((8, 9), (15, 5), (33, 12), (40, 6)):  # Runs down the front where it spilled over
        a.rect(x + q, 12, 3, h, c[4]); a.rect(x + q + 1, 12, 1, h - 2, c[5])
    if k == 4: rivets(a, [(x + 7, 18), (x + 38, 18), (x + 7, 42), (x + 38, 42)])


def sheet_at(a, x, k):
    """A plate on two chains, cast hanging: thin, wide, and level with a runner's head."""
    c = heat(k)
    for q in (18, 72): chain(a, x + q, 0, 84)
    a.box(x + 6, 74, 82, 13, SOOT, 3); a.rect(x + 7, 75, 80, 1, SOOT[5]); rivets(a, [(x + q, 79) for q in (12, 32, 60, 80)])
    a.poly([(x + 3, 86), (x + 91, 86), (x + 91, 158), (x + 84, 165), (x + 10, 165), (x + 3, 158)], c[2])
    a.rect(x + 4, 86, 86, 4, c[1]); a.rect(x + 3, 90, 3, 66, c[1]); a.rect(x + 88, 90, 3, 66, c[4]); a.rect(x + 10, 160, 74, 5, c[1]); a.rect(x + 12, 163, 70, 2, c[0])
    a.hexagon(x + 47, 125, 25, c[0], c[1]); a.hexagon(x + 47, 125, 22, c[3], c[2]); a.hexagon(x + 47, 125, 10, c[4], c[4])
    for q, h in ((11, 30), (20, 14), (71, 22), (81, 44)): a.rect(x + q, 90, 4, h, c[4]); a.rect(x + q + 1, 90, 2, h - 3, c[5])
    if k < 3:
        for q, h in ((24, 5), (52, 7), (68, 4)): a.rect(x + q, 159, 3, h, c[5])


def castings():
    """What CRUCIBLE pours: cold on its own for the course, and five cells from white hot to set."""
    for name, draw, w, h in (("slab", slab_at, 48, 53), ("sheet", sheet_at, 94, 166)):
        a = Art(w, h); draw(a, 0, 4); a.outline(); a.save(name)
        strip = Image.new("RGBA", (w * 5, h))
        for k in range(5): b = Art(w, h); draw(b, 0, k); b.outline(); strip.paste(b.im, (k * w, 0))
        a.im = strip; a.save(name + "_hot")


def valve():
    a = Art(48, 53); a.box(3, 47, 42, 5, SOOT, 2); rivets(a, ((7, 49), (16, 49), (32, 49), (41, 49)))
    for x in range(12, 36):  # Vertical pipe, shaded round
        t = (x - 12) / 24; a.rect(x, 22, 1, 25, RUST[1 if t < .15 else 2 if t < .45 else 3 if t < .62 else 5 if t < .72 else 4 if t < .85 else 2])
    a.box(8, 41, 32, 6, RUST, 2); a.box(8, 24, 32, 6, RUST, 3); rivets(a, ((12, 43), (20, 43), (28, 43), (36, 43), (12, 26), (36, 26)), RUST)
    a.rect(1, 31, 12, 9, RUST[2]); a.rect(1, 31, 12, 2, RUST[4]); a.rect(1, 38, 12, 2, RUST[1]); a.box(1, 29, 4, 13, RUST, 2)
    for k in range(720):  # Hand wheel
        t = k * pi / 360
        for r, c in ((14.5, 1), (13.5, 3), (12.5, 4 if cos(t) - sin(t) > 0 else 2), (11.5, 1)): a.dot(24 + r * 1.35 * cos(t), 15 + r * .92 * sin(t), GOLD[c])
    for k in range(3):
        t = radians(k * 60 + 20); dx, dy = 15 * cos(t), 10.5 * sin(t)
        for d in (0, 1): a.line(24 - dx, 15 - dy + d, 24 + dx, 15 + dy + d, GOLD[4 - d * 2])
    a.disc(24, 15, 4.5, SOOT, 1, 5); a.disc(24, 15, 2, GOLD, 3, 5); a.rect(33, 33, 3, 3, MOLT[4]); a.outline(); a.save("valve"); return a


def crate():
    """Iron-bound box of drives, waiting for the fire."""
    a = Art(48, 53); a.box(1, 15, 46, 37, SOOT, 2)
    for k, x in enumerate(range(5, 42, 8)):  # Drives stacked in the open top
        h = (13, 10, 14, 11, 12)[k]; ramp = (CREAM, SOOT, RUST, CREAM, SOOT)[k]; a.box(x, 16 - h, 7, h + 1, ramp, 2); a.rect(x + 2, 18 - h, 3, 3, INK); a.dot(x + 3, 19 - h, MOLT[4]); a.rect(x + 1, 23 - h, 5, 1, ramp[1])
    a.rect(4, 21, 40, 26, SOOT[1])
    for x in range(6, 43, 6): a.rect(x, 21, 4, 26, RUST[2]); a.rect(x + 3, 21, 1, 26, RUST[4]); a.rect(x, 21, 1, 26, RUST[1])
    for d in range(4): a.line(4, 43 + d, 40, 21 + d, SOOT[(4, 3, 2, 1)[d]])
    for x, y in ((1, 15), (39, 15), (1, 44), (39, 44)): a.box(x, y, 8, 8, SOOT, 3); rivets(a, ((x + 4, y + 3),))
    a.rect(1, 15, 46, 2, SOOT[4]); a.rect(1, 15, 46, 1, SOOT[5]); a.outline(); a.save("crate"); return a


def slag():
    """A lump thrown out of the furnace: black crust, white-hot seams."""
    a = Art(48, 53); rng = random.Random(6)
    for y in range(3, 53):
        for x in range(48):
            dx, dy = x + .5 - 24, y + .5 - 31; ang = atan2(dy, dx); edge = 22 + 1.8 * sin(ang * 5 + 1) + 1.4 * sin(ang * 9)
            d = hypot(dx, dy * (.86 if dy < 0 else 1.02))
            if y > 40: d = 99 if abs(dx) > 21.5 + (y - 40) * .1 else (edge - 1 if abs(dx) > 20 or y > 51 else 15)
            if d <= edge:
                lit = (dx * .45 - dy * .6) / 22 + (BAYER[y % 4][x % 4] / 16 - .5) * .2; c = SOOT[1 if lit < -.25 else 2 if lit < .3 else 3]
                if d > edge - 1.6 and dy > -6: c = MOLT[2]
                a.dot(x, y, c)
    seams = [[(4, 34), (12, 29), (19, 33), (26, 26), (24, 17), (30, 9)], [(26, 26), (35, 29), (44, 24)], [(19, 33), (18, 42), (24, 50)], [(35, 29), (36, 39), (43, 45)], [(12, 29), (10, 19), (17, 12)]]
    for w, c in (((-2, 3), MOLT[1]), ((-1, 2), MOLT[3]), ((0, 1), MOLT[5])):
        for s in seams:
            for p, q in zip(s, s[1:]):
                for d in range(*w): a.line(p[0], p[1] + d, q[0], q[1] + d, c); a.line(p[0] + d, p[1], q[0] + d, q[1], c)
    for x, y, r in ((26, 26, 4), (19, 33, 3), (35, 29, 3)): a.disc(x, y, r, [MOLT[4]] * 6); a.disc(x, y, r - 1.5, [MOLT[5]] * 6)
    for x, y in ((14, 3), (22, 0), (34, 2), (41, 7), (5, 12)): a.rect(x, y, 2, 2, MOLT[4]); a.dot(x, y + 2, MOLT[2])
    a.outline(); a.save("slag"); return a


# --- Things to slide under, 94x166 ------------------------------------------

def rail(a):
    a.rect(0, 1, 94, 8, SOOT[2]); a.rect(0, 1, 94, 1, SOOT[4]); a.rect(0, 2, 94, 1, SOOT[3]); a.rect(0, 5, 94, 1, SOOT[0]); a.rect(0, 8, 94, 1, RUST[3]); a.rect(0, 9, 94, 1, INK)


def chain(a, x, y0, y1):
    for k, y in enumerate(range(y0, y1, 5)):
        if k % 2: a.rect(x - 1, y - 1, 4, 7, INK); a.rect(x, y, 2, 5, SOOT[4])
        else: a.rect(x - 2, y - 1, 6, 7, INK); a.rect(x - 1, y, 4, 5, SOOT[3]); a.rect(x + 2, y, 1, 5, SOOT[5]); a.rect(x, y + 1, 2, 3, INK)


def crusher():
    a = Art(94, 166); rail(a)
    for x in (14, 66):  # Pistons
        a.box(x, 6, 14, 40, SOOT, 2); a.rect(x + 9, 8, 2, 36, SOOT[4]); a.box(x - 2, 40, 18, 7, SOOT, 3); a.rect(x + 3, 47, 8, 32, CREAM[2]); a.rect(x + 7, 47, 2, 32, CREAM[5]); a.rect(x + 3, 47, 2, 32, CREAM[0]); a.box(x - 2, 73, 18, 6, SOOT, 2)
    a.box(38, 6, 18, 28, RUST, 2); a.rect(41, 12, 12, 2, RUST[0]); a.rect(41, 18, 12, 2, RUST[0]); a.sag(47, 34, 47, 78, 0, SOOT[1]); a.rect(46, 34, 3, 44, SOOT[1]); a.rect(48, 34, 1, 44, SOOT[4])
    a.box(1, 78, 92, 74, SOOT, 2); a.rect(2, 79, 90, 3, SOOT[4]); a.rect(2, 79, 90, 1, SOOT[5]); a.rect(90, 80, 2, 70, SOOT[4]); a.rect(2, 82, 90, 1, SOOT[1])
    for x in (6, 72): a.box(x, 87, 16, 46, SOOT, 3); a.rect(x + 4, 91, 8, 38, SOOT[1]); a.rect(x + 11, 91, 1, 38, SOOT[4]); rivets(a, ((x + 2, 89), (x + 13, 89), (x + 2, 130), (x + 13, 130)))
    a.poly([(28, 87), (66, 87), (69, 92), (69, 128), (66, 133), (28, 133), (25, 128), (25, 92)], RUST[2]); a.rect(28, 87, 38, 1, RUST[5]); a.rect(68, 92, 1, 36, RUST[4]); a.rect(28, 90, 38, 40, RUST[1])
    a.hexagon(47, 110, 17, INK, INK); a.hexagon(47, 110, 16, ALARM[3], ALARM[0]); a.hexagon(47, 110, 15, ALARM[2]); a.hexagon(47, 110, 5, ALARM[4], ALARM[4]); a.glow(47, 110, 24, ALARM[3], .2)
    a.rect(2, 138, 90, 10, INK)
    for x in range(-8, 96, 14): a.poly([(min(92, max(2, x + d)), y) for d, y in ((0, 148), (8, 138), (15, 138), (7, 148))], GOLD[3])
    a.rect(2, 138, 90, 1, GOLD[5]); a.rect(1, 148, 92, 4, SOOT[3])
    for x in range(2, 90, 15):  # Teeth, hot at the tips
        a.poly([(x, 152), (x + 14, 152), (x + 10, 165), (x + 4, 165)], SOOT[3]); a.line(x + 13, 152, x + 10, 164, SOOT[5]); a.rect(x + 4, 160, 7, 5, MOLT[1]); a.rect(x + 5, 163, 5, 2, MOLT[3])
    a.outline(); a.save("crusher"); return a


def tube(a, x0, x1, y, h, ramp):
    for j in range(h):
        t = j / h; a.rect(x0, y + j, x1 - x0, 1, ramp[4 if t < .1 else 5 if t < .2 else 4 if t < .3 else 3 if t < .5 else 2 if t < .75 else 1 if t < .93 else 2])


def pipe():
    """Gas mains slung low across the gantry."""
    a = Art(94, 166); rail(a)
    for x in (12, 72): a.box(x, 8, 9, 74, SOOT, 2); a.rect(x + 6, 10, 1, 70, SOOT[4])
    for y in (22, 46): a.line(21, y, 72, y + 18, SOOT[3]); a.line(21, y + 1, 72, y + 19, SOOT[1])
    tube(a, 1, 93, 80, 34, RUST); tube(a, 1, 93, 122, 40, SOOT)
    for x in (4, 82):
        a.box(x, 78, 8, 38, RUST, 3); a.box(x - 1, 119, 10, 46, SOOT, 3); rivets(a, [(x + 4, y) for y in (83, 91, 99, 108)], RUST); rivets(a, [(x + 4, y) for y in (125, 135, 145, 156)])
    a.box(38, 77, 5, 88, SOOT, 1); a.box(52, 77, 5, 88, SOOT, 1)
    a.disc(47.5, 120, 14, [INK] * 6); a.disc(47.5, 120, 13, SOOT, 1, 5); a.disc(47.5, 120, 9.5, CREAM, 3, 5)  # Gauge, in the red
    for k in range(7): t = radians(200 - k * 37); a.rect(47 + 7 * cos(t), 119.5 - 7 * sin(t), 2, 2, ALARM[3] if k > 4 else SOOT[1])
    a.line(47, 120, 53, 123, INK); a.line(47, 121, 53, 124, ALARM[2]); a.rect(46, 119, 3, 3, INK)
    for x, w in ((18, 14), (64, 12)): a.rect(x, 94, w, 1, MOLT[4]); a.rect(x - 1, 95, w + 2, 2, MOLT[2]); a.rect(x + 2, 97, w - 5, 1, MOLT[1])
    for x, y, h in ((22, 108, 8), (68, 100, 11), (28, 156, 6)): a.rect(x, y, 2, h, RUST[1])
    for x in range(14, 34, 8): a.poly([(x, 146), (x + 4, 139), (x + 8, 139), (x + 4, 146)], GOLD[3])
    a.outline(); a.save("pipe"); return a


def hoist():
    """Ladle of metal on a travelling hoist."""
    a = Art(94, 166); rail(a); a.box(30, 5, 35, 17, RUST, 2); a.rect(34, 10, 27, 2, RUST[0]); a.rect(34, 14, 27, 2, RUST[0]); a.disc(36, 6, 4, SOOT, 1, 5); a.disc(58, 6, 4, SOOT, 1, 5)
    for x in (41, 52): chain(a, x, 22, 54)
    a.box(36, 52, 23, 11, SOOT, 3); a.rect(39, 56, 17, 2, GOLD[3])
    for d in range(4): a.line(38 + d, 62, 6 + d, 84, SOOT[(1, 2, 3, 4)[d]]); a.line(56 - d, 62, 88 - d, 84, SOOT[(4, 3, 2, 1)[d]])
    a.rect(4, 82, 5, 34, SOOT[2]); a.rect(8, 82, 1, 34, SOOT[4]); a.rect(85, 82, 5, 34, SOOT[2]); a.rect(89, 82, 1, 34, SOOT[4])
    for y in range(88, 165):  # Bucket, shaded round
        t = (y - 88) / 77; half = 41 - t * 6 - max(0, t - .86) * 45
        for x in range(round(47 - half), round(47 + half)):
            u = (x - 47) / half + (BAYER[y % 4][x % 4] / 16 - .5) * .12; a.dot(x, y, SOOT[1 if u < -.7 else 2 if u < .05 else 3 if u < .45 else 4 if u < .8 else 3])
    a.rect(4, 84, 87, 7, SOOT[3]); a.rect(4, 84, 87, 1, SOOT[5]); a.rect(4, 90, 87, 1, SOOT[0]); a.rect(9, 79, 77, 5, MOLT[2]); a.rect(9, 79, 77, 2, MOLT[4]); a.rect(20, 79, 40, 1, MOLT[5])
    for y in (106, 142): a.rect(8, y, 79, 6, RUST[2]); a.rect(8, y, 79, 1, RUST[4]); a.rect(8, y + 5, 79, 1, RUST[0]); rivets(a, [(x, y + 2) for x in range(14, 84, 11)], RUST)
    for x, h, w in ((22, 40, 5), (30, 18, 3), (62, 28, 4)): a.rect(x, 84, w, h, MOLT[2]); a.rect(x + 1, 84, w - 2, h - 2, MOLT[4]); a.rect(x + 1, 84 + h, w - 2, 1, MOLT[1])
    for x in (4, 82): a.disc(x + 4, 115, 6, SOOT, 1, 5); a.disc(x + 4, 115, 2.4, GOLD, 2, 5)
    a.rect(24, 161, 46, 4, MOLT[1]); a.rect(28, 163, 38, 1, MOLT[3]); a.glow(47, 84, 40, "ff8a20", .22)
    a.outline(); a.save("hoist"); return a


# --- Bellows, chimney, hatch, drive and mechanics ---------------------------

def bellows():
    a = Art(150, 64); a.box(4, 56, 142, 8, SOOT, 2); rivets(a, [(x, 59) for x in range(10, 144, 16)])
    for k, y in enumerate(range(20, 56, 9)):  # Leather folds, tucked and bulging
        for j in range(9):
            pull = abs(j - 4); l, r = 13 + pull, 137 - pull; a.rect(l, y + j, r - l, 1, CLAY[(4, 3, 3, 2, 2, 1, 1, 1, 0)[j]]); a.rect(r - 7, y + j, 5, 1, CLAY[min(5, (5, 4, 4, 3, 3, 2, 2, 1, 1)[j])])
        for x in range(26, 134, 18): a.dot(x, y + 3, GOLD[3])
    for x in (4, 135): a.box(x, 21, 11, 36, SOOT, 2); a.rect(x + 7, 23, 2, 32, SOOT[4])
    a.box(1, 12, 148, 9, RUST, 3); a.rect(1, 12, 148, 2, GOLD[5]); a.rect(1, 14, 148, 1, GOLD[3]); a.rect(1, 20, 148, 1, INK)
    for x in range(10, 146, 20): a.box(x, 14, 6, 7, SOOT, 3); a.dot(x + 3, 17, SOOT[5])
    for x in (58, 75, 92):  # Up
        for d in range(3): a.line(x - 6, 43 + d, x, 37 + d, GOLD[5 - d]); a.line(x, 37 + d, x + 6, 43 + d, GOLD[5 - d])
    a.outline(); a.save("bellows"); return a


def chimney():
    a = Art(70, 230); rng = random.Random(12)
    half = lambda y: 24 + (y - 20) * .042
    for y in range(18, 214):
        h = half(y); row = (y - 18) // 6; l, r = round(35 - h), round(35 + h)
        for x in range(l, r):
            u = (x - 35) / h; t = 1 if u < -.65 else 2 if u < .1 else 3 if u < .55 else 4 if u < .85 else 3
            mortar = (y - 18) % 6 == 5 or (x + (6 if row % 2 else 0)) % 12 == 0
            a.dot(x, y, BRICK[max(0, t - 1)] if mortar else BRICK[t])
        if (y - 18) % 6 == 0:
            for x in range(l + 2, r - 8, 12):
                k = rng.random(); bx = x - (x + (6 if row % 2 else 0)) % 12 + 1
                if k < .2 and l < bx and bx + 10 < r: a.rect(bx, y, 11, 5, BRICK[1] if k < .1 else RUST[3])
    for y in (46, 110, 172):  # Iron straps
        h = half(y); a.rect(35 - h - 1, y, h * 2 + 2, 7, SOOT[2]); a.rect(35 - h - 1, y, h * 2 + 2, 1, SOOT[5]); a.rect(35 - h - 1, y + 6, h * 2 + 2, 1, SOOT[0]); rivets(a, [(x, y + 3) for x in range(14, 60, 9)])
    a.box(5, 10, 60, 11, SOOT, 2); a.box(8, 4, 54, 7, BRICK, 3); a.rect(12, 0, 46, 5, MOLT[1]); a.rect(15, 1, 40, 3, MOLT[3]); a.rect(20, 1, 28, 2, MOLT[5])
    a.rect(26, 126, 19, 32, SOOT[1]); a.rect(28, 124, 15, 2, SOOT[1])
    for y in range(127, 157, 5): a.rect(28, y, 15, 3, MOLT[2 if y < 140 else 3]); a.rect(30, y + 1, 11, 1, MOLT[4 if y < 140 else 5])
    for y in range(58, 108, 7): a.rect(48, y, 9, 2, SOOT[4]); a.rect(48, y + 2, 9, 1, SOOT[0])
    a.box(1, 212, 68, 18, SOOT, 2); a.rect(2, 217, 66, 9, INK)
    for x in range(-6, 70, 14): a.poly([(min(68, max(2, x + d)), y) for d, y in ((0, 226), (7, 217), (14, 217), (7, 226))], GOLD[3])
    a.glow(35, 142, 26, "ff8a20", .22); a.outline(); a.save("chimney"); return a


def door(shut):
    a = Art(64, 96); a.rect(2, 6, 60, 90, BRICK[1])
    for y in range(6, 95, 6):
        for x in range(2 - (6 if (y // 6) % 2 else 0), 62, 12):
            l, r = max(2, x), min(62, x + 11); a.rect(l, y, r - l, 5, BRICK[3 if x > 44 else 2]); a.rect(l, y, r - l, 1, BRICK[4 if x > 30 else 3])
    a.box(1, 1, 62, 7, SOOT, 3); a.box(6, 12, 52, 84, SOOT, 2); rivets(a, [(x, y) for x in (8, 55) for y in range(18, 92, 12)])
    arch = [(12, 92), (12, 34), (18, 24), (26, 19), (38, 19), (46, 24), (52, 34), (52, 92)]; a.poly(arch, INK)
    if shut:
        a.poly([(14, 91), (14, 35), (20, 26), (27, 21), (37, 21), (44, 26), (50, 35), (50, 91)], SOOT[1])
        for x in range(17, 48, 8): a.rect(x, 32, 6, 56, SOOT[2]); a.rect(x + 5, 32, 1, 56, SOOT[3])
        for y in (40, 74): a.rect(12, y, 40, 6, SOOT[2]); a.rect(12, y, 40, 1, SOOT[4]); a.rect(12, y + 5, 40, 1, SOOT[0]); rivets(a, [(x, y + 2) for x in (17, 32, 47)])
        a.box(26, 54, 13, 12, SOOT, 3); a.rect(29, 58, 7, 2, SOOT[0]); a.rect(38, 57, 9, 4, SOOT[4]); a.rect(38, 57, 9, 1, CREAM[4])
    else:
        a.poly([(14, 91), (14, 35), (20, 26), (27, 21), (37, 21), (44, 26), (50, 35), (50, 91)], MOLT[0])
        for x in range(14, 50):
            for ramp, base, amp in ((1, 40, 9), (2, 50, 8), (3, 60, 8), (4, 70, 7), (5, 81, 4)):
                top = base + amp * sin(x * .55 + ramp * 1.7) + 3 * sin(x * 1.3 + ramp)
                for y in range(int(top), 91):
                    if a.p[x, y][:3] != rgb(INK) and y > 24: a.dot(x, y, MOLT[ramp])
        for x in (22, 31, 40): a.rect(x, 24, 3, 67, SOOT[0]); a.rect(x + 2, 40, 1, 51, RUST[3])
        a.rect(13, 62, 38, 3, SOOT[0]); a.rect(13, 64, 38, 1, RUST[4]); a.glow(32, 66, 42, "ff8a20", .3)
    a.rect(4, 91, 56, 5, SOOT[3]); a.rect(4, 91, 56, 1, SOOT[5]); a.outline(); a.save("door_lit" if shut else "door"); return a


def parcel():
    a = Art(20, 16); a.box(1, 2, 18, 13, CREAM, 3); a.rect(3, 4, 9, 8, INK); a.disc(7.5, 8, 3.6, SOOT, 3, 5); a.dot(7, 8, INK); a.line(10, 5, 8, 8, GOLD[4])
    a.rect(14, 5, 3, 1, CREAM[1]); a.rect(14, 7, 3, 1, CREAM[1]); a.rect(14, 11, 3, 2, MOLT[3]); a.outline(); a.save("parcel"); return a


def belt():
    """The conveyor over the furnace doors: 48 wide and tiling. Four steps of the same rollers."""
    sheet = Art(48, 14 * 4)
    for k in range(4):
        a = Art(48, 14, True)
        a.rect(0, 0, 48, 3, SOOT[2]); a.rect(0, 0, 48, 1, SOOT[4]); a.rect(0, 3, 48, 1, INK); a.rect(0, 4, 48, 6, SOOT[1]); a.rect(0, 10, 48, 3, SOOT[2]); a.rect(0, 12, 48, 1, SOOT[1]); a.rect(0, 13, 48, 1, INK)
        for x in range(0, 48, 12): a.rect(x + k * 3, 0, 2, 3, SOOT[1]); a.rect(x - k * 3, 10, 2, 3, SOOT[1])
        for x in range(2, 48, 12):
            a.rect(x + 1, 4, 5, 6, SOOT[3]); a.rect(x, 5, 7, 4, SOOT[3]); a.rect(x + 3 + (0, 2, 0, -2)[k], 7 + (-2, 0, 2, 0)[k], 1, 1, GOLD[3])
        sheet.im.alpha_composite(a.im, (0, k * 14))
    sheet.save("belt")


def feed():
    """Where the records come from: a square duct out of the sorting floor above, and the hood it ends in.
    The upper 32 rows tile upwards, the hood below hangs over the belt."""
    a = Art(76, 32 + 62)
    def duct(x0, x1, y0, y1):
        for x in range(x0, x1):
            u = (x - x0) / (x1 - x0 - 1); a.rect(x, y0, 1, y1 - y0, SOOT[1 if u < .12 else 2 if u < .55 else 3 if u < .86 else 4 if u < .95 else 1])
        a.rect(x0, y0, 1, y1 - y0, INK); a.rect(x1 - 1, y0, 1, y1 - y0, INK)
    duct(18, 58, 0, 52)
    for y in (12, 44): a.box(15, y, 46, 8, RUST, 2); rivets(a, [(x, y + 3) for x in range(19, 58, 9)], RUST)
    for k in range(20):  # The hood
        w = 20 + round(k * .9); a.rect(38 - w, 52 + k, w * 2, 1, SOOT[2]); a.rect(38 - w, 52 + k, 2, 1, INK); a.rect(38 + w - 6, 52 + k, 4, 1, SOOT[4]); a.rect(38 + w - 2, 52 + k, 2, 1, INK)
    a.box(0, 72, 76, 9, RUST, 3); rivets(a, [(x, 76) for x in range(5, 74, 11)], RUST); a.rect(2, 81, 72, 1, INK)
    a.rect(5, 82, 66, 5, INK)  # The dark mouth, and strips of rubber across it
    for x in range(6, 70, 8): a.rect(x, 82, 6, 9 + (x // 8) % 2 * 2, SOOT[1]); a.rect(x + 5, 82, 1, 9 + (x // 8) % 2 * 2, SOOT[3])
    a.rect(26, 60, 24, 6, INK); a.rect(27, 61, 22, 4, GOLD[1])
    for x in range(28, 48, 5): a.rect(x, 61, 2, 4, INK)
    a.save("feed")


def scrap():
    """Barricade: pressed scrap, stacked too high to jump."""
    a = Art(70, 164); rng = random.Random(21)
    for x in (6, 58): a.box(x, 2, 6, 162, SOOT, 3)
    tops = (6, 38, 70, 100, 132)
    for k, y in enumerate(tops):
        h = (tops[k + 1] if k < 4 else 164) - y; x = (4, 1, 3, 0, 1)[k]; w = 70 - x - (2, 5, 1, 3, 0)[k]; ramp = (SOOT, RUST, SOOT, BRICK, RUST)[k]
        a.box(x, y, w, h, ramp, 2)
        for _ in range(15):  # Crushed plates
            px, py = rng.randrange(x + 2, x + w - 14), rng.randrange(y + 2, y + h - 7); pw, ph = rng.randrange(8, 17), rng.randrange(3, 7); c = rng.choice((ramp, RUST, SOOT)); pw = min(pw, x + w - 1 - px)
            a.poly([(px, py + 1), (px + pw, py), (px + pw - 2, py + ph), (px + 1, py + ph)], c[rng.choice((1, 2, 3))]); a.line(px, py, px + pw - 1, py, c[4]); a.line(px + 1, py + ph, px + pw - 2, py + ph, c[0])
        for sx in (x + 13, x + w - 17): a.rect(sx, y, 3, h, SOOT[1]); a.rect(sx + 2, y, 1, h, SOOT[4])
        a.rect(x, y + h - 1, w, 1, INK)
    a.disc(20, 86, 9, SOOT, 1, 5); a.disc(20, 86, 4, [INK] * 6); a.line(44, 6, 50, 0, SOOT[4]); a.line(24, 38, 14, 28, RUST[4])
    # Weak spot at gun height, marked in amber.
    a.box(22, 108, 28, 30, SOOT, 2); a.rect(25, 111, 22, 24, INK); a.poly([(36, 112), (46, 133), (26, 133)], GOLD[4]); a.poly([(36, 117), (42, 131), (30, 131)], INK); a.rect(35, 120, 3, 6, GOLD[4]); a.rect(35, 128, 3, 2, GOLD[4])
    a.outline(); a.save("scrap"); return a


def rubble():
    a = Art(92, 20); rng = random.Random(2)
    for _ in range(26):
        x = rng.randrange(2, 78); y = 17 - rng.randrange(0, max(2, 12 - abs(x - 42) // 5)); w, h = rng.randrange(5, 13), rng.randrange(3, 7); c = rng.choice((SOOT, RUST, BRICK)); a.box(x, min(y, 19 - h), w, h, c, 2)
    a.outline(); a.save("rubble"); return a


def tank():
    """CRUCIBLE's coolant, frosted over."""
    a = Art(50, 74); cold = ["1c2a30", "34505a", "5a818a", "8fb4b6", "c6dcd6", "f6fff4"]
    a.box(20, 0, 10, 9, SOOT, 3); a.box(11, 6, 28, 7, SOOT, 3)
    for y in range(11, 68):
        half = 22 - max(0, 16 - y) * 1.6 - max(0, y - 63) * 1.8
        for x in range(round(25 - half), round(25 + half)):
            u = (x + .5 - 25) / half; a.dot(x, y, cold[1 if u < -.7 else 2 if u < -.1 else 3 if u < .4 else 5 if u < .6 else 4 if u < .8 else 2])
    for y in (18, 56): a.rect(2, y, 46, 6, SOOT[2]); a.rect(2, y, 46, 1, SOOT[5]); a.rect(2, y + 5, 46, 1, SOOT[0]); rivets(a, [(x, y + 2) for x in range(7, 46, 9)])
    a.rect(15, 28, 20, 24, SOOT[0]); a.rect(17, 30, 16, 20, cold[1]); a.rect(17, 37, 16, 13, cold[4]); a.rect(17, 37, 16, 2, cold[5]); a.rect(20, 42, 3, 3, cold[5]); a.rect(27, 45, 2, 2, cold[5])
    for x, h in ((8, 6), (14, 3), (36, 5), (42, 8)): a.rect(x, 62, 2, h, cold[5])
    a.box(17, 67, 16, 6, SOOT, 2); a.outline(); a.save("tank"); return a


def flame():
    """Four frames of fire along the floor, 96x44 each, one under another."""
    a = Art(96, 176, True)
    for f in range(4):
        for x in range(96):
            p = x * 2 * pi / 96
            lick = 24 + 9 * sin(p * 4 + f * pi / 2) + 6 * sin(p * 9 - f * pi / 2) + 3 * sin(p * 17 + f * pi)
            for k, (part, c) in enumerate(((1, MOLT[1]), (.78, MOLT[2]), (.56, MOLT[3]), (.36, MOLT[4]), (.18, MOLT[5]))):
                h = int(max(6, lick) * part)
                for y in range(44 - h, 44): a.dot(x, f * 44 + y, c, 210 if k == 0 else 255)
    a.save("flame"); return a


def puff():
    """One cloud, 64x64, in seven stages: it swells, wears away from the outside and is gone. Three of steam on top,
    three of chimney smoke below. The game sets each one on its own, so nothing that is made of them ends in a
    straight line. It never opens holes in the middle: two of those side by side look like a face."""
    import numpy as np
    def noise(rng, size):
        g = rng.random((64 // size + 3,) * 2); y, x = np.mgrid[0:64, 0:64] / size; i, j = y.astype(int), x.astype(int); v, u = y - i, x - j; u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
        return (g[i, j] * (1 - u) + g[i, j + 1] * u) * (1 - v) + (g[i + 1, j] * (1 - u) + g[i + 1, j + 1] * u) * v
    strip = Image.new("RGBA", (64 * 7, 64 * 6)); Y, X = np.mgrid[0:64, 0:64] + .5
    for line in range(6):
        row = line // 3; tones = (["6e4438", "a8745a", "dcb48c", "f6dcb8", "fffaf0"], ["1a0f10", "2b1a19", "43291f", "6e3a1f", "b5561f"])[row]; rng = np.random.default_rng((12, 31, 47, 13, 22, 58)[line]); holes = .55 * noise(rng, 8) + .45 * noise(rng, 4)
        lobes = sorted([(cos(k * 2 * pi / 7 + .4) * rng.uniform(.95, 1.25), sin(k * 2 * pi / 7 + .4) * rng.uniform(.9, 1.2), rng.uniform(.5, .72)) for k in range(7)] + [(-.25, .35, .6), (.4, .1, .55)], key=lambda q: q[1] if row == 0 else -q[1])
        for f in range(7):
            size = (8, 13, 18, 21, 23, 25, 27)[f]; torn = (-9, -9, -9, .16, .31, .47, .64)[f]; hit = np.zeros((64, 64), bool); lit = np.full((64, 64), -9.)
            for dx, dy, r in [(0, 0, .82)] + lobes:
                cx, cy, rr = 32 + dx * size * .5, 32 + dy * size * .42, r * size * .74; d = ((X - cx) ** 2 + (Y - cy) ** 2) / rr ** 2
                # Every lobe is a ball lit from the upper right, or from the fire below.
                light = ((X - cx) * .5 - (Y - cy) * .8) / rr if row == 0 else ((Y - cy) * .9 - (X - cx) * .3) / rr
                inside = d < 1; lit = np.where(inside, light - d * .55, lit); hit |= inside
            hit &= .75 * (1 - np.hypot(X - 32, (Y - 32) * 1.15) / (size * 1.25)) + .5 * holes - .1 > torn; pad = np.pad(hit, 1); near = sum(np.roll(pad, q, (0, 1)) for q in ((0, 1), (0, -1), (1, 0), (-1, 0)))[1:-1, 1:-1]; hit &= near > 1
            out = np.zeros((64, 64, 4), np.uint8)
            for k, level in enumerate((-9.5, -.55, -.15, .22, .52)):
                if row == 1 and f > 2 and k > 2: continue  # Only fresh smoke is still lit
                out[hit & (lit > level)] = (*rgb(tones[k]), 255)
            edge = hit & (near < 4); out[edge & (lit < .2)] = (*rgb(tones[0]), 255); strip.paste(Image.fromarray(out), (f * 64, line * 64))
    a = Art(1, 1); a.im = strip; a.save("puff"); return a


# --- CRUCIBLE's breath ---------------------------------------------------------

BRASS = ["2c1708", "5c3510", "93601c", "c98f2e", "efc25a", "fff0b0"]


def scrapwave():
    """A low roll of drives, plates and gears, rolling to the left. Four frames."""
    strip = Image.new("RGBA", (136 * 4, 48))
    rng = random.Random(11); bits = [(rng.random(), rng.random(), rng.randrange(4), rng.randrange(7, 13)) for _ in range(120)]
    for k in range(4):
        a = Art(136, 48); top = lambda x: 47 - max(3, 36 * max(0, 1 - ((x - 50) / (50 if x < 50 else 84)) ** 2) ** .6)
        for x in range(2, 134):
            y0 = round(top(x) + (x * 7 + k * 3) % 4)
            a.rect(x, y0, 1, 48 - y0, SOOT[1])
        for u, v, kind, size in sorted(bits, key=lambda b: b[1]):
            x = 8 + (u * 118 - k * 118 / 34 * 3) % 118; y = top(x) + 3 + v * 34
            if y > 45: continue
            x, y = round(x), round(y); turn = (k + kind) % 2
            if kind == 0: a.rect(x - size // 2 - 1, y - size // 2 - 1, size + turn * 3 + 2, size + 1, BLACK); a.box(x - size // 2, y - size // 2, size + turn * 3, size - 1, SOOT, 3); a.rect(x - 1, y - 1, 3, 2, MOLT[2])
            elif kind == 1: a.disc(x, y, size / 2 + 1.5, [BLACK] * 6); a.disc(x, y, size / 2 + .5, SOOT, 1, 5); a.disc(x, y, 1.6, [BLACK] * 6)
            elif kind == 2: a.poly([(x - size, y + 2 - turn * 4), (x + size, y - 3 + turn * 4), (x + size - 1, y + 1 + turn * 4), (x - size + 1, y + 5 - turn * 4)], RUST[3]); a.line(x - size, y + 2 - turn * 4, x + size, y - 3 + turn * 4, RUST[5])
            else: a.rect(x - size // 2 - 1, y - 1, size + 2, 6, BLACK); a.rect(x - size // 2, y, size, 4, SOOT[4]); a.rect(x - size // 2, y, size, 1, SOOT[5]); a.rect(x, y + 1, 2, 2, ALARM[3])
        for x in range(4, 132):  # The rim that comes first catches the light
            if a.p[x, min(47, round(top(x)) + 4)][3]: a.dot(x, round(top(x)) + (x * 7 + k * 3) % 4, RUST[4] if x < 60 else RUST[3])
        for n in range(9):  # Still hot underneath
            x = (n * 15 + k * 5) % 118 + 9; a.rect(x, 44 + n % 2, 7, 2, MOLT[2]); a.rect(x + 2, 45, 3, 1, MOLT[4])
        a.outline(BLACK); strip.paste(a.im, (136 * k, 0))
    a.im = strip; a.save("scrapwave"); return a


def backdraft(): return (scrapwave(),)


# --- Freight lifts --------------------------------------------------------------

def lift():
    """An open freight lift, 128x60: 40 px of left end, 48 that repeat, 40 of right end. Its floor is the top edge."""
    a = Art(128, 60)
    a.box(0, 0, 128, 9, SOOT, 3); a.rect(0, 0, 128, 2, RUST[5]); a.rect(0, 2, 128, 1, RUST[4])
    for x in range(4, 128, 8): a.rect(x, 4, 4, 3, SOOT[1]); a.rect(x, 7, 4, 1, SOOT[4])  # Grating
    a.box(0, 9, 128, 6, RUST, 2); a.rect(0, 9, 128, 1, SOOT[0])
    a.box(0, 34, 128, 8, SOOT, 2); a.rect(0, 34, 128, 1, SOOT[4])
    for x in range(-8, 136, 24):  # Truss between the two girders
        for d in range(3): a.line(x + d, 33, x + 12 + d, 15, SOOT[(1, 3, 2)[d]]); a.line(x + 12 + d, 15, x + 24 + d, 33, SOOT[(1, 2, 3)[d]])
        a.box(x + 9, 13, 8, 5, SOOT, 3); a.box(x + 21, 32, 8, 5, SOOT, 3)
    for x in (0, 116):  # A guide shoe with two rollers at each end
        a.box(x, 6, 12, 42, SOOT, 2); a.rect(x + 9, 8, 2, 38, SOOT[4])
        for y in (14, 38): a.disc(x + 6, y, 5, [INK] * 6); a.disc(x + 6, y, 4, RUST, 1, 5); a.rect(x + 5, y - 1, 2, 2, SOOT[0])
    for x in range(0, 128, 16): a.poly([(x, 41), (x + 8, 41), (x + 3, 46), (x - 5, 46)], GOLD[3]) if 14 < x < 112 else None
    for y in range(42, 60):  # The fire from below on its belly
        for x in range(128):
            if a.p[x, y][3] and BAYER[y % 4][x % 4] < 7: a.dot(x, y, MOLT[1], 120)
    a.outline(BLACK); a.save("lift"); return a


def lift_arrow():
    """Which way it goes: three chevrons lit one after another. Up on top, down below, 4 frames of 52x40."""
    strip = Image.new("RGBA", (208, 80))
    for down in (0, 1):
        for f in range(4):
            a = Art(52, 40); a.box(1, 1, 50, 38, SOOT, 2); a.rect(4, 4, 44, 32, INK); a.rect(4, 4, 44, 1, SOOT[1])
            for x, y in ((2, 2), (48, 2), (2, 36), (48, 36)): a.rect(x, y, 2, 2, SOOT[5])
            for k in range(3):
                y = 7 + k * 9 if down else 25 - k * 9; on = (f - k) % 4 == 0 or (f - k) % 4 == 1; ramp = [MOLT[4], MOLT[2]] if on else ["5a2412", "3a170d"]
                for s in range(11):
                    yy = y + (6 - s * 6 // 10 if down else s * 6 // 10)
                    for side in (25 - s, 26 + s): a.rect(side, yy, 1, 3, ramp[0]); a.rect(side, yy + 3, 1, 1, ramp[1])
            strip.paste(a.im, (f * 52, down * 40))
    a.im = strip; a.save("lift_arrow"); return a


def lift_wheel():
    """The pulley a lift hangs from, 4 frames of 56x56. Six spokes, so a quarter of 60 degrees each."""
    strip = Image.new("RGBA", (224, 56))
    for f in range(4):
        a = Art(56, 56); a.disc(28, 28, 26, [INK] * 6); a.disc(28, 28, 25, SOOT, 1, 5); a.disc(28, 28, 20, [BLACK] * 6)
        for k in range(6):
            t = radians(k * 60 + f * 15)
            for d in (-1.5, -.5, .5, 1.5): a.line(28 + 4 * cos(t) - d * sin(t), 28 + 4 * sin(t) + d * cos(t), 28 + 21 * cos(t) - d * sin(t), 28 + 21 * sin(t) + d * cos(t), RUST[2 if d < 0 else 4])
        a.disc(28, 28, 7, SOOT, 1, 5); a.disc(28, 28, 3, GOLD, 2, 5); strip.paste(a.im, (f * 56, 0))
    a.im = strip; a.save("lift_wheel"); return a


def lift_chain():
    """A chain link, 10x20, that repeats downwards."""
    a = Art(10, 20)
    a.rect(1, 0, 8, 13, INK); a.rect(2, 0, 6, 12, SOOT[3]); a.rect(7, 0, 1, 12, SOOT[5]); a.rect(4, 2, 2, 8, INK); a.rect(3, 12, 4, 8, INK); a.rect(4, 11, 2, 9, SOOT[4])
    a.save("lift_chain"); return a


def lift_weight():
    """The counterweight: cast slabs in a frame, 60x96."""
    a = Art(60, 96); a.box(24, 0, 12, 14, SOOT, 3); a.box(2, 12, 56, 8, SOOT, 3); a.box(2, 86, 56, 8, SOOT, 3)
    for y in range(20, 86, 11): a.box(6, y, 48, 11, SOOT, 1 + (y // 11) % 2); a.rect(12, y + 5, 36, 1, SOOT[0])
    a.box(2, 18, 6, 70, RUST, 1); a.box(52, 18, 6, 70, RUST, 2); a.outline(BLACK); a.save("lift_weight"); return a


def lifts(): return lift(), lift_arrow(), lift_wheel(), lift_chain(), lift_weight()


def contact():
    """Everything on one sheet, for looking at."""
    view = Image.new("RGBA", (1280, 1180), "#241512"); view.alpha_composite(backdrop_check("foundry"), (0, 0)); x = 6
    im = lambda n: Image.open(CHAPTER / f"districts/foundry/{n}.png").convert("RGBA")
    big = Image.new("RGBA", (1280, 540))
    for l in ("far", "mid", "near"): big.alpha_composite(im(l).resize((1280, 540), 0))
    view.paste(big, (0, 275)); view.paste(im("melt"), (1190, 480))
    for k in range(12): view.alpha_composite(im("roof"), (k * 96, 760))
    for n in ("ingots", "valve", "crate", "slag", "door", "door_lit", "bellows", "scrap", "chimney", "crusher", "pipe", "hoist"): p = im(n); view.alpha_composite(p, (x, 760 - p.height)); x += p.width + 12
    x = 6
    for n in ("tank", "rubble", "parcel", "flame", "puff"): p = im(n); view.alpha_composite(p, (x, 965)); x += p.width + 12
    for n in ("ingots", "valve", "crate", "slag", "parcel", "tank"): p = im(n); p = p.resize((p.width * 3, p.height * 3), 0); p = p.crop((0, 0, p.width, min(210, p.height))); view.alpha_composite(p, (x, 965)); x += p.width + 10
    out = ROOT / "artifacts/work/foundry"; out.mkdir(parents=True, exist_ok=True); view.convert("RGB").save(out / "contact.png")


if __name__ == "__main__":
    import sys
    for draw in (far, mid, near, melt, roof, ingots, castings, valve, crate, slag, crusher, pipe, hoist, bellows, chimney, parcel, belt, feed, scrap, rubble, tank, flame, puff, backdraft, lifts): draw()
    door(False); door(True)
    if "--look" in sys.argv: contact()
