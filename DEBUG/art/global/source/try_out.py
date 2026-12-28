"""Look at frames while drawing: py try_out.py name,name scale per_row [move[:frame,frame] ...]"""
import sys, os
from concurrent.futures import ProcessPoolExecutor
from outfits import *
from PIL import Image

def draw(job):
    """One move of one runner: every frame wanted, by number."""
    name, move, only = job; r = ROSTER[name]; poses, fps, loop, groups = moves(r["style"])[move]; dolls = [Doll(p, r["size"]) for p in poses]; loose = {n: c.run(dolls, fps, groups) for n, c in r["cloth"].items()}
    return [(move, i, frame(r, b, {n: g[i] for n, g in loose.items()})) for i, b in enumerate(dolls) if not only or i in only]

def workers(): return max(2, min(8, (os.cpu_count() or 4) - 2))

if __name__ == "__main__":
    names, k, per = sys.argv[1].split(","), int(sys.argv[2]), int(sys.argv[3]); want = []
    for a in sys.argv[4:] or list(moves(ROSTER[names[0]]["style"])): m, _, f = a.partition(":"); want.append((m, [int(x) for x in f.split(",")] if f else None))
    jobs = [(n, *w) for n in names for w in want]
    with ProcessPoolExecutor(workers()) as pool: got = list(pool.map(draw, jobs))
    cw, ch, x0, y0 = W, 96, 0, 7; strips = [sum((g for j, g in zip(jobs, got) if j[0] == n), []) for n in names]; rows = [s[i:i + per] for s in strips for i in range(0, len(s), per)]; o = Image.new("RGBA", (per * cw, len(rows) * ch), (58, 62, 88, 255))
    for y, row in enumerate(rows):
        for x, (_, _, im) in enumerate(row): o.alpha_composite(im.crop((x0, y0, x0 + cw, y0 + ch)), (x * cw, y * ch))
    look = __import__("pathlib").Path(__file__).resolve().parents[3] / "artifacts/story/sculpt/look.png"; look.parent.mkdir(parents=True, exist_ok=True)
    o.resize((o.width * k, o.height * k), 0).save(look); print(o.width * k, o.height * k)
