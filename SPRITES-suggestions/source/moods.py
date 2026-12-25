"""Portraits with moods. Nobody here shows a face, so a mood is in how they hold
themselves, in the light on the visor, in the colour behind them and in a small mark.

One sheet per speaker: a row per mood (MOODS), 48x48 cells, frames side by side.
Rebuild: py SPRITES-suggestions/source/moods.py
"""
from math import cos, radians, sin
from pathlib import Path
import random
from PIL import Image, ImageChops
import forge, runners, contacts
from forge import OX, OY, H, W, rgb

SIZE = 48
OUT = Path(__file__).resolve().parents[1] / "contacts"
GAME = OUT.parents[1] / "rooftop-pursuit/assets/characters/contacts"
MOODS = ("calm", "angry", "sad", "surprised", "panicked")
FRAMES = 4
ZOOM = 1.75
#            head tilt, body lean, down
HOLD = {"calm": (0, 0, 0), "angry": (9, 7, 1), "sad": (24, 9, 4), "surprised": (-15, -7, -2), "panicked": (-5, -4, 0)}
GLOW = {"angry": ("ffb0a0", "ff3b3b"), "sad": ("7f9ed8", "4a65a8"), "surprised": ("ffffff", "fff3b0"), "panicked": ("ffffff", "ff7ac8")}
VISOR = {"9ffcff", "3ef4f2", "ffe08a", "f6b73c", "ffd0ec", "e24fae", "fff0a0", "f2c14e", "fff0a8", "fff6cf", "ffd76a"}
BACK = {"vesper": "2b1830", "tether": "2a2416", "hush": "0f1a30", "cinder": "241420", "parity": "0e2a33", "switch": "241433"}
BACKS = {"angry": ("4a0f1e", "7a1626"), "sad": ("101c3c", "2a4274"), "surprised": ("4a3a14", "8a6a1c"), "panicked": ("33103c", "6a2268")}
MARK = {"angry": ("ff5a4f", "ffc0a8"), "sad": ("6fb4ff", "d6ecff"), "surprised": ("ffd84a", "fff6c8"), "panicked": ("a8e8ff", "ffffff")}


def backdrop(who, mood, k):
    if mood == "calm":
        im = Image.new("RGBA", (SIZE, SIZE), rgb(BACK[who]) + (255,)); light = tuple(min(255, v + 9) for v in rgb(BACK[who]))
        for y in range(30, SIZE, 3): im.paste(light + (255,), (0, y, SIZE, y + 1))
        return im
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


class Close(runners.Actor):
    """The same runner, drawn larger instead of blown up."""
    mood = "calm"; frame = 0
    def on(self, bone): super().on(bone); self.bone = bone
    def at(self, points):
        out = []
        for p in super().at(points):
            x = (p[0] - OX - 32) * ZOOM + OX + 25; y = (p[1] - OY - 11) * ZOOM + OY + 21
            out.append((x, y) + tuple(v * ZOOM for v in p[2:]))
        return out
    def _posed(self, mat, points, bias):
        self.xf = lambda p: p
        return self.limb(mat, Close.at(self, points), bias, posed=True)
    def shape(self, mat, points, depth=4., *rest, **named): return super().shape(mat, points, depth * ZOOM, *rest, **named)
    def light(self, points, color):
        visor = getattr(self, "bone", "") == "head" and color in VISOR and points[0][1] > 5.5  # Not the lamp over Switch
        if visor and self.mood != "calm":
            color = GLOW[self.mood][0 if points[0][1] < 11 else 1]
            if self.mood == "panicked" and self.frame % 4 == (1 if points[0][1] < 11 else 3): return
        if len(points) == 1: points = points * 2
        path = self._path(self.at(points))
        thick = 2 if visor else 1
        for x, y in path:
            for t in range(thick):
                if 0 <= x - t < W and 0 <= y < H: self.fixed[(x - t, y)] = rgb(color)


def portrait(who, mood, k):
    tilt, lean, down = HOLD[mood]; Close.mood, Close.frame = mood, k; shift = 0
    if mood == "panicked": tilt += (-5, 4, -2, 6)[k]; shift = (0, 1, 0, -1)[k]
    if mood == "angry": shift = -4 + (0, 0, 1, 0)[k]
    if mood == "sad": shift = -9
    if mood == "surprised": shift = 3
    if mood in ("calm", "sad"): down += (0, 0, 1, 1)[k]
    old = runners.Actor; runners.Actor = Close
    try: art = getattr(runners, who)(dict(head=tilt, lean=lean, phase=k / FRAMES))
    finally: runners.Actor = old
    art = art.crop((OX - shift, OY - down, OX - shift + SIZE, OY - down + SIZE))
    im = backdrop(who, mood, k); im.alpha_composite(art); mark(im, mood, k); return im


def dispatch(mood, k):
    if mood == "calm": return contacts.dispatch(k)
    turn = {"angry": 7, "sad": 13, "surprised": -9, "panicked": (-6, 3, -4, 5)[k]}[mood]; line = GLOW[mood]
    c, s = cos(radians(turn)), sin(radians(turn)); init = contacts.Sprite.__init__; light = contacts.Sprite.light
    def tilted(self):
        init(self); self.xf = lambda p: (26 + (p[0] - 26) * c - (p[1] - 46) * s, 46 + (p[0] - 26) * s + (p[1] - 46) * c + (3 if mood == "sad" else 0))
    def lit(self, points, color):
        if color in ("72effe", "c8fbff", "1d5568"):
            n = int(points[0][1] - 12) // 3
            if mood == "sad" and n not in (1, 3): return
            if mood == "sad": points = [points[0], (points[0][0] + 4, points[0][1])]
            if mood == "surprised": points = [points[0], (35 - max(0, n - 2), points[0][1])]
            if mood == "panicked" and (n + k) % 2: points = [(points[0][0] + 5, points[0][1]), (points[0][0] + 7, points[0][1])]
            color = line[n % 2]
        light(self, points, color)
    contacts.Sprite.__init__, contacts.Sprite.light = tilted, lit
    try: im = contacts.dispatch(k)
    finally: contacts.Sprite.__init__, contacts.Sprite.light = init, light
    low = rgb(BACKS[mood][0]); im = Image.blend(im, Image.new("RGBA", im.size, low + (255,)), .22); mark(im, mood, k); return im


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


def main():
    OUT.mkdir(exist_ok=True); GAME.mkdir(parents=True, exist_ok=True)
    jobs = {n: (lambda m, k, n=n: portrait(n, m, k)) for n in ("vesper", "tether", "hush", "cinder", "parity")}
    jobs.update(dispatch=dispatch, switch=static, switch_seen=lambda m, k: portrait("switch", m, k))
    view = Image.new("RGBA", (SIZE * 5 * 3, SIZE * len(jobs) * 3))
    for row, (name, draw) in enumerate(jobs.items()):
        sheet = Image.new("RGBA", (SIZE * FRAMES, SIZE * len(MOODS)))
        for y, mood in enumerate(MOODS):
            for k in range(FRAMES): sheet.paste(draw(mood, k), (k * SIZE, y * SIZE))
            view.paste(sheet.crop((0, y * SIZE, SIZE, y * SIZE + SIZE)).resize((SIZE * 3,) * 2, 0), (y * SIZE * 3, row * SIZE * 3))
        sheet.save(GAME / f"{name}.png"); sheet.save(OUT / f"{name}.png")
    view.save(OUT / "moods.png")
    marks = Image.new("RGBA", (SIZE * FRAMES, SIZE * len(MOODS)))
    for y, mood in enumerate(MOODS):
        for k in range(FRAMES):
            one = Image.new("RGBA", (SIZE, SIZE)); mark(one, mood, k); marks.paste(one, (k * SIZE, y * SIZE))
    marks.save(GAME / "marks.png")


if __name__ == "__main__": main()
