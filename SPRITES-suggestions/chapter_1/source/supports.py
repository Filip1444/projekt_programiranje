"""What hanging things hang from, and the market at the end of the Lowline.

gantry.png    150x216, one per district: a portal the hanging obstacles are fixed to.
overhead.png  96x24 tile and column.png 28x308: the rail over Foundry's wheels and Skybridge's cells.
market_back / market_front  460x300: the hall behind and in front of the runner. market_shutter 18x196.
Rebuild: py SPRITES-suggestions/chapter_1/source/supports.py [--look]
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[2] / "global/source"))
import sys
from artkit import *

TEAL = ["0a1518", "14262b", "223d44", "36585f", "5b8087", "9fbec0"]
BLUE = ["0b1626", "142741", "20405f", "335f86", "5a8bb0", "a5c9de"]
PALE = ["211f33", "3a3855", "5c587c", "8580a6", "b3aed0", "e4e0f4"]
RUST = ["170c0a", "2b1712", "47251a", "6b3a26", "9a5a38", "d08a58"]
BRASS = ["12140f", "26261a", "443d22", "6d5c2c", "9f8641", "d8bd6e"]
NIGHT = ["06070f", "0f1122", "1a1f3a", "2b3258", "46507f", "7681b0"]
DUSK = ["1a1026", "2e1b38", "49294a", "6d3f56", "a0606a", "dc9a88"]


def post(a, x, y, w, h, r):
    a.rect(x, y, w, h, r[2]); a.rect(x, y, 1, h, r[0]); a.rect(x + 1, y, 1, h, r[1]); a.rect(x + w - 2, y, 1, h, r[3]); a.rect(x + w - 1, y, 1, h, r[4])


def truss(a, x, y, w, h, r):
    a.rect(x, y, 2, h, r[2]); a.rect(x + w - 2, y, 2, h, r[3])
    for k, yy in enumerate(range(y, y + h, w)):
        end = min(yy + w, y + h - 1); left, right = (x + 1, x + w - 2) if k % 2 else (x + w - 2, x + 1); a.line(left, yy, right, end, r[2]); a.rect(x, yy, w, 1, r[1])


def feet(a, r, bolts):
    for x in (0, 126): a.box(x + 1, 207, 22, 9, r, 2); a.rect(x + 4, 204, 16, 3, r[1]); [a.dot(x + k, 211, bolts) for k in (5, 18)]


def gantry(name):
    a = Art(150, 216); r = {"lowline": DUSK, "span": BLUE, "signal_ward": PALE, "foundry": RUST, "archive": BRASS, "skybridge": TEAL, "blackout": NIGHT}[name]
    if name in ("span", "skybridge"):
        for x in (4, 132): truss(a, x, 14, 14, 192, r)
        a.rect(0, 3, 150, 2, r[4]); a.rect(0, 15, 150, 2, r[2])
        for k in range(0, 150, 12): a.line(k, 4, k + 11, 15, r[2]) if k // 12 % 2 else a.line(k, 15, k + 11, 4, r[3])
        for x in (0, 138): a.box(x, 1, 12, 17, r, 2)
        if name == "span":
            for x in range(0, 14, 1): a.rect(68 + x, 5, 1, 10, GOLD[4] if (x // 4) % 2 else INK)
    elif name == "lowline":  # Scaffold poles, tied with cloth
        for x in (6, 134): post(a, x, 6, 8, 200, WOOD); [a.rect(x - 1, y, 10, 5, CREAM[2 + y // 60 % 2]) for y in (22, 88, 150)]
        a.rect(0, 9, 150, 7, WOOD[2]); a.rect(0, 9, 150, 1, WOOD[4]); a.rect(0, 15, 150, 1, WOOD[0])
        for x0, x1 in ((14, 34), (134, 114)): a.line(x0, 46, x1, 17, WOOD[2]); a.line(x0, 47, x1, 18, WOOD[1])
        for x, c in ((26, CLAY), (122, GOLD)): a.rect(x, 16, 1, 5, INK); a.disc(x, 26, 5, c)
    elif name == "signal_ward":
        for x in (5, 133): post(a, x, 8, 12, 198, r); [a.rect(x + 2, y, 8, 1, r[1]) for y in range(28, 200, 24)]; a.rect(x + 5, 60, 2, 34, ALARM[3])
        a.rect(3, 3, 144, 13, r[3]); a.rect(3, 3, 144, 2, r[5]); a.rect(3, 14, 144, 2, r[1]); a.rect(58, 8, 34, 3, ALARM[3])
    elif name == "foundry":
        for x in (3, 131): post(a, x, 6, 16, 200, r); a.rect(x + 6, 18, 4, 188, r[1]); [a.dot(x + q, y, r[5]) for y in range(24, 204, 15) for q in (3, 12)]
        a.box(0, 2, 150, 14, r, 2); [a.dot(x, 9, r[5]) for x in range(6, 150, 11)]
        for x0, x1 in ((19, 42), (130, 107)): [a.line(x0, 44 + k, x1, 16 + k, r[2 if k else 4]) for k in range(4)]
    elif name == "archive":
        for x in (5, 135): post(a, x, 8, 10, 198, r); [a.rect(x - 2, y, 14, 4, r[4]) for y in (26, 110, 196)]
        a.box(0, 3, 150, 13, WOOD, 1); a.rect(0, 3, 150, 1, r[4]); a.rect(61, 5, 28, 8, CREAM[4]); a.rect(65, 8, 20, 2, INK)
    else:
        for x in (7, 135): post(a, x, 5, 8, 201, r); [a.rect(x - 1, y, 10, 3, r[3]) for y in (40, 120)]
        a.rect(0, 8, 150, 8, r[2]); a.rect(0, 8, 150, 1, r[4]); a.sag(15, 16, 135, 16, 9, r[1]); a.line(15, 34, 30, 17, r[2]); a.line(135, 34, 120, 17, r[2])
    feet(a, r, r[4]); a.outline(); a.save(name, "gantry"); return a.im


def overhead(name, r):
    a = Art(96, 24, True); a.rect(0, 2, 96, 20, r[2]); a.rect(0, 2, 96, 2, r[4]); a.rect(0, 6, 96, 1, r[1]); a.rect(0, 18, 96, 1, r[1]); a.rect(0, 20, 96, 2, r[0])
    for x in range(4, 96, 16): a.dot(x, 4, r[5]); a.dot(x, 19, r[4])
    if name == "foundry":  # One fat pipe with flanges
        for y in range(2, 22): a.rect(0, y, 96, 1, r[5 if 6 <= y < 8 else 4 if y < 10 else 3 if y < 15 else 2 if y < 19 else 1])
        a.rect(44, 0, 8, 24, r[2]); a.rect(44, 0, 8, 1, r[4]); a.rect(51, 0, 1, 24, r[4]); [a.dot(48, y, r[5]) for y in (4, 11, 18)]
    else:
        for k in range(0, 96, 12): a.line(k, 7, k + 11, 17, r[4 if k % 24 else 1])
    a.save(name, "overhead")
    b = Art(28, 308); truss(b, 6, 12, 16, 286, r); b.box(0, 0, 28, 14, r, 2); b.box(1, 296, 26, 12, r, 2); b.outline(); b.save(name, "column"); return a.im, b.im


FONT = {"M": ["#...#", "##.##", "#.#.#", "#.#.#", "#...#", "#...#", "#...#"], "A": [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"], "R": ["####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#"],
        "K": ["#...#", "#..#.", "#.#..", "##...", "#.#..", "#..#.", "#...#"], "E": ["#####", "#....", "#....", "####.", "#....", "#....", "#####"], "T": ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.."]}
BRICK = ["1d0f22", "321a30", "4b2839", "6a3a42", "8f5650", "c98a6e"]


def lantern(a, x, y, drop, ramp):
    a.rect(x, y, 1, drop, INK); y += drop; a.rect(x - 3, y, 7, 2, WOOD[1]); a.disc(x + .5, y + 9, 8, ramp, 2); a.rect(x - 1, y + 4, 3, 10, GOLD[5]); a.rect(x - 3, y + 16, 7, 2, WOOD[1]); a.rect(x, y + 18, 1, 5, CLAY[4])


def bricks(a, x, y, w, h, r=BRICK, t=2):
    a.rect(x, y, w, h, r[t])
    for row, yy in enumerate(range(y, y + h, 7)):
        a.rect(x, yy, w, 1, r[t - 1])
        for xx in range(x + (row % 2) * 7, x + w, 14):
            a.rect(xx, yy, 1, min(7, y + h - yy), r[t - 1])
            if (xx * 7 + row * 13) % 5 == 0: a.rect(xx + 1, yy + 1, min(12, x + w - xx - 1), min(5, y + h - yy - 1), r[t + 1])


def market():
    b = Art(460, 300); rng = random.Random(4)
    # The hall: a warm back wall, arches with lit stalls in them, people buying.
    b.rect(16, 74, 428, 226, "2a1428")
    for y in range(74, 300, 2): b.rect(16, y, 428, 1, mix(rgb("2a1428"), rgb("5c2a34"), (y - 74) / 226))
    for i, x in enumerate((36, 136, 236, 336)):
        b.rect(x, 122, 88, 178, "1a0c1c"); b.poly([(x, 122), (x + 14, 106), (x + 74, 106), (x + 88, 122)], "1a0c1c")
        for y in range(124, 268): b.rect(x + 4, y, 80, 1, mix(rgb("6e3230"), rgb("e08a45"), max(0, 1 - abs(y - 190) / 80)))
        cloth = [(CLAY, CREAM), (GOLD, PLUM), (CREAM, PLUM), (GOLD, CLAY)][i]
        for k in range(10):
            c = cloth[k % 2]; b.rect(x + 2 + k * 8 + 2, 138, 8, 14, c[3]); b.rect(x + 4 + k * 8, 152, 8, 3, c[2]); b.rect(x + 5 + k * 8, 155, 6, 2, c[2]); b.rect(x + 4 + k * 8, 138, 8, 2, c[4])
        for s in range(2):  # Shelves
            b.rect(x + 8, 178 + s * 24, 72, 3, WOOD[2]); b.rect(x + 8, 178 + s * 24, 72, 1, WOOD[4])
            for k in range(9):
                h = rng.randrange(5, 14); r = rng.choice((CLAY, GOLD, PLUM, CREAM, STEEL)); b.rect(x + 10 + k * 8, 178 + s * 24 - h, 6, h, r[2]); b.rect(x + 15 + k * 8, 178 + s * 24 - h, 1, h, r[4]); b.rect(x + 10 + k * 8, 178 + s * 24 - h, 6, 1, r[4])
        # Somebody behind the counter, somebody in front.
        px = x + 24 + i * 9 % 30; b.disc(px, 218, 7, DUSK, 0, 3); b.poly([(px - 11, 244), (px - 8, 226), (px + 8, 226), (px + 11, 244)], DUSK[1]); b.rect(px + 6, 222, 1, 18, "f0a860")
        b.box(x + 4, 240, 80, 32, WOOD, 2); b.rect(x + 2, 238, 84, 4, WOOD[4])
        for k in range(9): b.disc(x + 12 + k * 8, 236 - k % 2 * 2, 4.5, (CLAY, GOLD, CLAY)[k % 3], 2)
        for k in range(3): b.rect(x + 12 + k * 24, 250, 18, 12, WOOD[1]); b.rect(x + 15 + k * 24, 255, 12, 2, CREAM[4])
        b.rect(x + 4, 272, 80, 28, "3a1a2c"); lantern(b, x + 44, 106, 5, (CLAY, GOLD)[i % 2])
    for x in (126, 226, 326): bricks(b, x, 100, 12, 200, BRICK, 2); b.rect(x + 11, 100, 1, 200, BRICK[4])
    b.rect(16, 292, 428, 8, "56303a"); b.rect(16, 292, 428, 1, "c07a5a")
    b.save("lowline", "market_back")

    f = Art(460, 300)
    # Near side: two brick piers, a beam and the awning. Runners pass behind the piers.
    f.poly([(6, 84), (22, 52), (438, 52), (454, 84)], BRICK[1]); f.rect(22, 52, 416, 2, BRICK[4])
    for k in range(27):
        x = 6 + k * 16.6; c = CLAY if k % 2 else CREAM
        for y in range(56, 88):
            lean = (88 - y) / 32 * 16 * (1 - 2 * k / 26); f.rect(round(x + lean), y, 17, 1, c[3 if y < 72 else 2]); f.dot(round(x + lean), y, c[1])
        f.rect(round(x), 88, 17, 9, c[3]); f.rect(round(x) + 2, 97, 13, 2, c[2]); f.rect(round(x) + 5, 99, 7, 1, c[2]); f.rect(round(x), 88, 17, 1, c[4])
    for x in (8, 418):
        bricks(f, x, 96, 34, 204); f.rect(x, 96, 1, 204, BRICK[0]); f.rect(x + 32, 96, 2, 204, BRICK[5]); f.box(x - 4, 284, 42, 16, STEEL, 2); f.box(x - 3, 96, 40, 8, STEEL, 2)
        f.rect(x + 7, 140, 20, 30, INK); f.rect(x + 8, 141, 18, 28, CREAM[4]); [f.rect(x + 11, y, 12 - y % 3 * 2, 1, INK) for y in range(150, 166, 3)]; f.mark(x + 16, 146, 3, CLAY[3], CLAY[3])
        f.rect(x + 13, 188, 9, 14, INK); f.rect(x + 14, 189, 7, 12, GOLD[4]); f.rect(x + 14, 189, 7, 3, GOLD[5])
    # The sign: neon letters in a frame on two legs.
    f.box(112, 2, 236, 48, DUSK, 1); f.rect(116, 6, 228, 40, "1b0d22"); [f.rect(x, 48, 6, 8, STEEL[2]) for x in (130, 324)]
    x = 130
    for ch in "MARKET":
        for off, c, al in ((2, "7a2a4e", 255), (0, None, 255)):
            for j, row in enumerate(FONT[ch]):
                for i, q in enumerate(row):
                    if q == "#": f.rect(x + i * 5 + off, 9 + j * 5 + off, 5, 5, c or ("fff0a8" if j < 3 else "ffc85c"), al)
        x += 34
    for k in range(29): f.rect(117 + k * 8, 4, 3, 2, GOLD[5] if k % 2 else CLAY[4]); f.rect(117 + k * 8, 46, 3, 2, CLAY[4] if k % 2 else GOLD[5])
    # String lights, crates and a plant at the piers.
    ys = f.sag(42, 104, 418, 104, 16, INK)
    for k, xx in enumerate(range(56, 412, 22)): f.rect(xx - 1, ys[xx] + 1, 3, 4, (GOLD[5], CLAY[5], PLUM[5])[k % 3])
    f.outline(); f.save("lowline", "market_front")

    s = Art(18, 196); s.rect(2, 0, 14, 192, STEEL[2])
    for y in range(0, 192, 8): s.rect(2, y, 14, 1, STEEL[4]); s.rect(2, y + 7, 14, 1, STEEL[0]); s.rect(14, y, 2, 7, STEEL[4])
    s.rect(1, 188, 16, 8, GOLD[3]); [s.rect(1 + k * 6, 188, 3, 8, INK) for k in range(3)]; s.save("lowline", "market_shutter")
    look = b.im.copy(); look.alpha_composite(s.im, (30, 104)); look.alpha_composite(f.im); return look


if __name__ == "__main__":
    names = ["lowline", "span", "signal_ward", "foundry", "archive", "skybridge", "blackout"]
    parts = [gantry(n) for n in names]; rails = [overhead("foundry", RUST), overhead("skybridge", TEAL)]; hall = market()
    if "--look" in sys.argv:
        hangs = ["sign", "beam", "screen", "crusher", "tube", "pylon", "shutter"]; v = Image.new("RGBA", (1120, 860), "#40405c")
        for k, im in enumerate(parts):
            v.alpha_composite(im, (4 + k * 158, 10)); v.alpha_composite(Image.open(CHAPTER / f"districts/{names[k]}/{hangs[k]}.png").convert("RGBA"), (32 + k * 158, 26))
        big = hall.resize((920, 600), 0); v.alpha_composite(big, (0, 250))
        for k, (o, c) in enumerate(rails): v.alpha_composite(o, (930, 260 + k * 300)); v.alpha_composite(c.crop((0, 0, 28, 240)), (960, 284 + k * 300))
        (ROOT / "artifacts/polish").mkdir(parents=True, exist_ok=True); v.convert("RGB").save(ROOT / "artifacts/polish/supports.png")
