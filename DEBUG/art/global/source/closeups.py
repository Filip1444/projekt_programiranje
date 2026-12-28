"""Head and shoulders of everyone, taken from the approved sculptures (crew_*.py).

The same figure stands up straight in front of a closer camera, and the mood is in how it
holds itself. moods.py puts these in the sheets for the speaking icons.
"""
import importlib, math
import numpy as np
from PIL import Image
import busts, contacts, sculpt
from forge import rgb
from sculpt import Body, Scene, V, ball

SIZE = 48
# How close the camera is, and where in the picture the middle of the head sits.
SHOT = {"vesper": (1.42, 27, 20), "tether": (1.42, 25, 20), "hush": (1.30, 27, 20), "cinder": (1.38, 26, 20), "parity": (1.36, 26, 20), "switch": (.96, 23, 30), "dispatch": (1.36, 26, 20)}
LINE = {"vesper": ("a4fbff", "2fe0f0"), "tether": ("fff3b8", "ffc23c"), "hush": ("ffffff", "d6ccff"), "cinder": ("ffffff", "fff3d0"), "parity": ("ffb43a", "e07a12"), "switch": ("ffffff", "fff6d0")}
# yaw, pitch and roll of the head, and how far the whole figure moves right and up.
POSE = {"calm": ((0, 0, 0, 0, 0), (0, 0, 0, 0, 0), (0, 1, 0, 0, -.7), (0, 1, 0, 0, -.7)),
        "angry": ((4, 10, 0, 1.4, -.7), (4, 11, 0, 2.1, -.7), (4, 10, 0, 1.4, -.7), (4, 9, 0, .7, -.7)),
        "sad": ((4, 17, 4, 0, -2.1), (4, 17, 4, 0, -2.1), (4, 18, 4, 0, -2.8), (4, 18, 4, 0, -2.8)),
        "surprised": ((-6, -13, -4, -1.4, .7), (-6, -14, -4, -1.4, 1.4), (-6, -14, -4, -1.4, 1.4), (-6, -13, -4, -1.4, .7)),
        "panicked": ((-18, -4, -7, -1.4, .7), (12, 4, 6, .7, 0), (-14, 0, -5, -1.4, 0), (16, -3, 7, 1.4, .7))}


def figure(who, mood, k):
    """The sculpture in this mood, and where its broken line runs."""
    zoom, px, py = SHOT[who]; yaw, pitch, roll, dx, dy = POSE[mood][k]; m = importlib.import_module("crew_" + who); lines = []; made = []

    def stand(calm, scale, shoulder):
        y, p, r, x, u = (0,) * 5 if calm else (yaw, pitch, roll, dx, dy); drop = 0 if calm else {"sad": -3, "surprised": 2, "angry": 1}.get(mood, 0)
        return Body((x, 75 + u, 0), (40, 0, 0), (36, 2 + p * .22, 0), (43 + y, 3 + p, r), (-22 + x, 66 + u, 14), ((19 if who == "switch" else 22) + x, 68 + u, 17), (-8, 13, 5), (14, 13, 0), elbow_r=(-1, .1, -.5), elbow_l=(1, .1, -.45), lift_r=(0, drop, 0), lift_l=(0, drop, 0), scale=scale, shoulder=shoulder)

    class Shot(Scene):
        def __init__(s, *_): super().__init__(SIZE, SIZE, px, py + 60); s.zoom = zoom; s.quick = True; made.append(s)
        def seen(s, P):
            q = s.screen(P.reshape(-1, 3)) / sculpt.SS; return q[:, 0].max() > -5 and q[:, 0].min() < SIZE + 5 and q[:, 1].max() > -5 and q[:, 1].min() < SIZE + 5
        def add(s, surf, m, u=(0, 1), v=(0, 1), off=0, **k):
            U, W = np.meshgrid(np.linspace(*u, 9), np.linspace(*v, 9), indexing="ij")
            if not s.seen(surf.fn(U, W)): s.part += 1; return None
            k["step"] = k.get("step", .34) / zoom ** .5; return super().add(surf, m, u, v, off, **k)
        def plate(s, fr, poly, m, *a, **k): return super().plate(fr, poly, m, *a, **k) if s.seen(np.array([fr.o])) else None
        def flame(s, o, d, length, width, seed=0, *a, **q): super().flame(o, d, length, width, seed + k * 7, *a, **q)
        def pixels(s, *a): pass

    def body(*a, scale=1., shoulder=12.6, **_): h = stand(True, scale, shoulder).head.o; made[0].eye = (h[0], h[1]); b = stand(False, scale, shoulder); made.append(b); return b
    def mark(c, p, q, w=.8, gap=(.40, .62)): lines.append((np.array(c), p, q, gap)); return lambda g: np.zeros(g.P.shape[:2], bool)
    def ribbon(path, *a):  # What hangs in the wind keeps moving.
        if isinstance(path, list) and len(path) > 4: path = [np.asarray(p, float) + V(0, math.sin(2 * math.pi * (k / 4 - i * .2)) * min(i, 3) * .8, 0) for i, p in enumerate(path)]
        return sculpt.ribbon(path, *a)
    old = {n: getattr(m, n) for n in ("Body", "Scene", "mark", "ribbon") if hasattr(m, n)}
    for n, f in (("Body", body), ("Scene", Shot), ("mark", mark), ("ribbon", ribbon)): setattr(m, n, f)
    if who == "parity": old["RING"], m.RING = m.RING, 19
    try: S, _ = m.scene()
    finally:
        for n, f in old.items(): setattr(m, n, f)
    S.after = []; return S, made[1], lines


def stroke(im, p, q, colour):
    """Two pixels wide, square, like all their light."""
    (x0, y0), (x1, y1) = p, q; n = max(1, int(round(abs(y1 - y0))))
    for i in range(n + 1):
        x, y = int(round(x0 + (x1 - x0) * i / n)), int(round(y0 + (y1 - y0) * i / n))
        for t in (0, 1):
            if 0 <= x + t < SIZE and 0 <= y < SIZE: im.putpixel((x + t, y), rgb(colour) + (255,))


def broken_line(im, S, b, lines, who, mood, k, glow):
    """Across the middle of the visor, leaning with the head. In the lantern it lies along the flame."""
    c, p, q, gap = lines[-1]; H = b.head
    if who != "switch":
        tall = 2.9 if who == "cinder" else 5.4; c = H.o + H.f * V(4.4, 9, 9) + H.u * (.9 if who == "cinder" else -.8); up = H.u[:2] * tall + np.array((tall * .42, 0)); p, q = up, -up
    at = lambda t: tuple(S.screen(c + V(p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t, 8)) [:2] / sculpt.SS - .5)
    ends = {"sad": ((.12, gap[0] - .06), (gap[1] + .16, .92)), "surprised": ((-.05, gap[0]), (gap[1], 1.05))}.get(mood, ((0, gap[0]), (gap[1], 1)))
    for n, (a, z) in enumerate(ends):
        if mood == "panicked" and k == (1, 3)[n]: continue
        stroke(im, at(a), at(z), (LINE[who] if mood == "calm" else glow[mood])[n])


def records(im, S, mood, k, glow):
    """Dispatch reads out records. One row is always blank, and it moves: somebody is missing."""
    rows, cols = np.nonzero(S.M == sculpt.NAMES["glassD"])
    if not len(rows): return
    top = rows.min() + 4
    for row in range(5):
        y = top + row * 3; r = np.sort(cols[rows == y]); n = (row + k) % 4
        if len(r) < 6: continue
        r = r[2:-1]; share = (.95, .6, 0, .8)[n]; a, tone = 0, ("c8fbff", "72effe")[n % 2]
        if mood == "sad" and row not in (1, 3): continue
        if mood == "sad": share = .35
        if mood == "surprised": share = 1.
        if mood == "panicked" and (row + k) % 2: a, share = .4, .6
        if mood != "calm": tone = glow[mood][row % 2]
        for x in r[int(len(r) * a):int(len(r) * share)]: im.putpixel((int(x), int(y)), rgb(tone) + (255,))
        if not share: im.putpixel((int(r[0]), int(y)), rgb("1d5568") + (255,))


def dispatch_wall(k):
    """A wall of archive drawers, a few of them lit."""
    import random
    w = busts.Wall("071421"); rng = random.Random(7)
    for y in range(2, SIZE, 7):
        for x in range(1, SIZE, 9): lit = rng.random(); w.rect(x, y, 7, 5, "0d2a3c" if lit < .6 else ("14506a" if lit < .9 else "2aa6bd")); w.rect(x + 2, y + 2, 3, 1, "071421")
    return w.im


def switch_wall(k):
    """Blackout. Somebody left a few lights on for them."""
    w = busts.Wall("0a0a1e")
    for x, y, wide in ((0, 12, 13), (13, 20, 11), (24, 16, 10), (34, 24, 14)):
        w.rect(x, y, wide, 40, "14122e"); w.rect(x, y, wide, 1, "2c2450")
        for j in range(y + 3, 48, 6):
            for i in range(x + 2, x + wide - 2, 4): w.rect(i, j, 2, 3, "f2a02e" if (i, j) in ((2, 21), (2, 33), (40, 33)) and (i, k) != (40, 2) else "201a42")
    return w.im


def bust(who, mood, k, glow):
    """The wall, and whoever stands before it on a clear picture of their own."""
    S, b, lines = figure(who, mood, k); im = S.render()
    if who == "hush": busts.hush_loose(im, k)
    if who == "dispatch": records(im, S, mood, k, glow)
    else: broken_line(im, S, b, lines, who, mood, k, glow)
    wall = {"dispatch": dispatch_wall, "switch": switch_wall}.get(who) or getattr(busts, who + "_wall"); return wall(k), im


if __name__ == "__main__":
    import sys, time
    from concurrent.futures import ProcessPoolExecutor
    from moods import GLOW, MOODS, portrait
    names = sys.argv[1].split(","); t = time.time(); jobs = [(n, m, k) for n in names for m, k in (("calm", 0), ("angry", 0), ("sad", 0), ("surprised", 0), ("panicked", 0), ("panicked", 1))]
    with ProcessPoolExecutor(7) as pool: got = list(pool.map(portrait, *zip(*jobs)))
    o = Image.new("RGB", (6 * 50 * 5, len(names) * 50 * 5))
    for i, im in enumerate(got): o.paste(im.convert("RGB").resize((240, 240), 0), (i % 6 * 250, i // 6 * 250))
    look = __import__("pathlib").Path(__file__).resolve().parents[3] / "artifacts/story/sculpt/look.png"; look.parent.mkdir(parents=True, exist_ok=True)
    o.save(look); print(round(time.time() - t, 1), "s")
