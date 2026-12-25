"""Rebuild every runner: py SPRITES-suggestions/source/build.py  (needs Pillow and numpy)

Writes <runner>/standing.png, sheet.png, moves.gif, plus animations.json,
lineup.png and running.gif for the whole roster. Each sheet is also copied
into the game, which draws these runners in story mode.
"""
import json
import numpy as np
from multiprocessing import Pool
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
from forge import W, H, OX, OY
from rig import moves
from runners import ROSTER

OUT = Path(__file__).resolve().parents[1]
GAME = OUT.parent / "rooftop-pursuit/assets/characters/runners"
FONT = OUT.parent / "rooftop-pursuit/assets/vendor/rajdhani/Rajdhani-Bold.ttf"
NIGHT, NIGHT2, LINE = (17, 20, 42, 255), (22, 26, 52, 255), (62, 244, 242, 255)
FEET = OY + 71


def draw(name):
    r = ROSTER[name]; still = r["draw"]({}); clips = {}
    for action, (poses, fps, loop) in moves(r["style"]).items():
        clips[action] = [r["draw"](p) for p in poses]
        for i, f in enumerate(clips[action]):
            b = f.getbbox()
            if b[0] == 0 or b[1] == 0 or b[2] == W or b[3] == H: raise ValueError(f"{name} {action} {i} touches its cell edge: {b}")
    return name, still, clips


def rim(sheet, colour):
    """A thin light edge the game draws behind a dark runner. Loose specks get none."""
    solid = np.array(sheet)[..., 3] > 0; pad = np.pad(solid, 1).astype(int)
    crowd = sum(np.roll(pad, (y, x), (0, 1)) for y in (-1, 0, 1) for x in (-1, 0, 1))
    body = pad.astype(bool) & (crowd >= 6)
    edge = (body | np.roll(body, 1, 0) | np.roll(body, -1, 0) | np.roll(body, 1, 1) | np.roll(body, -1, 1))[1:-1, 1:-1] & ~solid
    out = np.zeros((*edge.shape, 4), np.uint8); out[edge] = colour; return Image.fromarray(out)


def tile(frame, label, font, scale=2, back=NIGHT):
    im = Image.new("RGBA", (W, H), back); d = ImageDraw.Draw(im); d.line((0, FEET, W, FEET), fill=(40, 110, 130, 255))
    im.alpha_composite(frame); im = im.resize((W * scale, H * scale), Image.NEAREST)
    ImageDraw.Draw(im).text((8, 4), label.replace("_", " ").upper(), font=font, fill=(200, 212, 240, 255)); return im


def gif(frames, path, ms):
    base = Image.new("RGB", (frames[0].width, frames[0].height * len(frames)))
    for i, f in enumerate(frames): base.paste(f.convert("RGB"), (0, i * f.height))
    pal = base.quantize(255, dither=Image.Dither.NONE)
    small = [f.convert("RGB").quantize(palette=pal, dither=Image.Dither.NONE) for f in frames]
    small[0].save(path, save_all=True, append_images=small[1:], duration=ms, loop=0, optimize=False)


def export(job):
    name, still, clips = job; folder = OUT / name; folder.mkdir(exist_ok=True)
    still.crop((OX, OY, OX + 64, OY + 72)).save(folder / "standing.png")
    sheet = Image.new("RGBA", (W * max(map(len, clips.values())), H * len(clips)))
    for row, frames in enumerate(clips.values()):
        for i, f in enumerate(frames): sheet.alpha_composite(f, (i * W, row * H))
    sheet.save(folder / "sheet.png")
    sheet.save(GAME / f"{name}.png")
    if name == "hush": rim(sheet, (190, 160, 255, 255)).save(GAME / "hush_rim.png")
    timing = moves(ROSTER[name]["style"]); font = ImageFont.truetype(str(FONT), 18); shown = []
    for t in range(48):  # 24 fps for two seconds; one-shot moves pause, then repeat.
        board = Image.new("RGBA", (W * 2 * 4, H * 2 * 4), NIGHT)
        for i, (action, frames) in enumerate(clips.items()):
            _, fps, loop = timing[action]; k = int(t / 24 * fps)
            k = k % len(frames) if loop else min(int((t % 24) / 24 * fps), len(frames) - 1)
            board.paste(tile(frames[k], action, font, back=(NIGHT, NIGHT2)[(i + i // 4) % 2]), (i % 4 * W * 2, i // 4 * H * 2))
        shown.append(board)
    gif(shown, folder / "moves.gif", 42)


def main():
    with Pool(5) as pool:
        jobs = pool.map(draw, ROSTER); pool.map(export, jobs)
    first = moves(next(iter(ROSTER.values()))["style"])
    json.dump({"cell": [W, H], "feet": [57, FEET], "standing_height": 67, "facing": "right", "runners": list(ROSTER),
               "actions": {a: dict(row=i, frames=len(p), fps=fps, loop=loop) for i, (a, (p, fps, loop)) in enumerate(first.items())}},
              open(OUT / "animations.json", "w", newline="\n"), indent=2)
    big, small = ImageFont.truetype(str(FONT), 40), ImageFont.truetype(str(FONT), 20); cw = 378
    line = Image.new("RGBA", (cw * len(jobs), 640), NIGHT); d = ImageDraw.Draw(line)
    for i, (name, still, _) in enumerate(jobs):
        x = i * cw; r = ROSTER[name]
        if i % 2: d.rectangle((x, 0, x + cw - 1, 640), fill=NIGHT2)
        line.alpha_composite(still.crop((OX + 4, OY, OX + 58, OY + 72)).resize((cw, 504), Image.NEAREST), (x, 26))
        d.line((x, 523, x + cw, 523), fill=LINE, width=2)
        d.text((x + cw // 2, 574), name.upper(), font=big, fill=(244, 247, 255), anchor="mm")
        d.text((x + cw // 2, 608), r["role"], font=small, fill="#" + r["accent"], anchor="mm")
    line.save(OUT / "lineup.png")
    runs = []
    for k in range(8):
        board = Image.new("RGBA", (W * 3 * len(jobs), H * 3), NIGHT)
        for i, (name, _, clips) in enumerate(jobs): board.paste(tile(clips["run"][k], name, small, 3, (NIGHT, NIGHT2)[i % 2]), (i * W * 3, 0))
        runs.append(board)
    gif(runs, OUT / "running.gif", 60)


if __name__ == "__main__":
    main()
