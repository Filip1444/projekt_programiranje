"""Cloth, straps, plates and colours shared by the crew's figures. See sculpt.py."""
from sculpt import *

mat("navy", "0b0d22 191f42 2b3868 4a64a4 93b6ea", rim="3f63b8"); mat("ink", "07070f 12131f 20222f 383b4e 6d7189", rim="3a4468")
mat("steel", "191c30 414a68 7d8bac c0cce2 ffffff", "metal", 1.1); mat("dark", "0d0f1c 23283c 3f4760 6b7794 b4c2da", "metal", rim="4a5a86")
mat("gold", "43200f 95541d dc9a34 ffd766 fff8d0", "metal", 1.7); mat("goldt", "6a3514 b0692a e6a63e ffdc72 fff8d0", "metal", 2.6)
mat("leather", "261019 562a26 8f4c2c c78345 f0c284"); mat("cream", "4a3b48 94806f d0bd98 f3e6c4 fffdf0")
mat("black", "05050c 0a0a16 11121f 1c1e30 34384e"); mat("cy", "72effe", "emit", 2.4); mat("cy2", "2b9fc4", "emit", 1.8); mat("white", "ffffff", "emit", 2.4)
mat("f1", "a5241c", "emit"); mat("f2", "f0601c", "emit", 1.1); mat("f3", "ffb02e", "emit", 1.2); mat("f4", "fff3b0", "emit", 1.4)

def alias(new, old, weight, **k):
    """The same colours, but winning more pixels: for thin lines."""
    m = MATS[NAMES[old]]; mat(new, "000000", m["kind"], weight); e = MATS[NAMES[new]]; e.update(ramp=m["ramp"], rim=m["rim"], cuts=k.get("cuts", m["cuts"])); return new

# Tests for painting a surface. Each returns a function of the grid.
def edge(w, *sides):
    """Within w pixels of an edge: "top" (u 0), "low" (u 1), "left" (v 0), "right" (v 1), "cut"; all of them by default."""
    def f(g):
        if not sides: return g.e < w
        m = np.zeros(g.u.shape, bool)
        for q in sides: m |= {"top": lambda: g.s < w, "low": lambda: g.S - g.s < w, "left": lambda: g.t < w, "right": lambda: g.T - g.t < w, "cut": lambda: g.d < w}[q]()
        return m
    return f
def inner(a, b, *sides): x, y = edge(a, *sides), edge(b, *sides); return lambda g: y(g) & ~x(g)
def bands(*spans): return lambda g: np.any([(g.u > a) & (g.u < b) for a, b in spans], 0)
def rows(pitch, w, start=0, stop=1): return lambda g: ((g.s % pitch) < w) & (g.u > start) & (g.u < stop)
def cols(pitch, w): return lambda g: ((g.t + pitch * .5 * w) % pitch) < w
def slant(pitch, w, k=1., start=0, stop=1): return lambda g: (((g.s + g.t * k) % pitch) < w) & (g.u >= start) & (g.u <= stop)
def diamonds(p, w, start=0, stop=1): return lambda g: (np.abs((g.s / p) % 1 - .5) + np.abs((g.t / p) % 1 - .5) < w) & (g.u > start) & (g.u < stop)
def zigzag(at, amp, pitch, w): return lambda g: np.abs(g.s - (at * g.S + amp * (np.abs((g.t / pitch) % 1 - .5) * 4 - 1))) < w
def zag_low(at, amp, pitch, w): return lambda g: np.abs((g.S - g.s) - (at + amp * (np.abs((g.t / pitch) % 1 - .5) * 4 - 1))) < w
def seam(v, w=.5): return lambda g: np.abs(g.v - v) * g.T < w
def glyphs(at, tall, seed=3, cell=1.25):
    """A row of invented letters, at pixels from the low edge."""
    r = np.random.default_rng(seed).random((8, 400)) < .56
    def f(g): a = (g.S - g.s - at) / cell; b = g.t / cell; n = int(tall); i, j = np.floor(a).astype(int), np.floor(b).astype(int); return (a >= 0) & (a < n) & (j % (n + 1) < n) & r[np.clip(i, 0, 7), np.clip(j, 0, 399)]
    return f
def seg(p, q, w, a="z", b="y"):
    """Along a line drawn on a head, in its own side and up."""
    def f(g):
        x, y = getattr(g, a), getattr(g, b); dx, dy = q[0] - p[0], q[1] - p[1]; t = np.clip(((x - p[0]) * dx + (y - p[1]) * dy) / (dx * dx + dy * dy), 0, 1); d = np.hypot(x - p[0] - dx * t, y - p[1] - dy * t) < w; return d & (g.x > 0) if hasattr(g, "x") else d
    return f
def mark(c, p, q, w=.8, gap=(.40, .62)):
    """Everyone's sign: one straight line of light, broken once. p and q are screen offsets from the point c."""
    def f(g):
        x, y = g.P[..., 0] - c[0], g.P[..., 1] - c[1]; dx, dy = q[0] - p[0], q[1] - p[1]; t = ((x - p[0]) * dx + (y - p[1]) * dy) / (dx * dx + dy * dy); d = np.abs((x - p[0]) * dy - (y - p[1]) * dx) / math.hypot(dx, dy); return (d < w) & (t > 0) & (t < 1) & ~((t > gap[0]) & (t < gap[1])) & (g.P[..., 2] > c[2] - 2)
    return f
def crack(seed=0, n=2, w=.55, u0=.0, u1=1.):
    """Mended breaks: jagged lines wandering along a surface."""
    r = np.random.default_rng(seed); L = []
    for _ in range(n): k = 7; L.append((np.linspace(u0, u1, k), np.clip(r.uniform(.2, .8) + np.cumsum(r.uniform(-.16, .16, k)), .04, .96)))
    def f(g):
        m = np.zeros(g.u.shape, bool)
        for a, b in L: m |= (np.abs(g.v - np.interp(g.u, a, b)) * g.T < w) & (g.u >= u0) & (g.u <= u1)
        return m
    return f
def spot(u, v, r): return lambda g: np.hypot((g.u - u) * g.S, (g.v - v) * g.T) < r

# Shapes for cloth.
def folds(k, amp, phase=0., power=1.2, twist=.3, start=0.):
    """Crisp folds that open towards the hem."""
    def f(g): u = np.clip((g.u - start) / (1 - start), 0, 1); a = 2 * math.pi * (k * g.v + phase + twist * g.u); w = np.sin(a) + .34 * np.sin(2 * a + .9) + .12 * np.sin(3 * a + phase * 5); return amp * u ** power * w
    return f
def wrinkles(at, amp=.55, n=3., wide=.22, slope=.7, phase=0.):
    """Creases gathered round a joint."""
    return lambda g: amp * np.exp(-((g.u - at) / wide) ** 2) * np.sin(2 * math.pi * (n * (g.u - at) / wide * .5 + slope * np.sin(2 * math.pi * (g.v + phase))))
def plus(*f): return lambda g: sum(q(g) for q in f)
def hem(teeth, deep, phase=0., sharp=1.):
    """Pointed teeth along the low edge; deep in pixels."""
    return lambda g: (g.S - g.s) - deep * np.abs(((g.v * teeth + phase) % 1) * 2 - 1) ** sharp
def torn(deep, seed=0, k=9):
    r = np.random.default_rng(seed); x = np.linspace(0, 1, k * 2 + 1); y = np.where(np.arange(k * 2 + 1) % 2, r.uniform(.5, 1, k * 2 + 1), r.uniform(0, .3, k * 2 + 1)) * deep; return lambda g: (g.S - g.s) - np.interp(g.v, x, y)
def both(*c): return lambda g: np.minimum.reduce([q(g) for q in c])
def tail(point=6.): return lambda g: (g.S - g.s) * 1.0 - np.abs(g.v - .5) * 2 * point
def fork(deep=7.): return lambda g: (g.S - g.s) - (1 - np.abs(np.abs(g.v - .5) * 4 - 1)) * 0 - np.maximum(0, 1 - np.abs(g.v - .5) * 4) * deep
def bulge(a, p=1.): return lambda g: a * np.sin(math.pi * np.clip(g.u, 0, 1)) ** p

def oval(cx, cy, rx, ry, k=6.):
    """For cutting a face opening: positive outside the oval on the front of a head."""
    return lambda g: np.where(g.x > 0, (np.hypot((g.z - cx) / rx, (g.y - cy) / ry) - 1) * k, 9.)

# Small hardware.
def buckle(S, fr, w=2.4, h=2.2, m="gold", hole="ink"): S.plate(fr, [(-w, -h), (w, -h), (w, h), (-w, h)], [m, (lambda g: (np.abs(g.X) < w - 1.2) & (np.abs(g.Y) < h - 1.1), hole)], .8, .7)
def gem(S, fr, r, m, ring="gold", deep=1.2): S.plate(fr, [(r * 1.35 * math.cos(a), r * 1.35 * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 17)[:-1]], ring, .7, .6); S.add(ball(Frame(fr.o + fr.f * .5, fr.f, fr.u), deep, r, r), m, step=.2)
def box(S, fr, w, h, d, m, bevel=.8): return S.plate(fr, [(-w, -h), (w, -h), (w, h), (-w, h)], m, d, bevel)
def surface_frame(surf, u, v, up=None):
    """Where a badge sits: on a surface, facing out of it."""
    U, W = np.array([[u]]), np.array([[v]]); p, n = surf.fn(U, W)[0, 0], surf.normal(U, W)[0, 0]; a = surf.fn(U + .01, W)[0, 0] - surf.fn(U - .01, W)[0, 0]; return Frame(p, n, -a if up is None else up)
