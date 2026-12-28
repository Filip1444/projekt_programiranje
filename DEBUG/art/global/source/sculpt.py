"""Figures sculpted in 3D and printed as pixels.

A figure is posed by where its hands and feet are, dressed in surfaces (lofts, patches laid over
them, cloth, ribbons, plates), lit once, and then printed: every pixel takes one material and one of
that material's five tones. Nothing is blurred or blended. Needs numpy, scipy and numba.

Space: x right, y up, z towards the viewer. One unit is one pixel of the finished picture.
"""
import math, os
from pathlib import Path as File
ROOT = File(__file__).resolve().parents[3]
os.environ.setdefault("NUMBA_CACHE_DIR", str(ROOT / "artifacts" / "runtime" / "numba"))
import numba as nb
import numpy as np
from PIL import Image
from scipy.interpolate import CubicSpline, PchipInterpolator, RectBivariateSpline
from scipy.ndimage import distance_transform_edt

SS = 4  # Samples a side for each pixel.
DIST = 620.  # How far away the viewer stands.
LIGHT = np.array((.50, .74, .56)); LIGHT /= np.linalg.norm(LIGHT)
RIM = np.array((-.86, .30, -.18)); RIM /= np.linalg.norm(RIM)

def V(*a): return np.array(a, float)
def unit(v): v = np.asarray(v, float); return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)
def lerp(a, b, t): return a + (b - a) * t
def smooth(x, a, b): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)

# --- Materials --------------------------------------------------------------------

MATS, NAMES = [], {}

def rgb(h): return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))

def mat(name, ramp, kind="cloth", weight=1., rim=None, cuts=None):
    """Five tones, darkest first. kind: cloth, metal, glass or emit (always its own colour)."""
    r = [rgb(h) for h in ramp.split()]
    if len(r) == 1: r = r * 5
    cuts = cuts or {"cloth": (.17, .40, .665, .93), "metal": (.22, .42, .62, .84), "glass": (.30, .52, .76, .93), "emit": (0, 0, 0, 0)}[kind]
    entry = dict(name=name, ramp=r, kind=kind, weight=weight, rim=rgb(rim) if rim else None, cuts=cuts)
    if name in NAMES: MATS[NAMES[name]] = entry
    else: NAMES[name] = len(MATS); MATS.append(entry)
    return name

# --- Curves and frames --------------------------------------------------------------

class Curve:
    """A smooth line through the points, evenly paced from 0 to 1."""
    def __init__(s, pts):
        p = np.array(pts, float); d = np.r_[0, np.cumsum(np.maximum(np.linalg.norm(np.diff(p, axis=0), axis=1), 1e-6) ** .75)]; s.k = d / d[-1]
        s.c = CubicSpline(s.k, p, bc_type="natural") if len(p) > 2 else None; s.p = p; q = s(np.linspace(0, 1, 60)); s.length = np.linalg.norm(np.diff(q, axis=0), axis=1).sum()
    def __call__(s, u): u = np.asarray(u, float); return s.c(u) if s.c is not None else s.p[0] + (s.p[-1] - s.p[0]) * u[..., None]
    def tangent(s, u): u = np.clip(np.asarray(u, float), 0, 1); a, b = np.clip(u - .004, 0, 1), np.clip(u + .004, 0, 1); return unit(s(b) - s(a))

def track(v):
    """A number, or a list spread evenly along the length, or pairs (where, value)."""
    if np.isscalar(v): return lambda u: np.full(np.shape(u), float(v))
    v = list(v)
    if np.isscalar(v[0]): k, y = np.linspace(0, 1, len(v)), v
    else: k, y = zip(*v)
    if len(k) == 2: return lambda u: np.interp(u, k, y)
    f = PchipInterpolator(k, y); return lambda u: f(np.clip(u, k[0], k[-1]))

class Frame:
    """A place with a front, an up and a side (the wearer's own right)."""
    def __init__(s, o, f, u): s.o = np.asarray(o, float); s.f = unit(f); u = np.asarray(u, float); s.u = unit(u - s.f * (u @ s.f)); s.s = np.cross(s.f, s.u)
    def __call__(s, f=0, u=0, r=0): return s.o + s.f * f + s.u * u + s.s * r
    def many(s, x, y, z): return s.o + s.f * x[..., None] + s.u * y[..., None] + s.s * z[..., None]
    def turn(s, yaw=0, pitch=0, roll=0, o=None):
        f, u, r = s.f, s.u, s.s; a = math.radians(yaw); f, r = f * math.cos(a) + r * math.sin(a), r * math.cos(a) - f * math.sin(a)
        a = math.radians(pitch); f, u = f * math.cos(a) - u * math.sin(a), u * math.cos(a) + f * math.sin(a)
        a = math.radians(roll); u = u * math.cos(a) + r * math.sin(a); return Frame(s.o if o is None else o, f, u)

def facing(yaw, pitch=0, roll=0, o=(0, 0, 0)):
    """0 looks at the viewer, 90 looks right. Pitch leans forward, roll leans to the wearer's right."""
    a = math.radians(yaw); return Frame(o, (math.sin(a), 0, math.cos(a)), (0, 1, 0)).turn(0, pitch, roll)

def ik(a, b, l1, l2, pole):
    a, b = np.asarray(a, float), np.asarray(b, float); d = np.linalg.norm(b - a); t = (b - a) / d; d = min(max(d, abs(l1 - l2) + .5), l1 + l2 - .05); x = (l1 * l1 - l2 * l2 + d * d) / (2 * d); h = math.sqrt(max(l1 * l1 - x * x, 0)); p = np.asarray(pole, float); p = unit(p - t * (p @ t)); return a + t * x + p * h, a + t * d, p

# --- Surfaces ------------------------------------------------------------------------

class Surf:
    def __init__(s, fn, lu, lv, closed=False, centre=None): s.fn, s.lu, s.lv, s.closed, s.centre = fn, lu, lv, closed, centre
    def normal(s, U, W, e=.004):
        a = s.fn(U + e, W) - s.fn(U - e, W); b = s.fn(U, W + e) - s.fn(U, W - e); n = unit(np.cross(a, b))
        return n if s.centre is None else n * np.sign(np.sum(n * (s.fn(U, W) - s.centre(U)), -1, keepdims=True) + 1e-9)

def loft(path, rx, rz=None, front=(0, 0, 1), up=-1, off=0, side=0, power=2., fold=None):
    """A tube. v 0 is the front, .25 the wearer's right, .5 the back. u runs -1..2; past the ends it rounds off."""
    c = path if isinstance(path, Curve) else Curve(path); fx, fz = track(rx), track(rz if rz is not None else rx); fo, fs, fp = track(off), track(side), track(power)
    fr = np.array(front, float); F = (lambda u: np.broadcast_to(fr, u.shape + (3,))) if fr.ndim == 1 else (lambda u: np.stack([np.interp(u, np.linspace(0, 1, len(fr)), fr[:, i]) for i in range(3)], -1))
    def base(U):
        u = np.clip(U, 0, 1); T = c.tangent(u); f = F(u); f = unit(f - T * np.sum(f * T, -1, keepdims=True)); s = np.cross(f, up * T); a = np.where(U < 0, U, np.where(U > 1, U - 1, 0)) * math.pi / 2; r = np.minimum(fx(u), fz(u))
        return u, c(u) + f * fo(u)[..., None] + s * fs(u)[..., None] + T * (np.sin(a) * r)[..., None], f, s, np.cos(a)
    def fn(U, W):
        u, o, f, s, k = base(U); ca, sa = np.cos(W * 2 * math.pi), np.sin(W * 2 * math.pi); p = 2 / fp(u); ca, sa = np.sign(ca) * np.abs(ca) ** p, np.sign(sa) * np.abs(sa) ** p; g = 1 if fold is None else 1 + fold(u, W); return o + f * (fx(u) * k * ca * g)[..., None] + s * (fz(u) * k * sa * g)[..., None]
    m = np.linspace(0, 1, 9); return Surf(fn, c.length, float(np.pi * (fx(m) + fz(m)).max()), True, lambda U: base(U)[1])

def ball(fr, rx, ry, rz, warp=None):
    """A head, a knee, a bead. u 0 top to 1 bottom, v 0 front. warp(x, y, z) moves points in the frame's own space."""
    def local(U, W):
        a, b = U * math.pi, W * 2 * math.pi; x, y, z = rx * np.sin(a) * np.cos(b), ry * np.cos(a), rz * np.sin(a) * np.sin(b); return (x, y, z) if warp is None else warp(x, y, z)
    s = Surf(lambda U, W: fr.many(*local(U, W)), math.pi * max(ry, rx), 2 * math.pi * max(rx, rz), True, lambda U: np.broadcast_to(fr.o, U.shape + (3,))); s.local = local; return s

def cloth(cols):
    """A sheet through columns of points, each column from the top edge down. All the same length."""
    a = np.array(cols, float); n, m = a.shape[:2]; f = [RectBivariateSpline(np.linspace(0, 1, n), np.linspace(0, 1, m), a[..., i], kx=min(3, n - 1), ky=min(3, m - 1), s=0) for i in range(3)]
    return Surf(lambda U, W: np.stack([g(np.clip(W, 0, 1), np.clip(U, 0, 1), grid=False) for g in f], -1), np.linalg.norm(np.diff(a, axis=1), axis=2).sum(1).max(), np.linalg.norm(np.diff(a, axis=0), axis=2).sum(0).max())

def ribbon(path, width, roll=0):
    """A flat band. roll 0 shows its face, 90 its edge, 180 its back."""
    c = path if isinstance(path, Curve) else Curve(path); w, r = track(width), track(roll)
    def fn(U, W):
        u = np.clip(U, 0, 1); T = c.tangent(u); A = unit(np.cross(np.broadcast_to(V(.12, .1, 1), T.shape), T)); B = np.cross(A, T); a = np.radians(r(u)); d = A * np.cos(a)[..., None] + B * np.sin(a)[..., None]; return c(u) + d * (w(u) * (W - .5))[..., None]
    return Surf(fn, c.length, float(w(np.linspace(0, 1, 9)).max()))

class Grid: pass

# --- Drawing -------------------------------------------------------------------------

@nb.njit(cache=True)
def _raster(P, N, tri_ok, mats, backs, part, dz, Z, NB, MB, PB):
    h, w = Z.shape; n, m = P.shape[0], P.shape[1]
    for i in range(n - 1):
        for j in range(m - 1):
            if not tri_ok[i, j]: continue
            for k in range(2):
                a, b, c = ((i, j), (i + 1, j), (i + 1, j + 1)) if k == 0 else ((i, j), (i + 1, j + 1), (i, j + 1))
                x0, y0, z0 = P[a[0], a[1]]; x1, y1, z1 = P[b[0], b[1]]; x2, y2, z2 = P[c[0], c[1]]
                area = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0)
                if abs(area) < 1e-9: continue
                n0, n1, n2 = N[a[0], a[1]], N[b[0], b[1]], N[c[0], c[1]]
                # Screen y points down, so a face turned to the viewer has its mean normal towards +z.
                back = n0[2] + n1[2] + n2[2] < 0; mt = backs[i, j] if back else mats[i, j]
                if mt < 0: continue
                xa, xb = max(int(math.ceil(min(x0, x1, x2) - .5)), 0), min(int(math.floor(max(x0, x1, x2) - .5)), w - 1); ya, yb = max(int(math.ceil(min(y0, y1, y2) - .5)), 0), min(int(math.floor(max(y0, y1, y2) - .5)), h - 1)
                for y in range(ya, yb + 1):
                    for x in range(xa, xb + 1):
                        px, py = x + .5, y + .5; w1 = ((px - x0) * (y2 - y0) - (x2 - x0) * (py - y0)) / area; w2 = ((x1 - x0) * (py - y0) - (px - x0) * (y1 - y0)) / area; w0 = 1 - w1 - w2
                        if w0 < -1e-6 or w1 < -1e-6 or w2 < -1e-6: continue
                        z = w0 * z0 + w1 * z1 + w2 * z2 + dz
                        if z > Z[y, x]:
                            Z[y, x] = z; s = -1. if back else 1.
                            for q in range(3): NB[y, x, q] = s * (w0 * n0[q] + w1 * n1[q] + w2 * n2[q])
                            MB[y, x] = mt; PB[y, x] = part

@nb.njit(cache=True)
def _depth(P, ok, Z):
    h, w = Z.shape; n, m = P.shape[0], P.shape[1]
    for i in range(n - 1):
        for j in range(m - 1):
            if not ok[i, j]: continue
            for k in range(2):
                a, b, c = ((i, j), (i + 1, j), (i + 1, j + 1)) if k == 0 else ((i, j), (i + 1, j + 1), (i, j + 1))
                x0, y0, z0 = P[a[0], a[1]]; x1, y1, z1 = P[b[0], b[1]]; x2, y2, z2 = P[c[0], c[1]]; area = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0)
                if abs(area) < 1e-9: continue
                for y in range(max(int(math.ceil(min(y0, y1, y2) - .5)), 0), min(int(math.floor(max(y0, y1, y2) - .5)), h - 1) + 1):
                    for x in range(max(int(math.ceil(min(x0, x1, x2) - .5)), 0), min(int(math.floor(max(x0, x1, x2) - .5)), w - 1) + 1):
                        px, py = x + .5, y + .5; w1 = ((px - x0) * (y2 - y0) - (x2 - x0) * (py - y0)) / area; w2 = ((x1 - x0) * (py - y0) - (px - x0) * (y1 - y0)) / area; w0 = 1 - w1 - w2
                        if w0 < -1e-6 or w1 < -1e-6 or w2 < -1e-6: continue
                        z = w0 * z0 + w1 * z1 + w2 * z2
                        if z > Z[y, x]: Z[y, x] = z

@nb.njit(cache=True)
def _resolve(MB, PB, Z, S, R, weight, ss, need):
    h, w = MB.shape[0] // ss, MB.shape[1] // ss; M = np.full((h, w), -1, np.int32); P = np.full((h, w), -1, np.int32); D = np.full((h, w), -1e9); T = np.zeros((h, w)); Q = np.zeros((h, w))
    acc = np.zeros(len(weight))
    for y in range(h):
        for x in range(w):
            acc[:] = 0; tot = 0.
            for j in range(ss):
                for i in range(ss):
                    m = MB[y * ss + j, x * ss + i]
                    if m >= 0: acc[m] += weight[m]; tot += weight[m]
            if tot < need: continue
            b = int(np.argmax(acc)); M[y, x] = b; n = 0; s = 0.; q = 0.; z = -1e9; p = -1
            for j in range(ss):
                for i in range(ss):
                    yy, xx = y * ss + j, x * ss + i
                    if MB[yy, xx] == b:
                        n += 1; s += S[yy, xx]; q += R[yy, xx]
                        if Z[yy, xx] > z: z = Z[yy, xx]; p = PB[yy, xx]
            T[y, x] = s / n; Q[y, x] = q / n; D[y, x] = z; P[y, x] = p
    return M, P, D, T, Q

def quick_normal(surf, P, U, whole):
    """Good enough for small figures, and six times cheaper."""
    Q = np.concatenate([P[:, -2:-1], P, P[:, 1:2]], 1) if whole else P; n = np.cross(np.gradient(Q, axis=0), np.gradient(Q, axis=1)); n = unit(n[:, 1:-1] if whole else n); l = np.linalg.norm(n, axis=-1) < .5
    if surf.centre is None: return n
    out = P - surf.centre(U); n = n * np.sign(np.sum(n * out, -1, keepdims=True) + 1e-9); n[l] = unit(out[l]); return n

class Scene:
    quick = False
    def __init__(s, w=200, h=172, ox=100, ground=158):
        s.w, s.h, s.ox, s.ground = w, h, ox, ground; s.sun = (460, 2.5, 160); s.zoom, s.eye = 1., (0., 60.); s.jobs = []; s.part = 0; s.after = []; s.shadow = True
    def group(s): s.part += 1; return s.part
    def add(s, surf, m, u=(0, 1), v=(0, 1), off=0, cut=None, back="same", disp=None, step=.34, keep=False, cast=True, dz=0., warp=None):
        """Lay a surface down. m: a material, or [material, (test, material), ...] with each test given the grid.

        The grid g has u, v (0-1), s, t (pixels along and across), S, T (their totals), d (from the cut edge) and e (from any edge).
        keep leaves it in the same part as the last one, so no line is drawn between them."""
        if not keep: s.part += 1
        nu = int(np.clip(surf.lu * abs(u[1] - u[0]) / step, 3, 700)) + 1; nv = int(np.clip(surf.lv * abs(v[1] - v[0]) / step, 3, 700)) + 1; U, W = np.meshgrid(np.linspace(*u, nu), np.linspace(*v, nv), indexing="ij")
        g = Grid(); g.u, g.v = (U - u[0]) / (u[1] - u[0]), (W - v[0]) / (v[1] - v[0]); g.U, g.V = U, W; P = surf.fn(U, W); g.P = P
        ds = np.linalg.norm(np.diff(P, axis=0), axis=2); g.s = np.vstack([np.zeros((1, nv)), np.cumsum(ds, 0)]); dt = np.linalg.norm(np.diff(P, axis=1), axis=2); g.t = np.hstack([np.zeros((nu, 1)), np.cumsum(dt, 1)]); g.S, g.T = g.s[-1:], g.t[:, -1:]
        if hasattr(surf, "local"): g.x, g.y, g.z = surf.local(U, W)
        whole = surf.closed and abs(abs(v[1] - v[0]) - 1) < 1e-6; g.d = np.full(U.shape, 1e3)
        if cut is not None: g.d = np.asarray(cut(g), float) * np.ones(U.shape)
        g.e = np.minimum.reduce([g.s, g.S - g.s, g.d] + ([] if whole else [g.t, g.T - g.t]))
        lift = np.zeros(U.shape)
        for q in (off, disp):
            if q is None: continue
            lift = lift + (q(g) if callable(q) else q)
        n = surf.normal(U, W) if not s.quick else quick_normal(surf, P, U, whole)
        if np.any(lift): P = P + n * lift[..., None]
        if warp: P = warp(P)
        Q = np.concatenate([P[:, -2:-1], P, P[:, 1:2]], 1) if whole else P; a = np.gradient(Q, axis=0); b = np.gradient(Q, axis=1); N = np.cross(a, b)
        if whole: N = N[:, 1:-1]
        N = unit(N); flip = np.sign(np.sum(N * n, -1, keepdims=True)); N = N * np.where(flip == 0, 1, flip); bad = np.linalg.norm(N, axis=-1) < .5; N[bad] = n[bad]
        if surf.centre is None and np.sum(N[..., 2]) < 0 and back == "same": N = -N
        def tiles(m):
            if m is None: return np.full((nu - 1, nv - 1), -1, np.int32)
            if isinstance(m, str): return np.full((nu - 1, nv - 1), NAMES[m], np.int32)
            out = np.full(U.shape, NAMES[m[0]], np.int32)
            for test, name in m[1:]: out[np.broadcast_to(test(g), U.shape)] = -1 if name is None else NAMES[name]
            return out[:-1, :-1]
        front = tiles(m); s.jobs.append((P, N, g.d[:-1, :-1] > 0, front, front if back == "same" else tiles(back), s.part, dz, cast)); return g
    def plate(s, fr, poly, m, thick=1., bevel=1.2, bend=0., back="same", step=.25, keep=False, dz=0., spline=False):
        """A flat piece cut to an outline (in the frame's side and up), with bevelled edges. bend curls its sides back."""
        p = np.array(poly, float)
        if spline: p = Curve(np.vstack([p, p[:1]]))(np.linspace(0, 1, 60))[:-1]
        lo, hi = p.min(0) - 2 * step, p.max(0) + 2 * step; nx, ny = [int((hi[i] - lo[i]) / step) + 2 for i in (0, 1)]; X, Y = np.meshgrid(np.linspace(lo[0], hi[0], nx), np.linspace(lo[1], hi[1], ny), indexing="ij"); inside = np.zeros(X.shape, bool)
        for (x0, y0), (x1, y1) in zip(p, np.roll(p, -1, 0)):
            c = (y0 > Y) != (y1 > Y)
            with np.errstate(divide="ignore", invalid="ignore"): inside ^= c & (X < (x1 - x0) * (Y - y0) / (y1 - y0) + x0)
        d = distance_transform_edt(inside) * step; z = thick * np.clip(d / max(bevel, .01), 0, 1); r = np.abs(X); cx = (lo[0] + hi[0]) / 2; curl = -bend * (X - cx) ** 2
        if not keep: s.part += 1
        g = Grid(); g.X, g.Y, g.d, g.e = X, Y, d, d; g.u, g.v = (Y - lo[1]) / (hi[1] - lo[1]), (X - lo[0]) / (hi[0] - lo[0])
        for sg, mt in ((1, m), (-1, m if back == "same" else back)):
            P = fr.o + fr.s * X[..., None] + fr.u * Y[..., None] + fr.f * (curl + sg * z)[..., None]; a = np.gradient(P, axis=0); b = np.gradient(P, axis=1); N = unit(np.cross(a, b)); N = N * np.sign(np.sum(N * fr.f, -1, keepdims=True) * sg + 1e-9)
            if isinstance(mt, str): t = np.full(X.shape, NAMES[mt], np.int32)
            else:
                t = np.full(X.shape, NAMES[mt[0]], np.int32)
                for test, name in mt[1:]: t[np.broadcast_to(test(g), X.shape)] = -1 if name is None else NAMES[name]
            s.jobs.append((P, N, inside[:-1, :-1], t[:-1, :-1], t[:-1, :-1], s.part, dz, True))
        return g
    # Ready-made things.
    def tube(s, path, r, m, **k): return s.add(loft(path, r, front=k.pop("front", (.1, .2, 1))), m, (-1, 2), **k)
    def rope(s, path, r, a, b, pitch=3.2, **k): return s.add(loft(path, r, front=(.1, .2, 1), fold=None), [a, (lambda g: ((g.s / pitch + g.v) % 1) < .32, b)], (-1, 2), **k)
    def chain(s, path, m, link=4.4, r=.62, wide=1.5, **k):
        c = path if isinstance(path, Curve) else Curve(path); n = max(2, int(c.length / (link * .74))); us = np.linspace(0, 1, n)
        for i, u in enumerate(us):
            o = c(u); t = c.tangent(u); a = unit(np.cross(t, V(.1, .15, 1))); b = np.cross(a, t); d = a * .96 + b * .28 if i % 2 == 0 else b * .9 + a * .43; ang = np.linspace(0, 2 * math.pi, 13); pts = [o + t * math.cos(q) * link / 2 + d * math.sin(q) * wide for q in ang]; s.add(loft(pts, r), m, step=.3, keep=i > 0, **k)
    def flame(s, o, d, length, width, seed=0, tongues=4, tones=("f4", "f3", "f2", "f1"), z=0.):
        """Tongues of fire facing the viewer: flat bands of colour with pointed tips."""
        r = np.random.default_rng(seed); o = np.asarray(o, float); d = unit(d); side = unit(np.cross(d, V(0, 0, 1)))
        for i in range(tongues):
            q = (i / max(tongues - 1, 1) - .5) * 1.5 if tongues > 1 else 0; l = length * (1 - .45 * abs(q)) * r.uniform(.8, 1.1); b = o + side * q * width * .5; sway = r.uniform(-.2, .2) * l + q * width * .35; k = r.uniform(.5, .9) * width * .22 * (1 if i % 2 else -1)
            c = [b, b + d * l * .3 + side * (k + sway * .1), b + d * l * .62 + side * (-k + sway * .5), b + d * l + side * (sway + k * .6) + V(0, l * .08, 0)]; w = width * (.62 if tongues > 1 else 1); prof = [(0, .55 * w), (.2, w), (.5, w * .62), (.8, w * .25), (1, .02)]
            f = lambda g: np.abs(g.v - .5) * 2 + g.u * .85
            s.add(ribbon(c, prof), [tones[3], (lambda g: f(g) < 1.12, tones[2]), (lambda g: f(g) < .82, tones[1]), (lambda g: f(g) < .5, tones[0])], cast=False, dz=z + (tongues - i) * .02, keep=i > 0)
    def dot(s, p, m, r=.8, dz=2.): s.add(ball(Frame(p, (0, 0, 1), (0, 1, 0)), r, r, r), m, step=.2, cast=False, dz=dz)
    def screen(s, P):
        k = DIST / (DIST - P[..., 2]); k = k * s.zoom; return np.stack([(s.ox + (P[..., 0] - s.eye[0]) * k) * SS, (s.ground - 60 + (s.eye[1] - P[..., 1]) * k) * SS, P[..., 2]], -1)
    # Printing.
    def render(s, outline=True, need=7.):
        H, W = s.h * SS, s.w * SS; Z = np.full((H, W), -1e9); NB = np.zeros((H, W, 3)); MB = np.full((H, W), -1, np.int32); PB = np.full((H, W), -1, np.int32)
        for P, N, ok, a, b, part, dz, cast in s.jobs: _raster(s.screen(P), N, ok, a, b, part, dz, Z, NB, MB, PB)
        hit = MB >= 0; NB = unit(NB)
        # One hard shadow from the light.
        lx = unit(np.cross(V(0, 1, 0), LIGHT)); ly = np.cross(LIGHT, lx); span, k, up = s.sun; mid = span / 2; size = int(span * k); SZ = np.full((size, size), -1e9)
        for P, N, ok, a, b, part, dz, cast in s.jobs:
            if cast: _depth(np.stack([(P @ lx + mid) * k, (P @ ly + up) * k, P @ LIGHT], -1), ok, SZ)
        yy, xx = np.nonzero(hit); z = Z[yy, xx]; q = DIST / (DIST - z) * s.zoom; wx = s.eye[0] + ((xx + .5) / SS - s.ox) / q; wy = s.eye[1] - ((yy + .5) / SS - (s.ground - 60)) / q; w = np.stack([wx, wy, z], -1) + NB[yy, xx] * .8
        a, b, c = (w @ lx + mid) * k, (w @ ly + up) * k, w @ LIGHT; sh = np.zeros(len(z))
        for dx, dy in ((0, 0), (.9, .4), (-.4, .9), (-.9, -.4), (.4, -.9)): sh += SZ[np.clip((b + dy * k * .5).astype(int), 0, size - 1), np.clip((a + dx * k * .5).astype(int), 0, size - 1)] > c + 1.1
        shade = np.zeros((H, W)); shade[yy, xx] = np.clip(sh / 5, 0, 1)
        # Creases: whatever has something close in front of it.
        occ = np.zeros((H, W)); base = np.where(hit, Z, -1e9)
        for r, wt in ((1.6, .9), (4., .8), (8., .6)):
            m = 0.
            for i in range(10):
                an = i * math.pi / 5 + r; dx, dy = int(round(math.cos(an) * r * SS)), int(round(math.sin(an) * r * SS)); n = np.roll(base, (dy, dx), (0, 1)); m = m + np.clip((n - base - .5) / (r * 1.6), 0, 1) * (n - base < r * 5)
            occ += wt * m / 10
        nl = NB @ LIGHT; half = V(*(LIGHT + V(0, 0, 1))); half = unit(half); spec = np.clip(NB @ half, 0, 1); lit = .5 + .5 * nl; lit = np.where(shade > .5, np.minimum(lit * .55, .39), lit) - occ * .34
        kind = np.array([{"cloth": 0, "metal": 1, "glass": 2, "emit": 3}[m["kind"]] for m in MATS]); K = np.where(hit, kind[np.maximum(MB, 0)], 0)
        gloss = np.where(shade > .5, .25, 1.); metal = .62 * lit + .10 + gloss * (.75 * spec ** 26) + .13 * np.sin(NB[..., 1] * 7 + NB[..., 0] * 3); glass = .36 * lit + .10 + gloss * (spec ** 40) + .34 * np.clip(NB[..., 1], 0, 1) ** 2
        S = np.where(K == 1, metal, np.where(K == 2, glass, lit)); R = (NB @ RIM) * (1 - np.clip(occ * 2, 0, 1))
        weight = np.array([m["weight"] for m in MATS]); M, P, D, T, Q = _resolve(MB, PB, Z, S, R, weight, SS, need); on = M >= 0; tone = np.zeros(M.shape, int)
        for i, m in enumerate(MATS):
            w = M == i
            if w.any(): tone[w] = np.digitize(T[w], m["cuts"]) if m["kind"] != "emit" else 2
        emit = np.array([m["kind"] == "emit" for m in MATS])[np.maximum(M, 0)] & on
        # Tidy: a tone nobody next to it shares is noise.
        for _ in range(2):
            same = np.zeros(M.shape, int); votes = np.zeros(M.shape + (5,), int)
            for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
                m2, t2 = np.roll(M, (dy, dx), (0, 1)), np.roll(tone, (dy, dx), (0, 1)); eq = m2 == M; same += eq & (t2 == tone)
                for t in range(5): votes[..., t] += eq & (t2 == t)
            lone = on & (same == 0) & (votes.sum(-1) >= 2); tone = np.where(lone, votes.argmax(-1), tone)
        # Lines where one part passes in front of another.
        line = np.zeros(M.shape, int)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            d2, p2, on2 = np.roll(D, (dy, dx), (0, 1)), np.roll(P, (dy, dx), (0, 1)), np.roll(on, (dy, dx), (0, 1)); e2 = np.roll(emit, (dy, dx), (0, 1)); gap = d2 - D; front = on & on2 & (p2 != P) & ~e2; line = np.maximum(line, np.where(front & (gap > 3.2), 2, np.where(front & (gap > 1.1), 1, 0)))
        tone = np.where(on & ~emit, np.maximum(tone - line, 0), tone); tone = np.where(on & ~emit & (line == 2), np.minimum(tone, 1), tone)
        ramps = np.array([m["ramp"] for m in MATS], float); out = np.zeros((s.h, s.w, 4), np.uint8); out[on, :3] = ramps[M[on], tone[on]]; out[on, 3] = 255
        # A cold edge on the side away from the light.
        edge = np.zeros(M.shape, bool)
        for dy, dx in ((0, 1), (-1, 0), (1, 0)): edge |= ~np.roll(on, (dy, dx), (0, 1))
        rims = np.array([m["rim"] or (-1, -1, -1) for m in MATS], float); r = rims[np.maximum(M, 0)]; w = on & edge & ~emit & (Q > .5) & (tone <= 1) & (r[..., 0] >= 0); out[w, :3] = r[w]
        if outline:
            best = np.full(M.shape, -1); bd = np.full(M.shape, -1e9)
            for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
                m2, d2 = np.roll(M, (dy, dx), (0, 1)), np.roll(D, (dy, dx), (0, 1)); e2 = np.roll(emit, (dy, dx), (0, 1)); w = ~on & (m2 >= 0) & ~e2 & (d2 > bd); best[w] = m2[w]; bd[w] = d2[w]
            w = best >= 0; c = ramps[best[w], 0]; out[w, :3] = np.clip(c * .46 + np.array((4, 3, 10)), 0, 255); out[w, 3] = 255
        s.M, s.tone, s.D = M, tone, D
        for f in s.after: f(out)
        return Image.fromarray(out)
    def pixels(s, pts, colour):
        """Single pixels placed by hand, at places in space."""
        c = rgb(colour)
        def f(out):
            for p in pts:
                q = s.screen(V(*p)) / SS; x, y = int(q[0]), int(q[1])
                if 0 <= x < s.w and 0 <= y < s.h: out[y, x] = c + (255,)
        s.after.append(f)

# --- A body --------------------------------------------------------------------------

class Body:
    """Posed by targets. hips, chest, head: (yaw, pitch, roll). hand_*, foot_*: where the wrist and ankle are."""
    def __init__(b, pelvis, hips, chest, head, hand_r, hand_l, foot_r, foot_l, elbow_r=(-1, -1, 0), elbow_l=(-1, -1, 0), knee_r=None, knee_l=None, lift_r=(0, 0, 0), lift_l=(0, 0, 0), scale=1., shoulder=12.6, nod=0):
        k = b.k = scale; b.hips = facing(*hips, o=pelvis); b.waist = b.hips(0, 10 * k); b.chest = facing(*chest); b.chest.o = b.waist + b.chest.u * 25 * k; b.head = facing(*head); b.head.o = b.chest.o + unit(b.chest.u + b.head.u) * 6 * k + b.head.u * 8.4 * k + b.head.f * 1.2 * k
        b.sh = {"r": b.chest(-.5 * k, -5.4 * k, shoulder * k) + V(*lift_r), "l": b.chest(-.5 * k, -5.4 * k, -shoulder * k) + V(*lift_l)}; b.hip = {"r": b.hips(0, -2 * k, 5.6 * k), "l": b.hips(0, -2 * k, -5.6 * k)}; b.el, b.wr, b.kn, b.an, b.pole = {}, {}, {}, {}, {}
        for q, h, e in (("r", hand_r, elbow_r), ("l", hand_l, elbow_l)): b.el[q], b.wr[q], b.pole["a" + q] = ik(b.sh[q], h, 21 * k, 19.5 * k, e)
        for q, h, e in (("r", foot_r, knee_r), ("l", foot_l, knee_l)): b.kn[q], b.an[q], b.pole["l" + q] = ik(b.hip[q], h, 30.5 * k, 31 * k, b.hips.f if e is None else e)
        fr = [b.hips.f, b.hips.f, lerp(b.hips.f, b.chest.f, .5), b.chest.f, b.chest.f, b.chest.f]; b.spine = Curve([b.hips(0, -7 * k), b.hips(0, 1 * k), b.waist + (b.hips.f + b.chest.f) * .3, b.chest(0, -15 * k), b.chest(0, -5.5 * k), b.chest(0, 1.2 * k)]); b.front = np.array(fr)
    def torso(b, rx=(4.5, 7., 5.4, 6.8, 5.6, 3.6), rz=(6.5, 9.6, 7.2, 10.4, 11.2, 4.2), more=0., power=2.2):
        """u: 0 crotch, about .2 hips, .4 waist, .65 ribs, .88 shoulders, 1 neck."""
        k = b.k; w = b.spine.k; return loft(b.spine, list(zip(w, [(r + more) * k for r in rx])), list(zip(w, [(r + more) * k for r in rz])), b.front, up=1, power=power)
    def upper(b, q, r=(4.5, 4.7, 3.9, 3.3), **k): return loft([b.sh[q], b.el[q]], [x * b.k for x in r], front=-b.pole["a" + q], **k)
    def fore(b, q, r=(3.3, 3.8, 3.1, 2.4), **k): return loft([b.el[q], b.wr[q]], [x * b.k for x in r], front=-b.pole["a" + q], **k)
    def thigh(b, q, r=(7.4, 7.3, 6.2, 5., 4.5), off=(0, .8, .6, 0, 0), **k): return loft([b.hip[q], b.kn[q]], [x * b.k for x in r], [x * b.k * .95 for x in r], front=b.pole["l" + q], off=off, **k)
    def shin(b, q, r=(4.4, 5.1, 4.7, 3.5, 2.9), off=(0, -1.3, -1.1, -.3, 0), **k): return loft([b.kn[q], b.an[q]], [x * b.k for x in r], [x * b.k * .92 for x in r], front=b.pole["l" + q], off=off, **k)
    def limb(b, bone, q): a, c = {"upper": (b.sh, b.el), "fore": (b.el, b.wr), "thigh": (b.hip, b.kn), "shin": (b.kn, b.an)}[bone]; o, e = a[q], c[q]; p = b.pole[("a" if bone in ("upper", "fore") else "l") + q]; return Frame(o, -p if bone in ("upper", "fore") else p, o - e)
    def on(b, bone, q, at, f=0, r=0):
        """A point beside a bone: at 0-1 along it, f towards its front, r to its side."""
        a, c = {"upper": (b.sh, b.el), "fore": (b.el, b.wr), "thigh": (b.hip, b.kn), "shin": (b.kn, b.an)}[bone]; fr = b.limb(bone, q); return lerp(a[q], c[q], at) + fr.f * f + fr.s * r

def hand(S, wrist, d, palm, m, curl=(20, 25, 30, 38), spread=9, thumb=35, thumb_curl=15, side=1, k=1., back=None, tips=None):
    """Fingers point along d; palm is the way the palm faces. curl bends each finger, 0 straight, 90 a fist. side 1 right hand, -1 left."""
    d, n = unit(d), np.asarray(palm, float); n = unit(n - d * (n @ d)); w = np.cross(d, n) * side; o = np.asarray(wrist, float); S.add(loft([o - d * .5 * k, o + d * 2.4 * k, o + d * 5 * k], [1.5 * k, 1.75 * k, 1.35 * k], [1.9 * k, 2.7 * k, 2.75 * k], front=n, power=2.8), back or m, (-1, 2)); part = S.part
    def finger(b, dirn, c, l, r, first, norm):
        a = math.radians(c); a2 = a * 1.9; d1 = dirn * math.cos(a) + norm * math.sin(a); d2 = dirn * math.cos(a2) + norm * math.sin(a2); d3 = dirn * math.cos(a2 * 1.35) + norm * math.sin(a2 * 1.35); p = [b, b + d1 * l * .42, b + d1 * l * .42 + d2 * l * .33, b + d1 * l * .42 + d2 * l * .33 + d3 * l * .25]; S.add(loft(p, [r, r * .98, r * .9, r * .72], front=norm), m if tips is None else [m, (lambda g: g.u > .72, tips)], (-1, 2), step=.28)
    for i, (x, l) in enumerate(((2.15, 4.9), (.75, 5.5), (-.68, 5.1), (-2., 4.1))):
        a = math.radians(-(i - 1.4) * spread * -1); q = d * math.cos(a) - w * math.sin(a) * (1 if i > 1.4 else 1) * (1); q = unit(d + w * math.tan(math.radians((1.4 - i) * spread))); finger(o + d * 4.7 * k + w * x * k, q, curl[i], l * k, .92 * k, i == 0, n)
    t = unit(d * math.cos(math.radians(thumb + 20)) + w * math.sin(math.radians(thumb + 20)) + n * .25); finger(o + d * 1.2 * k + w * 2. * k, t, thumb_curl, 5. * k, 1.05 * k, False, unit(n - w * .8))

def boot(S, ankle, toe, m, sole, k=1., up=(0, 1, 0), bend=0, heel=0., detail=None, length=1., plat=0.):
    """A shoe from the ankle. toe: the way it points. bend lifts the heel and leaves the toes flat."""
    fr = Frame(ankle, toe, up); L = length; b = math.radians(bend); floor = -6.4 * k; ball = 6.6 * k * L
    def flex(P):
        # Everything ahead of the ball of the foot bends back up to the ground.
        q = P - fr.o; x, y, z = q @ fr.f, q @ fr.u, q @ fr.s; t = np.clip((x - ball) / (3. * k), 0, 1) * b; dx, dy = np.maximum(x - ball, 0), y - floor; x2 = np.where(x > ball, ball + dx * np.cos(t) - dy * np.sin(t), x); y2 = np.where(x > ball, floor + dx * np.sin(t) + dy * np.cos(t), y); return fr.many(x2, y2, z)
    def flat(P):
        q = P - fr.o; x, y, z = q @ fr.f, q @ fr.u, q @ fr.s; return flex(fr.many(x, np.maximum(y, floor + 1.3 * k), z))
    path = [fr(-4.6 * k, -3.2 * k), fr(-1 * k, -2.0 * k), fr(4 * k * L, -3.6 * k), fr(9 * k * L, -4.9 * k), fr(12.4 * k * L, -5.4 * k)]; S.add(loft(path, [2.8 * k, 4.4 * k, 3.6 * k, 2.6 * k, 1.5 * k], [2.7 * k, 3.4 * k, 3.5 * k, 3.6 * k, 2.4 * k], front=fr.u, up=1, power=2.3), m if detail is None else [m] + detail, (-1, 2), warp=flat); top = S.part
    q = plat / 2; p2 = [fr(-4.9 * k, floor + .7 * k - q), fr(0, floor + (.9 + heel) * k - q), fr(6 * k * L, floor + .7 * k - q), fr(12.6 * k * L, floor + .9 * k - q)]; S.add(loft(p2, [1.0 * k + q, 1.05 * k + q, .95 * k + q, .95 * k + q], [2.9 * k, 3.2 * k, 3.9 * k, 2.8 * k], front=fr.u, up=1, power=3.), sole, (-1, 2), warp=flex, keep=True); return fr

def neck(S, b, m, r=3.5): S.add(loft([b.chest(-.6, -3), b.chest(0, 1.5), b.head(-1.4, -5)], [r + 1.2, r, r - .1], front=b.chest.f, up=1), m)

# --- Presentation --------------------------------------------------------------------

def floor(image, ground, back, line=None):
    """Set the figure on a plain floor with its reflection, like a sprite sheet."""
    w, h = image.size; bg = np.array(rgb(back), float); a = np.array(image).astype(float); out = np.tile(bg, (h, w, 1)); fl = bg * .88; out[ground:] = fl
    for y in range(ground, h):
        s = ground - 1 - (y - ground); k = max(.34 - (y - ground) * .012, .06)
        if s >= 0: m = a[s, :, 3:] / 255; out[y] = out[y] * (1 - m * k) + a[s, :, :3] * m * k
    m = a[..., 3:] / 255; m[ground + 2:] = 0; out = out * (1 - m) + a[..., :3] * m; return Image.fromarray(np.round(out).astype(np.uint8))

def big(image, k): return image.resize((image.width * k, image.height * k), 0)
