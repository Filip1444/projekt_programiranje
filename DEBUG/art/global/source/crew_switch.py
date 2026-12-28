"""Switch, the Lamp: the last light in the seventh district, out for a walk."""
from wardrobe import *

mat("night", "0a0920 1a1844 312e6c 5550a6 9a92e0", rim="ff9a4a", cuts=(.17, .42, .70, .95)); alias("nightL", "night", 1.6, cuts=(.5, 1.1, 2, 2)); alias("nightT", "night", 2., cuts=(-1, -1, .4, .9)); mat("rose", "3a0c34 7c2054 c43c7c f47ab0 ffd0e4", rim="ffb070"); alias("roseT", "rose", 2.1); mat("roseD", "260822 56163e 962a60 cc4a86 f48abc"); mat("ironS", "0d0c18 24233a 45445e 74748e b8b8d0", "metal", rim="ff9a4a"); mat("ironST", "24233a 45445e 74748e a8a8c4 e8e8fa", "metal", 1.8)
for n, c in (("p0", "3a1238"), ("p1", "6a2456"), ("p2", "a8385a"), ("p3", "d8602c"), ("p4", "f2a02e"), ("p5", "ffe08a")): mat(n, c, "emit", 1.)
mat("flameW", "fffdf0", "emit", 2.6); mat("crackP", "f48abc", "emit", 2.2)
for n, c in (("s1", "e63b46"), ("s2", "f6b73c"), ("s3", "9a7be0"), ("s4", "ff8a2e"), ("s5", "4fd3cc"), ("s6", "72effe")): mat(n, c, "emit", 3.)

def scene():
    S = Scene(236, 200, 116, 186)
    b = Body((0, 66, 0), (36, 0, -4), (30, -2, 5), (46, 4, 6), (-17, 66, 15), (39, 99, 20), (-16, 8, 10), (19, 8, -5), elbow_r=(-1, .1, -.4), elbow_l=(.4, -1, -.1), lift_l=(1, 2, 0), scale=1.04, shoulder=13.2); T = b.torso(more=.3); c, h, wu, H = b.chest, b.hips, b.chest.u, b.head; BT = b.torso(more=2.6)
    n = c(-4, 1)
    # --- Scarf ends on the wind.
    band = lambda col: [(lambda g: (g.S - g.s > 13) & (g.S - g.s < 15.2), col), (lambda g: (g.S - g.s > 9) & (g.S - g.s < 10.6), col), (lambda g: (g.S - g.s < 7) & (g.t % 2.9 < 1.5), col)]; sm = ["rose", (lambda g: (np.abs(g.v - .33) * g.T < .5) & (g.u > .12) & (g.S - g.s > 19), "roseD"), (edge(1., "left", "right"), "roseT")] + band("white"); su = ["roseD", (edge(1., "left", "right"), "rose")] + band("crackP")
    S.add(ribbon([n, n + V(-12, 6, -6), n + V(-27, 5, -12), n + V(-41, -5, -10), n + V(-57, -3, -4), n + V(-69, 9, -2), n + V(-84, 12, -6)], [6, 9, 11, 11.5, 11.5, 11, 10], [10, -20, 25, 90, 165, 200, 190]), sm, cut=fork(5), back=su); S.add(ribbon([n + V(0, -2, 3), n + V(-11, -6, 7), n + V(-24, -18, 10), n + V(-39, -22, 8), n + V(-50, -35, 6), n + V(-63, -39, 4)], [6, 9, 10.5, 11, 10.5, 9.5], [-15, 30, 75, 140, 185, 175]), sm, cut=fork(5), back=su)
    # --- Legs.
    S.add(T, "ink", (-1, 2))
    for q, d in (("r", (-.45, 0, .89)), ("l", (.88, 0, .47))):
        th, sh = b.thigh(q), b.shin(q); S.add(th, ["ink", (seam(.25), "nightL")], (-1, 2), disp=wrinkles(.95, .5)); S.add(sh, "ink", (-1, 2)); bt = b.shin(q, r=(5., 5.8, 5.4, 4.3, 4.)); S.add(bt, ["night", (edge(1.1, "top", "cut"), "goldt"), (seam(.0, .5), "nightL"), (lambda g: (np.minimum(np.abs(g.V % 1 - .12), np.abs(g.V % 1 - .88)) * g.T < .8) & ((g.s % 3.2) < 1.2), "goldt")], (.16, 1.04), cut=lambda g: g.s - 4.5 * (.5 - .5 * np.cos(2 * math.pi * g.V)))
        for u0 in (.55, .86): S.add(bt, ["leather", (lambda g: np.abs(g.V - .1) * g.T < 1.3, "goldt")], (u0, u0 + .055), off=.6)
        boot(S, b.an[q], d, "night", "ink", k=1.1, length=1.08, detail=[(lambda g: g.U > .74, "goldt"), (lambda g: np.abs(g.U - .3) < .04, "goldt"), (lambda g: g.U < .02, "goldt")])
    # --- The long coat, open in front, its lining the only colour left in the district.
    def ring(t, y, f, r, d): a = t * 2 * math.pi; return h(math.cos(a) * f, y, math.sin(a) * r) + V(*d)
    cols = []
    for k in np.linspace(0, 1, 25):
        # Closed at the belt, parted lower down: both front edges run from the buckle to the hem.
        t0, t1, t2, t3 = lerp(1.02, .02, k), lerp(.99, .035, k), lerp(.945, .075, k), lerp(.90, .115, k); back = math.sin(math.pi * k) ** 1.3; far = max(.25 - k, 0) * 4
        cols.append([ring(t0, 9, 9.6, 12., (0, 0, 0)), ring(t1, -9, 16.6, 16.6, (-1 * back, 0, 0)), ring(t2, -30, 25.5, 23.5, (-12 * back + 2 * far, 1 * back, 0)), ring(t3, -52, 27.5, 28, (-28 * back - 2 + 7 * far, 8 * back + 1 * far, 0))])
    st = [(lambda g, i=i: (np.abs(g.d - 6.4) < .8) & (np.abs(g.t - g.T * .74 - i * 4.) < 1.1), f"s{i + 1}") for i in range(6)]
    S.add(cloth(cols), ["night", (inner(2.4, 3.2, "low", "cut", "left", "right"), "nightL"), (edge(1.3, "low", "cut", "left", "right"), "goldt"), (seam(.30), "nightL"), (seam(.70), "nightL")] + st, disp=plus(folds(6, 3., .15, 1.2, .2, .1), folds(13, .7, .4)), cut=torn(9, 4, 8), back=["rose", (edge(1.3, "low", "cut", "left", "right"), "goldt"), (lambda g: (g.t % 8) < .9, "roseD"), (lambda g: diamonds(8, .17)(g) & (g.S - g.s > 8), "roseT")], step=.4)
    # --- Coat body.
    S.add(T, ["night", (seam(.31), "nightL"), (seam(.69), "nightL"), (edge(1.1, "left"), "goldt"), (inner(1.1, 1.9, "left"), "nightL"), (lambda g: (np.abs(g.t - 4.2) < 1.) & ((g.s % 5.2) < 1.9) & (g.u < .8), "gold"), (lambda g: (np.abs(g.T - g.t - 7.) < 1.) & ((g.s % 5.2) < 1.9) & (g.u < .8), "gold")], (.27, .985), (-.03, .965), off=2.4, disp=plus(wrinkles(.12, .5, 3), lambda g: .7 * (1 - g.u) ** 2), back="roseD")
    S.add(T, ["ink", (edge(.8, "top", "low"), "goldt")], (.275, .355), off=3.4); o = surface_frame(b.torso(more=3.6), .315, .02, h.u); S.plate(Frame(o(.4), o.f, o.u), [(-3.4, -3.2), (3.4, -3.2), (3.4, 3.2), (-3.4, 3.2)], ["gold", (lambda g: (np.abs(g.X) < 1.8) & (np.abs(g.Y - 1.) < .5), "leather"), (lambda g: (np.abs(g.X) < 1.8) & (np.abs(g.Y + 1.) < .5), "leather")], 1.2, .9)
    for i in range(7): v = .10 + i * .040 if i < 6 else .93; o = surface_frame(b.torso(more=4.2), .315, v, h.u); S.tube([o(0, -2.6), o(0, 2.6)], .62, ("rose", "roseD")[i % 2] if i < 6 else "p5")
    # Where the seventh tile was torn out, the light comes through.
    o = surface_frame(b.torso(more=3.2), .76, .90, wu); hexa = lambda r: [(r * math.cos(a), r * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 7)[:-1]]; S.plate(o, hexa(5.2), ["ironST", (lambda g: g.d > 1.3, "p4"), (lambda g: g.d > 2.5, "p5")], 1.2, 1.); S.add(big_t := b.torso(more=2.9), ["night", (lambda g: np.abs(g.v - .5 - .22 * np.sign(np.sin(g.s * 1.1))) * g.T < .6, "p4")], (.60, .69), (.895, .925), keep=False)
    # --- Arms.
    for q in "rl":
        u, f = b.upper(q, r=(5.1, 5.3, 4.6, 4.1)), b.fore(q, r=(4.2, 4.9, 4.7, 4.6)); S.add(u, ["night", (seam(.5), "nightL")], (-1, 1.1), off=.8, disp=wrinkles(.95, .7, 3)); S.add(f, ["night", (seam(.5), "nightL")], (-.3, .84), off=.8, disp=wrinkles(.1, .7, 3)); S.add(f, ["rose", (edge(1., "top", "low"), "goldt"), (lambda g: (np.abs(g.v - .5) * g.T < 3.) & ((g.t % 2.6) < 1.2), "goldt")], (.70, .98), off=2., back="roseD", disp=lambda g: .8 * g.u); S.add(b.fore(q), "ink", (.8, 1.6))
    # --- Shoulder cape, two layers, with a cut edge.
    for (l, r0, r1, z0, z1, m) in ((-20, 12.8, 15.4, 18.6, 20.6, 0), (-13.5, 10.6, 13., 17.2, 18.8, .2)):
        cape = loft([c(0, 2.6), c(-.4, -2.), c(-1, l * .5), c(-1.6, l)], [5.6, 8.4, r0 - 1.6, r1 - 2.6], [6., 13.4, z0, z1], front=c.f, up=-1)
        S.add(cape, ["night", (edge(1.25, "cut", "left", "right"), "goldt"), (inner(2.4, 3.2, "cut"), "nightL"), (lambda g: (g.t % (g.T / 9)) < .7, "nightL")], (.05, 1), (.075, .925), cut=lambda g, m=m: (g.S - g.s) - 5.5 * np.abs(((g.v * 7 + .5 + m) % 1) * 2 - 1), disp=folds(9, .8, .1), back="roseD")
    S.add(loft([c(-.6, -3), c(-1.6, 3.6), c(-3., 10.)], [7., 8.6, 11.4], [8., 9.4, 12.], front=c.f, up=1), ["night", (edge(1.2, "cut", "left", "right"), "goldt"), (inner(2.3, 3.1, "cut", "left", "right"), "nightL")], (0, 1), (.13, .87), cut=lambda g: (g.S - g.s) - 6 * np.abs(g.v - .5) * 2 + .4, back="rose")
    for r, y, k in ((7.2, .4, 2.4), (8., -2.8, 2.7)): S.add(loft([c(math.cos(q) * r * .92 + .8, y + math.sin(q + 1) * .8, math.sin(q) * r) for q in np.linspace(0, 2 * math.pi, 13)], [k] * 13, [k * .8] * 13, front=wu), "rose", disp=lambda g: .35 * np.sin(g.V * 12.6 + g.s * .6))
    # --- The lamplighter's pole.
    G = b.wr["l"] + unit(b.wr["l"] - b.el["l"]) * 4.4 + V(0, 0, 2.6); a, z = V(round(G[0]) + .5, 0, 8), V(round(G[0]) + .5, 158, 8); P = lambda y: lerp(a, z, y / 158.); S.add(loft([a, z], 1.35, front=(0, 0, 1)), ["steel", (lambda g: (g.s % 26) < .8, "dark")], (-1, 2))
    for y in (12, 52, 122, 140): S.add(loft([P(y), P(y + 4)], [2.2, 2.6, 2.2], front=(0, 0, 1)), ["gold", (lambda g: np.abs(g.u - .5) < .14, "goldt")], (-1, 2))
    S.add(loft([P(2), P(0)], [1.6, 2.2], front=(0, 0, 1)), "gold", (-1, 2)); t = P(156); S.add(loft([t, t + V(3, 7, 0), t + V(10, 11, 0), t + V(17, 7, 0), t + V(17.6, 0, 0), t + V(13.6, -4, 0), t + V(10, -2, 0)], [1.7, 1.9, 2., 1.9, 1.7, 1.3, .5], front=(0, 0, 1)), "gold", (-1, 2)); S.add(loft([t + V(0, -3, 0), t + V(-4, 2, 0), t + V(-5, 7, 0)], [1.6, 1.7, 2.3], front=(0, 0, 1)), "gold", (-1, 2)); S.flame(t + V(-5, 7, 1), V(.0, 1, 0), 17, 8, 5, 3, z=1); S.chain([t + V(10, -2, 0), t + V(10, -9, 0)], "goldt", 3, .5, 1.1); S.plate(Frame(t + V(10, -13, 0), V(0, 0, 1), V(0, 1, 0)), hexa(3.4), ["ironST", (lambda g: g.d > 1.2, "p4")], .8, .7)
    hand(S, b.wr["l"], b.wr["l"] - b.el["l"], (-.5, .05, .85), "navy", curl=(58, 62, 66, 70), side=-1, thumb=6, k=1.16, back="navy"); hand(S, b.wr["r"], V(.8, -.62, .2), (.5, .3, -.8), "navy", curl=(16, 20, 26, 32), thumb=40, k=1.1, back="navy")
    # --- The head: iron cap, four panes, and somebody at home.
    L = Frame(H(-1., -7.4), H.f, H.u); y0, y1 = 3., 22.; r0, r1 = 7.6, 11.4; turn = L.turn(yaw=0); S.add(loft([c(0, -2), L(0, -1), L(0, 1)], [3.6, 3.8, 5.], front=L.f, up=1), ["ironS", (rows(2.4, .8), "ink")], (-1, 1))
    sq = lambda ys, rs, p=9.: loft([L(0, y) for y in ys], list(rs), list(rs), front=unit(L.f + L.s), up=1, power=p)
    corner = lambda y, r: [L(r * math.cos(q) * 1.31, y, r * math.sin(q) * 1.31) for q in (math.pi / 4 + i * math.pi / 2 for i in range(4))]
    def prism(y, r, z, q, m, **k):
        """A four-sided piece of the lamp, a flat wall at a time."""
        A, B = corner(y, r), corner(z, q)
        for i in range(4): j = (i + 1) % 4; S.add(cloth([[B[i], A[i]], [B[j], A[j]]]), m, keep=i > 0 and k.get("one", True), back=k.get("back", "same"), cast=False, dz=k.get("dz", 0))
    F = L(0, 11.2) + V(1.2, 0, 0)
    def panes(g):
        x, y = g.P[..., 0] - F[0], g.P[..., 1] - F[1]; return np.hypot(x - y * .42, y * .62)
    S.add(ball(Frame(L(0, 12), L.f, L.u), 2, 2, 2), "p5", cast=False)
    prism(y0, r0, y1, r1, ["p0", (lambda g: panes(g) < 11.5, "p1"), (lambda g: panes(g) < 8.6, "p2"), (lambda g: panes(g) < 6., "p3"), (lambda g: panes(g) < 4., "p4"), (lambda g: panes(g) < 2.4, "p5"), (mark(F, (5.4, 8.4), (-4.2, -7.2), 1.5, (.42, .60)), "flameW")])
    for i, (A, B) in enumerate(zip(corner(y0, r0), corner(y1, r1))): S.add(loft([A, B], 1.05), "ironST", (-1, 2), dz=.6)
    prism(y0 - 2.4, r0 + .4, y0, r0 + 1.6, "ironS"); prism(y0, r0 + 1.7, y0 + 1.2, r0 + 1.7, "goldt"); prism(y1 - .2, r1 + 1.6, y1 + 1.6, r1 + 1.8, "goldt"); prism(y1 + 1.6, r1 + 1.8, y1 + 9., 5.4, ["ironS", (lambda g: (np.abs(g.s - g.S + 3.4) < .8) & (np.abs(((g.t / g.T) * 3) % 1 - .5) < .26), "p4"), (edge(.7, "left", "right"), "ironST")]); prism(y1 + 9, 5.6, y1 + 10.4, 5.6, "goldt"); prism(y1 + 10.4, 4.2, y1 + 13.4, 3.4, "ironS"); prism(y1 + 13.4, 4.6, y1 + 14.6, 4.6, "ironST"); S.add(loft([L(0, y1 + 14.6), L(0, y1 + 17), L(0, y1 + 20)], [1.8, 2.6, .8], front=L.f), "gold", (-1, 2))
    K = [L(-r1 * .9, y1 - 2, 3), L(-r1 * 1.25, y1 + 5, 4), L(-r1 * 1.35, y1 + 13, 4), L(-r1 * .9, y1 + 19, 3), L(-r1 * .2, y1 + 20.5, 2.)]; S.add(loft(K, [1.2, 1.2, 1.15, 1.1, .9]), "ironST", (-1, 2))
    q0 = L(1, 15, r1 * .93); [S.tube([A, B], .42, "crackP", dz=2.5, cast=False) for A, B in ((q0 + V(-5, 5, 0), q0 + V(-3.4, 1, 0)), (q0 + V(-3.4, 1, 0), q0 + V(-5, -2.4, 0)), (q0 + V(-5, -2.4, 0), q0 + V(-3.6, -6.4, 0)), (q0 + V(-3.4, 1, 0), q0 + V(-1.4, 0, 0)))]
    r = np.random.default_rng(4)
    for i in range(14): S.pixels([L(0, 14) + V(r.uniform(-34, 34), r.uniform(-14, 26), 12)], ("ffb45c", "fff0b0", "f48abc")[i % 3])
    return S, "4b4a63"
