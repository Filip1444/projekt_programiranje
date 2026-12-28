"""Hush, the ghost: already leaving, a square at a time."""
from wardrobe import *

# Night colours: indigo that is almost black, lilac only on the edges. One dark magenta is left, in the sash and the seams.
mat("violet", "080614 15102e 281d58 433484 8272c8", rim="8f7cf0"); alias("violetL", "violet", 1.6, cuts=(.5, 1.1, 2, 2)); alias("violetT", "violet", 2.2, cuts=(-1, -1, .6, 1.)); mat("sash", "0c0616 210d2c 401748 6e2468 a84c90", rim="8f7cf0"); mat("trim", "1a1438 3a2d74 6a56b4 a08cec d6ccff", weight=2.3, cuts=(-1, .2, .5, .97)); mat("lining", "04030a 0a0718 140e2c 211846 382a68"); mat("glove", "08060f 141026 241b42 3e3066 6c5aa0", rim="8f7cf0"); mat("suit", "05050e 0c0c1e 181834 2a2a56 50508c", rim="6a56b4"); mat("wrap", "1c1a2e 3a3754 68648a 9c98ba d8d4ea"); alias("wrapT", "wrap", 1.6, cuts=(.6, 1.3, 2, 2)); mat("glow", "c04c9c", "emit", 2.3); mat("glowW", "e8e0ff", "emit", 2.4); mat("glowD", "4c3a90", "emit", 2.); mat("void", "010104 030208 04030a 07050f 0c0a18"); mat("silver", "1e1a38 443e68 7a749e b8b2d6 f0ecff", "metal", 1.8)

def scene():
    S = Scene(236, 180, 122, 166)
    b = Body((4, 70, 0), (38, 4, -4), (30, -9, 6), (48, 14, 6), (-34, 88, 34), (49, 117, 22), (-9, 11, 4), (-2, 31, -6), elbow_r=(-1, -.8, -.4), elbow_l=(.5, -1, .1), knee_r=(.5, .2, 1), knee_l=(1, .25, .55), lift_l=(1, 3, 0)); T = b.torso(); c, h, wu = b.chest, b.hips, b.chest.u
    # --- The cloak, blown open behind; it comes apart towards the end.
    out = ["violet", (edge(1.2, "low", "cut", "left", "right"), "trim"), (inner(2.6, 3.6, "low", "cut"), "violetL"), (glyphs(5., 4, 11, 1.5), "violetT"), (lambda g: (np.abs((g.S - g.s) - 12.4) < .6), "violetL"), (lambda g: diamonds(9, .2)(g) & (g.u > .2) & (g.S - g.s > 16), "violetT")]; ins = ["lining", (edge(1.2, "low", "cut", "left", "right"), "trim"), (lambda g: ((g.t + g.s * .12) % 7 < 1.1), "violet"), (glyphs(5., 4, 7, 1.5), "violetT")]
    top = [(-3, -3, 13.5), (-6.4, -1, 11), (-8, 0, 5), (-8, .4, -2), (-7.4, 0, -8), (-4, -2, -13)]; low = [[V(-34, 74, 22), V(-52, 44, 26), V(-62, 22, 24)], [V(-42, 78, 4), V(-70, 54, 2), V(-92, 40, 0)], [V(-34, 70, -14), V(-58, 38, -18), V(-84, 16, -16)], [V(-14, 64, -22), V(-30, 30, -28), V(-50, 4, -26)], [V(10, 62, -24), V(4, 28, -32), V(-14, 2, -34)], [V(26, 72, -14), V(32, 42, -22), V(22, 14, -28)]]
    S.add(cloth([[c(*t)] + l for t, l in zip(top, low)]), ins, disp=folds(5.2, 3.4, .15, 1.1), cut=torn(17, 4, 7), back=out, step=.4)
    # --- Suit, with the light in its seams.
    S.add(T, ["suit", (lambda g: np.abs(g.v - .02) * g.T < .7, "glow"), (lambda g: (np.abs(np.abs((g.v + .5) % 1 - .5) - .02 - np.abs(g.u - .62) * .55) * g.T < .6) & (g.u > .46) & (g.u < .84), "glowD"), (lambda g: (np.abs(np.abs((g.v + .5) % 1 - .5) * g.T - 5.4) < .5) & (g.u > .3), "violetL")], (-1, 2)); neck(S, b, "void")
    for q in "rl":
        th, sh = b.thigh(q), b.shin(q); S.add(th, ["suit", (lambda g: (np.abs(g.V - .03 - .04 * np.sign(np.sin(g.s * .55))) * g.T < .6) & (g.U > .2), "glowD")], (-1, 2)); S.add(sh, "suit", (-1, 2))
        S.add(th, ["violet", (edge(1.0, "top", "low"), "trim"), (diamonds(4.2, .26), "violetT")], (.50, .72), off=1.); S.add(th, ["silver", (rows(1.6, .5), "suit")], (.78, .84), off=1.)
        S.add(sh, ["wrap", (slant(3.1, .8, .32), "wrapT")], (.16, 1.02), off=.9, disp=lambda g: .35 * (((g.s + g.t * .32) % 3.1) / 3.1)); S.add(sh, ["sash", (edge(.6, "top", "low"), "trim")], (.24, .30), off=1.5); S.add(sh, ["sash", (edge(.6, "top", "low"), "trim")], (.86, .92), off=1.5)
        kn = b.kn[q]; pf = b.pole["l" + q]; S.add(ball(Frame(kn + pf * 1.4, pf, b.hip[q] - b.an[q]), 4.6, 6.4, 4.8), ["violet", (edge(1.1, "cut"), "silver"), (lambda g: (np.abs(g.z) < .6) & (np.abs(g.y) < 2.6), "glow")], (.06, .94), (-.26, .26), cut=lambda g: 6. - np.abs(g.y) - np.abs(g.z) * .9)
        d = {"r": V(.30, -1, .35), "l": V(-.35, -1, .1)}[q]; boot(S, b.an[q], d, "suit", "lining", up={"r": (.9, .35, .3), "l": (.9, -.35, .3)}[q], k=.98, bend=-8, detail=[(lambda g: g.U > .7, "violet"), (lambda g: np.abs(g.U - .68) < .05, "trim"), (lambda g: (np.abs(g.U - .4) < .05) | (np.abs(g.U - .22) < .05), "wrap")])
    for q in "l":
        # A torn end of bandage loose at each ankle.
        a = b.on("shin", q, .9, -2.6); S.add(ribbon([a, a + V(-7, -1, 1), a + V(-13, 4, 3), a + V(-21, 2, 2)], [2.4, 2.6, 2.4, 1.4], [0, 40, -30, 20]), "wrap")
    # --- Skirts: split front panel and side points.
    skirt = ["violet", (edge(1.15, "low", "cut", "left", "right"), "trim"), (glyphs(4.6, 3, 5, 1.4), "violetT"), (inner(2.4, 3.2, "low", "cut"), "violetL")]
    S.add(cloth([[h(5, 4, 5.5), h(10, -10, 7), h(8, -24, 8) + V(-3, 0, 0), h(3, -40, 9) + V(-8, 2, 0)], [h(7.6, 4, 0), h(13, -10, 0), h(12, -26, 0) + V(-3, 0, 0), h(7, -44, 0) + V(-9, 2, 0)], [h(5, 4, -5.5), h(10, -10, -7), h(9, -24, -8) + V(-3, 0, 0), h(4, -40, -9) + V(-8, 2, 0)]]), ["sash", (edge(1.1, "low", "cut", "left", "right"), "glowW"), (lambda g: (np.abs(g.v - .5) * g.T < 3.4) & ((g.s % 4.2) < 2.4) & (g.S - g.s > 9) & (g.u > .12) & ((np.floor(g.s / 4.2) * 7 + np.floor(g.t / 1.4) * 3) % 5 > 1), "lining"), (edge(3., "low", "cut"), "lining")], disp=folds(1, .8, .2), cut=tail(9), back="lining")
    for sg in (1, -1): S.add(cloth([[h(4, 5, 7 * sg), h(7, -8, 11 * sg), h(3, -22, 14 * sg) + V(-6, 0, 0)], [h(-1, 5, 9.6 * sg), h(-2, -9, 14 * sg), h(-7, -26, 17 * sg) + V(-9, 0, 0)], [h(-6, 5, 7 * sg), h(-10, -8, 11 * sg), h(-17, -20, 13 * sg) + V(-12, 0, 0)]]), skirt, disp=folds(1.6, 1.5, .3), cut=hem(1, 10, .5), back="lining")
    # --- Sash: wound, knotted, two long ends.
    S.add(T, ["sash", (rows(2.7, .7), "lining"), (edge(.8, "top", "low"), "trim")], (.24, .44), off=1.9, disp=lambda g: .4 * np.sin(g.s * 2.3)); BT = b.torso(more=2.2); o = surface_frame(BT, .33, .12, wu)
    for e, w, r in (([(0, 0, 0), (-7, -4, 4), (-17, -11, 6), (-29, -12, 6), (-41, -21, 4), (-55, -22, 2), (-66, -30, 0)], [3, 5, 6, 6, 6, 5.6, 5], [0, 20, -20, 40, 110, 180, 200]), ([(0, 0, 0), (-3, -9, 5), (-10, -21, 8), (-13, -33, 8), (-24, -44, 7), (-30, -57, 5)], [3, 5, 5.6, 5.6, 5.4, 4.6], [0, -30, 30, 70, 150, 190])): S.add(ribbon([o(1.4) + V(*p) for p in e], w, r), ["sash", (edge(.9, "left", "right"), "trim"), (lambda g: (g.S - g.s > 5) & (g.S - g.s < 6.6), "glowW"), (lambda g: (g.S - g.s < 4) & (g.t % 2.4 < 1.2), "glowW")], back="lining", cut=tail(4))
    S.add(ball(Frame(o(1.8), o.f, o.u), 2.6, 3.2, 3.), "sash"); S.add(ball(Frame(o(3.4), o.f, o.u), 1.4, 1.5, 1.5), "silver")
    # --- Short cape over the shoulders with a stiff pointed hem.
    cape = loft([c(0, 2.6), c(-.4, -2.), c(-1, -8.), c(-1.4, -17)], [5.6, 8.2, 9.8, 11.6], [6., 13.4, 17.4, 18.6], front=c.f, up=-1, power=2.2)
    S.add(cape, ["violet", (edge(1.2, "cut", "left", "right"), "silver"), (inner(2.3, 3.2, "cut"), "trim"), (lambda g: (np.abs(g.d - 5.6) < 1.6) & (g.t % 3.6 < 1.9), "violetT"), (lambda g: (g.t % (g.T / 8)) < .7, "violetL")], (.05, 1), (.075, .925), cut=lambda g: (g.S - g.s) - 9 * np.abs(((g.v * 4 + .5) % 1) * 2 - 1), disp=folds(8, .7, .1), back="lining")
    o = Frame(c(9.2, -5.4, 0), c.f, c.u); S.plate(Frame(c(9.6, -4.6, 0), c.f, c.u), [(0, 4.6), (2.9, 0), (0, -6.4), (-2.9, 0)], ["silver", (lambda g: g.d > .95, "glow")], 1., .8); [S.add(loft([c(9.4, -4.4, .5 * sg), c(9.2, -3.4, 4.5 * sg), c(6.8, -2., 8.5 * sg)], .8), "silver") for sg in (1, -1)]
    # --- Arms: bare suit, bandage, lit hands.
    for q in "rl":
        u, f = b.upper(q, r=(4.2, 4.4, 3.6, 3.1)), b.fore(q, r=(3.2, 3.6, 3., 2.4)); S.add(u, "suit", (-1, 2)); S.add(f, "suit", (-1, 2)); S.add(u, ["violet", (edge(.9, "top", "low"), "trim")], (.52, .74), off=1.); S.add(u, "silver", (.80, .86), off=1.)
        S.add(f, ["wrap", (slant(2.9, .8, .34), "wrapT"), (lambda g: g.u > .86, "glove"), (lambda g: np.abs(g.u - .84) * g.S < .6, "glowW")], (.12, 1.04), off=.9)
    hand(S, b.wr["r"], V(-.55, -.05, .75), (.2, .9, .35), "glove", curl=(6, 14, 26, 36), spread=15, thumb=50, k=1.08, back="lining", tips="glowW"); hand(S, b.wr["l"], V(.45, .85, .2), (.35, -.2, .9), "glove", curl=(4, 8, 24, 38), spread=15, side=-1, thumb=52, k=1.08, back="lining", tips="glowW")
    # --- Hood and nothing in it.
    H = b.head
    def blown(x, y, z): t = np.clip(-x / 10, 0, 1) ** 1.4; q = np.exp(-((y - 4) / 5.) ** 2); return x - 12 * t * q, y + 6.5 * t * q, z * (1 - .6 * t * q)
    S.add(ball(H, 8.6, 9., 8.), ["void", (mark(H.o, (6.8, 5.2), (1., -6.6), .9), "glowW")], (0, 1), (-.4, .4))
    face = lambda g: np.maximum(1.6 - g.x + .6 * np.maximum(np.abs(g.z) - 5, 0), np.maximum(g.y - 7.4 + np.abs(g.z) * .30, -7.8 - g.y + np.abs(g.z) * .2)); S.add(ball(H, 10.8, 11.2, 10., blown), ["violet", (edge(1.15, "cut"), "trim"), (inner(2.3, 3.2, "cut"), "violetL"), (lambda g: (np.abs(g.z) < .6) & (g.x < 4), "violetL"), (lambda g: (np.abs(g.y - 1.5 + g.x * .5) < .5) & (g.x < -1) & (g.z > 2), "violetL")], (0, .93), cut=face, disp=lambda g: .5 * np.sin(g.V * 25 + g.U * 5) * (g.U > .4), back="void")
    S.add(loft([c(math.cos(t) * 7.6 + .6, 2.2 + 1.5 * math.cos(t + 3), math.sin(t) * 8.6) for t in np.linspace(0, 2 * math.pi, 13)], 2.5, front=wu), ["violet", (slant(4.4, .7, .9), "violetL")])
    # --- What it leaves behind: squares.
    def leaving(im):
        r = np.random.default_rng(5); own = np.isin(S.M, [NAMES[n] for n in ("violet", "violetL", "violetT", "lining", "sash", "trim")]); src = im.copy(); H_, W_ = own.shape
        for y in range(0, H_, 2):
            for x in range(0, W_, 2):
                wx, wy = x - S.ox, S.ground - y; far = np.hypot((wx + 8) / 64, (wy - 74) / 70); behind = wx < -24 + (74 - wy) * .1; p = np.clip((far - .92) * 2.1, 0, .93) * (behind | (wy < 34) & (wx < -20))
                cell = (slice(y, y + 2), slice(x, x + 2))
                if p > 0 and own[cell].any() and r.random() < p:
                    c4 = src[cell].copy(); im[cell] = 0
                    if r.random() < .42 and own[cell].all():
                        k = r.uniform(4, 26) * (.6 + p); nx, ny = int(x - k), int(y - k * r.uniform(-.25, .55)); z = 2 if r.random() < .55 else 1
                        if 0 <= nx < W_ - 2 and 0 <= ny < H_ - 2 and not im[ny:ny + z, nx:nx + z, 3].any(): im[ny:ny + z, nx:nx + z] = c4[0, 0]
        dark = (im[..., 3] > 0) & (im[..., :3].astype(int).sum(-1) < 95) & (S.M < 0)
        near = np.zeros(own.shape, int)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)): near += np.roll((im[..., 3] > 0) & (S.M >= 0), (dy, dx), (0, 1))
        im[dark & (near == 0)] = 0
    S.after.append(leaving)
    L = b.wr["l"] + V(7, 13, 4); S.pixels([L + V(*p, 0) for p in ((0, 4), (1, 4), (0, 5), (1, 5), (6, 9), (-5, 11), (9, 2), (3, 15))], "7a66d8"); S.pixels([L + V(*p, 0) for p in ((5, 5), (-3, 7), (10, 12), (2, 10))], "d8d0ff"); return S, "6c6679"
