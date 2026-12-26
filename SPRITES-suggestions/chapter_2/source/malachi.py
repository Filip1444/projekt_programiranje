"""The splash of Malachi Reeve, for Chapter 2: him in the middle, a name on each side, Dispatch below.

    py malachi.py      writes SPRITES-suggestions/chapter_2/introductions/malachi*.png

Nothing here goes into the game yet: nobody learns this name in Chapter 1.
The same grid as the other introductions: one pixel here is four on the screen.
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[2] / "global/source"))
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
import sculpt
import crew_malachi, places

ROOT = Path(__file__).resolve().parents[3]; OUT = ROOT / "SPRITES-suggestions/chapter_2/introductions"
W, H = 320, 180; MID = W // 2; FEET = 152; ZOOM = .85; TONE = "72effe"; NIGHT = "06060f"
rgb = sculpt.rgb
# Letters: tall and narrow, 40 pixels high, drawn from strokes. (x0, y0, x1, y1) boxes or slanted (points).
TALL, ST = 40, 5

def letter(ch, w):
    """One capital as a mask."""
    im = Image.new("1", (w, TALL)); d = ImageDraw.Draw(im); T = TALL - 1; R = w - 1; box = lambda *a: d.rectangle(a, fill=1); poly = lambda *p: d.polygon(p, fill=1); m = (TALL - ST) // 2; s = ST
    if ch == "M": box(0, 0, s - 1, T); box(R - s + 1, 0, R, T); c = w // 2; poly((s - 1, 0), (s + 1, 0), (c + 1, 17), (c + 1, 26), (c - 2, 26), (s - 1, 9)); poly((R - s + 1, 0), (R - s - 1, 0), (c - 1, 17), (c - 1, 26), (c + 2, 26), (R - s + 1, 9))
    if ch == "A": box(0, 3, s - 1, T); box(R - s + 1, 3, R, T); box(3, 0, R - 3, s - 1); box(0, m + 4, R, m + 3 + s); [d.point((x, y), 1) for x in range(3) for y in range(3) if x + y >= 3]; poly((0, 3), (3, 0), (3, 4)); poly((R, 3), (R - 3, 0), (R - 3, 4))
    if ch == "L": box(0, 0, s - 1, T); box(0, T - s + 1, R, T)
    if ch == "C": box(0, 3, s - 1, T - 3); box(3, 0, R - 3, s - 1); box(3, T - s + 1, R - 3, T); box(R - s + 1, 3, R, 12); box(R - s + 1, T - 12, R, T - 3); [poly(*q) for q in (((0, 3), (3, 0), (3, 4)), ((R, 3), (R - 3, 0), (R - 3, 4)), ((0, T - 3), (3, T), (3, T - 4)), ((R, T - 3), (R - 3, T), (R - 3, T - 4)))]
    if ch == "H": box(0, 0, s - 1, T); box(R - s + 1, 0, R, T); box(0, m, R, m + s - 1)
    if ch == "I": box(0, 0, R, T)
    if ch == "E": box(0, 0, s - 1, T); box(0, 0, R, s - 1); box(0, T - s + 1, R, T); box(0, m, R - 3, m + s - 1)
    if ch == "R": box(0, 0, s - 1, T); box(0, 0, R - 3, s - 1); box(R - s + 1, 3, R, m); box(0, m, R - 3, m + s - 1); poly((R, 3), (R - 3, 0), (R - 3, 4)); poly((R, m), (R - 3, m + s - 1), (R - 3, m)); poly((R - s - 3, m + s - 1), (R - 3, m + s - 1), (R, T), (R - s, T))
    if ch == "V": c = w / 2; poly((0, 0), (s, 0), (c + 1, T - 9), (c + 1, T), (c - 3, T)); poly((R, 0), (R - s, 0), (c - 2, T - 9), (c - 2, T), (c + 2, T))
    return np.array(im)

def blend(im, on, colour, k=1.): im[on] = im[on] * (1 - k) + np.array(rgb(colour)) * k

def word(im, words, widths, x, y, seed, gap=3):
    """Every letter stands on its own strip of the tape that used to cover it."""
    r = np.random.default_rng(seed); spots = []
    for ch, w in zip(words, widths): spots.append((x, ch, w)); x += w + gap
    for x, ch, w in spots:
        a, b = y - int(r.integers(4, 9)), y + TALL + int(r.integers(5, 10)); x0, x1 = x - 2, x + w + gap - 1
        for c in range(max(0, x0), min(W, x1)):  # Torn ends
            up, dn = int(r.integers(0, 2)), int(r.integers(0, 2)); im[a + up:b - dn, c] = im[a + up:b - dn, c] * .1 + np.array(rgb(NIGHT)) * .9
        im[a + 2:b - 2, max(0, x0)] = rgb("16202a")
    face = np.zeros((H, W), bool)
    for x, ch, w in spots: face[y:y + TALL, x:x + w] |= letter(ch, w)
    move = lambda dx, dy: np.roll(face, (dy, dx), (0, 1))
    for k in (3, 2, 1): blend(im, move(k, k), "2f6a78")
    blend(im, move(-1, 0), "ff1a72", .85); blend(im, move(1, 0), "26e6ff", .85); blend(im, face, "fff6ec")
    return face

def small(im, words, y, colour):
    """The game's own letters, a pixel each."""
    sheet = np.array(Image.open(ROOT / "rooftop-pursuit/global/assets/effects/letters.png").convert("RGBA"))[..., 3] > 127; wide = {"D": 11, "I": 5, "S": 11, "P": 11, "A": 12, "T": 10, "C": 11, "H": 12}; total = sum(wide[c] for c in words) + 2 * (len(words) - 1); x = MID - total // 2; left = x
    for c in words:
        n = ord(c) - 32; cell = sheet[n // 16 * 28:n // 16 * 28 + 28, n % 16 * 24:n % 16 * 24 + 24]
        for q, w in zip(*np.nonzero(cell)):
            for d, col in ((1, "0a2a34"), (0, colour)):
                yy, xx = y - 20 + q + d, x - 3 + w + d
                if 0 <= yy < H and 0 <= xx < W and not (d and (im[yy, xx] == rgb(colour)).all()): im[yy, xx] = rgb(col)
        x += wide[c] + 2
    return left, total

def figure():
    sculpt.DIST = 300.; S, _ = crew_malachi.scene(); S.eye = (0., 30.); S.zoom = ZOOM; a = np.array(S.render()); q = S.screen(np.array([[0., 0., 31.]]))[0] / sculpt.SS
    out = np.zeros((H, W, 4), np.uint8); dx, dy = MID - S.ox, FEET - int(round(q[1])); ys, xs = np.nonzero(a[..., 3]); ok = (ys + dy >= 0) & (ys + dy < H) & (xs + dx >= 0) & (xs + dx < W); out[ys[ok] + dy, xs[ok] + dx] = a[ys[ok], xs[ok]]; return out

def main():
    back = np.array(places.few(places.dispatch(180, 0), 64)).astype(float)[:, 20:340]; shift = places.GROUND - FEET - 2; back = np.vstack([back[shift:], np.repeat(back[-1:], shift, 0)]); fig = figure()
    # The dark closes in from both sides, in steps. Behind him the aisle is lit.
    Y, X = np.mgrid[:H, :W]; far = np.hypot((X - MID) / 170, (Y - 60) / 120); back *= np.select([far < .22, far < .36, far < .55, far < .8], [1.12, .92, .72, .54], .40)[..., None]; back = np.clip(back, 0, 255)
    r = np.random.default_rng(21)
    def page(im, x, y, w, h, lean, light):
        """A loose sheet in the air."""
        for q in range(h):
            for p in range(w):
                yy, xx = int(y + q + p * lean), int(x + p + q * lean * -.4)
                if 0 <= yy < H and 0 <= xx < W: c = "0a0e14" if q in (3, 4) and 1 < p < w - 2 and h > 6 else ("7f927e" if q % 2 == 0 and 0 < p < w - 1 and 0 < q < h - 1 else "d8e2c4"); im[yy, xx] = np.array(rgb(c)) * light
    for i in range(46): x, y = r.uniform(0, W), r.uniform(-4, 150); k = r.random(); page(back, x, y, int(3 + 5 * k), int(2 + 6 * k), r.uniform(-.7, .7), .45 + .3 * k)
    # Five lines, every route he ever sent them on; and a pink one that nobody planned, full of gaps.
    paths = {"ee4440": [(140, 62), (112, 34), (66, 34), (48, 16), (-2, 16)], "f6b73c": [(146, 54), (118, 26), (92, 26), (72, 6), (-2, 6)], "9a7be0": [(133, 60), (133, 20), (111, -2)], "f47ab0": [(187, 60), (187, 20), (209, -2)], "ff8a2e": [(174, 54), (202, 26), (228, 26), (248, 6), (322, 6)], "4fd3cc": [(180, 62), (208, 34), (254, 34), (272, 16), (322, 16)]}
    def route(im, pts, c):
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            n = int(max(abs(x1 - x0), abs(y1 - y0)))
            for i in range(n + 1):
                if c == "f47ab0" and (i // 5) % 3 == 2: continue
                x, y = int(round(x0 + (x1 - x0) * i / n)), int(round(y0 + (y1 - y0) * i / n))
                for d, k in ((-1, .45), (2, .45), (0, 1.), (1, 1.)):
                    yy, xx = (y + d, x) if x0 != x1 else (y, x + d)
                    if 0 <= yy < H and 0 <= xx < W: im[yy, xx] = im[yy, xx] * (1 - k) + np.array(rgb(c)) * k
        for x, y in pts[2 if len(pts) > 3 else 1:-1]:
            for yy in range(y - 2, y + 4):
                for xx in range(x - 2, x + 4):
                    e = (yy in (y - 2, y + 3)) + (xx in (x - 2, x + 3))
                    if e < 2 and 0 <= yy < H and 0 <= xx < W: im[yy, xx] = rgb(c) if e else rgb("fff6ec")
    for c, pts in paths.items(): route(back, pts, c)
    im = back.copy(); place = im.copy()
    # His likeness in the floor, and the shadow he stands in.
    low = fig[:FEET][::-1][:H - FEET]; k = (low[..., 3:] / 255.) * np.where(np.arange(len(low)) < 7, .34, .18)[:, None, None]; im[FEET:FEET + len(low)] = im[FEET:FEET + len(low)] * (1 - k) + low[..., :3] * .8 * k
    for y, half in ((FEET - 2, 34), (FEET - 1, 44), (FEET, 50), (FEET + 1, 44), (FEET + 2, 30)): im[y, MID - half:MID + half] *= .35
    # The names, behind his shoulders but in front of everything else.
    top = 47; word(im, "MALACHI", (18, 14, 12, 14, 14, 14, 5), 5, top, 3, 3); word(im, "REEVE", (20, 19, 19, 20, 19), 206, top, 8, 3)
    on = fig[..., 3] > 0; im[on] = fig[..., :3][on]
    # The stamp comes down: its print is the broken line.
    for x in range(MID - 40, MID + 41):
        t = (x - MID + 40) / 80
        if not .80 < t < .88 and not on[FEET + 1, x]: im[FEET + 1, x] = rgb("f4ffff"); im[FEET + 2, x] = rgb("4fd8f0")
    for y in range(157, 177): half = 58 + (177 - y) // 2; im[y, MID - half:MID + half] = im[y, MID - half:MID + half] * .14 + np.array(rgb(NIGHT)) * .86; im[y, [MID - half - 2, MID - half - 1, MID + half, MID + half + 1]] = rgb(TONE)
    small(im, "DISPATCH", 174, TONE)
    for i in range(16): x, y = r.uniform(0, W), r.uniform(100, 178); (page(im, x, y, int(r.integers(6, 11)), int(r.integers(6, 10)), r.uniform(-.6, .6), 1.) if abs(x - MID) > 74 else None)
    OUT.mkdir(parents=True, exist_ok=True); big = lambda a, m="RGB": Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), m).resize((W * 4, H * 4), 0)
    big(im).save(OUT / "malachi.png"); big(place).save(OUT / "malachi_place.png"); big(fig, "RGBA").save(OUT / "malachi_figure.png")

if __name__ == "__main__": main()
