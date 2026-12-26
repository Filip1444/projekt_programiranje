"""Portraits with moods. Nobody here shows a face, so a mood is in how they hold
themselves, in the light on the visor, in the colour behind them and in a small mark.

One sheet per speaker: a row per mood (MOODS), 48x48 cells, frames side by side.
Rebuild: py SPRITES-suggestions/global/source/moods.py
"""
from pathlib import Path
import os, random
from PIL import Image, ImageChops
from concurrent.futures import ProcessPoolExecutor
import closeups, contacts
from build import png
from forge import rgb

SIZE = 48
OUT = Path(__file__).resolve().parents[1] / "contacts"
GAME = OUT.parents[2] / "rooftop-pursuit/global/assets/characters/contacts"
MOODS = ("calm", "angry", "sad", "surprised", "panicked")
FRAMES = 4
GLOW = {"angry": ("ffb0a0", "ff3b3b"), "sad": ("7f9ed8", "4a65a8"), "surprised": ("ffffff", "fff3b0"), "panicked": ("ffffff", "ff7ac8")}
BACKS = {"angry": ("4a0f1e", "7a1626"), "sad": ("101c3c", "2a4274"), "surprised": ("4a3a14", "8a6a1c"), "panicked": ("33103c", "6a2268")}
MARK = {"angry": ("ff5a4f", "ffc0a8"), "sad": ("6fb4ff", "d6ecff"), "surprised": ("ffd84a", "fff6c8"), "panicked": ("a8e8ff", "ffffff")}


def backdrop(mood, k):
    low, high = (rgb(c) + (255,) for c in BACKS[mood]); im = Image.new("RGBA", (SIZE, SIZE), low); p = im.load(); rng = random.Random(5)
    for y in range(SIZE):
        for x in range(SIZE):
            if mood == "angry": on = (x + y * 2 + k * 5) % 20 < 6
            elif mood == "sad": on = False
            elif mood == "surprised":
                from math import atan2, hypot
                on = hypot(x - 26, y - 22) > 19 and int(atan2(y - 22, x - 26) * 9 / 3.1416 + 20 + (k % 2) * .5) % 2 == 0
            else: on = (y + (x // 7 + k * 2) * 3) % 11 < 3 and (x // 7 + y // 9 + k) % 3
            if on: p[x, y] = high
    if mood == "sad":
        for _ in range(17):
            x, y, tall = rng.randrange(SIZE), rng.randrange(SIZE), rng.randrange(4, 9)
            for j in range(tall): p[x, (y + j + k * 12) % SIZE] = high
    return im


def mark(im, mood, k):
    """Drawn in the corner behind the head, where the pose has made room."""
    if mood == "calm": return
    dark, light = (rgb(c) + (255,) for c in MARK[mood]); ink = rgb("0a0714") + (255,); m = Image.new("RGBA", (SIZE, SIZE)); p = m.load()
    def dot(x, y, c):
        if 0 <= x < SIZE and 0 <= y < SIZE: p[int(x), int(y)] = c
    if mood == "angry":  # Four bent strokes round a point
        big = k % 2
        for sx in (-1, 1):
            for sy in (-1, 1):
                for j in range(5 + big):
                    for t in (0, 1): dot(8 + sx * (2 + j), 8 + sy * (2 + t), dark); dot(8 + sx * (2 + t), 8 + sy * (2 + j), dark)
                dot(8 + sx * 2, 8 + sy * 2, light)
    if mood == "sad":
        y = 5 + k * 2
        for j, half in enumerate((0, 0, 1, 1, 2, 2, 2, 1)):
            for x in range(-half, half + 1): dot(8 + x, y + j, dark)
        dot(7, y + 5, light); dot(7, y + 4, light)
    if mood == "surprised":
        lift = (0, 1, 1, 0)[k]
        for j in range(9):
            for x in range(3 if j < 6 else 2): dot(6 + x, 4 - lift + j, light if x == 0 else dark)
        for j in range(3):
            for x in range(3): dot(6 + x, 15 - lift + j, light if x == 0 and j == 0 else dark)
    if mood == "panicked":  # Drops fly off both sides
        for n, (x, y, dx, dy) in enumerate(((9, 14, -2, -2), (7, 23, -2, 0), (15, 9, -1, -2), (41, 13, 2, -2))):
            s = (k + n) % 3; x += dx * s; y += dy * s
            for j in range(4):
                dot(x + dx * j / 2, y + dy * j / 2, dark); dot(x + 1 + dx * j / 2, y + dy * j / 2, light if j < 2 else dark)
    solid = m.getchannel("A"); edge = Image.new("L", (SIZE, SIZE))
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)): edge = ImageChops.lighter(edge, ImageChops.offset(solid, dx, dy))
    im.paste(ink, (0, 0), edge); im.alpha_composite(m)


def portrait(who, mood, k):
    """Their own wall and bust (closeups.py), under the colour of the mood."""
    wall, art = closeups.bust(who, mood, k, GLOW)
    if mood != "calm": wall = Image.blend(wall, backdrop(mood, k), .45)
    im = wall; im.alpha_composite(art)
    if mood != "calm": im = Image.blend(im, Image.new("RGBA", im.size, rgb(BACKS[mood][0]) + (255,)), .12)
    mark(im, mood, k); return im


def static(mood, k):
    """Switch before anyone has seen them: the same hole in the signal, in a different state."""
    im = contacts.switch(k if mood != "panicked" else (1, 2, 5, 7)[k % 4])
    if mood == "calm": return im
    r, g, b, a = im.split()
    gain = {"angry": (1.15, .35, .45), "sad": (.38, .55, 1.0), "surprised": (1.2, 1.5, 1.2), "panicked": (1.1, .8, 1.1)}[mood]
    im = Image.merge("RGBA", [ch.point(lambda v, f=f: min(255, int(v * f))) for ch, f in zip((r, g, b), gain)] + [a])
    if mood == "sad": im = ImageChops.offset(im, 0, 5); im.paste(rgb("0a0f22") + (255,), (0, 0, SIZE, 5))
    if mood == "surprised": im = im.resize((56, 56), Image.NEAREST).crop((4, 5, 52, 53))
    if mood == "panicked":
        rng = random.Random(k)
        for y in range(0, SIZE, 6): im.paste(ImageChops.offset(im.crop((0, y, SIZE, y + 6)), rng.choice((-9, -4, 0, 5, 10)), 0), (0, y))
    mark(im, mood, k); return im


def draw(job):
    who, mood, k = job; return static(mood, k) if who == "switch" else portrait("switch" if who == "switch_seen" else who, mood, k)


def main():
    OUT.mkdir(exist_ok=True); GAME.mkdir(parents=True, exist_ok=True)
    names = ("vesper", "tether", "hush", "cinder", "parity", "dispatch", "switch", "switch_seen"); jobs = [(n, m, k) for n in names for m in MOODS for k in range(FRAMES)]
    with ProcessPoolExecutor(max(2, min(7, (os.cpu_count() or 4) - 1))) as pool: done = dict(zip(jobs, pool.map(draw, jobs, chunksize=2)))
    view = Image.new("RGBA", (SIZE * 5 * 3, SIZE * len(names) * 3))
    for row, name in enumerate(names):
        sheet = Image.new("RGBA", (SIZE * FRAMES, SIZE * len(MOODS)))
        for y, mood in enumerate(MOODS):
            for k in range(FRAMES): sheet.paste(done[name, mood, k], (k * SIZE, y * SIZE))
            view.paste(sheet.crop((0, y * SIZE, SIZE, y * SIZE + SIZE)).resize((SIZE * 3,) * 2, 0), (y * SIZE * 3, row * SIZE * 3))
        png(sheet, GAME / f"{name}.png"); png(sheet, OUT / f"{name}.png")
    png(view, OUT / "moods.png")
    marks = Image.new("RGBA", (SIZE * FRAMES, SIZE * len(MOODS)))
    for y, mood in enumerate(MOODS):
        for k in range(FRAMES):
            one = Image.new("RGBA", (SIZE, SIZE)); mark(one, mood, k); marks.paste(one, (k * SIZE, y * SIZE))
    png(marks, GAME / "marks.png")


if __name__ == "__main__": main()
