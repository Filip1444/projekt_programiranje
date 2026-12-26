"""Vesper, the courier: at full stretch, with the parcel already half gone."""
from wardrobe import *

mat("bone", "43384f 8d7b86 cdbdb4 f4eadb fffdf6"); alias("boneL", "bone", 1.5, cuts=(.5, 1.2, 2, 2)); mat("red", "3e0820 7e1230 bd1f3a ee4440 ff9a74", rim="ff5a6a"); alias("redT", "red", 2.3); mat("lining", "2c0618 5c0c26 9a1a30 cf3440 ff7a62"); mat("visor", "040716 0b1636 142e62 2a60a6 7cc4f0", "glass", cuts=(.34, .62, 1.3, 1.5))

def scene():
    S = Scene(236, 172, 126, 158)
    b = Body((2, 49, 0), (66, 10, 4), (44, 32, 6), (56, -2, -6), (-31, 55, 26), (48, 94, 24), (37, 8, 14), (-48, 7.4, -10), elbow_r=(-1, .35, -.5), elbow_l=(0, -1, .1), knee_r=(1, .3, .35), knee_l=(.4, -.5, .8), lift_l=(2, 1, 0))
    T = b.torso()
    # --- Behind: scarf tails and coat tails, thrown back by the run.
    n = b.chest(-4, 1)
    band = lambda c: [(lambda g: (g.S - g.s > 15) & (g.S - g.s < 17.4), c), (lambda g: (g.S - g.s > 11) & (g.S - g.s < 12.6), c), (lambda g: (g.S - g.s < 8.6) & (g.t % 2.9 < 1.5), c)]
    tailm = ["red", (lambda g: (np.abs(g.v - .33) * g.T < .5) & (g.u > .12) & (g.S - g.s > 21), "lining"), (edge(1.0, "left", "right"), "redT")] + band("cream"); under = ["lining", (edge(1.0, "left", "right"), "redT")] + band("cream")
    S.add(ribbon([n, n + V(-13, 11, -6), n + V(-29, 12, -14), n + V(-45, 3, -14), n + V(-62, 1, -6), n + V(-76, 12, 0), n + V(-84, 27, -4), n + V(-98, 33, -8), n + V(-112, 27, -10)], [6, 10, 13, 13, 13, 13, 12.5, 12, 11], [10, -15, 20, 75, 150, 200, 262, 335, 372]), tailm, cut=fork(6), back=under)
    S.add(ribbon([n + V(0, -2, 3), n + V(-14, -1, 6), n + V(-28, -9, 10), n + V(-44, -8, 10), n + V(-58, -17, 6), n + V(-73, -14, 2), n + V(-86, -22, 0)], [6, 10, 12, 12, 12, 11.5, 11], [-15, 20, 60, 110, 175, 205, 180]), tailm, cut=fork(6), back=under)
    w = b.waist; h = b.hips
    tailm = ["bone", (edge(1.2), "redT"), (inner(2.6, 3.7, "low", "cut"), "redT"), (glyphs(5.2, 3, 5), "red"), (seam(.5), "boneL")]
    S.add(cloth([[h(-6, 6, -8), w + V(-20, -3, -16), w + V(-36, 0, -20), w + V(-54, -4, -14)], [h(-8, 6, -3), w + V(-22, -8, -8), w + V(-38, -8, -8), w + V(-58, -12, -6)], [h(-8, 6, 2), w + V(-20, -14, 0), w + V(-36, -17, 2), w + V(-52, -24, 4)]]), tailm, disp=folds(1.6, 2.2, .1), cut=hem(1, 9, .5), back="lining")
    S.add(cloth([[h(-8, 6, 2), w + V(-17, -15, 8), w + V(-29, -21, 12), w + V(-44, -28, 14)], [h(-5, 6, 7), w + V(-12, -20, 14), w + V(-21, -29, 18), w + V(-32, -40, 18)], [h(0, 6, 9.4), w + V(-4, -20, 17), w + V(-8, -30, 21), w + V(-16, -42, 20)]]), tailm, disp=folds(1.7, 2., .55), cut=hem(1, 9, .5), back="lining")
    # --- Body suit.
    S.add(T, ["navy", (lambda g: (np.abs(g.V - .16) * g.T < .55) | (np.abs(g.V - .84) * g.T < .55), "cy2")], (-1, 2)); neck(S, b, "ink")
    for q in "lr":
        S.add(b.thigh(q), ["navy", (seam(.25, .6), "cy2")], (-1, 2), disp=wrinkles(.12, .5)); S.add(b.shin(q), "navy", (-1, 2))
        # Shorts over the suit, with a slashed hem.
        S.add(b.thigh(q), ["bone", (edge(1.2, "low", "cut"), "redT"), (seam(.25), "boneL"), (seam(.62), "boneL")], (.0, .46), off=1.1, cut=hem(2, 4, .25), disp=plus(folds(4, .5, .2), wrinkles(.2, .5)), back="lining")
        S.add(b.thigh(q), ["leather", (edge(.8, "top", "low"), "gold")], (.60, .69), off=.9)
        buckle(S, surface_frame(b.thigh(q, r=(8.4, 8.3, 7.2, 6., 5.5)), .645, .2), 1.7, 1.9)
        # Knee cap and a shin guard, plated in two pieces.
        kn = b.kn[q]; fr = Frame(kn + b.pole["l" + q] * 1.6, b.pole["l" + q], b.hip[q] - b.an[q]); S.add(ball(fr, 4.6, 5.4, 4.9), ["bone", (edge(1.1, "cut"), "redT"), (seg((0, 3), (0, -3), .6), "red")], (.08, .9), (-.25, .25), cut=lambda g: 5.4 - np.abs(g.y) * 1.0 - np.abs(g.z) * .35, back="lining")
        g1 = b.shin(q); S.add(g1, ["bone", (edge(1.1), "redT"), (lambda g: (np.abs(g.v - .5) * g.T < .7) & (g.u > .2) & (g.u < .82) & ~((g.u > .46) & (g.u < .56)), "cy")], (.2, .84), (-.27, .27), off=1.3, cut=lambda g: g.s * 1.1 - 5.5 * (1 - np.minimum(1, np.abs(g.v - .5) * 2.4)) * 0 - 3 * np.abs(g.v - .5) * 2, back="ink"); S.add(g1, ["leather", (edge(.6, "top", "low"), "ink")], (.32, .39), (.2, .8), off=.7); S.add(g1, ["leather", (edge(.6, "top", "low"), "ink")], (.62, .69), (.2, .8), off=.6)
        S.add(g1, ["red", (rows(1.9, .7), "lining")], (.84, 1.04), off=.9)
    dr, dl = V(1, 0, .30), V(.80, -.58, .12)
    shoe = lambda lace: [(lambda g: g.U > .80, "red"), (lambda g: (g.U < .2), "red"), (lambda g: (np.abs(g.V - .5) < .5) & (g.U > .34) & (g.U < .70) & (np.minimum(g.V % 1, 1 - g.V % 1) < .13) & ((g.s % 2.2) < 1.), "redT"), (lambda g: (np.minimum(np.abs(g.V % 1 - .25), np.abs(g.V % 1 - .75)) < .07) & (g.U > .34) & (g.U < .62), "navy"), (lambda g: (np.abs(g.V % 1 - .5) < .2) & (g.U < .1) & (g.U > -.3), "cy")]
    boot(S, b.an["r"], dr, "bone", "red", detail=shoe(0)); boot(S, b.an["l"], dl, "bone", "red", up=(.58, .80, 0), bend=40, detail=shoe(0))
    # --- Belts.
    S.add(T, ["leather", (edge(.7, "top", "low"), "gold")], (.27, .345), off=1.9); S.add(T, ["ink", (edge(.6, "top", "low"), "steel")], (.18, .235), off=2.2, disp=lambda g: .4 * np.sin(g.V * 6.28))
    big_t = b.torso(more=2.4); f = surface_frame(big_t, .31, .02, b.waist - b.hips.o); S.plate(f, [(-3.4, 0), (-1.7, 2.9), (1.7, 2.9), (3.4, 0), (1.7, -2.9), (-1.7, -2.9)], ["gold", (lambda g: g.d > 1.3, "red")], 1.1, .9)
    for v, k in ((.13, 1.), (.22, 1.), (.31, .9), (.87, 1.)): fr = surface_frame(big_t, .26, v, b.waist - b.hips.o); fr.o = fr.o + fr.f * 1.; box(S, fr, 2.3 * k, 2.8 * k, 1.8, ["navy", (lambda g: g.Y > .6, "leather"), (lambda g: (np.abs(g.X) < .7) & (np.abs(g.Y - .3) < .8), "goldt")])
    # The letters they never delivered, on the hip.
    fr = Frame(b.on("thigh", "r", .33, 2, 9.2), b.limb("thigh", "r").s + V(0, 0, .6), b.hip["r"] - b.kn["r"]); [box(S, Frame(fr(i * .1, 5 + (i % 2) * 1.3, (i - 1) * 2.1), fr.f, fr.u + fr.s * (i - 1) * .16), 1.9, 3.4, .4, ["cream", (lambda g: g.Y > 2.2, m)]) for i, m in enumerate(("red", "cream", "navy"))]; box(S, Frame(fr(.6, 0), fr.f, fr.u), 4.6, 5., 1.7, ["leather", (lambda g: g.d < .9, "gold"), (lambda g: (g.Y > 1) & (np.abs(g.X) < (g.Y + 1) * .9), "bone"), (lambda g: np.hypot(g.X, g.Y - 1) < 1.1, "redT")])
    # --- Jacket: cropped, open, high collar.
    jm = ["bone", (seam(.31), "boneL"), (seam(.69), "boneL"), (lambda g: (np.abs(g.v - .5) * g.T < 2.6) & (g.u < .62) & (g.u > .2), "red"), (lambda g: (np.abs(g.v - .5) * g.T < 1.3) & (g.u < .56) & (g.u > .26), "bone"), (edge(1.3, "cut", "left", "right"), "redT")]
    S.add(T, jm, (.50, .985), (.105, .895), off=1.9, cut=lambda g: g.s - 5.5 * (1 - np.abs(g.v - .5) * 2) ** 1.4 * 0 - 4.5 * np.abs(np.sin(g.v * math.pi * 3)) ** 1.5 - 1, disp=plus(folds(3, -.0), lambda g: .7 * (1 - g.u) * np.sin(g.v * 22) + .9 * (1 - g.u) ** 2), back="lining")
    S.add(T, ["ink", (edge(.7, "left", "right"), "steel")], (.42, .97), (.0, .22), off=1.0, cut=lambda g: 1.9 - np.abs((g.v - (1 - g.u) * .9) * g.T * .8), keep=False)
    fr = surface_frame(b.torso(more=1.6), .70, .035, b.chest.u); buckle(S, fr, 2.2, 2.)
    # Chest guard with the broken line.
    fr = surface_frame(b.torso(more=1.2), .74, .93, b.chest.u); S.plate(fr, [(-3.6, 3.8), (3.2, 3.8), (3.8, 0), (1.4, -3.8), (-3.2, -2.4)], ["navy", (lambda g: g.d < 1.05, "steel"), (seg((-1.6, 2.4), (-.4, .8), .62, "X", "Y"), "cy"), (seg((.4, -.6), (1.4, -2.), .62, "X", "Y"), "cy")], 1.1, 1.)
    # Collar.
    c = loft([b.chest(-.4, -3), b.chest(-.9, 2.4), b.chest(-2., 7.6)], [6., 6.6, 8.2], [7., 7., 8.2], front=b.chest.f, up=1); S.add(c, ["bone", (edge(1.2, "cut", "left", "right"), "redT"), (lambda g: (np.abs(g.v - .5) * g.T < .6), "boneL")], (0, 1), (.15, .85), cut=lambda g: (g.S - g.s) - 6 * np.abs(g.v - .5) * 2 + .4, back="red")
    # Scarf, wound twice.
    for i, (r, y, k) in enumerate(((6.4, .6, 2.1), (6.9, -2.2, 2.4))):
        a = np.linspace(0, 2 * math.pi, 13); S.add(loft([b.chest(math.cos(q) * r * .92 + .6, y + math.sin(q + 1) * .8, math.sin(q) * r) for q in a], [k] * 13, [k * .75] * 13, front=b.chest.u), ["red", (slant(4.2, .7, .8), "lining")], disp=lambda g: .3 * np.sin(g.s * 1.4 + g.V * 6))
    S.add(ball(Frame(b.chest(5.4, -3.6, 4.4), (.3, 0, 1), (0, 1, 0)), 2.2, 2.6, 2.6), "red")
    # --- Arms.
    for q in "lr":
        S.add(b.upper(q), "navy", (-1, 2)); S.add(b.fore(q), "navy", (-1, 2)); u, f = b.upper(q), b.fore(q)
        S.add(u, ["bone", (edge(1.2, "low"), "redT"), (bands((.60, .67), (.74, .81)), "red"), (seam(.5), "boneL")], (-.9, .92), off=1.3, disp=plus(wrinkles(.95, .7, 3), lambda g: .8 * g.u), back="lining")
        S.add(f, ["ink", (edge(.8, "top", "low"), "steel"), (rows(2.6, .7), "dark")], (.20, .98), off=.6)
        S.add(f, ["bone", (edge(1.05), "redT"), (lambda g: (np.abs(g.v - .5) * g.T < .6) & (np.abs(g.u - .5) > .1) & (np.abs(g.u - .5) < .33), "cy")], (.24, .90), (.26, .78), off=1.5, disp=bulge(.4), back="ink")
        S.add(f, "leather", (.30, .37), off=1.7, v=(-.25, .3)); S.add(f, "leather", (.70, .77), off=1.6, v=(-.25, .3))
    # Shoulder plate on the near side: three leaves.
    sh = b.limb("upper", "r"); fr = Frame(b.on("upper", "r", .10), sh.f, sh.u); out = unit(np.cross(sh.u, V(0, 0, 1))) if False else None
    top = Frame(b.on("upper", "r", .06), unit(V(-.15, .55, .85)), b.sh["r"] - b.el["r"])
    for i, (at, rr) in enumerate(((.52, 5.8), (.30, 6.4), (.06, 7.1))):
        o = b.on("upper", "r", at); fr = Frame(o, unit(V(-.05, .72, .70)), sh.u); S.add(ball(fr, rr, rr * 1.0, rr * 1.02), ["bone", (edge(1.15, "cut"), "redT")] + ([(seg((-1.6, 3.2), (-.5, .9), .7), "cy"), (seg((.3, -.6), (1.3, -2.8), .7), "cy")] if i == 2 else []), (.05, .95), (-.27, .27), cut=lambda g, rr=rr: np.minimum(np.where(g.y < 0, rr * .78 + g.y, 9), g.x - .6), back="ink")
    # --- Hands and parcel.
    d = unit(V(.12, -1, .1)); P = Frame(b.wr["r"] + V(1.5, -17.5, 1.5), unit(V(.22, .10, 1)), unit(V(.10, 1, -.05)))
    m = ["dark", (lambda g: g.d < 1.5, "steel"), (lambda g: (np.abs(g.X) > 6.4) & (np.abs(g.Y) > 3.9), "gold"), (lambda g: (np.abs(g.X) < 5.2) & (np.abs(g.Y) < 3.4), "navy"), (lambda g: (np.abs(g.X) < 4.4) & (np.abs(g.Y) < 2.6) & (np.abs((g.X + 1.5) % 3 - 1.5) < .85) & ~((np.abs(g.Y) < .5) & (np.abs(g.X - 3) < 1.2)), "cy"), (lambda g: np.abs(np.abs(g.X) - 5.9) < .55, "red")]
    box(S, P, 10, 7, 4.6, m, .9); S.tube([P(0, 6.6, -4.4), P(0, 9.4, -3.8), P(0, 10., 0), P(0, 9.4, 3.8), P(0, 6.6, 4.4)], [.95] * 5, "steel"); S.add(ribbon([P(5, 6, 7), P(6, 0, 10), P(5, -5, 13), P(4, -12, 12)], [3, 3, 3, 2.4], [0, 30, -20, 10]), ["cream", (edge(.7, "left", "right"), "redT")], cut=tail(3))
    hand(S, b.wr["r"], V(.10, -1, .05), (.8, .1, .35), "ink", curl=(66, 68, 70, 74), thumb=12, back="ink"); hand(S, b.wr["l"], b.wr["l"] - b.el["l"] + V(8, -1, 7), (.1, -1, .55), "ink", curl=(0, 6, 12, 20), spread=13, side=-1, thumb=52, tips="red", k=1.12)
    # --- Head: a hood of white shell, swept back to a point.
    H = b.head
    def swept(x, y, z): t = np.clip(-x / 9, 0, 1) ** 1.5; q = np.exp(-((y - 1.5) / 5.5) ** 2); return x - 10.5 * t * q, y + 1.6 * t, z * (1 - .55 * t * q)
    S.add(ball(H, 7.8, 8.6, 7.2), "ink"); S.add(ball(H, 9.4, 8.8, 7.9), ["visor", (mark(H.o, (7.2, 5.6), (1.6, -6.2), .85), "cy")], (.1, .92), (-.32, .32), cut=lambda g: g.x - 1.6)
    opening = lambda g: np.maximum(3.2 - g.x + .10 * (g.y - 1) ** 2 * (g.y > 1) * .2, np.maximum(g.y - 6., -7.4 - g.y))
    S.add(ball(H, 9.5, 10., 8.7, swept), ["bone", (inner(2., 2.9, "cut"), "boneL"), (edge(1.15, "cut"), "redT"), (lambda g: (np.abs(g.z) < .6) & (g.x < 3), "boneL"), (lambda g: (np.abs(g.y - 3.4 - g.x * .12) < .55) & (g.x < -1) & (g.x > -13) & (g.z > 0), "boneL"), (lambda g: (np.abs(g.y + 1.2) < 1.) & (g.x < -4) & (g.x > -9.5) & (g.z > 0), "redT")], (0, .90), cut=both(opening, lambda g: g.y + 8.2 + np.clip(g.x, -9, 2) * .22), back="ink")
    fr = Frame(H(-1.2, -2.6, 8.3), H.s, H.u); S.plate(fr, [(2.9 * math.cos(a), 2.9 * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 13)[:-1]], ["steel", (lambda g: np.hypot(g.X, g.Y) < 1.5, "redT")], 1., .9)
    # Wind.
    return S, "6b6579"
