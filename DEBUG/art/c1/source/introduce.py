"""The pictures that introduce the crew: the approved figures (crew_*.py), each in its own place (places.py).

    py introduce.py [name ...]     writes DEBUG/art/c1/introductions/ and the game's NECESSARY/c1/assets/intros/
    py introduce.py look [name ..] only a quick look, in DEBUG/artifacts/story/sculpt/look.png

One pixel here is four on the screen. The place is 360 wide, 40 more than the screen shows.
Besides <name>.png and <name>_place.png the game gets what somebody's own entrance needs:
<name>_shape.png (the figure in plain white), tether_parts.png (what he is put together
from, see parts()) and switch_lamps.png (the street with none to five of its lamps lit).
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[3] / "art/global/source"))
import importlib, sys, time
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import numpy as np
from PIL import Image
import places
from places import GROUND, H, W, rgb

ROOT = Path(__file__).resolve().parents[3]; OUT = ROOT / "art/c1/introductions"; GAME = ROOT.parent / "NECESSARY/c1/assets/intros"
NAMES = ("vesper", "tether", "hush", "cinder", "dispatch", "parity", "switch")
# Nobody is shown Dispatch before Chapter 2, so this picture stays out of the game.
LATER = ("dispatch",)
# The column of the picture the middle of the figure stands on, and how deep the floor mirrors it.
SPOT = {"vesper": 129, "tether": 100, "hush": 112, "cinder": 112, "dispatch": 96, "parity": 108, "switch": 112}
GLOSS = {"vesper": .0, "tether": .16, "hush": .42, "cinder": .16, "dispatch": .20, "parity": .36, "switch": .34}
FEET = {"switch": 175}
ZOOM = {"switch": .92}  # Or the pole would touch the top of the screen.
SHAPES = ("vesper", "cinder", "parity")


def shaded(a):
    """Dispatch is only half there: a shape against the light, with a bright edge and the visor still reading."""
    body = a[..., 3] > 0; c = a[..., :3].astype(float); light = c @ np.array([.3, .59, .11]); edge = np.zeros(body.shape, bool)
    for dy, dx in ((0, 1), (0, -1), (1, 0)): edge |= body & ~np.roll(body, (dy, dx), (0, 1))
    tones = np.array([rgb(h) for h in ("03080a", "071215", "0b1c1f", "12292b", "1c3c3b")]); out = tones[np.clip(light / 34, 0, 4).astype(int)]
    lamp = (c[..., 2] > 190) & (c[..., 1] > 190) | (c[..., 0] > 210) & (c[..., 1] < 150); out[lamp] = c[lamp]; brass = (c[..., 0] > 200) & (c[..., 1] > 130) & (c[..., 2] < 120) & ~lamp; out[brass] = c[brass] * .42
    rim = np.where(np.arange(len(a))[:, None] < np.nonzero(body.any(1))[0][0] + 62, 1, 0) * edge; out[edge] = rgb("2f6e54"); out[rim > 0] = rgb("8fe0aa"); return np.dstack([out, a[..., 3]]).astype(np.uint8)


def figure(who, **other):
    """The figure on a clear picture as large as the place, with its shadow and its likeness in the floor."""
    S, _ = importlib.import_module("crew_" + who).scene(**other); S.zoom = ZOOM.get(who, 1.); a = np.array(S.render()); a = shaded(a) if who == "dispatch" else a; ground = round(S.ground - 60 + 60 * S.zoom); feet = FEET.get(who, GROUND); im = np.zeros((H, W, 4), np.uint8); rows = np.nonzero(a[..., 3].any(1))[0]; cols = np.nonzero((a[ground - 60:ground, :, 3] > 0).any(0))[0]; left = SPOT[who] - int(S.ox)
    def put(src, y0, k):
        for y in range(src.shape[0]):
            t = y0 + y
            if not 0 <= t < H: continue
            for x in np.nonzero(src[y, :, 3])[0]:
                if 0 <= x + left < W: im[t, x + left] = (*src[y, x, :3], int(src[y, x, 3] * k(y)))
    if GLOSS[who]:
        turned = a[:ground][::-1].copy(); turned[..., :3] = turned[..., :3] * .8; put(turned[:H - feet], feet, lambda y: GLOSS[who] * (1 if y < 5 else .7 if y < 10 else .4))
    feet_at = a[ground - 7:ground + 1, :, 3].any(0); x = 0
    while x < len(feet_at):  # A flat shadow under each foot
        if not feet_at[x]: x += 1; continue
        b = x
        while b < len(feet_at) and feet_at[b:b + 4].any(): b += 1
        for y, grow, k in ((-1, 4, 150), (0, 7, 150), (1, 6, 130), (2, 3, 90)):
            if 0 <= feet + y < H: im[feet + y, max(0, left + x - grow):left + b + grow] = (4, 4, 12, k)
        x = b + 1
    over = np.zeros_like(im); keep = im.copy(); im[:] = 0; put(a[:min(ground + 2, a.shape[0])], feet - ground, lambda y: 1.); on = im[..., 3] > 0; keep[on] = im[on]; return Image.fromarray(keep), Image.fromarray(im)


# Tether's parts in the order they lock on: a line through each in the picture, and how thick it is.
LIMBS = (((68, 165), (69, 144), 9), ((154, 163), (133, 146), 9), ((69, 136), (84, 116), 9), ((126, 138), (108, 116), 9), ((95, 84), (97, 116), 14),
         ((73, 88), (73, 88), 9), ((113, 86), (128, 90), 8), ((83, 74), (72, 60), 10), ((67, 54), (57, 36), 8), ((98, 72), (98, 58), 11))
# The way his chain runs: off the floor, through the coil to the low hand; over the back, through the raised hand, to the hook.
CHAIN = ((82, 165), (111, 165), (135, 135), (135, 118), (130, 104), (126, 90)), ((76, 110), (62, 95), (46, 70), (48, 48), (58, 36), (66, 21), (95, 16), (140, 20), (172, 33), (187, 45), (188, 52))
CHUNKS = (4, 10)


def away(x, y, a, b):
    """How far the points are from a line, and how far along it (0 to 1)."""
    a, b = np.array(a, float), np.array(b, float); d = b - a; t = np.clip(((x - a[0]) * d[0] + (y - a[1]) * d[1]) / max(d @ d, 1e-6), 0, 1); return np.hypot(x - a[0] - t * d[0], y - a[1] - t * d[1]), t


def parts(whole, bare):
    """All that Tether is put together from, each on a picture of its own, 6 to a row: a truss in his shape,
    his shadow on the floor, his ten parts, his chain in fourteen pieces and the hook. On top of each other they are the picture."""
    body = np.array(figure("tether", chains=lambda *_: None)[1]); full, floor = np.array(bare), np.array(whole); y, x = np.mgrid[0:H, 0:W]; out = []
    def take(src, mask): a = np.zeros_like(src); a[mask] = src[mask]; out.append(a)
    skin = body[..., 3] > 0; inner = skin.copy()
    for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)): inner &= np.roll(skin, (dy, dx), (0, 1))
    core = inner.copy()
    for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)): core &= np.roll(inner, (dy, dx), (0, 1))
    truss = np.zeros_like(body); u, v = x % 16, y % 16; bar = core & ((np.abs(u - v) < 2) | (np.abs(u + v - 15) < 2) | (v < 2)); lit = core & ((u - v == -1) | (u + v == 14) | (v == 0)); joint = core & (((u < 2) | (u > 14)) & (v < 2) | (np.abs(u - 7.5) < 1) & (np.abs(v - 7.5) < 1))
    for where, tone in ((skin, "0a1020"), (bar, "3f5578"), (lit, "6f8cb0"), (inner & ~core, "a9c0d8"), (joint, "ffb03a")): truss[where] = (*rgb(tone), 255)
    out.append(truss)
    take(floor, full[..., 3] == 0)
    near = np.argmin([away(x, y, a, b)[0] - r for a, b, r in LIMBS], 0)
    for i in range(len(LIMBS)): take(body, skin & (near == i))
    links = (full != body).any(2) & (full[..., 3] > 0); hook = links & (x > 174) & (y > 50); far, at = [], []
    for way, count in zip(CHAIN, CHUNKS):
        long = np.array([np.hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(way, way[1:])]); before = np.concatenate([[0], np.cumsum(long)]); ds, ts = zip(*(away(x, y, a, b) for a, b in zip(way, way[1:]))); best = np.argmin(ds, 0)
        far.append(np.min(ds, 0)); at.append(np.clip(((before[best] + np.take_along_axis(np.array(ts), best[None], 0)[0] * long[best]) / before[-1] * count).astype(int), 0, count - 1))
    which = np.argmin(far, 0)
    for i, count in enumerate(CHUNKS):
        for n in range(count): take(full, links & ~hook & (which == i) & (at[i] == n))
    take(full, hook)
    again = body.copy()
    for a in out[-sum(CHUNKS) - 1:]: again[a[..., 3] > 0] = a[a[..., 3] > 0]
    assert (again == full).all(), "the parts do not add up to the picture"
    sheet = np.zeros((H * -(-len(out) // 6), W * 6, 4), np.uint8)
    for i, a in enumerate(out): sheet[i // 6 * H:i // 6 * H + H, i % 6 * W:i % 6 * W + W] = a
    return Image.fromarray(sheet)


def lamps(count): return places.switch(count)

def make(who):
    t = time.time(); whole, bare = figure(who); extra = {}
    if who in SHAPES: a = np.array(bare); a[..., :3] = 255; extra["shape"] = Image.fromarray(a)
    if who == "tether": extra["parts"] = parts(whole, bare)
    return who, None if who == "switch" else places.place(who), whole, extra, time.time() - t


def main():
    look = sys.argv[1:2] == ["look"]; names = sys.argv[2 if look else 1:] or NAMES
    with ProcessPoolExecutor(4) as pool:
        street = pool.map(lamps, range(7)) if "switch" in names else (); done = list(pool.map(make, names)); street = list(street)
    if street:  # One set of colours for all seven, so that nothing but the light changes.
        street = places.few(np.vstack(street), 80); i = names.index("switch"); who, _, fig, extra, t = done[i]; extra["lamps"] = street.crop((0, 0, W, H * 6)); done[i] = (who, street.crop((0, H * 6, W, H * 7)), fig, extra, t)
    if look:
        o = Image.new("RGB", (640 * 2 + 8, (len(done) + 1) // 2 * 368))
        for i, (who, back, fig, _, t) in enumerate(done): one = back.convert("RGBA"); one.alpha_composite(fig); o.paste(one.crop((20, 0, 340, 180)).convert("RGB").resize((640, 360), 0), (i % 2 * 648, i // 2 * 368)); print(who, round(t, 1), "s", len(back.getcolors(1 << 20)), "colours")
        out = ROOT / "artifacts/story/sculpt/look.png"; out.parent.mkdir(parents=True, exist_ok=True); o.save(out); return
    OUT.mkdir(parents=True, exist_ok=True); GAME.mkdir(parents=True, exist_ok=True)
    for who, back, fig, extra, _ in done:
        if who not in LATER: [im.save(GAME / f"{who}{part}.png") for part, im in {"_place": back, "": fig, **{"_" + k: v for k, v in extra.items()}}.items()]
        one = back.convert("RGBA"); one.alpha_composite(fig); one.crop((20, 0, 340, 180)).convert("RGB").resize((1280, 720), 0).save((ROOT.parent / "NECESSARY/WIP/c2/art/introductions" if who in LATER else OUT) / f"{who}.png")


if __name__ == "__main__": main()
