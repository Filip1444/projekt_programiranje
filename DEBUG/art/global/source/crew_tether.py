"""Tether, the rigger: the hook already going round."""
from wardrobe import *

mat("ochre", "3c1a14 82421a cf8522 f5b83a ffe59c", rim="ffb347"); mat("ochreT", "3c1a14 82421a cf8522 f5b83a ffe59c", weight=2.2); mat("sage", "161f25 2f3f44 566b68 88a08e c4d4ba", rim="5d8a92"); alias("sageL", "sage", 1.5, cuts=(.5, 1.1, 2, 2)); mat("ropeA", "4a3020 8a6238 c89a5c eed08e fff2cc"); mat("ropeB", "2e1a18 5c3a26 8a6238 a87c48 c89a5c"); mat("visorT", "20283e 49587a 8496b6 bccbe2 f4faff", "glass", cuts=(.16, .34, .62, .95)); mat("hiv", "7d8a8e aebcb8 dfe9dc ffffff ffffff", weight=1.9); mat("hot", "ffb82e", "emit", 2.4); mat("hazard", "0b0b14 16151f 262431 3a3746 565268", weight=1.3)

def hook(S, fr, k=1.):
    """A crane hook, hanging down from its eye."""
    pts = [(0, 0), (0, -5), (.6, -9), (4.6, -14), (6.4, -20), (3.6, -26), (-2.6, -28), (-8.2, -24.6), (-10.6, -19), (-11.4, -14)]; P = [fr.o + fr.s * -x * k + fr.u * y * k for x, y in pts]
    S.add(loft(P, [x * k for x in (2.0, 2.1, 2.4, 3.5, 4.1, 4.3, 3.9, 3.1, 2.0, .5)], [x * k for x in (2.0, 2.0, 2.3, 3.0, 3.4, 3.4, 3.1, 2.5, 1.7, .4)], front=fr.f), ["ochre", (lambda g: (g.U > .34) & (g.U < .62) & (((g.s + g.V * 9) % 5.2) < 2.5), "hazard"), (lambda g: g.U > .90, "steel"), (lambda g: g.U < .12, "steel")], (-1, 2))
    box(S, Frame(fr(0, 1.5 * k), fr.f, fr.u), 3.6 * k, 3.6 * k, 2.6 * k, ["steel", (lambda g: np.hypot(g.X, g.Y) < 1.4 * k, "hot"), (lambda g: g.d < .6, "dark")], .9); a = np.linspace(0, 2 * math.pi, 13); S.add(loft([fr(0, 7 * k + math.sin(q) * 2.8 * k, math.cos(q) * 2.8 * k) for q in a], 1.05 * k), "steel")

# How he stands in the picture. Other poses (DEBUG/art/c1/source/tether_swing.py) name whatever is different.
STANDS = dict(pelvis=(-7, 52, 0), hips=(44, -2, 5), chest=(34, -8, -12), head=(62, 6, 0), hand_r=(-42, 126, 12), hand_l=(27, 73, 31), foot_r=(-29, 8, 14), foot_l=(47, 8, -4), elbow_r=(-1, -.4, .1), elbow_l=(.5, -1, -.2), knee_r=(-.45, .1, .9), knee_l=(.8, .3, .6), lift_r=(1.5, 4, 0))
TOES = {"r": (-.62, 0, .80), "l": (.96, 0, .36)}

def scene(S=None, pose=None, chains=None, toes=None):
    """chains(S, b, gr, gl) hangs the chain in another way than the picture does; gr and gl are his two fists."""
    S = S or Scene(236, 172, 104, 158); toes = toes or {}
    b = Body(**{**STANDS, **(pose or {})}, scale=1.04, shoulder=14.2); k = b.k; T = b.torso(more=.7); wu = b.chest.u
    # --- The winch on the back, with its aerial.
    B = Frame(b.chest(-9, -9), b.chest.f, b.chest.u); S.add(loft([B(-3, 0, -13), B(-3, 0, 13)], 7.4, front=B.u), ["dark", (rows(2.6, 1.1), "steel"), (lambda g: (g.s < 2.4) | (g.S - g.s < 2.4), "ochre")], (-1, 2)); S.tube([B(-4, 5, -9), B(-5, 20, -11), B(-6, 33, -12)], [.8, .7, .5], "steel"); S.dot(B(-6, 34, -12), "hot", 1.2)
    # --- Coverall.
    S.add(T, "sage", (-1, 2)); neck(S, b, "ink", 3.8)
    for q in "rl":
        th, sh = b.thigh(q, r=(8.6, 8.6, 7.4, 6., 5.4)), b.shin(q, r=(5.4, 6.2, 5.8, 4.8, 4.2))
        S.add(th, ["sage", (seam(.25), "sageL"), (seam(.66), "sageL")], (-1, 2), disp=plus(wrinkles(.12, .8, 3), wrinkles(.95, .7, 3))); S.add(sh, ["sage", (seam(.25), "sageL")], (-1, 2), disp=wrinkles(.1, .6))
        # Harness loops, each with a ring.
        for u0, w in ((.24, .085), (.38, .06)): S.add(th, ["ink", (edge(.7, "top", "low"), "ochreT")], (u0, u0 + w), off=1.1)
        o = surface_frame(b.thigh(q, r=(10, 10, 8.8, 7.4, 6.8)), .30, .17 if q == "r" else -.17, b.hip[q] - b.kn[q]); box(S, o, 2.6, 2.2, .8, ["steel", (lambda g: (np.abs(g.X) < 1.4) & (np.abs(g.Y) < 1.1), "ink")])
        a = np.linspace(0, 2 * math.pi, 11); S.add(loft([o(.9, -4.4 + 2.6 * math.sin(t), 1.7 * math.cos(t)) for t in a], .62), "goldt")
        # A cargo pocket on the outside.
        v = .27 if q == "r" else .80; o = surface_frame(b.thigh(q, r=(9.8, 9.8, 8.4, 7, 6.4)), .60, v, b.hip[q] - b.kn[q]); box(S, o, 3.8, 4.6, 1.5, ["sage", (lambda g: (g.Y > 1.4) & (g.Y < 2.3), "sageL"), (lambda g: np.hypot(g.X, g.Y - .6) < .8, "goldt"), (lambda g: g.d < .7, "sageL")])
        # Knee: hazard-striped cup over a steel rim.
        kn = b.kn[q]; pf = b.pole["l" + q]; fr = Frame(kn + pf * 2.2, pf, b.hip[q] - b.an[q]); S.add(ball(fr, 5.6, 6.8, 6.2), "dark", (.06, .94), (-.27, .27), back="ink"); S.add(ball(Frame(kn + pf * 3.2, pf, fr.u), 5.4, 5.6, 5.2), ["ochre", (lambda g: ((g.y + g.z + 20) % 4.4 < 1.9) & (np.abs(g.y) < 3.6), "hazard"), (edge(.9, "cut"), "ochreT")], (.08, .92), (-.25, .25), cut=lambda g: 5.4 - np.abs(g.y) - np.abs(g.z) * .3)
        # Gaiters, straps, boots with steel toes.
        S.add(sh, ["ochre", (edge(1.0, "top", "cut"), "ochreT"), (lambda g: (np.abs(g.s - g.S * .36) < 1.3), "hiv"), (seam(.5), "ochreT")], (.30, 1.02), off=1.5, cut=lambda g: g.s + 1 - 4.5 * (1 - np.cos(2 * math.pi * g.V)) / 2 * 1., disp=folds(5, .35, 0, .5), back="ink")
        for u0 in (.56, .74, .9): S.add(sh, ["leather", (lambda g: np.abs(g.V - .02) * g.T < 1.4, "goldt")], (u0, u0 + .06), off=2.3)
    det = [(lambda g: g.U > .64, "steel"), (lambda g: (g.U > .57) & (g.U < .64), "goldt"), (lambda g: (np.minimum(g.V % 1, 1 - g.V % 1) < .14) & (g.U > .2) & ((g.s % 2.4) < 1.1), "goldt"), (lambda g: (np.abs(g.V % 1 - .5) < .2) & (g.U < .3), "ink")]
    for q in "rl": t = toes.get(q); boot(S, b.an[q], t[0] if t else TOES[q], "navy", "ink", k=1.16, detail=det, **({"up": t[1]} if t else {}))
    # --- Vest.
    vm = ["ochre", (lambda g: (np.abs(g.u - .30) * g.S < 1.7), "hiv"), (lambda g: (np.abs(g.v - .16) * g.T < 1.4) & (g.u > .3), "hiv"), (lambda g: (np.abs(g.v - .84) * g.T < 1.4) & (g.u > .3), "hiv"), (seam(.5), "ochreT"), (edge(1.1, "left", "right", "top"), "ochreT"), (lambda g: (np.abs(np.abs(g.u - .30) * g.S - 2.2) < .5), "ochreT")]
    S.add(T, vm, (.36, .985), (.07, .93), off=2.2, disp=plus(lambda g: 1.1 * (1 - g.u) ** 2, folds(4, .0)), back="leather")
    for v, u in ((.17, .60), (.83, .60), (.17, .76)): o = surface_frame(b.torso(more=3.2), u, v, wu); box(S, o, 3.2, 3., 1.7, ["ochre", (lambda g: (g.Y > .2) & (g.Y < 1.), "ochreT"), (lambda g: g.d < .75, "ochreT"), (lambda g: np.hypot(g.X, g.Y) < .9, "steel")])
    o = surface_frame(b.torso(more=3.4), .80, .83, wu); box(S, o, 2., 4., 1.8, ["dark", (lambda g: g.Y > 1.4, "hot"), (lambda g: (g.Y < 0) & ((g.Y % 1.8) < .9), "steel")])  # Radio.
    # Belt, tools, carabiners.
    BT = b.torso(more=3.4); S.add(T, ["leather", (edge(.8, "top", "low"), "goldt")], (.235, .335), off=2.9); o = surface_frame(BT, .285, .0, b.hips.u); box(S, o, 4.2, 3.4, 1.4, ["steel", (lambda g: g.d < .9, "dark"), (lambda g: (np.abs(g.X) < 1.6) & (np.abs(g.Y) < 1.), "hot")])
    for v, m, w in ((.12, "leather", 3.), (.20, "ochre", 2.8), (.88, "leather", 3.), (.80, "leather", 2.6)): o = surface_frame(BT, .23, v, b.hips.u); o.o = o.o + o.f * 1.2; box(S, o, w, 3.8, 2.2, [m, (lambda g: g.Y > 1.2, "ink"), (lambda g: np.hypot(g.X, g.Y - .8) < 1., "goldt"), (lambda g: g.d < .6, "ink")])
    for v, l, m in ((.15, 11, "steel"), (.185, 8, "ochre"), (.86, 10, "steel")): o = surface_frame(BT, .20, v, b.hips.u); S.tube([o(3, 0), o(3.6, -l * .5), o(4, -l)], [.9, .9, 1.2], m); box(S, Frame(o(4, -l), o.f, o.u), 1.7, 1.2, .8, m)
    # The rope, slung across: four turns that lie side by side.
    for i in range(4):
        d = (i - 1.5) * 3.3
        ring = []
        for t in np.linspace(0, 2 * math.pi, 19):
            r = math.cos(t); f = math.sin(t); y = -13.5 - r * 12.5 + d * (.9 if abs(r) < .8 else .5); ring.append(b.chest(f * (10.4 + (.8 if i in (1, 2) else 0)) + .6, y, r * (14.6 + (i % 2) * .5)))
        S.rope(ring, 1.4, "ropeA", "ropeB", 4.6)
    # Scarf at the throat.
    a = np.linspace(0, 2 * math.pi, 13); [S.add(loft([b.chest(math.cos(q) * r * .92 + .8, y + math.sin(q + 1) * .8, math.sin(q) * r) for q in a], [h] * 13, [h * .8] * 13, front=wu), "sage", disp=lambda g: .35 * np.sin(g.V * 12.6 + g.s * .5)) for r, y, h in ((6.8, 1., 2.3), (7.6, -2.4, 2.6))]
    # --- Arms.
    for q in "rl":
        u, f = b.upper(q, r=(5.4, 5.6, 4.8, 4.1)), b.fore(q, r=(4.2, 4.8, 4.0, 3.2)); S.add(u, ["sage", (seam(.5), "sageL")], (-1, 2), disp=wrinkles(.95, .7, 3)); S.add(f, "sage", (-1, 2))
        S.add(u, ["ochre", (edge(1.1, "low"), "ochreT"), (lambda g: np.abs(g.u - .64) * g.S < 1.3, "hiv")], (-.9, .62), off=1.5, back="leather", disp=lambda g: .8 * np.maximum(g.u, 0))
        S.add(f, ["leather", (edge(.8, "top", "low"), "goldt")], (.10, 1.0), off=1.0); S.add(f, ["steel", (edge(1.0), "dark"), (lambda g: (np.abs(g.v - .5) * g.T < 1.) & (np.abs(g.u - .5) < .3) & (np.abs(g.u - .5) > .09), "hot"), (lambda g: (np.abs(np.abs(g.v - .5) - .34) * g.T < .8) & (np.abs(np.abs(g.u - .5) - .36) * g.S < .8), "goldt")], (.14, .94), (.22, .82), off=2.0, disp=bulge(.5), back="ink")
        S.add(f, ["leather", (lambda g: np.abs(g.V) * g.T < 1.3, "goldt")], (.30, .39), (-.3, .3), off=2.1); S.add(f, ["leather", (lambda g: np.abs(g.V) * g.T < 1.3, "goldt")], (.68, .77), (-.3, .3), off=2.)
        for at, rr, c in ((.42, 6.6, .74), (.14, 8.0, .74)):
            sf = b.limb("upper", q); fr = Frame(b.on("upper", q, at), unit(V(-.25 if q == "r" else .35, .62, .72)), sf.u); S.add(ball(fr, rr, rr, rr), ["ochre", (edge(1.2, "cut"), "steel"), (lambda g, rr=rr: (np.abs(g.y + rr * .18) < .9) & (rr > 7), "hazard"), (lambda g, rr=rr: (np.hypot(np.abs(g.z) - 3.6, g.y - 2.4) < .9) & (rr > 7), "goldt")], (.04, .96), (-.27, .27), cut=lambda g, rr=rr, c=c: np.minimum(rr * c + g.y, g.x - .8), back="ink")
    # --- Chain: coil in the low hand, over the back, round the head and out to the hook.
    R, L = b.wr["r"], b.wr["l"]; dR = unit(R - b.el["r"]); gr, gl = R + dR * 4.2 + V(1, 0, 2.6), L + unit(L - b.el["l"]) * 4.4 + V(0, 0, 2.4)
    if chains: chains(S, b, gr, gl)
    else:
        H0 = V(84, 101, 34); S.chain([gr, gr + V(8, 13, -2), gr + V(30, 21, -10), gr + V(62, 20, -6), gr + V(92, 12, 8), V(82, 122, 22), H0 + V(0, 10, 0)], "steel", 5.2, .78, 1.8); hook(S, Frame(H0, unit(V(-.25, 0, 1)), unit(V(-.24, 1, 0))), 1.12)
        S.chain([gr + V(-2, -3, 1), gr + V(-9, -14, 4), gr + V(-10, -34, -6), V(-38, 72, -14), V(-26, 56, -16)], "steel", 4.8, .72, 1.7)
        for i in range(3): a = np.linspace(-.4, 2 * math.pi - .4, 15); S.chain([gl + V(math.cos(t) * (5.4 + i * 1.3) + 1, -9.5 - i * 1.6 + math.sin(t) * (9.5 + i * 1.9), 1.5 + i * 1.6 + math.cos(t) * 1.5) for t in a], "steel" if i % 2 == 0 else "dark", 4.6, .74, 1.6)
        S.chain([gl + V(3, -20, 4), gl + V(8, -34, 6), gl + V(2, -50, 8), gl + V(-8, -63, 14), gl + V(-20, -69, 20), gl + V(-32, -67, 22), gl + V(-40, -70, 18)], "steel", 4.6, .7, 1.6)
    hand(S, R, dR, (.5, -.1, .8), "navy", curl=(64, 66, 70, 74), thumb=8, k=1.14, back="navy"); hand(S, L, L - b.el["l"], (-.5, .1, .8), "navy", curl=(64, 66, 70, 74), thumb=8, side=-1, k=1.14)
    # --- Head: hard hat over a silver visor.
    H = b.head; S.add(ball(H, 8.2, 9., 7.8), "ink"); S.add(ball(H, 8.9, 9.4, 8.3), "sage", (.35, .92), (.18, .82), back="ink")
    V0 = Frame(H(.6, -1.2), H.f, H.u); S.add(ball(V0, 9.4, 9., 8.6, lambda x, y, z: (np.minimum(x, 8.6 + y * .06), y, z)), ["visorT", (mark(V0.o, (7.2, 5.), (2.2, -6.8), .85), "hot")], (.06, .95), (-.31, .31), cut=lambda g: g.x - 1.4)
    S.add(loft([H(2.2, -8.4, 7.6), H(6.8, -9., 4), H(8.2, -9.2, 0), H(6.8, -9., -4)], [1.3, 1.4, 1.4, 1.3], front=H.u), "sage")
    D = Frame(H(-.4, 3.), H.f, H.u); S.add(ball(D, 10.4, 8.6, 9.6), ["sage", (lambda g: (np.abs(g.z) < 1.5), "ochre"), (lambda g: np.abs(np.abs(g.z) - 1.9) < .5, "ochreT"), (lambda g: (np.abs(np.abs(g.z) - 5.4) < .5) & (g.y > 2.6), "sageL")], (0, .5)); br = np.linspace(0, 2 * math.pi, 25)
    S.add(cloth([[D(math.cos(t) * 9.6, .8, math.sin(t) * 9.), D(math.cos(t) * (13.4 if math.cos(t) > 0 else 10.8), -.5, math.sin(t) * 10.4)] for t in br]), ["ochre", (edge(.8, "low"), "ochreT")], back="leather"); S.add(loft([D(math.cos(t) * 10.5, 1.1, math.sin(t) * 9.7) for t in br], 1.15), "ochre")
    lamp = Frame(D(9.6, 4.6), unit(H.f + H.u * .25), H.u); box(S, lamp, 2.6, 2.1, 1.9, ["steel", (lambda g: (np.abs(g.X) < 1.6) & (np.abs(g.Y) < 1.1), "white")])
    for sg in (1, -1): fr = Frame(H(-.6, -2.4, 8.8 * sg), H.s * sg, H.u); S.plate(fr, [(3.8 * math.cos(a), 4.2 * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 15)[:-1]], ["ochre", (lambda g: np.hypot(g.X, g.Y) < 2.3, "leather")], 2.2, 1.4)
    return S, "5d6672"
