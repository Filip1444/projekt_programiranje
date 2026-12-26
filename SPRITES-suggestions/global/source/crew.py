"""Print the crew: py crew.py [name ...]. Writes SPRITES-suggestions/global/bigart/crew/."""
import importlib, sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
from PIL import Image

NAMES = ("vesper", "tether", "hush", "cinder", "parity", "switch", "dispatch"); OUT = Path(__file__).resolve().parents[1] / "bigart" / "crew"; SCALE = 6

def make(name):
    from sculpt import big, floor
    S, back = importlib.import_module("crew_" + name).scene(); im = S.render(); OUT.mkdir(parents=True, exist_ok=True); big(floor(im, S.ground, back), SCALE).save(OUT / f"{name}.png"); return name, im, S.ground

def main():
    from sculpt import big, floor
    names = sys.argv[1:] or NAMES
    with ProcessPoolExecutor(3) as pool: done = {n: (im, g) for n, im, g in pool.map(make, names)}
    if len(done) < len(NAMES): return
    boxes = {n: done[n][0].getbbox() for n in NAMES}; top = max(done[n][1] - boxes[n][1] for n in NAMES) + 10
    for rows, file in (((("vesper", "tether", "hush", "cinder"), ("parity", "switch", "dispatch")), "everyone.png"),):
        parts = []
        for row in rows:
            gap = 10; w = sum(boxes[n][2] - boxes[n][0] for n in row) + gap * (len(row) + 1); sheet = Image.new("RGBA", (w, top + 24)); x = gap
            for n in row: im, g = done[n]; a, b, c, d = boxes[n]; sheet.alpha_composite(im.crop((a, 0, c, min(g + 4, im.height))), (x, top - g)) if top >= g else sheet.alpha_composite(im.crop((a, g - top, c, min(g + 4, im.height))), (x, 0)); x += c - a + gap
            parts.append((sheet, top))
        wide = max(p.width for p, _ in parts); out = Image.new("RGB", (wide, sum(p.height for p, _ in parts))); y = 0
        for p, g in parts: full = Image.new("RGBA", (wide, p.height)); full.alpha_composite(p, ((wide - p.width) // 2, 0)); out.paste(floor(full, g, "565a6b"), (0, y)); y += p.height
        big(out, 4).save(OUT / file)

if __name__ == "__main__": main()
