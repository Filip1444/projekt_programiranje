"""The Lowline: Vesper's home district at dusk. Backdrops, roof and props.

Light falls from the upper right, as on the runners. Warm colors belong to
residents; pink-red belongs to HEXA, whose mark is a hexagon inside a hexagon.
Rebuild: py DEBUG/art/c1/source/lowline.py
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[3] / "art/global/source"))
from artkit import *
import artkit

OUT = PREVIEWS
GAME = CHAPTER / "districts/lowline"


class Art(artkit.Art):
    def save(self, name): super().save("lowline", name)


# --- Backdrops, drawn at half size -----------------------------------------
# Each is drawn twice: at dusk, and after the power has gone. Then the sun is down as well.
OUT_OF_POWER = False

def after_dark(a, keep=()):
    """Everything turns the blue of night, but the colors in keep."""
    keep = {rgb(c) for c in keep}; a.p = a.im.load()
    for y in range(a.h):
        for x in range(a.w):
            r, g, b, alpha = a.p[x, y]
            if alpha and (r, g, b) not in keep:
                v = (r * .3 + g * .5 + b * .2) / 255; a.p[x, y] = mix(mix((r, g, b), rgb("060814"), .55), mix(rgb("070a18"), rgb("56608f"), min(1, v * 1.25)), .72) + (alpha,)


def finish(a, name, keep=()):
    if OUT_OF_POWER: after_dark(a, keep)
    a.save(name + ("_dark" if OUT_OF_POWER else ""))


def lights_out():
    global OUT_OF_POWER
    OUT_OF_POWER = True
    for draw in (far, mid, near, roof): draw()
    OUT_OF_POWER = False

def far():
    a = Art(640, 270, True)
    stops = [(0, "110a26"), (45, "231038"), (66, "44194c"), (86, "7a2b50"), (102, "b0474a"), (116, "dd7142"), (128, "f0914c"), (165, "8a3946"), (270, "2a1236")]
    if OUT_OF_POWER: stops = [(0, "05060f"), (50, "0b0d22"), (90, "161633"), (116, "28203f"), (132, "3a2744"), (165, "1d1836"), (270, "0c0b1c")]
    for y in range(270):
        for x in range(640):
            v = y + (BAYER[y % 4][x % 4] / 16 - .5) * 9; v = max(0, min(269, int(v / 7) * 7))
            for (y0, c0), (y1, c1) in zip(stops, stops[1:]):
                if y0 <= v <= y1: a.dot(x, y, mix(rgb(c0), rgb(c1), (v - y0) / (y1 - y0))); break
    rng = random.Random(5)
    for _ in range(46): a.dot(rng.randrange(640), rng.randrange(62), "b58ab0", rng.choice((70, 110, 170)))
    # Low sun, cut by smog.
    for y in range(-23, 24 if not OUT_OF_POWER else -23):
        half = int((23 * 23 - y * y) ** .5)
        if y in (5, 10, 11, 16, 17, 18): continue
        a.rect(438 - half, 106 + y, half * 2, 1, "ffc070" if y < 0 else "fba75c", 225)
    for x0, y0, w in ((60, 74, 120), (110, 79, 90), (300, 68, 150), (350, 73, 70), (520, 82, 110), (470, 94, 90), (10, 97, 100), (200, 91, 110)):
        for k in range(3): a.rect(x0 + k * 9, y0 - k, w - k * 26, 1, "4a3a66" if OUT_OF_POWER else "f08a5c", 80)
    # HEXA's towers stand over everything, six-sided at the crown.
    for tone, seed, lo, hi, base in (("8a3a4e", 11, 118, 142, 0), ("5a2448", 12, 128, 160, 1)):
        rng = random.Random(seed); x = 0
        while x < 640:
            w = min(rng.choice((18, 24, 30, 38)), 640 - x); top = rng.randrange(lo, hi)
            a.rect(x, top, w, 270 - top, tone); a.rect(x + w - 1, top, 1, 270 - top, mix(rgb(tone), rgb("e07a5a"), .28))
            if rng.random() < .5: a.rect(x + w // 2, top - 9, 1, 9, tone)
            if w > 20: a.rect(x + 5, top - 4, 8, 4, tone)
            for _ in range(5): a.rect(x + rng.randrange(2, max(3, w - 3)), top + rng.randrange(5, 60), 2, 1, "c56a4c", 130)
            x += w
        for cx, top, w in (((118, 44, 26), (566, 58, 22)) if not base else ((300, 72, 24),)):
            a.poly([(cx - w / 2, top + 8), (cx, top), (cx + w / 2, top + 8), (cx + w / 2, 270), (cx - w / 2, 270)], tone)
            a.rect(cx + w // 2 - 1, top + 8, 1, 200, mix(rgb(tone), rgb("e07a5a"), .3))
            for y in range(top + 34, 190, 12): a.rect(cx - w // 2 + 3, y, w - 6, 1, "32143a", 120)
            a.mark(cx, top + 20, 6, "d04a66", "f0808a")
    for y in range(190, 270): a.rect(0, y, 640, 1, "24102f", min(230, (y - 190) * 5))
    finish(a, "far", ("d04a66", "f0808a")); return a


def tank(a, x, y, ramp):
    for k in (1, 7, 13): a.rect(x + k, y + 15, 1, 9, ramp[0])
    a.line(x + 1, y + 23, x + 13, y + 16, ramp[0]); a.rect(x, y + 4, 15, 12, ramp[1])
    a.rect(x + 9, y + 4, 4, 12, ramp[2]); a.rect(x + 13, y + 4, 2, 12, ramp[3]); a.rect(x, y + 8, 15, 1, ramp[0]); a.rect(x, y + 13, 15, 1, ramp[0])
    a.poly([(x - 1, y + 4), (x + 7, y - 1), (x + 16, y + 4)], ramp[2])


def aerial(a, x, base, tall, c):
    a.rect(x, base - tall, 1, tall, c)
    for k, half in ((0, 4), (3, 6), (6, 3)): a.rect(x - half, base - tall + 1 + k, half * 2 + 1, 1, c)


def window(a, x, y, lit, wall, w=4, h=6):
    a.rect(x - 1, y - 1, w + 2, h + 2, mix(rgb(wall), rgb("0c0616"), .45))
    if lit:
        a.rect(x, y, w, h, lit); a.rect(x, y, w, 1, mix(rgb(lit), rgb("fff0c0"), .35)); a.rect(x + w // 2, y, 1, h, mix(rgb(lit), rgb(wall), .5))
    else: a.rect(x, y, w, h, mix(rgb(wall), rgb("0c0616"), .25))
    a.rect(x - 1, y + h + 1, w + 2, 1, mix(rgb(wall), rgb("d07a62"), .2))


def mid():
    a = Art(640, 270, True); rng = random.Random(23)
    ramp = ["1a0c28", "2c1437", "3a1b42", "56294d"]
    blocks = [(0, 58, 118), (58, 40, 144), (98, 72, 100), (170, 46, 138), (216, 34, 152), (250, 80, 112), (330, 44, 146), (374, 66, 98), (440, 38, 150), (478, 70, 108), (548, 48, 140), (596, 44, 126)]
    for i, (x, w, top) in enumerate(blocks):
        wall = ("2c1437", "331840", "28122f")[i % 3]; edge = mix(rgb(wall), rgb("e07a5a"), .34)
        a.rect(x, top, w, 270 - top, wall); a.rect(x, top, 2, 270 - top, mix(rgb(wall), rgb("0c0616"), .4))
        a.rect(x + w - 1, top, 1, 270 - top, edge); a.rect(x - 1, top, w + 2, 3, mix(rgb(wall), rgb("0c0616"), .25)); a.rect(x - 1, top, w + 2, 1, edge)
        for y in range(top + 11, 236, 14):
            for wx in range(x + 7, x + w - 7, 11):
                k = rng.random(); glow = "d9854a" if k < .13 else ("b05a48" if k < .24 else ("8a3f58" if k < .28 else None))
                window(a, wx, y, glow if y < 172 and not OUT_OF_POWER else None, wall)
            if rng.random() < .3: a.rect(x + 5, y + 9, w - 12, 1, mix(rgb(wall), rgb("d07a62"), .22))
        if i % 3 == 0: tank(a, x + 9, top - 24, ramp)
        if i % 3 == 1: aerial(a, x + w // 2, top, 17, "2c1437")
        if i % 4 == 2:
            a.rect(x + w - 22, top - 9, 14, 9, wall); a.rect(x + w - 22, top - 9, 14, 1, edge); a.rect(x + w - 9, top - 9, 1, 9, edge); aerial(a, x + 14, top, 12, "2c1437")
    # Permit offices: a screen that only ever shows the mark.
    for x, y in ((290, 131), (513, 127)):
        a.rect(x - 15, y - 12, 31, 25, "150920"); a.rect(x - 13, y - 10, 27, 21, "4a1534"); a.rect(x - 13, y - 10, 27, 1, "7e2544")
        for k in range(y - 8, y + 10, 3): a.rect(x - 13, k, 27, 1, "3e102e")
        if not OUT_OF_POWER: a.mark(x, y, 7, "c23a5c", "ee7c86")
        a.rect(x - 1, y + 13, 2, 7, "150920")
        if not OUT_OF_POWER: a.glow(x, y, 24, "c23a5c", .16)
    for y in range(168, 270): a.rect(0, y, 640, 1, "190b26", min(215, (y - 168) * 7))
    finish(a, "mid"); return a


def wash(a, x0, y0, x1, y1, drop, seed, tones):
    rng = random.Random(seed); ys = a.sag(x0, y0, x1, y1, drop, "6a3a55"); x = x0 + 7
    while x < x1 - 12:
        w, h, kind = rng.choice((6, 8, 10)), rng.choice((9, 12, 14)), rng.choice("scl"); c = rgb(rng.choice(tones)); y = ys[int(x)] + 1; dark = mix(c, rgb("1a0c28"), .35)
        if kind == "s":  # Shirt
            a.rect(x - 2, y, w + 4, 3, c); a.rect(x, y, w, h - 2, c); a.rect(x, y, 2, h - 2, dark)
        elif kind == "l":  # Trousers
            a.rect(x, y, w, 3, c); a.rect(x, y, w // 2 - 1, h, dark); a.rect(x + w // 2 + 1, y, w // 2 - 1, h, c)
        else:
            a.rect(x, y, w, h - 1, c); a.rect(x + 1, y + h - 1, w - 2, 1, dark); a.rect(x, y, 1, h - 1, dark); a.rect(x + w // 2, y + 2, 1, h - 3, dark)
        a.dot(x, y - 1, "e6b48a"); a.dot(x + w - 1, y - 1, "e6b48a"); x += w + rng.choice((4, 6, 11))


def lantern(a, x, y, c="e8803f"):
    a.rect(x, y - 3, 1, 3, "3a1b42"); a.rect(x - 2, y, 5, 1, "4e2430"); a.rect(x - 3, y + 1, 7, 5, c); a.rect(x - 1, y + 1, 1, 5, mix(rgb(c), rgb("5e1d35"), .4))
    a.rect(x + 1, y + 2, 2, 3, c if OUT_OF_POWER else "ffcf7c"); a.rect(x - 2, y + 6, 5, 1, "7e3d32"); a.dot(x, y + 7, "7e3d32")


def near():
    a = Art(640, 270, True); rng = random.Random(31)
    blocks = [(0, 92, 142), (92, 60, 160), (152, 104, 128), (256, 70, 158), (326, 96, 138), (422, 54, 164), (476, 100, 132), (576, 64, 156)]
    for i, (x, w, top) in enumerate(blocks):
        wall = ("1b0d29", "1f102d", "180b25")[i % 3]; edge = mix(rgb(wall), rgb("f08a5c"), .36)
        a.rect(x, top, w, 270 - top, wall); a.rect(x, top, 2, 270 - top, "110719")
        a.rect(x - 2, top, w + 4, 4, "241230"); a.rect(x - 2, top, w + 4, 1, edge); a.rect(x + w - 1, top + 4, 1, 24, mix(rgb(wall), rgb("f08a5c"), .2))
        # Below the skyline: closed shutters only, barely there.
        for y in range(top + 13, 262, 24):
            for wx in range(x + 10, x + w - 14, 22):
                a.rect(wx, y, 11, 13, "140820")
                for k in range(2, 13, 3): a.rect(wx + 1, y + k, 9, 1, "20112e")
        if top < 145:
            wx = x + rng.randrange(20, w - 30); a.rect(wx, top + 9, 9, 8, "3a1626"); a.rect(wx + 1, top + 10, 7, 6, "1a0c28" if OUT_OF_POWER else "a85a3c"); a.rect(wx + 1, top + 10, 7, 1, "241230" if OUT_OF_POWER else "d58a52"); a.rect(wx + 4, top + 10, 1, 6, "5e2a30")
    for x, y in ((22, 142), (182, 128), (360, 138), (520, 132)): tank(a, x, y - 24, ["12081c", "1f102d", "2b1739", "5a2c46"])
    for x, base, tall in ((70, 142, 26), (232, 128, 22), (402, 138, 28), (556, 132, 24), (110, 160, 14), (440, 164, 16)): aerial(a, x, base, tall, "241230")
    tones = ("8a4048", "a2654e", "6b3a5c", "9c7a68", "7c3040")
    wash(a, 70, 119, 164, 113, 9, 1, tones); wash(a, 246, 112, 338, 119, 9, 2, tones); wash(a, 402, 114, 488, 112, 10, 3, tones)
    ys = a.sag(556, 112, 711, 120, 12, "4e2742")
    for x in range(568, 706, 17): lantern(a, x, ys[x] + 3, "d9703c" if x % 2 else "c4524a")
    finish(a, "near"); return a


def roof():
    a = Art(96, 200, True); rng = random.Random(3)
    a.rect(0, 0, 96, 200, "1c0f2a")
    a.rect(0, 0, 96, 2, "ffb878"); a.rect(0, 2, 96, 2, "c76a50"); a.rect(0, 4, 96, 6, "6b3346"); a.rect(0, 10, 96, 1, "431f38"); a.rect(0, 11, 96, 4, "120819"); a.rect(0, 15, 96, 1, "160a20")
    for x in (0, 32, 64): a.rect(x, 2, 1, 8, "3a1a33"); a.rect(x + 31, 2, 1, 7, "8f4750")
    for x, w in ((9, 5), (43, 7), (74, 4)): a.rect(x, 6, w, 1, "4c243b")
    for y in range(18, 200, 7):  # Brick
        off = 6 if (y // 7) % 2 else 0
        a.rect(0, y, 96, 1, "150a21")
        for x in range(off, 96 + off, 12):
            a.rect(x, y, 1, 7, "150a21")
            if rng.random() < .16: a.rect(x + 1, y + 1, 11, 6, rng.choice(("251334", "190d26", "22112f")))
            if rng.random() < .25: a.rect(x + 1, y + 1, 11, 1, "2c1839")
    for y, lit in ((36, not OUT_OF_POWER), (104, False)):
        a.rect(14, y - 3, 30, 40, "0f0717"); a.rect(12, y + 36, 34, 3, "38203f"); a.rect(12, y + 36, 34, 1, "553050")
        a.rect(17, y, 24, 33, "47202f" if lit else "170c22"); a.rect(28, y, 2, 33, "0f0717"); a.rect(17, y + 15, 24, 2, "0f0717")
        if lit:
            a.rect(17, y, 11, 15, "552535"); a.rect(30, y, 11, 15, "612c37"); a.rect(17, y, 24, 2, "743a3a")
            a.rect(33, y + 24, 5, 9, "2c1428"); a.rect(32, y + 20, 7, 5, "33203a")  # Plant on the sill
        else:
            for k in range(2, 33, 4): a.rect(17, y + k, 24, 1, "211230")
    a.rect(74, 16, 5, 184, "2a1838"); a.rect(78, 16, 1, 184, "4a2a48"); a.rect(74, 16, 1, 184, "140a1e")
    for y in (40, 96, 152): a.rect(72, y, 9, 4, "38203f"); a.rect(72, y, 9, 1, "5a3450")
    a.im = a.im.convert("RGBA"); finish(a, "roof"); return a


def mabel():
    """Old Mabel at her window, one floor below the roof. Four frames of one long wave."""
    sheet = Art(26 * 4, 32)
    for k in range(4):
        a = Art(26, 32); up = (0, 1, 2, 1)[k]
        a.rect(1, 0, 24, 29, "2c1437"); a.rect(1, 0, 24, 1, "7e3d32"); a.rect(3, 2, 20, 25, "ffc070"); a.rect(3, 2, 20, 3, "ffe0a0"); a.rect(3, 21, 20, 6, "e8944c")
        for x, w in ((3, 3), (20, 3)): a.rect(x, 2, w, 19, "a8453f"); a.rect(x + w - 1, 2, 1, 19, "c65140")  # Curtains, tied back
        a.rect(3, 20, 2, 7, "a8453f"); a.rect(21, 20, 2, 7, "a8453f")
        dark = "2a1030"
        a.rect(9, 9, 6, 7, dark); a.rect(8, 10, 8, 5, dark); a.rect(7, 7, 4, 4, dark); a.rect(6, 8, 6, 2, dark)  # Head, and a bun at the back of it
        a.poly([(7, 27), (7, 19), (9, 16), (14, 16), (17, 19), (17, 27)], dark); a.rect(9, 17, 5, 1, "7a3b4a")  # A shawl
        # The arm from the elbow up.
        a.line(16, 19, 18, 16, dark); a.line(16, 20, 19, 16, dark); tip = (17, 19, 21)[up]
        a.line(18, 16, tip, 10, dark); a.line(19, 16, tip + 1, 10, dark); a.rect(tip - 1, 7, 3, 4, dark)
        a.rect(0, 27, 26, 3, "4e2430"); a.rect(0, 27, 26, 1, "c07048"); a.rect(2, 23, 5, 4, "7e3d32"); a.rect(3, 20, 1, 3, "3f6a44"); a.rect(5, 21, 1, 2, "5f8a4c")
        sheet.im.alpha_composite(a.im, (k * 26, 0))
    sheet.save("mabel")


# --- Things to jump, 48x53 --------------------------------------------------

def stall():
    a = Art(48, 53)
    a.box(1, 25, 46, 27, WOOD, 2)
    for y in (33, 42): a.rect(2, y, 44, 1, WOOD[0]); a.rect(2, y + 1, 44, 1, WOOD[3])
    for x in (1, 22, 42): a.box(x, 25, 5, 27, WOOD, 3)
    for x in (3, 24, 44):
        for y in (28, 37, 47): a.dot(x, y, WOOD[0])
    for k, (x, y, r, ramp) in enumerate(((7, 20, 5, CLAY), (17, 20, 5, GOLD), (27, 20, 5, CLAY), (38, 20, 5, GOLD), (12, 12, 5, GOLD), (22, 12, 5, CLAY), (33, 12, 5, GOLD), (17, 6, 4.6, CLAY), (27, 6, 4.6, GOLD))):
        a.disc(x, y, r + .9, [INK] * 6); a.disc(x, y, r, ramp, 1, 5); a.dot(x - 1, y - r + 1, "5f8a4c"); a.dot(x, y - r, "8fb85e")
    a.rect(1, 23, 46, 3, WOOD[1]); a.rect(1, 23, 46, 1, WOOD[5])
    a.rect(9, 36, 11, 4, CREAM[3]); a.rect(9, 36, 11, 1, CREAM[5]); a.rect(11, 38, 6, 1, CREAM[1])
    a.outline(); a.save("stall"); return a


def turnstile():
    a = Art(48, 53)
    a.box(1, 48, 46, 5, IRON, 2)
    for y, c in ((17, 3), (27, 3), (37, 3)):  # Barred lane behind the beam
        a.rect(20, y, 26, 5, INK); a.rect(20, y + 1, 26, 3, ALARM[1]); a.rect(20, y + 2, 26, 1, ALARM[c]); a.rect(24, y + 2, 18, 1, ALARM[4])
    a.box(42, 7, 5, 42, STEEL, 2); a.rect(42, 5, 5, 3, ALARM[2]); a.rect(43, 5, 4, 1, ALARM[4])
    for y in (18, 28, 38): a.rect(41, y, 2, 3, ALARM[5])
    a.box(2, 4, 20, 45, STEEL, 2); a.box(1, 1, 22, 5, STEEL, 3); a.rect(3, 6, 18, 1, STEEL[0])
    a.rect(5, 9, 14, 15, INK); a.rect(6, 10, 12, 13, ALARM[0]); a.mark(12, 16, 5, ALARM[3], ALARM[4])
    a.rect(6, 28, 12, 2, STEEL[0]); a.rect(6, 30, 12, 1, STEEL[4]); a.rect(6, 34, 5, 6, CREAM[3]); a.rect(6, 34, 5, 1, CREAM[5])  # Permit slot
    for y in (43, 45): a.rect(6, y, 12, 1, STEEL[0])
    a.outline(); a.save("turnstile"); return a


def aircon():
    a = Art(48, 53)
    for x in (4, 38): a.box(x, 46, 6, 7, IRON, 2)
    a.box(1, 8, 46, 39, CREAM, 2); a.rect(2, 9, 44, 2, CREAM[3]); a.rect(2, 44, 44, 2, CREAM[1])
    a.disc(17, 27.5, 14.5, [INK] * 6); a.disc(17, 27.5, 13.4, IRON, 0, 1)
    for y in range(14, 42):
        for x in range(3, 32):
            dx, dy = x + .5 - 17, y + .5 - 27.5; d = hypot(dx, dy)
            if d > 13: continue
            turn = (atan2(dy, dx) / (2 * pi) * 5 + d * .045) % 1
            if d < 12 and turn < .56: a.dot(x, y, IRON[4 if turn < .14 else 3])
            if 8 <= d < 9: a.dot(x, y, IRON[1])
    for k in range(180):
        t = k * pi / 90; a.dot(17 + 13.8 * cos(t), 27.5 + 13.8 * sin(t), CREAM[5] if cos(t) * .5 - sin(t) * .6 > .3 else CREAM[1])
    a.disc(17, 27.5, 3, CREAM, 1, 4)
    for y in range(15, 38, 4): a.rect(35, y, 9, 2, CREAM[0]); a.rect(35, y + 2, 9, 1, CREAM[4])
    a.rect(36, 41, 3, 2, GOLD[4]); a.rect(41, 41, 3, 2, CREAM[0])
    a.box(28, 1, 16, 7, IRON, 2); a.rect(31, 3, 10, 1, IRON[0]); a.rect(31, 5, 10, 1, IRON[0]); a.rect(6, 4, 3, 5, WOOD[3]); a.rect(6, 3, 18, 2, WOOD[4]); a.rect(6, 5, 18, 1, WOOD[2])
    for x, y in ((3, 44), (4, 41), (3, 42)): a.dot(x, y, WOOD[3])
    a.outline(); a.save("aircon"); return a


def net():
    """TRACE's snare, open and waiting: mesh strung between four claws."""
    a = Art(48, 53)
    tips = [(3, 8), (16, 2), (31, 2), (44, 8)]; feet = [(9, 43), (19, 41), (28, 41), (38, 43)]
    for r in range(1, 6):
        ring = [(t[0] + (f[0] - t[0]) * r / 6, t[1] + (f[1] - t[1]) * r / 6) for t, f in zip(tips, feet)]
        for p, q in zip(ring, ring[1:]): a.sag(round(p[0]), round(p[1]), round(q[0]), round(q[1]), 2, ALARM[3 if r < 3 else 2])
    for k in range(1, 9):
        s = k / 9 * 3; i = min(2, int(s)); f = s - i
        t = tips[i][0] + (tips[i + 1][0] - tips[i][0]) * f, tips[i][1] + (tips[i + 1][1] - tips[i][1]) * f + 5; b = feet[i][0] + (feet[i + 1][0] - feet[i][0]) * f, 42
        a.line(*t, *b, ALARM[2])
    for (tx, ty), (fx, fy), out in zip(tips, feet, (-3, -1, 1, 3)):
        mx, my = (tx + fx) / 2 + out, (ty + fy) / 2
        for d in range(3): a.line(fx + d - 1, fy, mx + d - 1, my, STEEL[(1, 3, 4)[d]]); a.line(mx + d - 1, my, tx + d - 1, ty, STEEL[(1, 3, 5)[d]])
        a.rect(tx - 1, ty - 2, 3, 3, ALARM[5]); a.rect(tx - 1, ty + 1, 3, 1, ALARM[3])
    a.poly([(3, 53), (8, 41), (40, 41), (45, 53)], STEEL[2]); a.rect(8, 40, 32, 2, STEEL[5]); a.line(40, 41, 44, 52, STEEL[4]); a.line(8, 41, 3, 52, STEEL[1]); a.rect(3, 52, 42, 1, STEEL[1])
    a.hexagon(23.5, 46.5, 5, ALARM[3], ALARM[0]); a.hexagon(23.5, 46.5, 2, ALARM[5], ALARM[5])
    for x in (10, 14, 32, 36): a.rect(x, 45, 2, 5, ALARM[2]); a.dot(x + 1, 45, ALARM[4])
    a.outline(); a.save("net"); return a


def wire():
    a = Art(48, 53)
    a.box(6, 45, 36, 8, IRON, 2); a.box(8, 12, 30, 34, IRON, 3); a.box(6, 9, 34, 4, IRON, 3)
    a.rect(11, 16, 24, 26, INK)
    for x, c in ((14, CLAY[3]), (19, GOLD[3]), (24, CREAM[3]), (29, CLAY[2])):
        a.box(x - 1, 19, 4, 7, IRON, 2); a.line(x, 26, x + (3 if x < 20 else -2), 34, c); a.line(x + (3 if x < 20 else -2), 34, x, 41, c)
    a.box(1, 14, 8, 30, IRON, 2); a.rect(3, 20, 4, 1, GOLD[4]); a.poly([(3, 30), (6, 23), (6, 30)], GOLD[4])  # Door hanging open
    a.sag(35, 41, 46, 52, 3, CLAY[3]); a.sag(35, 42, 45, 53, 3, CLAY[1]); a.line(14, 9, 12, 1, INK); a.line(15, 9, 13, 1, CLAY[3]); a.line(30, 9, 33, 0, GOLD[3])
    for bolt in (((22, 25), (28, 18), (31, 22), (45, 13)), ((23, 27), (31, 30), (33, 27), (45, 35)), ((14, 2), (19, 6), (23, 2), (28, 6), (32, 2))):
        for p, q in zip(bolt, bolt[1:]): a.line(p[0], p[1] + 1, q[0], q[1] + 1, GOLD[3])
        for p, q in zip(bolt, bolt[1:]): a.line(*p, *q, GOLD[5])
    a.disc(22.5, 26, 4, [GOLD[4]] * 6); a.disc(22.5, 26, 2.6, [GOLD[5]] * 6)
    for x, y in ((43, 12), (45, 31), (40, 7), (3, 6), (7, 3), (22, 8)): a.rect(x, y, 2, 1, GOLD[4])
    a.outline(); a.save("wire"); return a


# --- Things to slide under, 94x166 ------------------------------------------
# A cable crosses rows 4-5 at full width, so neighbours can join onto it.

def cable(a):
    a.rect(0, 4, 94, 1, IRON[4]); a.rect(0, 5, 94, 1, IRON[2]); a.rect(0, 6, 94, 1, INK)


def cloth(a, x, w, top, ramp, folds, pattern=None, seed=0):
    for i in range(w):
        bend = sin(i / w * pi * folds + seed); foot = 163 + round(1.4 * sin(i / w * pi * folds + seed + 1.2)); drop = round(1.2 * abs(sin(i / w * pi * 3)))
        tone = max(1, min(4, round(2.7 + 1.5 * bend + (.5 if i > w - 6 else 0) - (.8 if i < 4 else 0))))
        for y in range(top + drop, foot + 1):
            c = ramp[tone]
            if pattern:
                alt = pattern(i, y - top)
                if alt: c = alt[tone]
            if y >= foot - 2: c = ramp[max(0, tone - 1)]
            if y == top + drop: c = ramp[min(5, tone + 1)]
            a.dot(x + i, y, c)
        a.dot(x + i, foot + 1, INK)
    for i in (0, w - 1): a.rect(x + i, top, 1, 87, INK)


def laundry():
    a = Art(94, 166); cable(a)
    for x, y in ((8, 75), (47, 79), (86, 75)):
        a.line(x, 7, x, y, INK); a.line(x + 1, 7, x + 1, y, CREAM[2]); a.disc(x + 1, 6, 3, IRON, 1, 5)
    ys = a.sag(0, 74, 93, 74, 5, CREAM[3]); a.sag(0, 75, 93, 75, 5, INK)
    cloth(a, 32, 32, 78, CREAM, 4, lambda i, y: GOLD if y % 22 in (10, 11, 12) else None, .4)
    cloth(a, 1, 34, 77, CLAY, 5, lambda i, y: CREAM if y in range(66, 71) or y in range(74, 76) else None, 1)
    def quilt(i, y):
        k = (i // 11 + y // 14) % 3
        if i % 11 == 0 or y % 14 == 0: return [PLUM[0]] * 6
        return (GOLD, CLAY, None)[k]
    cloth(a, 60, 33, 77, PLUM, 4, quilt, 2.2)
    for x in (4, 30, 38, 58, 64, 89): a.rect(x - 1, ys[x] - 3, 3, 8, INK); a.rect(x, ys[x] - 3, 1, 8, WOOD[5]); a.dot(x, ys[x] + 1, WOOD[2])
    a.save("laundry"); return a


def scanner():
    a = Art(94, 166); cable(a)
    for x in (18, 70):  # Drop arms
        a.box(x, 3, 7, 77, STEEL, 2); a.rect(x + 3, 8, 1, 68, STEEL[1])
        for y in range(18, 74, 14): a.rect(x, y, 7, 2, STEEL[0]); a.rect(x, y + 2, 7, 1, STEEL[4])
    a.line(25, 74, 46, 52, STEEL[3]); a.line(25, 75, 46, 53, STEEL[1]); a.line(70, 74, 48, 52, STEEL[4]); a.line(70, 75, 48, 53, STEEL[1]); a.rect(24, 50, 47, 3, STEEL[2]); a.rect(24, 50, 47, 1, STEEL[4])
    a.poly([(1, 88), (9, 78), (85, 78), (93, 88), (93, 148), (1, 148)], STEEL[2]); a.rect(9, 78, 76, 2, STEEL[5]); a.line(85, 79, 92, 88, STEEL[5]); a.rect(91, 88, 2, 60, STEEL[4]); a.rect(1, 88, 2, 60, STEEL[1]); a.line(1, 88, 9, 79, STEEL[3])
    a.rect(3, 90, 88, 1, STEEL[1]); a.rect(3, 91, 88, 1, STEEL[3])
    a.rect(25, 94, 44, 46, INK); a.rect(27, 96, 40, 42, ALARM[0])
    for y in range(97, 138, 3): a.rect(27, y, 40, 1, "2c0722")
    a.hexagon(47, 117, 17, ALARM[2]); a.hexagon(47, 117, 16, ALARM[3]); a.hexagon(47, 117, 8, ALARM[4], ALARM[2]); a.hexagon(47, 117, 3, ALARM[5], ALARM[5]); a.glow(47, 117, 24, ALARM[3], .22)
    for x in (7, 75):
        for y in range(98, 122, 5): a.rect(x, y, 12, 2, STEEL[0]); a.rect(x, y + 2, 12, 1, STEEL[4])
        a.rect(x, 128, 12, 8, STEEL[1]); a.rect(x + 2, 130, 3, 3, ALARM[3]); a.rect(x + 7, 130, 3, 3, ALARM[1])
    a.rect(1, 143, 92, 6, STEEL[1])
    for x in range(-6, 94, 12): a.poly([(min(93, max(1, x + d)), y) for d, y in ((0, 148), (5, 143), (11, 143), (6, 148))], ALARM[2])
    a.rect(1, 149, 92, 2, INK); a.rect(3, 150, 88, 8, STEEL[1]); a.rect(3, 150, 88, 1, STEEL[3])
    for x in range(6, 88, 10): a.rect(x, 152, 7, 6, INK); a.rect(x + 1, 154, 5, 4, ALARM[4])
    a.rect(3, 158, 88, 7, ALARM[2]); a.rect(3, 160, 88, 3, ALARM[3]); a.rect(3, 161, 88, 1, ALARM[5])
    a.outline(); a.save("scanner"); return a


def sign():
    a = Art(94, 166); cable(a)
    for x in (12, 80):
        for y in range(7, 78, 6): a.rect(x - 1, y, 4, 5, INK); a.rect(x, y, 2, 4, STEEL[4 if y % 12 < 6 else 3])
    a.box(1, 78, 92, 87, IRON, 2); a.rect(3, 80, 88, 2, IRON[4]); a.rect(5, 83, 84, 77, INK); a.rect(6, 84, 82, 75, "2a1029")
    for y in range(86, 158, 4): a.rect(6, y, 82, 1, "230c24")
    for x in range(7, 90, 8): a.rect(x, 162, 3, 2, GOLD[5] if x % 16 < 8 else GOLD[3]); a.rect(x, 79, 3, 1, GOLD[4])

    def tube(pts, ramp):
        for d in ((-1, 0), (1, 0), (0, -1), (0, 1), (1, 1)):
            for p, q in zip(pts, pts[1:]): a.line(p[0] + d[0], p[1] + d[1], q[0] + d[0], q[1] + d[1], ramp[3])
        for p, q in zip(pts, pts[1:]): a.line(*p, *q, ramp[5])
    a.glow(47, 130, 34, CLAY[3], .30)
    tube([(20, 122), (74, 122), (71, 134), (62, 145), (32, 145), (23, 134), (20, 122)], CLAY)  # A bowl of soup
    tube([(36, 151), (58, 151)], CLAY)
    for x in (34, 47, 60): tube([(x, 116), (x - 3, 111), (x + 3, 104), (x, 98)], GOLD)
    tube([(58, 121), (80, 92)], PLUM); tube([(64, 121), (84, 96)], PLUM)
    a.outline(); a.save("sign"); return a


# --- Set pieces ---------------------------------------------------------------

def wreck():
    """What the water brings: a barrel, stall planks and somebody's awning."""
    a = Art(48, 53)
    a.poly([(2, 50), (6, 17), (10, 16), (8, 51)], WOOD[2]); a.line(6, 17, 3, 49, WOOD[4])
    a.poly([(36, 51), (42, 9), (46, 10), (42, 51)], WOOD[2]); a.line(45, 11, 42, 48, WOOD[4])
    a.poly([(1, 34), (45, 22), (46, 27), (2, 39)], WOOD[3]); a.line(1, 34, 45, 22, WOOD[5]); a.line(2, 39, 46, 27, WOOD[0])
    for x, y in ((6, 35), (24, 30), (42, 25)): a.dot(x, y, WOOD[0])
    for y in range(14, 52):  # Barrel, on its end and leaning
        half = 11 + (2 if 24 < y < 42 else (1 if 18 < y < 48 else 0)); mid = 23 + (33 - y) // 12
        for x in range(mid - half, mid + half + 1):
            t = (x - mid + half) / (half * 2); a.dot(x, y, WOOD[min(4, 1 + int(t * 4))] if (x - mid) % 6 else WOOD[0])
    for y in (19, 33, 46): a.rect(12, y, 25, 3, IRON[1]); a.rect(12, y, 25, 1, IRON[4])
    a.rect(14, 12, 21, 3, WOOD[1]); a.rect(14, 12, 21, 1, WOOD[5])
    a.poly([(8, 13), (26, 5), (40, 11), (38, 16), (27, 11), (12, 20)], CLAY[3]); a.line(8, 13, 26, 5, CLAY[5]); a.line(26, 5, 40, 11, CLAY[4])
    for x in (15, 23, 32): a.line(x, 12, x + 3, 8, CREAM[4])
    a.outline(); a.save("wreck"); return a


def watertank():
    """The market's tank, split by TRACE's claws. High enough to run under."""
    a = Art(150, 250); wood = [mix(rgb(c), rgb("1c0f2a"), .30) for c in WOOD]; iron = [mix(rgb(c), rgb("1c0f2a"), .25) for c in IRON]
    for x in (16, 126):  # Legs and braces
        a.rect(x, 138, 8, 112, iron[1]); a.rect(x + 6, 138, 2, 112, iron[4]); a.rect(x - 5, 244, 18, 6, iron[2]); a.rect(x - 5, 244, 18, 1, iron[4])
    for x in (50, 94): a.rect(x, 138, 4, 112, iron[0])
    for k in (0, 1, 2): a.line(20, 146 + k, 128, 176 + k, iron[2 if k else 4]); a.line(128, 146 + k, 20, 176 + k, iron[1 if k else 3])
    a.box(4, 130, 142, 9, iron, 2)
    for y in range(34, 131):  # Staves round a drum
        for x in range(12, 138):
            t = (x - 12) / 126; shade = 1 + int((t ** 1.4) * 3.4)
            a.dot(x, y, wood[0] if x % 9 == 3 else wood[min(4, shade + (1 if x % 9 == 4 else 0))])
    for y in (44, 74, 104, 122): a.rect(11, y, 128, 4, iron[1]); a.rect(11, y, 128, 1, iron[3]); a.rect(108, y, 24, 1, "ffb878")
    a.poly([(4, 36), (70, 4), (80, 4), (146, 36)], CLAY[1]); a.poly([(76, 5), (80, 4), (146, 36), (100, 36)], CLAY[2]); a.line(80, 4, 146, 35, "ffb878"); a.rect(4, 35, 142, 3, INK); a.rect(4, 34, 142, 1, CLAY[3])
    a.rect(71, 0, 8, 5, iron[2]); a.rect(71, 0, 8, 1, iron[4])
    a.rect(60, 56, 30, 14, INK); a.rect(61, 57, 28, 12, CREAM[1]); a.rect(61, 57, 28, 1, CREAM[3])  # Painted plate: a drop
    a.poly([(75, 58), (79, 65), (71, 65)], GOLD[4]); a.rect(72, 64, 7, 3, GOLD[4])
    # Three claw marks. The lowest has gone right through.
    for k, y in enumerate((52, 72, 94)): a.poly([(12, y + 10), (40, y), (52, y + 1), (40, y + 6), (12, y + 18)], INK); a.line(14, y + 9, 46, y, wood[4])
    a.poly([(11, 100), (26, 96), (38, 103), (34, 120), (22, 128), (11, 126)], INK); a.poly([(11, 106), (24, 102), (31, 107), (28, 118), (11, 122)], "4a2c50")
    for q in (((11, 99), (27, 94)), ((35, 102), (41, 97)), ((33, 121), (40, 127)), ((21, 128), (18, 135))): a.line(*q[0], *q[1], wood[4])
    a.outline(); a.save("watertank"); return a


def transformer():
    a = Art(70, 230)
    a.box(1, 216, 68, 14, IRON, 2); a.box(5, 128, 60, 89, STEEL, 2); a.box(3, 122, 64, 7, STEEL, 3)
    a.rect(11, 136, 48, 60, STEEL[1]); a.rect(11, 136, 48, 1, INK); a.rect(35, 136, 1, 60, INK)
    for y in range(142, 164, 4): a.rect(15, y, 16, 2, STEEL[0]); a.rect(40, y, 15, 2, STEEL[0]); a.rect(15, y + 2, 16, 1, STEEL[3]); a.rect(40, y + 2, 15, 1, STEEL[3])
    a.poly([(23, 169), (32, 188), (14, 188)], GOLD[4]); a.poly([(23, 174), (28, 186), (18, 186)], INK); a.rect(23, 178, 1, 5, GOLD[4]); a.rect(40, 172, 4, 9, STEEL[4])
    a.mark(51, 180, 5, ALARM[2], ALARM[3])
    a.rect(5, 201, 60, 11, GOLD[4])
    for x in range(-6, 66, 14): a.poly([(min(65, max(5, x + d)), y) for d, y in ((0, 212), (7, 201), (14, 201), (7, 212))], INK)
    for x in range(7, 62, 8): a.box(x, 62, 7, 60, IRON, 2); a.rect(x + 4, 64, 2, 56, IRON[4])  # Cooling fins
    a.box(3, 56, 64, 7, STEEL, 3); a.box(3, 90, 64, 4, STEEL, 2)
    for x in (12, 32, 52):  # Ceramic insulators
        a.rect(x + 1, 6, 4, 50, INK)
        for y in range(18, 56, 8): a.box(x - 3, y, 12, 5, CLAY, 3); a.rect(x - 1, y + 5, 8, 3, CLAY[1])
        a.disc(x + 3, 10, 6, GOLD, 1, 5)
    for x0 in (15, 35):
        pts = [(x0 + 4, 9), (x0 + 8, 4), (x0 + 10, 13), (x0 + 13, 6), (x0 + 17, 10)]
        for p, q in zip(pts, pts[1:]): a.line(p[0], p[1] + 1, q[0], q[1] + 1, GOLD[3]); a.line(*p, *q, GOLD[5])
    a.line(4, 56, 1, 2, INK); a.line(5, 56, 2, 2, IRON[4]); a.line(65, 56, 68, 2, INK); a.line(64, 56, 67, 2, IRON[4])
    a.outline(); a.save("transformer"); return a


def awning():
    a = Art(150, 64)
    for x in (8, 71, 136):
        a.box(x, 16, 6, 48, WOOD, 2); a.rect(x - 2, 61, 10, 3, WOOD[1]); a.rect(x - 2, 61, 10, 1, WOOD[4])
    for x, s in ((14, 1), (135, -1)): a.line(x, 44, x + 14 * s, 30, WOOD[3]); a.line(x, 45, x + 14 * s, 31, WOOD[0])
    for x in range(150):
        k = x // 15; ramp = CLAY if k % 2 == 0 else CREAM; i = x % 15; drop = round(5 * (1 - ((i - 7) / 7.5) ** 2) ** .5) if abs(i - 7) < 7.5 else 0
        for y in range(12, 34 + drop):
            tone = 5 if y < 14 else (4 if y < 18 else 3)
            if y >= 27: tone = 3 if i > 3 else 2
            if y in (25, 26): tone = 1
            if i == 0: tone = max(1, tone - 1)
            a.dot(x, y, ramp[tone])
        a.dot(x, 34 + drop - 1, GOLD[4]); a.dot(x, 34 + drop, INK)
    a.rect(0, 11, 150, 1, INK); a.rect(0, 12, 1, 23, INK); a.rect(149, 12, 1, 23, INK)
    for x in (45, 104):
        a.rect(x, 40, 1, 4, INK); a.disc(x + .5, 48, 6, [INK] * 6); a.disc(x + .5, 48, 5, GOLD, 2, 5); a.rect(x - 2, 42, 6, 2, WOOD[1]); a.rect(x - 2, 53, 6, 1, WOOD[1])
        a.rect(x - 1, 44, 1, 9, GOLD[2]); a.rect(x + 2, 44, 1, 9, GOLD[3])
    a.outline(); a.save("awning"); return a


def door(lit):
    a = Art(64, 96)
    a.rect(4, 12, 56, 84, "30182f")  # Brick hut on the roof
    for y in range(12, 96, 6):
        a.rect(4, y, 56, 1, "20101f")
        for x in range(4 + (6 if y // 6 % 2 else 0), 60, 12): a.rect(x, y, 1, 6, "20101f"); a.rect(x + 1, y + 1, 11 if x < 48 else 59 - x, 1, "472338")
    a.rect(57, 12, 3, 84, "6b3a44"); a.rect(4, 12, 2, 84, "1b0d1c")
    a.poly([(1, 13), (5, 4), (59, 4), (63, 13)], WOOD[2]); a.rect(5, 4, 55, 1, WOOD[5]); a.rect(1, 12, 62, 2, WOOD[1])
    for x in range(10, 60, 8): a.line(x, 5, x - 2 + (x - 32) // 14, 11, WOOD[1])
    a.rect(9, 24, 32, 72, INK); a.box(11, 26, 28, 70, WOOD, 3 if lit else 2)
    if lit:
        a.rect(13, 28, 24, 68, GOLD[3]); a.rect(15, 28, 20, 66, GOLD[4]); a.rect(18, 28, 14, 62, GOLD[5])
        a.rect(13, 30, 24, 1, WOOD[1])  # Curtain, tied back
        for x, w in ((13, 6), (32, 5)):
            for y in range(31, 74): a.rect(x if x == 13 else x + (y - 31) // 14, y, max(1, w - (y - 31) // 14), 1, CLAY[3 if (y + x) % 9 else 2])
        a.rect(13, 88, 24, 6, CLAY[2]); a.rect(13, 88, 24, 1, CLAY[4]); a.rect(13, 91, 24, 1, CREAM[4])  # Doormat
    else:
        a.rect(14, 30, 22, 24, INK); a.rect(15, 31, 20, 22, PLUM[0]); a.rect(24, 31, 2, 22, WOOD[1]); a.rect(15, 41, 20, 2, WOOD[1]); a.line(29, 38, 34, 33, PLUM[2]); a.line(30, 40, 34, 36, PLUM[1])
        a.box(15, 60, 20, 28, WOOD, 1); a.rect(33, 57, 3, 5, GOLD[2]); a.rect(33, 57, 3, 1, GOLD[4])
    a.rect(9, 94, 32, 2, WOOD[4] if lit else WOOD[1])
    # Lantern and parcel shelf
    a.rect(49, 14, 1, 6, INK); a.rect(46, 20, 8, 2, WOOD[1]); a.disc(50, 27, 6, [INK] * 6); a.disc(50, 27, 5, GOLD if lit else PLUM, 3 if lit else 0, 5 if lit else 2); a.rect(46, 32, 8, 2, WOOD[1])
    a.box(43, 66, 18, 4, WOOD, 3); a.line(45, 70, 45, 76, WOOD[1]); a.line(58, 70, 58, 76, WOOD[1])
    if lit:
        a.im.alpha_composite(parcel(False).im.crop((1, 0, 19, 16)), (43, 50)); a.p = a.im.load(); a.glow(50, 27, 22, GOLD[4], .34); a.glow(26, 62, 34, GOLD[3], .12)
    a.outline(); a.save("door_lit" if lit else "door"); return a


def parcel(write=True):
    a = Art(20, 16)
    a.box(1, 3, 18, 12, WOOD, 3); a.rect(1, 1, 18, 3, WOOD[5]); a.rect(1, 4, 18, 1, WOOD[2])
    a.rect(8, 1, 4, 14, CLAY[3]); a.rect(8, 1, 4, 3, CLAY[5]); a.rect(8, 4, 1, 11, CLAY[2]); a.rect(13, 9, 5, 4, CREAM[4]); a.rect(14, 11, 3, 1, CREAM[1])
    a.outline()
    if write: a.save("parcel")
    return a


def scene():
    pic = Image.new("RGBA", (1280, 720), rgb("0d0616") + (255,)); art = lambda n: Image.open(GAME / f"{n}.png").convert("RGBA")
    for n, off in (("far", 0), ("mid", 80), ("near", 190)):
        layer = art(n).resize((1280, 540), 0)
        for x in (-off, 1280 - off): pic.alpha_composite(layer, (max(0, x), 0), (max(0, -x), 0)) if x < 1280 else None
    r = art("roof")
    for x in range(0, 1280):
        if not 512 <= x < 600: pic.alpha_composite(r, (x, 520), (x % 96, 0, x % 96 + 1, 200))
    put = lambda n, x, y=520: pic.alpha_composite(art(n), (x, y - art(n).height))
    line = Art(1280, 2)
    line.rect(0, 0, 1280, 1, IRON[4]); line.rect(0, 1, 1280, 1, IRON[2]); pic.alpha_composite(line.im.crop((0, 0, 840, 2)), (440, 324))
    put("door_lit", 14); put("door", 432); put("stall", 92); put("turnstile", 256); put("aircon", 336); put("awning", 1110); put("transformer", 1022); put("net", 768); put("wire", 960); put("parcel", 160)
    for n, x in (("laundry", 640), ("scanner", 846), ("sign", 1178)): put(n, x, 486)
    v = Image.open(OUT / "vesper/standing.png").convert("RGBA"); box = v.getbbox(); v = v.crop(box); pic.alpha_composite(v, (196, 520 - v.height))
    (SHOWN / "districts").mkdir(exist_ok=True); pic.convert("RGB").save(SHOWN / "districts/lowline.png")


def main():
    GAME.mkdir(parents=True, exist_ok=True)
    for draw in (far, mid, near, roof, stall, turnstile, aircon, net, wire, laundry, scanner, sign, transformer, awning, parcel, wreck, watertank, mabel, lights_out): draw()
    door(False); door(True); scene()


if __name__ == "__main__":
    main()
