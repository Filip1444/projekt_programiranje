"""Rebuild the crew: py DEBUG/art/global/source/build.py [name ...]  (needs numpy, scipy, numba and Pillow)
"overview" in place of names only redoes lineup.png, running.gif and animations.json from the sheets.
"crew" stands for the five who built the Span with Tether (workers.py), "runners" for the others.
move=<name>[,<name>] draws only those moves and leaves every other row of the sheets as it is, bit for bit.

Writes <name>/standing.png, sheet.png, moves.gif, plus animations.json, lineup.png and running.gif
for everyone. Each sheet is also copied into the game. The figures are in outfits.py, how they move in doll.py.
"""
import io, json, os, sys, time
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from doll import W, H, FEET, HANDS, SEAT, Doll, frame, moves
from outfits import ROSTER as RUNNERS
from workers import CREW

ROSTER = {**RUNNERS, **CREW}

OUT = Path(__file__).resolve().parents[1]
GAME = OUT.parents[2] / "NECESSARY/global/assets/characters/runners"
CREW_GAME = GAME.with_name("crew")
FONT = OUT.parents[2] / "NECESSARY/global/assets/vendor/rajdhani/Rajdhani-Bold.ttf"
NIGHT, NIGHT2, LINE = (30, 34, 62, 255), (36, 41, 72, 255), (62, 244, 242, 255)


def put(path, data):
    """Swap the file in whole. A viewer may hold the old one for a moment, so try again."""
    new = path.with_name(path.name + ".new"); new.write_bytes(data)
    for left in range(40, -1, -1):
        try: os.replace(new, path); return
        except OSError:
            if not left: raise
            time.sleep(.25)


def png(image, path): b = io.BytesIO(); image.save(b, "PNG"); put(path, b.getvalue())


def draw(job):
    """Every frame of one move."""
    name, move = job; r = ROSTER[name]; poses, fps, _, groups = moves(r["style"])[move]
    dolls = [Doll(p, r["size"]) for p in poses]; loose = {n: c.run(dolls, fps, groups) for n, c in r["cloth"].items()}; out = []
    for i, b in enumerate(dolls):
        im = frame(r, b, {n: g[i] for n, g in loose.items()}); x0, y0, x1, y1 = im.getbbox()
        if x0 == 0 or y0 == 0 or x1 == W or y1 == H: print(f"{name} {move} {i} touches its cell edge: {(x0, y0, x1, y1)}")
        out.append(im)
    return out


def rim(sheet, colour):
    """A thin light edge the game draws behind a dark runner. Loose specks get none."""
    solid = np.array(sheet)[..., 3] > 0; pad = np.pad(solid, 1).astype(int)
    crowd = sum(np.roll(pad, (y, x), (0, 1)) for y in (-1, 0, 1) for x in (-1, 0, 1))
    body = pad.astype(bool) & (crowd >= 6)
    edge = (body | np.roll(body, 1, 0) | np.roll(body, -1, 0) | np.roll(body, 1, 1) | np.roll(body, -1, 1))[1:-1, 1:-1] & ~solid
    out = np.zeros((*edge.shape, 4), np.uint8); out[edge] = colour; return Image.fromarray(out)


def tile(image, label, font, scale=2, back=NIGHT):
    im = Image.new("RGBA", (W, H), back); ImageDraw.Draw(im).line((0, FEET[1], W, FEET[1]), fill=(40, 110, 130, 255))
    im.alpha_composite(image); im = im.resize((W * scale, H * scale), Image.NEAREST)
    ImageDraw.Draw(im).text((8, 4), label.replace("_", " ").upper(), font=font, fill=(200, 212, 240, 255)); return im


def gif(frames, path, ms):
    base = Image.new("RGB", (frames[0].width, frames[0].height * len(frames)))
    for i, f in enumerate(frames): base.paste(f.convert("RGB"), (0, i * f.height))
    pal = base.quantize(255, dither=Image.Dither.NONE)
    small = [f.convert("RGB").quantize(palette=pal, dither=Image.Dither.NONE) for f in frames]
    b = io.BytesIO(); small[0].save(b, "GIF", save_all=True, append_images=small[1:], duration=ms, loop=0, optimize=False); put(path, b.getvalue())


def export(job):
    name, clips = job; folder = OUT / "crew" / name if name in CREW else OUT / name; folder.mkdir(parents=True, exist_ok=True); game = CREW_GAME if name in CREW else GAME; game.mkdir(exist_ok=True)
    timing = moves(ROSTER[name]["style"])
    if len(clips) < len(timing):  # The other rows, as they are.
        old = Image.open(game / f"{name}.png").convert("RGBA"); clips = {m: clips.get(m) or [old.crop((i * W, row * H, i * W + W, row * H + H)) for i in range(len(v[0]))] for row, (m, v) in enumerate(timing.items())}
    png(clips["idle"][0].crop((FEET[0] - 36, 0, FEET[0] + 36, FEET[1] + 2)), folder / "standing.png")
    sheet = Image.new("RGBA", (W * max(map(len, clips.values())), H * len(clips)))
    for row, frames in enumerate(clips.values()):
        for i, f in enumerate(frames): sheet.alpha_composite(f, (i * W, row * H))
    png(sheet, folder / "sheet.png"); png(sheet, game / f"{name}.png")
    if name == "hush": png(rim(sheet, (190, 160, 255, 255)), GAME / "hush_rim.png")
    font = ImageFont.truetype(str(FONT), 18); shown = []
    for t in range(48):  # 24 fps for two seconds; one-shot moves pause, then repeat.
        board = Image.new("RGBA", (W * 2 * 6, H * 2 * 3), NIGHT)
        for i, (action, frames) in enumerate(clips.items()):
            _, fps, loop, _ = timing[action]; k = int(t / 24 * fps)
            k = k % len(frames) if loop else min(int((t % 24) / 24 * fps), len(frames) - 1)
            if action == "jump": k = (0, 2, 4)[min(t % 24 // 6, 2)] + t // 2 % 2
            board.paste(tile(frames[k], action, font, back=(NIGHT, NIGHT2)[(i + i // 6) % 2]), (i % 6 * W * 2, i // 6 * H * 2))
        shown.append(board)
    gif(shown, folder / "moves.gif", 42)


def overview():
    """Everybody together, taken from the finished sheets."""
    first = moves(ROSTER["vesper"]["style"]); names = list(RUNNERS); sheets = {n: Image.open(OUT / n / "sheet.png").convert("RGBA") for n in names}
    cell = lambda n, m, i: sheets[n].crop((i * W, list(first).index(m) * H, (i + 1) * W, (list(first).index(m) + 1) * H))
    put(OUT / "animations.json", (json.dumps({"cell": [W, H], "feet": list(FEET), "standing_height": 67, "seat": SEAT, "swing_hands": [list(h) for h in HANDS], "facing": "right", "runners": names,
        "actions": {a: dict(row=i, frames=len(v[0]), fps=v[1], loop=v[2]) for i, (a, v) in enumerate(first.items())}}, indent=2) + "\n").encode())
    big, small = ImageFont.truetype(str(FONT), 40), ImageFont.truetype(str(FONT), 20); cw = 72 * 5; line = Image.new("RGBA", (cw * len(names), 640), NIGHT); d = ImageDraw.Draw(line)
    for i, n in enumerate(names):
        x = i * cw; r = ROSTER[n]
        if i % 2: d.rectangle((x, 0, x + cw - 1, 640), fill=NIGHT2)
        line.alpha_composite(cell(n, "idle", 0).crop((FEET[0] - 36, 0, FEET[0] + 36, FEET[1] + 4)).resize((cw, (FEET[1] + 4) * 5), Image.NEAREST), (x, 20)); d.line((x, 20 + FEET[1] * 5, x + cw, 20 + FEET[1] * 5), fill=LINE, width=2)
        d.text((x + cw // 2, 566), n.upper(), font=big, fill=(244, 247, 255), anchor="mm"); d.text((x + cw // 2, 602), r["role"], font=small, fill="#" + r["accent"], anchor="mm")
    png(line, OUT / "lineup.png"); runs = []
    for k in range(len(first["run"][0])):
        board = Image.new("RGBA", (W * 3 * 4, H * 3 * 2), NIGHT)
        for i, n in enumerate(names): board.paste(tile(cell(n, "run", k), n, small, 3, (NIGHT, NIGHT2)[(i + i // 4) % 2]), (i % 4 * W * 3, i // 4 * H * 3))
        runs.append(board)
    gif(runs, OUT / "running.gif", 40)


def main():
    if sys.argv[1:] != ["overview"]:
        names = [n for a in sys.argv[1:] if "=" not in a for n in {"crew": CREW, "runners": RUNNERS}.get(a, [a])] or list(ROSTER); only = [m for a in sys.argv[1:] if a.startswith("move=") for m in a[5:].split(",")]; first = only or list(moves(ROSTER["vesper"]["style"])); jobs = [(n, m) for n in names for m in first]
        with ProcessPoolExecutor(max(2, min(5, (os.cpu_count() or 4) - 1))) as pool:
            flat = iter(list(pool.map(draw, jobs))); done = {n: {m: next(flat) for m in first} for n in names}; list(pool.map(export, done.items()))
        reach = [im.getbbox() for c in done.values() for v in c.values() for im in v]; print("furthest pixels:", min(b[0] for b in reach), min(b[1] for b in reach), max(b[2] for b in reach), max(b[3] for b in reach), "in", (W, H))
    overview()


if __name__ == "__main__": main()
