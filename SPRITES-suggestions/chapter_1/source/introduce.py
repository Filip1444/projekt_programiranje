"""The pictures that introduce the crew: the approved figures (crew_*.py), each in its own place (places.py).

    py introduce.py [name ...]     writes SPRITES-suggestions/chapter_1/introductions/ and the game's chapter_1/assets/intros/
    py introduce.py look [name ..] only a quick look, in artifacts/story/sculpt/look.png

One pixel here is four on the screen. The place is 360 wide, 40 more than the screen shows.
Besides <name>.png and <name>_place.png the game gets what somebody's own entrance needs:
<name>_shape.png (the figure in plain white), tether_swing.png (hanging from the raised hand
at six angles) and switch_lamps.png (the street with none to five of its lamps lit).
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[2] / "global/source"))
import importlib, sys, time
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import numpy as np
from PIL import Image
import places
from places import GROUND, H, W, rgb

ROOT = Path(__file__).resolve().parents[3]; OUT = ROOT / "SPRITES-suggestions/chapter_1/introductions"; GAME = ROOT / "rooftop-pursuit/chapter_1/assets/intros"
NAMES = ("vesper", "tether", "hush", "cinder", "dispatch", "parity", "switch")
# Nobody is shown Dispatch before Chapter 2, so this picture stays out of the game.
LATER = ("dispatch",)
# The column of the picture the middle of the figure stands on, and how deep the floor mirrors it.
SPOT = {"vesper": 129, "tether": 100, "hush": 112, "cinder": 112, "dispatch": 96, "parity": 108, "switch": 112}
GLOSS = {"vesper": .0, "tether": .16, "hush": .42, "cinder": .16, "dispatch": .20, "parity": .36, "switch": .34}
FEET = {"switch": 175}
ZOOM = {"switch": .92}  # Or the pole would touch the top of the screen.
SHAPES = ("vesper", "cinder", "parity")
# Tether's raised hand in the picture, and in a frame of the swing.
HAND = (59, 43); SWING = (360, 330); HOLD = (150, 120); ANGLES = (-40, -30, -20, -10, 0, 10)


def shaded(a):
    """Dispatch is only half there: a shape against the light, with a bright edge and the visor still reading."""
    body = a[..., 3] > 0; c = a[..., :3].astype(float); light = c @ np.array([.3, .59, .11]); edge = np.zeros(body.shape, bool)
    for dy, dx in ((0, 1), (0, -1), (1, 0)): edge |= body & ~np.roll(body, (dy, dx), (0, 1))
    tones = np.array([rgb(h) for h in ("03080a", "071215", "0b1c1f", "12292b", "1c3c3b")]); out = tones[np.clip(light / 34, 0, 4).astype(int)]
    lamp = (c[..., 2] > 190) & (c[..., 1] > 190) | (c[..., 0] > 210) & (c[..., 1] < 150); out[lamp] = c[lamp]; brass = (c[..., 0] > 200) & (c[..., 1] > 130) & (c[..., 2] < 120) & ~lamp; out[brass] = c[brass] * .42
    rim = np.where(np.arange(len(a))[:, None] < np.nonzero(body.any(1))[0][0] + 62, 1, 0) * edge; out[edge] = rgb("2f6e54"); out[rim > 0] = rgb("8fe0aa"); return np.dstack([out, a[..., 3]]).astype(np.uint8)


def figure(who):
    """The figure on a clear picture as large as the place, with its shadow and its likeness in the floor."""
    S, _ = importlib.import_module("crew_" + who).scene(); S.zoom = ZOOM.get(who, 1.); a = np.array(S.render()); a = shaded(a) if who == "dispatch" else a; ground = round(S.ground - 60 + 60 * S.zoom); feet = FEET.get(who, GROUND); im = np.zeros((H, W, 4), np.uint8); rows = np.nonzero(a[..., 3].any(1))[0]; cols = np.nonzero((a[ground - 60:ground, :, 3] > 0).any(0))[0]; left = SPOT[who] - int(S.ox)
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


def lamps(count): return places.switch(count)

def make(who):
    t = time.time(); whole, bare = figure(who); extra = {}
    if who in SHAPES: a = np.array(bare); a[..., :3] = 255; extra["shape"] = Image.fromarray(a)
    if who == "tether":
        sheet = Image.new("RGBA", (SWING[0], SWING[1] * len(ANGLES)))
        for i, angle in enumerate(ANGLES):
            one = Image.new("RGBA", SWING); one.alpha_composite(bare.crop((0, 0, W, H)), (HOLD[0] - HAND[0], HOLD[1] - HAND[1])); sheet.paste(one.rotate(angle, Image.NEAREST, center=HOLD), (0, i * SWING[1]))
        extra["swing"] = sheet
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
        o.save(ROOT / "artifacts/story/sculpt/look.png"); return
    OUT.mkdir(parents=True, exist_ok=True); GAME.mkdir(parents=True, exist_ok=True)
    for who, back, fig, extra, _ in done:
        if who not in LATER: [im.save(GAME / f"{who}{part}.png") for part, im in {"_place": back, "": fig, **{"_" + k: v for k, v in extra.items()}}.items()]
        one = back.convert("RGBA"); one.alpha_composite(fig); one.crop((20, 0, 340, 180)).convert("RGB").resize((1280, 720), 0).save((ROOT / "SPRITES-suggestions/chapter_2/introductions" if who in LATER else OUT) / f"{who}.png")


if __name__ == "__main__": main()
