"""Dispatch: a long coat, buckled shut, black gloves, platform boots. Nothing else is on record."""
from wardrobe import *

mat("coat", "04111a 0c2a36 184a58 2f7c86 78bdbc", rim="2f8fa0", cuts=(.20, .43, .73, 1.02)); alias("coatL", "coat", 1.6, cuts=(.5, 1.1, 2, 2)); mat("coatIn", "02070c 05131b 0a222c 123642 1c4d58"); mat("cap", "2a3a4a 56707f 90adb8 cfe3e2 ffffff", rim="8fd8e0"); alias("capL", "cap", 1.5, cuts=(.5, 1.2, 2, 2)); mat("glassD", "02060b 040c14 07151f 0d2733 1c4656", "glass", cuts=(.3, .55, .95, 1.3))
mat("glove", "04050a 0c0e18 1a1f2e 3a445c 7f8ca6", rim="3f8fa4", cuts=(.17, .34, .60, .9)); mat("boot", "04050a 0b0d16 1a1f2e 465068 c2d0e0", "metal", rim="3f8fa4", cuts=(.24, .46, .74, .95)); mat("cloth", "04050a 0b0c15 151824 262b3b 454d62"); mat("led", "ff6a5a", "emit", 2.4); mat("sole", "04050a 0c0f18 1c2230 38435a 7684a0", rim="3f8fa4"); mat("lace", "030408 0b0d16 262d3e 515d76 8d9bb2", weight=1.3); mat("tread", "04050a 10131d 262c3b 465168 8290a8"); mat("eyelet", "2c3344 5a667e 98a6bc d4deea ffffff", weight=1.9); mat("stitch", "5d6878 98a4b2 ccd5dc f2f5f4 ffffff", weight=2.); mat("stitchD", "0a0c15 1c2130 39435a 5a667e 9aa8be", weight=1.4); mat("strap", "04050a 0d0f1a 1c2130 39435a 77869e", weight=1.5); mat("buckle", "43200f 95541d dc9a34 ffd766 fff8d0", "metal", 2.2)

def combat(S, at, toe, k=1.):
    """One heavy boot, standing on the ground at that spot."""
    fr = Frame(at, toe, V(0, 1, 0)); rnd = lambda v, p: np.sign(np.cos(v * 2 * math.pi)) * np.abs(np.cos(v * 2 * math.pi)) ** (2 / p)
    def slab(y0, y1, rx, rz, m, **o): S.add(loft([fr(2.2 * k, y0 * k), fr(2.2 * k, y1 * k)], rx * k, rz * k, front=toe, power=2.5), m, (0, 1), **o)
    slab(0, 5.2, 11.6, 5.3, ["sole", (lambda g: g.S - g.s < .9, "tread")], cut=lambda g: np.maximum(g.s - 2.3 * k, np.where((rnd(g.v, 2.5) > -.52) & (rnd(g.v, 2.5) < -.26), -1, (g.t % (3.1 * k)) - 1.15 * k)))
    slab(2.2, 5.1, 10.9, 4.8, "ink"); slab(5.1, 6.5, 12., 5.7, ["sole", (lambda g: (g.t % 2.4) < 1.25, "stitch")])
    S.add(loft([fr(-1.6 * k, 5. * k), fr(-1.8 * k, 12 * k), fr(-2.2 * k, 20 * k), fr(-2.4 * k, 31 * k)], [6.6 * k, 5.6 * k, 5.4 * k, 5.6 * k], [4.9 * k, 4.6 * k, 4.8 * k, 5.2 * k], front=toe, power=2.2), ["boot", (lambda g: (np.abs(np.minimum(g.V % 1, 1 - g.V % 1) * g.T - 4.1) < .5) & ((g.s % 3.4) < 1.1) & (g.s > 7), "eyelet"), (lambda g: (np.minimum(g.V % 1, 1 - g.V % 1) * g.T < 3.4) & ((g.s % 3.4) < 1.5) & (g.s > 7), "lace"), (lambda g: np.abs(np.abs(g.v - .5) * g.T - 1.6) < .4, "ink")], (0, 1), disp=lambda g: .5 * np.exp(-((g.s - 9) / 3) ** 2) * np.sin(g.s * 1.9))
    S.add(loft([fr(-1 * k, 11.6 * k), fr(3 * k, 10.4 * k), fr(7 * k, 8.2 * k)], [4.4 * k, 4.6 * k, 4.2 * k], [4.2 * k, 4.6 * k, 4.8 * k], front=V(0, 1, 0), power=2.2), ["boot", (lambda g: (np.minimum(g.V % 1, 1 - g.V % 1) * g.T < 2.8) & ((g.s % 3.) < 1.3) & (g.u < .72), "lace")], (0, 1))
    S.add(ball(Frame(fr(7.6 * k, 7.8 * k), toe, V(0, 1, 0)), 5.8 * k, 5. * k, 5.4 * k), ["boot", (edge(.8, "cut"), "stitchD")], (0, .72), (-.5, .5), cut=lambda g: g.x + 1.6 * k, keep=True)

def scene():
    S = Scene(236, 180, 118, 166)
    b = Body((0, 75, 0), (44, 0, -2), (40, -2, 2), (50, 8, -2), (-20, 62, 14), (20, 66, 17), (-8, 13, 5), (14, 13, 0), elbow_r=(-1, .1, -.5), elbow_l=(1, .1, -.45), scale=1.06, shoulder=13.6); T = b.torso(more=.5); c, h, wu, H = b.chest, b.hips, b.chest.u, b.head
    S.add(T, "cloth", (-1, 2)); neck(S, b, "ink", 3.6)
    # --- Combat boots: round toe cap, stitched welt, a tread like a tyre. The coat hides the rest of them.
    for q, d in (("r", V(-.42, 0, .91)), ("l", V(.86, 0, .51))): combat(S, V(b.an[q][0], 0, b.an[q][2]), d)
    # --- The coat: closed from collar to hem, and buckled.
    def ring(t, y, f, r, d): a = t * 2 * math.pi; return h(math.cos(a) * f, y, math.sin(a) * r) + V(*d)
    cols = []
    for k in np.linspace(0, 1, 25): t = lerp(1.03, .03, k); back = math.sin(math.pi * k) ** 1.5; cols.append([ring(t, 9, 9.4, 11.8, (0, 0, 0)), ring(t, -8, 13., 14.8, (0, 0, 0)), ring(t, -32, 16., 18., (-2 * back, 0, 0)), ring(t, -54, 18.6, 21.6, (-9 * back - 1, 1.5 * back, -2 * back))])
    skirt = cloth(cols); S.add(skirt, ["coat", (inner(1.5, 2.3, "low"), "coatL"), (inner(1.5, 2.3, "right"), "coatL"), (lambda g: (np.abs(g.v - .755) * g.T < .5) & (g.u > .1), "coatL")], disp=plus(folds(6, 2.7, .1, 1.3, .12, .22), folds(13, .6, .3, 2.)), back="coatIn", step=.4)
    S.add(T, ["coat", (seam(.30), "coatL"), (seam(.70), "coatL"), (inner(1.5, 2.3, "right"), "coatL")], (.26, .985), (.03, 1.03), off=2.6, disp=plus(wrinkles(.12, .45, 3), lambda g: .6 * (1 - g.u) ** 2), back="coatIn")
    def strap(sf, u, w, v0, v1, at, off, k=1.):
        """A short black strap across the opening, with its buckle."""
        S.add(sf, "strap", (u - w, u + w), (v0, v1), off=off, back="ink"); o = surface_frame(sf, u, at); o = Frame(o.o + o.f * off, o.f, wu); S.plate(o, [(-2.6 * k, -2.3 * k), (2.6 * k, -2.3 * k), (2.6 * k, 2.3 * k), (-2.6 * k, 2.3 * k)], ["buckle", (lambda g: (np.abs(g.X) < 1.4 * k) & (np.abs(g.Y) < 1.15 * k), "strap")], .9, .7)
    for u in (.53,): strap(T, u, .022, -.085, .125, .035, 3.5)
    for u in (.24, .43): strap(skirt, u, .020, .86, .995, .955, 1.6)
    S.add(T, ["strap", (edge(.7, "top", "low"), "ink")], (.30, .375), off=3.7); o = surface_frame(b.torso(more=4.4), .337, .035, wu); S.plate(o, [(-3.7, -3.4), (3.7, -3.4), (3.7, 3.4), (-3.7, 3.4)], ["buckle", (lambda g: (np.abs(g.X) < 2.2) & (np.abs(g.Y) < 1.9), "strap"), (lambda g: (np.abs(g.Y) < .5) & (g.X > -.4) & (g.X < 2.6), "buckle")], 1.2, .9)
    # --- Sleeves and black gloves.
    for q in "rl":
        u, f = b.upper(q, r=(5.6, 5.8, 5., 4.6)), b.fore(q, r=(4.7, 5.2, 4.9, 4.7)); S.add(u, ["coat", (seam(.5), "coatL")], (-1, 1.1), off=.9, disp=wrinkles(.95, .8, 3)); S.add(f, ["coat", (lambda g: (np.abs(g.u - .74) * g.S < .5), "coatL")], (-.3, .94), off=.9, disp=wrinkles(.1, .8, 3), back="coatIn"); S.add(b.fore(q, r=(3.6, 3.8, 3.6, 3.4)), "glove", (.7, 1.06), off=.3)
    hand(S, b.wr["r"], V(.10, -1, .12), (.75, .1, -.6), "glove", curl=(14, 20, 26, 34), spread=5, thumb=22, k=1.16, back="glove"); hand(S, b.wr["l"], V(-.06, -1, .16), (-.8, .1, -.5), "glove", curl=(16, 22, 28, 36), spread=5, side=-1, thumb=22, k=1.16, back="glove")
    # --- Collar: tall, turned down in two points, closed by one gold clasp.
    S.add(loft([c(-.6, -3), c(-1.4, 3.8), c(-2.8, 10.4)], [7., 8.4, 10.4], [8., 9., 10.8], front=c.f, up=1), ["coat", (inner(1.3, 2.1, "cut", "left", "right"), "coatL")], (0, 1), (.10, .90), cut=lambda g: (g.S - g.s) - 5 * np.abs(g.v - .5) * 2 * (np.abs(g.v - .5) > .25) - .5, back="coatIn")
    for sg in (1, -1): S.add(cloth([[c(7.6, 4.6, 3.6 * sg), c(9.8, -1.5, 2.2 * sg), c(10.6, -7.5, .8 * sg)], [c(4.6, 7.4, 8.4 * sg), c(9.2, -.6, 7.4 * sg), c(11.2, -10, 4.4 * sg)], [c(.5, 5.6, 12.2 * sg), c(6.6, -1.4, 13. * sg), c(10.6, -14.4, 8.4 * sg)]][::-1 if sg > 0 else 1]), ["coat", (inner(1.3, 2.1), "coatL")], back="coatIn")
    box(S, Frame(c(12., -7.2, 0), c.f, c.u), 2.5, 2.7, 1.5, ["gold", (lambda g: (np.abs(g.X) < .8) & (np.abs(g.Y) < .9), "goldt")], 1.)
    # --- Head.
    S.add(ball(H, 8.2, 9., 7.8), "ink"); S.add(ball(Frame(H(.4, -1), H.f, H.u), 9.6, 9.2, 8.5, lambda x, y, z: (np.minimum(x, 9.2) + 0, y, z)), "glassD", (.05, .95), (-.32, .32), cut=lambda g: g.x - 1.2)
    S.add(ball(H, 10., 10.8, 9.3, lambda x, y, z: (x - 1.6 * np.clip(-x / 9, 0, 1) * np.clip((y + 4) / 9, 0, 1), y, z)), ["cap", (inner(1.1, 1.9, "cut"), "capL"), (lambda g: (np.abs(g.y - 3 - g.x * .45) < .5) & (g.x < 1), "capL"), (lambda g: (np.abs(g.y + 1.5 - g.x * .35) < .5) & (g.x < -1), "capL")], (0, .90), cut=lambda g: np.minimum(np.maximum(1.4 - g.x, g.y - 6.4 + np.clip(g.x - 4, 0, 9) * .1), g.y + 7.5), back="ink")
    E = Frame(H(-1.2, -1.8, 9.2), H.s, H.u); S.plate(E, [(3.9 * math.cos(a), 4.4 * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 17)[:-1]], ["gold", (lambda g: np.hypot(g.X, g.Y * .92) < 2.4, "leather")], 2., 1.3); S.tube([E(.4, 3.6, .8), E(.2, 12, 1.2), E(0, 19, 1.6)], [.6, .5, .42], "dark"); S.dot(E(0, 20, 1.6), "led", .8)
    S.tube([E(1.4, -3.4, -1), E(1.8, -7, -4.5), H(7.4, -9.2, 5.4), H(9.4, -8.8, 2.4)], .55, "goldt")
    # The lit rows: two, a blank, two more.
    def rows_(im):
        y, x = np.nonzero(S.M == NAMES["glassD"]); top = y.min()
        for dy, a, z, k in ((3, .22, .92, "e6ffff"), (5, .22, .64, "5fdcee"), (9, .20, .86, "e6ffff"), (11, .24, .70, "5fdcee")):
            r = np.sort(x[y == top + dy]); n = len(r)
            if n > 4: im[top + dy, r[int(n * a)]:r[int(n * z)] + 1, :3] = rgb(k)
    S.after.append(rows_); return S, "4c5963"
