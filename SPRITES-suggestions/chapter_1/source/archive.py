"""The Archive: a freight train at night, then shelves without end.

Deep green-black, old paper and brass. Green light belongs to the reading
lamps; pink-red belongs to HEXA. Missing drawers are the people it erased.
Rebuild: py SPRITES-suggestions/chapter_1/source/archive.py
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[2] / "global/source"))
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


def car():
    """One freight car, 192 wide: ribbed walls, a sliding door and its wheels."""
    a = Art(192, 200, True)
    a.rect(0, 0, 192, 200, "040807"); edge(a, 192, "3b4d43", "18251f")
    for x in range(0, 192, 12): a.rect(x, 4, 1, 6, "22332b"); a.rect(x + 1, 4, 1, 5, "586f62")
    a.rect(0, 14, 192, 122, "1a2e27")
    for x in range(0, 192, 8):  # Ribs
        a.rect(x, 15, 1, 120, "0c1814"); a.rect(x + 1, 15, 2, 120, "15261f"); a.rect(x + 5, 15, 2, 120, "284338"); a.rect(x + 7, 15, 1, 120, "3a5b4c")
    for y, c in ((15, "0a1411"), (16, "0a1411"), (46, "8a6a30"), (47, "5b431d")): a.rect(0, y, 192, 1, c)
    # Door
    a.rect(58, 22, 70, 112, "060d0b"); a.rect(60, 24, 66, 109, "20382f"); a.rect(125, 24, 1, 109, "4f7a65"); a.rect(60, 24, 66, 1, "4f7a65")
    for y in (50, 78, 106): a.rect(60, y, 66, 2, "0f1d18"); a.rect(60, y + 2, 66, 1, "3a5b4c")
    a.line(62, 104, 124, 80, "3a5b4c"); a.line(62, 105, 124, 81, "0f1d18"); a.line(62, 76, 124, 52, "3a5b4c"); a.line(62, 77, 124, 53, "0f1d18")
    a.rect(50, 19, 100, 3, "43554e"); a.rect(50, 19, 100, 1, "8a9c8c"); a.rect(64, 84, 4, 16, BRASS[2]); a.rect(64, 84, 4, 1, BRASS[4])
    a.hexagon(93, 38, 8, "8a2c48", "1a0f16"); a.hexagon(93, 38, 3, "d2506c", "d2506c")
    # Ladder and a slot of old labels
    for x in (164, 178): a.rect(x, 18, 2, 114, "586f62"); a.rect(x, 18, 1, 114, "0c1814")
    for y in range(24, 130, 11): a.rect(166, y, 12, 2, "586f62"); a.rect(166, y + 2, 12, 1, "0c1814")
    a.rect(14, 60, 28, 20, "0c1814"); a.rect(16, 62, 24, 16, "8a7b52"); a.rect(16, 62, 24, 1, "cdbb88")
    for y, w in ((66, 18), (70, 12), (74, 16)): a.rect(18, y, w, 2, "2b2a1f")
    # Underframe and wheels
    a.rect(0, 134, 192, 8, "2a3834"); a.rect(0, 134, 192, 1, "6b8074"); a.rect(0, 141, 192, 1, "0b1211")
    for x in range(6, 192, 16): a.dot(x, 137, "8a9c8c")
    for cx in (32, 68, 124, 160):
        a.disc(cx, 166, 17, ["050908", "0d1513", "182321", "2a3834", "43554e"], 0, 4); a.disc(cx, 166, 12, ["050908", "0d1513", "182321", "22302b"], 0, 3); a.disc(cx, 166, 4, BRASS, 0, 3)
        a.rect(cx - 4, 142, 8, 18, "182321"); a.rect(cx + 3, 142, 1, 18, "43554e")
    for x in (24, 116): a.rect(x, 158, 52, 5, "22302b"); a.rect(x, 158, 52, 1, "586f62")
    a.rect(0, 184, 192, 3, "6b8074"); a.rect(0, 185, 192, 2, "2a3834"); a.rect(0, 187, 192, 13, "050908")
    for x in range(4, 192, 24): a.rect(x, 188, 14, 6, "1b1510"); a.rect(x, 188, 14, 1, "3a2a1c")
    a.save("car"); return a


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
    for y in range(33, 153):  # Front cover, lit from the upper right
        for x in range(3, 187):
            t = (x / 187 * .5 + (153 - y) / 120 * .5) + (BAYER[y % 4][x % 4] - 7.5) / 90
            a.dot(x, y, PAPER[3] if t > .42 else mix(rgb(PAPER[2]), rgb(PAPER[3]), .45))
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
    for draw in (far, mid, near, roof, car, boxes, trolley, lamp, stamp, shelf, signal, tube, cabinet, papers, parcel, rail, roller, folder, redacted, confidential, censored, encrypted): draw()
    door(False); door(True); signal(True)


if __name__ == "__main__":
    main()
