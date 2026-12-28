"""Three of the couriers Parity once stopped, on the crew's own skeleton (DEBUG/art/global/source/doll.py).

Nobody's recoloured coat: a rider with a delivery box, an old hand in a rain hat, a kid in a padded
jacket. No faces, only what they wear over them. Each has the strap that hangs on the memorial lamps,
its tag, and the broken line in Parity's teal.
Writes NECESSARY/c1/assets/districts/skybridge/couriers.png: a row for every move, five to a courier.
Rebuild: py DEBUG/art/c1/source/couriers.py
"""
import sys, pathlib; ROOT = pathlib.Path(__file__).resolve().parents[3]; sys.path.insert(1, str(ROOT / "art/global/source"))
from concurrent.futures import ProcessPoolExecutor
from outfits import *
from outfits import _tail
from doll import frame
from PIL import Image

MOVES = ("idle", "run", "jump", "slide", "hurt")
WHO = ("rider", "elder", "kid")

mat("coT", "8ff5e6", "emit", 1.8); mat("coS", "4a0f1a 8c2430 d0453c ff7a58 ffb48c", rim="ff8a6a", weight=1.6); mat("coG", "020507 060c10 0d181d 1c3036 5f8f94", "glass", cuts=(.3, .5, .76, .95))
mat("cdK", "0b0f14 151c22 222c34 38464f 5f7480", rim="5fa8a0"); mat("cdB", "1a1210 32241d 53402f 7d6448 b0946c", rim="c0a078")
# The rider: cream and rust.
mat("crM", "5c5348 978a74 cfc1a0 f1e6c6 fffcec", rim="a8c8c0"); mat("crO", "5a2410 9c4418 dd7422 ffa040 ffd890", rim="ffb070"); mat("crN", "18222e 2b3b4c 47607a 6c8aa6 a6c4d8", rim="5fa8c0")
# The old hand: a wet green cape, straw gone grey.
mat("ceG", "12221c 21402f 3a6446 5f8f60 a0c890", rim="7fc0a0"); alias("ceGt", "ceG", 1.7, cuts=(-1, .2, .6, 1.2)); mat("ceH", "3a2e1c 6e5a34 ab9058 d8c088 fbf0c4", rim="d8c890"); mat("ceT", "2a2420 473d35 6b5e50 94836e c4b498", rim="9ab0a0")
# The kid: plum, padded.
mat("ckP", "2c1636 512a5e 834a8c b47ab6 e8bce0", rim="d09ae0"); mat("ckL", "0e1c30 1c3654 32597e 5487ac 92c4dc", rim="6ab0d0"); mat("ckY", "5e4a10 a5861c e8c838 ffe878 fffbd0", rim="fff0a0")

PEOPLE = {}
def person(name, **k):
    def keep(f): PEOPLE[name] = dict(k, dress=f, name=name); return f
    return keep

def stroke(a, b, w):
    """seg() for a flat plate."""
    d = np.subtract(b, a); n = d @ d
    def f(g): t = np.clip(((g.X - a[0]) * d[0] + (g.Y - a[1]) * d[1]) / n, 0, 1); return np.hypot(g.X - a[0] - t * d[0], g.Y - a[1] - t * d[1]) < w
    return f

def strap(S, b, T, tag=(3.6, -7.2, 3.4)):
    """Over the shoulder and across, with its tag."""
    S.add(T, ["coS"], (.36, .98), (0, 1), off=1.7, cut=lambda g: 1.35 - np.abs((g.v - .25) * g.T - (g.u - .62) * g.S * 1.05)); S.add(ball(Frame(b.chest(*tag), b.chest.f, b.chest.u), .9, 1.7, 1.3), "goldt")

def legs(S, b, m, boots, sole, cuff=None):
    for q in "lr":
        S.add(b.thigh(q), m, (-1, 2)); S.add(b.shin(q), m, (-1, 2)); boot(S, b.an[q], b.toe[q], boots, sole, k=b.size["foot"], up=b.top[q])
        if cuff: S.add(b.shin(q, r=(5., 5.6, 5.8, 5.6, 5.6)), cuff, (.52, .98), off=.3)


@person("rider", size=dict(girth=1.02), style=dict(lean=22, stride=.96, arms=42, back=-2, elbow=74, idle=dict(nupper=-14, nfore=22, fupper=14, ffore=36, lean=4)), cloth=dict())
def rider(S, b, c):
    T, C, D = b.torso(), b.chest, b.head
    legs(S, b, "crN", "crO", "cdK", ["cdK", (lambda g: np.abs(g.u - .72) < .05, "crO")])
    S.add(T, "crN", (-1, 2)); S.add(T, ["crO", (lambda g: g.u < .47, "crM"), (lambda g: np.abs(g.u - .47) < .025, "cdK")], (.32, .97), (.02, .98), off=1.2, back="cdK")
    # The box, as wide as they are, with two loops of strap. The broken line is on its side.
    f = Frame(C(-8.6, -4.6, .4), C.s, C.u); S.plate(f, [(-5.6, -8.2), (5.6, -8.2), (5.6, 7.2), (-5.6, 7.2)], ["crM", (lambda g: g.Y > 4.6, "crO"), (lambda g: np.abs(g.Y - 4.2) < .6, "cdK"), (stroke((1.6, 1.8), (.6, -.8), .8), "coT"), (stroke((.1, -2.4), (-.9, -5.), .8), "coT")], 7.2, 1.)
    S.plate(Frame(C(-8.6, 3.4, .4), C.s, C.u), [(-6.2, -1.1), (6.2, -1.1), (6.2, 1.1), (-6.2, 1.1)], "cdK", 7.8, .5)
    strap(S, b, T)
    for q in "lr": u, a = b.upper(q), b.fore(q); S.add(a, "crN", (-1, 2)); S.add(u, ["crO", (lambda g: np.abs(g.u - .8) < .09, "crM")], (-1, 1.05), off=.6, back="cdK"); S.add(a, "cdK", (.55, 1.), off=.6); S.add(b.fist(q, "cdK"), "cdK", (-1, 2))
    S.add(loft([C(0, -2.), C(.2, 1.2), D(.4, -4.8)], [4.4, 4.2, 4.4], [5., 4.6, 4.4], front=C.f, up=1), "cdK")
    # A round helmet, shut. Nothing behind the glass.
    S.add(ball(D(0, .6) if False else Frame(D(-.2, .7), D.f, D.u), 7.9, 7.7, 7.3), ["crM", (lambda g: np.abs(g.z) < 1.2, "crO"), (lambda g: g.y < -4.6, "cdK")]); S.add(ball(Frame(D(.9, -.1), D.f, D.u), 7.7, 5.2, 7.1), "coG", (.04, .96), (-.33, .33), cut=lambda g: g.x - 1.2)


@person("elder", size=dict(girth=1.0, thigh=13.6, shin=13.6, trunk=12.2, sh=6.4), style=dict(low=4, lean=30, stride=.86, arms=26, back=6, elbow=64, idle=dict(nupper=-6, nfore=30, fupper=20, ffore=52, lean=12, head=-6)),
        cloth=dict(cape=Cloth(lambda b: [b.chest(-3.4 - .5 * math.cos(math.pi * t), 1.2, z) for t, z in zip(np.linspace(-1, 1, 9), np.linspace(-5.6, 5.6, 9))], 25, 8, 1.35, drag=3., flut=8, behind=-3.2)))
def elder(S, b, c):
    T, C, D = b.torso(), b.chest, b.head
    legs(S, b, "ceT", "cdB", "cdK", ["ceT", (rows(2.2, .7), "cdB")])
    S.add(T, "ceT", (-1, 2)); S.add(T, ["ceG", (edge(1.2, "low"), "ceGt")], (.12, .98), off=2., back="cdK"); S.add(T, "cdB", (.27, .35), off=2.6)
    for q in "lr": S.add(b.upper(q, r=(5.4, 5.8, 5.4, 5.)), ["ceG", (lambda g: g.u > .88, "ceGt")], (-1, 1.), off=.6, back="cdK"); S.add(b.fore(q), "ceT", (-1, 2)); S.add(b.fist(q, "cdB"), "cdB", (-1, 2))
    # A satchel, worn soft, under the edge of the cape.
    S.plate(Frame(b.hips(-3.4, .2, 6.), unit(b.hips.f), b.hips.u), [(-5., -4.6), (5., -4.6), (5.2, 3.4), (-5.2, 3.4)], ["cdB", (lambda g: g.Y > -.4, "coS"), (lambda g: (np.abs(g.X) < .9) & (np.abs(g.Y + 1.) < 1.), "goldt")], 2.6, .9)
    S.add(surf(c["cape"]), ["ceG", (edge(1.3, "low"), "ceGt"), (lambda g: np.abs(g.S - g.s - 4.) < .7, "coS")], back="cdK", step=.3)
    S.add(loft([C(0, -3.), C(0, .6), C(.3, 3.8)], [6.2, 5.6, 5.], [7.2, 6., 5.2], front=C.f, up=1), ["ceG", (edge(.9, "top"), "ceGt")], (0, 1), back="cdK"); S.add(ball(Frame(C(5.8, .6, 1.), C.f, C.u), .9, 1.5, 1.3), "goldt")
    S.add(ball(Frame(D(0, -1.2), D.f, D.u), 5.6, 5.8, 5.2), "cdK")
    # The hat comes down over everything. Its band is the strap, its light the broken line.
    h = Frame(D(-.4, 2.2), unit(D.f - D.u * .20), unit(D.u + D.f * .20)); S.add(loft([h(0, -2.6), h(0, -.4), h(0, 3.4), h(0, 6.6)], [11.6, 9.4, 4.8, .8], [10.4, 8.6, 4.6, .8], front=h.f, up=1), ["ceH", (rows(1.8, .5), "cdB"), (lambda g: np.abs(g.u - .52) < .07, "coS")], (0, 1), back="cdB", step=.3)
    S.tube([h(8.8, -.4, 3.8), h(7.4, .5, 4.6)], .62, "coT"); S.tube([h(6., 1.2, 5.2), h(4.4, 2.2, 5.2)], .62, "coT")


@person("kid", size=dict(girth=.94, thigh=13.4, shin=13.2, trunk=11.6, upper=9.2, sh=6.2), style=dict(lean=24, stride=1.06, arms=54, back=-4, elbow=82, idle=dict(nupper=-24, nfore=36, fupper=22, ffore=60, lean=2, head=4)),
        cloth=dict(tail=Cloth(_tail((-3.2, -1.4, 3.4), 1.6), 15, 7, 1.1, drag=4., flut=16, turn=5.)))
def kid(S, b, c):
    T, C, D = b.torso(), b.chest, b.head; puff = lambda g: (g.s % 3.1) < .7
    ribbon(S, c["tail"], ["coS", (edge(1.6, "low"), "goldt")], "coS", back="same")
    for q in "lr": S.add(b.thigh(q, r=(6.6, 7.2, 6.6, 6.)), "ckL", (-1, 2)); S.add(b.shin(q, r=(5.6, 5.8, 5.6, 5., 4.6)), ["ckL", (lambda g: np.abs(g.u - .62) < .05, "ckY")], (-1, 2)); boot(S, b.an[q], b.toe[q], "ckY", "crM", k=b.size["foot"] * 1.05, up=b.top[q])
    # A tube of rolled plans nearly as long as they are.
    a, e = C(-6.4, -15.5, -3.2), C(-5.2, 5.4, 4.); S.add(loft([a, e], 2.7, front=C.f), ["cdB", (lambda g: (g.u < .10) | (g.u > .90), "goldt"), (lambda g: np.abs(g.u - .5) < .06, "coS")], (-.1, 1.1))
    S.add(T, "cdK", (-1, 2)); S.add(T, ["ckP", (puff, "ckL")], (.28, .98), (.0, 1.), off=2.3, back="cdK"); S.add(T, "ckY", (.27, .33), off=2.5); strap(S, b, b.torso(more=1.2), (4.8, -6.8, 3.6))
    for q in "lr": u, f = b.upper(q, r=(5.6, 6.2, 5.8, 5.2)), b.fore(q, r=(5., 5.6, 5.4, 4.4)); S.add(f, ["ckP", (puff, "ckL")], (-1, .92)); S.add(u, ["ckP", (puff, "ckL")], (-1, 1.05), off=.4); S.add(f, "ckY", (.84, .98), off=.5); S.add(b.fist(q, "cdK"), "cdK", (-1, 2))
    S.add(loft([C(math.cos(k) * 4.2 + .2, .9, math.sin(k) * 5.) for k in np.linspace(0, 2 * math.pi, 11)], [2.1] * 11, front=C.u), "crM")
    # Hood up, and only dark inside.
    S.add(ball(D, 5.4, 6., 5.), "coG"); S.add(ball(D, 7.3, 7.6, 6.8, lambda x, y, z: (x - 1.8 * np.clip(-x / 7, 0, 1) * np.clip((y + 1) / 7, 0, 1), y, z)), ["ckP", (edge(1.4, "cut"), "crM"), (lambda g: np.abs(g.z) < .7, "ckL")], (0, .97), cut=lambda g: np.minimum(np.maximum(3.2 - g.x - .14 * np.abs(g.y), g.y - 5.2), g.y + 6.4), back="cdK")
    S.tube([D(1.6, 3.6, 6.5), D(.6, 1.2, 6.9)], .6, "coT"); S.tube([D(-.1, -.6, 6.9), D(-1.1, -3., 6.5)], .6, "coT")


def draw(job):
    name, move, one = job; r = PEOPLE[name]; poses, fps, _, groups = moves(r["style"])[move]; dolls = [Doll(p, r["size"]) for p in poses]; loose = {n: k.run(dolls, fps, groups) for n, k in r["cloth"].items()}; out = []
    for i, b in enumerate(dolls[:1] if one else dolls):
        im = frame(r, b, {n: g[i] for n, g in loose.items()}); x0, y0, x1, y1 = im.getbbox(); out.append(im)
        if x0 == 0 or y0 == 0 or x1 == W or y1 == H: print(f"{name} {move} {i} touches its cell edge: {(x0, y0, x1, y1)}")
    return out


if __name__ == "__main__":
    look = "--look" in sys.argv; jobs = [(n, m, look) for n in WHO for m in MOVES]
    with ProcessPoolExecutor(6) as pool: rows_ = list(pool.map(draw, jobs))
    sheet = Image.new("RGBA", (W * (1 if look else 12), H * len(rows_)))
    for r, row in enumerate(rows_):
        for i, im in enumerate(row): sheet.paste(im, (i * W, r * H))
    sheet.save(ROOT.parent / ("DEBUG/artifacts/story/couriers_look.png" if look else "NECESSARY/c1/assets/districts/skybridge/couriers.png"))
