"""Blackout: a dead district. Everything is near-black indigo until the runner
has passed; the *_lit layers hold only what comes on behind them, in warm gold.
Rebuild: py DEBUG/art/c1/source/blackout.py
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[3] / "art/global/source"))
from artkit import *
import artkit

NIGHT = ["04050d", "080a18", "0d1024", "141833", "1e2448", "2f3763"]
SLATE = ["0b0d1f", "1a1e3c", "2d335c", "4a5384", "7680b0", "b4bde0"]
DUSK = ["120d22", "251b3d", "3f2f60", "5f4a88", "8b74b4", "c4b0e0"]


class Art(artkit.Art):
    def save(self, name): super().save("blackout", name)


# --- Backdrops, half size. Dark layer and its lights, drawn together --------

def far():
    a = gradient(640, 270, [(0, "04050e"), (.2, "070917"), (.42, "0c0f22"), (.56, "11142b"), (1, "070815")]); a.wrap = True; lit = Art(640, 270, True)
    rng = random.Random(8)
    for _ in range(70): a.dot(rng.randrange(640), rng.randrange(100), "7680b0", rng.choice((50, 90, 150)))
    for tone, seed, lo, hi in (("0a0c1c", 4, 108, 140), ("080a18", 6, 122, 156)):
        rng = random.Random(seed); x = 0
        while x < 640:
            w = min(rng.choice((16, 22, 30, 40)), 640 - x); top = rng.randrange(lo, hi)
            a.rect(x, top, w, 270 - top, tone); a.rect(x + w - 1, top, 1, 60, "151936")
            if rng.random() < .5: a.rect(x + w // 2, top - 8, 1, 8, tone)
            for _ in range(8):
                wx, wy = x + rng.randrange(2, max(3, w - 3)), top + rng.randrange(4, 46); lit.rect(wx, wy, 2, 1, rng.choice(("e39a3a", "b8662f", "ffc85c")), 220)
            x += w
    # HEXA's towers, unlit like everything else here.
    for cx, top, w in ((96, 40, 26), (330, 58, 22), (520, 34, 28)):
        a.poly([(cx - w / 2, top + 8), (cx, top), (cx + w / 2, top + 8), (cx + w / 2, 270), (cx - w / 2, 270)], "070816"); a.rect(cx + w // 2 - 1, top + 8, 1, 120, "171b38"); a.mark(cx, top + 20, 6, "12152c", "12152c")
    a.save("blackout", "far"); lit.save("far_lit")


def window(a, lit, x, y, w, h, on, wall, rng):
    a.rect(x - 1, y - 1, w + 2, h + 2, NIGHT[0]); a.rect(x, y, w, h, mix(rgb(wall), rgb(NIGHT[0]), .45)); a.rect(x, y, w, 1, mix(rgb(wall), rgb(NIGHT[5]), .22))
    if not on: return
    lit.windows = getattr(lit, "windows", []) + [(x, y)]
    c = rgb(on); lit.rect(x, y, w, h, c); lit.rect(x, y, w, 1, mix(c, rgb("fff0a8"), .5)); lit.rect(x + w // 2, y, 1, h, mix(c, rgb("4a2230"), .6)); lit.rect(x, y + h // 2, w, 1, mix(c, rgb("4a2230"), .35)); lit.rect(x - 1, y + h + 1, w + 2, 1, mix(c, rgb("4a2230"), .55))
    if rng.random() < .3: lit.rect(x, y + 1, w // 2, h - 1, mix(c, rgb("7e3d32"), .55))  # Half a curtain


def blocks(a, lit, spec, tones, edge, step, chance, stop, seed, size):
    rng = random.Random(seed)
    for i, (x, w, top) in enumerate(spec):
        wall = tones[i % len(tones)]
        a.rect(x, top, w, 270 - top, wall); a.rect(x, top, 2, 270 - top, NIGHT[0]); a.rect(x + w - 1, top, 1, 80, edge); a.rect(x - 1, top, w + 2, 3, NIGHT[1]); a.rect(x - 1, top, w + 2, 1, edge)
        lit.rect(x - 1, top, w + 2, 1, "7e4a3a", 150)
        for y in range(top + 11, 262, step[1]):
            for wx in range(x + 8, x + w - 8 - size[0], step[0]):
                on = None
                if y < stop and rng.random() < chance: on = rng.choice(("e39a3a", "e39a3a", "ffc85c", "b8662f"))
                window(a, lit, wx, y, *size, on, wall, rng)
        k = i % 4
        if k == 0:  # Water tank
            tx = x + 10
            for q in (1, 7, 13): a.rect(tx + q, top - 9, 1, 9, wall)
            a.rect(tx, top - 21, 15, 12, wall); a.rect(tx + 14, top - 21, 1, 12, edge); a.poly([(tx - 1, top - 21), (tx + 7, top - 26), (tx + 16, top - 21)], wall)
        elif k == 1:
            a.rect(x + w // 2, top - 18, 1, 18, wall)
            for q, half in ((2, 4), (5, 6), (8, 3)): a.rect(x + w // 2 - half, top - 18 + q, half * 2 + 1, 1, wall)
        elif k == 2: a.rect(x + w - 24, top - 9, 15, 9, wall); a.rect(x + w - 24, top - 9, 15, 1, edge); lit.rect(x + w - 19, top - 6, 4, 4, "ffc85c")


def mid():
    a, lit = Art(640, 270, True), Art(640, 270, True)
    blocks(a, lit, [(0, 60, 116), (60, 44, 142), (104, 70, 98), (174, 48, 136), (222, 34, 150), (256, 76, 110), (332, 46, 144), (378, 64, 94), (442, 40, 148), (482, 70, 106), (552, 46, 138), (598, 42, 124)], ("0b0d1f", "0d1025", "090b1b"), "1c2145", (11, 14), .55, 200, 21, (4, 6))
    for y in range(176, 270): a.rect(0, y, 640, 1, "060713", min(210, (y - 176) * 6))
    a.save("mid"); lit.save("mid_lit")


def near():
    a, lit = Art(640, 270, True), Art(640, 270, True)
    blocks(a, lit, [(0, 90, 140), (90, 62, 158), (152, 102, 126), (254, 72, 156), (326, 98, 136), (424, 54, 162), (478, 98, 130), (576, 64, 154)], ("0a0c1d", "0c0e22", "080a18"), "252b55", (22, 24), .6, 182, 33, (10, 12))
    for x0, x1, y0, y1 in ((86, 156, 158, 128), (252, 330, 128, 138), (420, 482, 138, 132)):  # Dead cables from roof to roof
        a.sag(x0, y0, x1, y1, 10, "1a1e3c"); ys = a.sag(x0, y0 + 4, x1, y1 + 4, 15, "141833")
        for x in range(x0 + 9, x1 - 4, 13): a.rect(x, ys[x] + 1, 3, 4, "1a1e3c"); lit.rect(x, ys[x] + 1, 3, 4, "ffc85c"); lit.rect(x + 1, ys[x] + 2, 1, 2, "fff0a8")
    a.save("near"); lit.save("near_lit")
    # Somebody stands at every other window. Two frames: half of them wave.
    rng = random.Random(41)
    spots = [(x, y, rng.choice("wwwstc"), rng.randrange(2)) for x, y in lit.windows if rng.random() < .62]
    for frame in range(2):
        folk = Art(640, 270, True); c = "1a0c18"
        for x, y, kind, late in spots:
            low = 3 if kind == "c" else 0; up = (frame + late) % 2
            folk.rect(x + 3, y + 2 + low, 4, 4, c); folk.rect(x + 2, y + 6 + low, 6, 6 - low, c); folk.rect(x + 4, y + 5 + low, 2, 1, c)
            if kind == "w": folk.rect(x + 8, y + 4, 1, 3, c); folk.rect(x + (9 if up else 7), y + 1, 1, 4, c); folk.dot(x + 8, y + 4, c)
            if kind == "t": folk.rect(x, y + 6, 2, 6, c); folk.rect(x, y + 4, 2, 2, c)  # With a child
            if kind == "c": folk.rect(x + (1 if up else 0), y + 4, 1, 4, c); folk.rect(x + 8, y + (4 if up else 6), 1, 4, c)
        folk.save(f"near_folk_{frame}")


def roof():
    a, lit = Art(96, 200, True), Art(96, 200, True); rng = random.Random(3)
    a.rect(0, 0, 96, 200, "080a18")
    for y, h, c in ((0, 2, "8d97c6"), (2, 2, "3e4676"), (4, 6, "1c2142"), (10, 1, "121530"), (11, 4, "04050d"), (15, 1, "0d1024")): a.rect(0, y, 96, h, c)
    for y, h, c in ((0, 2, "ffd27a"), (2, 2, "b8662f"), (4, 6, "4e2f3c"), (10, 1, "2a1b30")): lit.rect(0, y, 96, h, c)
    for x in (0, 32, 64):
        a.rect(x, 2, 1, 8, "0d1024"); a.rect(x + 31, 2, 1, 7, "3e4676"); lit.rect(x, 2, 1, 8, "2a1b30"); lit.rect(x + 31, 2, 1, 7, "d58a52")
    for x, w in ((9, 5), (43, 7), (74, 4)): a.rect(x, 6, w, 1, "121530"); lit.rect(x, 6, w, 1, "7e4a3a")
    for y in range(18, 200, 8):  # Concrete panels
        a.rect(0, y, 96, 1, "05060f")
        for x in range(8 if y // 8 % 2 else 0, 104, 16):
            a.rect(x, y, 1, 8, "05060f")
            if rng.random() < .3: a.rect(x + 1, y + 1, 15, 7, rng.choice(("0a0c1d", "070815")))
            if rng.random() < .3: a.rect(x + 1, y + 1, 15, 1, "10132a")
    for y, on in ((38, True), (108, False)):
        a.rect(15, y - 3, 32, 42, "04050d"); a.rect(12, y + 37, 38, 3, "141833"); a.rect(12, y + 37, 38, 1, "262c56"); a.rect(18, y, 26, 35, "0b0d1f"); a.rect(30, y, 2, 35, "04050d"); a.rect(18, y + 16, 26, 2, "04050d"); a.rect(18, y, 26, 1, "1a1e3c")
        if on:
            for x in (18, 32):
                lit.rect(x, y, 12, 16, "c9802f"); lit.rect(x, y, 12, 3, "eba84a"); lit.rect(x, y + 18, 12, 17, "a8602a")
            lit.rect(34, y + 25, 6, 10, "4e2430"); lit.rect(33, y + 21, 8, 6, "5e4a38"); lit.rect(12, y + 37, 38, 1, "b8662f")  # A plant somebody kept
    a.rect(74, 16, 5, 184, "0d1024"); a.rect(78, 16, 1, 184, "262c56"); lit.rect(78, 16, 1, 70, "7e4a3a")
    for y in (44, 100, 156): a.rect(72, y, 9, 4, "141833"); a.rect(72, y, 9, 1, "2f3763")
    a.save("roof"); lit.save("roof_lit")


# --- Things to jump, 48x53 --------------------------------------------------

def rubble():
    a = Art(48, 53)
    a.poly([(1, 52), (4, 38), (14, 30), (20, 16), (30, 12), (38, 26), (45, 36), (47, 52)], SLATE[1])
    for pts, t in (([(3, 51), (5, 37), (17, 31), (24, 41), (20, 51)], 2), ([(16, 32), (21, 16), (32, 13), (37, 25), (28, 36)], 3), ([(26, 51), (25, 38), (38, 27), (46, 39), (46, 51)], 2), ([(17, 51), (23, 41), (33, 43), (34, 51)], 1)):
        a.poly(pts, SLATE[t])
        for p, q in zip(pts, pts[1:] + pts[:1]): a.line(*p, *q, SLATE[t + 1] if q[0] > p[0] and p[1] >= q[1] or q[1] > p[1] and q[0] > p[0] else SLATE[t - 1])
    a.line(21, 16, 31, 13, SLATE[5]); a.line(32, 13, 37, 24, SLATE[4]); a.line(38, 27, 45, 38, SLATE[4]); a.line(6, 37, 16, 31, SLATE[4])
    for x0, y0, x1, y1 in ((25, 15, 19, 1), (31, 14, 35, 2), (8, 36, 3, 24)): a.line(x0, y0, x1, y1, CLAY[1]); a.line(x0 + 1, y0, x1 + 1, y1, CLAY[3])  # Rusty bars
    for x, y in ((11, 44), (29, 24), (38, 44), (22, 27)): a.rect(x, y, 4, 1, SLATE[1]); a.rect(x + 1, y + 1, 2, 1, SLATE[4])
    a.outline("03040a"); a.save("rubble")


def deadcar():
    """The roof of a car that never left, sunk between two buildings."""
    a = Art(48, 53)
    a.poly([(1, 52), (1, 34), (6, 31), (13, 12), (18, 8), (37, 8), (42, 13), (47, 33), (47, 52)], DUSK[2])
    a.poly([(10, 31), (16, 14), (23, 13), (23, 31)], NIGHT[1]); a.poly([(26, 31), (26, 13), (36, 13), (42, 31)], NIGHT[1])
    a.line(13, 28, 19, 15, SLATE[3]); a.line(14, 28, 20, 15, SLATE[2]); a.line(33, 30, 37, 16, SLATE[2])
    for x0, x1, y0, y1 in ((29, 34, 29, 20), (34, 31, 20, 14), (34, 40, 20, 24)): a.line(x0, y0, x1, y1, SLATE[4])  # Broken glass
    a.rect(17, 7, 21, 2, DUSK[4]); a.rect(20, 7, 16, 1, DUSK[5]); a.line(42, 13, 47, 32, DUSK[4]); a.rect(2, 32, 45, 2, DUSK[3]); a.rect(30, 32, 16, 1, DUSK[5])
    a.rect(2, 41, 44, 1, DUSK[1]); a.rect(24, 34, 1, 18, DUSK[1]); a.rect(28, 37, 6, 2, DUSK[4]); a.rect(8, 37, 6, 2, DUSK[3])
    a.rect(2, 44, 5, 5, CLAY[1]); a.rect(41, 44, 5, 5, GOLD[1]); a.rect(41, 44, 5, 1, GOLD[2])
    a.box(21, 1, 12, 6, SLATE, 2); a.rect(23, 3, 8, 2, SLATE[1])  # Taxi lamp, out
    for x, y in ((4, 49), (12, 47), (17, 50), (35, 48)): a.rect(x, y, 3, 1, CLAY[1])
    a.outline("03040a"); a.save("deadcar")


def fusebox():
    a = Art(48, 53)
    a.box(3, 7, 42, 45, SLATE, 2); a.box(1, 3, 46, 6, SLATE, 3); a.rect(5, 50, 38, 3, SLATE[0])
    a.rect(7, 12, 20, 33, NIGHT[0]); a.rect(8, 13, 18, 31, NIGHT[2])
    for k in range(4):
        y = 15 + k * 7; a.rect(10, y, 14, 5, NIGHT[1]); a.rect(11, y + 1, 4, 3, CREAM[2]); a.rect(15, y + 1, 5, 3, SLATE[3]); a.rect(20, y + 1, 3, 3, CREAM[2]); a.rect(11, y + 1, 12, 1, CREAM[3] if k != 2 else CLAY[2])
    a.box(29, 12, 14, 33, SLATE, 3)  # Its lid, hanging open
    a.poly([(37, 16), (32, 28), (36, 28), (34, 39), (41, 25), (37, 25), (40, 16)], GOLD[3]); a.line(37, 16, 33, 27, GOLD[4]); a.rect(30, 14, 2, 4, SLATE[1]); a.rect(30, 38, 2, 4, SLATE[1])
    for x in (12, 22, 34): a.rect(x, 0, 3, 4, SLATE[1]); a.rect(x + 2, 0, 1, 4, SLATE[4])
    a.outline("03040a"); a.save("fusebox")


PLATES = (  # HEXA's own materials, dark to light, and what burns in the middle
    ("0d0c1d", "191732", "29254d", "40386e", "655a98", "a096cc"), ("160a20", "2a1238", "451d52", "662d6f", "96498f", "cf86bd"),
    ("0c0f1c", "1b2135", "303a54", "4e5d7b", "7f92ad", "bccbd6"), ("2d0820", "5c0f36", "95194b", "d42c5e", "ff6a88", "ffc4ce"))
HEAT = ("5c0f36", "ff3566", "ff86a0", "ffe9ec")


def plate(a, cx, cy, r, thick, flip, turn, ramp, chips=(1,) * 6, heat=1.):
    """A six-sided plate with some weight to it, flipped about its own long axis and turned on the
    picture. In front a panel and a core, behind it ribs and the hooks it holds on with."""
    cf, sf, ct, st = cos(flip), sin(flip), cos(turn), sin(turn)
    def at(x, y, z): y, z = y * cf - z * sf, y * sf + z * cf; return cx + x * ct - y * st, cy + x * st + y * ct, z
    def tone(nx, ny, nz):
        y, z = ny * cf - nz * sf, ny * sf + nz * cf; x, y = nx * ct - y * st, nx * st + y * ct; return x, y, z, max(0, -.42 * x - .66 * y + .62 * z)
    rim = [(r * chips[k] * sin(k * pi / 3), -r * chips[k] * cos(k * pi / 3)) for k in range(6)]
    poly = lambda pts, c: a.poly([(p[0], p[1]) for p in pts], c)
    def edge(pts, c):
        for p, q in zip(pts, pts[1:] + pts[:1]): a.line(round(p[0]), round(p[1]), round(q[0]), round(q[1]), c)
    for k in range(6):  # The sides
        (x0, y0), (x1, y1) = rim[k], rim[(k + 1) % 6]; n = hypot(x1 - x0, y1 - y0) or 1; _, _, z, l = tone((y1 - y0) / n, -(x1 - x0) / n, 0)
        if z > 0: q = [at(x0, y0, thick), at(x1, y1, thick), at(x1, y1, -thick), at(x0, y0, -thick)]; poly(q, ramp[min(4, 1 + int(l * 4))]); edge(q, ramp[0])
    front = cf > 0; side = thick if front else -thick; _, _, z, l = tone(0, 0, 1 if front else -1)
    if abs(cf) < .12: return
    face = [at(x, y, side) for x, y in rim]; k = 3 if front else 2; poly(face, ramp[min(4, k)]); edge(face, ramp[min(5, k + 1)])
    inner = lambda q, up=0.: [at(x * q, y * q, side * (1 + up)) for x, y in rim]
    if front:
        poly(inner(.70), ramp[max(0, k - 2)]); edge(inner(.70), ramp[max(0, k - 1)])
        for y, x0, x1 in ((-.31, -.40, .10), (0, -.20, .42), (.31, -.42, -.02)):  # Not a core: that would look back at you
            for h, c in ((.13, 1), (.05, 2)):
                if h * r > .9: poly([at(x * r, (y + d) * r, side) for x, d in ((x0, -h), (x1, -h), (x1, h), (x0, h))], HEAT[c] if heat > 0 else ramp[1])
    else:
        poly(inner(.78), ramp[max(0, k - 1)])
        for j in range(3): p, q = at(rim[j][0] * .74, rim[j][1] * .74, side), at(rim[j + 3][0] * .74, rim[j + 3][1] * .74, side); a.line(round(p[0]), round(p[1]), round(q[0]), round(q[1]), ramp[min(5, k + 1)])
        poly(inner(.26), HEAT[1] if heat > 0 else ramp[0])


def fragments():
    """HEXA in small pieces: four plates that tumble, twelve frames each, 44x44. No legs: they roll."""
    strip = Image.new("RGBA", (44 * 12, 44 * 4)); shapes = ((1, 1, .92, 1, 1, .95), (1, .9, 1, 1.05, .82, 1), (.95, 1, 1, .88, 1, 1), (1, 1, 1, .9, 1, .62))
    for row in range(4):
        for f in range(12):
            a = Art(44, 44); plate(a, 22, 22, (17, 15, 16, 13)[row], .9, f * pi / 6 + .18, (.35, -.5, .9, -.2)[row], PLATES[row], shapes[row], 1)
            a.outline("060509"); strip.paste(a.im, (44 * f, 44 * row))
    a = Art(44 * 12, 44 * 4); a.im = strip; a.save("fragments")


def shard():
    """One of HEXA's plates where it came down: on edge and dug in."""
    a = Art(48, 53)
    plate(a, 24, 25, 24, 5, .34, .10, PLATES[1], (1, 1, .96, 1, .9, 1), 1.1)
    for p, q in (((9, 14), (17, 19)), ((17, 19), (15, 26)), ((36, 34), (31, 38))): a.line(*p, *q, HEAT[1]); a.line(p[0] + 1, p[1], q[0] + 1, q[1], PLATES[1][0])
    a.rect(13, 50, 22, 3, NIGHT[0]); a.poly([(11, 53), (16, 47), (20, 53)], SLATE[3]); a.poly([(27, 53), (33, 46), (38, 53)], SLATE[2]); a.outline("060509"); a.save("shard")


def hangers(a, xs, c=SLATE):
    for x in xs: a.rect(x, 0, 3, 80, c[1]); a.rect(x + 2, 0, 1, 80, c[3]); a.rect(x - 1, 8, 5, 3, c[2]); a.rect(x - 1, 46, 5, 3, c[2])


def cables():
    a = Art(94, 166); rng = random.Random(5); hangers(a, (6, 85)); a.box(1, 76, 92, 9, SLATE, 3); a.rect(4, 85, 86, 76, NIGHT[1])
    for k in range(13):
        x0 = 4 + k * 7; x1 = x0 + rng.randrange(-9, 10); drop = rng.randrange(60, 78); ramp = (SLATE, DUSK, SLATE, CLAY)[k % 4]; px = x0
        for y in range(84, 84 + drop):
            t = (y - 84) / drop; x = round(x0 + (x1 - x0) * t + 4 * sin(t * 7 + k)); x = max(2, min(89, x))
            a.rect(x, y, 3, 1, ramp[2]); a.dot(x + 2, y, ramp[4]); a.dot(x, y, ramp[1]); px = x
        a.rect(px, 84 + drop, 3, 3, GOLD[3]); a.dot(px + 2, 84 + drop, GOLD[5])
    for y in (102, 128): a.rect(4, y, 86, 4, DUSK[1]); a.rect(4, y, 86, 1, DUSK[4])  # Ties around the bundle
    a.rect(3, 160, 88, 4, SLATE[2]); a.rect(3, 160, 88, 1, SLATE[5]); a.rect(3, 164, 88, 1, GOLD[2])
    a.outline("03040a"); a.save("cables")


def deadsign():
    a = Art(94, 166); hangers(a, (14, 77))
    for x0, x1 in ((16, 77), (78, 17)): a.line(x0, 6, x1, 74, SLATE[2])
    a.box(1, 78, 92, 87, SLATE, 2); a.rect(5, 82, 84, 79, NIGHT[1]); a.rect(5, 82, 84, 1, NIGHT[4])
    # A cup and its steam, in neon tubes that have gone grey.
    for dx, dy, c in ((0, 0, SLATE[3]), (1, 0, SLATE[4])):
        for p, q in (((28, 112), (60, 112)), ((28, 112), (32, 138)), ((32, 138), (56, 138)), ((56, 138), (60, 112)), ((60, 117), (69, 117)), ((69, 117), (69, 128)), ((69, 128), (58, 131)), ((24, 144), (64, 144))): a.line(p[0] + dx, p[1] + dy, q[0] + dx, q[1] + dy, c)
        for x in (36, 45, 54):
            for y in range(90, 107): a.dot(x + dx + round(2 * sin(y * .55)), y, c)
    for x, y in ((12, 88), (80, 88), (12, 154), (80, 154)): a.rect(x, y, 3, 3, SLATE[3]); a.dot(x + 2, y, SLATE[5])
    a.line(66, 84, 76, 98, SLATE[4]); a.line(76, 98, 72, 108, SLATE[3])
    a.rect(2, 161, 90, 4, SLATE[3]); a.rect(2, 161, 90, 1, SLATE[5]); a.outline("03040a"); a.save("deadsign")


def shutter():
    a = Art(94, 166); hangers(a, (3, 88)); a.box(1, 66, 92, 16, DUSK, 2); a.rect(4, 70, 86, 1, DUSK[4]); a.rect(4, 76, 86, 1, DUSK[1])
    a.rect(3, 82, 88, 82, DUSK[1])
    for y in range(83, 158, 6): a.rect(5, y, 84, 5, DUSK[2]); a.rect(5, y, 84, 1, DUSK[4]); a.rect(5, y + 4, 84, 1, DUSK[1])
    for x in (1, 89): a.box(x, 82, 4, 83, SLATE, 3)
    for x, y in ((22, 101), (23, 107), (60, 125), (61, 131), (62, 119)): a.rect(x, y, 13, 2, DUSK[0])  # Dents
    a.box(2, 157, 90, 8, SLATE, 3); a.rect(40, 159, 14, 3, SLATE[0]); a.rect(42, 159, 10, 1, GOLD[3])
    a.outline("03040a"); a.save("shutter")


def mattress():
    a = Art(150, 64)
    for x in (8, 132): a.box(x, 44, 10, 19, WOOD, 1)
    a.box(3, 40, 144, 9, WOOD, 2)
    a.rect(2, 13, 146, 28, CREAM[1]); a.rect(1, 15, 148, 24, CREAM[1])
    for x in range(3, 147):
        k = (x + 4) % 18; a.rect(x, 14, 1, 24, CREAM[3] if k < 12 else SLATE[3]); a.dot(x, 20 + (1 if k in (8, 9) else 0), CREAM[2])
    for x in range(12, 146, 18): a.rect(x, 24, 2, 2, CREAM[0]); a.dot(x + 2, 23, CREAM[5]); a.line(x - 5, 25, x - 1, 25, CREAM[1])
    a.rect(2, 12, 146, 2, CREAM[5]); a.rect(2, 14, 146, 1, CREAM[4]); a.rect(2, 36, 146, 3, CREAM[1]); a.rect(2, 38, 146, 1, CREAM[0])
    for x in range(14, 140, 13):  # Springs through the frame
        for y in range(49, 62, 3): a.rect(x, y, 7, 1, SLATE[4]); a.rect(x + 1, y + 1, 5, 1, SLATE[2])
    a.rect(8, 60, 134, 3, SLATE[1]); a.rect(8, 60, 134, 1, SLATE[3])
    a.outline("03040a"); a.save("mattress")


def substation():
    a = Art(70, 230)
    a.box(2, 118, 66, 111, SLATE, 2); a.box(0, 112, 70, 8, SLATE, 3)
    for x in (7, 37):
        a.box(x, 126, 26, 62, SLATE, 2); a.rect(x + 3, 130, 20, 1, SLATE[0])
        for y in range(134, 160, 5): a.rect(x + 4, y, 18, 2, SLATE[0]); a.rect(x + 4, y + 2, 18, 1, SLATE[4])
        a.rect(x + 20, 168, 3, 9, GOLD[3])
    a.poly([(35, 194), (22, 216), (48, 216)], GOLD[3]); a.poly([(35, 199), (27, 213), (43, 213)], INK); a.line(36, 202, 33, 207, GOLD[4]); a.line(33, 207, 37, 207, GOLD[4]); a.line(37, 207, 34, 212, GOLD[4])
    for x in range(2, 68, 12): a.poly([(x, 228), (x + 6, 220), (x + 11, 220), (x + 5, 228)], GOLD[2])
    for x in (10, 30, 50):  # Dead insulators
        a.rect(x + 3, 22, 4, 92, SLATE[1])
        for y in range(30, 108, 11): a.rect(x, y, 10, 5, DUSK[3]); a.rect(x, y, 10, 1, DUSK[5]); a.rect(x + 1, y + 5, 8, 2, DUSK[1]); a.rect(x + 9, y, 1, 5, DUSK[4])
        a.disc(x + 5, 16, 6, SLATE, 1, 5); a.rect(x + 4, 2, 2, 9, SLATE[3]); a.rect(x + 3, 0, 4, 3, SLATE[5])
    a.sag(14, 14, 35, 14, 8, SLATE[4]); a.sag(35, 14, 55, 14, 8, SLATE[4])
    a.outline("03040a"); a.save("substation")


def doors():
    for name, on in (("door", False), ("door_lit", True)):
        a = Art(64, 96); frame, leaf = (GOLD, GOLD) if on else (SLATE, DUSK)
        a.box(4, 6, 56, 90, SLATE, 3 if on else 2); a.rect(8, 11, 48, 85, NIGHT[0]); a.box(2, 2, 60, 6, SLATE, 4 if on else 3)
        if on: a.rect(8, 11, 48, 85, GOLD[3]); a.rect(12, 14, 40, 82, GOLD[4]); a.rect(18, 20, 28, 76, GOLD[5]); a.rect(4, 7, 2, 88, GOLD[3]); a.rect(58, 7, 2, 88, GOLD[4]); a.rect(2, 2, 60, 1, GOLD[5])
        else:
            a.box(10, 13, 44, 83, DUSK, 1)
            for y in (18, 56): a.rect(15, y, 34, 32, DUSK[0]); a.rect(16, y + 1, 32, 30, DUSK[1]); a.rect(16, y + 30, 32, 1, DUSK[3])
        # Three fuses over the opening; the middle one is the runner's to push home.
        a.rect(20, 23, 24, 17, NIGHT[0]); a.rect(21, 24, 22, 15, SLATE[2] if on else SLATE[1])
        for k in range(3): a.rect(23 + k * 7, 26 if on or k != 1 else 30, 4, 10, GOLD[5] if on else CREAM[2]); a.rect(23 + k * 7, 29 if on or k != 1 else 33, 4, 4, GOLD[2] if on else SLATE[0])
        a.rect(47, 58, 3, 8, GOLD[2] if on else SLATE[4]); a.outline("03040a"); a.save(name)
    a = Art(20, 16)  # A fuse
    a.box(1, 4, 5, 8, SLATE, 4); a.box(14, 4, 5, 8, SLATE, 4); a.box(5, 5, 10, 6, GOLD, 3); a.rect(6, 7, 8, 1, GOLD[5]); a.rect(8, 9, 5, 1, GOLD[2]); a.outline("03040a"); a.save("parcel")


# --- Light ------------------------------------------------------------------

def lamps():
    """A street lamp somebody was once proud of: cast foot, a hatch with the wiring in it, a fluted
    post, and a lantern on a bent arm. Years of other people's cables and paper on it. The broken
    line is on the hatch, and in the glass once it burns. The middle of the lantern is at x 45."""
    POST = ["070919", "161a38", "272d57", "3e4778", "6671a6", "a4aede"]; WARM = ["1a0f1c", "3b2130", "6b3c34", "a8642f", "e8a13c", "ffd98a"]
    for name, on in (("lamp", False), ("lamp_lit", True)):
        a = Art(60, 232); hot = lambda k: WARM[k] if on else POST[k]
        # Foot: three steps of cast iron, bolted down.
        a.box(1, 224, 31, 8, POST, 2); a.box(3, 217, 27, 8, POST, 2); a.box(6, 210, 21, 8, POST, 3); a.rect(2, 225, 29, 1, POST[4]); a.rect(4, 218, 25, 1, POST[4]); a.rect(7, 211, 19, 1, POST[5] if on else POST[4])
        for x in (4, 26): a.rect(x, 227, 3, 3, POST[4]); a.dot(x + 2, 229, POST[0])
        # The hatch: louvers, the broken line, and the cable that feeds it.
        a.box(7, 160, 19, 51, POST, 2); a.rect(8, 161, 2, 49, POST[1]); a.rect(23, 161, 2, 49, hot(4)); a.box(10, 172, 12, 32, POST, 1); a.rect(11, 173, 10, 30, "05060f")
        for d in range(6): a.rect(17 - d // 2, 177 + d, 2, 1, "fff2c0" if on else POST[3]); a.rect(14 - d // 2, 187 + d, 2, 1, "fff2c0" if on else POST[3])
        for y in (195, 198, 201): a.rect(12, y, 8, 1, POST[3])
        a.rect(20, 185, 2, 5, GOLD[3] if on else POST[4])
        for y in (156, 163): a.box(5, y, 23, 5, POST, 3); a.rect(6, y + 1, 21, 1, POST[4]); a.rect(25, y + 1, 2, 3, hot(4))
        # Fluted post with its rings.
        a.rect(11, 22, 11, 135, POST[0]); a.rect(12, 22, 9, 135, POST[2]); a.rect(12, 22, 2, 135, POST[1]); a.rect(15, 22, 1, 135, POST[1]); a.rect(17, 22, 1, 135, POST[3]); a.rect(18, 22, 1, 135, POST[1]); a.rect(19, 22, 2, 135, hot(3)); a.rect(20, 22, 1, 135, hot(4))
        for y in (52, 104, 146): a.box(9, y, 15, 7, POST, 3); a.rect(10, y + 1, 13, 1, POST[5] if not on else WARM[5]); a.rect(10, y + 5, 13, 1, POST[1]); a.rect(21, y + 1, 2, 4, hot(4))
        # What the street has hung on it: a junction box, a torn notice, two loops of wire.
        a.box(4, 72, 11, 17, POST, 2); a.rect(6, 75, 7, 1, POST[4]); a.rect(6, 78, 7, 1, POST[4]); a.rect(6, 84, 2, 2, "ff7a5c" if on else "5a2a3a"); a.line(8, 89, 7, 104, INK); a.line(9, 89, 8, 104, POST[3])
        paper = ("e8d8a8", "bfa878", "8a6a48") if on else ("5c6288", "444a70", "2f3558")
        a.poly([(10, 118), (24, 117), (25, 134), (21, 137), (17, 134), (10, 137)], paper[0]); a.rect(12, 121, 10, 2, paper[2])
        for y, w in ((125, 9), (128, 6), (131, 8)): a.rect(12, y, w, 1, paper[1])
        for y in (63, 66): a.rect(9, y, 15, 1, "05060f"); a.rect(9, y + 1, 15, 1, POST[3])
        # The arm: up, over and down, with a scroll under it.
        for d, k in ((0, 0), (1, 2), (2, 3), (3, 3), (4, 0)):
            c = hot(k) if k == 3 else POST[k]
            for q, r in (((14 + d, 24), (14 + d, 15)), ((14 + d, 15), (20 + d // 2, 7 + d)), ((20 + d // 2, 7 + d), (28, 3 + d)), ((28, 3 + d), (40, 3 + d)), ((40, 3 + d), (47 - d, 8 + d // 2)), ((47 - d, 8 + d // 2), (47 - d, 13))): a.line(*q, *r, c)
        for q, r in (((21, 40), (27, 36)), ((27, 36), (32, 28)), ((32, 28), (33, 18)), ((33, 18), (30, 13)), ((30, 13), (26, 15)), ((26, 15), (27, 19))): a.line(*q, *r, POST[1]); a.line(q[0] + 1, q[1], r[0] + 1, r[1], hot(4))
        # The lantern: lid, six-sided glass with its ribs, and a drip ring.
        a.poly([(38, 14), (52, 14), (59, 23), (31, 23)], POST[2]); a.poly([(46, 14), (52, 14), (59, 23), (47, 23)], POST[3]); a.line(38, 14, 51, 14, POST[5]); a.rect(31, 22, 28, 3, POST[1]); a.rect(31, 22, 28, 1, hot(4)); a.box(42, 10, 6, 5, POST, 3)
        for y in range(25, 47):
            half = 12.5 - (y - 25) * .27; x0, x1 = round(45 - half), round(45 + half)
            for x in range(x0, x1):
                u = abs(x + .5 - 45) / half
                if on: c = "ffffff" if u < .26 and 28 < y < 43 else GOLD[5] if u < .55 else GOLD[4] if u < .85 else GOLD[3]
                else: c = POST[1] if u < .6 else "0a0c1e"
                a.dot(x, y, c)
            for r in (-1, -.42, .42, 1): x = round(45 + r * (half - .5)) - (r > 0); a.dot(x, y, WARM[2] if on else POST[3 if r > 0 else 2])
        if on:  # What burns in it is the line everybody wears
            for d in range(6): a.rect(47 - d // 2, 29 + d, 2, 1, "e8962c"); a.rect(43 - d // 2, 37 + d, 2, 1, "e8962c")
        else: a.line(38, 28, 42, 33, POST[4]); a.line(42, 33, 40, 38, POST[3]); a.line(42, 33, 46, 35, POST[3]); a.rect(37, 27, 1, 6, POST[3])
        a.box(37, 46, 16, 4, POST, 3); a.rect(38, 47, 14, 1, hot(5)); a.rect(42, 50, 6, 2, POST[2])
        a.outline("03040a"); a.save(name)
    a = Art(260, 184)  # The cone under it, in hard steps like the rest of the art.
    for y in range(184):
        half = 9 + y * .63
        for x in range(260):
            d = abs(x + .5 - 130) / half; t = (1 - y / 214) * (1 - d * .75) + (BAYER[y % 4][x % 4] - 7.5) / 16 * .1
            if d < 1 and t > 0: a.dot(x, y, "ffc85c", int(int(t * 6) / 6 * 96))
    a.save("light")


# --- The fight and the ending -----------------------------------------------

def strikes():
    """What crosses the lane, one row per side of HEXA and one for its own guess: high 96x58, low 96x34."""
    s = Art(192, 58 * 7)
    def put(a, x, y): s.im.alpha_composite(a.im, (x, y))
    for row in range(7):
        for low in (0, 1):
            h = 34 if low else 58; a = Art(96, h, True); mid = h // 2
            if row == 0:  # TRACE: striped barrier arm
                a.rect(0, mid - 9, 96, 18, "150b1f"); a.rect(0, mid - 8, 96, 16, "eba02e"); a.rect(0, mid - 8, 96, 3, "fff0a8"); a.rect(0, mid + 5, 96, 3, "8a4a1a")
                for x in range(0, 96, 24): a.poly([(x, mid + 8), (x + 9, mid - 8), (x + 20, mid - 8), (x + 11, mid + 8)], "1c1522")
                for x in range(4, 96, 24): a.poly([(x, mid + 8), (x + 16, mid + 8), (x + 1, h - 1)], "7f92ad"); a.line(x + 15, mid + 9, x + 1, h - 1, "e6eef4")
                if not low:
                    for x in range(4, 96, 24): a.poly([(x, mid - 9), (x + 16, mid - 9), (x + 1, 1)], "4e5d7b"); a.line(x + 15, mid - 10, x + 1, 1, "bccbd6")
            elif row == 1:  # GANTRY: lattice boom, or teeth of a stomp
                if low:
                    for x in range(0, 96, 16): a.poly([(x, h), (x + 7, 4 + x % 3 * 4), (x + 15, h)], "35527a"); a.line(x + 8, 5 + x % 3 * 4, x + 14, h - 1, "cfe2f2"); a.rect(x + 5, h - 9, 5, 9, "ffd05c")
                else:
                    for y, c in ((6, "ffd05c"), (h - 12, "eba02e")): a.rect(0, y - 1, 96, 8, "150b1f"); a.rect(0, y, 96, 6, c); a.rect(0, y, 96, 2, "fff0a8")
                    for x in range(0, 96, 24):
                        for t in (0, 1, 2): a.line(x + t, 12, x + 12 + t, h - 13, "b4661a" if t else "ffd05c"); a.line(x + 12 + t, h - 13, x + 24 + t, 12, "b4661a" if t else "ffd05c")
            elif row == 2:  # REGISTRAR: scan lines
                for y in range(h): a.rect(0, y, 96, 1, ("b98cff", "5b3f9a", "3a2768", "5b3f9a")[y % 4], 215)
                a.rect(0, mid - 2, 96, 5, "e7daff"); a.rect(0, mid, 96, 1, "ffffff"); a.rect(0, 0, 96, 2, "e7daff"); a.rect(0, h - 2, 96, 2, "e7daff")
                for x in range(0, 96, 32): a.hexagon(x + 16, mid, min(12, mid - 3), "ffffff")
            elif row == 3:  # CRUCIBLE: fire low, steam high
                rng = random.Random(4 + low)
                for k in range(26):
                    x, r = rng.randrange(96), rng.uniform(6, 12) * (.75 if low else 1.15); y = rng.randrange(int(r * .6), h - int(r * .4)) if not low else h - rng.randrange(2, 16)
                    for q, c in ((r, "8a2a12" if low else "8f8a98"), (r * .75, "ff8a2e" if low else "c3bfc9"), (r * .42, "ffe08a" if low else "f4f1f4")):
                        for v in range(-int(q), int(q) + 1): half = int((q * q - v * v) ** .5); a.rect(x - half + (r - q) * .4, y + v - (r - q) * .4, half * 2, 1, c)
            elif row == 4:  # REDACTOR: ink with torn paper edges
                a.rect(0, 5, 96, h - 10, "050506"); a.rect(0, 3, 96, 3, "f2e6bd"); a.rect(0, h - 6, 96, 3, "f2e6bd")
                for x in range(0, 96, 7): a.rect(x, 1 + x % 3, 4, 3, "d5c79a"); a.rect(x + 2, h - 5 + x % 3, 4, 2, "d5c79a")
                for x in range(3, 96, 32): a.poly([(x, mid + 7), (x + 26, mid - 9), (x + 22, mid + 3)], "bccbd6"); a.line(x, mid + 7, x + 26, mid - 9, "ffffff")
            elif row == 5:  # WARDEN: cannon beam between two bars
                for y, c in ((2, "7f92ad"), (h - 8, "4e5d7b")): a.rect(0, y, 96, 6, "0c0f1c"); a.rect(0, y + 1, 96, 4, c); a.rect(0, y + 1, 96, 1, "e6eef4")
                for q, c in ((mid - 9, "95194b"), (mid - 13, "ff3566"), (mid - 17, "ff86a0"), (mid - 22, "ffe9ec")):
                    if q > 0: a.rect(0, mid - q, 96, q * 2, c)
                if low: a.rect(0, mid - 5, 96, 10, "ff3566"); a.rect(0, mid - 2, 96, 4, "ffe9ec")
            else:  # HEXA's own tiles
                r = 17 if low else 19
                for y, off in (((mid, 0),) if low else ((16, 0), (h - 17, 16))):
                    for x in range(0, 96, 32): a.hexagon(x + 16 + off, y, r, "ffc4ce", "95194b"); a.hexagon(x + 16 + off, y, r - 5, "ff3d6e", "451d52"); a.hexagon(x + 16 + off, y, 5, "ffe0e4", "ff3d6e")
            put(a, low * 96, row * 58)
    s.save("strikes")


def votes():
    """Seven screens, dark above and lit below, each with its district's own sign."""
    s = Art(120 * 7, 168)
    for k in range(7):
        for on in (0, 1):
            x, y = k * 120, on * 84; edge, back, ink = (GOLD[4], GOLD[2], GOLD[5]) if on else (SLATE[2], NIGHT[1], NIGHT[3])
            s.rect(x + 2, y + 2, 116, 74, NIGHT[0]); s.rect(x + 4, y + 4, 112, 70, edge); s.rect(x + 7, y + 7, 106, 64, back); s.rect(x + 7, y + 7, 106, 2, GOLD[3] if on else NIGHT[2])
            for q in range(y + 12, y + 70, 4): s.rect(x + 7, q, 106, 1, "9a5430" if on else NIGHT[0])
            for q in (30, 86): s.rect(x + q, y + 76, 4, 8, SLATE[1])
            c = lambda px, py, w, h: s.rect(x + 60 + px, y + 39 + py, w, h, ink)
            hole = lambda px, py, w, h: s.rect(x + 60 + px, y + 39 + py, w, h, back)
            if k == 0: c(-17, -12, 34, 26); hole(-15, -2, 30, 2); hole(-2, -12, 4, 26)                                       # A parcel
            elif k == 1: c(-24, 8, 48, 4); c(-14, -18, 4, 34); c(10, -18, 4, 34); s.sag(x + 36, y + 47, x + 60, y + 22, 6, ink); s.sag(x + 60, y + 22, x + 84, y + 47, 6, ink); s.sag(x + 36, y + 48, x + 60, y + 23, 6, ink); s.sag(x + 60, y + 23, x + 84, y + 48, 6, ink)  # A bridge
            elif k == 2: c(-22, -13, 44, 27); hole(-19, -10, 38, 21); c(-15, -5, 30, 4); c(-15, 3, 20, 4)                        # A name tag, filled in
            elif k == 3: s.poly([(x + 60, y + 17), (x + 73, y + 36), (x + 72, y + 52), (x + 60, y + 60), (x + 48, y + 52), (x + 47, y + 36), (x + 54, y + 34)], ink); s.poly([(x + 60, y + 38), (x + 66, y + 49), (x + 60, y + 57), (x + 54, y + 49)], back)  # A flame
            elif k == 4: c(-20, -14, 14, 6); c(-20, -9, 40, 24); hole(-15, -3, 30, 2); hole(-15, 3, 30, 2); hole(-15, 9, 18, 2)       # A file
            elif k == 5: c(-17, -2, 34, 18); c(-11, -16, 4, 15); c(-11, -18, 22, 4); c(7, -16, 4, 6); hole(-2, 4, 4, 7)                 # A lock, open
            else: s.disc(x + 60, y + 34, 13, [ink] * 6); c(-6, 6, 12, 4); c(-5, 11, 10, 3); c(-3, 15, 6, 2)                          # A lamp
    s.save("votes")


def doorway():
    """The way out: 150x210, opening from (28, 26) to (122, 210), left clear for the light."""
    a = Art(150, 210)
    a.box(6, 6, 138, 204, SLATE, 2); a.box(0, 0, 150, 12, SLATE, 3); a.rect(22, 20, 106, 190, NIGHT[0])
    for x in (8, 130): a.rect(x, 16, 12, 190, SLATE[1]); a.rect(x + 11, 16, 1, 190, SLATE[4])
    for y in range(24, 206, 26):
        for x in (12, 134): a.rect(x, y, 4, 4, SLATE[4]); a.dot(x + 3, y, SLATE[5]); a.rect(x, y + 3, 4, 1, SLATE[2])
    a.outline("03040a")
    for y in range(26, 210):
        for x in range(28, 122): a.p[x, y] = (0, 0, 0, 0)
    a.save("doorway")
    b = Art(47, 184)  # One of its two leaves
    b.box(0, 0, 47, 184, SLATE, 1)
    for y in (8, 66, 124): b.rect(6, y, 35, 50, NIGHT[1]); b.rect(6, y + 49, 35, 1, SLATE[3]); b.rect(40, y, 1, 50, SLATE[2])
    b.save("leaf")
    # Shut, for the scene after it: the same frame with both leaves in.
    c = Art(150, 210)
    for x in range(150):
        for y in range(210):
            inside = 28 <= x < 122 and y >= 26
            c.p[x, y] = b.p[(x - 28) % 47, y - 26] if inside else a.p[x, y]
    c.save("doorway_shut")


def cake():
    """A slice on a plate, a bit squashed, saved for somebody."""
    a = Art(30, 20); CREAM = ["c98a94", "f0c4c0", "fff0e2"]
    a.rect(3, 16, 24, 2, SLATE[5]); a.rect(6, 18, 18, 1, SLATE[3])            # Plate
    a.rect(7, 8, 17, 8, "b8743c"); a.rect(7, 11, 17, 2, CREAM[2])              # Sponge and filling
    a.rect(6, 5, 18, 3, CREAM[2]); a.rect(8, 4, 15, 1, CREAM[2]); a.rect(6, 8, 2, 3, CREAM[2]); a.rect(13, 8, 2, 2, CREAM[1]); a.rect(20, 8, 2, 4, CREAM[1])
    a.rect(23, 6, 1, 10, "8a5228"); a.rect(7, 15, 17, 1, "8a5228")
    a.rect(17, 1, 4, 4, "e0344c"); a.dot(18, 2, "ffb0b8")                       # Cherry, off to one side
    a.outline("03040a"); a.save("cake")


def tank():
    a = Art(50, 70)
    a.box(6, 6, 38, 58, STEEL, 3); a.rect(9, 8, 7, 54, STEEL[2]); a.rect(33, 8, 6, 54, STEEL[5]); a.box(3, 14, 44, 6, IRON, 3); a.box(3, 48, 44, 6, IRON, 3); a.box(17, 0, 16, 7, IRON, 3); a.box(10, 63, 30, 6, IRON, 2)
    a.rect(14, 25, 22, 18, "0e3f4d"); a.rect(15, 32, 20, 10, "3ab8c8"); a.rect(15, 31, 20, 2, "b8f4f4"); a.outline("03040a"); a.save("tank")


if __name__ == "__main__":
    far(); mid(); near(); roof(); rubble(); deadcar(); fusebox(); shard(); cables(); deadsign(); shutter(); mattress(); substation(); doors(); lamps(); strikes(); fragments(); votes(); doorway(); cake(); tank()
