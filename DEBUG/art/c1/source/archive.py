"""The Archive: a freight train at night, then shelves without end.

Deep green-black, old paper and brass. Green light belongs to the reading
lamps; pink-red belongs to HEXA. Missing drawers are the people it erased.
Rebuild: py DEBUG/art/c1/source/archive.py
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[3] / "art/global/source"))
from artkit import *
import artkit

MOSS = ["081310", "10231d", "1b3a2f", "2d5745", "4f8066", "8db596"]
LEAD = ["0b1211", "182321", "2a3834", "43554e", "6b8074", "a8baa6"]
PAPER = ["3a3222", "6b5b3c", "9d8a5f", "cdbb88", "ebdeb2", "fdf6d8"]
BRASS = ["2f200e", "5c3f19", "8f6829", "c4953d", "ebc565", "fff1b4"]
OAK = ["1b100d", "341d15", "553122", "7d4a2f", "aa6d42", "d9a26b"]
GLASS = ["0d3325", "17593d", "2a8f5c", "4fc981", "98f0ac", "e4ffdf"]
RUST = ["2a1513", "4a231c", "70382a", "98533a", "c27d55", "e8b083"]


class Art(artkit.Art):
    def save(self, name): super().save("archive", name)


def tint(c, d, t): return mix(rgb(c) if isinstance(c, str) else c, rgb(d) if isinstance(d, str) else d, t)


# --- Backdrops, drawn at half size -----------------------------------------

def drawers(a, x, top, w, foot, cw, ch, wall, rng, face=.12, missing=.12, brass=.5):
    """A wall of drawers. Some are gone and some were left open."""
    dark, lit, knob = tint(wall, "020606", .55), tint(wall, "6fa583", face), tint(wall, "c4953d", brass)
    n = (w - 4) // cw; x0 = x + (w - n * cw) // 2
    for y in range(top, foot, ch):
        for k in range(n):
            q = x0 + k * cw; r = rng.random(); a.rect(q, y, cw - 1, ch - 1, dark)
            if r < missing:
                a.rect(q + 1, y + ch - 3, cw - 3, 1, tint(wall, "020606", .25)); continue
            a.rect(q, y, cw - 1, ch - 2, tint(wall, "6fa583", face * .35)); a.rect(q, y, cw - 1, 1, lit); a.rect(q + cw - 2, y, 1, ch - 2, lit)
            a.rect(q + cw // 2 - 1, y + ch // 2 - 1, 2, 1, knob)
            if r > .95 and ch > 6:  # Left open, with a file sticking up
                a.rect(q - 1, y + 2, cw + 1, ch - 2, tint(wall, "6fa583", face * .9)); a.rect(q - 1, y + 2, cw + 1, 1, tint(wall, "cdbb88", brass)); a.rect(q + 2, y, cw - 6, 2, tint(wall, "ebdeb2", brass * .9)); a.rect(q + cw // 2 - 1, y + ch // 2 + 1, 2, 1, knob)


def far():
    a = Art(640, 270, True)
    stops = [(0, "030808"), (40, "06110f"), (80, "0b211c"), (112, "14392e"), (138, "21573f"), (152, "2a6a49"), (178, "13362b"), (270, "050d0c")]
    for y in range(270):
        for x in range(640):
            v = y + (BAYER[y % 4][x % 4] / 16 - .5) * 9; v = max(0, min(269, int(v / 6) * 6))
            for (y0, c0), (y1, c1) in zip(stops, stops[1:]):
                if y0 <= v <= y1: a.dot(x, y, mix(rgb(c0), rgb(c1), (v - y0) / (y1 - y0))); break
    rng = random.Random(4)
    for _ in range(40): a.dot(rng.randrange(640), rng.randrange(70), "7fae92", rng.choice((50, 80, 130)))
    # Lamp fog between the towers.
    for x0, y0, w in ((40, 128, 130), (190, 118, 110), (330, 132, 160), (500, 122, 130), (110, 144, 180), (420, 148, 150)):
        for k in range(4): a.rect(x0 + k * 10, y0 - k, w - k * 24, 1, "4d9468", 60)
    # Archive towers, thinner and paler with distance. Some never end.
    for tone, seed, lo, hi, gap in (("17402f", 3, 70, 118, 8), ("0f2c23", 8, 34, 104, 16)):
        rng = random.Random(seed); x = 4
        while x < 632:
            w = min(rng.choice((20, 26, 34, 42)), 636 - x)
            if w < 14: break
            top = rng.randrange(lo, hi) if rng.random() < .72 else -2
            edge = tint(tone, "7fcf98", .24); a.rect(x, top, w, 270 - top, tone); a.rect(x + w - 1, top, 1, 270 - top, edge); a.rect(x, top, w, 1, edge)
            if top > 0: a.rect(x + 3, top - 3, w - 6, 3, tone); a.rect(x + w // 2, top - 10, 1, 8, tone)
            for y in range(max(4, top + 6), 200, 6):
                a.rect(x + 2, y, w - 4, 1, tint(tone, "020606", .32))
                for q in range(x + 5, x + w - 3, 5): a.dot(q, y + 1, tint(tone, "020606", .32)); a.dot(q, y + 2, tint(tone, "020606", .32))
                if rng.random() < .16: a.rect(x + 3 + rng.randrange(max(1, w - 9)), y + 2, 3, 2, "6fce8c" if rng.random() < .6 else "b59a55", 150)
                elif rng.random() < .3: a.rect(x + 3 + rng.randrange(max(1, w - 9)), y + 1, 4, 5, "040b0a", 170)
            x += w + rng.choice((2, gap, gap * 2))
    for x0, x1, y in ((60, 150, 96), (300, 384, 84), (470, 560, 100)):  # Bridges between towers
        a.rect(x0, y, x1 - x0, 2, "0f2c23"); a.rect(x0, y, x1 - x0, 1, "2f6b4b"); a.rect(x0, y - 4, x1 - x0, 1, "0f2c23")
        for x in range(x0, x1, 8): a.rect(x, y - 4, 1, 4, "0f2c23")
    for y in range(180, 270): a.rect(0, y, 640, 1, "040b0a", min(220, (y - 180) * 6))
    a.save("far"); return a


def bracket_lamp(a, x, y, side, glass=GLASS, power=.4, size=5):
    """A green reading lamp on a brass arm; side is where the arm goes."""
    for k in range(10): a.dot(x - side * k, y - 5 - (k > 2) - (k > 5), BRASS[2])
    a.rect(x, y - 4, 1, 2, BRASS[3])
    for k in range(4): half = size - 3 + k; a.rect(x - half, y - 2 + k, half * 2 + 1, 1, glass[2 if k < 2 else 3])
    a.rect(x + 1, y - 2, 2, 3, glass[4]); a.rect(x - size + 1, y + 2, size * 2 - 1, 1, PAPER[5])
    for k in range(26):  # Cone of light
        half = size - 1 + k // 2; a.rect(x - half, y + 3 + k, half * 2 + 1, 1, glass[3], max(0, int((26 - k) * 2.3 * power * 2)))
    a.glow(x, y + 2, 15, glass[3], power * .6)


def ladder(a, x, top, foot, c):
    a.rect(x, top, 1, foot - top, c); a.rect(x + 7, top, 1, foot - top, c)
    for y in range(top + 3, foot, 5): a.rect(x, y, 8, 1, c)


def mid():
    a = Art(640, 270, True); rng = random.Random(17)
    blocks = [(6, 66, 62), (86, 48, 92), (142, 78, 40), (236, 54, 84), (298, 84, -4), (398, 50, 96), (456, 74, 54), (544, 78, 78)]
    for i, (x, w, top) in enumerate(blocks):
        wall = ("0d231d", "0b1e19", "102a22")[i % 3]; edge = tint(wall, "8fe0a6", .3)
        a.rect(x, top, w, 270 - top, wall); a.rect(x, top, 2, 270 - top, tint(wall, "020606", .5)); a.rect(x + w - 1, top, 1, 270 - top, edge)
        a.rect(x + w - 4, top, 2, 270 - top, tint(wall, "020606", .25))
        drawers(a, x + 2, max(2, top + 8), w - 6, 240, 12, 9, wall, rng, .2, .15, .45)
        if top > 0:  # Cornice, with what nobody filed left on top
            a.rect(x - 2, top - 3, w + 4, 5, wall); a.rect(x - 2, top - 3, w + 4, 1, edge); a.rect(x - 2, top + 2, w + 4, 1, "040b0a")
            q = x + 5
            while q < x + w - 14:
                bw, bh = rng.choice((8, 11, 14)), rng.choice((4, 6, 8))
                if rng.random() < .7: c = tint("1b3a2f", "9d8a5f", rng.choice((.2, .35, .5))); a.rect(q, top - 3 - bh, bw, bh, c); a.rect(q, top - 3 - bh, bw, 1, tint(c, "ebdeb2", .3)); a.rect(q + bw // 2 - 1, top - bh, 3, 1, tint(c, "020606", .5))
                q += bw + rng.choice((1, 3, 9))
        for y in range(max(20, top + 36), 200, 45): a.rect(x - 1, y, w + 2, 1, tint(wall, "c4953d", .4)); a.rect(x - 1, y + 1, w + 2, 1, "040b0a")
    ladder(a, 178, 36, 200, tint("0d231d", "c4953d", .4)); ladder(a, 486, 50, 200, tint("0d231d", "c4953d", .4)); ladder(a, 22, 58, 200, tint("0d231d", "c4953d", .36))
    # Message tubes run from tower to tower.
    for x0, x1, y in ((70, 144, 108), (218, 300, 70), (380, 458, 112), (528, 646, 92)):
        a.rect(x0, y, x1 - x0, 3, "1b3a2f"); a.rect(x0, y, x1 - x0, 1, "3f7558")
        for x in range(x0 + 6, x1, 18): a.rect(x, y - 1, 3, 5, BRASS[2]); a.rect(x, y - 1, 3, 1, BRASS[3])
    for x, y, s in ((80, 78, 1), (228, 66, 1), (292, 102, -1), (390, 74, 1), (450, 72, -1), (538, 104, 1)): bracket_lamp(a, x, y, s, power=.34)
    for x, y in ((340, 60),):  # HEXA signs what is taken away
        a.rect(x - 13, y - 13, 27, 27, "040b0a"); a.rect(x - 12, y - 12, 25, 25, "2a0d1c"); a.mark(x, y, 8, "a8324f", "e06a7d"); a.glow(x, y, 22, "c51f55", .16)
    for y in range(160, 270): a.rect(0, y, 640, 1, "050d0c", min(225, (y - 160) * 6))
    a.save("mid"); return a


def near():
    a = Art(640, 270, True); rng = random.Random(41)
    blocks = [(0, 104, 128), (104, 58, 150), (162, 88, 112), (250, 76, 144), (326, 110, 122), (436, 52, 152), (488, 92, 116), (580, 60, 142)]
    for i, (x, w, top) in enumerate(blocks):
        wall = ("091512", "0b1916", "08120f")[i % 3]; edge = tint(wall, "9fe3ae", .34)
        a.rect(x, top, w, 270 - top, wall); a.rect(x, top, 2, 270 - top, "040908")
        drawers(a, x + 3, top + 12, w - 6, 262, 18, 14, wall, rng, .075, .16, .16)
        a.rect(x - 2, top, w + 4, 6, "0f211b"); a.rect(x - 2, top, w + 4, 1, edge); a.rect(x - 2, top + 6, w + 4, 1, "030707"); a.rect(x + w - 1, top + 7, 1, 26, tint(wall, "9fe3ae", .16))
        a.rect(x + 4, top + 9, w - 8, 1, tint(wall, "c4953d", .4))
        q = x + 6
        while q < x + w - 22:  # Boxes, rolls and loose files on top
            kind = rng.random()
            if kind < .42:
                bw, bh = rng.choice((14, 18)), rng.choice((8, 11)); c = rng.choice(("3b3a28", "2f3a2c", "4a4028"))
                a.rect(q, top - bh, bw, bh, c); a.rect(q - 1, top - bh, bw + 2, 3, tint(c, "cdbb88", .2)); a.rect(q - 1, top - bh, bw + 2, 1, tint(c, "ebdeb2", .42)); a.rect(q + bw // 2 - 2, top - bh + 5, 4, 1, "0b1512"); a.rect(q + bw - 1, top - bh + 3, 1, bh - 3, tint(c, "ebdeb2", .22)); q += bw + 3
            elif kind < .72:
                for k in range(rng.randrange(3, 7)):
                    h = rng.choice((8, 10, 11, 13)); c = rng.choice(("5a5134", "2d4a3a", "4f2f26", "6e6240", "24382f")); a.rect(q, top - h, 3, h, c); a.rect(q + 2, top - h, 1, h, tint(c, "ebdeb2", .22)); a.dot(q + 1, top - h + 2, tint(c, "ebdeb2", .45)); q += 3
                q += 3
            else: q += 16
    for x, y, s in ((100, 104, -1), (254, 116, 1), (322, 104, -1), (444, 122, 1), (576, 100, 1)): bracket_lamp(a, x, y, -s, power=.5, size=6)
    ladder(a, 204, 100, 160, tint("0b1916", "c4953d", .5)); ladder(a, 536, 104, 160, tint("0b1916", "c4953d", .5))
    for y in range(158, 270): a.rect(0, y, 640, 1, "050b0a", min(120, (y - 158) * 4))
    a.save("near"); return a


# --- Under the runner -------------------------------------------------------

def edge(a, w, mid_tone, dark):
    a.rect(0, 0, w, 1, PAPER[5]); a.rect(0, 1, w, 1, BRASS[4]); a.rect(0, 2, w, 2, BRASS[2]); a.rect(0, 4, w, 6, mid_tone); a.rect(0, 10, w, 1, dark); a.rect(0, 11, w, 4, "030706")


def roof():
    """The top of one more shelf: drawers all the way down."""
    a = Art(96, 200, True); wall = "0e1f1a"
    a.rect(0, 0, 96, 200, "060d0b"); edge(a, 96, "2c4a3b", "13241d")
    for x in range(0, 96, 24): a.rect(x, 4, 1, 6, "13241d"); a.rect(x + 1, 4, 1, 6, "3d6350"); a.dot(x + 12, 6, BRASS[3])
    for row, y in enumerate(range(17, 200, 37)):
        a.rect(0, y + 34, 96, 3, "16291f"); a.rect(0, y + 34, 96, 1, "294638")
        for k in range(3):
            x = k * 32
            a.rect(x, y, 32, 34, "040908"); a.rect(x, y, 2, 34, "16291f")
            if (row, k) in ((0, 2), (2, 0), (3, 1)):  # A missing drawer
                a.rect(x + 4, y + 30, 26, 1, "13241d"); a.rect(x + 28, y + 4, 1, 26, "0d1a16")
                if row == 0: a.poly([(x + 8, y + 30), (x + 17, y + 24), (x + 22, y + 28), (x + 13, y + 33)], "4d4830")
                continue
            c = tint("1a342a", "0b1815", min(1, .2 + row * .26)); hi = tint(c, "8db596", .24)
            a.rect(x + 3, y + 1, 28, 32, c); a.rect(x + 3, y + 1, 28, 1, hi); a.rect(x + 30, y + 1, 1, 32, hi); a.rect(x + 3, y + 32, 28, 1, "081310"); a.rect(x + 3, y + 1, 1, 32, "081310")
            g = lambda n: tint(BRASS[n], c, min(.9, .4 + row * .18))
            a.rect(x + 11, y + 7, 13, 7, g(1)); a.rect(x + 12, y + 8, 11, 5, tint(PAPER[3], c, min(.92, .56 + row * .14))); a.rect(x + 13, y + 20, 9, 2, g(3)); a.rect(x + 13, y + 20, 1, 4, g(2)); a.rect(x + 21, y + 20, 1, 4, g(2)); a.rect(x + 13, y + 24, 9, 1, "081310")
    a.save("roof"); return a


# --- Rolling stock ------------------------------------------------------------
# Every car is one closed body, 200 high, with a roof of its own. Row 0 is where the runner's feet
# are: the top of that roof. SIDE px at each end stay clear, so that there is air between two cars.
# Wheels and bogies are drawn by the game, and so is the plate from roof to roof.

COACH = ["08110e", "10201a", "1a332a", "284a3d", "3d6a57", "6f9c83"]
OXIDE = ["150c0b", "271513", "42231d", "61362b", "855040", "b98166"]
SLATE = ["0b1012", "151d20", "232f33", "36464a", "546a6c", "8fa7a2"]
SACK = ["171410", "2a251b", "433b2a", "61573e", "877b58", "bdb084"]
SIDE = 17
FOOT = 134  # Lower edge of the frame. Below it are the bogies.


def stencil(a, x, y, words, c, size=13):
    """Small numbers painted on the side of a car."""
    from PIL import ImageDraw, ImageFont
    font = ImageFont.truetype(str(ASSETS / "vendor/rajdhani/Rajdhani-Bold.ttf"), size); w = round(font.getlength(words)) + 2
    word = Image.new("L", (w, size + 4)); d = ImageDraw.Draw(word); d.fontmode = "1"; d.text((0, size), words, font=font, fill=255, anchor="ls"); ink = word.load()
    for j in range(word.height):
        for i in range(w):
            if ink[i, j]: a.dot(x + i, y + j, c)


def underframe(a, x, w, r):
    """The sill with its rivets, an air tank, a brake rod, and steps at both ends."""
    a.rect(x, FOOT - 12, w, 12, r[1]); a.rect(x, FOOT - 12, w, 1, r[4]); a.rect(x, FOOT - 1, w, 1, r[0])
    for q in range(x + 6, x + w - 4, 14): a.rect(q, FOOT - 8, 2, 2, r[3])
    m = x + w // 2
    a.rect(m - 46, FOOT + 16, 92, 2, LEAD[2]); a.rect(m - 40, FOOT, 2, 16, LEAD[1]); a.rect(m + 38, FOOT, 2, 16, LEAD[1])
    a.rect(m - 24, FOOT + 3, 40, 11, LEAD[1]); a.rect(m - 24, FOOT + 3, 40, 1, LEAD[4]); a.rect(m - 26, FOOT + 5, 2, 7, LEAD[2]); a.rect(m + 16, FOOT + 5, 2, 7, LEAD[2])
    for q in (m - 14, m + 6): a.rect(q, FOOT, 3, 14, LEAD[2])
    for q in (x + 3, x + w - 13): a.rect(q, FOOT, 2, 16, LEAD[2]); a.rect(q + 8, FOOT, 2, 16, LEAD[2]); a.rect(q, FOOT + 14, 10, 2, LEAD[4])


def coupler(a, x, way):
    """Half a coupling, with a buffer above it. way is 1 to the right."""
    q = lambda d, w: x + d if way > 0 else x - d - w
    a.rect(q(0, 9), FOOT - 7, 9, 5, LEAD[2]); a.rect(q(0, 9), FOOT - 7, 9, 1, LEAD[4]); a.rect(q(9, 6), FOOT - 10, 6, 10, LEAD[1]); a.rect(q(9, 6), FOOT - 10, 6, 1, LEAD[4])
    a.rect(q(0, 6), FOOT - 22, 6, 5, LEAD[2]); a.rect(q(6, 3), FOOT - 25, 3, 11, LEAD[3]); a.rect(q(6, 3), FOOT - 25, 3, 1, LEAD[5])


def rungs(a, x, top, foot, r):
    for q in (x, x + 13): a.rect(q, top, 2, foot - top, r[4]); a.rect(q - 1, top, 1, foot - top, r[0])
    for y in range(top + 5, foot, 11): a.rect(x + 2, y, 11, 2, r[4]); a.rect(x + 2, y + 2, 11, 1, r[0])


def lid(a, x0, x1, r, deep=9):
    """The roof, seen from its edge. A bright line shows where to run, and it hangs over the side a little."""
    a.rect(x0 - 5, 0, x1 - x0 + 10, 2, PAPER[4]); a.rect(x0 - 5, 2, x1 - x0 + 10, deep - 3, r[4]); a.rect(x0 - 5, deep - 1, x1 - x0 + 10, 2, r[1]); a.rect(x0, deep + 1, x1 - x0, 3, r[0])
    for q in range(x0 + 14, x1 - 8, 24): a.rect(q, 2, 2, deep - 3, r[2]); a.rect(q + 2, 2, 1, deep - 3, r[5])


def side(a, x0, x1, top, foot, r):
    """One flat steel side: a light upper half, a darker skirt, both ends turned in."""
    a.rect(x0, top, x1 - x0, foot - top, r[3]); a.rect(x0, foot - 26, x1 - x0, 26, r[2]); a.rect(x0, foot - 27, x1 - x0, 1, r[4])
    a.rect(x0, top, 6, foot - top, r[2]); a.rect(x1 - 6, top, 6, foot - top, r[2]); a.rect(x0 + 6, top, 1, foot - top, r[4]); a.rect(x1 - 7, top, 1, foot - top, r[1]); a.rect(x0, top, 1, foot - top, r[4]); a.rect(x1 - 1, top, 1, foot - top, r[5])


def box_car(w, r, number, door=92, name=None):
    """The box car: a sliding door with a cross on it, ribs left and right."""
    a = Art(w, 200); x0, x1 = SIDE, w - SIDE; m = w // 2; top, foot = 12, FOOT - 12; d = m - door // 2
    side(a, x0, x1, top, foot, r); lid(a, x0, x1, r)
    for q in [*range(x0 + 20, d - 10, 18), *range(d + door + 12, x1 - 14, 18)]: a.rect(q, top + 3, 3, foot - top - 4, r[2]); a.rect(q + 3, top + 3, 1, foot - top - 4, r[4])
    a.rect(d - 12, top + 5, door + 24, 4, r[1]); a.rect(d - 12, top + 5, door + 24, 1, r[5])  # The rail it hangs on
    a.rect(d - 2, top + 9, door + 4, foot - top - 9, r[0]); a.rect(d, top + 9, door, foot - top - 11, r[4]); a.rect(d + 5, top + 14, door - 10, foot - top - 21, r[2])
    for k in range(5): a.line(d + 5, top + 14 + k, d + door - 6, foot - 12 + k, r[4]); a.line(d + 5, foot - 12 + k, d + door - 6, top + 14 + k, r[4])
    a.line(d + 5, top + 14, d + door - 6, foot - 12, r[5]); a.line(d + 5, foot - 12, d + door - 6, top + 14, r[5])
    for q in (d + 10, d + door - 18): a.rect(q, top + 3, 8, 8, LEAD[3]); a.rect(q, top + 3, 8, 1, LEAD[5])
    a.rect(d + door - 4, 62, 8, 14, BRASS[2]); a.rect(d + door - 4, 62, 8, 2, BRASS[4])
    if w > 240: a.rect(x0 + 16, 34, 62, 22, r[1]); stencil(a, x0 + 20, 37, number, r[5], 15)
    underframe(a, x0, x1 - x0, r); coupler(a, x0, -1); coupler(a, x1, 1)
    a.outline("050908"); a.save(name); return a


def mail_car():
    """The sorting car: people used to work in here at night. A row of lit panes, a stripe, a door at each end."""
    w = 288; a = Art(w, 200); r = SACK; x0, x1 = SIDE, w - SIDE; top, foot = 12, FOOT - 12
    side(a, x0, x1, top, foot, r); lid(a, x0, x1, r)
    for q in (x0 + 11, x1 - 41):  # Doors, with a grab rail on either side
        a.rect(q, top + 6, 30, foot - top - 7, r[0]); a.rect(q + 2, top + 8, 26, foot - top - 10, r[4]); a.rect(q + 6, top + 13, 18, 30, GLASS[0]); a.rect(q + 6, top + 13, 18, 1, r[5]); a.line(q + 9, top + 39, q + 20, top + 17, GLASS[1])
        a.rect(q + 5, 78, 20, 32, r[3]); a.rect(q + 5, 78, 20, 1, r[2]); a.rect(q + 22, 66, 3, 7, BRASS[4]); a.rect(q - 4, 46, 2, 44, BRASS[3]); a.rect(q + 32, 46, 2, 44, BRASS[3])
    a.rect(x0 + 54, 26, x1 - x0 - 108, 36, r[0])
    for k in range(5):
        q = x0 + 57 + k * 30; a.rect(q, 29, 26, 30, BRASS[4]); a.rect(q, 29, 26, 9, PAPER[5]); a.rect(q + 12, 29, 2, 30, r[1])
        if k in (1, 3): a.rect(q + 3, 44, 7, 15, BRASS[1]); a.rect(q + 16, 47, 8, 12, BRASS[1])  # Sacks and boxes against the light
        else: a.rect(q + 2, 51, 22, 2, BRASS[1]); a.rect(q + 5, 44, 5, 7, BRASS[2]); a.rect(q + 16, 46, 6, 5, BRASS[2])
    a.rect(x0 + 48, 70, x1 - x0 - 96, 14, OXIDE[3]); a.rect(x0 + 48, 70, x1 - x0 - 96, 1, OXIDE[5]); stencil(a, w // 2 - 38, 69, "NIGHT MAIL 27", PAPER[4], 14)
    underframe(a, x0, x1 - x0, r); coupler(a, x0, -1); coupler(a, x1, 1)
    a.outline("050908"); a.save("stock_mail"); return a


def tank_car():
    """The tank car: one long drum in four flat tones, held by straps, with a grating to run on right on top of it."""
    w = 304; a = Art(w, 200); r = SLATE; x0, x1 = SIDE, w - SIDE; m = w // 2; top, foot = 8, 114
    for y in range(top, foot):
        t = (y - top) / (foot - top); e = round(26 * (1 - (1 - (2 * t - 1) ** 2) ** .5)); a.rect(x0 + e, y, x1 - x0 - 2 * e, 1, r[4] if t < .16 else r[3] if t < .56 else r[2] if t < .84 else r[1])
    a.rect(x0 + 30, 23, x1 - x0 - 60, 2, r[5])
    for q in (x0 + 34, m - 50, m + 46, x1 - 38): a.rect(q, top, 5, foot - top, r[1]); a.rect(q, top, 1, foot - top, r[5])
    a.rect(x0 + 12, 52, x1 - x0 - 24, 16, BRASS[2]); a.rect(x0 + 12, 52, x1 - x0 - 24, 1, BRASS[4]); a.rect(x0 + 12, 67, x1 - x0 - 24, 1, BRASS[1]); stencil(a, m - 38, 52, "INK 40 000 L", INK, 15)
    for q in (x0 + 72, x1 - 78): a.rect(q, 68, 3, 26, r[1]); a.rect(q, 94, 3, 6, r[0])  # It has run down the side
    a.rect(x0 - 5, 0, x1 - x0 + 10, 2, PAPER[4]); a.rect(x0 - 5, 2, x1 - x0 + 10, 5, LEAD[2]); a.rect(x0 - 5, 7, x1 - x0 + 10, 1, LEAD[0])
    for q in range(x0 - 2, x1 + 3, 7): a.rect(q, 3, 3, 3, LEAD[4])
    for q in (x0 + 2, x1 - 5): a.rect(q, 7, 3, FOOT - 19, LEAD[3]); a.rect(q, 7, 1, FOOT - 19, LEAD[5])  # The grating stands on these at the ends
    rungs(a, m - 8, 74, FOOT - 12, r)
    for q in (x0 + 44, x1 - 74): a.poly([(q - 8, FOOT - 12), (q, 104), (q + 30, 104), (q + 38, FOOT - 12)], r[2]); a.rect(q, 104, 30, 1, r[4])
    underframe(a, x0, x1 - x0, r); coupler(a, x0, -1); coupler(a, x1, 1)
    a.outline("050908"); a.save("stock_tank"); return a


def flat_car():
    """One long container, locked down on a low frame. Its own top is the roof."""
    w = 352; a = Art(w, 200); r = OXIDE; x0, x1 = SIDE, w - SIDE; top, foot = 8, 110
    a.rect(x0, top, x1 - x0, foot - top, r[3])
    for q in range(x0 + 14, x1 - 16, 12): a.rect(q, top + 6, 5, foot - top - 12, r[2]); a.rect(q + 5, top + 6, 1, foot - top - 12, r[4])
    a.rect(x0, top, x1 - x0, 6, r[4]); a.rect(x0, foot - 7, x1 - x0, 7, r[2]); a.rect(x0, foot - 7, x1 - x0, 1, r[4])
    for q in (x0, x1 - 10): a.rect(q, top, 10, foot - top, r[4]); a.rect(q + (9 if q == x0 else 0), top, 1, foot - top, r[1])
    for q in (x0, x1 - 12):
        for y in (top, foot - 10): a.rect(q, y, 12, 10, LEAD[3]); a.rect(q, y, 12, 1, LEAD[5]); a.rect(q + 4, y + 3, 4, 4, INK)
    a.rect(x0 + 40, 30, 128, 42, r[1]); stencil(a, x0 + 48, 29, "FILES A - L", r[5], 27); a.rect(x0 + 48, 63, 60, 2, r[4])
    a.rect(x1 - 78, 32, 44, 30, PAPER[1]); a.rect(x1 - 77, 33, 42, 28, PAPER[3])  # Its papers, behind a wire
    for y, q in ((38, 30), (43, 20), (48, 34), (53, 16)): a.rect(x1 - 72, y, q, 2, INK)
    a.rect(x0 - 5, 0, x1 - x0 + 10, 2, PAPER[4]); a.rect(x0 - 5, 2, x1 - x0 + 10, 5, r[4]); a.rect(x0 - 5, 7, x1 - x0 + 10, 1, r[0])
    a.rect(x0 - 3, foot, x1 - x0 + 6, 12, SLATE[2]); a.rect(x0 - 3, foot, x1 - x0 + 6, 1, SLATE[5])
    for q in range(x0 + 8, x1 - 12, 46): a.rect(q, foot + 3, 26, 6, SLATE[0])
    underframe(a, x0, x1 - x0, SLATE); coupler(a, x0, -1); coupler(a, x1, 1)
    a.outline("050908"); a.save("stock_flat"); return a


def hopper_car():
    """The hopper: straight above, sloping to three chutes below, with a row of flat hatches for a roof."""
    w = 272; a = Art(w, 200); r = MOSS; x0, x1 = SIDE, w - SIDE; m = w // 2
    for q in (x0, x1 - 5): a.rect(q, 60, 5, FOOT - 72, LEAD[2]); a.rect(q, 60, 1, FOOT - 72, LEAD[4])  # End posts, with air behind them
    a.line(x0 + 4, FOOT - 14, x0 + 26, 82, LEAD[3]); a.line(x1 - 5, FOOT - 14, x1 - 27, 82, LEAD[3])
    shape = [(x0, 10), (x1, 10), (x1, 66), (x1 - 46, FOOT - 11), (x0 + 46, FOOT - 11), (x0, 66)]; a.poly(shape, r[3]); a.poly([(x0, 66), (x1, 66), (x1 - 46, FOOT - 11), (x0 + 46, FOOT - 11)], r[2]); a.rect(x0, 65, x1 - x0, 2, r[4])
    for k in range(7):
        q = x0 + 10 + k * 36; low = 74 if k in (0, 6) else FOOT - 12; a.rect(q, 12, 6, low - 12, r[4]); a.rect(q + 6, 12, 2, low - 12, r[1]); a.rect(q, 12, 1, low - 12, r[5])
    a.rect(m - 42, 28, 84, 24, r[1]); stencil(a, m - 36, 29, "PULP 0912", r[5], 18)
    a.rect(x0 - 5, 0, x1 - x0 + 10, 2, PAPER[4]); a.rect(x0 - 5, 2, x1 - x0 + 10, 7, r[4]); a.rect(x0 - 5, 9, x1 - x0 + 10, 2, r[0])
    for q in range(x0 + 2, x1 - 20, 40): a.rect(q + 36, 2, 3, 7, r[1]); a.rect(q + 14, 4, 10, 3, BRASS[3])  # Hatches and their catches
    for q in (m - 50, m, m + 50): a.poly([(q - 20, FOOT), (q + 20, FOOT), (q + 9, FOOT + 15), (q - 9, FOOT + 15)], r[2]); a.rect(q - 10, FOOT + 14, 20, 3, LEAD[4])
    a.rect(x0, FOOT - 12, x1 - x0, 12, r[1]); a.rect(x0, FOOT - 12, x1 - x0, 1, r[4]); a.rect(x0, FOOT - 1, x1 - x0, 1, r[0])
    for q in range(x0 + 6, x1 - 4, 14): a.rect(q, FOOT - 8, 2, 2, r[3])
    coupler(a, x0, -1); coupler(a, x1, 1); a.outline("050908"); a.save("stock_hopper"); return a


def engine():
    """The engine at the head of the freight: a long hood with louvres, a cab with a raked front, a plough."""
    w = 480; a = Art(w, 200); r = COACH; x0, x1 = SIDE, 456
    a.poly([(x0, 8), (440, 8), (452, 22), (468, 70), (468, FOOT - 12), (x0, FOOT - 12)], r[3]); a.rect(x0, 86, 452, FOOT - 98, r[2])
    a.rect(x0 - 5, 0, w - x0 + 5, 2, PAPER[4]); a.rect(x0 - 5, 2, w - x0 + 5, 6, r[4]); a.rect(x0 - 5, 8, w - x0 + 5, 2, r[0])  # It shades the pane, and can be run on to the edge
    for q in (x0 + 26, x0 + 118, x0 + 210): a.rect(q, 3, 54, 5, LEAD[1]); [a.rect(q + k, 3, 2, 5, LEAD[4]) for k in range(3, 52, 6)]  # Fans, flush with the roof
    for q in range(x0 + 12, 320, 38):  # Doors, and louvres in them
        a.rect(q, 18, 34, 62, r[2]); a.rect(q, 18, 34, 1, r[4]); a.rect(q + 33, 18, 1, 62, r[4]); a.rect(q + 27, 46, 4, 8, BRASS[3])
        for y in range(24, 74, 7): a.rect(q + 4, y, 20, 3, r[1]); a.rect(q + 4, y + 3, 20, 1, r[4])
    a.rect(338, 10, 3, 76, r[1]); a.rect(348, 18, 28, 90, r[4]); a.rect(350, 20, 24, 86, r[2]); a.rect(354, 25, 16, 26, GLASS[0]); a.line(356, 48, 367, 28, GLASS[1]); a.rect(368, 66, 4, 9, BRASS[4])  # Cab door
    a.poly([(386, 22), (443, 22), (456, 58), (386, 58)], INK); a.poly([(389, 25), (441, 25), (452, 55), (389, 55)], GLASS[0]); a.line(396, 53, 418, 27, GLASS[1]); a.line(401, 53, 423, 27, GLASS[2])
    a.rect(386, 59, 71, 2, r[5]); stencil(a, 398, 62, "5", BRASS[4], 28)
    a.rect(450, 74, 18, 24, LEAD[1]); a.rect(455, 77, 13, 18, BRASS[5]); a.rect(455, 85, 13, 2, LEAD[1])  # Headlamp
    for y in range(FOOT - 22, FOOT - 12):  # Warning band along the sill
        for x in range(x0, 468): a.dot(x, y, BRASS[3] if (x + y) // 10 % 2 else "0b0f0d")
    a.rect(x0, FOOT - 23, 452, 1, r[5]); a.rect(x0, FOOT - 12, 452, 12, r[1]); a.rect(x0, FOOT - 1, 452, 1, r[0])
    a.poly([(440, FOOT), (468, FOOT), (479, 170), (432, 170)], LEAD[2]); a.line(468, FOOT, 478, 169, LEAD[5])
    for q in range(444, 472, 8): a.rect(q, FOOT + 4, 2, 32, LEAD[1])
    a.rect(176, FOOT, 118, 28, LEAD[1]); a.rect(176, FOOT, 118, 1, LEAD[4]); a.rect(182, FOOT + 6, 106, 16, LEAD[2]); a.rect(280, FOOT + 9, 5, 10, BRASS[3])  # Fuel tank
    coupler(a, x0, -1); a.outline("050908"); a.save("stock_engine"); return a


def plate():
    """What lies from roof to roof over a coupling: 60x14, a steel plate hinged at the left."""
    a = Art(60, 14); a.rect(0, 0, 60, 2, PAPER[4]); a.rect(0, 2, 60, 4, LEAD[3]); a.rect(0, 5, 60, 1, LEAD[1])
    for q in range(6, 56, 8): a.rect(q, 3, 4, 1, LEAD[5])
    for q in (3, 51): a.rect(q, 2, 6, 10, LEAD[2]); a.rect(q, 2, 1, 10, LEAD[4]); a.rect(q + 2, 7, 2, 2, BRASS[3])
    a.outline("050908"); a.save("plate"); return a


def bogie():
    """Side frame of a bogie, 104x40: two axle boxes, a nest of springs, brake blocks."""
    a = Art(104, 40)
    a.poly([(2, 12), (24, 8), (38, 2), (66, 2), (80, 8), (102, 12), (102, 22), (82, 22), (68, 32), (36, 32), (22, 22), (2, 22)], LEAD[2])
    a.line(24, 8, 38, 2, LEAD[4]); a.rect(38, 2, 28, 1, LEAD[5]); a.line(66, 2, 80, 8, LEAD[5]); a.line(80, 8, 101, 12, LEAD[5]); a.line(2, 12, 24, 8, LEAD[4])
    a.poly([(28, 12), (36, 8), (36, 24), (28, 18)], INK); a.poly([(76, 12), (68, 8), (68, 24), (76, 18)], INK); a.rect(40, 9, 24, 19, INK)
    for x in (42, 50, 58):
        for y in range(10, 27, 3): a.rect(x, y, 5, 2, BRASS[3 if y % 2 else 2])
    for x in (18, 86): a.rect(x - 8, 10, 16, 14, LEAD[1]); a.rect(x - 8, 10, 16, 1, LEAD[5]); a.rect(x - 4, 14, 8, 6, BRASS[2]); a.rect(x - 4, 14, 8, 1, BRASS[4])
    a.rect(36, 33, 32, 2, LEAD[3]); a.outline("050908"); a.save("bogie"); return a


def wheel():
    """Four steps of a turning wheel, 40x40 each: a bright rim and six holes."""
    a = Art(160, 40)
    for k in range(4):
        cx = 20 + k * 40; a.disc(cx, 20, 19.4, [LEAD[0]] * 6); a.disc(cx, 20, 18.4, [LEAD[4]] * 6); a.disc(cx, 20, 16.2, [LEAD[1]] * 6); a.disc(cx, 20, 14.6, [LEAD[2]] * 6)
        for h in range(6): t = h * pi / 3 + k * pi / 12; a.disc(cx + 9.4 * cos(t), 20 + 9.4 * sin(t), 2.9, [LEAD[0]] * 6)
        a.disc(cx, 20, 4.4, [LEAD[4]] * 6); a.disc(cx, 20, 2.4, [BRASS[2]] * 6)
    a.save("wheel"); return a


def car():
    """One whole short box car with its wheels, for the second track: 220 wide, three to TRACK_LENGTH.
    Half a plate at each end, so that there is something underfoot all the way."""
    w = 220; a = Art(w, 200, True); r = COACH
    body = box_car(w, r, "ARC 07", door=58, name="stock_short").im; a.im.alpha_composite(body); a.p = a.im.load()
    wheels, frame = (Image.open(artkit.district("archive") / f"{n}.png").convert("RGBA") for n in ("wheel", "bogie")); a.p = a.im.load()
    a.rect(0, 180, w, 3, LEAD[4]); a.rect(0, 182, w, 2, LEAD[2]); a.rect(0, 184, w, 16, "050908")
    for x in range(4, w, 24): a.rect(x, 185, 14, 6, "1b1510"); a.rect(x, 185, 14, 1, "3a2a1c")
    small = frame.crop((10, 0, 94, 40))
    for x in (0, w - 17): a.rect(x, 0, 17, 2, PAPER[4]); a.rect(x, 2, 17, 4, LEAD[3]); a.rect(x, 6, 17, 1, LEAD[0])
    for x in (14, 122):
        for q in (x + 8, x + 76 - 32): a.im.alpha_composite(wheels.crop((0, 0, 40, 40)), (q - 4, 141))
        a.im.alpha_composite(small, (x, 137))
    a.p = a.im.load(); a.save("car"); return a


def stock():
    plate(); bogie(); wheel(); box_car(320, COACH, "ARC 0451", name="stock_box"); mail_car(); tank_car(); flat_car(); hopper_car(); engine(); return car()


# --- Inside the black file ----------------------------------------------------
# Its own three layers, drawn at half size, the page that is run on, and what falls there.

VOID = ["07070a", "0d0c11", "15131a", "1f1c24", "2b2730", "3a353d"]
SHEET = ["141216", "211e20", "302b2a", "443d37", "615746", "8d8063"]


def typed(a, x, y, w, foot, ink, bar, rng, step=7, bars=.22, tall=2):
    """Lines of typing. Some words are only a bar now."""
    while y < foot:
        q = x; end = x + w - (rng.randrange(0, max(1, w // 2)) if rng.random() < .3 else 0)
        while q < end - 4:
            k = min(end - q, rng.randrange(5, 19))
            if rng.random() < bars: k = min(end - q, k + 8); a.rect(q, y - 2, k, tall + 4, bar)
            else:
                for i in range(int(q), int(q + k)):
                    if (i * 7 + y) % 5: a.rect(i, y, 1, tall, ink)
            q += k + 4
        y += step


def torn(a, x, y, w, c, light, rng, down=False, deep=5):
    """A torn edge along the top (or the foot) of a sheet."""
    h = rng.randrange(1, deep)
    for k in range(w):
        if rng.random() < .55: h = max(0, min(deep, h + rng.choice((-1, 1))))
        a.rect(x + k, y if down else y - h, 1, h + 1, c); a.dot(x + k, y + h if down else y - h, light)


def file_far():
    a = Art(640, 270, True); rng = random.Random(51)
    for y in range(270):
        for x in range(640): a.dot(x, y, VOID[2 if y + BAYER[y % 4][x % 4] * 2 < 120 else 1])
    for x, y, w, h, c in ((10, 30, 120, 240, 2), (150, 62, 92, 208, 3), (262, 12, 132, 258, 2), (412, 48, 100, 222, 3), (528, 24, 96, 246, 2)):
        tone = VOID[c + 1]; a.rect(x, y, w, h, tone); torn(a, x, y, w, tone, VOID[5], rng); a.rect(x + w - 1, y, 1, h, VOID[4]); a.rect(x - 3, y + 4, 3, h, VOID[0])
        a.rect(x + 10, y + 12, w // 3, 4, VOID[c]); typed(a, x + 10, y + 26, w - 20, 262, VOID[c], VOID[0], rng, 9, .3, 2)
    for x, y, w, h in ((100, 96, 74, 174), (478, 108, 76, 162)):  # Carbon paper: blue-black, with the ghost of what was typed through it
        a.rect(x, y, w, h, "101629"); a.rect(x, y, w, 1, "2c3a63"); a.rect(x + w - 1, y, 1, h, "202b4c"); a.poly([(x, y), (x + 12, y), (x, y + 12)], VOID[1]); a.line(x, y + 12, x + 12, y, "3a4a78")
        typed(a, x + 8, y + 22, w - 16, 262, "1a2340", "0a0e1c", rng, 9, .18, 2)
    a.save("file_far"); return a


def bulldog(a, x, y, s=1):
    """A black spring clip that holds a stack of pages."""
    a.poly([(x - 9 * s, y), (x + 9 * s, y), (x + 12 * s, y + 9 * s), (x - 12 * s, y + 9 * s)], "0b0a0e"); a.line(x - 9 * s, y, x + 9 * s, y, "57515c"); a.line(x + 9 * s, y, x + 12 * s, y + 9 * s, "3a353d")
    for d in (-1, 1): a.line(x + d * 6 * s, y, x + d * 3 * s, y - 9 * s, "6d6672"); a.line(x + d * 3 * s, y - 9 * s, x, y - 9 * s, "8c8490")


def paper_clip(a, x, y, h, c="77717d"):
    a.rect(x, y, 1, h, c); a.rect(x + 5, y, 1, h - 3, c); a.rect(x, y, 6, 1, c); a.rect(x + 2, y + 3, 1, h - 1, c); a.rect(x, y + h, 3, 1, c); a.rect(x + 2, y + 3, 3, 1, c)


def file_mid():
    """Pages as tall as houses. Bars of ink lie across them as beams, from one to the next."""
    a = Art(640, 270, True); rng = random.Random(77)
    pages = [(8, 60, 84), (112, 26, 74), (204, 84, 60), (282, 40, 96), (398, 72, 66), (484, 18, 70), (572, 66, 58)]
    for i, (x, top, w) in enumerate(pages):
        c = SHEET[2 if i % 2 else 3]; lit = SHEET[5]
        a.rect(x + 4, top - 5, w - 2, 275 - top, SHEET[1]); torn(a, x + 4, top - 5, w - 2, SHEET[1], SHEET[3], rng, deep=3)  # The page behind it
        a.rect(x, top, w, 270 - top, c); torn(a, x, top, w, c, lit, rng); a.rect(x + w - 1, top, 1, 270 - top, SHEET[4]); a.rect(x, top, 1, 270 - top, SHEET[1])
        for y in (top + 62, top + 124): a.rect(x + 1, y, w - 2, 1, SHEET[1]); a.rect(x + 1, y + 1, w - 2, 1, SHEET[4])  # Folded twice
        a.rect(x + 7, top + 10, w // 2, 5, SHEET[1]); a.rect(x + w - 19, top + 8, 12, 14, SHEET[1]); a.rect(x + w - 18, top + 9, 10, 12, SHEET[4]); a.rect(x + w - 18, top + 12, 10, 5, VOID[0])  # A photograph, struck out
        typed(a, x + 7, top + 28, w - 14, 262, SHEET[1], VOID[0], rng, 8, .26, 2)
    for x, y, w in ((84, 128, 40), (178, 104, 38), (256, 150, 40), (368, 118, 44), (456, 138, 42), (546, 96, 40), (622, 146, 36)):  # Beams
        a.rect(x, y, w, 10, VOID[0]); a.rect(x, y, w, 1, SHEET[3]); a.rect(x + 4, y + 10, w - 8, 2, VOID[1])
    for x, y in ((50, 56), (330, 36), (430, 68), (600, 62)): bulldog(a, x, y - 4)
    for x, y in ((130, 20), (226, 78), (520, 12)): paper_clip(a, x, y, 18)
    for (x0, y0), (x1, y1), d in (((76, 74), (124, 44), 9), ((172, 48), (216, 100), 7), ((250, 98), (300, 58), 10), ((362, 60), (410, 90), 8), ((548, 40), (580, 82), 6)):  # Red thread from pin to pin
        a.sag(x0, y0, x1, y1, d, "8a2338")
        for x, y in ((x0, y0), (x1, y1)): a.rect(x - 1, y - 1, 3, 3, "c43a55"); a.dot(x + 1, y - 1, "ff9fae")
    for y in range(150, 270):  # Dark where the runner is
        for x in range(640):
            if a.p[x, y][3]: a.dot(x, y, VOID[0], min(215, (y - 150) * 4))
    a.save("file_mid"); return a


def file_near():
    """Stacks of paper seen from their edges, and torn sheets that hang in from above."""
    a = Art(640, 270, True); rng = random.Random(90)
    for x, top, w in ((0, 214, 96), (118, 196, 70), (210, 222, 104), (344, 202, 82), (448, 218, 90), (560, 192, 64)):
        for y in range(top, 270, 3):
            o = rng.choice((0, 0, 1, 2, 3)); c = VOID[rng.choice((1, 2, 2))]; a.rect(x + o, y, w - o - rng.choice((0, 1, 3)), 2, c); a.rect(x + o, y, w - o - 3, 1, tint(c, SHEET[4], .16)); a.rect(x + o, y + 2, w - o, 1, VOID[0])
        a.rect(x - 1, top - 1, w + 1, 1, SHEET[2])
        if w > 80: a.rect(x + w // 3, top - 1, 5, 271 - top, "260c14"); a.rect(x + w // 3 + 4, top - 1, 1, 271 - top, "3e1420")  # Tied with tape
        else: paper_clip(a, x + 12, top - 6, 16, "37323b")
    for x, w, h in ((30, 118, 22), (236, 84, 30), (380, 132, 18), (574, 58, 27)):  # Roofs of paper
        a.rect(x, 0, w, h, SHEET[1]); torn(a, x, h, w, SHEET[1], SHEET[4], rng, True, 6); typed(a, x + 6, 5, w - 12, h - 2, VOID[2], VOID[0], rng, 7, .3, 2)
    a.save("file_near"); return a


def file_roof():
    """The page that is run on, 192x200: a torn edge, typing, and the pages below it."""
    a = Art(192, 200, True); rng = random.Random(33)
    a.rect(0, 0, 192, 200, SHEET[1]); a.rect(0, 0, 192, 3, PAPER[5]); a.rect(0, 3, 192, 3, PAPER[2])
    for y0, c in ((6, SHEET[2]), (72, SHEET[1]), (132, VOID[2])):
        a.rect(0, y0, 192, 200 - y0, c)
        if y0 > 6:
            h = 2
            for x in range(192): h = max(0, min(5, h + rng.choice((-1, 0, 1)))) if x < 186 else max(2, h - 1); a.rect(x, y0 - h, 1, h, c); a.dot(x, y0 - h, tint(c, SHEET[5], .5)); a.rect(x, y0 - h - 3, 1, 3, VOID[0])
    typed(a, 8, 20, 178, 62, SHEET[4], VOID[0], rng, 14, .34, 4); typed(a, 8, 88, 178, 124, SHEET[3], VOID[0], rng, 14, .4, 4); typed(a, 8, 146, 178, 196, VOID[4], VOID[0], rng, 14, .4, 4)
    a.save("file_roof"); return a


def file_stamp():
    """The stamp that comes down in the distance, 96x120, dark but for its pad."""
    a = Art(96, 120); K = VOID
    a.rect(42, 0, 12, 30, K[2]); a.rect(53, 0, 1, 30, K[5]); a.poly([(32, 30), (64, 30), (68, 44), (62, 58), (34, 58), (28, 44)], K[3]); a.line(64, 30, 68, 44, "57515c"); a.rect(32, 30, 32, 1, "57515c")
    a.poly([(38, 58), (58, 58), (64, 78), (32, 78)], K[2]); a.poly([(20, 78), (76, 78), (92, 92), (4, 92)], K[3]); a.rect(20, 78, 56, 1, "57515c"); a.rect(2, 92, 92, 18, K[2]); a.rect(2, 92, 92, 1, K[5]); a.hexagon(48, 101, 6, "8a2338", K[0])
    a.rect(2, 110, 92, 6, "5e1a2b"); a.rect(2, 110, 92, 1, "a83049"); a.outline("050508"); a.save("file_stamp"); return a


def spring_clip():
    """The pad inside the file, 150x64: a page bent over a clip. Its surface is at row 12."""
    a = Art(150, 64); rng = random.Random(4)
    a.poly([(8, 63), (142, 63), (132, 50), (18, 50)], "1a171d"); a.rect(18, 50, 114, 1, "8c8490")
    for cx in (34, 75, 116):
        for k in range(6): y = 26 + k * 4; a.line(cx - 9, y + 2, cx + 9, y, VOID[0]); a.line(cx - 9, y + 1, cx + 9, y - 1, "b6aeb8" if k % 2 else "7f7885")
    a.rect(1, 14, 148, 11, PAPER[3]); a.rect(1, 24, 148, 2, PAPER[1]); a.rect(1, 18, 148, 1, PAPER[2]); a.rect(1, 21, 148, 1, PAPER[2])
    for x in (16, 124): a.rect(x, 12, 10, 14, "c43a55"); a.rect(x + 9, 12, 1, 14, "ff9fae")
    a.outline(); a.rect(1, 12, 148, 2, "fffbe6"); a.save("file_pad"); return a


def black_file(): file_far(); file_mid(); file_near(); file_roof(); file_stamp(); return spring_clip()


# --- What REDACTOR prints -----------------------------------------------------

def web():
    """The paper it lays along the roof, 96x14, typed all over."""
    a = Art(96, 14, True); rng = random.Random(8)
    a.rect(0, 0, 96, 14, PAPER[3]); a.rect(0, 0, 96, 2, PAPER[5]); a.rect(0, 12, 96, 2, PAPER[1])
    for x in range(4, 96, 12): a.rect(x, 9, 4, 2, PAPER[1])  # Feed holes
    for x, w in ((6, 14), (24, 8), (38, 20), (64, 10), (78, 12)): a.rect(x, 4, w, 3, INK)
    a.save("web"); return a


def slug():
    """A bar of ink that stands up from the paper, 44x34. Jumped like every low thing."""
    a = Art(44, 34); K = ["07060b", "12101a", "211d2d", "383247", "5f5875", "a49bb8"]
    a.rect(1, 5, 42, 28, K[2]); a.rect(1, 5, 42, 2, K[5]); a.rect(42, 5, 1, 28, K[4]); a.rect(1, 29, 42, 4, ALARM[2]); a.rect(1, 29, 42, 1, ALARM[4])
    for x in range(5, 40, 9): a.rect(x, 0, 6, 6, K[3]); a.rect(x, 0, 6, 2, ALARM[4])
    a.rect(6, 12, 32, 5, K[0]); a.rect(6, 21, 22, 4, K[0]); a.outline(); a.save("slug"); return a


def banner():
    """The same ink hung on two cords, 60x150: its foot leaves room for a slide."""
    a = Art(60, 150); K = ["07060b", "12101a", "211d2d", "383247", "5f5875", "a49bb8"]
    for x in (12, 46): a.rect(x, 0, 2, 74, PAPER[2]); a.rect(x + 1, 0, 1, 74, PAPER[4])
    a.rect(1, 72, 58, 76, K[2]); a.rect(1, 72, 58, 2, K[5]); a.rect(58, 72, 1, 76, K[4])
    for y, w in ((80, 44), (92, 36), (104, 46), (116, 28), (128, 40)): a.rect(7, y, w, 6, K[0])
    a.rect(1, 141, 58, 5, ALARM[2]); a.rect(1, 141, 58, 1, ALARM[4])
    for x in range(4, 58, 9): a.rect(x, 146, 5, 3, ALARM[3])
    a.outline(); a.save("banner"); return a


def fold():
    """A fold the press did not iron flat: up, and trodden down. 150x26 each, one below the other."""
    a = Art(150, 52)
    a.poly([(2, 25), (56, 4), (75, 0), (75, 25)], PAPER[3]); a.poly([(75, 0), (94, 4), (148, 25), (75, 25)], PAPER[4]); a.line(2, 24, 56, 4, PAPER[5]); a.line(56, 4, 75, 0, PAPER[5]); a.line(75, 0, 94, 4, "ffffff"); a.line(94, 4, 147, 24, "ffffff")
    a.rect(75, 2, 1, 23, PAPER[1])
    for x in range(18, 134, 9):
        if (x // 9) % 4: a.rect(x, round(26 - (1 - abs(x - 75) / 73) * 13), 6, 3, INK)
    a.poly([(2, 51), (30, 45), (58, 49), (75, 44), (96, 49), (122, 44), (148, 51)], PAPER[3])
    for x, y in ((30, 45), (75, 44), (122, 44)): a.line(x - 10, y + 3, x, y, PAPER[5]); a.line(x, y, x + 9, y + 4, PAPER[1])
    a.save("fold"); return a


def wad():
    """The crumpled paper that runs back into the press, 40x36, four steps of a tumble."""
    a = Art(160, 36)
    for k in range(4):
        rng = random.Random(20 + k); cx = 20 + k * 40; pts = [(cx + (15 + rng.uniform(-3, 3)) * cos(t * pi / 5 + k * .4), 19 + (14 + rng.uniform(-3, 2)) * sin(t * pi / 5 + k * .4)) for t in range(10)]
        a.poly(pts, PAPER[3]); x, y = cx + rng.randrange(-4, 5), 17 + rng.randrange(-3, 4)
        for i in range(0, 10, 2): a.line(x, y, pts[i][0], pts[i][1], PAPER[1] if i % 4 else PAPER[2])
        a.poly([(x, y), pts[7], pts[8]], PAPER[5]); a.rect(x - 6, y + 4, 7, 2, INK)
    a.outline(); a.save("wad"); return a


def printing(): web(); slug(); banner(); fold(); return wad()


# --- The wall across a closed track -----------------------------------------

LACQUER = ["1c0a10", "3a131b", "5e2025", "873430", "b45541", "e08d62"]


def crank(a, cx, cy, turn, loose=False):
    """The three-armed wheel that rolls a file wall along its rails."""
    a.disc(cx, cy, 13, [INK] * 6); a.disc(cx, cy, 11.6, BRASS, 1, 4); a.disc(cx, cy, 8.6, [LACQUER[0]] * 6)
    for k in range(3):
        t = radians(turn + k * 120); x, y = cx + cos(t) * 9, cy + sin(t) * 9
        for d in (0, 1): a.line(cx + d, cy, round(x) + d, round(y), BRASS[4 if d else 2])
    a.disc(cx, cy, 3.4, LEAD, 1, 5); a.dot(cx, cy - 1, PAPER[5])
    t = radians(turn - 60); x, y = round(cx + cos(t) * 11), round(cy + sin(t) * 11)
    if not loose: a.disc(x, y, 3.2, [INK] * 6); a.disc(x, y, 2.4, PAPER, 2, 5)


def drawer(a, x, y, w, h, out=0):
    """A steel drawer with a brass pull and a name struck out. `out` pixels open."""
    a.rect(x - 1, y - 1, w + 2, h + 2, LACQUER[0]); a.box(x, y, w, h, LACQUER, 2)
    if out:  # Hanging open towards the runner, its files thrown up.
        a.rect(x, y, w, h, "0b0608")
        for k, (d, tall) in enumerate(((1, 7), (5, 10), (10, 6), (15, 9), (20, 5))):
            if d + 3 < w: a.rect(x - out + d, y - tall + 4, 4, tall + 2, PAPER[3 + k % 2]); a.rect(x - out + d, y - tall + 4, 4, 1, PAPER[5]); a.rect(x - out + d + 3, y - tall + 4, 1, tall + 2, PAPER[2])
        a.box(x - out, y + 5, w, h - 3, LACQUER, 3)
        a.rect(x - out - 1, y + 5, 1, h - 3, INK); a.rect(x - out, y + h + 2, w, 1, INK); x -= out; y += 4
    a.rect(x + 4, y + 3, 13, 5, INK); a.rect(x + 5, y + 4, 11, 3, PAPER[4]); a.rect(x + 6, y + 5, 8, 1, INK)
    a.rect(x + 20, y + h - 6, 8, 3, BRASS[1]); a.rect(x + 20, y + h - 6, 8, 1, BRASS[5])


def loose_papers(a, places):
    for x, y in places: a.poly([(x, y), (x + 8, y + 2), (x + 7, y + 10), (x - 1, y + 8)], PAPER[5]); a.line(x + 1, y + 3, x + 5, y + 4, PAPER[2]); a.line(x + 1, y + 6, x + 4, y + 7, PAPER[2])


def wall(tall, name):
    """A rolling file wall, shut across the track and locked by The H.E.X.A. 64 wide; the 40 in
    the middle are what the runner hits. Three frames of its lamp, then one after a hit.
    The low one is clamped to the track above it, so its only light is the mark."""
    low = tall < 150; head = 10 if low else 16; strip = Image.new("RGBA", (64 * 4, tall + head))
    for frame in range(4):
        a = Art(64, tall + head); hit = frame == 3; top, foot = head, tall + head; on = (.35, .7, 1.0, 0)[frame]
        # Rails and buffers it runs on.
        a.rect(2, foot - 5, 60, 5, LEAD[1]); a.rect(2, foot - 5, 60, 1, LEAD[4]); a.rect(2, foot - 1, 60, 1, INK)
        for x in (3, 55): a.box(x, foot - 13, 6, 9, LEAD, 2); a.rect(x + 1, foot - 11, 4, 2, BRASS[3])
        for x in (19, 44): a.disc(x, foot - 7, 5, [INK] * 6); a.disc(x, foot - 7, 3.8, LEAD, 1, 5)
        # The case, with a cornice and a plinth.
        a.box(12, top + 4, 40, tall - 13, LACQUER, 2)
        a.rect(50, top + 4, 2, tall - 13, LACQUER[4]); a.rect(12, top + 4, 1, tall - 13, LACQUER[0])
        a.box(10, top, 44, 6, BRASS, 2); a.rect(10, top + 6, 44, 1, INK); a.box(10, foot - 14, 44, 5, BRASS, 2); a.rect(10, foot - 9, 44, 1, INK)
        # Warning bands down the edge that faces the runner.
        for y in range(top + 7, foot - 14):
            for x in range(13, 20): a.dot(x, y, (ALARM[3] if x < 19 else ALARM[4]) if (y + x) // 7 % 2 == 0 else "1a0b13")
        a.rect(20, top + 7, 1, tall - 21, INK)
        # Drawers from the top down, the wheel low where a hand would reach it.
        wheel = foot - 36; y = top + 9; row = 0
        while y + 15 < wheel - 15:
            drawer(a, 22, y, 28, 15, 9 if hit and row % 3 == 1 else 0); y += 17; row += 1
        a.rect(22, y, 28, foot - 16 - y, LACQUER[1]); a.rect(22, y, 28, 1, LACQUER[0]); a.rect(49, y, 1, foot - 16 - y, LACQUER[3])
        crank(a, 36, wheel, -64 if hit else 30, hit)
        # Sealing tape right round it, with the mark of who shut it.
        band = top + 9 + 17 * (row // 2) + (12 if low else -4)
        if not hit:
            a.rect(11, band, 42, 8, INK); a.rect(11, band + 1, 42, 6, ALARM[2]); a.rect(11, band + 1, 42, 1, ALARM[4]); a.rect(11, band + 6, 42, 1, ALARM[1])
            a.hexagon(36, band + 4, 9, ALARM[4], ALARM[0]); a.hexagon(36, band + 4, 2 + frame, ALARM[3 + frame], ALARM[3 + frame])
        else:  # Torn: two ends hang down
            for x, d in ((11, 1), (45, -1)):
                for k in range(14): a.rect(x + (k // 5) * d, band + k, 7, 1, ALARM[2 if k % 4 else 1]); a.dot(x + (k // 5) * d, band + k, ALARM[4])
        if low:  # Clamps up to the track
            for x in (15, 41): a.box(x, 4, 8, head - 4, LEAD, 2); a.rect(x + 2, 6, 4, 2, BRASS[3]); a.rect(x + 2, 6, 4, 1, BRASS[5])
            if hit: loose_papers(a, ((2, 38), (1, 62), (4, 84)))
            a.outline(); strip.paste(a.im, (64 * frame, 0)); continue
        # The lamp on top.
        a.box(24, top - 4, 16, 4, LEAD, 3); a.disc(32, top - 8, 6.4, [INK] * 6); a.disc(32, top - 8, 5.2, ALARM if not hit else LEAD, 1 if hit else 2 if on < .5 else 3, 3 if hit else 4 if on < 1 else 5)
        if on >= 1: a.rect(30, top - 10, 4, 3, ALARM[5])
        for x in (25, 38): a.rect(x, top - 13, 1, 10, LEAD[4])
        a.rect(25, top - 14, 14, 1, LEAD[5])
        if hit: loose_papers(a, ((2, top + 24), (1, top + 60), (3, top + 104), (2, foot - 26)))
        a.outline(); strip.paste(a.im, (64 * frame, 0))
    out = artkit.district("archive"); out.mkdir(parents=True, exist_ok=True); strip.save(out / f"{name}.png"); return strip


def walls(): return wall(100, "wall_low"), wall(170, "wall_high")


# --- Things to jump, 48x53 --------------------------------------------------

def box_file(a, x, y, w, h, ramp, label=True):
    a.box(x, y, w, h, ramp, 3); a.box(x - 1, y, w + 2, 6, ramp, 4); a.rect(x, y + 6, w, 1, ramp[1])
    if label:
        m = x + w // 2; a.rect(m - 7, y + 10, 14, 7, ramp[1]); a.rect(m - 6, y + 11, 12, 5, PAPER[5]); a.rect(m - 4, y + 13, 7, 1, INK)
        if h > 22: a.rect(m - 4, y + 20, 8, 2, ramp[0]); a.rect(m - 4, y + 22, 8, 1, ramp[5])


def boxes():
    a = Art(48, 53)
    box_file(a, 2, 27, 44, 26, PAPER); a.rect(4, 47, 6, 1, PAPER[2]); a.rect(36, 40, 7, 1, PAPER[2])
    for x, h, r in ((10, 5, PAPER), (14, 8, GLASS), (19, 6, PAPER), (24, 9, RUST), (30, 7, PAPER), (35, 5, BRASS)): a.rect(x, 9 - h, 4, h + 2, r[3]); a.rect(x + 3, 9 - h, 1, h + 2, r[4]); a.rect(x, 9 - h, 4, 1, r[5])
    a.box(6, 7, 36, 20, RUST, 2); a.box(5, 7, 38, 4, RUST, 3); a.rect(6, 11, 36, 1, RUST[0]); a.rect(17, 14, 14, 8, RUST[0]); a.rect(18, 15, 12, 6, PAPER[4]); a.rect(20, 17, 7, 1, INK); a.rect(20, 19, 5, 1, INK)
    a.rect(6, 23, 36, 1, BRASS[4]); a.rect(6, 24, 36, 1, BRASS[1])
    a.outline(); a.save("boxes"); return a


def trolley():
    a = Art(48, 53); rng = random.Random(6)
    for y, lo, hi in ((23, 12, 18), (43, 11, 15)):  # Two rows of files
        a.rect(4, y - 17, 40, 17, INK); x = 5
        while x < 42:
            w = min(rng.choice((3, 4, 5)), 43 - x); h = rng.randrange(lo, hi); r = rng.choice((PAPER, RUST, GLASS, PAPER, BRASS, OAK))
            a.rect(x, y - h, w, h, r[2]); a.rect(x + w - 1, y - h, 1, h, r[4]); a.rect(x, y - h, w, 1, r[4]); a.rect(x, y - h + 3, w, 2, r[4 if r is not PAPER else 5]); x += w
    for y in (23, 43): a.rect(2, y, 44, 4, BRASS[2]); a.rect(2, y, 44, 1, BRASS[5]); a.rect(2, y + 3, 44, 1, BRASS[0])
    for x in (1, 43): a.rect(x, 3, 4, 44, BRASS[2]); a.rect(x + 3, 3, 1, 44, BRASS[4]); a.rect(x, 3, 1, 44, BRASS[1])
    a.disc(3, 3, 2.6, BRASS, 2, 5); a.disc(45, 3, 2.6, BRASS, 2, 5)
    for x in (8, 40): a.disc(x, 49, 4, [INK] * 6); a.disc(x, 49, 3.2, LEAD, 1, 4); a.dot(x, 48, BRASS[5])
    a.poly([(17, 7), (19, 0), (28, 1), (27, 7)], PAPER[4]); a.rect(20, 2, 6, 1, PAPER[1]); a.rect(20, 4, 5, 1, PAPER[1])
    a.outline(); a.save("trolley"); return a


def lamp():
    a = Art(48, 53)
    a.box(1, 28, 46, 5, OAK, 4); a.box(3, 33, 42, 20, OAK, 2)
    for x in (5, 25): a.rect(x, 35, 18, 9, OAK[0]); a.box(x + 1, 36, 16, 7, OAK, 3); a.rect(x + 7, 39, 4, 1, BRASS[5])
    a.rect(14, 45, 20, 8, INK); a.rect(3, 45, 1, 8, OAK[1])
    a.rect(20, 25, 14, 3, BRASS[3]); a.rect(20, 25, 14, 1, BRASS[5]); a.rect(26, 11, 3, 15, BRASS[2]); a.rect(28, 11, 1, 15, BRASS[5])
    for k in range(10):  # Green glass shade, light under it
        half = 9 + k + (k > 6); a.rect(27 - half, 2 + k, half * 2 + 1, 1, GLASS[2 if k < 3 else 3]); a.rect(27 + half - 8, 2 + k, 5, 1, GLASS[5 if k in (2, 3, 4) else 4]); a.rect(27 - half, 2 + k, 3, 1, GLASS[1])
    a.rect(8, 12, 39, 2, PAPER[5]); a.rect(24, 0, 7, 2, BRASS[4])
    for k in range(13):
        for x in range(27 - 13 - k // 2, 27 + 14 + k // 2):
            if 0 < x < 47 and a.p[x, 14 + k][3] == 0 and (x + k) % 2 == 0: a.dot(x, 14 + k, GLASS[4 if k < 5 else 3])
    for k, (x, w) in enumerate(((3, 14), (4, 13), (2, 14))): a.rect(x, 25 + k, w, 1, PAPER[(5, 3, 4)[k]])
    a.outline(); a.save("lamp"); return a


def stamp():
    """REDACTOR's stamp: a black block on a pink-red pad."""
    a = Art(48, 53); K = ["07060b", "12101a", "211d2d", "383247", "5f5875", "a49bb8"]
    a.disc(24, 9, 8.6, K, 1, 5); a.poly([(20, 15), (28, 15), (30, 27), (18, 27)], K[2]); a.line(28, 16, 30, 26, K[4]); a.rect(19, 16, 11, 2, BRASS[3]); a.rect(19, 16, 11, 1, BRASS[5])
    a.poly([(12, 26), (36, 26), (46, 36), (2, 36)], K[3]); a.rect(13, 26, 23, 1, K[5]); a.line(36, 27, 45, 35, K[4])
    a.box(1, 35, 46, 12, K, 2); a.rect(2, 35, 44, 1, K[5])
    a.hexagon(24, 41, 5, ALARM[3], ALARM[0]); a.hexagon(24, 41, 2, ALARM[5], ALARM[5])
    for x in (6, 36): a.rect(x, 39, 7, 2, ALARM[2]); a.rect(x, 42, 7, 1, ALARM[1])
    a.rect(1, 47, 46, 5, ALARM[2]); a.rect(1, 48, 46, 2, ALARM[3]); a.rect(1, 48, 46, 1, ALARM[5])
    for x in range(4, 46, 6): a.rect(x, 50, 3, 2, ALARM[0])
    a.outline(); a.save("stamp"); return a


# --- Things to slide under, 94x166 ------------------------------------------

def shelf():
    a = Art(94, 166); rng = random.Random(12)
    a.rect(0, 2, 94, 6, OAK[1]); a.rect(0, 2, 94, 1, BRASS[4]); a.rect(0, 7, 94, 1, INK)
    for x in (9, 82):  # Chains
        for y in range(8, 78, 7): a.rect(x - 1, y, 5, 6, INK); a.rect(x, y, 3, 5, BRASS[3 if y % 14 < 7 else 4]); a.rect(x + 1, y + 1, 1, 3, INK)
    a.rect(1, 78, 92, 87, OAK[0]); a.rect(5, 83, 84, 76, "070b0a")
    for foot in (108, 134, 159):
        x = 6
        while x < 88:
            k = rng.random(); left = 88 - x
            if k < .22 and left > 18:
                h = rng.choice((13, 15)); r = rng.choice((PAPER, RUST)); a.box(x, foot - h, 17, h, r, 2); a.rect(x, foot - h, 17, 3, r[4]); a.rect(x + 5, foot - h + 6, 7, 4, PAPER[5]); a.rect(x + 6, foot - h + 8, 4, 1, INK); x += 18
            elif k < .34: x += min(left, rng.choice((6, 9)))  # Something was here
            elif k < .42 and left > 10:
                a.poly([(x, foot), (x + 6, foot - 18), (x + 10, foot - 17), (x + 4, foot)], RUST[3]); a.line(x + 9, foot - 17, x + 4, foot - 1, RUST[5]); x += 11
            else:
                w = min(left, rng.choice((3, 4, 5))); h = rng.randrange(15, 21); r = rng.choice((PAPER, GLASS, RUST, PAPER, BRASS)); a.rect(x, foot - h, w, h, r[2]); a.rect(x + w - 1, foot - h, 1, h, r[4]); a.rect(x, foot - h, w, 1, r[5]); a.rect(x, foot - h + 4, w, 2, r[5 if r is PAPER else 4]); x += w
        if foot < 159: a.rect(3, foot, 88, 5, OAK[3]); a.rect(3, foot, 88, 1, OAK[5]); a.rect(3, foot + 4, 88, 1, OAK[1])
    for x in (1, 88): a.box(x, 78, 5, 87, OAK, 3)
    a.box(1, 78, 92, 5, OAK, 3); a.box(1, 158, 92, 7, OAK, 3); a.rect(4, 161, 86, 1, BRASS[4]); a.rect(4, 162, 86, 1, BRASS[1])
    a.outline(); a.save("shelf"); return a


GO = ["0c3a22", "146b38", "1f9a4a", "35d46a", "84f7a0", "e2ffe6"]


def signal(go=False):
    a = Art(94, 166)
    a.rect(0, 4, 94, 9, LEAD[1]); a.rect(0, 4, 94, 1, LEAD[5]); a.rect(0, 12, 94, 1, LEAD[3]); a.rect(0, 13, 94, 1, INK)
    for x in range(-8, 94, 16): a.line(x, 11, x + 8, 5, LEAD[3]); a.line(x + 8, 5, x + 16, 11, LEAD[3])
    for x in (16, 72): a.rect(x - 1, 13, 8, 66, INK); a.rect(x, 13, 6, 66, LEAD[2]); a.rect(x + 4, 13, 2, 66, LEAD[4])
    for y in range(18, 74, 14): a.line(23, y, 71, y + 12, LEAD[1]); a.line(71, y, 23, y + 12, LEAD[2])
    a.box(1, 78, 92, 9, LEAD, 3); a.box(1, 154, 92, 11, LEAD, 2)
    for x in range(-10, 94, 14): a.poly([(min(92, max(1, x + d)), y) for d, y in ((0, 163), (6, 156), (13, 156), (7, 163))], BRASS[4])
    for k, x in enumerate((1, 32, 63)):  # Three signal heads, all at stop
        a.box(x, 87, 30, 67, LEAD, 1); a.rect(x + 2, 89, 26, 63, "0a100f")
        for y, r in ((104, ALARM if k != 1 or go else GLASS), (134, GLASS if k != 1 or go else ALARM)):
            on = r is ALARM; r = GO if on and go else r; a.disc(x + 15, y, 12, [INK] * 6); a.disc(x + 15, y, 10.5, r, 2 if on else 0, 5 if on else 1)
            if on: a.disc(x + 15, y, 5, [(GO if go else ALARM)[4]] * 3 + [(GO if go else ALARM)[5]] * 3, 0, 5); a.glow(x + 15, y, 16, (GO if go else ALARM)[3], .35)
            for d in range(-12, 13):  # Hood over each lamp
                top = y - round((169 - d * d) ** .5); a.rect(x + 15 + d, top - 1, 1, 3, LEAD[4 if d > 0 else 2])
    a.outline(); a.save("signal_go" if go else "signal"); return a


def tube():
    a = Art(94, 166)
    a.rect(0, 3, 94, 6, BRASS[1]); a.rect(0, 3, 94, 2, BRASS[4]); a.rect(0, 9, 94, 1, INK)
    for x in (10, 41, 72):  # Risers
        a.rect(x - 1, 9, 14, 72, INK); a.rect(x, 9, 12, 72, BRASS[2]); a.rect(x + 7, 9, 3, 72, BRASS[4]); a.rect(x, 9, 2, 72, BRASS[1])
        for y in (22, 50): a.box(x - 2, y, 16, 6, BRASS, 3); a.rect(x - 2, y + 6, 16, 1, INK)
    a.rect(1, 78, 92, 87, "0a1210")
    for row, y in enumerate((80, 108, 136)):
        r = BRASS if row != 1 else GLASS
        for k in range(27):
            t = k / 26; n = max(1, min(4, int(4.9 - abs(t - .3) * 6))) if t > .05 else 3
            a.rect(1, y + k, 92, 1, (r[n] if row != 1 else GLASS[max(0, n - 2)]))
        if row == 1:  # Glass, with a message on its way
            a.rect(1, y + 4, 92, 2, GLASS[4]); a.rect(1, y + 21, 92, 1, GLASS[2])
            a.box(28, y + 7, 36, 14, PAPER, 3); a.rect(28, y + 7, 7, 14, RUST[3]); a.rect(57, y + 7, 7, 14, RUST[3]); a.rect(57, y + 7, 7, 2, RUST[5]); a.rect(28, y + 7, 7, 2, RUST[5]); a.rect(39, y + 13, 14, 1, INK)
            for x in (8, 13, 18): a.rect(x, y + 13, 3, 1, GLASS[4])
        a.rect(1, y + 27, 92, 1, INK)
        for x in (1, 22, 67, 86) if row != 1 else (1, 84): a.box(x, y - 1, 7 if row != 1 else 9, 28, BRASS, 3); a.dot(x + 3, y + 5, INK); a.dot(x + 3, y + 21, INK)
    a.disc(47, 93, 9, [INK] * 6); a.disc(47, 93, 8, PAPER, 3, 5); a.line(47, 93, 51, 88, ALARM[2]); a.rect(46, 92, 3, 3, INK)  # Pressure gauge
    a.outline(); a.save("tube"); return a


# --- Set pieces ---------------------------------------------------------------

def cabinet():
    a = Art(70, 230)
    a.box(1, 222, 68, 8, LEAD, 1); a.box(3, 24, 64, 199, MOSS, 2); a.box(1, 18, 68, 8, MOSS, 3); a.rect(2, 26, 66, 1, INK)
    for k, y in enumerate(range(31, 216, 38)):
        a.rect(8, y - 1, 54, 36, INK)
        if k == 1:  # The missing one
            a.rect(9, y, 52, 34, "050a09"); a.rect(58, y, 3, 34, MOSS[1]); a.rect(9, y + 31, 52, 3, MOSS[1]); a.rect(9, y + 31, 52, 1, MOSS[3]); continue
        if k == 3:  # Pulled open, stuffed with files
            for x, h, r in ((11, 6, PAPER), (18, 9, RUST), (26, 7, PAPER), (34, 10, GLASS), (42, 7, PAPER), (50, 8, BRASS)): a.rect(x, y + 9 - h, 8, h + 3, r[3]); a.rect(x, y + 9 - h, 8, 1, r[5]); a.rect(x + 7, y + 9 - h, 1, h, r[4])
            a.box(5, y + 9, 60, 27, MOSS, 4); a.rect(5, y + 36, 60, 2, INK); f = y + 11
        else: a.box(9, y, 52, 34, MOSS, 3); f = y + 4
        a.rect(23, f, 24, 9, BRASS[1]); a.rect(24, f + 1, 22, 7, PAPER[4]); a.rect(24, f + 1, 22, 1, PAPER[5]); a.rect(27, f + 4, 13, 2, INK)
        a.rect(26, f + 14, 18, 3, BRASS[4]); a.rect(26, f + 14, 18, 1, BRASS[5]); a.rect(26, f + 17, 2, 3, BRASS[2]); a.rect(42, f + 17, 2, 3, BRASS[2]); a.rect(26, f + 20, 18, 1, MOSS[1])
    box_file(a, 5, 1, 27, 17, PAPER, False); a.rect(12, 9, 12, 5, PAPER[5]); a.rect(14, 11, 7, 1, INK)
    for k in range(5): a.rect(36 + (k % 2) * 2, 14 - k * 3, 28 - k, 3, (PAPER, RUST, PAPER, GLASS, PAPER)[k][3]); a.rect(36 + (k % 2) * 2, 14 - k * 3, 28 - k, 1, (PAPER, RUST, PAPER, GLASS, PAPER)[k][5])
    a.outline(); a.save("cabinet"); return a


def papers():
    """A sprung stack of paper: surface at row 12."""
    a = Art(150, 64); rng = random.Random(9)
    a.box(3, 57, 144, 7, OAK, 2)
    for cx in (22, 58, 92, 128):  # Springs
        for k in range(5):
            y = 38 + k * 4; a.line(cx - 8, y + 2, cx + 8, y, INK); a.line(cx - 8, y + 1, cx + 8, y - 1, BRASS[5 if k % 2 else 4]); a.line(cx - 8, y + 2, cx + 8, y, BRASS[2])
    a.box(2, 32, 146, 6, OAK, 3)
    for y in range(12, 32):
        o0, o1 = rng.choice((0, 0, 1, 2)), rng.choice((0, 0, 1, 2)); c = PAPER[(5, 4, 3)[(y - 12) % 3]] if y > 13 else PAPER[5]
        a.rect(1 + o0, y, 148 - o0 - o1, 1, c)
        if y > 14 and rng.random() < .5: a.rect(rng.randrange(8, 110), y, rng.randrange(12, 30), 1, PAPER[2])
    for x in (36, 108): a.rect(x, 12, 6, 20, RUST[3]); a.rect(x + 4, 12, 2, 20, RUST[4]); a.rect(x, 12, 6, 1, RUST[5]); a.box(x - 1, 20, 8, 6, BRASS, 3)
    a.poly([(66, 11), (82, 6), (96, 10), (88, 13), (70, 13)], PAPER[4]); a.line(67, 11, 82, 6, PAPER[5])
    a.outline(); a.rect(1, 12, 148, 1, "fffbe6"); a.save("papers"); return a


def door(lit):
    """One drawer in its own cabinet, shut, or open with a warm light."""
    a = Art(64, 96)
    a.box(4, 8, 56, 88, MOSS, 2); a.box(1, 3, 62, 7, MOSS, 3); a.rect(3, 10, 58, 1, INK); a.box(2, 90, 60, 6, LEAD, 1)
    for x in (9, 24, 39): a.rect(x, 14, 15, 11, INK); a.box(x + 1, 15, 12, 9, MOSS, 3); a.rect(x + 5, 19, 5, 1, BRASS[4])
    if lit:
        a.rect(8, 28, 48, 60, INK); a.rect(10, 30, 44, 26, BRASS[2]); a.rect(13, 32, 38, 24, BRASS[4]); a.rect(18, 35, 28, 20, PAPER[5])
        for x, h, r in ((12, 14, PAPER), (20, 18, RUST), (29, 21, PAPER), (38, 17, GLASS), (45, 14, PAPER)): a.rect(x, 58 - h, 9, h, r[3]); a.rect(x, 58 - h, 9, 1, r[5]); a.rect(x + 8, 58 - h, 1, h, r[4]); a.rect(x + 2, 58 - h + 3, 4, 1, r[5])
        a.box(3, 56, 58, 30, MOSS, 4); a.rect(4, 56, 56, 2, PAPER[5]); a.rect(3, 86, 58, 2, INK); y = 60
    else: a.rect(8, 28, 48, 60, INK); a.box(10, 30, 44, 56, MOSS, 3); a.rect(13, 33, 38, 1, MOSS[1]); a.rect(13, 82, 38, 1, MOSS[4]); y = 42
    a.rect(20, y, 24, 10, BRASS[2]); a.rect(21, y + 1, 22, 8, PAPER[5 if lit else 3]); a.rect(24, y + 4, 14, 2, INK)
    y += 14; a.rect(22, y, 20, 3, BRASS[4]); a.rect(22, y, 20, 1, BRASS[5]); a.rect(22, y + 3, 2, 3, BRASS[2]); a.rect(40, y + 3, 2, 3, BRASS[2])
    if lit: a.glow(32, 44, 34, BRASS[4], .3)
    a.rect(48, 0, 9, 3, GLASS[4 if lit else 1]); a.rect(50, 0, 5, 1, GLASS[5 if lit else 2])
    a.outline(); a.save("door_lit" if lit else "door"); return a


def parcel():
    a = Art(20, 16)
    a.rect(2, 1, 8, 3, BRASS[3]); a.rect(2, 1, 8, 1, BRASS[5]); a.box(1, 3, 18, 12, BRASS, 3); a.rect(4, 2, 13, 4, PAPER[5]); a.rect(4, 5, 13, 1, PAPER[3])
    a.rect(1, 6, 18, 9, BRASS[4]); a.rect(1, 6, 18, 1, BRASS[5]); a.rect(1, 14, 18, 1, BRASS[2]); a.rect(6, 9, 8, 3, PAPER[5]); a.rect(8, 10, 4, 1, INK)
    a.outline(); a.save("parcel"); return a


def rail():
    """REDACTOR's ceiling rail, tiling."""
    a = Art(96, 26, True)
    a.rect(0, 0, 96, 6, LEAD[1]); a.rect(0, 0, 96, 1, LEAD[3]); a.rect(0, 10, 96, 9, INK); a.rect(0, 11, 96, 7, LEAD[2]); a.rect(0, 11, 96, 1, LEAD[5]); a.rect(0, 14, 96, 2, LEAD[1]); a.rect(0, 17, 96, 1, BRASS[3])
    a.box(40, 4, 16, 9, LEAD, 3); a.dot(44, 8, BRASS[4]); a.dot(51, 8, BRASS[4]); a.save("rail"); return a


def roller():
    """The black roller, thrown along the floor."""
    a = Art(60, 60); K = ["050507", "0e0d14", "1b1924", "322e40", "5c5670", "a29bb8"]
    a.disc(30, 30, 29, K, 0, 4); a.disc(30, 30, 22, K, 0, 3); a.disc(30, 30, 19, K, 1, 4)
    for k in range(6):
        t = k * pi / 3 + .3; a.disc(30 + 13 * cos(t), 30 + 13 * sin(t), 3, [INK] * 6)
    a.hexagon(30, 30, 7, ALARM[3], ALARM[0]); a.hexagon(30, 30, 3, ALARM[5], ALARM[5])
    for k in range(70):
        t = -1.45 + k * .022; a.dot(30 + 27 * cos(t), 30 + 27 * sin(t), K[5])
    a.save("roller"); return a


def folder():
    """What REDACTOR drops over a filed row: a manila case folder, tab, clip and struck-out label."""
    a = Art(190, 156); rng = random.Random(9)
    a.poly([(8, 16), (180, 10), (184, 150), (8, 150)], PAPER[1])  # Back cover
    for k, (x, y, w) in enumerate(((14, 12, 160), (20, 7, 150), (12, 17, 168))):  # Loose pages
        a.rect(x, y, w, 60, PAPER[(4, 5, 4)[k]]); a.rect(x, y, w, 1, "ffffff"); a.rect(x + w - 1, y, 1, 60, PAPER[2])
        for q in range(x + 8, x + w - 20, 26): a.rect(q, y + 3, rng.randrange(9, 21), 2, INK if rng.random() < .6 else PAPER[2])
    a.poly([(5, 34), (12, 20), (74, 20), (82, 34)], PAPER[2]); a.poly([(7, 34), (13, 22), (73, 22), (80, 34)], PAPER[3]); a.rect(13, 21, 61, 1, PAPER[5])  # Tab
    a.rect(20, 25, 46, 7, PAPER[5]); a.rect(23, 27, 28, 3, INK); a.rect(54, 27, 8, 3, ALARM[2])
    a.rect(3, 33, 184, 120, PAPER[3]); a.rect(3, 128, 184, 25, tint(PAPER[2], PAPER[3], .45))  # Front cover, its lower part folded over
    a.rect(3, 127, 184, 1, PAPER[2])
    a.rect(3, 33, 184, 1, PAPER[5]); a.rect(186, 33, 1, 120, PAPER[4]); a.rect(3, 33, 1, 120, PAPER[2]); a.rect(3, 151, 184, 2, PAPER[1])
    a.rect(3, 143, 184, 1, PAPER[2]); a.rect(3, 146, 184, 1, PAPER[2])  # Creases where it folds
    for x, y, w, h in ((176, 138, 9, 1), (178, 136, 8, 1), (6, 120, 1, 9), (9, 40, 12, 1), (150, 37, 20, 1)): a.rect(x, y, w, h, PAPER[1])
    a.rect(16, 44, 74, 30, PAPER[1]); a.rect(17, 45, 72, 28, PAPER[5])  # Label: every line struck out
    for y, w in ((49, 52), (56, 62), (63, 38)): a.rect(21, y, w, 4, INK)
    a.hexagon(162, 58, 13, ALARM[1]); a.hexagon(162, 58, 10, ALARM[2]); a.hexagon(162, 58, 4, ALARM[2], ALARM[2])
    for x in (112, 118): a.rect(x, 24, 2, 26, LEAD[4]); a.rect(x, 24, 1, 26, LEAD[5])  # Paper clip
    a.rect(112, 23, 8, 2, LEAD[5]); a.rect(113, 49, 6, 2, LEAD[3])
    a.outline(); a.save("folder"); return a


def stamped(name, size, turn, style, seed):
    """A word that lands on the folder a moment later. All share one ink; the frame and tilt differ."""
    from PIL import ImageDraw, ImageFont
    font = ImageFont.truetype(str(ASSETS / "vendor/rajdhani/Rajdhani-Bold.ttf"), size); w, h = 172, 44; rng = random.Random(seed)
    word = Image.new("L", (w, h)); d = ImageDraw.Draw(word); d.fontmode = "1"
    if style == "solid":  # The letters are left out of a block of ink.
        d.rectangle((0, 0, w - 1, h - 1), outline=255, width=2); d.rectangle((4, 4, w - 5, h - 5), fill=255)
    elif style == "rails":  # Two heavy lines, open at the ends.
        for y in (0, h - 5): d.rectangle((0, y, w - 1, y + 4), fill=255)
        for y in (7, h - 8): d.rectangle((0, y, w - 1, y), fill=255)
    elif style == "bits":  # The frame is a row of ones and noughts.
        d.rectangle((5, 5, w - 6, h - 6), outline=255, width=1)
        for x in range(0, w, 6):
            for y in (0, h - 3): d.rectangle((x, y, x + (3 if rng.random() < .5 else 1), y + 2), fill=255)
        for y in range(6, h - 6, 6):
            for x in (0, w - 3): d.rectangle((x, y, x + 2, y + (3 if rng.random() < .5 else 1)), fill=255)
    else:
        d.rectangle((0, 0, w - 1, h - 1), outline=255, width=3); d.rectangle((5, 5, w - 6, h - 6), outline=255, width=1)
    d.text((w / 2, h / 2 + 1), name.upper(), font=font, fill=0 if style == "solid" else 255, anchor="mm")
    word = word.rotate(turn, Image.NEAREST, expand=True); a = Art(*word.size); ink = word.load()
    for y in range(a.h):
        for x in range(a.w):
            if ink[x, y] and rng.random() > .05: a.dot(x, y, ALARM[2] if (x * 3 + y * 5) % 23 else ALARM[1])
    a.save(name); return a


def redacted(): return stamped("redacted", 38, 11, "frame", 4)
def confidential(): return stamped("confidential", 30, -8, "rails", 5)
def censored(): return stamped("censored", 38, 7, "solid", 6)
def encrypted(): return stamped("encrypted", 35, -11, "bits", 7)


def main():
    for draw in (far, mid, near, roof, stock, black_file, printing, boxes, trolley, lamp, stamp, shelf, signal, tube, cabinet, papers, parcel, rail, roller, folder, redacted, confidential, censored, encrypted): draw()
    door(False); door(True); signal(True); walls()


if __name__ == "__main__":  # Names after the file redraw only those.
    for name in sys.argv[1:]: globals()[name]()
    if len(sys.argv) < 2: main()
