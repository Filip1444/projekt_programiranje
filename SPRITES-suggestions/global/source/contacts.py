"""Radio contacts: Dispatch and the glitch that calls itself Switch.

Each is a strip of 48x48 frames, written here and into the game.
Rebuild: py SPRITES-suggestions/global/source/contacts.py
"""
from pathlib import Path
import random
from PIL import Image, ImageFilter
from forge import Sprite, OX, OY, rgb

OUT = Path(__file__).resolve().parents[1]
GAME = OUT.parents[1] / "rooftop-pursuit/global/assets/characters/contacts"
SIZE = 48


def bust(draw):
    s = Sprite(); s.pose = {}; draw(s)
    return s.image(rim="2b6f8c").crop((OX, OY, OX + SIZE, OY + SIZE))


def dispatch(frame):
    """An archivist who took the last copy. The visor reads out records; one row is always blank."""
    back = Image.new("RGBA", (SIZE, SIZE), rgb("071421") + (255,))
    rng = random.Random(7)
    for y in range(2, SIZE, 7):  # Wall of archive drawers, a few of them lit.
        for x in range(1, SIZE, 9):
            lit = rng.random(); tone = "0d2a3c" if lit < .6 else ("14506a" if lit < .9 else "2aa6bd")
            back.paste(rgb(tone) + (255,), (x, y, x + 7, y + 5)); back.paste(rgb("071421") + (255,), (x + 2, y + 2, x + 5, y + 3))

    def draw(s):
        coat = s.material("08121f", "10273a", "1c4558", "2f6d7d", "58a3a8"); shell = s.material("26364a", "4a6379", "7f9dac", "b9d2d4", "eefaf2")
        glass = s.material("030a12", "061622", "0b2433", "14384a"); brass = s.material("5a3516", "a8702a", "e8b04a", "ffe6a0")
        s.shape(coat, [(2, 50), (5, 39), (14, 34), (24, 33), (35, 35), (43, 40), (46, 50)], 7)
        s.limb(coat, [(24, 26, 6), (24, 35, 7)], -.15)
        s.shape(shell, [(9, 15), (13, 6), (22, 2.5), (31, 4), (36, 10), (36, 20), (32, 28), (24, 31), (15, 28), (10, 22)], 9)
        s.shape(glass, [(20, 9), (34, 8.5), (38, 14), (37, 22), (32, 29), (24, 29), (19.5, 21)], 4, True, .02)
        s.seam([(12, 9), (18, 6), (26, 4)], -1); s.seam([(17, 8), (16, 26)], -1)
        # Tall archive collar, open at the front, with a records key on a chain.
        s.shape(coat, [(6, 40), (9, 27), (15, 25), (19, 32), (27, 39), (22, 47), (8, 48)], 4, True, .08)
        s.shape(coat, [(41, 42), (41, 32), (37, 28), (33, 33), (28, 39), (31, 46), (40, 47)], 3, True, -.04)
        s.light([(26, 41), (27, 44)], "a8702a"); s.shape(brass, [(25.5, 43), (30, 43), (30, 47.5), (25.5, 47.5)], 1.6, False)
        # Headset: the one thing never taken off.
        s.shape(brass, [(9, 14), (13, 12), (17, 14), (18, 19), (15, 23), (11, 23), (8, 19)], 3); s.shape(coat, [(11, 16), (14, 15), (15.6, 18), (13.4, 21), (10.8, 19.4)], 2, True, -.1)
        s.light([(12, 11), (10, 3), (10, 0)], "7f9dac"); s.light([(10, 0)], "ff876b" if frame % 4 < 2 else "7a3a34")
        s.light([(15, 23), (21, 28), (25, 29)], "e8b04a")
        # Records scroll by. A gap travels with them: someone who is missing.
        for row in range(5):
            y = 12 + row * 3; k = (row + frame) % 4; start = 23 + (1 if row > 3 else 0)
            if k == 2: s.light([(start, y)], "1d5568"); continue
            end = start + (10, 7, 0, 11)[k]
            s.light([(start, y), (min(end, 35 - max(0, row - 2)), y)], "72effe" if k else "c8fbff")
    back.alpha_composite(bust(draw)); return back


def switch(frame):
    """Nobody sees Switch: a figure-shaped hole in the signal."""
    rng = random.Random(40 + frame)
    figure = Image.new("L", (SIZE, SIZE)); px = figure.load()
    for y in range(SIZE):
        for x in range(SIZE):
            head = ((x - 24) / 10.5) ** 2 + ((y - 18) / 13) ** 2 < 1
            shoulders = y > 30 and ((x - 24) / 21) ** 2 + ((y - 50) / 19) ** 2 < 1
            if head or shoulders: px[x, y] = 235 - int(y * 1.6)
    figure = figure.filter(ImageFilter.GaussianBlur(2.4))
    shape = figure.resize((16, 16), Image.BOX).resize((SIZE, SIZE), Image.NEAREST)  # Censored to 3-pixel blocks.
    shift = [0] * SIZE; y = 0
    while y < SIZE:  # Torn bands slide sideways.
        tall = rng.choice((2, 3, 3, 5, 7)); slide = rng.choice((0, 0, 1, -1, 3, -4, 7, -8)) if frame % 4 else rng.choice((0, 0, 1, -1))
        for k in range(y, min(SIZE, y + tall)): shift[k] = slide
        y += tall
    split = (2, 3, 2, 5)[frame % 4]
    out = Image.new("RGBA", (SIZE, SIZE))
    for y in range(SIZE):
        for x in range(SIZE):
            at = lambda d: shape.getpixel((min(SIZE - 1, max(0, x - shift[y] + d)), y)) / 255
            r, g, b = at(split), at(0), at(-split)
            noise = rng.random() * .10
            c = [22 + 232 * r + 60 * noise, 8 + 95 * min(r, g, b) + 40 * noise, 34 + 214 * b + 90 * noise]
            if y % 3 == 2: c = [v * .62 for v in c]
            out.putpixel((x, y), tuple(int(min(255, v)) for v in c) + (255,))
    for _ in range(9 if frame % 4 else 4):  # Dropped packets.
        x, y, w = rng.randrange(SIZE - 4), rng.randrange(SIZE - 2), rng.choice((3, 5, 8, 14))
        if 8 < y < 27 and x < 35 and x + w > 13: y += 20  # Never on the head, where specks could read as eyes.
        out.paste(rgb(rng.choice(("ff4fa3", "3ef4f2", "14061e", "14061e", "ffd3ef"))) + (255,), (x, y, min(SIZE, x + w), y + rng.choice((1, 1, 2))))
    return out


def main():
    """moods.py turns these into the sheets the game uses."""
    import moods; moods.main()


if __name__ == "__main__":
    main()
