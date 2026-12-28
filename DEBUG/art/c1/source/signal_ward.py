"""Signal Ward: the permit offices, spotless and lit too evenly. Backdrops, roof and props.

Everything repeats at exact distances and every portrait is an empty oval.
Cold lilac, white and grey; pink-red is HEXA's scan light.
Rebuild: py DEBUG/art/c1/source/signal_ward.py
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[3] / "art/global/source"))
from artkit import *
import artkit

WHITE = ["34314f", "656183", "9490b2", "bfbbd6", "e2dff0", "ffffff"]
SLATE = ["100f1d", "1d1c30", "2f2d47", "494666", "6e6a8f", "a19dc2"]
LILAC = ["1e1537", "392863", "5d4497", "896acb", "b69bef", "e7daff"]


class Art(artkit.Art):
    def save(self, name): super().save("signal_ward", name)

    def oval(self, cx, cy, rx, ry, c, rim=None):
        """An empty portrait."""
        for y in range(int(cy - ry), int(cy + ry) + 1):
            half = rx * max(0, 1 - ((y + .5 - cy) / ry) ** 2) ** .5
            for x in range(round(cx - half), round(cx + half)):
                self.dot(x, y, c)
            if rim and half >= 1: self.dot(round(cx - half), y, rim); self.dot(round(cx + half) - 1, y, rim)
        if rim:
            for x in range(int(cx - rx), int(cx + rx) + 1):
                t = 1 - ((x + .5 - cx) / rx) ** 2
                if t > 0: d = ry * t ** .5; self.dot(x, round(cy - d), rim); self.dot(x, round(cy + d) - 1, rim)


def shade(c, d, t): return mix(rgb(c) if isinstance(c, str) else c, rgb(d), t)


# --- Backdrops, drawn at half size -----------------------------------------

def far():
    a = Art(640, 270, True)
    stops = [(0, "0f1024"), (40, "1a1a38"), (78, "2d2b54"), (108, "474273"), (134, "625b8c"), (160, "514b78"), (270, "1b1931")]
    for y in range(270):
        for x in range(640):
            v = max(0, min(269, int((y + (BAYER[y % 4][x % 4] / 16 - .5) * 10) / 8) * 8))
            for (y0, c0), (y1, c1) in zip(stops, stops[1:]):
                if y0 <= v <= y1: a.dot(x, y, mix(rgb(c0), rgb(c1), (v - y0) / (y1 - y0))); break
    # Searchlights straight up, at exact distances: the night is not allowed to be dark.
    for x in range(80, 640, 160):
        for y in range(0, 150):
            half = 5 + (150 - y) // 22
            a.rect(x - half, y, half * 2, 1, "8f88bd", 16 + y // 9); a.rect(x - 2, y, 4, 1, "b9b2e0", 14 + y // 8)
    # Rows of towers. The back row is a pale haze, the front row slim and clean.
    for k in range(16):
        x = k * 40; top = (112, 120, 104, 120)[k % 4]
        a.rect(x + 3, top, 34, 270 - top, "5d5785"); a.rect(x + 36, top, 1, 270 - top, "837cab"); a.rect(x + 3, top, 34, 1, "837cab")
        for y in range(top + 6, 170, 5): a.rect(x + 7, y, 26, 1, "6f689a")
    for k in range(8):
        x = k * 80 + 40; tall = k % 4 == 1; top = {0: 74, 1: 34, 2: 74, 3: 92}[k % 4]; w = 30 if tall else 24; l = x - w // 2
        body, side, lit = "716b99", "544e7c", "a8a2ca"
        if tall: a.poly([(l, top + 9), (x, top), (l + w, top + 9), (l + w, 270), (l, 270)], body)
        else: a.rect(l, top, w, 270 - top, body); a.rect(l + 4, top - 4, w - 8, 4, side); a.rect(l + 4, top - 4, w - 8, 1, lit); a.rect(x, top - 15, 1, 11, side)
        s = top + (9 if tall else 0); a.rect(l, s, 6, 270 - s, side); a.rect(l + w - 2, s, 2, 270 - s, lit)
        if not tall: a.rect(l, top, w, 1, lit)
        for y in range(s + (28 if tall else 6), 186, 6): a.rect(l + 8, y, w - 13, 2, "8f89b6"); a.rect(l + 8, y + 2, w - 13, 1, "5f5988")
        if tall: a.mark(x, top + 22, 7, "d2688f", "f3a3bb"); a.glow(x, top + 22, 17, "d2688f", .3)
    for y in (58, 101, 143): a.rect(0, y, 640, 1, "d2688f", 42)   # Scan lines
    for y in range(168, 270): a.rect(0, y, 640, 1, "17152a", min(235, (y - 168) * 5))
    a.save("far"); return a


def portrait(a, x, y, w, h, frame="8d88b0"):
    """A huge portrait screen with nobody in it."""
    a.rect(x - 2, y - 2, w + 4, h + 4, "1c1a30"); a.rect(x - 2, y - 2, w + 4, 1, frame); a.rect(x + w + 1, y - 2, 1, h + 4, frame)
    for j in range(h): a.rect(x, y + j, w, 1, mix(rgb("655c93"), rgb("463f70"), j / h))
    for j in range(1, h, 3): a.rect(x, y + j, w, 1, "4b4475", 120)
    cx = x + w / 2; cy = y + h * .40; a.oval(cx, cy, w * .235, h * .29, "a59fc6", "bbb5d8")
    for j in range(int(h * .74), h):  # Shoulders, equally blank
        half = min(w * .42, w * .20 + max(0, (j - h * .74) / (h * .26)) ** .5 * w * .23); a.rect(round(cx - half), y + j, round(half * 2), 1, "8a84ae")
    a.rect(x, y + int(h * .56), w, 1, "e07a9c", 210); a.rect(x, y + int(h * .56) + 1, w, 1, "e07a9c", 70)


def mid():
    a = Art(640, 270, True)
    for i in range(8):
        x = i * 80; top = (126, 92, 126, 110)[i % 4]; wall = ("37345a", "403c66", "37345a", "3b3760")[i % 4]; edge = shade(wall, "cfc8ee", .5)
        a.rect(x + 2, top, 76, 270 - top, wall); a.rect(x + 2, top, 3, 270 - top, shade(wall, "14132a", .45)); a.rect(x + 76, top, 2, 270 - top, edge)
        a.rect(x, top, 80, 4, shade(wall, "bdb6e0", .25)); a.rect(x, top, 80, 1, edge); a.rect(x, top + 4, 80, 1, shade(wall, "14132a", .5))
        if i % 4 == 1:
            portrait(a, x + 16, top + 14, 48, 62)
            for k in (24, 55): a.rect(x + k, top - 7, 2, 7, "56517e"); a.rect(x + k - 2, top - 8, 6, 1, "a8a2ca")
        elif i % 4 == 3:  # Glass front with an even grid of light
            for y in range(top + 12, 186, 9):
                for k in range(6): a.rect(x + 11 + k * 10, y, 8, 6, "565184"); a.rect(x + 11 + k * 10, y, 8, 1, "7a74a6"); a.line(x + 13 + k * 10, y + 5, x + 17 + k * 10, y + 1, "6a6496")
            a.rect(x + 39, top - 18, 2, 18, "46416c"); a.disc(x + 40, top - 20, 3, ["8d88b0", "a8a2ca", "cdc8e6", "e2dff0", "e2dff0", "e2dff0"], 0, 3)
        else:
            for y in range(top + 14, 190, 12): a.rect(x + 10, y, 60, 3, "8782b0"); a.rect(x + 10, y, 60, 1, "aaa4cc"); a.rect(x + 10, y + 3, 60, 1, "2a2747")
            for k in (28, 40, 52): a.rect(x + k, top + 8, 1, 180, wall)
    # A clean covered walkway links every block at the same height.
    a.rect(0, 160, 640, 9, "2b2848"); a.rect(0, 160, 640, 1, "8d88b0"); a.rect(0, 163, 640, 3, "5f5988")
    for x in range(0, 640, 16): a.rect(x, 161, 2, 8, "2b2848")
    for y in range(166, 270): a.rect(0, y, 640, 1, "17152a", min(225, (y - 166) * 7))
    a.save("mid"); return a


def near():
    a = Art(640, 270, True)
    for i in range(5):
        x = i * 128; top = (158, 146, 158, 146, 152)[i]; wall = ("191729", "1b192e", "171526", "1b192e", "191729")[i]; edge = "6f6a92"
        a.rect(x, top, 128, 270 - top, wall); a.rect(x, top, 3, 270 - top, "13121f"); a.rect(x - 1, top, 130, 5, "2c2945"); a.rect(x - 1, top, 130, 1, edge); a.rect(x - 1, top + 5, 130, 1, "12111f")
        a.rect(x + 127, top + 5, 1, 22, "3c395a")
        for y in range(top + 13, 268, 27):  # Smooth cladding with shut slots
            a.rect(x + 3, y + 20, 124, 1, "171628")
            for k in range(4): a.rect(x + 14 + k * 28, y, 18, 13, "171628"); a.rect(x + 14 + k * 28, y + 12, 18, 1, "28253f"); a.rect(x + 15 + k * 28, y + 5, 16, 1, "211f36")
        if i in (1, 4):  # A glass stair head
            a.rect(x + 40, top - 20, 46, 20, "26243e"); a.rect(x + 39, top - 21, 48, 2, "57527a"); a.rect(x + 39, top - 21, 48, 1, "a8a2ca")
            for k in range(4): a.rect(x + 43 + k * 11, top - 16, 8, 13, "4d4874"); a.rect(x + 43 + k * 11, top - 16, 8, 1, "7a74a6"); a.line(x + 44 + k * 11, top - 6, x + 49 + k * 11, top - 14, "625c8c")
        for k in ((18, 108) if i in (1, 4) else (34, 98)):  # Lamps, all the same
            y = top - 24; a.rect(x + k, y, 1, 24, "4a466a"); a.rect(x + k - 1, top - 2, 3, 2, "4a466a")
            a.disc(x + k + .5, y - 3, 3.4, ["9b96be", "b7b2d4", "d2cee8", "e6e3f4", "e6e3f4", "e6e3f4"], 0, 3)
            for r, p in ((9, 20), (6, 34)):
                for v in range(-r, r + 1):
                    for u in range(-r, r + 1):
                        if hypot(u, v) <= r and not (hypot(u, v) < 4): a.dot(x + k + u, y - 3 + v, "b9b2e0", p) if not a.p[(x + k + u) % 640, y - 3 + v][3] else None
    # Two thin scan rails with one pink light each.
    for x0 in (128, 384): a.rect(x0 + 2, 138, 38, 1, "57527a"); a.rect(x0 + 20, 137, 5, 3, "2c2945"); a.rect(x0 + 21, 138, 3, 1, "e07a9c")
    # Lamplight pools evenly along the ground and sets dark cloaks off from the walls.
    for y in range(196, 270): a.rect(0, y, 640, 1, "565080", min(88, (y - 196) * 2))
    a.save("near"); return a


def roof():
    a = Art(96, 200, True)
    a.rect(0, 0, 96, 200, "191729")
    a.rect(0, 0, 96, 2, "efecff"); a.rect(0, 2, 96, 1, "aaa4cc"); a.rect(0, 3, 96, 7, "5b5680"); a.rect(0, 9, 96, 1, "3a365a"); a.rect(0, 10, 96, 1, "2b2847"); a.rect(0, 11, 96, 4, "0f0e1a")
    for x in range(0, 96, 24): a.rect(x, 3, 1, 7, "332f50"); a.rect(x + 1, 3, 1, 6, "77719f")
    for x in range(10, 96, 24): a.rect(x, 5, 6, 2, "c9c3ea"); a.rect(x, 7, 6, 1, "413c62")
    # Cladding: every panel holds a frame, and every frame is empty.
    for x in (0, 48):
        for y in (18, 110):
            a.rect(x, y, 48, 90, "1f1d33"); a.rect(x, y, 48, 1, "2d2a46"); a.rect(x + 47, y, 1, 90, "2d2a46"); a.rect(x, y, 1, 90, "131220"); a.rect(x, y + 89, 48, 1, "131220")
            a.rect(x + 11, y + 10, 26, 40, "12111f"); a.rect(x + 12, y + 11, 24, 38, "2d2947"); a.rect(x + 12, y + 11, 24, 1, "4d4870"); a.rect(x + 35, y + 11, 1, 38, "423d62")
            a.oval(x + 24, y + 28, 7, 10, "4a4569", "5b5680")
            a.rect(x + 12, y + 44, 24, 1, "6d3553")
            for k in range(3): a.rect(x + 14, y + 58 + k * 6, (20, 20, 12)[k], 2, "2d2a46")
    for y in range(120, 200): a.rect(0, y, 96, 1, "0f0e1a", min(150, (y - 120) * 2))
    a.save("roof"); return a


# --- Things to jump, 48x53 --------------------------------------------------

def kiosk():
    a = Art(48, 53)
    a.box(3, 47, 42, 6, SLATE, 3); a.box(15, 30, 20, 18, WHITE, 2); a.rect(28, 31, 6, 16, WHITE[3]); a.rect(18, 35, 9, 1, WHITE[1]); a.rect(18, 39, 9, 1, WHITE[1]); a.rect(18, 43, 9, 1, WHITE[1])
    a.poly([(5, 1), (47, 1), (43, 32), (1, 32)], WHITE[3]); a.line(5, 1, 46, 1, WHITE[5]); a.line(46, 2, 42, 31, WHITE[5]); a.line(5, 1, 1, 31, WHITE[1]); a.rect(1, 31, 42, 2, WHITE[1])
    a.poly([(9, 5), (43, 5), (39, 28), (5, 28)], INK); a.poly([(10, 6), (42, 6), (38, 27), (6, 27)], LILAC[1])
    for y in range(7, 27, 3): a.rect(11 - (y - 6) // 6, y, 29, 1, LILAC[0], 110)
    a.oval(24, 15, 6, 8, WHITE[4], WHITE[5]); a.rect(15, 25, 17, 2, WHITE[2]); a.rect(8, 18, 31, 1, ALARM[3]); a.rect(8, 19, 31, 1, ALARM[2], 130); a.rect(31, 9, 8, 1, LILAC[3]); a.rect(31, 11, 5, 1, LILAC[3])
    a.outline(); a.save("kiosk"); return a


def barrier():
    a = Art(48, 53)
    a.box(1, 48, 46, 5, SLATE, 3)
    a.rect(9, 11, 30, 36, LILAC[1]); a.rect(9, 11, 30, 1, LILAC[4]); a.rect(9, 46, 30, 1, LILAC[3])  # Frosted glass
    for k in (0, 5, 13): a.poly([(15 + k, 46), (18 + k, 46), (34 + k * .4, 12), (31 + k * .4, 12)], LILAC[2])
    a.rect(9, 25, 30, 7, INK); a.rect(9, 26, 30, 5, ALARM[1]); a.rect(9, 27, 30, 3, ALARM[3]); a.rect(9, 28, 30, 1, ALARM[5])
    for x in (1, 37):
        a.box(x, 5, 10, 44, WHITE, 3); a.rect(x + 2, 7, 2, 40, WHITE[2]); a.box(x - (0 if x == 1 else 1), 1, 11, 5, WHITE, 4)
        a.rect(x + 3, 14, 4, 5, INK); a.rect(x + 4, 15, 2, 3, ALARM[3]); a.rect(x + 1, 40, 8, 1, WHITE[1])
    a.outline(); a.save("barrier"); return a


def camera():
    a = Art(48, 53)
    a.box(5, 47, 38, 6, SLATE, 3); a.box(12, 41, 24, 7, WHITE, 2); a.box(20, 30, 9, 12, SLATE, 3); a.rect(26, 31, 1, 10, SLATE[5])
    a.box(12, 3, 35, 25, WHITE, 3); a.rect(13, 21, 33, 6, WHITE[2]); a.rect(13, 26, 33, 1, WHITE[1]); a.rect(13, 4, 33, 3, WHITE[4])
    a.box(9, 1, 38, 4, WHITE, 4); a.rect(9, 5, 37, 1, WHITE[1])  # Sun hood
    for x in (34, 38, 42): a.rect(x, 11, 2, 9, WHITE[1]); a.rect(x + 2, 11, 1, 9, WHITE[5])
    a.box(1, 6, 12, 21, SLATE, 2); a.rect(1, 6, 12, 2, SLATE[4])
    a.hexagon(15, 16, 9, SLATE[4], INK); a.hexagon(15, 16, 6, ALARM[2], ALARM[0]); a.hexagon(15, 16, 2, ALARM[4], ALARM[5])
    a.line(26, 29, 36, 37, SLATE[3]); a.line(36, 37, 36, 42, SLATE[3])
    a.rect(16, 44, 3, 1, ALARM[3]); a.rect(21, 44, 10, 1, WHITE[1])
    a.outline(); a.save("camera"); return a


def camera_away():
    """The same one looking the other way: halfway round, then with its back to you and every light off."""
    for name in ("camera_turn", "camera_off"):
        a = Art(48, 53)
        a.box(5, 47, 38, 6, SLATE, 3); a.box(12, 41, 24, 7, WHITE, 2); a.box(20, 30, 9, 12, SLATE, 3); a.rect(26, 31, 1, 10, SLATE[5])
        a.rect(16, 44, 3, 1, SLATE[1]); a.rect(21, 44, 10, 1, WHITE[1])
        if name == "camera_turn":  # Straight at you, for a moment
            a.box(13, 3, 22, 25, WHITE, 3); a.rect(14, 21, 20, 6, WHITE[2]); a.box(11, 1, 26, 4, WHITE, 4); a.rect(11, 5, 26, 1, WHITE[1]); a.box(15, 7, 18, 19, SLATE, 2)
            a.hexagon(24, 16, 8, SLATE[4], INK); a.hexagon(24, 16, 5, SLATE[3], SLATE[0]); a.line(26, 29, 32, 37, SLATE[3])
        else:
            a.box(1, 3, 35, 25, WHITE, 2); a.rect(2, 21, 33, 6, WHITE[1]); a.rect(2, 4, 33, 3, WHITE[3]); a.box(1, 1, 38, 4, WHITE, 3); a.rect(2, 5, 37, 1, WHITE[1])
            for x in (5, 9, 13): a.rect(x, 11, 2, 9, WHITE[0]); a.rect(x + 2, 11, 1, 9, WHITE[4])
            a.box(35, 6, 12, 21, SLATE, 1); a.rect(35, 6, 12, 2, SLATE[3]); a.rect(44, 9, 3, 15, INK); a.rect(45, 11, 1, 11, SLATE[2])
            a.line(22, 29, 12, 37, SLATE[3]); a.line(12, 37, 12, 42, SLATE[3])
        a.outline(); a.save(name)


# --- Things to slide under, 94x166 -------------------------------------------

def hangers(a, xs, foot=80):
    a.rect(2, 0, 90, 4, INK); a.rect(3, 0, 88, 3, SLATE[3]); a.rect(3, 0, 88, 1, SLATE[5])
    for x in xs:
        a.box(x, 3, 5, foot - 3, WHITE, 2); a.rect(x + 3, 4, 1, foot - 5, WHITE[4])
        for y in range(16, foot - 6, 20): a.rect(x - 1, y, 7, 3, WHITE[1]); a.rect(x - 1, y, 7, 1, WHITE[5])


def scangate():
    a = Art(94, 166); hangers(a, (20, 69))
    a.poly([(1, 92), (12, 78), (82, 78), (93, 92), (93, 146), (84, 158), (10, 158), (1, 146)], WHITE[3])
    a.line(12, 78, 82, 78, WHITE[5]); a.line(12, 79, 82, 79, WHITE[5]); a.line(82, 78, 92, 91, WHITE[5]); a.rect(91, 92, 2, 54, WHITE[4]); a.rect(1, 92, 2, 54, WHITE[1]); a.line(1, 92, 12, 79, WHITE[2])
    a.poly([(1, 146), (93, 146), (84, 158), (10, 158)], WHITE[2]); a.rect(3, 145, 88, 1, WHITE[1])
    for x in (19, 74): a.rect(x, 82, 1, 62, WHITE[2]); a.rect(x + 1, 82, 1, 62, WHITE[5])
    a.hexagon(47, 114, 28, WHITE[1], WHITE[2]); a.hexagon(47, 114, 26, INK, INK); a.hexagon(47, 114, 24, ALARM[1], ALARM[0])
    for y in range(92, 138, 3):
        for x in range(26, 69):
            if a.p[x, y][:3] == rgb(ALARM[0]): a.dot(x, y, "2c0722")
    a.hexagon(47, 114, 17, ALARM[2]); a.hexagon(47, 114, 16, ALARM[3]); a.hexagon(47, 114, 6, ALARM[4], ALARM[4]); a.hexagon(47, 114, 3, ALARM[5], ALARM[5]); a.glow(47, 114, 25, ALARM[3], .25)
    for x in (6, 78):
        for y in range(98, 128, 6): a.rect(x, y, 10, 2, WHITE[1]); a.rect(x, y + 2, 10, 1, WHITE[5])
        a.rect(x + 2, 134, 6, 4, INK); a.rect(x + 3, 135, 4, 2, ALARM[3])
    a.rect(8, 157, 78, 9, INK); a.rect(9, 158, 76, 7, ALARM[2]); a.rect(9, 160, 76, 4, ALARM[3]); a.rect(9, 161, 76, 2, ALARM[5])
    for x in range(20, 84, 11): a.rect(x, 157, 2, 8, WHITE[1])
    a.outline(); a.save("scangate"); return a


def screen():
    a = Art(94, 166); hangers(a, (10, 79))
    a.box(1, 78, 92, 87, WHITE, 3); a.rect(3, 80, 88, 2, WHITE[4]); a.rect(2, 160, 90, 4, WHITE[2])
    a.rect(6, 84, 82, 74, INK)
    for y in range(85, 157): a.rect(7, y, 80, 1, mix(rgb(LILAC[2]), rgb(LILAC[0]), (y - 85) / 80))
    for y in range(143, 157):
        half = min(30, 13 + ((y - 142) / 14) ** .5 * 18); a.rect(round(47 - half), y, round(half * 2), 1, WHITE[2])
    a.rect(41, 134, 12, 11, WHITE[2]); a.oval(47, 115, 18, 25, WHITE[4], WHITE[5])
    for y in range(92, 139):
        for x in range(28, 38):
            if a.p[x, y][:3] == rgb(WHITE[4]) and x < 34 - abs(y - 115) * .05: a.dot(x, y, WHITE[3])
    for y in range(86, 157, 3): a.rect(7, y, 80, 1, LILAC[0], 60)
    a.rect(7, 122, 80, 2, ALARM[3]); a.rect(7, 124, 80, 1, ALARM[2], 150); a.rect(7, 121, 80, 1, ALARM[4], 110)
    for x, y, u, v in ((12, 90, 1, 1), (81, 90, -1, 1), (12, 152, 1, -1), (81, 152, -1, -1)): a.line(x, y, x + 7 * u, y, LILAC[4]); a.line(x, y, x, y + 7 * v, LILAC[4])
    for x in range(8, 88, 10): a.rect(x, 162, 5, 1, ALARM[3])
    a.outline(); a.save("screen"); return a


def lightbar():
    a = Art(94, 166); hangers(a, (14, 45, 75))
    a.box(1, 78, 92, 87, SLATE, 2); a.rect(3, 80, 88, 1, SLATE[4])
    for y in (84, 111, 138):
        a.rect(4, y, 86, 24, INK); a.rect(5, y + 1, 84, 22, SLATE[1]); a.rect(5, y + 1, 84, 1, SLATE[3])
        a.rect(9, y + 6, 76, 12, WHITE[2]); a.rect(9, y + 7, 76, 10, WHITE[4]); a.rect(9, y + 9, 76, 5, WHITE[5]); a.rect(9, y + 17, 76, 1, LILAC[3])
        for x in (5, 83): a.box(x, y + 4, 6, 16, WHITE, 2)
        for x in (33, 60): a.rect(x, y + 5, 2, 14, SLATE[2])
    for x in (1, 90):
        for y in (81, 107, 134, 160): a.rect(x + 1, y, 2, 2, WHITE[4])
    a.rect(4, 162, 86, 2, ALARM[3])
    a.outline(); a.save("lightbar"); return a


# --- Set pieces ---------------------------------------------------------------

def mast():
    a = Art(70, 230)
    a.box(1, 214, 68, 16, SLATE, 3); a.rect(3, 220, 64, 1, SLATE[1]); a.box(8, 196, 54, 19, WHITE, 2); a.rect(10, 201, 50, 1, WHITE[1]); a.rect(10, 207, 50, 1, WHITE[1])
    for x in range(-4, 70, 14): a.poly([(min(68, max(2, x + d)), y) for d, y in ((0, 229), (5, 223), (12, 223), (7, 229))], ALARM[2])
    a.poly([(20, 196), (27, 36), (43, 36), (50, 196)], WHITE[3])
    for y in range(36, 196):  # Tapered shaft, lit from the right
        half = 8 + (y - 36) / 160 * 7; a.rect(round(35 - half), y, 3, 1, WHITE[1]); a.rect(round(35 - half) + 3, y, 3, 1, WHITE[2]); a.rect(round(35 + half) - 3, y, 3, 1, WHITE[5])
    for y in (72, 104, 136, 168): a.rect(round(35 - 8 - (y - 36) / 23), y, round(16 + (y - 36) / 11.5), 1, WHITE[1])
    for y, w in ((56, 58), (90, 64), (124, 68)):  # Scanner collars
        l = 35 - w // 2; a.box(l, y, w, 13, WHITE, 3); a.rect(l + 1, y + 5, w - 2, 4, INK); a.rect(l + 2, y + 6, w - 4, 2, ALARM[3]); a.rect(35, y + 6, w // 2 - 4, 1, ALARM[5])
        for x in range(l + 6, l + w - 4, 9): a.rect(x, y + 5, 2, 4, WHITE[2])
    a.hexagon(35, 164, 11, WHITE[1], INK); a.hexagon(35, 164, 8, ALARM[3], ALARM[0]); a.hexagon(35, 164, 3, ALARM[4], ALARM[5])
    a.disc(35, 21, 19.5, [INK] * 6); a.disc(35, 21, 18.5, WHITE, 1, 5); a.rect(17, 20, 37, 5, INK); a.rect(18, 21, 35, 3, ALARM[2]); a.rect(18, 22, 35, 1, ALARM[4]); a.rect(28, 38, 15, 4, SLATE[2])
    a.outline(); a.save("mast"); return a


def canopy():
    a = Art(150, 64)
    for x in (10, 72, 134):
        a.box(x, 17, 6, 47, WHITE, 2); a.rect(x + 4, 18, 1, 45, WHITE[4]); a.box(x - 3, 60, 12, 4, SLATE, 3)
    for x, s in ((16, 1), (71, -1), (78, 1), (133, -1)): a.line(x, 44, x + 16 * s, 27, WHITE[3]); a.line(x, 45, x + 16 * s, 28, WHITE[1])
    a.rect(1, 12, 148, 2, "ffffff"); a.rect(1, 14, 148, 4, LILAC[4]); a.rect(1, 18, 148, 5, LILAC[3]); a.rect(1, 23, 148, 4, LILAC[2])
    for x in range(1, 149, 21): a.rect(x, 14, 1, 13, LILAC[1]); a.poly([(x + 5, 26), (x + 9, 26), (x + 15, 15), (x + 11, 15)], LILAC[4])
    a.rect(1, 27, 148, 5, WHITE[3]); a.rect(1, 27, 148, 1, WHITE[5]); a.rect(1, 31, 148, 1, WHITE[1])
    for x in range(10, 146, 12): a.rect(x, 29, 6, 1, LILAC[2])
    for x in (43, 105): a.poly([(x - 9, 41), (x, 34), (x + 9, 41), (x + 6, 41), (x, 37), (x - 6, 41)], LILAC[4])  # Lift marks
    a.outline(); a.save("canopy"); return a


def door(lit):
    a = Art(64, 96)
    w = WHITE if lit else SLATE; d = 3 if lit else 2
    a.box(3, 88, 58, 8, SLATE, 3); a.box(7, 6, 50, 83, w, d); a.box(4, 2, 56, 6, w, d + (0 if lit else 1)); a.rect(9, 8, 4, 79, w[d - 1]); a.rect(53, 8, 2, 79, w[d + 1])
    a.rect(14, 13, 37, 40, INK); a.rect(15, 14, 35, 38, LILAC[2] if lit else SLATE[0])
    for y in range(15, 52, 3): a.rect(15, y, 35, 1, LILAC[1] if lit else SLATE[1])
    if lit:
        a.oval(32.5, 30, 9, 12, LILAC[4], LILAC[5]); a.rect(22, 46, 21, 2, LILAC[5])  # The row has a name again
        a.rect(25, 49, 15, 1, LILAC[4])
    else: a.oval(32.5, 30, 9, 12, SLATE[1], SLATE[3]); a.rect(22, 46, 21, 1, SLATE[2])
    for k in range(3):  # Card drawers
        y = 57 + k * 10; a.rect(14, y, 37, 9, INK); a.box(15, y + 1, 35, 7, w, d); a.rect(28, y + 3, 9, 2, INK); a.rect(28, y + 3, 9, 1, w[d + 1]); a.rect(45, y + 3, 3, 2, LILAC[4] if lit else ALARM[1])
    if lit:
        a.rect(11, 65, 42, 13, INK); a.box(12, 70, 40, 8, WHITE, 4); a.rect(28, 73, 9, 2, LILAC[2])
        for k, x in enumerate(range(15, 48, 6)): a.rect(x, 63 + k % 2 * 2, 5, 7 - k % 2 * 2, LILAC[5 - k % 2]); a.rect(x, 63 + k % 2 * 2, 1, 7 - k % 2 * 2, LILAC[2])
        a.glow(32, 32, 36, LILAC[4], .35); a.rect(7, 4, 50, 1, LILAC[5])
    else: a.rect(8, 4, 48, 1, SLATE[4]); a.line(38, 24, 48, 15, SLATE[2]); a.line(40, 26, 49, 18, SLATE[2])
    a.outline(); a.save("door_lit" if lit else "door"); return a


def parcel():
    a = Art(20, 16)
    a.box(1, 1, 18, 14, WHITE, 4); a.rect(2, 2, 16, 2, LILAC[3]); a.rect(3, 5, 6, 8, LILAC[2]); a.oval(6, 8.5, 2, 3, LILAC[5]); a.rect(11, 6, 6, 1, LILAC[2]); a.rect(11, 8, 6, 1, WHITE[2]); a.rect(11, 10, 4, 1, WHITE[2]); a.rect(11, 12, 5, 1, ALARM[3])
    a.outline(); a.save("parcel"); return a


# --- The sealed gate: only somebody who is not entirely there gets through ----

def seal():
    """Frame of the gate. The field, the lamps in its channels and the bolts are drawn by the game."""
    a = Art(134, 400)
    a.rect(1, 388, 132, 12, INK); a.box(2, 389, 130, 10, SLATE, 3); a.rect(5, 393, 124, 1, SLATE[1])
    for x in (3, 107):  # Jambs: one plain plane, a lit edge, a dark channel for the lamps
        a.box(x, 92, 24, 297, WHITE, 3); a.rect(x + 1, 93, 3, 295, WHITE[2])
        a.rect(x + 8, 102, 8, 278, INK); a.rect(x + 9, 103, 6, 276, SLATE[1])
        for y in range(132, 380, 45): a.rect(x, y, 24, 5, WHITE[1]); a.rect(x, y, 24, 1, WHITE[5])
    for x, s in ((27, 1), (106, -1)): a.rect(x, 92, 1, 297, INK); a.rect(x + s, 92, 2 if s > 0 else 1, 297, LILAC[3])
    # The head: an empty portrait and a plate for a name.
    a.poly([(1, 16), (12, 2), (122, 2), (133, 16), (133, 86), (122, 98), (12, 98), (1, 86)], WHITE[3])
    a.rect(12, 2, 110, 2, WHITE[5]); a.line(122, 3, 132, 16, WHITE[5]); a.rect(131, 17, 2, 68, WHITE[4]); a.rect(1, 17, 3, 68, WHITE[2])
    a.poly([(3, 88), (131, 88), (122, 98), (12, 98)], WHITE[2]); a.rect(4, 87, 126, 1, WHITE[1])
    a.rect(24, 9, 86, 60, INK); a.rect(25, 10, 84, 58, LILAC[1])
    for y in range(12, 68, 4): a.rect(25, y, 84, 1, LILAC[0])
    a.oval(67, 39, 18, 25, LILAC[2], LILAC[4])
    for x, y, u, v in ((29, 14, 1, 1), (104, 14, -1, 1), (29, 63, 1, -1), (104, 63, -1, -1)): a.line(x, y, x + 7 * u, y, LILAC[3]); a.line(x, y, x, y + 5 * v, LILAC[3])
    a.rect(24, 73, 86, 12, INK); a.rect(25, 74, 84, 10, WHITE[5]); a.rect(25, 83, 84, 1, WHITE[3])  # No name on it
    for x in (8, 114):
        for y in range(22, 70, 8): a.rect(x, y, 12, 3, WHITE[1]); a.rect(x, y + 3, 12, 1, WHITE[5])
    a.outline(); a.save("seal"); return a


def bolt():
    """One half of a bolt, from the left. The other half is this one turned round."""
    a = Art(46, 20)
    a.box(1, 5, 40, 10, WHITE, 3); a.rect(2, 11, 38, 3, WHITE[2]); a.rect(2, 5, 39, 1, WHITE[5])
    for x in (12, 24): a.rect(x, 5, 2, 10, WHITE[1])
    a.box(1, 1, 8, 18, SLATE, 3); a.box(35, 2, 10, 16, SLATE, 3); a.rect(37, 6, 5, 8, INK); a.rect(38, 7, 3, 6, LILAC[4])
    a.outline(); a.save("bolt"); return a


def lock():
    """A page of the record set into the gate: still to come, being taken, taken."""
    strip = Image.new("RGBA", (82 * 3, 66))
    for k in range(3):
        a = Art(82, 66); w = (SLATE, WHITE, WHITE)[k]
        a.box(1, 3, 80, 60, w, 3); a.rect(3, 5, 76, 1, w[5 if k else 4]); a.rect(2, 58, 78, 4, w[2])
        a.rect(20, 8, 42, 50, INK); a.rect(21, 9, 40, 48, (SLATE[4], WHITE[5], "9ffbe6")[k]); a.rect(21, 53, 40, 1, (SLATE[3], LILAC[3], "2f9d8a")[k])
        for x in (6, 68):
            a.rect(x, 14, 8, 38, INK); a.rect(x + 1, 15, 6, 36, SLATE[1])
            for y in range(17, 50, 7): a.rect(x + 2, y, 4, 4, (SLATE[3], ALARM[3], "4cc9b0")[k])
        a.outline(); strip.paste(a.im, (82 * k, 0))
    a.im = strip; a.save("lock"); return a


def void():
    """The stamp on a picture that will not do."""
    a = Art(58, 26); red, light = ALARM[2], ALARM[3]
    a.rect(1, 1, 56, 24, INK); a.rect(2, 2, 54, 22, red); a.rect(4, 4, 50, 18, WHITE[5])
    glyphs = {"V": ("X...X", "X...X", "X...X", "X...X", ".X.X.", ".X.X.", "..X.."), "O": (".XXX.", "X...X", "X...X", "X...X", "X...X", "X...X", ".XXX."),
              "I": ("XXX", ".X.", ".X.", ".X.", ".X.", ".X.", "XXX"), "D": ("XXXX.", "X...X", "X...X", "X...X", "X...X", "X...X", "XXXX.")}
    x = 7
    for ch in "VOID":
        for j, row in enumerate(glyphs[ch]):
            for i, c in enumerate(row):
                if c == "X": a.rect(x + i * 2, 6 + j * 2, 2, 2, red if j > 3 else light)
        x += len(glyphs[ch][0]) * 2 + 2
    a.save("void"); return a


def ticket():
    """The two halves of a punched ticket."""
    a = Art(44, 18)
    a.poly([(1, 2), (20, 2), (17, 6), (20, 9), (17, 13), (20, 16), (1, 16)], WHITE[5]); a.poly([(24, 2), (43, 2), (43, 16), (24, 16), (21, 13), (24, 9), (21, 6)], WHITE[5])
    for x in (4, 8, 12, 29, 33, 37): a.rect(x, 5, 2, 8, LILAC[2])
    a.rect(1, 15, 19, 1, WHITE[3]); a.rect(24, 15, 19, 1, WHITE[3]); a.outline(); a.save("ticket"); return a


def identity(): return seal(), bolt(), lock(), void(), ticket()


if __name__ == "__main__":
    for draw in (far, mid, near, roof, kiosk, barrier, camera, camera_away, scangate, screen, lightbar, mast, canopy, parcel, identity): draw()
    door(False); door(True)
