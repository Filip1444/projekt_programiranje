"""The five who built the Span with Tether, at the size of the game. Who they are: DEBUG/docs/global/crew.md.

Made exactly like the runners (outfits.py): a build, a way of moving, loose cloth and dress(S, b, c).
What marks them as one crew with Tether: a black harness with yellow stitching, something in safety
yellow, and the broken line of light in his amber. What tells them apart, even as black shapes:
height, what is on the head, and the tool of the trade.
Rebuild: py DEBUG/art/global/source/build.py crew   (or a single name)
"""
from outfits import *
from outfits import _tail, _loop

CREW = {}
def worker(name, **k):
    def keep(f): CREW[name] = dict(k, dress=f, name=name); return f
    return keep

LIGHTS = {"tL": "5a4632", "tS": "8a7a58"}
def lights_out(S, b, im): return dim(S, im, b.pose["out"], LIGHTS)
def idle(b): return bool(b.pose.get("staff"))

def harness(S, b, T, off=1.7, chest=True):
    """The same on everybody: thigh loops, a belt with a lit karabiner, a strap across the chest."""
    for q in "lr": S.add(b.thigh(q), ["tK", (lambda g: np.abs(g.u - .5) * g.S < .5, "tMt")], (.36, .50), off=off - .4)
    S.add(T, ["tK", (lambda g: np.abs(g.u - .5) * g.S < .45, "tMt")], (.26, .37), off=off)
    if chest: S.add(T, [None if False else "tK", (lambda g: np.abs((g.v - .25) * g.T + (g.u - .5) * g.S * 1.1) < .5, "tMt")], (.38, .95), (.02, .5), off=off, cut=lambda g: 1.7 - np.abs((g.v - .5) * g.T * 1.0 - (g.u - .5) * g.S * 1.1))
    S.add(ball(Frame(b.hips(5.6 * b.g, 3., 1.4), b.hips.f, b.hips.u), 1., 1.5, 1.5), "tC"); S.dot(b.hips(5.9 * b.g, 3., 1.4), "tL", .75, 1.)

def visor(S, D, p=((2.7, 2.4), (2., .4)), q=((1.2, -1.2), (.5, -3.6)), r=(6.1, 5.9, 5.5), o=(.7, -1.), m="tV", w=.8, side=.33):
    S.add(ball(Frame(D(*o), D.f, D.u), *r), [m, (seg(*p, w), "tL"), (seg(*q, w), "tL")], (.04, .96), (-side, side), cut=lambda g: g.x + .2)

def rope(S, pts, thick=1.1, a="rope", b="wRd"): S.add(loft(pts, thick), [a, (lambda g: ((g.s / 2.6 + g.v) % 1) < .34, b)], (-.3, 1.3), step=.25)
def ground(p, low=1.): return [V(q[0], max(q[1], low), q[2]) for q in p]

mat("wRd", "2e1a10 5c3c1e 9a7040 c49a60 e8c890"); mat("wG", "0c0f18 1b2230 303a4c 4e5c72 8494aa", rim="5a7890")


# --- Oren: the welder ----------------------------------------------------------------------
mat("oL", "24130f 4a281a 7c4a2c ac7444 dcac74", rim="d08a4a"); alias("oLt", "oL", 1.7, cuts=(-1, .1, .5, 1.1)); mat("oA", "3a2418 6e4a30 a87c52 d2a878 f2d8ae", rim="e0a860"); alias("oAt", "oA", 1.7, cuts=(-1, .1, .5, 1.)); mat("oK", "08080e 15161f 292b38 474a5a 80849a", "metal", 1.3, rim="d08a4a"); mat("oB", "3a0f10 6e2018 a83c24 d8643a ffa878", "metal", 1.2, rim="ff9a5a"); mat("oH", "0a0a10 14141c 20202a 32323e 4a4a58", weight=1.2)

@worker("oren", role="THE WELDER", accent="d98e52", fade=lights_out, size=dict(girth=1.24, sh=8.6, thigh=13.4, shin=13.2, trunk=12.6, upper=9.6, fore=8.8, neck=7.4, hand=.92, waist=4.4),
        style=dict(defeat="oren", low=8, lean=22, stride=.86, arms=34, back=2, elbow=70, holds=dict(staff=True), sit=dict(lean=-2, head=4, nupper=4, nfore=44, fupper=20, ffore=62, sway=3), idle=dict(nupper=-18, nfore=6, nout=.3, fupper=20, ffore=62, lean=2, nthigh=-15, nshin=-15, fthigh=19, fshin=8)),
        cloth=dict(apron=Cloth(lambda b: [b.hips(7., 4.4, s) for s in (6.2, 2., -2., -6.)], 21, 6, 1.15, drag=1., flut=1.4, turn=3.), hose=Cloth(lambda b: [b.hips(-4., 4., 7.4)], 12, 6, drag=1., flut=1., bend=.3)))
def oren(S, b, c):
    T, C, D = b.torso(), b.chest, b.head; k = b.pose["phase"]; dead = down(b)
    for q in "lr":
        S.add(b.thigh(q), "wG", (-1, 2)); S.add(b.shin(q), "wG", (-1, 2)); S.add(b.shin(q, r=(5.4, 6., 6., 6., 6.4)), ["oL", (edge(.9, "low"), "oLt"), (lambda g: (np.abs(g.v - .25) * g.T < .6) & ((g.s % 2.6) < 1.3), "goldt")], (.42, .98), back="oH"); boot(S, b.an[q], b.toe[q], "oL", "tK", k=b.size["foot"] * 1.16, up=b.top[q], detail=[(lambda g: g.U > .62, "tC")])
    # Two bottles on the back, one in the crew's yellow.
    for z, m, y in ((3.6, "tM", 0), (-3.2, "oB", 2.2)):
        S.add(loft([C(-11.6, -17 + y, z), C(-10.6, 1. + y, z)], 3.9), [m, (lambda g: np.abs(g.u - .74) < .06, "tS"), (lambda g: g.u < .10, "oK")], (-.6, 1.8)); S.add(loft([C(-10.4, 3. + y, z), C(-10.4, 6.6 + y, z)], 1.3), "tC", (-.4, 1.4)); S.add(ball(Frame(C(-10., 6. + y, z), C.f, C.u), 2.2, 1.1, 2.2), "goldt")
    S.add(T, "oL", (-1, 2)); S.add(T, ["tM", (edge(.9, "low"), "tMt"), (lambda g: np.abs(g.u - .36) < .10, "tS")], (.66, .97), (.0, 1.), off=1.2); S.add(T, ["oA", (edge(.9, "left", "right", "top"), "oAt")], (.30, .82), (-.24, .24), off=2.2, back="oL"); harness(S, b, T, 2., False)
    S.add(surf(c["apron"]), ["oA", (edge(1., "low", "left", "right"), "oAt"), (lambda g: np.hypot((g.u - .62) * g.S, (g.v - .4) * g.T) < 1.4, "oL"), (lambda g: np.hypot((g.u - .34) * g.S, (g.v - .7) * g.T) < 1., "oH")], back="oL", step=.3)
    # The hose, from the bottle to the torch.
    a = C(-10.4, 5., 3.6)
    if idle(b): w = b.grip("l"); rope(S, [a, C(-9.5, -4, 7), b.hips(-5, 2, 8.6), b.hips(2., -2.6, 9.4), lerp(b.hips(6, 0, 8), w, .55) - V(0, 2.5, 0), w], .85, "oB", "oH")
    elif dead: g = b.pose["loose"]; w = lerp(b.grip("l"), V(27, 1.5, 9), min(1, g * 1.5) ** 2); rope(S, ground([a, lerp(a, w, .3) - V(3, 7, -5), lerp(a, w, .6) - V(0, 9, -5), lerp(a, w, .85) - V(0, 3, -2), w], 1.), .85, "oB", "oH")
    else: h = c["hose"][0]; rope(S, [a, lerp(a, h[0], .5) - C.f * 2.4 + C.s * 2, *h[::2]], .85, "oB", "oH")
    for q in "lr":
        u, f = b.upper(q, r=(5.4, 5.8, 5.2, 4.8)), b.fore(q, r=(5., 5.4, 5.2, 5.)); S.add(u, "oL", (-1, 2)); S.add(ball(Frame(b.sh[q] + V(0, .2, 0), C.u, C.f), 4.2, 4.4, 4.2), ["tM", (edge(.9, "low"), "tMt")], (0, .52)); S.add(f, "oL", (-.3, .4)); S.add(f, ["oA", (edge(1., "top"), "oAt"), (lambda g: (np.abs(g.v - .5) * g.T < .6), "oLt")], (.16, 1.04), off=1.1, back="oH"); S.add(b.fist(q, "oA"), "oA", (-1, 2))
    d = unit(b.wr["l"] - b.el["l"]); up = unit(b.pole["al"] * -1); o = b.grip("l"); lit = 1 - b.pose["out"]
    if idle(b) or b.pose["gun"] or dead:  # The torch.
        if idle(b): d = unit(d * .75 + V(.5, .25, 0))
        if dead: g = min(1, b.pose["loose"] * 1.5) ** 2; o = lerp(o, V(28, 1.6, 9), g); d = unit(lerp(d, V(1, .06, 0), g)); up = V(0, 1, 0)
        S.add(loft([o - d * 2, o + d * 5, o + d * 7.6 + up * 1.4], [1.1, 1., .8]), ["tC", (lambda g: g.u < .35, "goldt")], (-.5, 1.3), dz=1.)
        if lit > .5: S.flame(o + d * 8.4 + up * 1.8, unit(d + up * .3), (9 if b.pose["gun"] else 4.4) * lit, 3.2, int(round(k * 24)), 2, z=1.4); S.dot(o + d * 9 + up * 1.8, "white", .9, 2.2)
        elif dead: smoke(S, o + d * 8, k, 2)
    # The mask: a slab with one narrow window, a leather cap behind it.
    S.add(loft([C(0, -2), C(.4, 1.4), D(.2, -4.4)], [5., 4.8, 4.8], [6., 5.4, 5.], front=C.f, up=1), "oA"); S.add(ball(D, 6.6, 7., 6.4), ["oL", (lambda g: np.abs(g.z) < .6, "oLt")]); S.add(ball(Frame(D(-.4, .6, 6.), D.s, D.u), 1.5, 2.4, 2.4), "tMt")
    S.add(ball(Frame(D(1.4, -1.6), D.f, D.u), 7.2, 9.2, 7.2, lambda x, y, z: (np.minimum(x, 5.4 + .12 * y), y, z * (1 - .26 * np.clip(-y, 0, 9) / 9))), ["oK", (lambda g: (np.abs(g.y - 2.6) < 2.) & (np.abs(g.z) < 5.4) & (g.x > 0), "oH"), (seg((4., 2.6), (1.6, 2.6), .8), "tL"), (seg((.0, 2.6), (-3., 2.6), .8), "tL"), (lambda g: np.abs(g.y - 6.6) < .8, "tMt"), (edge(.8, "cut"), "tMt")], (.02, .98), (-.32, .32), cut=lambda g: g.x - .2, back="oH")


# --- Ines: the knots -----------------------------------------------------------------------
mat("iD", "0e1630 1e2f5c 38538e 6483bc a4c0e6", rim="6a90d8"); alias("iDt", "iD", 1.6, cuts=(-1, .1, .5, 1.1)); mat("iW", "50342e 987060 d8b496 f6e2c4 fffbea", rim="ffc88a"); alias("iWt", "iW", 1.6, cuts=(-1, .1, .4, 1.)); mat("iR", "43170f 84301c c4532c ee8650 ffc592", rim="ff9a5a")

@worker("ines", role="THE KNOTS", accent="f0d8a8", fade=lights_out, size=dict(girth=.92, sh=6.4, thigh=15., shin=14.8, trunk=12.6, neck=8.2, hand=.66),
        style=dict(defeat="ines", low=5, lean=30, stride=1.04, arms=48, back=-2, elbow=80, holds=dict(staff=True), sit=dict(lean=8, head=8, nupper=18, nfore=70, fupper=22, ffore=74, sway=6), idle=dict(nupper=6, nfore=62, nout=.22, fupper=16, ffore=70, lean=2, head=7)),
        cloth=dict(tails=Cloth(_tail((-1., 5., 0), 1.9), 21, 8, 1.35, drag=4.4, flut=13, turn=5.), end=Cloth(lambda b: [b.hips(-5., 1., 5.)], 20, 9, drag=1.8, flut=3., bend=.08)))
def ines(S, b, c):
    T, C, D = b.torso(), b.chest, b.head; dead = down(b); g = c["tails"]
    # The wrap's two tails start at the knot behind the head.
    move = D(-7.6, 2.4, 1) - (g[0][0] + g[-1][0]) / 2; tail_ = np.array([[p + move * max(0, 1 - j / 5) for j, p in enumerate(col)] for col in g]); ribbon(S, tail_, ["iR", (edge(1.4, "low"), "iWt"), (lambda q: np.abs(q.S - q.s - 4.) < .7, "iWt")], "iR", back="same")
    for q in "lr":
        S.add(b.thigh(q), "iD", (-1, 2)); S.add(b.shin(q), "iD", (-1, 2)); S.add(ball(Frame(b.kn[q] + b.pole["l" + q] * 1.2, b.pole["l" + q], b.hip[q] - b.an[q]), 1.8, 2.5, 2.4), "tMt"); S.add(b.shin(q), ["iWt", (lambda g: ((g.s + g.t * .3) % 2.6) < .8, "wRd")], (.50, .94), off=.8); boot(S, b.an[q], b.toe[q], "iR", "tK", k=b.size["foot"], up=b.top[q])
    S.add(T, "iD", (-1, 2)); S.add(T, ["tM", (edge(.8, "low", "left", "right"), "tMt"), (lambda g: np.abs(g.u - .3) < .08, "tS")], (.52, .96), (.06, .94), off=.9, back="tK"); harness(S, b, T, 1.4, False)
    # Rope: slung across in thick turns, and a great coil on the back.
    left = 1 - (b.pose["loose"] if dead else 0)
    for i in range(3):
        d = (i - 1) * 2.1; rope(S, [C(math.sin(t) * 7.2 + .4, -6.6 - math.cos(t) * 6.6 + d * (.9 if abs(math.cos(t)) < .8 else .5), math.cos(t) * (8. + (i % 2) * .4)) for t in np.linspace(0, 2 * math.pi, 17)], 1.05)
    f = Frame(C(-7.6, -14., 7.4), C.s, C.u)
    for i in range(4):
        if i < round(left * 4): _loop(S, Frame(f((i - 1) * .9, -.2 * i, .3 * (i % 2)), f.f, f.u), 8.4 - .7 * (i % 2), ["rope", (lambda g, i=i: ((g.s / 2.6 + g.v + i * .3) % 1) < .34, "wRd")], .95, 23, .86)
    S.add(loft([f(.8, 6.8, 0), f(.8, 9.8, 0)], 1.9), "tMt", (-.3, 1.3))
    if dead and left < 1:
        k = 1 - left; a = f(0, -6, 0); rope(S, ground([a, lerp(a, V(-12, 1, 8), .6) - V(2, 0, 0)] + [V(-12 - 23 * k * x, 1.1 + max(0, math.sin(x * 11)) * 2.6 * k, 8 + 3 * math.cos(x * 11)) for x in (.05, .2, .35, .5, .65, .8, 1.)]), .95)
    else: e = c["end"][0]; rope(S, [f(0, -8, 0), *e[1:]], .9); S.add(ball(Frame(e[-1], (0, 0, 1), (0, 1, 0)), 1.8, 1.9, 1.8), ["rope", (lambda g: np.abs(g.y) < .5, "wRd")])
    for q in "lr":
        u, a = b.upper(q), b.fore(q); S.add(a, ["iWt", (lambda g: ((g.s + g.t * .3) % 2.5) < .7, "wRd")], (-1, 2)); S.add(u, "iD", (-1, 1.05), off=.5); S.add(u, "iDt", (.80, 1.0), off=1.); S.add(b.fist(q, "leather"), "leather", (-1, 2))
    if idle(b):  # Never still: a bowline half tied between two hands.
        r, l = b.grip("r"), b.grip("l"); w = math.sin(2 * math.pi * b.pose["phase"]) * .8; m = lerp(r, l, .5) + V(2.4, 4.2 + w, 3); rope(S, [r - V(1, 8, 0), r, m + V(-1.5, 0, 0), m + V(1.6, 2.2, 0), m + V(2.6, -1, 0), m + V(0, -2, 1), l + V(1, 0, 2), l + V(2.4, -6, 1), l + V(1.6, -11 - w, 1)], .8)
    if b.pose["gun"]:  # A weighted throwing line.
        d = unit(b.wr["l"] - b.el["l"]); o = b.grip("l"); rope(S, [b.grip("r"), lerp(b.grip("r"), o, .5) - V(0, 4, 0), o, o + d * 6 + V(0, 1, 0), o + d * 11], .8); S.add(ball(Frame(o + d * 13, (0, 0, 1), (0, 1, 0)), 2.4, 2.4, 2.4), ["tMt", (lambda g: np.abs(g.y) < .6, "tK")])
    S.add(loft([C(0, -1.6), C(.2, 1.4), D(.2, -4.6)], [3.8, 3.4, 3.8], [4.6, 3.8, 3.8], front=C.f, up=1), "iD")
    # A cloth wound round the head and tied behind it, a visor under it.
    S.add(ball(D, 6., 6.6, 5.7), "tK"); visor(S, D, r=(6.2, 6.1, 5.5)); S.add(ball(Frame(D(-.5, 1.4), unit(D.f + D.u * .22), unit(D.u - D.f * .22)), 7.1, 6.7, 6.5), ["iR", (lambda g: np.abs(((g.y * 1.1 + np.abs(g.z) * .5) % 3.2) - 1.6) < .42, "iWt"), (edge(1.1, "cut"), "iWt")], (0, .72), cut=lambda g: np.maximum(g.y - .3, -g.x - 1.) + 0, back="tK"); S.add(ball(Frame(D(-7.4, 2.2, .6), D.f, D.u), 2.4, 2.8, 2.6), ["iR", (lambda g: np.abs(g.y - g.z * .6) < .5, "iWt")])


# --- Hollis: the lifting -------------------------------------------------------------------
mat("hO", "161a12 2c3422 4c5a38 76885a aebc88", rim="a8b868"); alias("hOt", "hO", 1.6, cuts=(-1, .1, .5, 1.1)); mat("hG", "20202c 3c3e50 646a80 98a0b4 d4dae6", rim="7a90b0"); mat("hW", "2c1810 5a3420 8e5c36 bc8a58 e4bc8a", rim="c08a5a")

def _maul(S, a, d, side, long=46.):
    """The long hammer that drives the pins home. a is the foot of the handle, d the way up."""
    z = a + d * long; S.add(loft([a, z], 1.15), ["hW", (lambda g: g.u < .16, "tK"), (lambda g: (np.abs(g.u - .8) < .035), "tMt")], (-.5, 1.2), step=.25); h = z - d * 2.; S.add(loft([h - side * 6., h - side * 4., h + side * 4., h + side * 6.], [3.4, 3.9, 3.9, 3.4], front=d, power=3.4), ["tC", (lambda g: (g.u > .36) & (g.u < .64), "tM"), (lambda g: (g.u < .10) | (g.u > .90), "tC")], (-.15, 1.15), step=.3)

@worker("hollis", role="THE LIFTING", accent="a9bc6c", fade=lights_out, size=dict(girth=1.34, sh=10., thigh=16.4, shin=16., trunk=15.2, waist=5., upper=11.4, fore=10.2, neck=8.4, foot=.74, hand=1., hip=3.8),
        style=dict(defeat="hollis", hang=42, low=12, lean=20, stride=.84, arms=34, back=0, elbow=70, holds=dict(nupper=-6, nfore=128, nout=.30, staff=True), sit=dict(lean=6, head=4, nupper=22, nfore=36, fupper=26, ffore=40, sway=2), idle=dict(fupper=2, ffore=18, fout=.3, lean=0)),
        cloth=dict(chain=Cloth(lambda b: [b.hips(-6.6, 3., 7.)], 14, 7, drag=.9, flut=1., bend=.05)))
def hollis(S, b, c):
    T, C, D = b.torso(), b.chest, b.head; dead = down(b); link = lambda g: (g.s % 2.8) < 1.2
    for q in "lr":
        S.add(b.thigh(q), "hO", (-1, 2)); S.add(b.shin(q, r=(4.8, 5.4, 5.4, 5., 5.)), ["hO", (edge(1., "low"), "hOt")], (-1, 1.04)); S.add(ball(Frame(b.kn[q] + b.pole["l" + q] * 2., b.pole["l" + q], b.hip[q] - b.an[q]), 2.8, 3.8, 3.6), ["tM", (lambda g: np.abs(g.y) < .6, "tK")]); boot(S, b.an[q], b.toe[q], "hW", "tK", k=b.size["foot"] * 1.04, up=b.top[q], detail=[(lambda g: g.U > .62, "tC")])
    if dead or not idle(b):
        k = b.pose["loose"] if dead else 0; m = C(-8.2, -8, 0); d = unit(C.u * .86 - C.f * .42); a, w = m - d * 22, unit(np.cross(d, V(0, 0, 1)))
        if k > 0: g = min(1, k); hand_ = lerp(b.grip("r"), b.grip("l"), .5); foot = V(hand_[0] + 3, 4.4, 3); a2, d2 = foot + V(0, 40, 0), V(-.06, -1, 0); a, d, w = lerp(a, a2 - V(0, 40 - max(26., hand_[1] + 6 - 4.4), 0), g), unit(lerp(d, d2, g) + V(.3 * g * (1 - g), 0, 0)), unit(lerp(w, V(1, 0, 0), g)); _maul(S, a, d, w, lerp(46, max(26., hand_[1] + 6 - 4.4) + .6, g))
        else: _maul(S, a - d * 8 * (b.pose["hold"] is not None), d, w)
    S.add(T, "hG", (-1, 2)); S.add(T, ["tM", (lambda g: np.abs(g.u - .34) < .07, "tS"), (lambda g: np.abs(np.abs(g.v - .5) - .26) * g.T < .9, "tS"), (edge(1., "low", "left", "right"), "tMt"), (lambda g: ((g.u * g.S) % 4.6) < .6, "tMt")], (.40, .97), (.05, .95), off=2., back="tK"); harness(S, b, T, 2., False)
    p = c["chain"][0]; S.add(loft(p, 1.), ["tC", (link, "tK")], (0, 1), step=.25); S.add(loft([p[-1], p[-1] - V(0, 2.4, 0), p[-1] + V(2.4, -4.4, 0), p[-1] + V(4.4, -2.4, 0)] if p[-1][1] > 6 else [p[-1], p[-1] + V(-2, .4, 0), p[-1] + V(-4.4, 1.2, 0), p[-1] + V(-3.6, 3.4, 0)], [1.3, 1.5, 1.4, .6]), "tMt", (-.3, 1.2))
    for q in "lr":
        u, f = b.upper(q, r=(6.4, 6.6, 5.6, 5.)), b.fore(q, r=(4.8, 5.6, 5., 4.4)); S.add(u, ["hG", (edge(1., "low"), "hOt")], (-1, 1.)); S.add(ball(Frame(b.sh[q] + V(0, .4, 0), C.u, C.f), 4.8, 5.2, 5.), ["tM", (edge(1., "low"), "tMt")], (0, .5)); S.add(f, "hG", (-.4, 2)); S.add(f, ["leather", (lambda g: np.abs(g.u - .5) < .10, "goldt")], (.42, .98), off=.9); S.add(b.fist(q, "leather"), "leather", (-1, 2), dz=2. if q == "r" and idle(b) else 0.)
    if idle(b):  # Over the shoulder, as if it weighed nothing.
        g = b.grip("r"); d = unit(V(-.80, .60, 0)); _maul(S, V(*g) - d * 13 + V(0, 0, 2), d, unit(np.cross(d, V(0, 0, 1))), 44)
    if b.pose["gun"]:  # A rivet gun, on one arm.
        d = unit(b.wr["l"] - b.el["l"]); up = unit(b.pole["al"] * -1); o = b.grip("l"); S.add(loft([o - d * 4 + up * 1.4, o + up * 1.4 + d * 7, o + up * 1.4 + d * 9], [2.5, 2.5, 1.5], front=up, power=3), ["tM", (lambda g: np.abs(g.u - .55) < .08, "tK")], (-.2, 1.2), dz=1.); S.add(loft([o + up * 1.4 + d * 9, o + up * 1.4 + d * 13], 1.), ["tC", (lambda g: g.u > .7, "tL")], (-.2, 1.2), dz=1.)
    # A head sunk between the shoulders: collar, ear defenders, a low hat with a wide peak.
    S.add(loft([C(0, -3), C(.4, 2.4), D(.2, -3.6)], [6.4, 6.2, 5.8], [8., 6.8, 6.], front=C.f, up=1), ["hO", (edge(1., "low"), "hOt")]); S.add(ball(D, 6.3, 6.4, 6.), "tK"); visor(S, D, ((2.8, 1.6), (2.2, .2)), ((1.4, -1.), (.7, -3.)), (6.5, 5.7, 5.9), (.7, -1.2))
    S.add(ball(Frame(D(-.2, .8), D.f, D.u), 7.6, 6.4, 7.2), ["hG", (lambda g: np.abs(np.abs(g.z) - 2.4) < .5, "wG")], (0, .54), cut=lambda g: g.y); S.plate(Frame(D(7.4, 1.6), unit(D.u + D.f * .16), D.f), [(-5.6, -4.6), (5.6, -4.6), (4.6, 2.2), (2., 3.8), (-2., 3.8), (-4.6, 2.2)], "hG", 1.2, 1.); S.add(loft([D(math.sin(t) * .6 - .4, 7.6 * math.cos(t) + .4, 7.8 * math.sin(t)) for t in np.linspace(-1.5, 1.5, 11)], .8), "tMt")
    S.add(ball(Frame(D(-.4, -.8, 6.8), D.s, D.u), 2.6, 3.9, 3.7), ["tM", (lambda g: np.hypot(g.y, g.z) < 1.9, "tK"), (lambda g: np.hypot(g.y, g.z) < .8, "tMt")])


# --- Greta: the plans ----------------------------------------------------------------------
mat("gC", "3a4252 6c7888 a4b0ba d6dedc fbfdf4", rim="b8d0dc", cuts=(.17, .37, .60, .95)); alias("gCt", "gC", 1.6, cuts=(-1, -1, .4, .9)); mat("gB", "10202a 1e3a46 34606a 5c8e92 9cc4c0", rim="6ab0b4"); mat("gP", "5a5a72 9c9cb0 dcdad0 f6f2e0 ffffff"); mat("gI", "1c3a78 2c5aa8 4c86d8 88b8f4 c8e4ff", weight=1.4)

def _staff(S, a, z):
    """A levelling staff: yellow and black by the hand's breadth."""
    S.add(loft([a, z], 1.25, front=(0, 0, 1), power=3.6), ["tM", (lambda g: (g.s % 9.) < 4.5, "tK"), (lambda g: g.u > .965, "tC"), (lambda g: g.u < .03, "tC")], (-.2, 1.2), step=.25)

@worker("greta", role="THE PLANS", accent="dbe4e2", fade=lights_out, size=dict(girth=.92, sh=6.6, thigh=16.2, shin=16., trunk=13.8, upper=10.4, fore=9.4, neck=8.6, foot=.6),
        style=dict(defeat="greta", hang=20, low=8, lean=22, stride=.92, arms=30, back=-2, elbow=58, holds=dict(fupper=30, ffore=82, fout=.1, staff=True), sit=dict(lean=4, head=10, nupper=10, nfore=46, fupper=12, ffore=50, sway=1), idle=dict(nupper=-20, nfore=2, nout=.24, lean=4, head=2)),
        cloth=dict(coat=Cloth(lambda b: around(b.waist_frame(), np.linspace(1.02, .03, 15), -3., 5.6, 7.), 24, 7, 1.5, drag=2.8, flut=4)))
def greta(S, b, c):
    T, C, D = b.torso(), b.chest, b.head; dead = down(b)
    for q in "lr":
        S.add(b.thigh(q), "gB", (-1, 2)); S.add(b.shin(q), "gB", (-1, 2)); S.add(b.shin(q, r=(5., 5.4, 5.2, 4.6, 4.6)), ["tM", (edge(.9, "top"), "tMt")], (.42, 1.02), back="tK"); boot(S, b.an[q], b.toe[q], "tM", "tK", k=b.size["foot"] * 1.05, up=b.top[q])
    k = b.pose["loose"] if dead else 0
    if not idle(b):  # Across the back; when she falls it lies down beside her.
        m = C(-6., -8., -2.); d = unit(C.u * .8 + C.f * .5) if not b.pose["settle"] else unit(C.u * .9 + C.f * .1); h = 25.
        if dead: g = k ** 2; m = lerp(m, V(-6, 1.6, -9), g); d = unit(lerp(d, V(1, 0, 0), g)); h = lerp(25., 32., g)
        if b.pose["hold"] is not None: m = m - d * 12
        _staff(S, m - d * h, m + d * h)
    harness(S, b, T, 1.2, False); S.add(surf(c["coat"]), ["gC", (edge(1., "low"), "tMt"), (edge(.9, "left", "right"), "gCt"), (lambda g: np.abs(g.S - g.s - 4.2) < .8, "tS")], back="gB", step=.3)
    S.add(T, ["gC", (seam(.5, .5), "gCt")], (.34, .97), (.5, 1.5), off=1.2); S.add(T, ["tM", (edge(.9, "low"), "tMt")], (.72, .97), (0, 1), off=1.9); S.add(T, ["tK", (lambda g: np.abs(g.u - .5) * g.S < .45, "tMt")], (.28, .37), off=1.8); S.dot(b.hips(6.2, 3.4, 1.4), "tL", .9, 1.4)
    # Two rolled plans in their tubes, and the one that came out.
    for z, u, m, long in ((4., 0, "gP", 12.5), (.6, 3., "gB", 14.)):
        d = unit(C.u * .9 - C.f * .36); o = C(-6.8, -6 + u, z); S.add(loft([o - d * long, o + d * long * .8], 2.2), [m, (lambda g: (g.u > .90) | (g.u < .08), "tMt"), (lambda g: np.abs(g.u - .5) < .03, "tMt")], (-.25, 1.25))
    if dead and k > .3:
        g = min(1, (k - .3) / .7); x0 = 14; x1 = 14 + 22 * g; n = 7; S.add(cloth([[V(lerp(x0, x1, i / n), (1.2 if z > 5 else 5.6) + .7 * abs(math.sin(i * 1.1)), z + 6) for z in (3, 10)] for i in range(n + 1)]), ["gP", (lambda q: (np.abs((q.t % 5.) - 2.5) < .5), "gI")], step=.25); S.add(loft([V(x1, 5.4, 9), V(x1 + 1, 2.2, 17)], 1.8, front=(1, 0, 0)), ["gP", (lambda q: q.v % .5 < .1, "gI")], (-.2, 1.2))
    for q in "lr":
        u, a = b.upper(q, r=(4.8, 5., 4.4, 4.2)), b.fore(q, r=(4.2, 4.6, 4.8, 4.8)); S.add(u, "gC", (-1, 1.1)); S.add(a, ["gC", (edge(1.2, "low"), "tMt")], (-.3, .92), back="gB"); S.add(b.fist(q, "gB"), "gB", (-1, 2))
    if idle(b): g = b.grip("l"); _staff(S, V(g[0] + 1, 1, g[2] + 1), V(g[0] + 1, 78, g[2] + 1)); S.add(b.fist("l", "gB"), "gB", (-1, 2), dz=3.)
    if b.pose["gun"]:  # A line gun: it shoots the chalk line across the gap.
        d = unit(b.wr["l"] - b.el["l"]); up = unit(b.pole["al"] * -1); o = b.grip("l"); S.add(loft([o + up, o + up + d * 9], [1.2, 1.7], front=up), ["tM", (lambda g: g.u > .84, "tL")], (-.3, 1.1), dz=1.); S.add(loft([o - up * 2, o + up], 1.), "tK", (-1, 1))
    # A flat hat with a brim that keeps the rain off the paper.
    S.add(loft([C(0, -3), C(-.2, 1.8), D(-.4, -4.)], [5., 5., 5.], [6.4, 5.6, 5.4], front=C.f, up=1), ["gC", (edge(.9, "low"), "gCt")], (0, 1), (.08, .92), back="gB"); S.add(ball(D, 6., 6.6, 5.6), "gB"); visor(S, D, ((2.7, 1.8), (2.1, .1)), ((1.3, -1.2), (.5, -3.6)), (6.2, 5.8, 5.4), (.6, -1.2))
    F = Frame(D(-.4, 2.6), unit(D.f - D.u * .05), D.u); S.add(ball(F, 11.6, 1.2, 9.6), ["gC", (lambda g: g.y < -.75, "gB")]); S.add(loft([F(0, .4), F(0, 5.4), F(-.4, 6.2)], [6.6, 5.9, 3.], [6.2, 5.6, 2.8], front=F.f, up=1), ["gC", (lambda g: (g.u > .0) & (g.u < .50), "tM")], (0, 1.6))


# --- Pip: the signals ----------------------------------------------------------------------
mat("pN", "0e1a30 1c3454 345a80 5c88a8 9cc4d4", rim="6ab0d0"); mat("pO", "ff9a2e", "emit", 1.8); mat("pOl", "fff0b8", "emit", 1.6); mat("pF", "6a2a10 b0521a ec8a2c ffc05a ffecb0", rim="ffc860")

def _baton(S, o, d, dz=1.): S.add(loft([o - d * 1.6, o + d * 1.4], 1.), "tK", (-.5, 1), dz=dz); S.add(loft([o + d * 1.4, o + d * 9.6], [1.3, 1.1]), ["pO", (lambda g: np.abs(g.v - .25) < .12, "pOl")], (0, 1.6), dz=dz, cast=False)

@worker("pip", role="THE SIGNALS", accent="ffdc4a", fade=lambda S, b, im: dim(S, lights_out(S, b, im), b.pose["out"], {"pO": "5a2c1c", "pOl": "7a4a30"}), size=dict(girth=.95, sh=5.8, thigh=11.4, shin=11., trunk=10.6, waist=4., upper=8., fore=7.2, neck=6.2, foot=.62, hip=2.6, hand=.7),
        style=dict(defeat="pip", low=8, lean=30, stride=1.12, arms=58, back=0, elbow=84, sit=dict(lean=2, head=-2, nupper=-30, nfore=-10, fupper=-20, ffore=0, sway=14), idle=dict(nupper=-24, nfore=20, nout=.4, fupper=26, ffore=70, lean=-1, head=-3)),
        cloth=dict(coat=Cloth(lambda b: around(b.waist_frame(), np.linspace(1.02, .02, 12), .6, 5., 6.), 12.5, 5, 1.55, drag=2.2, flut=4), flag=Cloth(lambda b: [b.chest(-8.4, y, -1.4) for y in (23., 16.5)], 13, 7, 1., drag=5., grav=230., flut=12, turn=5., body=False)))
def pip(S, b, c):
    T, C, D = b.torso(), b.chest, b.head; dead = down(b); k = b.pose["loose"] if dead else 0
    # The pennant, on a whip that sways.
    if not (b.pose["tuck"] > .5): S.add(loft([C(-5.4, -7, -1.4), C(-7., 8, -1.4), C(-8.4, 24, -1.4)], [.8, .65, .5]), "tC", (-.2, 1.2), step=.25); S.add(surf(c["flag"]), ["pF", (lambda g: np.abs(g.v - .5) * g.T < .9, "tS")], step=.25, cut=lambda g: (g.S - g.s) - np.maximum(0, 1 - np.abs(g.v - .5) * 2) * 4.5)
    for q in "lr":
        S.add(b.thigh(q), "pN", (-1, 2)); S.add(b.shin(q), "pN", (-1, 2)); S.add(b.shin(q), ["tS"], (.18, .32), off=.6); boot(S, b.an[q], b.toe[q], "tC", "tK", k=b.size["foot"] * 1.22, up=b.top[q], detail=[(lambda g: g.U < .3, "tM")])
    harness(S, b, T, .9, False)
    S.add(surf(c["coat"]), ["tM", (edge(1., "low"), "tMt"), (lambda g: np.abs(g.S - g.s - 3.8) < .9, "tS"), (edge(.7, "left", "right"), "tMt")], back="tK", step=.3); S.add(T, ["tM", (seam(.5, .5), "tK"), (lambda g: np.abs(g.u - .52) < .06, "tS")], (.30, .97), (.5, 1.5), off=1.5); S.add(T, ["tK", (lambda g: np.abs(g.u - .5) * g.S < .45, "tMt")], (.24, .36), off=2.1); S.dot(b.hips(6.4, 2.8, 1.4), "tL", .9, 1.4)
    box(S, Frame(C(-6.6, -5.4, 0), -C.f, C.u), 3.6, 4., 2., ["pN", (lambda g: g.d < .8, "wG"), (lambda g: g.Y > 1.4, "tC")])
    for q in "lr":
        u, a = b.upper(q, r=(4.8, 5.2, 5., 4.6)), b.fore(q, r=(4.6, 5., 5.2, 5.2)); S.add(u, "tM", (-1, 1.1)); S.add(a, ["tM", (edge(1.2, "low"), "tMt"), (lambda g: np.abs(g.u - .4) < .09, "tS")], (-.3, .96), back="tK"); S.add(b.fist(q, "pN"), "pN", (-1, 2))
        w = unit(b.wr[q] - b.el[q]); o = b.grip(q); s = 1 if q == "r" else -1
        if dead: g = min(1, k * 1.7) ** 2; end = V(-24 if q == "r" else 27, 1.4, 9); _baton(S, lerp(o, end, g), unit(lerp(w, V(-s, 0, 0), g) + V(0, .001, 0)))
        elif b.pose["move"] in ("idle", "reach", "raise", "run_shoot", "jump_shoot"): _baton(S, o, unit(w + V(.25, .9 if q == "l" else -.5, 0)) if b.pose["move"] == "idle" else w)
        else: S.add(loft([b.hips(-1.4 * s, 2.6, 5.8 * s), b.hips(-2.4 * s, -5.6, 6.6 * s)], 1.1), ["pO", (lambda g: g.u < .3, "tK")], (-.3, 1.3))
    S.add(loft([C(0, -1.6), C(.2, 1.6), D(.2, -4.)], [4.6, 4.6, 4.4], [5.6, 5., 4.6], front=C.f, up=1), ["pN", (edge(.8, "top"), "tS")])
    # Tether's old helmet: the same green, the same ridge, two sizes too big.
    S.add(ball(D, 5.8, 6.2, 5.5), "tK"); visor(S, D, ((2.6, .6), (2.1, -.8)), ((1.3, -1.8), (.6, -3.6)), (5.9, 5.3, 5.3), (.7, -1.2)); slip = 14 * b.pose["out"] if dead else 0; F = Frame(D(.2, 1.6), D.f, D.u).turn(0, 7 + slip)
    S.add(ball(F, 9.6, 8.6, 8.8), ["tH", (lambda g: np.abs(g.z) < .9, "tMt"), (lambda g: (np.abs(np.abs(g.z) - 4.6) < .5) & (g.y > 1.5), "tH")], (0, .54), cut=lambda g: g.y + .4); S.add(ball(Frame(F(.7, .2), F.f, F.u), 11.4, 1.3, 9.9), "tMt"); S.dot(F(9.6, 4.2, 0), "tS", 1.5, .6)
