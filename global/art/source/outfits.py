"""What each of the crew wears in the game: the approved looks (crew_*.py) cut for a figure 67 pixels tall.

Few shapes, strong colours. Every outfit has a build, a way of moving, its loose cloth, and dress(S, b, c).
"""
from doll import *

ROSTER = {}
def outfit(name, **k):
    def keep(f): ROSTER[name] = dict(k, dress=f, name=name); return f
    return keep

def ring(fr, t, y, f, r): a = t * 2 * math.pi; return fr(math.cos(a) * f, y, math.sin(a) * r)
def around(fr, ts, y, f, r): return [ring(fr, t, y, f, r) for t in ts]
def pistol(S, b, glow):
    if not b.pose["gun"]: return
    d = unit(b.wr["l"] - b.el["l"]); u = unit(b.pole["al"] * -1); o = b.grip("l"); S.add(loft([o + u * .9, o + u * .9 + d * 8.5], 1.15, .95, front=u, power=4), ["steel", (lambda g: (np.abs(g.v - .25) < .10) & (g.u > .25), glow)], (-.2, 1.2), dz=1.); S.add(loft([o - d * .6 - u * 2., o + u * .8], .9, front=d), "dark", (-1, 1))
def shotgun(S, b, glow, wood):
    """Sawn off: two barrels one over the other, a wooden pump under them, light in the muzzles."""
    if not b.pose["gun"]: return
    d = unit(b.wr["l"] - b.el["l"]); u = unit(b.pole["al"] * -1); o = b.grip("l")
    for up in (.2, 2.5): S.add(loft([o - d * 1.5 + u * up, o + u * up + d * 13.5], 1.35, 1.2, front=u, power=4), ["steel", (lambda g: g.u > .86, glow)], (-.2, 1.2), dz=1.)
    S.add(loft([o + d * 5. - u * .9, o + d * 9.6 - u * .9], 1.7, 1.5, front=u, power=3), wood, (-.3, 1.3), dz=1.4)
    S.add(loft([o - d * 3.4 - u * 1.9, o - d * .4 + u * .8], 1.4, front=d), wood, (-1, 1))
def down(b): return b.pose["move"] == "defeat"
def dim(S, im, out, to, where=None):
    """Lights going out. to: material -> the colour it has when it is off. In four steps, so that nothing glows softly."""
    out = math.ceil(out * 4 - .01) / 4
    if out <= 0: return im
    for name, dead in to.items():
        w = S.M == NAMES[name]; w = w if where is None else w & where
        if w.any(): im[w, :3] = im[w, :3] * (1 - out) + np.array(rgb(dead)) * out
    return im
def about(S, p, r):
    """The pixels within r of a place."""
    q = S.screen(V(*p)) / 4; y, x = np.mgrid[:S.h, :S.w]; return np.hypot(x + .5 - q[0], y + .5 - q[1]) < r
def smoke(S, o, k, seed=0, colour=("a8a2b4", "8a8498", "6a667c")):
    """A thin thread of it, straight up, in single pixels."""
    for i in range(9): a = (i / 9 + k) % 1; S.pixels([V(o[0] + math.sin(a * 7 + seed) * (.6 + a * 2.2), o[1] + a * 19, 0)], colour[min(2, int(a * 3))])
def band(S, b, sf, at, m, w=1.2, off=.5, **k): S.add(sf, m, (at - w / 2 / sf.lu, at + w / 2 / sf.lu), off=off, **k)

mat("vC", "4d3f4c 9c8577 dcc9a8 f7ecd0 fffdf2", rim="c98a6a"); mat("vR", "4a0a22 8f1830 d92f3a ff5a4c ff9c7a", rim="ff8a6a"); alias("vRt", "vR", 1.9, cuts=(-1, .2, .55, 1.2)); mat("vN", "0c0e26 1b2350 31447f 5273b8 9cc0ee", rim="4a6fc8"); mat("vG", "030614 071030 0c1c4c 1c3c86 6aa8f0", "glass", cuts=(.3, .5, .74, .95)); alias("vS", "steel", 1.3); mat("cyT", "72effe", "emit", 1.9)

def ribbon(S, grid, m, base, **k):
    """A scarf's tail. The cord inside keeps it whole when it turns its edge to us."""
    S.add(loft((grid[0] + grid[-1]) / 2, .62, front=(0, 0, 1)), base, (0, 1), step=.3, cast=False); S.add(surf(grid), m, step=.3, **k)

def _tail(at, spread=2.2): return lambda b: [b.chest(at[0], at[1] + spread * s, at[2] + s * .4) for s in (1, -1)]

@outfit("vesper", role="THE CARRIER", accent="ff7a66", size=dict(),
        fade=lambda S, b, im: dim(S, im, b.pose["out"], {"cyT": "1c4a66"}, about(S, b.head.o, 10)),
        style=dict(defeat="vesper", lean=30, stride=1.0, arms=46, back=-4, elbow=78, sit=dict(lean=20, head=2, nupper=26, nfore=44, fupper=32, ffore=50, sway=3), idle=dict(nupper=-20, nfore=14, fupper=16, ffore=40, lean=3)),
        cloth=dict(long=Cloth(_tail((-2.8, 1.6, 2.), 2.4), 37, 11, 1.3, drag=5., flut=20, turn=6.4), short=Cloth(_tail((-3., -.6, 3.4), 2.), 25, 9, 1.3, drag=3.8, flut=17, turn=5.),
                   coat=Cloth(lambda b: around(b.waist_frame(), np.linspace(.80, .17, 8), -.4, 4.6, 5.6), 15, 6, 1.5, drag=2.3, flut=4)))
def vesper(S, b, c):
    T, C, D = b.torso(), b.chest, b.head
    for n in ("long", "short"): ribbon(S, c[n], ["vR", (lambda g: ((g.S - g.s > 2.) & (g.S - g.s < 3.4)) | ((g.S - g.s > 4.8) & (g.S - g.s < 6.)), "vC")], "vR", back="same")
    for q in "lr":
        th, sh = b.thigh(q), b.shin(q); S.add(th, "vN", (-1, 2)); S.add(sh, "vN", (-1, 2)); S.add(sh, ["vC", (edge(.9, "top"), "vRt"), (lambda g: (np.abs(g.v - .5) * g.T < .55) & (g.u > .25) & (g.u < .8), "cyT")], (.10, .86), (-.36, .36), off=.8, back="vR"); S.add(ball(Frame(b.kn[q] + b.pole["l" + q] * 1.4, b.pole["l" + q], b.hip[q] - b.an[q]), 1.8, 2.5, 2.3), "vC"); boot(S, b.an[q], b.toe[q], "vR", "vC", k=b.size["foot"], up=b.top[q])
    band(S, b, b.thigh("r"), .55, "goldt", 1.5)
    S.add(T, "vN", (-1, 2)); S.add(surf(c["coat"]), ["vC", (edge(1.1, "low", "left", "right"), "vRt")], back="vR", step=.3)
    S.add(T, ["vC", (edge(.9, "left", "right"), "vRt")], (.38, .95), (.09, .91), off=1.1, back="vR"); S.add(T, "goldt", (.30, .38), off=1.5)
    # The parcel, in plain view on the back hip.
    o = b.hips(-6.6, 2.6, 4.4); f = Frame(o, unit(b.hips.s * .9 - b.hips.f * .25), b.hips.u + b.hips.f * .12); S.plate(f, [(-4.6, -3.6), (4.6, -3.6), (4.6, 3.6), (-4.6, 3.6)], ["vS", (lambda g: (g.d > 1.2) & (np.abs(g.X + .3) < 2.9) & ((g.X + 20.3) % 2.1 < 1.15), "cyT"), (lambda g: np.abs(np.abs(g.X) - 4.) < .6, "goldt")], 2.2, .8)
    for q in "lr":
        u, a = b.upper(q), b.fore(q); S.add(a, "vN", (-1, 2)); S.add(u, ["vC", (lambda g: ((g.u > .42) & (g.u < .56)) | (g.u > .84), "vRt")], (-1, 1.05), off=.7); S.add(a, ["vC", (edge(.8, "top"), "vRt")], (.30, .85), off=.6, back="vR"); S.add(b.fist(q, "ink"), "dark", (-1, 2))
    pistol(S, b, "cyT")
    S.add(loft([C(math.cos(a) * 3.6 + .4, .6 + .5 * math.sin(a), math.sin(a) * 4.4) for a in np.linspace(0, 2 * math.pi, 11)], [1.7] * 11, front=C.u), "vR")
    # Hood, visor, and the broken line.
    S.add(ball(D, 5.6, 6.2, 5.2), "ink"); S.add(ball(Frame(D(.5, -.5), D.f, D.u), 6.2, 5.9, 5.2), ["vG", (seg((2.6, 4.), (1.6, 1.2), .76), "cyT"), (seg((1., -.9), (.1, -3.4), .76), "cyT")], (.04, .96), (-.33, .33), cut=lambda g: g.x - .4)
    S.add(ball(D, 7., 7.5, 6.5, lambda x, y, z: (x - 2.4 * np.clip(-x / 7, 0, 1) * np.clip((y + 1) / 7, 0, 1), y + 1. * np.clip(-x / 7, 0, 1) * np.clip(y / 7, 0, 1), z)), ["vC", (edge(1.15, "cut"), "vRt"), (lambda g: (np.abs(g.y - 1.4) < .7) & (g.x < -1.5) & (g.x > -4.5), "vRt")], (0, .96), cut=lambda g: np.minimum(np.maximum(2.6 - g.x - .16 * np.abs(g.y), g.y - 5.6), g.y + 6.2), back="ink")


# --- Tether ----------------------------------------------------------------------------
mat("tM", "56300f a5661c eea62a ffca50 fff0b0", rim="ff9f4a"); alias("tMt", "tM", 1.9, cuts=(-1, .2, .6, 1.2)); mat("tO", "18221f 33453d 5b7261 829c86 c0d4ba", rim="4f8f8a"); mat("tH", "24342e 48604f 7a977f a9c5a4 e6f5da", rim="5fa8a0"); mat("tV", "18223a 33466e 6479a4 a2b7da f4faff", "glass", cuts=(.24, .44, .68, .92)); alias("tC", "steel", 1.7); mat("rope", "4a3016 86602e d0a866 f2d596 fff2cc", weight=1.5); mat("tK", "0a0a12 16161f 2a2933 45434e 76727c", weight=1.6); mat("tS", "fff4cc", "emit", 1.6); mat("tL", "ffcf40", "emit", 1.9)

def _loop(S, fr, r, m, thick=.95, n=17, squash=1.): S.add(loft([fr(0, math.sin(a) * r, math.cos(a) * r * squash) for a in np.linspace(0, 2 * math.pi, n)], thick, front=fr.f), m, (0, 1), step=.25)

@outfit("tether", role="THE RIGGER", accent="f6b73c", size=dict(girth=1.08, sh=7.3),
        fade=lambda S, b, im: dim(S, im, b.pose["out"], {"tL": "5a4632", "tS": "8a7a58"}),
        style=dict(defeat="tether", low=4, lean=25, stride=.94, arms=38, back=-2, elbow=66, sit=dict(lean=-16, head=8, nupper=-42, nfore=-30, fupper=8, ffore=42, sway=2), idle=dict(nupper=-30, nfore=34, nout=.35, fupper=14, ffore=36, lean=1)),
        cloth=dict(hook=Cloth(lambda b: [b.hips(-5.2, 2.6, 3.4)], 9, 5, drag=1.2, flut=1.2, bend=.05), line=Cloth(lambda b: [b.hips(-4.6, 2.4, 5.4)], 13, 7, drag=1.6, flut=2, bend=.05)))
def tether(S, b, c):
    T, C, D = b.torso(), b.chest, b.head; link = lambda g: (g.s % 2.6) < 1.1
    for q in "lr":
        S.add(b.thigh(q), "tO", (-1, 2)); S.add(b.shin(q), "tO", (-1, 2)); S.add(b.shin(q, r=(5.4, 6., 6., 6.2, 6.6)), ["tM", (lambda g: (g.u > .22) & (g.u < .40), "tS"), (edge(.9, "low"), "tMt")], (.20, .95), back="tK"); boot(S, b.an[q], b.toe[q], "tC", "tK", k=b.size["foot"] * 1.06, up=b.top[q]); band(S, b, b.thigh(q), .45, "tK", 1.3)
    S.add(T, "tO", (-1, 2)); S.add(T, ["tM", (lambda g: np.abs(g.u - .42) < .06, "tS"), (lambda g: np.abs((g.v - .25) * g.T - (g.u - .5) * g.S * 1.25) < 1.5, "rope"), (edge(.8, "left", "right"), "tK")], (.40, .95), (.04, .96), off=1.3, back="tK"); S.add(T, "tK", (.27, .36), off=1.4)
    S.add(ball(Frame(b.hips(5.2, 3., 0), b.hips.f, b.hips.u), 1., 1.4, 1.5), "tC")
    # A spool on the back, a coil on the hip, a hook on its line.
    o = C(-5.4, -7, .6); S.add(loft([C(-5.6, -7, -3.4), C(-5.6, -7, 4.4)], 3.1, front=C.f), ["tC", (lambda g: (g.u > .14) & (g.u < .86), "tK"), (lambda g: (np.abs(g.u - .5) < .3) & ((g.s % 1.9) < .8), "tC")], (-.6, 1.6)); f = Frame(b.hips(-1.4, -.6, 6.2), b.hips.s, b.hips.u)
    _loop(S, f, 3.7, ["tC", (link, "tK")]); _loop(S, Frame(f(.9, -.8, .3), f.f, f.u), 3.7, ["tC", (lambda g: ((g.s + 1.2) % 2.6) < 1.1, "tK")])
    S.add(loft(c["line"][0], .75), ["tC", (link, "tK")], (0, 1), step=.25); S.add(loft(c["hook"][0], .8), ["tC", (link, "tK")], (0, 1), step=.25); e = c["hook"][0]; d = unit(e[-1] - e[-2]); w = unit(np.cross(d, V(0, 0, 1))); h = [e[-1], e[-1] + d * 3, e[-1] + d * 6 + w * .8, e[-1] + d * 7.6 + w * 3.4, e[-1] + d * 6.2 + w * 5.8, e[-1] + d * 3.8 + w * 6.2]
    S.add(loft(h, [1.3, 1.4, 1.5, 1.4, 1.1, .5]), ["tM", (lambda g: (g.s % 3.4) < 1.4, "tK")], (-.3, 1.2), dz=1.)
    for q in "lr":
        u, a = b.upper(q, r=(5., 5.2, 4.8, 4.4)), b.fore(q); S.add(a, "tO", (-1, 2)); S.add(u, ["tM", (lambda g: (g.u > .58) & (g.u < .82), "tS")], (-1, .92), off=.4, back="tK"); S.add(a, ["tC", (lambda g: np.abs(g.u - .5) < .1, "tK")], (.24, .92), off=.8); S.add(b.fist(q, "tM"), ["leather", (lambda g: g.u > .75, "goldt")], (-1, 2))
    pistol(S, b, "tL")
    if down(b) and b.pose["loose"] > 0:  # The line runs off the spool and lies where it falls.
        k = b.pose["loose"]; a = o - C.f * 2; low = max(1., a[1] * (1 - k)); p = [a, lerp(a, V(-14, 1, 0), .5 + .2 * k) - V(3, 2 + 3 * k, 0)] + [V(-13 - x * 21 * k, 1. + (0 if x > .15 else low * .1) + max(0, math.sin(x * 9)) * 2.4 * k, 6 + 3 * math.cos(x * 9)) for x in (.1, .3, .5, .7, .85, 1.)]
        S.add(loft([V(q[0], max(q[1], .9), q[2]) for q in p], .75), ["tC", (link, "tK")], (0, 1), step=.25)
    S.add(loft([C(0, -2.2), C(.2, 1.4), D(.6, -4.8)], [4.4, 4.3, 4.6], [5.2, 4.7, 4.6], front=C.f, up=1), ["tO", (rows(1.9, .7), "tK")])
    S.add(ball(D, 6., 6.6, 5.7), "tK"); S.add(ball(Frame(D(.7, -1.2), D.f, D.u), 6.1, 5.7, 5.5), ["tV", (seg((2.7, 1.2), (2., -.6), .8), "tL"), (seg((1.2, -2.), (.5, -4.2), .8), "tL")], (.04, .96), (-.33, .33), cut=lambda g: g.x + .2)
    S.add(ball(Frame(D(-.6, -1.6, 5.4), D.s, D.u), 1.7, 2.7, 2.5), ["tMt", (lambda g: np.hypot(g.y, g.z) < 1.3, "tK")])
    S.add(ball(Frame(D(-.2, 1.2), D.f, D.u), 7.3, 7., 6.9), ["tH", (lambda g: np.abs(g.z) < .8, "tMt")], (0, .56), cut=lambda g: g.y); S.add(ball(Frame(D(.5, 1.5), unit(D.f - D.u * .08), D.u), 8.8, 1.1, 7.8), "tMt"); S.dot(D(7.2, 4.4, 0), "tS", 1.25, .6)


# --- Hush ------------------------------------------------------------------------------
mat("hP", "070516 130e34 231a58 3a2d78 6f5db8", rim="8f7cf0"); alias("hPt", "hP", 1.6, cuts=(-1, .2, .7, 1.2)); mat("hK", "05040c 0d0a1e 181230 2a204e 54468a", rim="8f7cf0"); mat("hKt", "2a205a 4a3c8c 7a66cc a896f0 dcd4ff", weight=2., cuts=(-1, .2, .6, 1.2)); mat("hS", "1a0922 32123c 581f58 803a74 a8609a"); mat("hB", "1e1c32 3c3a5a 625f88 908cb2 c8c4e0"); mat("hN", "070716 10112a 1c1e46 2f3268 5a609e", rim="6a56b4"); mat("hV", "020206 05040c 080612 0e0a1a 1e1830"); mat("hL", "ece4ff", "emit", 1.9)
def _bandage(w=.8): return ["hB", (lambda g: ((g.s + g.t * .35) % 2.7) < w, "hN")]

def _crumble(b):
    """The hem comes apart into squares."""
    r = np.random.default_rng(5).random((60, 60)); k = b.pose["phase"]
    def f(g):
        i, j = np.floor((g.S - g.s) / 1.6).astype(int), np.floor(g.t / 1.6).astype(int); low = np.clip(1.15 - (g.S - g.s) / 9.5, 0, 1); return r[np.clip(i, 0, 59), np.clip(j, 0, 59)] - low
    return f

_before = {}
def apart(S, b, im):
    """Hush comes apart: she goes two ways at once, square by square, and the cloak drops where she stood."""
    out = b.pose["out"]; im = dim(S, im, max(0, out * 2 - 1), {"hL": "1e1638"})
    if not b.pose["empty"]: _before["hush"] = im.copy()  # The frames come in order: this is how she stood last.
    if not b.pose["empty"] or out >= 1: return im
    was = _before["hush"]; r = np.random.default_rng(3).random((60, 60)); y, x = np.mgrid[:H, :W]; far = round(4 + 15 * out); lum = was[..., :3] @ np.array([.3, .59, .11]); solid = was[..., 3] > 0
    for side, tones in ((-1, ("16404e", "2f8a96", "8ff0ee")), (1, ("3a2a78", "7a5cd0", "d8c8ff"))):
        stays = r[y // 2, x // 2 + (30 if side > 0 else 0) * 0] > out * 1.3 - .25 + (60 - y) * .004 * side * 0; g = np.random.default_rng(9 + side)
        for c, w in zip(tones, (lum <= 30, (lum > 30) & (lum <= 95), lum > 95)):
            py, px = np.nonzero(solid & stays & w); px = px + side * far; ok = (px > 2) & (px < W - 3); py, px = py[ok], px[ok]; free = im[py, px, 3] == 0; im[py[free], px[free]] = (*rgb(c), 255)
        py, px = np.nonzero(solid & ~stays & (y % 4 == 0) & (x % 4 == 0))  # The squares that have left.
        for a, c in zip(py, px):
            if g.random() > .55 * (1 - out) + .12: continue
            q, p = int(a - g.integers(0, 14) * out), int(c + side * (far + g.integers(2, 14) * out)); n = 1 + int(g.random() < .4)
            if 4 < q < FEET[1] - 2 and 3 < p < W - 5 and not im[q, p, 3]: im[q:q + n, p:p + n] = (*rgb(tones[2] if g.random() < .3 else tones[1]), 255)
    return im

@outfit("hush", role="THE PHASED", accent="8f7cf0", size=dict(girth=.92, sh=6.4, foot=.58),
        fade=lambda S, b, im: apart(S, b, im),
        style=dict(defeat="hush", low=12, lean=33, stream=.8, stride=1.02, arms=10, back=-42, elbow=14, sit=dict(lean=10, head=6, nupper=14, nfore=40, fupper=14, ffore=42, tuck=.8, sway=2), idle=dict(nupper=-12, nfore=20, fupper=8, ffore=30, head=6, lean=2, stream=.14)),
        cloth=dict(cloak=Cloth(lambda b: around(Frame(b.chest(0, 0), b.chest.f, b.chest.u), np.linspace(.90, .20, 13), -.6, 5.4, 8.), 42, 10, 3.6, drag=3.2, grav=380., flut=7, turn=4.4, tilt=.9, behind=3.5, fan=1.7)))
def hush(S, b, c):
    T, C, D = b.torso(), b.chest, b.head; cl = c["cloak"]; empty = b.pose.get("empty", 0); e = 1 - .5 * empty; D = Frame(D.o + V(0, 2.4 * empty, 0), D.f, D.u) if empty else D; there = "lr" if not empty else ""
    S.add(surf(cl), ["hP", (edge(1., "left", "right"), "hKt"), (lambda g: (g.T / 10 * 0 + (g.t % 7.5) < .7) & (g.u > .2), "hPt")], cut=_crumble(b), back=["hK", (edge(1., "left", "right"), "hKt"), (lambda g: (g.t % 6.5) < .7, "hP")], step=.3)
    r = np.random.default_rng(9); k = b.pose["phase"]
    for i in range(15):  # What came off it, drifting away and coming back.
        j = r.integers(0, 10); p = cl[j][-1]; d = unit(cl[j][-1] - cl[j][-3]); a = (r.random() + k) % 1; q = p + d * (a * 9 - 2) + V(-4 * a, r.uniform(-3, 5) * (.4 + a), 0); 3 < q[0] + S.ox < 92 and 3 < S.ground - q[1] and S.pixels([q], ("4a3a98", "7a66d8", "a896f0")[i % 3])
    for q in there:
        S.add(b.thigh(q), "hN", (-1, 2)); S.add(b.thigh(q), ["hP", (edge(.8, "low"), "hKt")], (.12, .72), (-.36, .36), off=.8, back="hN"); S.add(b.shin(q), _bandage(), (-1, 2)); S.add(b.shin(q), ["hK"], (.74, 1.02), off=.6); boot(S, b.an[q], b.toe[q], "hK", "hV", k=b.size["foot"], up=b.top[q])
    if there: S.add(T, "hN", (-1, 2)); S.add(T, ["hP", (lambda g: np.abs(g.v - .5) * g.T < .9, "hKt")], (.40, .93), (-.30, .30), off=.8, back="hN"); S.add(T, "hS", (.27, .39), off=1.2)
    for q in there:
        u, a = b.upper(q), b.fore(q); S.add(u, "hN", (-1, 2)); S.add(a, _bandage(), (-1, 2)); S.add(u, "hKt", (.70, .92), off=.6); S.add(b.fist(q, "hK"), ["hK", (lambda g: g.u > .8, "hB")], (-1, 2))
    pistol(S, b, "hL")
    S.add(loft([C(-.4, 2.8), C(-.5, .2), C(-.7, -4.2), C(-1., -10.4)], [x * e for x in (4.6, 5.6, 7.2, 8.4)], [5., 7., 9.8, 11.2], front=C.f, up=-1), ["hP", (edge(1., "cut"), "hKt"), (lambda g: (g.t % (g.T / 7)) < .6, "hPt")], (0, 1), cut=lambda g: (g.S - g.s) - 5. * np.abs(((g.v * 5 + .5) % 1) * 2 - 1), back="hV")
    S.add(ball(D, 5.8, 6.5, 5.5), "hV"); S.add(ball(Frame(D(.4, -.4), D.f, D.u), 6.2, 6.1, 5.4), ["hV", (seg((2.8, 3.8), (1.9, 1.1), .78), "hL"), (seg((1.3, -.9), (.3, -3.4), .78), "hL")], (.04, .96), (-.33, .33), cut=lambda g: g.x - .2)
    S.add(ball(D, 7., 7.7, 6.8 * (1 - .3 * empty), lambda x, y, z: (x - 5. * np.clip(-x / 7, 0, 1) ** 1.2 * np.clip((y + 3) / 9, 0, 1), y + 3.2 * np.clip(-x / 7, 0, 1) * np.clip((y + 1) / 7, 0, 1), z * (1 - .3 * np.clip(-x / 7, 0, 1)))), ["hP", (edge(1.15, "cut"), "hKt"), (lambda g: (np.abs(g.z) < .5) & (g.x < 0), "hPt")], (0, .97), cut=lambda g: np.minimum(np.maximum(2.4 - g.x - .12 * np.abs(g.y), g.y - 6.), g.y + 6.6), back="hV")
    # The point of the hood stands up behind the head. The wind bends it back, and in a roll it lies flat.
    s = min(1., max(0., b.pose["stream"])); flat = min(1., b.pose["tuck"]) if abs(b.pose["spin"]) > 1 else 0.; w = .7 * math.sin(2 * math.pi * k)
    tip = [lerp(lerp(np.array(p), np.array(q), s), np.array(r), flat) for p, q, r in (((1.2, 4.4), (1.2, 4.2), (0., 3.5)), ((-2.6, 7.4), (-3.4, 6.4), (-3., 4.5)), ((-6.4, 12. + w * .5), (-9.6, 8.6 + w * .6), (-6.5, 2.)), ((-9.8, 17. + w), (-16.4, 9.4 + w * 1.6), (-9., -2.5)))]
    S.add(loft([D(*p) if not empty else V(D(*p)[0], max(D(*p)[1], 2.2), D(*p)[2]) for p in tip], [4.9, 4.2, 2.3, .4], [4.9, 3.8, 1.9, .3], front=D.f), ["hP", (lambda g: np.abs(g.v - .5) * g.T < .6, "hPt")], (-.6, 1.05))


# --- Cinder ----------------------------------------------------------------------------
mat("cI", "0c0b13 211f2b 413d4c 6a6474 aaa2b0", rim="ff8a3a"); mat("cS", "1a1a26 434454 7a7a8c b6b4c2 fbf4ee", "metal", 1.2, rim="ff9a4a"); mat("cO", "3a0a0c 7c1c12 cc471a f57a2a ffbe6a", rim="ffc04a"); alias("cOt", "cO", 1.8, cuts=(-1, .1, .5, 1.)); mat("cT", "3a2012 6e4220 a8743a d6a45c f6d690"); mat("cV", "b8430a e0640e ff8a1e ffa93e ffe2a0", cuts=(.1, .24, .62, 1.2)); mat("cW", "fffbe8", "emit", 1.9); mat("cE", "ffb02e", "emit", 2.); mat("cD", "0c0a12 1a1722 2d2935 48424f 7c7480", rim="ff7a2a")

@outfit("cinder", role="THE FURNACE HAND", accent="ff8a2e", size=dict(girth=1.04, sh=7.2, hand=.86),
        fade=lambda S, b, im: dim(S, im, b.pose["out"], {"cE": "3a1c1c", "cV": "3a2420", "cW": "5a3a2c", "f3": "4a1a14", "f2": "3a1412", "f1": "2a0e10", "f4": "6a2a1a"}),
        style=dict(defeat="cinder", low=6, lean=31, stride=1.0, arms=46, back=0, elbow=86, sit=dict(lean=-6, head=-6, nupper=-24, nfore=-12, fupper=16, ffore=44, sway=16), idle=dict(nupper=-20, nfore=24, nout=.3, fupper=18, ffore=48, lean=3)),
        cloth=dict(coat=Cloth(lambda b: around(b.waist_frame(), np.linspace(.80, .20, 9), .6, 5., 6.4), 25, 7, 1.8, drag=3.8, flut=5, tilt=1.), apron=Cloth(lambda b: [b.hips(5.6, 3.6, s) for s in (3.2, 0, -3.2)], 13, 5, 1.15, drag=1.3, flut=2),
                   braid=Cloth(lambda b: [b.head(-6., -1.4, 1.2)], 17, 8, drag=3., flut=4, bend=.4)))
def cinder(S, b, c):
    T, C, D = b.torso(), b.chest, b.head; k = b.pose["phase"]; seed = int(round(k * 24)); wind = V(-1.2 * b.pose["stream"], 1 - .9 * b.pose["vert"], 0)
    live = 1 - b.pose.get("out", 0)
    def fire(o, l, w, i, n=3, d=None):
        if live < 1: l, w = l * live, w * (.4 + .6 * live)
        if live < .45: i % 3 == 2 and smoke(S, o, k * 2 + i * .13, i); return
        S.flame(o, unit(wind if d is None else d + wind * .8), l, w, seed * 7 + i, n, z=1.)
    for q in "lr":
        S.add(b.thigh(q), "cD", (-1, 2)); S.add(b.shin(q), "cD", (-1, 2)); band(S, b, b.thigh(q), .5, "cT", 1.5); S.add(b.shin(q), ["cS", (lambda g: (np.abs(g.v - .5) * g.T < .6) & (g.u > .2) & (g.u < .8) & ((g.s % 2.6) < 1.5), "cE")], (.10, .98), (-.42, .42), off=1.1, back="cD"); S.add(ball(Frame(b.kn[q] + b.pole["l" + q] * 1.5, b.pole["l" + q], b.hip[q] - b.an[q]), 1.9, 2.7, 2.6), "cS"); boot(S, b.an[q], b.toe[q], "cS", "cD", k=b.size["foot"] * 1.05, up=b.top[q])
    g = c["coat"]; S.add(surf(g), ["cO", (edge(1., "left", "right"), "goldt"), (edge(1.6, "cut"), "f3"), (lambda q: (q.t % 6.) < .7, "cOt")], cut=torn(4, 5, 6), back=["cO", (edge(1.6, "cut"), "f3")], step=.3)
    for i in (0, 2, 4, 6, 8): e = g[i]; fire(e[-1] - unit(e[-1] - e[-2]) * 2.5, 6.5, 4.5, i, 2, unit(e[-1] - e[-2]) * 1.2)
    S.add(T, "cO", (-1, 2)); S.add(T, ["cS", (lambda g: np.abs(g.v - .5) * g.T < .6, "cE")], (.62, .95), (-.34, .34), off=1.1, back="cD"); S.add(T, ["cT", (edge(.8, "low"), "goldt")], (.28, .38), off=1.4); S.add(surf(c["apron"]), ["cT", (edge(.9, "low", "left", "right"), "goldt")], step=.3)
    for q in "lr":
        u, a = b.upper(q, r=(5., 5.2, 4.4, 4.)), b.fore(q, r=(6., 6.8, 6.8, 6.4)); S.add(u, "cO", (-1, 2)); S.add(ball(Frame(b.sh[q] + V(0, .6, 0), C.u, C.f), 3.2, 3.5, 3.4), "cS", (0, .55)); S.add(a, ["cS", (lambda g: (g.u > .28) & (g.u < .74) & ((g.t % (g.T / 5)) < g.T / 10), "cE"), (lambda g: (g.u < .10) | (g.u > .90), "cD")], (0, 1.02)); S.add(b.fist(q, "cS"), ["cS", (lambda g: np.abs(g.u - .62) < .10, "cD")], (-1, 2)); fire(b.grip(q) + V(0, 1.5, 0), 8 if q == "r" else 6, 5, 20 + ord(q), 3)
    shotgun(S, b, "cE", "cT")
    p = c["braid"][0]; S.add(loft(p, [2.2, 2.4, 2.2, 2., 1.7, 1.3]), ["cI", (lambda g: (g.s % 3.2) < .8, "cD")], (-.3, 1), disp=lambda g: .5 * np.abs(np.sin(g.s * math.pi / 3.2))); fire(p[-1], 8, 5, 40, 3, unit(p[-1] - p[-2]))
    S.add(loft([C(-.2, -2), C(.2, 1.6), D(0, -4)], [4.4, 4., 4.], [5., 4.4, 4.2], front=C.f, up=1), ["cO", (edge(.8, "top"), "goldt")])
    S.add(ball(D, 6.8, 7.2, 6.3), "cI"); S.add(ball(Frame(D(.5, 0), D.f, D.u), 6.9, 6.8, 6.3), ["cV", (seg((2.8, .9), (2.1, -.4), .85), "cW"), (seg((1.2, -1.4), (.5, -2.8), .85), "cW")], (.30, .66), (-.28, .28), keep=True); S.add(ball(Frame(D(.4, .4), D.f, D.u), 7.3, 7.2, 6.7), ["cI", (edge(.9, "cut"), "goldt")], (0, .60), cut=lambda g: g.y - 1.6)
    S.plate(Frame(D(8.2, 2.8), unit(D.u + D.f * .22), D.f), [(-4.6, -4.4), (4.6, -4.4), (4., 1.4), (1.8, 3.8), (-1.8, 3.8), (-4., 1.4)], "cS", 1.1, 1., bend=.05)


# --- Parity ----------------------------------------------------------------------------
mat("pW", "2f3a64 7280ac b6c3de ecf2fc ffffff", rim="ffd878", cuts=(.17, .37, .58, .93)); alias("pWl", "pW", 1.4, cuts=(.6, 1.2, 2, 2)); mat("pG", "e6a62e", "emit", 1.5); mat("pGl", "fff0ae", "emit", 1.6); mat("pT", "06303c 0d5260 15808a 2bb0aa 92f0e0", rim="8ff5e4", cuts=(.10, .28, .52, .92)); alias("pTt", "pT", 1.7, cuts=(-1, -1, .5, 1.)); mat("pD", "090b1a 151934 262c52 434d80 7d88bc", rim="d09a3c"); mat("pS", "c97f1e", "emit", 2.); mat("pC", "ffd35a", "emit", 1.5)

@outfit("parity", role="THE DEFECTOR", accent="4fd3cc", size=dict(girth=.98, thigh=15.2, shin=15., sh=7.),
        fade=lambda S, b, im: dim(S, im, 1., {"pG": "4a4460", "pGl": "5a5470", "pS": "3a3450", "pC": "3a3450"}, np.mgrid[:S.h, :S.w][0] > S.ground - 80 * b.pose["out"]),
        style=dict(defeat="parity", low=5, lean=21, stride=1.0, arms=40, back=2, elbow=90, sit=dict(lean=0, head=0, nupper=4, nfore=48, fupper=6, ffore=50, sway=0), idle=dict(nupper=-6, nfore=6, fupper=4, ffore=14, lean=0)),
        cloth=dict(cape=Cloth(lambda b: around(Frame(b.chest(0, 0), b.chest.f, b.chest.u), np.linspace(.76, .27, 9), -.6, 5., 7.2), 38, 9, 2.1, drag=3., flut=6, turn=4.6, tilt=1.3, behind=1.5), front=Cloth(lambda b: [b.hips(5.4, 3.4, s) for s in (2., 0, -2.)], 15, 6, 1.1, drag=1.8, flut=3)))
def parity(S, b, c):
    T, C, D = b.torso(), b.chest, b.head; k = b.pose["phase"]; close = 1 - .5 * min(1, b.pose["tuck"] * 1.6)
    # The ring, in pieces, floating behind the head.
    q = Frame(D(-3.4, 2), unit(V(.45, .05, 1)) if not b.pose["spin"] else D.s, D.u); rad = 11.5 * close
    fallen = b.pose.get("loose", 0) if down(b) else 0
    for i, (a, z) in enumerate(((14, 62), (76, 128), (142, 196), (212, 248), (-52, -4))):
        t = np.radians(np.linspace(a, z, 7)); d = .5 * math.sin(2 * math.pi * (k + i * .3)) * (1 - min(1, 3 * fallen)); P = [q(0, math.sin(x) * (rad + d), -math.cos(x) * (rad + d)) for x in t]
        if fallen:  # Without the light nothing holds it up: one piece after the other drops, and lies.
            g = min(1., max(0., fallen * 1.9 - i * .18)) ** 2; m = sum(P) / len(P); x0 = (-31, -22, 27, 36, 14)[i]; P = [lerp(p, V(x0 + (j - 3) * 1.5, 1.2 + 1.6 * math.sin(math.pi * j / 6), 9), g) for j, p in enumerate(P)]
        S.add(loft(P, .95, 1.15, front=q.f), ["pW", (lambda g: (g.U < .14) | (g.U > .86), "pG")], (-.4, 1.4), step=.25)
    S.add(surf(c["cape"]), ["pT", (edge(1., "low", "cut", "left", "right"), "pG")], cut=torn(2.6, 3, 6), back=["pT", (edge(1., "low", "cut", "left", "right"), "pG")], step=.3)
    for s in "lr":
        th, sh = b.thigh(s), b.shin(s); S.add(th, "pD", (-1, 2)); S.add(sh, "pD", (-1, 2)); S.add(th, ["pW", (edge(.8, "low"), "pG")], (.08, .74), (-.40, .40), off=.8, back="pD"); S.add(ball(Frame(b.kn[s] + b.pole["l" + s] * 1.3, b.pole["l" + s], b.hip[s] - b.an[s]), 1.9, 2.6, 2.5), ["pW", (lambda g: np.hypot(g.y, g.z) < .9, "pGl")]); S.add(sh, ["pW", (lambda g: np.abs(g.u - .32) < .07, "pG"), (edge(.7, "low"), "pG")], (.18, .94), (-.42, .42), off=.8, back="pD"); boot(S, b.an[s], b.toe[s], "pW", "pT", k=b.size["foot"], up=b.top[s], detail=[(lambda g: np.abs(g.U - .6) < .08, "pG")])
    S.add(T, ["pD", (lambda g: np.abs(np.abs(g.V % 1 - .5) - .5) * g.T < .6, "pGl")], (-1, 2)); S.add(T, ["pW", (edge(.8, "low"), "pG"), (seam(.5, .5), "pG")], (.60, .96), (-.36, .36), off=.9, back="pD"); S.add(T, ["pW", (edge(.7, "low"), "pG")], (.60, .95), (.38, .62), off=.8, back="pD"); S.add(T, ["pT", (edge(.7, "top"), "pG")], (.27, .38), off=1.2); S.add(surf(c["front"]), ["pT", (edge(.8, "low", "left", "right"), "pG")], step=.3); S.dot(C(6., -4.2), "pTt", 1.1, .8)
    for s in "lr": S.add(b.upper(s), "pD", (-1, 2)); S.add(ball(Frame(b.sh[s] + V(0, .4, 0), C.u, C.f), 3.4, 3.8, 3.5), ["pW", (edge(.8, "low"), "pG")], (0, .60)); S.add(b.upper(s), ["pW", (edge(.7, "low"), "pG")], (.46, .92), off=.6)
    a = b.fore("r"); S.add(a, "pD", (-1, 2)); S.add(a, ["pW", (edge(.7, "top", "low"), "pG")], (.18, .96), off=.7); S.add(b.fist("r", "pW"), "pW", (-1, 2))
    e, w = b.el["l"], b.wr["l"]; fo = b.limb("fore", "l"); S.add(loft([e, w], 1.2), ["pC", (lambda g: np.abs(g.V - .1) < .2, "pGl")], (-.5, 1.5), cast=False)
    for i in range(6):  # Held together by nothing but light.
        t = i * 2.4; n = fo.f * math.cos(t) + fo.s * math.sin(t); p = lerp(e, w, .12 + .15 * i) + n * (2.5 + .4 * math.sin(2 * math.pi * (k + i / 6)))
        if fallen and i % 2: p = lerp(p, V(18 + i * 3.4, 1.4, 12), min(1., fallen * 1.6) ** 2)
        S.plate(Frame(p, n, fo.u), [(-1.4, -1.1), (.4, -1.6), (1.5, .2), (.2, 1.6), (-1.2, 1.)], "pW", .6, .5, step=.2)
    S.add(b.fist("l", "pW"), "pW", (-1, 2)); pistol(S, b, "pC"); S.add(loft([C(0, -1), C(.2, 1.4), D(0, -5)], [3.2, 2.7, 2.7], front=C.f, up=1), "pD")
    S.add(ball(D, 6.3, 7.4, 6.2, lambda x, y, z: (x, y, z * (1 - .10 * np.clip(-y, 0, 8) / 8))), ["pW", (seg((3., 4.), (2., 1.2), .82), "pS"), (seg((1.3, -.9), (.3, -3.7), .82), "pS"), (lambda g: (np.abs(g.x + 1.4 - .8 * np.sin(g.y * 1.2)) < .5) & (g.z > 0) & (g.y < 4), "pG"), (lambda g: (np.abs(g.y - 4.6 - .5 * np.sin(g.x * 1.6)) < .45) & (g.x < 1.), "pG")], (0, 1))


# --- Switch ----------------------------------------------------------------------------
mat("sN", "0a0920 1d1a4a 3b3786 625cb8 aaa2f0", rim="ff9a4a"); alias("sNl", "sN", 1.5, cuts=(.5, 1.1, 2, 2)); mat("sR", "3a0c34 8a2356 dc4c88 ff8abb ffd8ea", rim="ffb070", cuts=(.14, .34, .62, .93)); alias("sRt", "sR", 1.7, cuts=(-1, .1, .5, 1.)); mat("sI", "15141f 33324a 5c5b78 9291ac e0e0f2", "metal", 1.2, rim="ff9a4a"); mat("sP", "2c3246 5c6684 96a2c0 ccd6ea ffffff", "metal", 1.6)
for n, col in (("l0", "4a1840"), ("l1", "82305a"), ("l2", "c84a4a"), ("l3", "f07c2c"), ("l4", "ffb83e"), ("l5", "ffe99a")): mat(n, col, "emit", 1.)
mat("lW", "fffdf0", "emit", 1.9)

def _pole(S, a, z, side):
    """The lamplighter's staff: a crook, and a flame that never quite goes out."""
    d = unit(z - a); w = side; S.add(loft([a, z], .85, front=(0, 0, 1)), "sP", (-1, 2), step=.25)
    for u in (.12, .5, .86): S.add(ball(Frame(lerp(a, z, u), (0, 0, 1), d), 1.4, 1.5, 1.4), "goldt")
    S.add(loft([z, z + d * 3.4 + w * 1.2, z + d * 5.2 + w * 4.4, z + d * 3. + w * 7.4, z - d * .6 + w * 6.6], [.95, 1., 1., .95, .7], front=(0, 0, 1)), "goldt", (-1, 2), step=.25)
    return z + d * 1.5 - w * 1.4

def gutter(S, b, im):
    """The lantern in the defeat: it flickers, catches once more, dies, and the picture tears where it does."""
    i = int(round(b.pose["phase"] * 12)); off = (0, .5, 0, .75, .25, 1, 0, .75, .5, 1, 1, 1)[i]
    im = dim(S, im, off, {"l0": "14121f", "l1": "1a1626", "l2": "201a2c", "l3": "282036", "l4": "302840", "l5": "3a304c", "lW": "5a5070"})
    low = np.nonzero(im[..., 3].any(1))[0].max(); r = np.random.default_rng(i + 40); torn = {3: 5, 5: 7, 7: 8, 9: 6, 10: 3}.get(i, 0)
    for _ in range(torn):
        y, n, k = int(r.integers(max(8, S.h - 85 + i * 3), low - 5)), int(r.integers(1, 4)), int(r.choice((-4, -3, -2, 2, 3, 4))); im[y:y + n] = np.roll(im[y:y + n], k, 1)
        x = int(50 + r.integers(-20, 18)); im[y, x:x + int(r.integers(2, 6))] = (*rgb(("ff4fa3", "3ef4f2", "ffd3ef")[_ % 3]), 255)
    return im

@outfit("switch", role="THE LAMPLIGHTER", accent="ff8fc8", size=dict(neck=8.6),
        fade=lambda S, b, im: gutter(S, b, im),
        style=dict(defeat="switch", low=10, lean=28, stride=1.0, arms=42, back=-6, elbow=74, holds=dict(nupper=-54, nfore=-4, nout=.30, staff=True), idle=dict(fupper=6, ffore=22, lean=0)),
        cloth=dict(coat=Cloth(lambda b: around(b.waist_frame(), np.linspace(.95, .08, 13), -.6, 4.8, 5.8), 23, 7, 1.75, drag=2.2, flut=4), long=Cloth(_tail((-3.4, 1.8, 2.), 2.2), 28, 10, 1.3, drag=5., flut=13, turn=5.6), short=Cloth(_tail((-3.6, .4, 3.6), 1.9), 18, 7, 1.3, drag=3.8, flut=11)))
def switch(S, b, c):  # See gutter() for how the lamp dies.
    T, C, D = b.torso(), b.chest, b.head
    for n in ("long", "short"): ribbon(S, c[n], ["sR", (edge(1.5, "low"), "white"), (lambda g: np.abs(g.S - g.s - 3.4) < .6, "white")], "sR", back="same")
    for q in "lr":
        S.add(b.thigh(q), "ink", (-1, 2)); S.add(b.shin(q), "ink", (-1, 2)); S.add(b.shin(q, r=(5., 5.6, 5.2, 4.4, 4.2)), ["sN", (edge(.9, "top"), "goldt"), (lambda g: np.abs(g.u - .66) < .06, "goldt")], (.28, 1.03), back="ink"); boot(S, b.an[q], b.toe[q], "sN", "ink", k=b.size["foot"] * 1.03, up=b.top[q], detail=[(lambda g: g.U > .70, "goldt")])
    if down(b):  # It slides off the back and falls behind them.
        g = b.pose["loose"] ** 2; m = lerp(C(-5.6, -8., .5), V(-8, 1.6, -9), g); d = unit(lerp(C.u * .88 + C.f * .3, V(1, .03, 0), g)); w0 = unit(np.cross(d, V(0, 0, 1))); _pole(S, m - d * lerp(27, 34, g), m + d * lerp(30, 22, g), -w0 if g > .5 else w0)
    elif not b.pose.get("staff"):  # Slung across the back.
        m = C(-5.6, -8., .5); low = b.pose["settle"]; d = unit(C.u * .88 + C.f * (.10 if low else .46)); _pole(S, m - d * (16 if low else 27), m + d * 30, unit(np.cross(d, V(0, 0, 1))))
    S.add(surf(c["coat"]), ["sN", (edge(1., "low", "left", "right"), "goldt"), (lambda g: (np.abs(g.S - g.s - 3.4) < .7) & (np.abs(g.v - .60) < .12), "sRt")], back=["sR", (edge(.9, "low"), "goldt")], step=.3)
    S.add(T, ["sN", (seam(.5, .55), "goldt"), (lambda g: (np.abs(np.abs(g.v - .5) * g.T - 2.6) < .5) & ((g.s % 2.6) < 1.1), "goldt")], (.36, .97), (.5, 1.5), off=1.1); S.add(T, ["ink", (lambda g: np.abs(g.v - .5) * g.T < 1.4, "goldt"), (lambda g: ((g.t % 2.2) < 1.) & (g.v < .4), "sRt")], (.27, .37), (.5, 1.5), off=1.6)
    for q in "lr":
        u, a = b.upper(q, r=(5., 5.2, 4.6, 4.2)), b.fore(q, r=(4.2, 4.6, 4.6, 4.6)); S.add(u, "sN", (-1, 1.1)); S.add(a, "sN", (-.3, .84)); S.add(a, ["sR", (edge(.8, "top"), "goldt")], (.62, .98), off=.9, back="sR"); S.add(b.fist(q, "navy"), "navy", (-1, 2))
    pistol(S, b, "l4")
    if b.pose.get("staff"):
        g = b.grip("r"); x = g[0]; o = _pole(S, V(x, 0, g[2] + 1), V(x, 82, g[2] + 1), V(-1, 0, 0)); S.add(b.fist("r", "navy"), "navy", (-1, 2), dz=3.)
    elif down(b): o = m + d * lerp(31.5, 23.5, g) - w0 * (1.4 if g <= .5 else -1.4)
    else: o = m + d * 31.5 - unit(np.cross(d, V(0, 0, 1))) * 1.4
    if not down(b) or b.pose["out"] < .5: S.flame(o, unit(V(-.9 * b.pose["stream"], 1 - .7 * b.pose["vert"], 0)), 6, 4, int(round(b.pose["phase"] * 24)), 3, z=1.)
    S.add(loft([C(0, 1.4), C(-.3, -2.4), C(-.6, -7.2)], [3.4, 6.6, 7.6], [4., 8.4, 9.8], front=C.f), ["sN", (edge(1., "cut", "left", "right"), "goldt")], (0, 1), (.09, .91), cut=lambda g: (g.S - g.s) - 2.6 * np.abs(((g.v * 6) % 1) * 2 - 1), back="sR")
    S.dot(C(6.6, -5.2, -2.6), "l4", 1.3, 1.2); S.add(loft([C(math.cos(a) * 3.9 + .4, 1. + .5 * math.sin(a), math.sin(a) * 4.7) for a in np.linspace(0, 2 * math.pi, 11)], [1.9] * 11, front=C.u), "sR")
    # The lantern, and somebody at home.
    dia = unit(D.f + D.s); sq = lambda ys, rs, m, u=(0, 1), **k: S.add(loft([D(0, y) for y in ys], [r * 1.22 for r in rs], front=dia, up=1, power=1.25), m, u, step=.25, **k); F = D(0, 1.)
    def glow(g): d = g.P - F; q = unit(V(D.u[1], -D.u[0], 0)); x, y = d @ q, d @ D.u; return np.hypot((x - .6 - y * .30) * 1.15, (y + .8) * .60)
    sq((-6.4, 5.6), (4.6, 6.4), ["l0", (lambda g: glow(g) < 6., "l1"), (lambda g: glow(g) < 4.8, "l2"), (lambda g: glow(g) < 3.7, "l3"), (lambda g: glow(g) < 2.7, "l4"), (lambda g: glow(g) < 1.8, "l5"), (lambda g: (np.minimum(np.abs(g.v - .125), np.abs(g.v - .625)) * g.T < .0), "sI")], cast=False)
    M = D(3.4, .4, 3.)
    for p0, p1 in (((1.4, 4.2), (.5, 1.4)), ((-.4, -.6), (-1.4, -3.6))): S.tube([M + V(p0[0], p0[1], 5), M + V(p1[0], p1[1], 5)], .62, "lW", cast=False)
    for i in range(4): t = math.pi / 4 + i * math.pi / 2; S.tube([D(4.7 * 1.22 * math.cos(t) * 1.05, -6.4, 4.7 * 1.22 * math.sin(t) * 1.05), D(6.5 * 1.22 * math.cos(t) * 1.05, 5.6, 6.5 * 1.22 * math.sin(t) * 1.05)], .62, "sI")
    sq((-7.8, -6.2), (4.8, 5.), "gold"); sq((5.2, 6.3), (7.2, 7.4), "goldt"); sq((6.3, 11.2), (7., 3.), "sI"); sq((11.2, 12.), (3.4, 3.4), "goldt"); sq((12., 12.6), (3.4, .4), "sI"); S.add(ball(Frame(D(0, 13.6), D.f, D.u), 1.4, 1.5, 1.4), "goldt")


# --- Dispatch --------------------------------------------------------------------------
mat("dC", "05141c 10323e 1f5a68 338790 86c8c6", rim="3fa0b0", cuts=(.17, .39, .66, .98)); alias("dCl", "dC", 1.5, cuts=(.5, 1.1, 2, 2)); mat("dH", "2a3a4a 58727f 93b0ba d4e7e6 ffffff", rim="8fd8e0"); mat("dK", "05060c 10121c 222736 48526a 98a6bc", weight=1.1, rim="3f8fa4"); mat("dG", "02060b 040c14 07151f 0d2733 1c4656", "glass", cuts=(.3, .6, 1.1, 1.4)); mat("dIn", "030b10 07181f 0c2831 123a45 1d5561"); mat("dW", "e6ffff", "emit", 1.7); mat("dB", "5fdcee", "emit", 1.6); mat("dT", "d8e0e6", "emit", 1.5); mat("dR", "ff6a5a", "emit", 2.4)

@outfit("dispatch", role="THE ARCHIVIST", accent="72effe", size=dict(plat=1.5, foot=.62, thigh=14.6, shin=14.2, sh=7.2, girth=1.02),
        style=dict(low=6, lean=12, stride=.80, arms=26, back=-2, elbow=40, stream=.8, sit=dict(lean=0, head=0, nupper=8, nfore=40, fupper=8, ffore=44, sway=0), idle=dict(nupper=-8, nfore=6, fupper=8, ffore=18, nout=.2, lean=0)),
        cloth=dict(coat=Cloth(lambda b: around(b.waist_frame(), np.linspace(1.02, .03, 15), -.6, 5., 6.2), 25, 7, 1.65, drag=2.8, flut=4)))
def dispatch(S, b, c):
    T, C, D = b.torso(), b.chest, b.head; g = c["coat"]
    for q in "lr":
        S.add(b.thigh(q), "dK", (-1, 2)); S.add(b.shin(q), "dK", (-1, 2)); S.add(b.shin(q, r=(5., 5.6, 5.6, 5., 5.2)), ["dK"], (.3, 1.05)); boot(S, b.an[q], b.toe[q], "dK", ["dK", (lambda g: ((g.V % 1 - .5) % 1 > .30) & ((g.V % 1 - .5) % 1 < .70) * 0 > 0, "dT")], k=b.size["foot"] * 1.12, up=b.top[q], plat=1.7, length=.98)
        fr = Frame(b.an[q], b.toe[q], b.top[q]); y = -6.4 * b.size["foot"] * 1.12 + .9; [S.dot(fr(x, y, s * (2.6 - .010 * x * x)), "dT", .62, .8) for x in (-2.6, .2, 3., 5.8, 8.) for s in (1, -1)]
    S.add(surf(g), ["dC", (inner(.8, 1.5, "low"), "dCl"), (edge(.7, "right"), "dCl")], back="dIn", step=.3); S.add(T, ["dC", (seam(.5, .5), "dCl")], (.34, .97), (.5, 1.5), off=1.3); S.add(T, "dK", (.29, .37), (0, 1), off=1.7)
    for u in (.33, .56, .72): o = surface_frame(b.torso(more=2.2), u, .0, C.u); S.add(ball(o, .9, 1.35 if u < .4 else 1.05, 1.35 if u < .4 else 1.05), "goldt", step=.2)
    n = (len(g) - 1); mid = [lerp(g[0][j], g[n][j], .5) for j in (1, 2)]; [S.dot(p + b.hips.f * .5, "goldt", 1.05, 1.2) for p in mid]
    for q in "lr": u, a = b.upper(q, r=(5.2, 5.4, 4.8, 4.4)), b.fore(q, r=(4.4, 4.8, 4.8, 4.6)); S.add(u, "dC", (-1, 1.1)); S.add(a, ["dC", (lambda g: np.abs(g.u - .72) < .05, "dCl")], (-.3, .95), back="dK"); S.add(b.fist(q, "dK"), "dK", (-1, 2))
    pistol(S, b, "dB")
    S.add(loft([C(0, -3.6), C(0, .4), C(-.8, 4.)], [6.4, 5.2, 5.8], [8., 6., 6.2], front=C.f, up=1), ["dC", (edge(.7, "low", "left", "right"), "dCl")], (0, 1), (.08, .92), back="dK"); S.add(ball(Frame(C(6.4, -3), C.f, C.u), .9, 1.4, 1.2), "goldt", step=.2)
    line = lambda y, z0, z1: (lambda g: (np.abs(g.y - y) < .55) & (g.z > z0) & (g.z < z1) & (g.x > 0))
    S.add(ball(D, 6., 6.6, 5.6), "dK"); S.add(ball(Frame(D(.4, -.6), D.f, D.u), 6.6, 6.4, 5.9), ["dG", (line(3.3, -3.4, 3.8), "dW"), (line(.8, -1., 3.8), "dB"), (line(-2.7, -3., 3.6), "dW")], (.04, .96), (-.33, .33), cut=lambda g: g.x - .6)
    S.add(ball(D, 7.1, 7.5, 6.7), "dH", (0, .92), cut=lambda g: np.minimum(np.maximum(1.2 - g.x, g.y - 4.6), g.y + 5.4), back="dK"); S.add(ball(Frame(D(-.6, -1.2, 6.2), D.s, D.u), 1.7, 2.9, 2.7), ["goldt", (lambda g: np.hypot(g.y, g.z) < 1.4, "leather")]); S.tube([D(-.6, 1.4, 6.6), D(-1., 13.5, 7.)], .5, "dH"); S.dot(D(-1., 14.2, 7.), "dR", 1., .6); S.tube([D(.4, -3.4, 6.4), D(3.4, -6.2, 4.6), D(5.8, -6.4, 1.6)], .5, "goldt")
