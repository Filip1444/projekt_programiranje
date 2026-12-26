"""Where the crew are introduced: one place each, seen from low down, behind the big pictures.

Every place is a handful of boxes and pillars in real perspective, looked at once per pixel and
printed in a few flat tones, so its pixels are as square as the figures' own.
Metres; x right, y up, z away from the viewer. The figure stands at z = STAND on y = 0.
"""
import math
import numpy as np

W, H = 360, 180  # 20 more on each side than the screen shows, so that it can drift.
F, EYE, STAND, GROUND = 190., .7, 2.2, 166
HORIZON = GROUND - F * EYE / STAND

rgb = lambda h: np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)
noise = lambda *k: np.modf(np.abs(np.sin(sum(np.floor(v) * c for v, c in zip(k, (127.1, 311.7, 74.7, 19.3))) + 1.3) * 43758.5453))[0]


class Hit:
    """What a material sees: the point, its place on the wall (u across, v up), which way the wall faces."""
    def __init__(s, P, n, u, v, z, prim): s.P, s.n, s.u, s.v, s.z, s.prim = P, n, u, v, z, prim


class Place:
    def __init__(s, cx, fog, far=60., near=4., steps=6, sun=(-1, 0, 0), lift=0, ambient=0.):
        """cx: the column everything runs away to. sun: walls facing this way are a tone lighter."""
        s.cx, s.fog, s.far, s.near, s.steps, s.sun, s.prims, s.lights, s.lines, s.lift, s.ambient = cx, rgb(fog), far, near, steps, np.array(sun, float), [], [], [], lift, ambient

    # --- Building ---
    def box(s, x0, x1, y0, y1, z0, z1, m): s.prims.append(("box", (min(x0, x1), max(x0, x1), min(y0, y1), max(y0, y1), min(z0, z1), max(z0, z1)), m))
    def pillar(s, x, z, r, y0, y1, m, top=None): s.prims.append(("pillar", (x, z, r, r if top is None else top, y0, y1), m))
    def light(s, p, reach, power, warm=None, tint=.0): s.lights.append((np.array(p, float), reach, power, None if warm is None else rgb(warm), tint))
    def line(s, p, q, colour, wide=1, fog=True, sag=0.): s.lines.append((np.array(p, float), np.array(q, float), colour, wide, fog, sag))
    def at(s, p):
        """Where a point lands in the picture."""
        k = F / max(p[2], .05); return s.cx + p[0] * k, HORIZON + s.lift - (p[1] - EYE) * k

    # --- Looking ---
    def _cast(s, O, D):
        n = len(D); best = np.full(n, 1e9); own = np.full(n, -1); face = np.zeros(n, int)
        with np.errstate(divide="ignore", invalid="ignore"):
            inv = 1 / np.where(np.abs(D) < 1e-9, 1e-9, D)
            for i, (kind, g, m) in enumerate(s.prims):
                if kind == "box":
                    a = (np.array(g[::2]) - O) * inv; b = (np.array(g[1::2]) - O) * inv; lo, hi = np.minimum(a, b), np.maximum(a, b); axis = lo.argmax(1); t0, t1 = lo.max(1), hi.min(1); ok = (t0 < t1) & (t0 > 1e-3) & (t0 < best)
                    best[ok] = t0[ok]; own[ok] = i; face[ok] = (axis * 2 + (D[np.arange(n), axis] < 0))[ok]  # Even: seen from the low side.
                else:
                    x, z, r, r1, y0, y1 = g; k = (r1 - r) / (y1 - y0); ox, oz = O[:, 0] - x, O[:, 2] - z; w = r + (O[:, 1] - y0) * k; dy = D[:, 1] * k
                    A = D[:, 0] ** 2 + D[:, 2] ** 2 - dy ** 2; B = ox * D[:, 0] + oz * D[:, 2] - w * dy; C = ox ** 2 + oz ** 2 - w ** 2; q = B * B - A * C; t = (-B - np.sqrt(np.maximum(q, 0))) / A; y = O[:, 1] + t * D[:, 1]; ok = (q > 0) & (t > 1e-3) & (t < best) & (y > y0) & (y < y1); best[ok] = t[ok]; own[ok] = i; face[ok] = 6
        return best, own, face

    def _paint(s, O, D, back):
        """Colours for a set of rays; `back` is what they see when they hit nothing."""
        t, own, face = s._cast(O, D); out = back.copy(); z = np.where(own >= 0, t, 1e9)
        for i in np.unique(own[own >= 0]):
            q = np.nonzero(own == i)[0]; kind, g, m = s.prims[i]; P = O[q] + D[q] * t[q, None]; f = face[q]; N = np.zeros((len(q), 3))
            if kind == "box":
                N[np.arange(len(q)), f // 2] = np.where(f % 2, 1, -1); u = np.where(f // 2 == 0, P[:, 2] - g[4], P[:, 0] - g[0]); v = np.where(f // 2 == 1, P[:, 2] - g[4], P[:, 1] - g[2])
            else: N[:, 0], N[:, 2] = (P[:, 0] - g[0]) / g[2], (P[:, 2] - g[1]) / g[2]; u = np.arctan2(N[:, 0], -N[:, 2]) * g[2]; v = P[:, 1] - g[4]
            m = m if isinstance(m, (list, tuple)) else [m]; ramp = np.array([rgb(c) for c in m[0].split()]); h = Hit(P, N, u, v, P[:, 2], i)
            tone = 1.5 + s.ambient + (N[:, 1] > .5) * 1. - (N[:, 1] < -.5) * 1. + np.round((N @ s.sun) * 2) / 2; col = np.zeros((len(q), 3)); lit = np.zeros(len(q), bool); warm = np.zeros((len(q), 3)); amount = np.zeros(len(q))
            for p, reach, power, w, tint in s.lights:
                L = p - P; d = np.linalg.norm(L, axis=1); a = np.clip(1 - d / reach, 0, 1) * np.clip((N * L).sum(1) / np.maximum(d, .01) * .7 + .45, 0, 1); a = np.floor(a * power * 2 + .3) / 2; tone += a
                if w is not None: k = np.clip(a * tint, 0, .75); warm += w * k[:, None]; amount += k
            for fn, what in m[1:]:
                on = fn(h)
                if isinstance(what, (int, float)): tone += what * on
                else: col[on] = rgb(what); lit |= on
            base = ramp[np.clip(np.floor(tone), 0, len(ramp) - 1).astype(int)]; base = base * (1 - np.clip(amount, 0, .8))[:, None] + warm * (np.clip(amount, 0, .8) / np.maximum(amount, 1e-6))[:, None]
            k = np.clip((h.z - s.near) / (s.far - s.near), 0, 1); k = np.floor(k * s.steps + .5) / s.steps; k = np.where(lit, k * .35, k * .92)[:, None]; base = np.where(lit[:, None], col, base); out[q] = base * (1 - k) + s.fog * k
        return out, z, own * 8 + face

    def render(s, sky, gloss=None, ripple=0.):
        """sky: the picture behind it all. gloss(P) says how strongly the ground mirrors."""
        X, Y = np.meshgrid(np.arange(W) + .5, np.arange(H) + .5); D = np.stack([(X - s.cx) / F, (HORIZON + s.lift - Y) / F, np.ones_like(X)], -1).reshape(-1, 3); O = np.tile(np.array([0, EYE, 0.]), (len(D), 1)); im, z, ids = s._paint(O, D, sky.reshape(-1, 3).astype(float))
        im, z, ids = im.reshape(H, W, 3), z.reshape(H, W), ids.reshape(H, W); s.depth = z
        up = np.roll(z, 1, 0) > z * 1.04 + .05; up[0] = False; near = (z < 1e8) & up; im[near] += (np.minimum(im[near] * 1.35 + 10, 255) - im[near]) * .8  # Upper edges catch the light.
        if gloss is not None:
            g = (D[:, 1] < 0) & (np.abs(O[:, 1] + D[:, 1] * z.reshape(-1)) < .02); q = np.nonzero(g)[0]; P = O[q] + D[q] * z.reshape(-1)[q, None]; R = D[q] * np.array([1, -1, 1]); R[:, 0] += ripple * (noise(P[:, 0] * 3, P[:, 2] * 7) - .5)
            yy = np.clip(np.round(2 * (HORIZON + s.lift) - Y.reshape(-1)[q]).astype(int), 0, H - 1); xx = X.reshape(-1)[q].astype(int); got, _, _ = s._paint(P + R * .001, R, sky[yy, xx].astype(float)); k = gloss(P)[:, None]; flat = im.reshape(-1, 3); flat[q] = flat[q] * (1 - k) + got * k; im = flat.reshape(H, W, 3)
        for p, q, colour, wide, fog, sag in s.lines: s._line(im, z, p, q, rgb(colour), wide, fog, sag)
        return np.clip(im, 0, 255)

    def _line(s, im, z, p, q, c, wide, fog, sag):
        a, b = s.at(p), s.at(q); n = int(max(abs(a[0] - b[0]), abs(a[1] - b[1]), 2) * 1.5) + 2; t = np.linspace(0, 1, min(n, 4000)); Z = 1 / ((1 - t) / p[2] + t / q[2]); w = (Z - p[2]) / (q[2] - p[2]) if abs(q[2] - p[2]) > 1e-6 else t; P = p + (q - p) * w[:, None]; P[:, 1] -= sag * 4 * w * (1 - w); k = F / P[:, 2]
        for x, y, d in zip(np.floor(s.cx + P[:, 0] * k).astype(int), np.floor(HORIZON + s.lift - (P[:, 1] - EYE) * k).astype(int), P[:, 2]):
            for e in range(wide):
                if 0 <= x + e < W and 0 <= y < H and z[y, x + e] > d - .05: h = np.clip((d - s.near) / (s.far - s.near), 0, 1) * fog; im[y, x + e] = c * (1 - h * .9) + s.fog * h * .9


# --- Flat things: skies, discs, glows, in hard steps. ------------------------------------
YY, XX = np.mgrid[0:H, 0:W].astype(float)

def bands(colours, edges, seed=0, rough=5.):
    """A sky in flat bands whose edges break up into short straight runs."""
    im = np.tile(rgb(colours[0]), (H, W, 1)); r = np.random.default_rng(seed)
    for c, y in zip(colours[1:], edges):
        cut = np.zeros(W); x = 0
        while x < W: n = int(r.integers(6, 38)); cut[x:x + n] = y + round(r.uniform(-rough, rough)); x += n
        im[YY > cut] = rgb(c)
    return im

def disc(im, x, y, r, colour, k=1., flat=1.): on = (XX + .5 - x) ** 2 + ((YY + .5 - y) / flat) ** 2 < r * r; im[on] += (rgb(colour) - im[on]) * k; return on
def poly(im, pts, colour, k=1.):
    on = np.zeros((H, W), bool); n = len(pts)
    for i in range(n):
        (x0, y0), (x1, y1) = pts[i], pts[(i + 1) % n]; c = (y0 > YY + .5) != (y1 > YY + .5)
        with np.errstate(divide="ignore", invalid="ignore"): on ^= c & (XX + .5 < (x1 - x0) * (YY + .5 - y0) / ((y1 - y0) or 1e-9) + x0)
    im[on] += (rgb(colour) - im[on]) * k; return on
def stars(im, n, seed, colour, below=90):
    r = np.random.default_rng(seed)
    for _ in range(n): x, y = int(r.integers(0, W)), int(r.integers(0, below)); im[y, x] += (rgb(colour) - im[y, x]) * r.choice([.35, .6, 1.])
def clouds(im, rows, seed):
    """Heavy round clouds: rows of (height, bump size, dark, mid, light)."""
    r = np.random.default_rng(seed)
    for y, size, dark, mid, light in rows:
        spots = [(x + r.uniform(-9, 9), y + r.uniform(-5, 5), size * r.uniform(.6, 1.25)) for x in range(-20, W + 20, int(size * .95))]
        for dx, dy, k, c in ((0, 0, 1., light), (1.5, 2.5, .96, mid), (3, 6.5, .92, dark)):
            for x, h, q in spots: disc(im, x + dx, h + dy, q * k, c, flat=.62)
            if c == dark: im[YY > y + size * .35] = rgb(dark)

def grid(g, w, h, gap=.12): return ((g.u % w) < w * gap) | ((g.v % h) < h * gap)


# --- Vesper: the roofs of the Lowline, the last of the sun. ---------------------------------
def vesper():
    r = np.random.default_rng(4); s = Place(206, "7a2f5a", far=58, near=6, sun=(-.6, 0, 0))
    sky = bands(["1c1238", "2a1546", "431b55", "671f5c", "93285a", "c23c4e", "e35f42", "f58a45"], [18, 36, 52, 66, 78, 88, 96], 2)
    for y, x0, x1, c in ((30, 30, 150, "3b1a52"), (33, 60, 128, "3b1a52"), (47, 210, 350, "5a2060"), (50, 240, 330, "5a2060"), (62, 8, 96, "8a2c62"), (71, 230, 352, "b13a58"), (73, 256, 330, "b13a58")): sky[y:y + 2, x0:x1] = rgb(c)
    disc(sky, 218, 82, 46, "ff9a4c", .28); on = disc(sky, 218, 82, 36, "ffb14e"); disc(sky, 216, 80, 32, "ffd070"); disc(sky, 214, 77, 24, "ffe9a4")
    for y, h in ((86, 1), (91, 2), (96, 2), (101, 3)): sky[y:y + h][on[y:y + h]] = rgb("e35f42")
    wall = "120a24 1e1034 2e1846 45225a 6b3066 b24c58"; pane = lambda k: [(lambda g: (np.abs(g.n[:, 1]) < .5) & ((g.u % 1.9) > .55) & ((g.u % 1.9) < 1.35) & ((g.v % 2.6) > .8) & ((g.v % 2.6) < 2.) & (g.v > 1) & (noise(g.u / 1.9, g.v / 2.6, g.prim * 3 + g.n[:, 2] * 7) < k), "ffbe5c"), (lambda g: (np.abs(g.n[:, 1]) < .5) & ((g.u % 1.9) > .55) & ((g.u % 1.9) < 1.35) & ((g.v % 2.6) > .8) & ((g.v % 2.6) < 2.) & (noise(g.u / 1.9, g.v / 2.6, g.prim * 3 + g.n[:, 2] * 7) >= k), -1), (lambda g: (np.abs(g.n[:, 1]) < .5) & ((g.v % 2.6) < .18), 1)]
    for z, count, low, high in ((52, 13, -2, 13), (38, 10, -3, 7.5), (26, 8, -4, 4.2), (17, 6, -5, 1.6)):
        for i in range(count):
            wide = z * 1.95 / count * r.uniform(.7, 1.15); x = (i + .5 - count / 2) * z * 1.95 / count + r.uniform(-1, 1); top = r.uniform(low, high)
            if abs(x / z * F + s.cx - 218) < 34 and z > 20: top = min(top, z * .055)
            s.box(x - wide / 2, x + wide / 2, -30, top, z, z + r.uniform(4, 8), [wall] + pane(.24 if z > 20 else .34)); s.box(x - wide / 2 - .2, x + wide / 2 + .2, top, top + .35, z - .2, z + 5, wall)
            what = r.integers(0, 4); a = x + r.uniform(-.25, .25) * wide
            if what == 0:  # A water tower on its legs
                for q in (-.8, .8): s.line((a + q, top, z + 1), (a + q * .8, top + 1.9, z + 1), "1a0e2c", 1)
                s.pillar(a, z + 1.4, 1.15, top + 1.7, top + 4., [wall, (lambda g: (g.v % .75) < .14, -1), (lambda g: (g.u % .5) < .1, -1)]); s.pillar(a, z + 1.4, 1.3, top + 4., top + 5.1, wall, top=.05)
            elif what == 1: s.line((a, top, z), (a, top + r.uniform(2.5, 5), z), "1a0e2c", 1); s.line((a - .9, top + 2.2, z), (a + .9, top + 2.2, z), "1a0e2c", 1); s.line((a - .6, top + 1.7, z), (a + .6, top + 1.7, z), "1a0e2c", 1)
            else: s.box(a - 1, a + .8, top, top + r.uniform(.9, 1.8), z + .5, z + 2.5, [wall, (lambda g: (g.v % .36) < .16, -1)])
    # Washing between two roofs, and the wall they jump from.
    s.box(1.5, 1.62, -8, 3.5, 13, 13.1, wall)
    for x0, x1, y, z in ((-9, 1.5, 3.4, 13), (1.5, 12, 3.1, 13.05)):
        s.line((x0, y, z), (x1, y - .3, z), "2a1440", 1, False, .5)
        for i in range(6):
            t = (i + .7) / 6.6; x = x0 + (x1 - x0) * t; h = y - .3 * t - 2 * t * (1 - t); s.box(x - .42, x + .42, h - r.uniform(.8, 1.3), h, z, z + .03, ["", "8a2440 b2304a d84a50", "3a2a6a 54409a 7a62c0", "a8603c d88a4c f2b468"][1 + i % 3])
    roof = "160c28 221236 34194a 4c255c 74366a a85068"; s.box(-9, 9, -.6, 0, .4, 4.3, [roof, (lambda g: (g.n[:, 1] > .5) & (((g.u % 1.3) < .05) | ((g.v % 1.1) < .05)), -1), (lambda g: (g.n[:, 1] > .5) & (noise(g.u * 5, g.v * 5) > .93), 1)])
    s.box(-9, 9, 0, .34, 4.0, 4.4, [roof, (lambda g: (np.abs(g.n[:, 1]) < .5) & (((g.v % .17) < .03) | (((g.u + .22 * np.floor(g.v / .17)) % .44) < .04)), -1)]); s.box(-9, 9, .34, .42, 3.92, 4.48, "2a163e 3e2050 5e2e62 9a4866 d8785e ffb070")
    s.box(-3.6, -2.7, 0, .75, 3.0, 3.8, [roof, (lambda g: (g.v % .15) < .06, -1)]); s.light((.6, 6, 40), 60, 1.2, "ff8a4a", .1); return s.render(sky)


# --- Tether: the Span nobody finished. -----------------------------------------------------
def tether():
    s = Place(214, "1a3f62", far=64, near=7, sun=(.8, 0, 0), ambient=-.7); r = np.random.default_rng(8)
    sky = bands(["050a1e", "081230", "0c1c44", "12305e", "1c4a78", "2c6a92"], [30, 56, 78, 94, 104], 5); stars(sky, 70, 3, "a8d0ff", 80)
    disc(sky, 214, 39, 32, "1c4a78", .4); disc(sky, 214, 39, 21, "cfe6ff"); disc(sky, 205, 45, 6.5, "a4c4ea"); disc(sky, 226, 34, 3.4, "a4c4ea"); disc(sky, 217, 52, 2.4, "a4c4ea"); disc(sky, 199, 33, 1.6, "a4c4ea")
    for y, c in ((112, "255a80"), (122, "1c4a70"), (134, "163a5c")):  # Fog over the drop
        x = -10
        while x < W: n = int(r.integers(24, 60)); disc(sky, x + n / 2, y + 8, n * .62, c, flat=.35); x += n
        sky[int(y + 12):] = rgb(c)
    steel = "0a1428 122440 1d3a5c 2f5a80 5488a8 9cc8d8"; rust = "2a1410 4a2414 7a3e18 b0641e e09a34 ffd06a"; hazard = [rust, (lambda g: ((g.u + g.v) % .5) < .25, "141824")]
    x0, x1 = -4.6, 4.6
    for i in range(16):  # Deck plates, the far ones still missing here and there.
        z = .5 + i * 2.6
        for k in range(4):
            if (i, k) in ((3, 2), (4, 3), (5, 1), (6, 2), (6, 3), (8, 0), (8, 2), (9, 1), (10, 3), (11, 2)): continue
            a = x0 + k * 2.3; s.box(a + .02, a + 2.28, -.12, 0, z + .03, z + 2.55, [steel, (lambda g: (g.n[:, 1] > .5) & (((g.u % .46) < .05) & ((g.v % .5) < .28)), 1), (lambda g: (g.n[:, 1] > .5) & ((g.u < .08) | (g.v < .10)), -1), (lambda g: (g.n[:, 1] > .5) & (noise(g.u * 2, g.v * 2, g.prim) > .9), -1)])
    for x in (x0, -.1, x1 - .3): s.box(x, x + .3, -.75, -.13, .4, 42, [steel, (lambda g: (g.v < .1) | (g.v > .5), 1)])
    for x in (x0 - .25, x1):
        s.box(x, x + .25, .62, .82, .4, 40, hazard)
        for i in range(16): s.box(x + .05, x + .2, 0, .62, 1.6 + i * 2.6, 1.8 + i * 2.6, steel)
    lattice = lambda g: (np.abs(((g.v + g.u) % 1.2) - .6) < .12) | (np.abs(((g.v - g.u) % 1.2) - .6) < .12)
    for i, z in enumerate((17, 32, 50)):  # The portals, and the cables that hold it all.
        top = (10.2, 11., 12.)[i]
        for x in (x0 - .9, x1 + .1): s.box(x, x + .8, -14, top, z, z + .9, [steel, (lattice, -1), (lambda g: (np.abs(g.n[:, 1]) < .5) & ((g.u < .12) | (g.u > .68)), 1)]); s.box(x - .15, x + .95, top, top + .3, z - .15, z + 1.05, rust)
        for y in (4.4, 9.2): s.box(x0 - .1, x1 + .1, y, y + .75, z + .1, z + .8, [steel, (lattice, -1), (lambda g: (g.v < .1) | (g.v > .64), 1)])
        if i < 2:
            for x in (x0 - .5, x1 + .5):
                for k in range(1, 5): s.line((x, top, z + .4), (x, .8, z + .4 + k * 2.9), "5f90b0", 1); s.line((x, top, z + .4), (x, .8, z + .4 - k * 3.1), "7fb0cc", 1)
        s.box(x0 - .55, x0 - .35, top + .3, top + .55, z, z + .2, [rust, (lambda g: g.v > -1, "ff5a3c")]); s.box(x1 + .4, x1 + .6, top + .3, top + .55, z, z + .2, [rust, (lambda g: g.v > -1, "ff5a3c")])
    # A crane left the way it was that day.
    c, z = -19., 38.; s.box(c, c + 1.2, -20, 15, z, z + 1.2, [steel, (lattice, -1)]); s.box(c - 6, c + 17, 15, 15.9, z, z + 1, [steel, (lattice, -1)]); s.box(c - 6, c - 3.6, 13.4, 15, z, z + 1, rust); s.line((c + .6, 19.5, z), (c + 16, 15.9, z), "5488a8"); s.line((c + .6, 19.5, z), (c - 5, 15.9, z), "5488a8"); s.box(c, c + 1.2, 15.9, 19.5, z, z + 1, [steel, (lattice, -1)]); s.line((c + 13, 15, z), (c + 13, 8.2, z), "9cc8d8"); s.box(c + 11.4, c + 14.6, 7.6, 8.1, z, z + 1, rust)
    for x, z in ((-3.6, 6.4), (3.4, 5.4)): s.pillar(x, z, .22, 0, .55, [rust, (lambda g: (g.v % .3) < .15, "f4e6c0")], top=.04);
    s.light((3.6, 3.2, 6.), 7, 2., "ffb44a", .16); s.light((0, 11, 15), 16, 1.6, "a8d0ff", .05); return s.render(sky)


# --- Hush: the hall where Signal Ward keeps everybody's likeness. ------------------------------
def hush():
    s = Place(212, "1a1440", far=34, near=3, sun=(0, 0, 0), ambient=-.5); sky = np.tile(rgb("0a0818"), (H, W, 1)); frame = "06060f 0c0c1e 151434 24204e 3c3474 685ca8"
    CW, CH = 1.25, 1.55
    def cell(g): return (g.u % CW) / CW - .5, (g.v % CH) / CH - .5, noise(g.u / CW, g.v / CH, g.n[:, 0] * 5 + 9)
    def inside(g): x, y, _ = cell(g); return (np.abs(x) < .42) & (np.abs(y) < .44) & (np.abs(g.n[:, 1]) < .5)
    def person(g): x, y, _ = cell(g); return inside(g) & ((((x / .17) ** 2 + ((y - .10) / .20) ** 2) < 1) | ((((x / .36) ** 2 + ((y + .46) / .30) ** 2) < 1)))
    off = lambda g: cell(g)[2] > .66; red = lambda g: (cell(g)[2] > .10) & (cell(g)[2] < .16)
    screens = [frame, (lambda g: inside(g) & ~off(g), "1e1a4c"), (lambda g: inside(g) & ~off(g) & (cell(g)[1] > .1) & ~person(g), "272260"), (lambda g: person(g) & ~off(g), "6258ac"), (lambda g: person(g) & ~off(g) & (cell(g)[0] > .04), "4a428c"), (lambda g: inside(g) & red(g), "2c1236"), (lambda g: person(g) & red(g), "8a2c50"), (lambda g: inside(g) & off(g), "05040c"), (lambda g: inside(g) & ~off(g) & (np.abs(cell(g)[1] - .28 + .8 * cell(g)[2]) < .022), "8c7cf0")]
    for side in (-1, 1):
        for i in range(9):  # The walls stand in steps, with a pier between every four portraits.
            z = 1.2 + i * 5.4; a = 4.6 * side; s.box(a, a + side * 1.5, .45, .45 + CH * 6, z, z + 5., screens); s.box(a - side * .3, a + side * 1.5, 0, 12, z + 5., z + 5.4, [frame, (lambda g: np.abs(g.u % 1.8 - .9) < .06, "3c3474"), (lambda g: (g.v % 1.2) < .08, -1)]); s.box(a - side * .12, a + side * 1.5, 0, .45, z, z + 5, [frame, (lambda g: (g.v > .3) & (g.v < .36), "6a5cd0")])
    s.box(-7, 7, -.2, 0, 0, 60, [frame, (lambda g: (g.n[:, 1] > .5) & ((((g.u) % 1.4) < .04) | ((g.v % 1.4) < .06)), -1), (lambda g: (g.n[:, 1] > .5) & (np.abs(np.abs(g.P[:, 0]) - 3.4) < .05), "3c3474")])
    for i in range(10): z = 3 + i * 3.4; s.box(-4.6, 4.6, 8.6, 9.0, z, z + .5, [frame, (lambda g: (g.n[:, 1] < -.5) & (np.abs(g.P[:, 0]) < 2.6), "8478d8")])
    s.box(-6, 6, 9.4, 9.8, 0, 60, frame)
    # At the far end sits the scanner, with nothing in it.
    z = 27.; s.box(-6, 6, 0, 12, z, z + 1, [frame, (lambda g: np.abs(np.hypot(g.P[:, 0], g.P[:, 1] - 4.6) - 3.5) < .42, "9c90ec"), (lambda g: np.abs(np.hypot(g.P[:, 0], g.P[:, 1] - 4.6) - 2.75) < .14, "4a3f9c"), (lambda g: np.hypot(g.P[:, 0], g.P[:, 1] - 4.6) < 2.6, "cfc8ff"), (lambda g: ((g.P[:, 0] / .85) ** 2 + ((g.P[:, 1] - 5.2) / 1.05) ** 2 < 1) | ((g.P[:, 0] / 1.7) ** 2 + ((g.P[:, 1] - 2.7) / 1.2) ** 2 < 1) & (np.hypot(g.P[:, 0], g.P[:, 1] - 4.6) < 2.6), "14103a"), (lambda g: (np.abs(g.P[:, 1] - 4.7) < .10) & (np.abs(g.P[:, 0]) < 3.2), "ff5a8c")])
    s.light((0, 4.6, 24), 18, 1.8, "8c80f0", .08); im = s.render(sky, lambda P: np.where(noise(P[:, 0] / 1.4, P[:, 2] / 1.4) > .5, .42, .34), .02)
    for x in (-1.9, 1.7):  # Two scan beams stand in the hall.
        a, b = s.at((x, 0, 14)), s.at((x, 9, 14)); q = int(a[0]); im[int(b[1]):int(a[1]), q - 1:q + 2] += (rgb("7a6cf0") - im[int(b[1]):int(a[1]), q - 1:q + 2]) * .3; im[max(0, int(b[1])):int(a[1]), q] = rgb("a89cff")
    return im


# --- Cinder: the furnace, awake. ------------------------------------------------------------
def fire(im, on, seed, base, tall):
    """Tongues in flat colours inside a mask, standing on the row `base`."""
    r = np.random.default_rng(seed); im[on] = rgb("8a1a10")
    for c, k in (("d23c14", 1.), ("ff7a1e", .74), ("ffb03a", .50), ("ffe48a", .27)):
        top = np.zeros(W); x = 0
        while x < W: n = int(r.integers(3, 8)); peak = tall * k * r.uniform(.55, 1.12); q = np.arange(n); top[x:x + n] = (peak * (1 - np.abs(q - n / 2) / (n * .75)))[:W - x]; x += n
        im[on & (YY > base - top[None, :])] = rgb(c)

def cinder():
    s = Place(222, "4a140e", far=34, near=3, sun=(0, 0, .5), ambient=-.9); r = np.random.default_rng(3); sky = np.tile(rgb("1a0a10"), (H, W, 1)); iron = "120a10 20121a 361c22 5a2a26 96442a e07a34"; brick = [iron, (lambda g: (np.abs(g.n[:, 1]) < .5) & (((g.v % .42) < .06) | (((g.u + .5 * np.floor(g.v / .42)) % 1.) < .07)), -1), (lambda g: noise(g.u + .5 * np.floor(g.v / .42), g.v / .42, g.prim) > .82, 1)]; Z = 13.; cy, R = 3.1, 2.9
    arch = lambda g: (np.abs(g.P[:, 0]) < R) & (g.P[:, 1] > .3) & ((g.P[:, 1] < cy) | (np.hypot(g.P[:, 0], g.P[:, 1] - cy) < R)); near = lambda g, a, b: (lambda d: (d > a) & (d < b) & (g.P[:, 1] > .3))(np.where(g.P[:, 1] < cy, np.abs(g.P[:, 0]), np.hypot(g.P[:, 0], g.P[:, 1] - cy)))
    s.box(-9, 9, 0, 13, Z, Z + 1, brick + [(lambda g: near(g, R, R + .75), 2), (lambda g: near(g, R, R + .75) & ((np.where(g.P[:, 1] < cy, g.P[:, 1] / .8, np.arctan2(g.P[:, 0], g.P[:, 1] - cy) * 4.2) % 1) < .14), -2), (lambda g: near(g, R + .75, R + .95), -1), (arch, "ff00ff")])
    for x in (-7.2, 5.6):  # Stacks up into the dark
        s.pillar(x + .8, Z - 1., .95, 0, 13, [iron, (lambda g: (g.v % 2.2) < .3, 1), (lambda g: (g.v % 2.2) < .08, -2)])
    for side in (-1, 1):
        for i in range(5):
            z = 2.4 + i * 2.5; a = 6. * side; s.box(a, a + side * .5, 0, 12, z, z + .55, [iron, (lambda g: (np.abs(g.u - .27) < .05) & ((g.v % .5) < .2), 1)]); s.box(a + side * .5, a + side * 1.2, 0, 12, z, z + 2.5, brick)
        s.pillar(side * 5.6, 4., .3, 0, 12, iron)
        for y in (3.3, 6.2): s.box(side * 5.3, side * 5.75, y, y + .4, 1, Z, [iron, (lambda g: (g.u % 1.7) < .25, 1)])
    for i in range(5): z = 1.5 + i * 2.6; s.box(-6.2, 6.2, 8.2, 8.7, z, z + .4, [iron, (lambda g: np.abs(((g.u + g.v) % .9) - .45) < .1, -1)])
    molten = lambda g: (g.n[:, 1] > .5) & (np.abs(g.P[:, 0] - 1.75 - .12 * np.floor(np.sin(g.P[:, 2] * 1.4) * 2)) < .42)
    s.box(-7, 7, -.3, 0, .3, Z, [iron, (lambda g: (g.n[:, 1] > .5) & ((((g.u + .7 * (np.floor(g.v / .9) % 2)) % 1.4) < .06) | ((g.v % .9) < .07)), -1), (lambda g: (g.n[:, 1] > .5) & (np.abs(g.P[:, 0] - 1.75) < .72), -1), (molten, "ff8a22"), (lambda g: molten(g) & (noise(g.P[:, 0] * 4, g.P[:, 2] * 1.6) > .52), "ffc850"), (lambda g: molten(g) & (noise(g.P[:, 0] * 5 + 9, g.P[:, 2] * 2.4) > .84), "a82a12")])
    # A ladle on chains, tipping what is left of the shift.
    s.pillar(4.05, 7.2, .72, 3.5, 4.7, [iron, (lambda g: (g.v > 1.) | (g.v < .14), 1), (lambda g: g.v > 1.12, "ffc850")], top=.92)
    for x in (3.3, 4.8): s.line((x, 4.6, 7.2), (4.05, 8.2, 7.2), "96442a", 1, False)
    for x, z, y in ((-3.2, 5, 4.4), (-1.6, 8.5, 5.2), (2.3, 10, 5.6)):
        s.line((x, 8.2, z), (x, y, z), "7a3626", 1, False); s.box(x - .16, x + .16, y - .34, y, z, z + .1, iron)
    s.light((.6, 3, Z - 1.5), 11.5, 3.4, "ff6a1e", .13); s.light((1.75, .4, 5), 4.5, 2., "ff8a2a", .14); im = s.render(sky)
    on = np.abs(im - rgb("ff00ff") * .9).sum(-1) < 90; on |= (im[..., 0] > 150) & (im[..., 1] < 25) & (im[..., 2] > 110); base = int(s.at((0, .3, Z))[1]); fire(im, on, 6, base, 74)
    for x in np.linspace(-2.6, 2.6, 7): c = int(s.at((x, 0, Z))[0]); im[:, c - 1:c + 1][on[:, c - 1:c + 1]] = rgb("2a0e10")
    for y in (cy - .2, cy + 1.3): c = int(s.at((0, y, Z))[1]); im[c:c + 2][on[c:c + 2]] = rgb("2a0e10")
    a, b = s.at((3.42, 4.62, 7.2)), s.at((3.42, 0, 7.2)); x = int(a[0]); im[int(a[1]):int(b[1]), x - 1:x + 2] = rgb("ff8a22"); im[int(a[1]):int(b[1]), x] = rgb("ffe48a"); im[int(b[1]) - 2:int(b[1]) + 1, x - 5:x + 6] = rgb("ffc850"); return im


# --- Dispatch: eleven floors down. ---------------------------------------------------------
def dispatch(cx=100, pages=46):
    s = Place(cx, "8fd8a8", far=40, near=5, steps=7, sun=(0, 0, 1), ambient=-.6); r = np.random.default_rng(6); sky = np.tile(rgb("d8ffe0"), (H, W, 1)); wood = "060d10 0b181a 122826 1d4038 34684e 6aa87a"
    CW, CH = .62, .46
    x = lambda g: (g.u % CW) / CW; y = lambda g: (g.v % CH) / CH; n = lambda g: noise(g.u / CW, g.v / CH, g.n[:, 0] * 3 + 5); side = lambda g: np.abs(g.n[:, 0]) > .5
    drawers = [wood, (lambda g: side(g) & ((x(g) < .07) | (y(g) < .1)), -1.5), (lambda g: side(g) & (y(g) > .84) & (x(g) > .07), 1), (lambda g: side(g) & (np.abs(x(g) - .53) < .22) & (np.abs(y(g) - .55) < .15), "9cc49a"), (lambda g: side(g) & (g.z < 4.3) & (np.abs(x(g) - .53) < .22) & (np.abs(y(g) - .55) < .15), "3d6a54"), (lambda g: side(g) & (g.z < 3.2) & (np.abs(x(g) - .53) < .22) & (np.abs(y(g) - .55) < .15), "1f3c34"), (lambda g: side(g) & (np.abs(x(g) - .53) < .15) & (np.abs(y(g) - .57) < .05), "23463a"), (lambda g: side(g) & (n(g) > .93) & (x(g) > .07) & (y(g) > .1), "030607"), (lambda g: side(g) & (n(g) < .05) & (g.z > 4.3) & (np.abs(x(g) - .53) < .22) & (np.abs(y(g) - .55) < .15), "ffb14e")]
    for q in (-1, 1):
        for i in range(12):
            z = .9 + i * 3.4; a = 2.1 * q; s.box(a, a + q * 1.4, .2, 11.5, z, z + 3.1, drawers); s.box(a - q * .16, a + q * 1.4, 0, 12, z + 3.1, z + 3.4, [wood, (lambda g: (g.v % 1.6) < .1, 1)]); s.box(a - q * .1, a + q * 1.4, 0, .2, z, z + 3.1, wood)
        for y0 in (3.9, 7.8): s.box(2.1 * q, 1.62 * q, y0, y0 + .08, .9, 40, [wood, (lambda g: (g.u % .8) < .1, 1)]); s.line((1.64 * q, y0 + .75, 1.), (1.64 * q, y0 + .75, 40), "34684e")
    s.box(-2.2, 2.2, -.2, 0, 0, 44, [wood, (lambda g: (g.n[:, 1] > .5) & (((g.u % .55) < .03) | ((g.v % 1.1) < .05)), -1), (lambda g: (g.n[:, 1] > .5) & (np.abs(g.P[:, 0]) < .75), 1)]); s.box(-3, 3, 11.6, 12, 0, 44, wood)
    for i in range(8):  # Green lamps, all the way down.
        z = 3.6 + i * 4.2; s.line((0, 11.6, z), (0, 5.3, z), "122826", 1, False); s.pillar(0, z, .62, 5., 5.34, ["0c3a24 14603a 24985a 4fd488 b8ffd0"], top=.12); s.box(-.4, .4, 4.93, 5., z - .3, z + .3, [wood, (lambda g: g.v > -9, "eafff0")]); s.light((0, 4.9, z), 5.5, 2., "9affb8", .07)
    for q, z, tilt in ((1, 5.2, .5), (-1, 11., .55)):  # Ladders on their rails
        for d in (0, .55): s.line((q * (2.05 - tilt), 0, z + d), (q * 2.02, 7.6, z + d), "6aa87a", 1, False)
        for k in range(1, 19): t = k / 19; s.line((q * (2.05 - tilt * (1 - t)), 7.6 * t, z), (q * (2.05 - tilt * (1 - t)), 7.6 * t, z + .55), "6aa87a", 1, False)
    im = s.render(sky, lambda P: np.where(np.abs(P[:, 0]) < .75, .26, .12), .03)
    for _ in range(pages):  # Pages nobody picked up
        z = r.uniform(2.6, 16); a, b = s.at((r.uniform(-1.9, 1.9), 0, z)); w = max(1, int(26 / z)); a, b = int(a), int(b); im[max(0, b):b + max(1, w // 4), max(0, a):a + w] = rgb(r.choice(["b8d8b4", "8fb894", "dcf4d4"])) * (1 - .02 * z)
    return im


# --- Parity: Skybridge, in the storm. ------------------------------------------------------
def parity():
    s = Place(222, "264a54", far=70, near=9, sun=(.7, 0, 0), ambient=-.5); sky = bands(["060c12", "0a161e", "10242e", "18363f", "244c55"], [22, 48, 74, 98], 9)
    clouds(sky, ((18, 26, "0c1a22", "142a34", "20424c"), (44, 20, "0e2029", "17323c", "29525b"), (68, 15, "122a33", "214851", "447a7e"), (86, 12, "1d454e", "2f636b", "64a09c")), 12)
    for a, b, c, k in ((58, 26, 6, .16), (330, 60, 12, .16), (296, -8, 22, .12)): poly(sky, [(a - 2, 112), (a + 2, 112), (b + c, -4), (b - c, -4)], "9adcd8", k)
    x, y = 318, 0; r = np.random.default_rng(15); bolt = []  # One bolt, in straight pieces.
    while y < 96: n = int(r.integers(4, 11)); q = x + int(r.integers(-9, 8)); bolt.append((x, y, q, y + n)); x, y = q, y + n
    for i, (a, b, c, d) in enumerate(bolt + [(bolt[4][0], bolt[4][1], bolt[4][0] + 15, bolt[4][1] + 13), (bolt[4][0] + 15, bolt[4][1] + 13, bolt[4][0] + 19, bolt[4][1] + 27)]):
        for t in np.linspace(0, 1, 24):
            u, v = int(a + (c - a) * t), int(b + (d - b) * t)
            if 0 <= v < H: sky[v, max(0, u - 2):u + 3] += (rgb("6ab8bc") - sky[v, max(0, u - 2):u + 3]) * .35; sky[v, u] = rgb("f4fffb")
    steel = "080f14 0e1c22 182e35 28484f 47777a 8ec4bc"; red = "ff4a6a"; x0 = 5.2
    for z, top in ((24, 13.4), (46, 17.)):  # The towers
        for q in (-1, 1):
            a = q * x0; s.box(a, a + q * 1.5, -16, top, z, z + 1.8, [steel, (lambda g: (g.v % 3.2) < .3, 1), (lambda g: (np.abs(g.u - .75) < .12), -1)]); s.box(a - q * .12, a + q * 1.62, top, top + .5, z - .1, z + 1.9, steel); s.box(a + q * .6, a + q * .9, top + .5, top + .9, z, z + .3, [steel, (lambda g: g.v > -1, red)])
            for k in range(1, 11): t = k / 11; h = top - (top - 1.4) * (1 - (1 - t) ** 2); s.line((a + q * .4, h, z - 2. * k), (a + q * .4, .9, z - 2. * k), "315a60", 1)
            path = [(a + q * .4, top - (top - 1.4) * (1 - (1 - t) ** 2), z - 22. * t) for t in np.linspace(0, 1, 16)]
            for p, w in zip(path, path[1:]): s.line(p, w, "8ec4bc", 1)
            path = [(a + q * .4, top - (top - 3) * (1 - (1 - t) ** 2), z + 1.8 + 20 * t) for t in np.linspace(0, 1, 10)]
            for p, w in zip(path, path[1:]): s.line(p, w, "47777a", 1)
        for y in ((8.4, 12.) if z < 30 else (9., 15.4)): s.box(-x0, x0, y, y + 1.3, z + .3, z + 1.5, [steel, (lambda g: np.abs(((g.u + g.v) % 2.6) - 1.3) < .22, -1), (lambda g: np.abs(((g.u - g.v) % 2.6) - 1.3) < .22, -1), (lambda g: (g.v < .16) | (g.v > 1.14), 1)])
    # The gate they were built to keep shut.
    s.box(-x0, x0, 5.2, 7.2, 23.4, 25, [steel, (lambda g: (np.abs(g.u % 1.3 - .65) < .2) & (np.abs(g.v - 1.) < .35), -2), (lambda g: ((g.v < .3) & (((g.u + g.v) % 1.) < .5)), "c8913a"), (lambda g: (np.hypot(g.P[:, 0], g.v - 1.) < .62), -2), (lambda g: (np.hypot(g.P[:, 0], g.v - 1.) < .34), red)])
    for i in range(9): x = -x0 + .7 + i * 1.12; s.box(x, x + .22, 3.4, 5.2, 24, 24.3, steel)
    s.box(-x0 - .4, x0 + .4, -.3, 0, .3, 60, [steel, (lambda g: (g.n[:, 1] > .5) & (((g.v % 1.6) < .07) | (np.abs(np.abs(g.P[:, 0]) - 1.7) < .03)), -1), (lambda g: (g.n[:, 1] > .5) & (np.abs(np.abs(g.P[:, 0]) - 3.9) < .07) & ((g.v % 1.6) > .5), "8a7a48")])
    for q in (-1, 1):
        s.box(q * x0, q * (x0 + .3), 0, .9, .3, 60, [steel, (lambda g: (g.v > .72), 1), (lambda g: (g.u % 1.6) < .12, -1), (lambda g: (np.abs(g.u % 3.2 - 1.6) < .14) & (np.abs(g.v - .5) < .08) & (g.z > 6), red)])
    s.light((0, 6., 21), 8, 2., red, .16); s.light((2, 12, 12), 22, 1.6, "a8e8dc", .05); return s.render(sky, lambda P: np.where(noise(P[:, 0] * 1.2, P[:, 2] * .8, 0 * P[:, 0]) > .42, .40, .16), .05)


# --- Switch: Blackout, and the lamps that still answer. ------------------------------------------
def switch(lit=6):
    """lit: how many of the six near lamps are on. They light from the far end of the street towards us."""
    s = Place(222, "0c0c26", far=44, near=5, sun=(0, 0, 0), ambient=-.5); r = np.random.default_rng(10); sky = bands(["04040e", "070718", "0b0b24", "121030", "1a1640"], [34, 60, 82, 98], 4); stars(sky, 90, 8, "c8c4ff", 86)
    wall = "05050f 0a0a1c 12122c 1c1a40 332c5e 5a4a86"; X = 5.6
    def house(k, seed):
        a = lambda g: (g.u % 1.5) / 1.5; b = lambda g: (g.v % 2.1) / 2.1; pane = lambda g: (np.abs(g.n[:, 1]) < .5) & (np.abs(a(g) - .5) < .26) & (np.abs(b(g) - .52) < .30) & (g.v > 2.2); n = lambda g: noise(g.u / 1.5, g.v / 2.1, g.prim * 2 + seed)
        return [wall, (lambda g: (np.abs(g.n[:, 1]) < .5) & (b(g) < .06), 1), (lambda g: pane(g), -1.5), (lambda g: pane(g) & (n(g) < k), "ffbe5c"), (lambda g: pane(g) & (n(g) < k) & (b(g) > .62), "ffe09a"), (lambda g: pane(g) & (np.abs(a(g) - .5) < .025), "0a0a1c"), (lambda g: (np.abs(g.n[:, 1]) < .5) & (np.abs(a(g) - .5) < .33) & (np.abs(b(g) - .19) < .03) & (g.v > 2.2), 1)]
    for q in (-1, 1):
        z = .6
        for i in range(8):
            deep = r.uniform(3.6, 5.8); top = r.uniform(7.5, 14); s.box(q * X, q * (X + 4), 0, top, z, z + deep - .12, house((.34 if z < 9 else (.14 if z < 18 else .03)) * lit / 6, i * 3 + q)); s.box(q * (X - .2), q * (X + 4), top, top + .3, z - .05, z + deep, wall)
            if r.random() < .6: s.pillar(q * (X + 1.2), z + 1.6, .55, top + .3, top + 1.7, wall)
            z += deep
    s.box(-X, X, -.2, 0, 0, 60, [wall, (lambda g: (g.n[:, 1] > .5) & (((g.v % .7) < .05) | (((g.u + .5 * (np.floor(g.v / .7) % 2)) % 1.) < .04)), -1)])
    for q in (-1, 1): s.box(q * X, q * 4.2, 0, .14, 0, 60, [wall, (lambda g: (g.v % 1.4) < .05, -1), (lambda g: np.abs(g.n[:, 0]) > .5, 1)])
    lamps = []
    for i in range(9):
        for q in (-1, 1):
            z = 5.4 + i * 4.2 + (q > 0) * 2.1; on = z < 17 and (15.95 - z) / 2.1 < lit - .5; x = q * 3.95; lamps.append((x, z, on)); s.pillar(x, z, .06, 0, 3.9, "1c1a40 332c5e 5a4a86 8a78b8"); s.pillar(x, z, .13, 0, .5, "1c1a40 332c5e 5a4a86")
            s.pillar(x, z, .17, 3.9, 4.45, ["1c1a40 332c5e", (lambda g, on=on: np.full(len(g.u), on), "ffe9a4")], top=.27); s.pillar(x, z, .36, 4.45, 4.7, "1c1a40 332c5e 5a4a86", top=.06)
            if on: s.light((x, 4.2, z), 5.6, 2.6, "ffb04a", .15)
    # At the end of the street, something that is not a house.
    z = 38.; s.box(-1.7, 1.7, 0, 7.2, z, z + .5, ["1a1838 2a2654 4a4484", (lambda g: (np.abs(g.P[:, 0]) < 1.2) & (g.P[:, 1] < 6.6), "0e0c22"), (lambda g: (np.abs(g.P[:, 0]) < .14) & (g.P[:, 1] < 6.6), "fff0c0")]); s.box(-2., 2., 7.2, 7.7, z - .2, z + .6, "2a2654 4a4484 6a62ac")
    for z, a, b, when in ((7.5, 6.4, 5.9, 5), (13, 7., 6.6, 3)):  # Strings of bulbs from house to house
        s.line((-X, a, z), (X, b, z), "2c2450", 1, False, 1.1)
        for t in np.linspace(.06, .94, 13): p = (-X + 2 * X * t, a + (b - a) * t - 4.4 * t * (1 - t) - .12, z); s.box(p[0] - .06, p[0] + .06, p[1] - .16, p[1], z, z + .05, [wall, (lambda g: g.v > -1, "ffd27a" if lit >= when else "2c2450")])
    im = s.render(sky, lambda P: np.where(noise(P[:, 0] * 1.1, P[:, 2] * .7) > .4, .36, .14), .06)
    for x, z, on in reversed(lamps):  # The light itself, in three hard steps.
        if not on: continue
        a = s.at((x, 4.2, z)); k = F / z; glow = im.copy()
        for reach, power in ((1.9, .10), (1.2, .14), (.7, .22)): disc(glow, a[0], a[1], reach * k, "ffb850", power)
        behind = s.depth > z - .4; im[behind] = glow[behind]; b = s.at((x, 0, z)); cone = im.copy()
        for wide, power in ((1.9, .08), (1.25, .10), (.7, .12)): poly(cone, [(a[0] - .2 * k, a[1]), (a[0] + .2 * k, a[1]), (b[0] + wide * k, b[1]), (b[0] - wide * k, b[1])], "ffc85c", power)
        im[behind] = cone[behind]
    return im


def place(who, tones=64): return few(PLACES[who](), tones)

def few(im, tones=64):
    """The finished picture, held to a few dozen colours."""
    from PIL import Image
    im = np.round(im).astype(np.uint8); own, back, count = np.unique(im.reshape(-1, 3), axis=0, return_inverse=True, return_counts=True); c = own.astype(float); weight = count ** .3; keep = [int(count.argmax())]; far = np.linalg.norm(c - c[keep[0]], axis=1)
    while len(keep) < min(tones, len(c)): keep.append(int((far * weight).argmax())); far = np.minimum(far, np.linalg.norm(c - c[keep[-1]], axis=1))  # Small bright things count as much as large dull ones.
    return Image.fromarray(own[keep][np.linalg.norm(c[:, None] - c[keep][None], axis=2).argmin(1)][back.reshape(-1)].reshape(im.shape))

PLACES = {f.__name__: f for f in (vesper, tether, hush, cinder, dispatch, parity, switch)}
