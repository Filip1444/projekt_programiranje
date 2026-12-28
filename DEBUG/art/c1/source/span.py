"""The Span: half-built bridges above a sea of clouds, early night.

Steel blue and slate, with safety yellow for everything the crew left behind.
Light falls from the upper right. Pink-red is only for danger and HEXA.
Rebuild: py DEBUG/art/c1/source/span.py
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[3] / "art/global/source"))
from artkit import *
import artkit

SLATE = ["0d1524", "1a2638", "2c3d54", "46607c", "7492ab", "bcd2dd"]
BLUE = ["101c33", "1d3354", "2f5179", "4a7aa4", "7fabc9", "cfe6ee"]
SAFE = ["35240f", "6e4a12", "b27a14", "eab321", "ffd95c", "fff6bd"]
CEMENT = ["1d2633", "35414f", "56636e", "808b91", "b0b7b6", "e2e3da"]
DUSK = "f0a050"


class Art(artkit.Art):
    def save(self, name): super().save("span", name)

    def disc(self, cx, cy, r, ramp, lo=1, hi=5):
        """A flat round plate: one tone, a lit rim above right and a dark one below left. No ball."""
        base = (lo + hi) // 2
        for y in range(int(cy - r - 1), int(cy + r + 2)):
            for x in range(int(cx - r - 1), int(cx + r + 2)):
                dx, dy = x + .5 - cx, y + .5 - cy; d = hypot(dx, dy)
                if d > r: continue
                side = (dx * .5 - dy * .62) / max(r, 1); rim = r > 2.2 and d > r - 1.5
                self.dot(x, y, ramp[hi if rim and side > .3 else lo if rim and side < -.3 else base])


# --- Backdrops, drawn at half size -----------------------------------------

def clouds(a, base, seed, rmin, rmax, body, crest, deep, fade=70):
    """A tiling bank of cloud: flat-bottomed puffs with a lit crest."""
    rng = random.Random(seed); tops = [base] * a.w; x = 0
    while x < a.w:
        r = rng.randint(rmin, rmax); up = r * rng.uniform(.28, .5)
        for d in range(-r, r + 1):
            k = (x + d) % a.w; tops[k] = min(tops[k], round(base - up * (1 - (d / r) ** 2) ** .5))
        x += int(r * rng.uniform(.6, 1.1))
    body, crest, deep = rgb(body), rgb(crest), rgb(deep)
    for x in range(a.w):
        rising = tops[(x + 2) % a.w] >= tops[x]  # Faces right, towards the light.
        for y in range(tops[x], a.h):
            d = y - tops[x]; t = min(1, d / fade + (BAYER[y % 4][x % 4] / 16 - .5) * .14)
            c = mix(body, deep, max(0, round(t * 7) / 7))
            if d < 1: c = crest if rising else mix(body, crest, .55)
            elif d < 4 and rising and BAYER[y % 4][x % 4] > d * 4: c = mix(body, crest, .4)
            a.dot(x, y, c)
    return tops


def far():
    a = Art(640, 270, True)
    stops = [(0, "070b1d"), (40, "0b1530"), (80, "142849"), (112, "234264"), (132, "3f6079"), (139, "6e6f74"), (270, "16253a")]
    for y in range(270):
        for x in range(640):
            v = max(0, min(269, int((y + (BAYER[y % 4][x % 4] / 16 - .5) * 9) / 6) * 6))
            for (y0, c0), (y1, c1) in zip(stops, stops[1:]):
                if y0 <= v <= y1: a.dot(x, y, mix(rgb(c0), rgb(c1), (v - y0) / (y1 - y0))); break
    rng = random.Random(8)
    for _ in range(95): a.dot(rng.randrange(640), rng.randrange(90), "b8d2e6", rng.choice((60, 90, 130, 210)))
    for x, y in ((90, 30), (274, 52), (402, 22), (590, 64)):
        a.dot(x, y, "f2fbff"); [a.dot(x + i, y + j, "9cc0da", 110) for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))]
    for y in range(-13, 14):  # Thin moon, upper right.
        for x in range(-13, 14):
            if hypot(x, y) <= 12.5 and hypot(x + 6, y + 4) > 11.5: a.dot(498 + x, 62 + y, "dcebea" if x + y > -6 else "9db9c8")
            elif hypot(x, y) <= 12.5: a.dot(498 + x, 62 + y, "1c3354")
    for x0, y0, w in ((40, 96, 130), (180, 104, 90), (330, 92, 150), (452, 108, 120), (560, 100, 90)):
        for k in range(3): a.rect(x0 + k * 11, y0 - k, w - k * 30, 1, "5f86a2", 70)
    # The last of the dusk, a long way down.
    for y, c in ((136, "8a6f68"), (137, "bd7d50"), (138, "f09a48"), (139, "ffc878"), (140, "ffb35e"), (141, "d07c46"), (142, "7d6460")): a.rect(0, y, 640, 1, c)
    for x, w in ((60, 90), (210, 40), (300, 120), (500, 70)): a.rect(x, 137, w, 1, "f09a48"); a.rect(x + 12, 136, w - 24, 1, "bd7d50")
    # HEXA's towers come up through the clouds.
    for cx, top, w, tone in ((92, 84, 20, "20395a"), (356, 70, 26, "1c3352"), (566, 92, 18, "25405f")):
        a.poly([(cx - w / 2, top + 7), (cx, top), (cx + w / 2, top + 7), (cx + w / 2, 180), (cx - w / 2, 180)], tone); a.rect(cx + w // 2 - 1, top + 8, 1, 90, "5b7c93")
        for y in range(top + 28, 170, 9): a.rect(cx - w // 2 + 3, y, w - 6, 1, "142843", 150)
        a.mark(cx, top + 17, 5, "b04460", "e07a88")
    clouds(a, 150, 1, 14, 34, "4b6379", "e0a27a", "2b4058", 26)
    clouds(a, 161, 2, 20, 46, "3a5169", "8fa3ae", "223650", 34)
    clouds(a, 180, 3, 26, 60, "2c425a", "66839a", "182941", 50)
    a.save("far"); return a


def lattice(a, x0, y0, x1, y1, wide, c, edge, step=None):
    """Thin truss between two points, straight along one axis."""
    step = step or wide
    if x0 == x1:
        a.rect(x0, min(y0, y1), 1, abs(y1 - y0), c); a.rect(x0 + wide, min(y0, y1), 1, abs(y1 - y0), edge)
        for k, y in enumerate(range(min(y0, y1), max(y0, y1), step)): a.line(x0 + (0 if k % 2 else wide), y, x0 + (wide if k % 2 else 0), y + step, c); a.rect(x0, y, wide, 1, c)
    else:
        lo, hi = min(x0, x1), max(x0, x1); a.rect(lo, y0, hi - lo, 1, edge); a.rect(lo, y0 + wide, hi - lo, 1, c)
        for k, x in enumerate(range(lo, hi - step + 1, step)): a.line(x, y0 + (0 if k % 2 else wide), x + step, y0 + (wide if k % 2 else 0), c)


def crane(a, x, base, top, reach, back, side, c, edge, lamp=True):
    """Tower crane. side: 1 points right, -1 left."""
    lattice(a, x, top, x, base, 5, c, edge, 6)
    lattice(a, x + (5 if side > 0 else 0), top, x + side * reach, top, 5, c, edge, 6); lattice(a, x, top, x - side * back, top, 4, c, edge, 5)
    a.rect(x - (back if side > 0 else -back + 9), top + 3, 10, 9, c); a.rect(x - (back if side > 0 else -back + 9), top + 3, 10, 1, edge)
    a.line(x + 2, top - 17, x, top, c); a.line(x + 2, top - 17, x + 5, top, edge)
    a.line(x + 2, top - 17, x + side * int(reach * .72), top, c); a.line(x + 2, top - 17, x - side * (back - 3), top, c)
    a.rect(x + (6 if side > 0 else -7), top + 6, 7, 7, c); a.rect(x + (8 if side > 0 else -6), top + 7, 4, 3, "c99a3a")
    hook = x + side * int(reach * .62); a.rect(hook - 2, top + 5, 5, 2, c); a.rect(hook, top + 7, 1, 26, c); a.rect(hook - 2, top + 33, 5, 4, c); a.dot(hook + 2, top + 33, edge); a.rect(hook, top + 37, 1, 3, c); a.dot(hook - 1, top + 40, c); a.dot(hook - 2, top + 39, c)
    if lamp: a.rect(x + side * reach - 1, top - 2, 2, 2, "ffd95c"); a.rect(x + 2, top - 19, 1, 2, "ffd95c"); a.glow(x + 2, top - 18, 6, "ffd95c", .3)


def frame(a, x, w, top, bottom, c, edge, dark, seed, floor=17, bay=15):
    """Empty concrete frame: slabs and columns, sky between them."""
    rng = random.Random(seed); n = max(1, w // bay)
    for y in range(top, bottom, floor):
        a.rect(x - 2, y, w + 4, 3, c); a.rect(x - 2, y, w + 4, 1, edge); a.rect(x - 2, y + 3, w + 4, 1, dark)
        for k in range(n + 1):
            cx = x + round(k * (w - 3) / n); a.rect(cx, y + 3, 3, floor - 3, c); a.rect(cx + 2, y + 4, 1, floor - 4, edge); a.rect(cx, y + 3, 1, floor - 3, dark)
        k = rng.randrange(n); bx = x + round(k * (w - 3) / n) + 3; bw = round((w - 3) / n) - 3
        if rng.random() < .75: a.rect(bx, y + 4, bw, floor - 4, dark)  # Only wall that ever went up.
        k = rng.randrange(n); bx = x + round(k * (w - 3) / n) + 3
        if rng.random() < .5: a.line(bx, y + floor - 1, bx + bw, y + 4, c)
    for k in range(n + 1):
        cx = x + round(k * (w - 3) / n)
        for d in (0, 2): a.rect(cx + d, top - rng.randint(4, 9), 1, 9, c)


def mid():
    a = Art(640, 270, True); c, edge, dark = "1b2f4a", "5a7f9a", "13233a"
    # A cable-stayed bridge that stops in mid-air.
    for x in (150, 162): a.rect(x, 52, 5, 150, c); a.rect(x + 4, 52, 1, 130, edge); a.rect(x, 52, 1, 150, dark)
    for y in (52, 80, 128): a.rect(150, y, 17, 4, c); a.rect(150, y, 17, 1, edge)
    a.rect(157, 46, 2, 6, c); a.rect(157, 44, 2, 2, "ffd95c"); a.glow(157, 46, 7, "ffd95c", .3)
    for k in range(9):
        a.line(152, 58 + k * 4, 152 - 14 * (k + 1), 131, "31506d"); a.line(164, 58 + k * 4, 164 + 13 * (k + 1), 131, "3c5e7b")
    lattice(a, -60, 131, 296, 131, 9, c, edge, 9); a.rect(-60, 129, 356, 3, c); a.rect(-60, 129, 356, 1, edge)
    for x, y, n in ((296, 129, 9), (296, 133, 14), (296, 139, 6)): a.rect(x, y, n, 1, edge if y == 129 else c)  # Bare ends.
    for x in (20, 90, 236): a.rect(x, 141, 8, 60, c); a.rect(x + 7, 141, 1, 50, edge); a.rect(x - 2, 141, 12, 3, c)
    for x in (34, 118, 206, 270): a.rect(x, 126, 1, 3, c); a.rect(x, 125, 1, 1, "ffd95c")
    frame(a, 404, 78, 80, 200, c, edge, dark, 4); frame(a, 500, 46, 102, 200, "1f3450", edge, dark, 9)
    crane(a, 352, 200, 66, 106, 34, 1, c, edge); crane(a, 566, 200, 88, 82, 28, 1, "20364f", "557892", True); crane(a, 60, 131, 92, 58, 22, -1, "20364f", "557892", False)
    # The other half of the bridge, waiting.
    lattice(a, 596, 131, 640, 131, 9, c, edge, 9); a.rect(588, 129, 52, 3, c); a.rect(588, 129, 52, 1, edge)
    clouds(a, 164, 21, 24, 54, "22364f", "56738b", "0f1b2d", 42)
    a.save("mid"); return a


def scaffold(a, x, y, bays, floors, c, edge, bw=19, fh=13):
    for f in range(floors):
        ty = y + f * fh; a.rect(x - 3, ty, bays * bw + 7, 2, c); a.rect(x - 3, ty, bays * bw + 7, 1, edge); a.rect(x, ty - 5, bays * bw, 1, c)
        for b in range(bays):
            if (b + f) % 2: a.line(x + b * bw, ty + fh, x + (b + 1) * bw, ty + 2, c)
            else: a.line(x + b * bw, ty + 2, x + (b + 1) * bw, ty + fh, c)
    for b in range(bays + 1): a.rect(x + b * bw, y - 8, 2, floors * fh + 60, c); a.rect(x + b * bw + 1, y - 8, 1, floors * fh, edge)


def near():
    a = Art(640, 270, True); c, edge, dark = "0f1a2b", "34506a", "0b1421"
    scaffold(a, 24, 118, 4, 4, c, edge); scaffold(a, 384, 126, 3, 4, c, edge)
    for x, y, w in ((46, 131, 34), (404, 126, 36)):  # Torn debris netting
        for i in range(w):
            for j in range(0, 22 + round(3 * sin(i * .5))): a.dot(x + i, y + 2 + j, "17304a" if (i + j) % 3 else "22425e")
    frame(a, 214, 96, 122, 200, c, edge, dark, 13, 20, 24)
    a.rect(520, 112, 26, 100, c); a.rect(545, 112, 1, 60, edge); a.rect(514, 106, 38, 7, c); a.rect(514, 106, 38, 1, edge)  # Lone pier
    for x in range(518, 550, 5): a.rect(x, 98, 1, 8, c)
    lattice(a, 552, 113, 624, 113, 10, c, edge, 10); a.rect(546, 111, 84, 2, c); a.rect(546, 111, 84, 1, edge)
    for x, y in ((62, 104), (332, 140), (152, 146), (492, 140)):  # Work lamps
        a.rect(x, y, 1, 40, c); a.rect(x - 4, y - 5, 9, 6, c); a.rect(x - 3, y - 4, 7, 4, "e2ab2c"); a.rect(x - 2, y - 4, 5, 2, "ffe58a"); a.glow(x, y - 2, 16, "ffd95c", .16)
    ys = a.sag(122, 110, 216, 114, 9, c)
    for x in range(132, 212, 16): a.rect(x, ys[x], 1, 3, c); a.rect(x - 1, ys[x] + 3, 3, 3, "c08c26"); a.dot(x, ys[x] + 3, "ffe58a")
    ys = a.sag(312, 116, 386, 112, 8, c)
    for x in range(326, 380, 16): a.rect(x, ys[x], 1, 3, c); a.rect(x - 1, ys[x] + 3, 3, 3, "c08c26"); a.dot(x, ys[x] + 3, "ffe58a")
    clouds(a, 168, 31, 30, 66, "142136", "2c435a", "0d1624", 30)
    clouds(a, 204, 32, 40, 80, "101b2c", "17273b", "0b1320", 40)
    a.save("near"); return a


def roof():
    a = Art(96, 200, True)
    a.rect(0, 0, 96, 200, "0b1320")
    # Broken ground between the girders: more bridge, far below.
    for k in (0, 48): a.line(k, 200, k + 48, 78, "15233a"); a.line(k + 1, 200, k + 49, 78, "0f1b2d"); a.line(k + 48, 200, k, 78, "15233a"); a.line(k + 47, 200, k - 1, 78, "0f1b2d")
    a.rect(0, 0, 96, 1, "e4f2f0"); a.rect(0, 1, 96, 1, "b4d0da"); a.rect(0, 2, 96, 2, SLATE[4]); a.rect(0, 4, 96, 5, SLATE[2]); a.rect(0, 9, 96, 1, SLATE[1])
    for x in range(0, 96, 4): a.rect(x, 5, 2, 1, SLATE[3]); a.rect(x + 2, 7, 2, 1, SLATE[3])  # Tread plate
    a.rect(0, 2, 1, 8, SLATE[0]); a.rect(95, 2, 1, 7, SLATE[5]); a.rect(48, 2, 1, 7, SLATE[1])
    for y in range(10, 17):  # Safety edge
        for x in range(96): a.dot(x, y, (SAFE[3] if y < 12 else SAFE[2]) if (x + y) % 16 < 8 else "161c26")
    a.rect(0, 17, 96, 2, "070d17")
    # The girder: flange, riveted web, stiffeners, flange.
    a.rect(0, 19, 96, 5, BLUE[2]); a.rect(0, 19, 96, 1, BLUE[4]); a.rect(0, 23, 96, 1, BLUE[0]); a.rect(0, 24, 96, 46, "1a2f4d"); a.rect(0, 24, 96, 4, "11213a")
    for y in range(30, 68):
        for x in range(96):
            if (x * 5 + y * 3) % 47 == 0: a.dot(x, y, "223c5e")
    for x in (8, 56):
        a.rect(x, 24, 7, 46, "223c5e"); a.rect(x + 6, 24, 1, 46, BLUE[3]); a.rect(x, 24, 1, 46, BLUE[0]); a.rect(x - 1, 24, 1, 46, "11213a")
        for y in range(28, 68, 8): a.rect(x + 2, y, 2, 2, BLUE[3]); a.dot(x + 2, y + 1, BLUE[1])
    for x in range(4, 96, 8): a.dot(x, 21, BLUE[4]); a.dot(x, 72, BLUE[3])
    a.rect(0, 69, 96, 7, BLUE[1]); a.rect(0, 69, 96, 1, BLUE[3]); a.rect(0, 75, 96, 1, "080f1b")
    for x, y in ((30, 40), (80, 52)): a.rect(x, y, 13, 1, "2c4a6e"); a.rect(x + 3, y + 1, 9, 1, "11213a")  # Weld scars
    # Lower chord and its hangers.
    for x in (8, 56): a.rect(x, 76, 6, 76, "14243c"); a.rect(x + 5, 76, 1, 76, "26405f"); a.rect(x - 4, 146, 14, 12, "1a2f4d"); a.rect(x - 4, 146, 14, 1, "35557a")
    a.rect(0, 150, 96, 9, "14243c"); a.rect(0, 150, 96, 1, "2f4d6e"); a.rect(0, 158, 96, 1, "080f1b")
    for y in range(160, 200): a.rect(0, y, 96, 1, "0b1320", min(235, (y - 160) * 7))
    a.save("roof"); return a


# --- Things to jump, 48x53 --------------------------------------------------

def girders():
    a = Art(48, 53)
    def end(x, y, ramp):  # The end of an I-beam.
        a.rect(x, y, 16, 17, INK); a.rect(x + 1, y + 1, 14, 4, ramp[4]); a.rect(x + 1, y + 1, 14, 1, ramp[5]); a.rect(x + 1, y + 4, 14, 1, ramp[2])
        a.rect(x + 6, y + 5, 5, 7, ramp[3]); a.rect(x + 10, y + 5, 1, 7, ramp[5]); a.rect(x + 6, y + 5, 1, 7, ramp[2]); a.rect(x + 1, y + 5, 5, 7, ramp[0]); a.rect(x + 11, y + 5, 4, 7, ramp[0])
        a.rect(x + 1, y + 12, 14, 4, ramp[3]); a.rect(x + 1, y + 12, 14, 1, ramp[5]); a.rect(x + 1, y + 15, 14, 1, ramp[1])
    for y, n, off in ((34, 3, 0), (17, 3, 0), (0, 2, 8)):
        for k in range(n): end(off + k * 16, y, SAFE if (k, y) in ((1, 17), (0, 34)) else BLUE)
    a.rect(0, 51, 48, 2, WOOD[2]); a.rect(0, 51, 48, 1, WOOD[4])
    a.rect(35, 0, 3, 51, INK); a.rect(36, 1, 1, 50, CEMENT[4])  # Strap
    a.outline(); a.save("girders"); return a


def drum(a, x, y, w, h, ramp):
    # Plain sheet with a lit right edge, a dark left one, and two hoops.
    a.rect(x, y, w, h, ramp[3]); a.rect(x, y, 3, h, ramp[2]); a.rect(x + w - 2, y, 2, h, ramp[4]); a.rect(x, y, w, 1, ramp[4]); a.rect(x, y + h - 2, w, 2, ramp[1])
    for q in (h // 3, h * 2 // 3): a.rect(x, y + q, w, 1, ramp[4]); a.rect(x, y + q + 1, w, 1, ramp[1])


def barrel():
    a = Art(48, 53)
    drum(a, 1, 20, 22, 32, SAFE); drum(a, 25, 20, 22, 32, BLUE)
    a.rect(23, 20, 2, 32, INK)
    for x, r in ((1, SAFE), (25, BLUE)): a.rect(x + 1, 19, 20, 1, r[5]); a.rect(x + 2, 20, 18, 2, r[1])
    a.rect(6, 33, 12, 8, "161c26"); a.rect(7, 34, 10, 6, SAFE[4]); a.poly([(12, 34), (15, 40), (9, 40)], INK)  # Flammable
    a.rect(30, 35, 11, 1, BLUE[5]); a.rect(30, 37, 7, 1, BLUE[4])
    # One lies across the top.
    a.disc(24, 10, 10.5, [INK] * 6); a.disc(24, 10, 9.5, SAFE, 2, 5); a.disc(24, 10, 7.4, [INK] * 6); a.disc(24, 10, 6.8, SAFE, 1, 4); a.disc(27, 7.5, 2, [INK] * 6); a.disc(27.5, 7, 1, CEMENT, 3, 5)
    a.poly([(8, 20), (14, 20), (14, 14)], WOOD[3]); a.poly([(34, 20), (40, 20), (34, 14)], WOOD[4])
    a.outline(); a.save("barrel"); return a


def winch():
    a = Art(48, 53)
    a.box(1, 46, 46, 6, SLATE, 3); a.rect(2, 49, 44, 1, SLATE[1])
    for x in (5, 24, 41): a.rect(x, 48, 2, 2, SLATE[5])
    for x in (6, 32): a.disc(x + 2.5, 28.5, 18.5, [INK] * 6)
    for x, ramp in ((6, SAFE), (32, SAFE)):
        a.disc(x + 2.5, 28.5, 17.3, ramp, 2, 4)
    for x in range(12, 31):
        for y in range(15, 43):
            k = 4 if y < 18 else 3 if y < 36 else 2; a.dot(x, y, INK if x in (12, 30) else CEMENT[k - 2] if x % 3 == 0 else CEMENT[k])
    for k in range(6):
        t = k * pi / 3 + .3; a.disc(34.5 + 11 * cos(t), 28.5 + 11 * sin(t), 2.4, [SAFE[0]] * 6)
    a.disc(34.5, 28.5, 5, [INK] * 6); a.disc(34.5, 28.5, 4, SLATE, 2, 5)
    a.box(1, 1, 17, 14, BLUE, 3); a.rect(3, 12, 13, 1, BLUE[1])  # Motor
    for y in (4, 6, 8): a.rect(4, y, 9, 1, BLUE[1])
    a.rect(18, 6, 12, 4, SLATE[3]); a.rect(18, 6, 12, 1, SLATE[5]); a.rect(18, 9, 12, 1, SLATE[1])
    a.line(34, 28, 44, 12, INK); a.line(35, 28, 45, 12, SLATE[5]); a.line(36, 28, 46, 12, SLATE[3]); a.box(40, 5, 7, 8, SAFE, 3)  # Hand brake
    a.outline(); a.save("winch"); return a


def rivet():
    """GANTRY's block: a steel cube that lands on its corner studs."""
    a = Art(48, 53)
    a.box(3, 6, 42, 41, SLATE, 3); a.box(1, 3, 46, 7, SLATE, 4); a.box(1, 43, 46, 7, SLATE, 3)
    for x in (2, 36): a.box(x, 1, 10, 51, SLATE, 3); [a.disc(x + 5, y, 2.4, SLATE, 1, 5) for y in (6, 19, 34, 46)]
    a.rect(13, 11, 22, 31, INK); a.rect(14, 12, 20, 29, SLATE[1]); a.rect(14, 12, 20, 1, SLATE[0])
    for x in range(14, 34):
        for y in list(range(12, 17)) + list(range(36, 41)):
            if (x + y) % 8 < 4: a.dot(x, y, ALARM[3])
            else: a.dot(x, y, ALARM[0])
    a.mark(23, 26, 8, ALARM[3], ALARM[4]); a.glow(23, 26, 12, ALARM[3], .25)
    for x in (4, 38): a.rect(x, 51, 6, 2, ALARM[4])
    a.outline(); a.save("rivet"); return a


# --- Things to slide under, 94x166 ------------------------------------------

def ropes(a, xs, top=0, end=80):
    for x in xs:
        a.rect(x, top, 4, end - top, INK)
        for y in range(top, end): a.dot(x + 1, y, CEMENT[4 if y % 4 < 2 else 2]); a.dot(x + 2, y, CEMENT[3 if y % 4 < 2 else 4])


def stripes(a, x, y, w, h, one=SAFE[3], two="161c26", step=12):
    for j in range(h):
        for i in range(w): a.dot(x + i, y + j, one if (i + j) % step < step / 2 else two)


def hookblock():
    a = Art(94, 166); ropes(a, (24, 38, 52, 66), 0, 82)
    a.box(18, 72, 58, 9, SLATE, 3)
    a.poly([(8, 80), (86, 80), (93, 92), (93, 128), (74, 146), (20, 146), (1, 128), (1, 92)], INK)
    a.poly([(9, 81), (85, 81), (92, 93), (92, 127), (73, 144), (21, 144), (2, 127), (2, 93)], SAFE[3])
    a.poly([(9, 81), (85, 81), (92, 93), (2, 93)], SAFE[4]); a.rect(10, 81, 75, 1, SAFE[5]); a.poly([(2, 118), (92, 118), (92, 127), (73, 144), (21, 144), (2, 127)], SAFE[2])
    a.rect(2, 93, 2, 34, SAFE[2]); a.rect(90, 93, 2, 34, SAFE[4])
    stripes(a, 6, 122, 82, 7, SAFE[4], "1b1a1c"); a.rect(6, 129, 82, 1, SAFE[1])
    a.rect(14, 84, 66, 35, INK); a.rect(15, 85, 64, 33, SLATE[1]); a.rect(15, 85, 64, 3, SLATE[0])  # Sheaves, edge on, under a cheek plate
    for x in range(18, 76, 10):
        for i, tone in enumerate((2, 3, 3, 3, 3, 3, 4)): a.rect(x + i, 88, 1, 28, SLATE[tone])
        a.rect(x + 3, 88, 1, 28, INK); a.rect(x, 88, 7, 1, SLATE[1]); a.rect(x, 115, 7, 1, SLATE[1])
    a.rect(14, 98, 66, 8, INK); a.rect(15, 99, 64, 6, SAFE[3]); a.rect(15, 99, 64, 1, SAFE[5]); a.rect(15, 104, 64, 1, SAFE[1])
    for x, y in ((8, 98), (86, 98), (8, 112), (86, 112), (30, 139), (64, 139)): a.disc(x, y, 2.6, [SAFE[1]] * 6); a.disc(x, y, 1.6, SAFE, 3, 5)
    a.box(38, 143, 18, 7, SLATE, 3)  # Swivel and hook
    for k in range(0, 62):
        t = pi * 1.45 - k / 61 * pi * 1.55; cx, cy = 47 + 11 * cos(t - pi / 2 + .5), 153.5 - 0 + 8.5 * sin(t - pi / 2 + .5); a.disc(cx, cy, 3.6, [INK] * 6)
    for k in range(0, 62):
        t = pi * 1.45 - k / 61 * pi * 1.55; cx, cy = 47 + 11 * cos(t - pi / 2 + .5), 153.5 + 8.5 * sin(t - pi / 2 + .5); a.disc(cx, cy, 2.6, SLATE, 3, 5)
    a.outline(); a.save("hookblock"); return a


def netting():
    a = Art(94, 166)
    a.box(0, 4, 94, 5, SLATE, 3); stripes(a, 38, 4, 18, 5, SAFE[3])
    for x in (4, 87): a.line(47, 26, x, 80, INK); a.line(48, 26, x + 1, 80, CEMENT[4]); a.line(49, 26, x + 2, 80, CEMENT[2])
    a.rect(46, 9, 5, 14, INK); a.rect(47, 9, 2, 14, CEMENT[4]); a.disc(48, 24, 5, [INK] * 6); a.disc(48, 24, 4, SAFE, 2, 5)
    # A cargo net full of pipe, brick and folded sheet.
    hull = [(1, 80), (93, 80), (92, 146), (84, 160), (66, 165), (28, 165), (10, 160), (2, 146)]
    a.poly(hull, SLATE[0])
    for x, y, r, ramp in ((14, 96, 11, SLATE), (37, 95, 11, BLUE), (60, 96, 11, SLATE), (81, 97, 10, BLUE), (24, 115, 11, BLUE), (48, 114, 11, SAFE), (71, 116, 11, SLATE)):
        a.disc(x, y, r, [INK] * 6); a.disc(x, y, r - 1, ramp, 2, 5); a.disc(x, y, r - 4, [INK] * 6); a.disc(x - 1, y + 1, r - 5, [SLATE[0]] * 6)
    for y, off in ((128, 4), (138, 10), (148, 6), (157, 14)):
        for x in range(off, 92 - off, 16): a.box(x, y, min(15, 92 - off - x), 9, (CEMENT, WOOD, CEMENT)[(x + y) % 3], 2)
    for k in range(-6, 12):  # Mesh
        for y in range(80, 166):
            for x, tone in ((k * 13 + (y - 80) * .5 + 3 * sin(y * .04), 4), (k * 13 + 90 - (y - 80) * .5, 3)):
                x = int(x)
                if 1 <= x < 92 and a.p[x, y][3]: a.dot(x, y, SAFE[tone]); a.dot(x, y + 1, SAFE[0], 150) if y < 164 else None
    for p, q in zip(hull, hull[1:] + hull[:1]):
        a.line(*p, *q, SAFE[2] if p[0] < 47 and q[0] < 47 else SAFE[4])
        if p[1] < 164 and q[1] < 165: a.line(p[0], p[1] + 1, q[0], q[1] + 1, SAFE[1])
    a.rect(1, 79, 92, 3, SAFE[3]); a.rect(1, 79, 92, 1, SAFE[5]); a.rect(28, 164, 38, 2, SAFE[3])
    a.outline(); a.save("netting"); return a


def beam():
    a = Art(94, 166)
    for x0, x1 in ((47, 10), (47, 82)): a.line(x0, 22, x1, 80, INK); a.line(x0 + 1, 22, x1 + 1, 80, SAFE[3]); a.line(x0 + 2, 22, x1 + 2, 80, SAFE[2])
    a.rect(45, 0, 5, 20, INK); a.rect(46, 0, 2, 20, CEMENT[4]); a.box(41, 16, 13, 9, SAFE, 3)
    a.rect(0, 78, 94, 88, INK)
    a.rect(1, 79, 92, 9, BLUE[3]); a.rect(1, 79, 92, 2, BLUE[5]); a.rect(1, 86, 92, 2, BLUE[1])  # Top flange
    a.rect(1, 88, 92, 62, BLUE[2]); a.rect(1, 88, 92, 5, BLUE[0]); a.rect(1, 93, 92, 2, BLUE[1])
    for y in range(96, 150):
        for x in range(1, 93):
            if (x * 7 + y * 3) % 61 == 0: a.dot(x, y, BLUE[3])
    for x in (3, 28, 58, 83):  # Stiffeners
        a.rect(x - 1, 88, 1, 62, BLUE[0]); a.rect(x, 88, 8, 62, BLUE[3]); a.rect(x, 88, 1, 62, BLUE[1]); a.rect(x + 7, 88, 1, 62, BLUE[5]); a.rect(x, 88, 8, 4, BLUE[1])
        for y in range(95, 148, 9): a.disc(x + 3.5, y + 1, 1.8, BLUE, 3, 5); a.dot(x + 2, y + 2, BLUE[0])
    a.disc(48.5, 118, 9, [INK] * 6); a.disc(48.5, 118, 7.6, ["0a1322"] * 6); a.rect(43, 124, 11, 1, BLUE[4]); a.disc(18.5, 118, 6.5, [INK] * 6); a.disc(18.5, 118, 5.4, ["0a1322"] * 6); a.disc(74.5, 118, 6.5, [INK] * 6); a.disc(74.5, 118, 5.4, ["0a1322"] * 6)
    a.rect(1, 150, 92, 15, SAFE[3]); stripes(a, 1, 152, 92, 11, SAFE[3], "1a1b20", 18); a.rect(1, 150, 92, 2, SAFE[5]); a.rect(1, 163, 92, 2, SAFE[1])
    for x in (6, 84): a.box(x, 71, 7, 9, SLATE, 3)
    a.outline(); a.save("beam"); return a


# --- Bounce, collectable, crane parts ---------------------------------------

def tarp():
    a = Art(150, 64)
    for x in (4, 141):
        a.box(x, 8, 5, 56, SLATE, 3); a.rect(x - 2, 61, 9, 3, SLATE[2]); a.rect(x - 2, 61, 9, 1, SLATE[5]); a.rect(x - 1, 6, 7, 3, SAFE[4])
    for x0, x1 in ((9, 60), (140, 89)): a.line(x0, 62, x1, 32, SLATE[1]); a.line(x0, 61, x1, 31, SLATE[4]); a.line(x0, 60, x1, 30, SLATE[2])
    a.box(9, 53, 132, 3, SLATE, 2)
    for x in range(150):
        t = (x - 74.5) / 75; low = 34 + round(9 * (1 - t * t)); k = x // 25; ramp = SAFE if k % 2 == 0 else BLUE; i = x % 25
        for y in range(12, low + 1):
            tone = 5 if y < 14 else 3 if y < low - 6 else 2
            if i in (0, 1): tone = max(0, tone - 1)
            if (x + y * 2) % 37 < 2 and y > 18: tone = max(1, tone - 1)
            a.dot(x, y, ramp[tone])
        a.dot(x, low - 1, ramp[1]); a.dot(x, low, INK)
    a.rect(0, 11, 150, 1, INK)
    for x in range(6, 150, 23):  # Eyelets and lashing
        a.disc(x, 21, 2.6, [INK] * 6); a.disc(x, 21, 1.5, CEMENT, 4, 5)
    a.outline(); a.save("tarp"); return a


def post(lit):
    a = Art(64, 96)
    a.box(4, 88, 56, 8, SLATE, 2); a.rect(4, 88, 56, 1, SLATE[5])
    for x in (9, 20, 42, 53): a.rect(x, 86, 3, 3, SLATE[4]); a.dot(x + 2, 86, SLATE[5])
    a.rect(14, 4, 36, 85, INK)  # An H-column, seen from the front
    a.rect(15, 5, 8, 83, BLUE[2]); a.rect(15, 5, 1, 83, BLUE[1]); a.rect(22, 5, 1, 83, BLUE[0]); a.rect(23, 5, 18, 83, BLUE[1]); a.rect(23, 5, 3, 83, BLUE[0]); a.rect(41, 5, 8, 83, BLUE[3]); a.rect(41, 5, 1, 83, BLUE[1]); a.rect(48, 5, 1, 83, BLUE[5])
    for y in range(10, 86, 10):
        for x in (18, 44): a.rect(x, y, 2, 2, BLUE[4]); a.dot(x, y + 1, BLUE[0])
    a.box(10, 1, 44, 6, SLATE, 3)
    for y in (72, 78): a.line(24, y + 6, 40, y, SAFE[1]); a.line(24, y + 7, 40, y + 1, SAFE[2])
    # The welded nameplate. Whoever is on it, the marks are only weld.
    a.rect(6, 22, 52, 34, INK); a.box(7, 23, 50, 32, SAFE if lit else SLATE, 3 if lit else 1); a.rect(10, 26, 44, 26, SAFE[2] if lit else "0f1828"); a.rect(10, 26, 44, 1, SAFE[1] if lit else SLATE[0])
    if lit: a.rect(12, 28, 40, 22, SAFE[4])
    for y, runs in ((32, ((15, 9), (27, 14), (44, 5))), (38, ((15, 16), (34, 11))), (44, ((22, 20),))):
        for x, w in runs:
            for i in range(w): a.dot(x + i, y + (i % 3 == 1), WOOD[1] if lit else SLATE[3]); a.dot(x + i, y + 1 + (i % 3 == 1), SAFE[5] if lit else SLATE[0])
    for x in (9, 53):
        for y in (25, 51): a.rect(x, y, 2, 2, SAFE[5] if lit else SLATE[4])
    # Work lamp on an arm
    a.rect(30, 9, 4, 5, SLATE[2]); a.rect(24, 13, 16, 4, SLATE[3]); a.rect(24, 13, 16, 1, SLATE[5]); a.rect(26, 17, 12, 2, SAFE[5] if lit else SLATE[1])
    if lit: a.glow(32, 26, 30, SAFE[4], .5); a.glow(32, 40, 40, "ff9a3c", .16)
    a.outline(); a.save("door_lit" if lit else "door"); return a


def plate():
    """A nameplate, still warm from the torch. Whoever is on it, the marks are only weld."""
    a = Art(26, 18)
    a.box(1, 1, 24, 16, SAFE, 3); a.rect(3, 3, 20, 12, SAFE[4]); a.rect(3, 3, 20, 1, SAFE[5]); a.rect(3, 14, 20, 1, SAFE[2])
    for y, runs in ((6, ((5, 5), (12, 8))), (10, ((5, 9), (16, 4)))):
        for x, w in runs:
            for i in range(w): a.dot(x + i, y + (i % 3 == 1), WOOD[0]); a.dot(x + i, y + 1 + (i % 3 == 1), WOOD[2])
    for x in (2, 23):
        for y in (2, 15): a.dot(x, y, SAFE[0])
    a.outline(); a.save("parcel"); return a


def crane_parts():
    """Telescopic boom tile, and the plates that jump when GANTRY stamps."""
    a = Art(64, 30)
    for x in (0, 32): a.line(x, 25, x + 16, 5, SAFE[2]); a.line(x + 1, 25, x + 17, 5, SAFE[1]); a.line(x + 16, 5, x + 32, 25, SAFE[3]); a.line(x + 17, 5, x + 33, 25, SAFE[1])
    for y in (0, 23): a.rect(0, y, 64, 7, INK); a.rect(0, y + 1, 64, 5, SAFE[3]); a.rect(0, y + 1, 64, 1, SAFE[5]); a.rect(0, y + 5, 64, 1, SAFE[1])
    a.rect(0, 1, 4, 28, SAFE[2]); a.rect(0, 1, 1, 28, INK); a.rect(3, 1, 1, 28, SAFE[4]); stripes(a, 20, 2, 24, 3, SAFE[3], "1a1b20", 8)
    a.save("jib")
    a = Art(48, 30)
    for x, h, tilt in ((2, 20, 3), (17, 27, -2), (33, 16, 3)):
        a.poly([(x, 30), (x + tilt, 30 - h), (x + 11 + tilt, 32 - h), (x + 12, 30)], SLATE[3]); a.line(x + tilt, 30 - h, x + 11 + tilt, 32 - h, ALARM[4]); a.line(x + tilt, 31 - h, x + 11 + tilt, 33 - h, ALARM[3]); a.line(x + 11 + tilt, 32 - h, x + 12, 30, SLATE[5]); a.rect(x + 4, 24, 3, 6, ALARM[2])
    a.outline(); a.save("shock")


# --- GANTRY's hoist: a wall on one end of a cable, a ring on the other -------

def hoist_wall():
    """Too tall to jump. The last 38 px are a safety panel of their own, hoist_panel."""
    a = Art(48, 230); a.box(17, 0, 14, 12, SAFE, 2); a.disc(24, 6, 3.4, [INK] * 6); a.rect(4, 10, 40, 4, SLATE[4]); a.rect(4, 13, 40, 1, INK)
    a.box(2, 14, 44, 216, SLATE, 2)
    for k, y in enumerate(range(18, 206, 47)):  # Four plates, each welded across
        a.box(6, y, 36, 43, BLUE if k % 2 else SLATE, 2); a.rect(7, y + 1, 34, 1, SLATE[5] if k == 0 else SLATE[4])
        for d in range(4): a.line(8, y + 40 - d, 39, y + 5 - d, BLUE[(1, 3, 3, 1)[d]])
        for x, q in ((9, y + 4), (38, y + 4), (9, y + 38), (38, y + 38)): a.rect(x - 1, q - 1, 3, 3, SLATE[0]); a.dot(x, q - 1, SLATE[5]); a.dot(x, q, SLATE[4])
    a.rect(2, 14, 2, 216, SLATE[1]); a.rect(44, 14, 2, 216, SLATE[4])
    a.rect(2, 206, 44, 1, INK); stripes(a, 2, 207, 44, 20); a.rect(2, 207, 44, 1, SAFE[5]); a.rect(2, 226, 44, 4, SAFE[1]); a.rect(2, 227, 44, 1, SAFE[4])
    a.outline(); a.save("hoist_wall"); return a


def hoist_panel():
    a = Art(48, 38); a.box(4, 0, 40, 38, SLATE, 1); a.box(7, 3, 34, 30, BLUE, 1)
    for x in range(10, 40, 6): a.rect(x, 5, 3, 26, BLUE[0]); a.rect(x + 2, 5, 1, 26, BLUE[3])
    a.rect(4, 34, 40, 4, SLATE[3]); a.rect(4, 34, 40, 1, SLATE[5])
    for x in (6, 39): a.rect(x, 1, 3, 3, SAFE[4]); a.dot(x + 1, 2, SAFE[1])
    a.outline(); a.save("hoist_panel"); return a


def hoist_ring():
    """A round eye with a pulley in it: something to pull on. GANTRY's own hook has jaws.
    The bead across the shackle is one of Tether's welds."""
    a = Art(52, 60); a.box(21, 0, 10, 12, SAFE, 2); a.rect(23, 3, 6, 5, INK)
    a.box(15, 10, 22, 10, SLATE, 3)
    for k, x in enumerate(range(17, 35, 3)): a.disc(x, 15 + (k % 2), 1.9, ["6e4a12", "b27a14", "eab321", "ffd95c", "ffe9a0", "fff6bd"], 1, 5)
    a.disc(26, 38, 21, [INK] * 6); a.disc(26, 38, 19.6, SAFE, 1, 5); a.disc(26, 38, 13.6, [INK] * 6)
    for y in range(24, 53):  # The hole in it: you see the night through the eye
        for x in range(12, 41):
            if hypot(x + .5 - 26, y + .5 - 38) < 12.4: a.p[x, y] = (0, 0, 0, 0)
    a.disc(26, 38, 8, [INK] * 6); a.disc(26, 38, 6.8, BLUE, 1, 5); a.disc(26, 38, 3.4, [INK] * 6); a.disc(26, 38, 2.2, SAFE, 3, 5)
    for x, y, w, h in ((12, 37, 8, 3), (32, 37, 8, 3)): a.rect(x, y - 1, w, h + 2, INK); a.rect(x, y, w, h, SLATE[4]); a.rect(x, y, w, 1, SLATE[5])
    a.outline(); a.save("hoist_ring"); return a


def pulley():
    a = Art(40, 40); a.disc(20, 20, 19, [INK] * 6); a.disc(20, 20, 17.6, BLUE, 1, 5); a.disc(20, 20, 13, [BLUE[0]] * 6)
    for k in range(6):
        t = radians(k * 60 + 30); a.line(20, 20, round(20 + cos(t) * 12), round(20 + sin(t) * 12), BLUE[3]); a.line(21, 20, round(21 + cos(t) * 12), round(20 + sin(t) * 12), BLUE[2])
    a.disc(20, 20, 5, [INK] * 6); a.disc(20, 20, 3.8, SAFE, 2, 5); a.save("pulley"); return a


def flat():
    """A finished flat, the kind four thousand people were promised: GANTRY swings one at whoever is in the way.
    Whole, then in the three pieces it breaks into."""
    a = Art(136, 76)
    a.box(4, 6, 128, 66, CEMENT, 3); a.rect(5, 7, 126, 2, CEMENT[5]); a.rect(5, 62, 126, 9, CEMENT[1]); a.rect(5, 61, 126, 1, CEMENT[4])
    for x in (4, 126): a.box(x, 2, 6, 72, SAFE, 3)  # Lifting frame
    a.box(4, 2, 128, 6, SAFE, 3); a.box(4, 68, 128, 6, SAFE, 2); stripes(a, 12, 69, 112, 4)
    for x in (18, 60):  # Windows, lit: somebody left the lamp on for the pictures
        a.rect(x, 16, 34, 30, INK); a.rect(x + 2, 18, 30, 26, "7a4312"); a.rect(x + 2, 18, 30, 17, "e08a2c"); a.rect(x + 2, 18, 30, 9, "ffcf6a"); a.rect(x + 16, 18, 2, 26, INK); a.rect(x + 2, 32, 30, 2, INK); a.rect(x - 1, 46, 36, 3, CEMENT[5]); a.rect(x - 1, 49, 36, 1, CEMENT[1])
    a.rect(20, 35, 6, 9, SLATE[1]); a.rect(21, 31, 4, 5, "4f8a5a"); a.rect(66, 36, 12, 8, SLATE[1]); a.rect(70, 24, 2, 12, SLATE[1]); a.rect(67, 22, 8, 4, "fff6bd")  # A plant, a lamp on a table
    a.rect(102, 18, 20, 44, INK); a.rect(104, 20, 16, 42, SLATE[3]); a.rect(104, 20, 16, 1, SLATE[5]); a.rect(107, 24, 10, 12, SLATE[2]); a.rect(107, 42, 10, 14, SLATE[2]); a.rect(116, 40, 2, 4, SAFE[4])
    for x, y in ((12, 54), (50, 56), (92, 54), (95, 14)): a.rect(x, y, 5, 1, CEMENT[2])
    a.outline(); a.save("flat")
    whole = a.im.copy(); strip = Image.new("RGBA", (136 * 3, 76)); torn = [[(0, 0), (52, 0), (44, 18), (56, 36), (46, 54), (54, 76), (0, 76)], [(53, 0), (98, 0), (92, 22), (100, 44), (90, 60), (96, 76), (55, 76), (47, 54), (57, 36), (45, 18)], [(99, 0), (136, 0), (136, 76), (97, 76), (91, 60), (101, 44), (93, 22)]]
    for k, points in enumerate(torn):
        from PIL import ImageDraw
        cut = Image.new("L", (136, 76)); ImageDraw.Draw(cut).polygon(points, fill=255); piece = Image.new("RGBA", (136, 76)); piece.paste(whole, (0, 0), cut); strip.paste(piece, (136 * k, 0))
    a.im = strip; a.save("flat_wreck")


def ram():
    """The end of the boom when it is run out along the deck."""
    a = Art(34, 60); a.box(12, 14, 22, 32, SLATE, 3); a.rect(13, 15, 20, 2, SLATE[5]); a.box(2, 2, 12, 56, SAFE, 3); stripes(a, 3, 4, 10, 52); a.rect(2, 2, 3, 56, "ff7f9a"); a.rect(2, 2, 1, 56, "ffe6e2")
    for y in (20, 38): a.disc(24, y, 3, SAFE, 2, 5)
    a.outline(); a.save("ram")


def hoist(): return hoist_wall(), hoist_panel(), hoist_ring(), pulley(), flat(), ram()


def scene(path):
    """Everything at game size, for looking at."""
    folder = CHAPTER / "districts/span"; art = lambda n: Image.open(folder / f"{n}.png").convert("RGBA"); pic = Image.new("RGBA", (1280, 720), (8, 14, 24, 255)); back = backdrop_check("span")
    pic.alpha_composite(back.crop((0, 0, 640, 270)).resize((1280, 540), 0)); r = art("roof")
    for x in range(0, 1280, 96):
        if x != 576: pic.alpha_composite(r, (x, 520))
    for n, x, y in (("door_lit", 10, 520), ("door", 80, 520), ("girders", 160, 520), ("barrel", 225, 520), ("winch", 290, 520), ("rivet", 500, 520), ("tarp", 690, 520), ("parcel", 102, 415), ("hookblock", 350, 486), ("netting", 860, 486), ("beam", 1000, 486), ("jib", 1110, 300), ("jib", 1174, 300), ("shock", 1190, 520)):
        i = art(n); pic.alpha_composite(i, (x, y - i.height))
    v = Image.open(PREVIEWS / "tether/standing.png").convert("RGBA"); v = v.crop(v.getbbox()); pic.alpha_composite(v, (455, 520 - v.height)); (SHOWN / "districts").mkdir(exist_ok=True); pic.convert("RGB").save(path)


def main():
    for draw in (far, mid, near, roof, girders, barrel, winch, rivet, hookblock, netting, beam, tarp, plate, crane_parts, hoist): draw()
    post(False); post(True); scene(SHOWN / "districts/span.png")


if __name__ == "__main__":
    main()
