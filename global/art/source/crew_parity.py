"""Parity, shattered: they stopped holding the pieces together, and the pieces stayed."""
from wardrobe import *

mat("shell", "323d66 7482ad b3c0dc e9effa ffffff", rim="ffd878", cuts=(.17, .38, .60, .93)); alias("shellL", "shell", 1.5, cuts=(.6, 1.2, 2, 2)); mat("teal", "041a26 093945 0f6670 229a9a 7fe6d8", rim="8ff5e4"); alias("tealT", "teal", 2., cuts=(-1, -1, .4, .8)); mat("tealD", "04141f 082f3d 0f5a68 1c8a90 40c4bd"); mat("cape", "062b38 0c4a57 137682 27a5a2 8aeadb", rim="8ff5e4", cuts=(.05, .20, .46, .90)); mat("mend", "e2a336", "emit", 1.7); mat("sign", "c97f1e", "emit", 2.6); mat("mendW", "fff3b8", "emit", 2.4); mat("core1", "ffd35a", "emit", 1.5); mat("core2", "fff6cf", "emit", 1.8); mat("under", "0a0c1c 161a33 272d52 414a7c 7480b4", rim="d09a3c")

RING = 31  # How far out the ring floats. closeups.py pulls it in, and leaves the splinters away.

def scene():
    S = Scene(236, 180, 116, 166); R = np.random.default_rng(11)
    b = Body((2, 54, 0), (52, 6, -2), (40, 6, 10), (58, 4, -6), (-43, 67, 24), (52, 87, 26), (-42, 9.5, -6), (34, 8, 12), elbow_r=(-.6, -.3, -1), elbow_l=(.1, -1, -.2), knee_r=(.5, -.4, .7), knee_l=(1, .5, .3), lift_l=(2, 0, 0), scale=1.03, shoulder=13.2); T = b.torso(); c, h, wu, H = b.chest, b.hips, b.chest.u, b.head
    def shard(p, r, m="shell", seed=0, line=True):
        if RING < 20: return
        q = np.random.default_rng(seed); a = np.sort(q.uniform(0, 2 * math.pi, 5)) if False else np.linspace(0, 2 * math.pi, 6)[:-1] + q.uniform(-.45, .45, 5); k = q.uniform(.55, 1.15, 5); fr = Frame(p, unit(V(q.uniform(-.7, .7), q.uniform(-.3, .8), 1)), unit(V(q.uniform(-1, 1), 1, 0))); S.plate(fr, [(math.cos(t) * r * w, math.sin(t) * r * w) for t, w in zip(a, k)], [m, (lambda g: g.Y < -r * .35, "mend")] if line and r > 2.6 else m, max(r * .3, .7), max(r * .35, .5))
    # --- The ring WARDEN hung on them, in pieces.
    C = Frame(H(-9, 3), unit(V(.35, .05, 1)), V(.10, 1, 0)); rad = RING
    def arc(a, z, m, dr=0, wide=2.6): t = np.radians(np.linspace(a, z, 9)); S.add(loft([C(0, math.sin(q) * (rad + dr), -math.cos(q) * (rad + dr)) for q in t], [wide * .55] * 9, [wide] * 9, front=C.f, power=3.), m, (-1, 2))
    rm = ["shell", (lambda g: (np.abs(g.V - .0) < .05), "shellL"), (lambda g: (g.U < .06) | (g.U > .94), "mend"), (lambda g: (g.s % 9) < .8, "shellL")]
    for a, z, d in ((8, 44, 1.5), (55, 104, 0), (116, 151, 2.5), (163, 214, 0), (226, 250, 3), (-46, -8, 2)): arc(a, z, rm, d)
    arc(55, 104, ["goldt", (lambda g: (g.s % 5) < 1.2, "shell")], -4.6, .9); arc(163, 214, ["goldt", (lambda g: (g.s % 5) < 1.2, "shell")], -4.6, .9)
    for i, (a, d, r) in enumerate(((50, 3, 2.6), (110, -1, 3.), (108, 6, 2.), (157, 4, 3.2), (220, 1, 2.8), (219, 8, 2.), (257, 0, 2.4), (2, 5, 2.6), (-2, -3, 1.9), (30, 9, 2.2), (85, 9, 2.4), (190, 9, 2.6))): t = math.radians(a); shard(C(0, math.sin(t) * (rad + d), -math.cos(t) * (rad + d)), r, seed=30 + i)
    # --- Cape, torn, behind one shoulder.
    # It drops from both shoulders, then the lunge drags it out behind: every fold runs from collar to hem.
    out = ["cape", (edge(1.2, "low", "cut", "left", "right"), "goldt"), (inner(2.8, 3.7, "low", "cut"), "tealT")]; ins = ["cape", (edge(1.2, "low", "cut", "left", "right"), "goldt"), (inner(2.8, 3.7, "low", "cut"), "tealT")]
    S.add(cloth([[c(-4, 4, 10), V(-24, 89, -6), V(-41, 78, -12), V(-58, 66, -14), V(-79, 62, -9)], [c(-7, 3, 6), V(-21, 80, -10), V(-37, 64, -16), V(-55, 50, -17), V(-76, 46, -12)], [c(-8, 2, 0), V(-15, 72, -13), V(-30, 52, -19), V(-48, 37, -19), V(-69, 32, -13)], [c(-7, 2, -7), V(-7, 66, -15), V(-20, 44, -21), V(-37, 27, -21), V(-58, 21, -15)], [c(-4, 2, -12), V(1, 62, -14), V(-9, 39, -20), V(-24, 20, -20), V(-44, 12, -14)]]), out, disp=folds(3, 4.4, .2, 1., .08), cut=torn(8, 3, 6), back=ins, step=.4, cast=False)
    # --- What is underneath: a dark suit and the light that holds it all.
    S.add(T, ["under", (lambda g: (np.abs(g.v - .02 - .012 * np.sin(g.s * .9)) * g.T < .9), "mendW"), (lambda g: (np.abs(np.abs((g.v + .5) % 1 - .5) * g.T - 5) < .45), "mend")], (-1, 2)); neck(S, b, "under", 3.6)
    for q in "rl":
        th, sh = b.thigh(q), b.shin(q); S.add(th, ["under", (lambda g: (np.abs(g.U - .94) < .05), "core1")], (-1, 2)); S.add(sh, ["under", (lambda g: (g.U > .40) & (g.U < .54), "core1"), (lambda g: (g.U > .44) & (g.U < .50), "core2")], (-1, 2))
        S.add(th, ["shell", (edge(.8), "mend"), (crack(3 if q == "r" else 4, 1), "mend"), (lambda g: np.abs(g.s - 4.5) < .45, "shellL")], (.10, .52), (-.36, .36), off=1.6, cut=lambda g: (g.S - g.s) - 5 * np.abs(((g.v * 2.5) % 1) * 2 - 1), disp=bulge(.5), back="under")
        S.add(th, ["shell", (edge(.8), "mend"), (crack(7, 1), "mend")], (.56, .88), (-.30, .34), off=1.5, cut=lambda g: g.s - 5 * (1 - np.abs(((g.v * 2.5) % 1) * 2 - 1)), back="under")
        kn = b.kn[q]; pf = b.pole["l" + q]; fr = Frame(kn + pf * 1.6, pf, b.hip[q] - b.an[q]); S.add(ball(fr, 5., 7., 5.6), ["shell", (edge(1., "cut"), "mend"), (lambda g: (np.abs(g.z) < .5) & (g.y > -4), "shellL"), (lambda g: np.hypot(g.z, g.y) < 1.4, "mendW")], (.04, .96), (-.27, .27), cut=lambda g: 7. - np.abs(g.y) - np.abs(g.z) * .7, back="under")
        S.add(sh, ["shell", (edge(.8), "mend"), (crack(5 if q == "r" else 6, 1), "mend")], (.12, .40), (-.36, .36), off=1.7, back="under"); S.add(sh, ["shell", (edge(.8), "mend"), (crack(9, 1), "mend"), (lambda g: (np.abs(g.v - .5) * g.T < .5), "shellL")], (.55, .93), (-.40, .40), off=1.6, cut=lambda g: g.s - 3.5 * np.abs(((g.v * 2) % 1) * 2 - 1), back="under")
        d, u, bn = {"r": (V(.62, -.75, .25), (.75, .62, .1), 34), "l": (V(.96, 0, .28), (0, 1, 0), 0)}[q]; boot(S, b.an[q], d, "shell", "tealD", up=u, bend=bn, detail=[(lambda g: np.abs(g.U - .62) < .035, "mend"), (lambda g: (g.U < .5) & (np.abs(g.V % 1 - .5) > .36), "under"), (lambda g: np.abs(g.U - .12) < .03, "mend"), (lambda g: g.U > .9, "goldt")])
    # --- Torso plates, drifting off the body.
    big = lambda m: b.torso(more=m)
    pl = lambda *x: ["shell"] + list(x) + [(edge(.8), "mend")]
    S.add(big(1.6), pl((crack(12, 1), "mend"), (lambda g: np.abs(g.s - g.S + 3.6) < .45, "shellL")), (.60, .955), (.035, .30), cut=lambda g: np.minimum(g.s - 6 * g.v, 9), back="under"); S.add(big(1.9), pl((crack(14, 1), "mend"), (lambda g: np.abs(g.s - g.S + 3.6) < .45, "shellL")), (.62, .955), (.70, .965), cut=lambda g: g.s - 5 * (1 - g.v), back="under"); S.add(big(1.6), pl((crack(15, 3), "mend")), (.58, .97), (.33, .67), back="under")
    for u0, u1, v0, v1, o_, sd in ((.47, .57, .05, .20, 2.2, 1), (.46, .56, .80, .95, 2.4, 2), (.36, .45, .02, .16, 2.4, 3), (.36, .45, .86, .985, 2., 4), (.40, .52, .23, .36, 2.6, 5)): S.add(big(o_), pl(), (u0, u1), (v0, v1), cut=lambda g, sd=sd: np.minimum(g.s - (g.v if sd % 2 else 1 - g.v) * 2.6, 9), back="under")
    S.add(big(2.), ["shell", (edge(.8), "mend"), (crack(17, 1), "mend"), (lambda g: np.abs(g.v - .5) * g.T < .5, "shellL")], (.14, .30), (-.26, .26), cut=lambda g: g.s - 7 * np.abs(g.v - .5) * 2 * (np.abs(g.v - .5) > .2) + 1.5, back="under")
    o = surface_frame(big(3.), .80, .015, wu); S.plate(o, [(0, 5), (3.4, 1), (2, -5), (0, -7), (-2, -5), (-3.4, 1)], ["goldt", (lambda g: g.d > 1.3, "tealT")], 1.2, 1.); [S.tube([o(.4, 1, 2.6 * sg), o(-1, 4, 8 * sg), o(-6, 7, 11 * sg)], .85, "goldt") for sg in (1, -1)]
    # Belt and hanging cloths.
    BT = big(2.8); S.add(T, ["tealD", (edge(.8, "top", "low"), "goldt"), (lambda g: diamonds(4., .24)(g), "tealT")], (.29, .355), off=2.5); o = surface_frame(BT, .32, .0, h.u); gem(S, Frame(o(.4), o.f, o.u), 2.7, "tealT", "gold", 1.8)
    S.add(cloth([[h(6, 3, 5.5), h(11, -11, 7), h(8, -26, 8) + V(-4, 0, 0), h(1, -39, 8) + V(-13, 2, 0)], [h(9, 3, 0), h(14, -11, 0), h(12, -28, 0) + V(-4, 0, 0), h(5, -45, 0) + V(-14, 3, 0)], [h(6, 3, -5.5), h(11, -11, -7), h(9, -26, -8) + V(-4, 0, 0), h(2, -39, -8) + V(-13, 3, 0)]]), ["teal", (edge(1.1, "low", "cut", "left", "right"), "goldt"), (lambda g: (np.abs(g.v - .5) * g.T < .6), "goldt"), (lambda g: diamonds(6, .24)(g) & (g.S - g.s > 6), "shell")], disp=folds(1.5, 1.2, .2), cut=tail(8), back="tealD")
    # --- Arms: one is whole, one is only light and what floats round it.
    for q in "rl":
        u, f = b.upper(q), b.fore(q); S.add(u, "under", (-1, 2))
        for at, rr in ((.44, 6.2), (.10, 7.8)):
            sf = b.limb("upper", q); fr = Frame(b.on("upper", q, at) + V(0, 1, 1), unit(V(-.3, .7, .65) if q == "r" else V(.3, .72, .62)), sf.u); S.add(ball(fr, rr, rr, rr), ["shell", (edge(1., "cut"), "mend"), (lambda g, rr=rr: crack(22 + int(rr), 2, .5)(g), "mend"), (lambda g, rr=rr: np.abs(g.y + rr * .32) < .45, "shellL")], (.04, .96), (-.27, .27), cut=lambda g, rr=rr: np.minimum(rr * .74 + g.y - 2.2 * np.abs(((g.z / rr + 1) * 1.5 % 1) * 2 - 1), g.x - .8), back="under")
    f = b.fore("r"); S.add(f, "under", (-1, 2)); S.add(f, ["shell", (edge(.8), "mend"), (crack(31, 1), "mend")], (.06, .46), (-.38, .38), off=1.6, back="under"); S.add(f, ["shell", (edge(.8), "mend"), (crack(33, 1), "mend"), (lambda g: (np.abs(g.v - .5) * g.T < .5), "shellL")], (.52, 1.0), (-.40, .40), off=1.5, cut=lambda g: g.s - 3 * np.abs(((g.v * 2) % 1) * 2 - 1), back="under"); S.add(b.upper("r"), ["shell", (edge(.8), "mend")], (.62, .92), (-.3, .3), off=1.2, back="under"); S.add(b.upper("l"), ["shell", (edge(.8), "mend")], (.62, .88), (0, 1), off=1.2, back="under")
    hand(S, b.wr["r"], b.wr["r"] - b.el["r"] + V(-3, -4, 4), (.4, -.7, .7), "shell", curl=(8, 16, 30, 40), spread=13, thumb=46, k=1.06, back="shell", tips="goldt")
    e, w = b.el["l"], b.wr["l"]; S.add(loft([e, lerp(e, w, .3) + V(0, 1, 0), lerp(e, w, .65) + V(0, -.6, 0), w], [2.4, 1.9, 1.6, 1.9]), ["core1", (lambda g: np.abs(g.V - .05) < .22, "core2")], (-1, 2), cast=False)
    fo = b.limb("fore", "l"); L = np.linalg.norm(w - e)
    for i, (at, v, r) in enumerate(((.10, .30, 5.), (.12, .95, 4.8), (.14, .62, 4.4), (.46, .12, 4.6), (.50, .55, 4.4), (.52, .86, 4.), (.84, .30, 4.2), (.86, .92, 4.), (.86, .62, 3.6))):
        t = v * 2 * math.pi; n = fo.f * math.cos(t) + fo.s * math.sin(t); fr = Frame(lerp(e, w, at) + n * (4.6 - at * .6 + (i % 3) * .5), n, fo.u); q = np.random.default_rng(60 + i); a = np.linspace(0, 2 * math.pi, 6)[:-1] + q.uniform(-.35, .35, 5); S.plate(fr, [(math.cos(x) * r * .72 * k, math.sin(x) * r * k) for x, k in zip(a, q.uniform(.75, 1.05, 5))], "shell", .8, .8, bend=.06)
    hand(S, w, w - e + V(3, 6, 4), (-.2, .8, .5), "shell", curl=(4, 10, 20, 30), spread=15, side=-1, thumb=50, k=1.12, back="shell", tips="mendW")
    for i, p in enumerate(((66, 101, 28), (72, 93, 24), (63, 113, 26), (76, 108, 22), (57, 107, 34), (84, 101, 18), (80, 118, 20), (70, 122, 24))): shard(V(*p), 3.4 - i * .25, seed=80 + i)
    # --- Head: a smooth porcelain face with a corner gone.
    lost = lambda g: np.minimum(1.6, 9.) * 0 + (np.maximum.reduce([g.x + .2 + 1.4 * np.sin(g.y * 1.5), -g.z + 1.8 + 1.2 * np.sin(g.x * 1.7), 1.8 - g.y + 1.2 * np.sin(g.z * 1.6)]))
    S.add(ball(H, 8.4, 9.4, 8.), ["under", (lambda g: np.hypot(np.hypot(g.x + 4.6, g.y - 5.4), g.z - 5.2) < 3.6, "core1"), (lambda g: np.hypot(np.hypot(g.x + 4.6, g.y - 5.4), g.z - 5.2) < 2., "core2")])
    S.add(ball(H, 9.4, 10.4, 8.9, lambda x, y, z: (x * (1 + .04 * np.clip(-y, 0, 9) / 9), y - .5 * (x > 0) * np.clip(-y, 0, 9) / 9, z * (1 - .10 * np.clip(-y, 0, 10) / 10))), ["shell", (mark(H.o, (8., 5.6), (2.4, -6.4), .85), "sign"), (lambda g: (np.abs(g.y - 6.4 + np.abs(((g.V * 9) % 1) - .5) * 2.4) < .45) & (g.x > -4), "mend"), (lambda g: (np.abs(g.x + 1.6 - .8 * np.sin(g.y * 1.4)) < .45) & (g.y < 3.4) & (g.z > 0), "mend"), (edge(1., "cut"), "mend")], (0, .97), cut=lost, back="under")
    for i, p in enumerate((H(-8, 9.5, 6), H(-12, 7.5, 7), H(-10, 13, 4), H(-15, 11.5, 5))): shard(p, 3. - i * .3, seed=100 + i)
    S.add(loft([c(-.3, -3), c(-.6, 1.6), c(-1.4, 5.2)], [6., 6.4, 7.6], [7., 6.8, 7.8], front=c.f, up=1), ["shell", (edge(1., "cut", "left", "right"), "mend")], (0, 1), (.14, .86), cut=lambda g: (g.S - g.s) - 3 * np.abs(((g.v * 3) % 1) * 2 - 1), back="tealD")
    for i in range(16): t = R.uniform(0, 6.28); d = R.uniform(30, 74); p = V(6 + math.cos(t) * d, 84 + math.sin(t) * d * .72, 10); (S.pixels([p], "ffd878" if i % 3 else "fff6cf") if p[1] > 8 else None)
    return S, "56676e"
