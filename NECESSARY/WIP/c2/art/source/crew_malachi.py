"""Malachi Reeve: Dispatch, seen at last. A messenger by his first name, an officer of the law by his second.

A three-piece suit with a strip of redaction tape for a tie, and Dispatch's black gloves and boots. Over it a
cape of records, some lines still blacked out, held by two filing drawers on his shoulders. In the left one stand
the files of the five runners he guides, in their colours; in the other a pink one, by itself. And the stamp that signed the deletions, planted like a sword.
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[5] / "DEBUG/art/global/source"))
from wardrobe import *
from crew_dispatch import combat

ROUTES = ("ee4440", "f6b73c", "9a7be0", "ff8a2e", "4fd3cc", "f47ab0")  # Vesper, Tether, Hush, Cinder, Parity, and Switch

mat("page", "2c3a3a 5f7068 98a78f cdd8b8 f6fae4", cuts=(.16, .38, .64, 1.0)); alias("pageL", "page", 1.2, cuts=(-1, .2, .5, .8)); mat("pageE", "26332f 4a5a50 7c8a76 a8b398 c8d0b4", weight=1.3); edge_plate = lambda w: lambda g: g.d < w
mat("type", "26332f 45564c 6d7d6c 8c9a84 a8b398", weight=1.5); mat("bar", "030508 05080c 0a0e14 10161e 1c2630", weight=2.2)
mat("drawer", "050f14 0f2b34 1f5560 3f8e98 a6dedb", "metal", rim="8fe0e0"); alias("drawerL", "drawer", 1.7, cuts=(-1, .1, .4, .8)); mat("label", "8b8f74 c9cda8 f0f3d6 ffffff ffffff", weight=2.); mat("wood", "06070d 141826 2a3148 59678a b9c8e0", "metal", rim="4fb0bc"); mat("led", "ff6a5a", "emit", 2.4); mat("rubber", "12060c 3a0f1c 7a1f30 b83c48 f07a72", weight=1.4); mat("breakW", "f4ffff", "emit", 3.4); mat("breakC", "4fd8f0", "emit", 2.)
mat("suit", "05080f 0e1722 1a2a38 2f4a5a 7ba3ad", rim="4fb0bc", cuts=(.18, .40, .68, .98)); alias("suitL", "suit", 1.5, cuts=(-.5, .1, .9, 1.4)); mat("pin", "0a111b 1a2c3b 2b4557 4a6c7d 9cc4cc", weight=1.15, cuts=(.18, .40, .68, .98)); mat("satin", "0a111b 1a2a38 35566a 6f9eac d4f0f0", "metal", 1.3); mat("vest", "0a2028 154049 23707a 48a5a8 a8e4dc", rim="4fb0bc"); mat("shirt", "4a5a64 8fa3a8 cfdcda f2f8f2 ffffff", weight=1.6)
mat("hair", "232c38 4d5c6b 8b9dab c9d6da ffffff", rim="8fe0e0", cuts=(.16, .36, .62, .90)); alias("hairD", "hair", 1.3, cuts=(.42, .80, 1.3, 2)); mat("visorM", "02060b 06121a 0c2029 1c4a56 9fe4e8", "glass", cuts=(.34, .60, 1.2, 1.5))
for i, (c, d) in enumerate(zip(ROUTES, ("8a1c30", "a86a1c", "523c94", "a8481a", "1f7f80", "962a60"))): mat(f"tip{i}", f"{d} {d} {c} {c} ffffff", weight=2.6, cuts=(-1, .3, .4, 1.4))
stripe = lambda p, w=.42: lambda g: np.abs(((g.t - g.T / 2) % p) - p / 2) < w

def sheets(w=10., h=13., seed=1):
    """A wall of typed pages, some of their lines blacked out."""
    r = np.random.default_rng(seed).random((60, 60, 8)); cell = lambda g: (np.floor(g.s / h).astype(int) % 60, np.floor((g.t - g.T / 2) / w + 30).astype(int) % 60); at = lambda g: (g.s % h, (g.t - g.T / 2) % w)
    line = lambda g: np.clip((at(g)[0] / 2.7).astype(int), 0, 7)
    def typed(g): i, j = cell(g); y, x = at(g); n = line(g); return (n > 0) & (n < 5) & (y % 2.7 < 1.15) & (x > 1.7) & (x < 3.5 + 5.6 * r[i, j, n])
    def barred(g): i, j = cell(g); y, x = at(g); n = line(g); return (n > 0) & (n < 5) & (y % 2.7 < 1.95) & (x > 1.5) & (x < 8.7) & (r[j, i, n] > .77)
    def border(g): y, x = at(g); return (x < .95) | (y < .95)
    return ["page", (typed, "type"), (barred, "bar"), (border, "pageE")]

def ragged(w, h, seed, deep):
    """Whole pages missing along the outer edges, and more of them the further out."""
    r = np.random.default_rng(seed).random((60, 60))
    def f(g):
        i, j = np.floor(g.s / h).astype(int), np.floor((g.t - g.T / 2) / w + 30).astype(int); cy, cx = (i + .5) * h, (j - 30 + .5) * w + g.T / 2; out = np.minimum(g.S - cy, np.minimum(cx, g.T - cx) * 1.1 + 40 * np.clip(.38 - cy / g.S, 0, 1)) / deep; return np.where(out > r[i % 60, j % 60] * .95, 5., -1.)
    return f

def scene():
    S = Scene(300, 224, 150, 200); S.sun = (560, 2.4, 190)
    b = Body((0, 79, 0), (0, 0, 0), (0, 2, 0), (0, 6, 0), (-5.4, 80, 24), (5.2, 73, 24), (-21, 13, 7), (21, 13, 7), elbow_r=(-1, .1, -.6), elbow_l=(1, .1, -.6), lift_r=(0, 3.4, 0), lift_l=(0, 3.4, 0), scale=1.15, shoulder=20.6); T = b.torso(rx=(5., 7.2, 6., 10.4, 8.4, 4.4), rz=(7., 9.6, 8.4, 15.8, 16.6, 6.2), more=.5); c, h, wu, H = b.chest, b.hips, b.chest.u, b.head
    S.add(T, "cloth", (-1, 2)); neck(S, b, "ink", 5.2)
    for q, sg in (("r", -1), ("l", 1)): combat(S, V(b.an[q][0], 0, b.an[q][2]), unit(V(.52 * sg, 0, .85)))
    # --- The records, spread out behind him and torn at the edges.
    def train(wide, top, low, z, seed, w, h_, deep, lift, wind):
        cols = []
        for k in np.linspace(-1, 1, 23):
            a = abs(k); sg = np.sign(k); cols.append([V(k * 38, top + 3 - 5 * a, -5 - z), V(k * max(wide * .42, 45), top - 27 + 7 * a, -13 - z + 3 * a), V(k * wide * .70, lerp(top, low, .62) + (lift + wind * sg) * .5 * a ** 2, -19 - z + 6 * a), V(k * wide, low + (lift + wind * sg) * a ** 1.6, -21 - z + 13 * a)])
        S.add(cloth(cols), sheets(w, h_, seed), disp=folds(5, 3.4, .25, 1.4, .0, .15), cut=ragged(w, h_, seed, deep), back=sheets(w, h_, seed), step=.4)
    train(108, 119, 12, 9, 5, 11., 14., 30., 17, 9); train(76, 117, 5, 1, 9, 10., 13., 17., 14, 5)
    # --- Trousers with a crease, down over the boots.
    SIDE = {"r": .20, "l": .80}
    for q in "rl":
        S.add(b.thigh(q, r=(9.6, 10.2, 8.8, 7.2, 6.6)), ["suit", (stripe(5.6), "pin"), (lambda g: np.abs(g.V - SIDE[q]) * g.T < 1.5, "satin")], (-1, 1), disp=wrinkles(.98, .6)); S.add(b.shin(q, r=(6.6, 7.6, 7.2, 6.8, 7.1), off=(0, -1., -.7, 0, .3)), ["suit", (stripe(5.6), "pin"), (lambda g: np.abs(g.V - SIDE[q]) * g.T < 1.5, "satin")], (-.6, 1.02), disp=plus(wrinkles(.95, .8, 3), wrinkles(.03, .6)), back="ink")
    # --- Shirt, tie and waistcoat.
    on = lambda u, x, off: (lambda f, n: f + n * off)(T.fn(np.array([[u]]), np.array([[x / 98.]]))[0, 0], T.normal(np.array([[u]]), np.array([[x / 98.]]))[0, 0])
    S.add(T, "shirt", (.55, 1.0), (-.14, .14), off=.9)
    S.add(T, ["vest", (diamonds(3.4, .16), "coatL"), (edge(1., "cut"), "goldt")], (.20, .90), (-.17, .17), off=1.7, cut=lambda g: np.minimum(np.abs(g.t - g.T / 2) - np.clip((g.U - .66) * 27, -1, 9), (g.U - .235) * 60 - 5 + np.abs(np.abs(g.t - g.T / 2) - 4) * 1.))
    for u in (.40, .50, .60): [S.dot(on(u, x, 2.4), "goldt", 1.05, .6) for x in (-3.4, 3.4)]
    S.add(ribbon([c(8.2, 1.2), on(.90, 0, 2.6), on(.78, 0, 3.4), on(.62, 0, 3.2)], [(0, 3.2), (.12, 3.), (.7, 5.6), (1, 4.6)]), "bar"); S.plate(Frame(c(8.6, .4), c.f, c.u), [(-2.5, 1.7), (2.5, 1.7), (1.5, -2), (-1.5, -2)], "bar", 1., .7); S.plate(Frame(on(.76, 0, 4.4), c.f, c.u), [(-3.6, -.7), (3.6, -.7), (3.6, .7), (-3.6, .7)], "goldt", .5, .3)
    # --- Jacket: one button, open below it.
    gap = lambda u: np.where(u > .44, (u - .44) / .52 * 8.4, (.44 - u) * 17); front = lambda g: np.minimum(g.V % 1, 1 - g.V % 1) * g.T
    S.add(T, ["suit", (stripe(5.6), "pin"), (lambda g: np.abs(front(g) - 21) < .5, "suitL")], (.24, .985), (0, 1), off=2.9, cut=lambda g: front(g) - gap(g.U), disp=plus(wrinkles(.12, .45, 3), lambda g: .8 * (1 - g.u) ** 2), back="ink")
    def ring(t, y, f, q, d): a = t * 2 * math.pi; return h(math.cos(a) * f, y, math.sin(a) * q) + V(*d)
    cols = [[ring(lerp(.955, .045, k), 10, 11., 14.4, (0, 0, 0)), ring(lerp(.945, .055, k), 0, 13., 16.4, (0, 0, 0)), ring(lerp(.915, .085, k), -13, 15.4, 19., (0, 0, 0))] for k in np.linspace(0, 1, 21)]; S.add(cloth(cols), ["suit", (stripe(5.6), "pin"), (edge(1., "low", "left", "right"), "satin")], disp=folds(5, .8, .2), back="ink")
    for sg in (-1, 1):
        S.add(cloth([[on(u, sg * (float(gap(u)) + w), 3.7 + .5 * (i == 1)) for u, w in zip((.46, .58, .70, .80, .87, .96), ws)] for i, ws in enumerate(((0, 0, 0, 0, 0, 0), (.4, 2.4, 3.8, 5.2, 4., 1.8), (.8, 4.4, 7.4, 11.4, 7., 3.4)))][::sg]), ["satin", (edge(.8), "goldt")], back="ink", cast=False)
    for u, x in ((.47, 5.2), (.56, 8.6), (.36, 6.4)): [S.dot(on(u, x * sg, 3.6), "goldt", 1.35, .8) for sg in (-1, 1)]
    for sg in (-1, 1): S.plate(Frame(on(.29, 13.5 * sg, 4.4), c.f + c.s * sg * -.5, c.u), [(-4.4, -1.6), (4.4, -1.6), (4.4, 1.4), (-4.4, 1.4)], ["suitL", (edge_plate(.7), "goldt")], .5, .3)
    # A folded card in the pocket.
    fr = Frame(on(.72, 17.5, 4.), T.normal(np.array([[.72]]), np.array([[17.5 / 98]]))[0, 0], c.u); S.plate(fr, [(-3.6, -.6), (3.6, -.6), (3.6, 3.), (.6, 4.2), (-3.6, 2.6)], ["page", (lambda g: (g.Y > 1.1) & (g.Y < 2.3) & (np.abs(g.X) < 2.3), "bar")], .4, .3); S.plate(Frame(fr(.2, -1.1), fr.f, fr.u), [(-4.4, -.6), (4.4, -.6), (4.4, .6), (-4.4, .6)], "satin", .5, .3)
    # --- Sleeves, white cuffs, gold links. Taken in at the elbows, so the arms fill them.
    for q in "rl":
        u, f = b.upper(q, r=(8.4, 8.9, 7.2, 5.1)), b.fore(q, r=(5.1, 6.7, 6.1, 4.9)); S.add(u, ["suit", (stripe(5.6), "pin")], (-1, 1.1), off=.9, disp=wrinkles(.95, .8, 3)); S.add(u, ["satin", (edge(.8, "top", "low"), "goldt")], (.56, .74), off=1.7); S.add(f, ["suit", (stripe(5.6), "pin"), (inner(1., 1.7, "low"), "satin"), (lambda g: (np.abs(g.V % 1 - (.30 if q == "r" else .70)) * g.T < .9) & (g.S - g.s > 2.4) & (g.S - g.s < 10) & (g.s % 2.6 < 1.5), "goldt")], (-.3, .80), off=.9, disp=wrinkles(.1, .8, 3), back="ink"); S.add(f, ["shirt", (lambda g: np.hypot(g.s - 1.8, (g.V % 1 - .5) * g.T) < 1.2, "goldt")], (.80, .91), off=.7, back="ink"); S.add(b.fore(q, r=(3.8, 4.2, 4.2, 4.)), "glove", (.7, 1.06), off=.3)
    # --- The stamp: a turned handle, a long shaft, and the block that says no.
    X = V(0, 0, 24); P = lambda y: X + V(0, y, 0)
    S.add(loft([P(13), P(72)], 2.1, front=(0, 0, 1)), ["wood", (lambda g: (g.s % 17.5) < 1.4, "goldt")], (0, 1))
    for y, r in ((14.5, 3.6), (30, 2.7), (66, 3.)): S.add(loft([P(y - 1.6), P(y + 1.6)], [r, r * 1.16, r], front=(0, 0, 1)), "gold", (-1, 2))
    S.add(loft([P(70), P(73), P(76), P(79)], [2.4, 3.2, 4.2, 3.], front=(0, 0, 1)), "gold", (-1, 2))
    sq = lambda y0, y1, w0, w1, d, m, **k: S.add(loft([P(y0), P(y1)], [d, d], [w0, w1], front=(0, 0, 1), power=9.), m, (0, 1), **k)
    sq(5, 12.6, 11.6, 9.4, 7., ["wood", (edge(1., "top"), "goldt"), (edge(1., "low"), "goldt")]); sq(2.2, 5, 12.4, 12.4, 7.8, "goldt"); sq(0, 2.2, 11.6, 11.6, 7.2, "rubber"); S.plate(Frame(P(12.6), V(0, 1, 0), V(0, 0, -1)), [(-9.4, -7), (9.4, -7), (9.4, 7), (-9.4, 7)], "wood", .5, .5)
    S.plate(Frame(P(8.6) + V(0, 0, 7.6), V(0, .06, 1), V(0, 1, 0)), [(-6.6, -2.2), (6.6, -2.2), (6.6, 2.2), (-6.6, 2.2)], ["goldt", (lambda g: g.d > .8, "bar")], .6, .5)
    hand(S, b.wr["l"], V(-.80, -.05, .42), (-.2, -.5, -.8), "glove", curl=(48, 54, 58, 62), spread=4, side=-1, thumb=14, k=1.32, back="glove"); hand(S, b.wr["r"], V(.82, .02, .46), (.1, -.85, -.5), "glove", curl=(40, 46, 52, 58), spread=5, thumb=14, k=1.34, back="glove")
    # --- Drawers for shoulders: a label, a brass pull, and more paper than they can hold.
    r = np.random.default_rng(12)
    for sg in (-1, 1):
        o = V(sg * 33, 122, 1.5); fr = Frame(o, V(sg * .26, .02, 1), V(sg * .16, 1, 0)); w, hh, d = 9.4, 5.8, 9.5
        n = 5; own = (0, 4, 1, 2, 3) if sg > 0 else (None, None, 5, None, None)
        for i in range(n):  # Files standing up out of it
            x = lerp(-w + 1.6, w - 1.6, i / (n - 1)) * -sg; tall = (8., 9.6, 8.6, 10.2, 8.4)[i]; tab = own[i]; q = Frame(fr(lerp(-4, 4, (i * 3 % n) / (n - 1)), hh - 1, x), fr.f, fr.u + fr.s * r.uniform(-.05, .05)); S.plate(q, [(-2.1, -1), (2.1, -1), (2.1, tall), (-2.1, tall)], "page" if tab is None else ["page", (lambda g, t=tall: g.Y > t - 6.4, f"tip{tab}")], .35, .3)
        box_ = loft([fr(0, -hh), fr(0, hh)], d, w, front=fr.f, up=1, power=8.); S.add(box_, ["drawer", (edge(1., "top", "low"), "goldt")], (0, 1), back="bar"); S.plate(Frame(fr(0, -hh), -fr.u, fr.f), [(-w + 1, -d + 1), (w - 1, -d + 1), (w - 1, d - 1), (-w + 1, d - 1)], "drawer", .3, .3); S.plate(Frame(fr(0, hh - .4), fr.u, -fr.f), [(-w, -d), (w, -d), (w, d), (-w, d)], "bar", .3, .3)
        face = Frame(fr(d + .3), fr.f, fr.u); S.plate(face, [(-w + .6, -hh + 1), (w - .6, -hh + 1), (w - .6, hh - 1), (-w + .6, hh - 1)], ["drawer", (lambda g: g.d < 1., "drawerL")], .9, .8)
        S.plate(Frame(face(1.1, 1.5), fr.f, fr.u), [(-4.4, -1.7), (4.4, -1.7), (4.4, 1.7), (-4.4, 1.7)], ["goldt", (lambda g: g.d > .75, "label"), (lambda g: (np.abs(g.Y) < .5) & (np.abs(g.X) < 2.4), "bar")], .5, .4); S.tube([face(1., -1.8, -3), face(2.6, -2.9, -1.8), face(2.6, -2.9, 1.8), face(1., -1.8, 3)], .75, "goldt")
    # --- A stiff collar, and the chain that holds the cape.
    S.add(loft([c(-.6, -1), c(-.8, 5.4)], [7.2, 7.4], [7.8, 7.8], front=c.f, up=1), "shirt", (0, 1), (.07, .93), back="ink")
    for sg in (-1, 1): S.plate(Frame(c(6.6, 3., 3.6 * sg), c.f + c.s * sg * .4, c.u), [(-2.6 * sg, 1.8), (2.8 * sg, 2.), (1.6 * sg, -3.4)], "shirt", .6, .4)
    # --- Head: silver hair combed back, and a visor for a face, like the others have.
    S.add(ball(H, 8., 8.8, 7.6), "ink"); S.add(ball(Frame(H(.2, -1), H.f, H.u), 9.6, 9.6, 8.4), ["visorM", (edge(.9, "cut"), "satin")], (.06, .95), (-.33, .33), cut=lambda g: g.x - 1.2)
    def combed(x, y, z): t = np.clip((y + 1) / 10, 0, 1); return x - 1.6 * t, y + 1.8 * t * np.clip((x + 9) / 14, 0, 1), z * (1 + .05 * t)
    S.add(ball(H, 10.4, 12.4, 10., combed), ["hair", (lambda g: (np.abs((g.z + .22 * (g.y - 5) + 20) % 3.4 - 1.7) < .5) & (g.y > 3), "hairD"), (lambda g: (np.abs(g.z) > 6.8) & (g.y < 4), "hairD")], (0, .86), cut=lambda g: np.maximum(1.6 - g.x, g.y - 4.8 + .6 * np.maximum(0, 2.2 - np.abs(g.z - .6))), back="ink")
    for i, x in enumerate((-7.4, -4.4, -1.2, 2., 5., 7.8)):  # Locks, combed up and over to his left
        o = H(6.2 - abs(x) * .45, 5.6 + .2 * (i % 2), -x); top = H(3.6 - abs(x) * .3, 13.4 - abs(x) * .45 + (i % 2), -x * 1.05 - 1.8); S.add(loft([o, lerp(o, top, .55) + H.f * 1.8, top, H(-4, 13.6 - abs(x) * .4, -x * 1.1 - 4.5)], [1.5, 2.3, 2., .3]), ["hair", (seam(.12, .4), "hairD")], (-1, 1.5))
    for sg in (-1, 1):
        E = Frame(H(-.4, -1.2, 9.2 * sg), H.s * sg + H.f * .4, H.u); S.plate(E, [(3.5 * math.cos(a), 4.4 * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 17)[:-1]], ["gold", (lambda g: np.hypot(g.X, g.Y * .84) < 2.1, "leather")], 2.2, 1.3)
    S.tube([H(3., -4.6, 9.4), H(6.6, -9.2, 7.), H(9.4, -10.2, 3.)], .6, "goldt"); S.dot(H(9.8, -10.2, 2.6), "gold", 1.2, .5)
    # --- The headset: a thin band over the hair and one aerial, as on his picture in the radio.
    S.add(ball(Frame(H(-2), H.f, H.u), 11, 13.6, 10.4), "gold", (0, .5), cut=lambda g: .8 - np.abs(g.x + 1.2)); E = H(-1, 1.5, -10.4); S.tube([E, E + V(1.2, 9, 0), E + V(2.6, 19, 0)], [.95, .7, .5], "dark"); S.dot(E + V(2.7, 20, 0), "led", 1.1)
    def line_(im):
        """The first broken line, level. The break is far to one side, or it would look like a pair of eyes."""
        y, x = np.nonzero(S.M == NAMES["visorM"]); row = int(round(y.min() * .56 + y.max() * .44)); xs = x[y == row]; a, z = xs.min(), xs.max()
        for q in range(a, z + 1):
            t = (q - a) / (z - a)
            if .72 < t < .86: continue
            for k, col in ((0, "f4ffff"), (1, "4fd8f0")): im[row + k, q, :3] = rgb(col)
    S.after.append(line_); return S, "4c5963"
