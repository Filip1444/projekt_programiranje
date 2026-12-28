"""Solid six-sided blocks for H.E.X.A's first form: real planes in space, one light, stepped tones.

x goes right, y down, z towards us. A block has a middle for its outer face, an axis that points out of
that face, a radius and a length. Everything is cut into planes, the nearest one wins each pixel, and the
light, the shadows blocks throw on each other and the dark lines between them come from that depth.
"""
from math import cos, pi, sin, sqrt
import numpy as np
from numba import njit
from PIL import Image

LIGHT = np.array([.50, -.62, .60]); LIGHT /= np.linalg.norm(LIGHT)
RAMPS = {
    "tile": "080716 131129 211e3f 322c5b 494180 6b61a8 9c93d6",
    "plum": "10071a 220e2e 3a1846 582762 803e86 ae62ac da99d0",
    "red": "2a0618 570d33 8f1846 cc2b5a f4567c ff8fa4 ffd0d6",
    "iron": "0a0c18 171c2f 28314a 41506d 647798 92a6c2 cddbe7",
    "pale": "4a4466 756d92 a29bb9 c8c2d6 e2deea f4f1f7 ffffff",
    "dead": "08070f 121023 1e1b37 2d284d 3e3765 544b82 6d639e",
}
NAMES = list(RAMPS)
TONES = np.array([[tuple(bytes.fromhex(c)) for c in v.split()] for v in RAMPS.values()], np.uint8)
CORNERS = [(cos(k * pi / 3), sin(k * pi / 3)) for k in range(6)]


def unit(v): v = np.asarray(v, float); return v / max(1e-9, np.linalg.norm(v))


def spin(v, axis, a):
    """v turned round axis."""
    axis = unit(axis); return v * cos(a) + np.cross(axis, v) * sin(a) + axis * np.dot(axis, v) * (1 - cos(a))


@njit(cache=True)
def _fill(pts, count, normal, zb, fb):
    h, w = zb.shape
    for f in range(len(count)):
        n = count[f]; nx, ny, nz = normal[f]
        if nz <= .02: continue
        x0 = max(0, int(pts[f, :n, 0].min())); x1 = min(w - 1, int(pts[f, :n, 0].max()) + 1)
        y0 = max(0, int(pts[f, :n, 1].min())); y1 = min(h - 1, int(pts[f, :n, 1].max()) + 1)
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                px, py = x + .5, y + .5; plus = minus = False
                for k in range(n):
                    ax, ay = pts[f, k, 0], pts[f, k, 1]; bx, by = pts[f, (k + 1) % n, 0], pts[f, (k + 1) % n, 1]
                    c = (bx - ax) * (py - ay) - (by - ay) * (px - ax)
                    if c > 1e-7: plus = True
                    elif c < -1e-7: minus = True
                if plus and minus: continue
                z = pts[f, 0, 2] - (nx * (px - pts[f, 0, 0]) + ny * (py - pts[f, 0, 1])) / nz
                if z > zb[y, x]: zb[y, x] = z; fb[y, x] = f


@njit(cache=True)
def _shade(zb, lx, ly, lz):
    """How deep in shadow a pixel is: 0 none, 1 thrown by something close, .5 by something further off."""
    h, w = zb.shape; out = np.zeros((h, w))
    for y in range(h):
        for x in range(w):
            if zb[y, x] < -1e8: continue
            for t in range(2, 34):
                u, v = int(x + lx * t), int(y + ly * t)
                if u < 0 or v < 0 or u >= w or v >= h: break
                d = zb[v, u] - zb[y, x] - lz * t
                if d > 1.2 and d < 46: out[y, x] = 1. if t < 15 else .5; break
    return out


class Hive:
    def __init__(self, w, h): self.w, self.h = w, h; self.faces = []; self.core = None

    def block(self, at, axis, r, long, mat="tile", roll=0., lift=0., mark=0, glow=0., squash=1.):
        """mark: 1 a groove, 2 a groove that is lit, 3 a lit middle as well. glow: 0 to 1, how hot its walls are at the foot."""
        n = unit(axis); up = np.array([0., -1, 0]) if abs(n[1]) < .9 else np.array([0., 0, 1.])
        u = unit(np.cross(up, n)); v = np.cross(n, u); u, v = u * cos(roll) + v * sin(roll), v * cos(roll) - u * sin(roll)
        at = np.asarray(at, float) + n * lift; ring = [u * c + v * s * squash for c, s in CORNERS]; bev = min(2.6, r * .18)
        rim = [at + q * r - n * bev for q in ring]; cap = [at + q * (r - bev * 1.25) for q in ring]; foot = [at + q * r * .94 - n * long for q in ring]
        me = len(self.faces) and self.faces[-1]["id"] + 1; common = dict(id=me, mat=NAMES.index(mat), r=r, at=at, u=u, v=v / squash, mark=mark, glow=glow, n0=n, long=long)
        self.faces.append(dict(common, p=cap, n=n, kind=0))
        for k in range(6):
            j = (k + 1) % 6; out = unit(ring[k] + ring[j]); self.faces.append(dict(common, p=[cap[k], cap[j], rim[j], rim[k]], n=unit(out + n * .95), kind=1)); self.faces.append(dict(common, p=[rim[k], rim[j], foot[j], foot[k]], n=out, kind=2))

    def heart(self, at, size, heat):
        """The hot body inside: an egg that shows wherever the blocks leave a gap."""
        self.core = np.asarray(at, float), np.asarray(size, float), heat

    def image(self, rim="b02a64", live=1.):
        w, h = self.w, self.h; F = self.faces; zb = np.full((h, w), -1e9); fb = np.full((h, w), -1); pts = np.zeros((max(1, len(F)), 6, 3))
        for i, f in enumerate(F): pts[i, :len(f["p"])] = f["p"]
        get = lambda k, t=float: np.array([f[k] for f in F], t)
        _fill(pts, np.array([len(f["p"]) for f in F]), get("n"), zb, fb)
        yy, xx = np.mgrid[:h, :w] + .5; hot = np.zeros((h, w), bool)
        if self.core:
            (cx, cy, cz), (a, b, c), heat = self.core; q = 1 - ((xx - cx) / a) ** 2 - ((yy - cy) / b) ** 2; z = np.where(q > 0, cz + c * np.sqrt(np.maximum(q, 0)), -1e9); hot = z > zb; zb = np.maximum(z, zb)
        solid = fb >= 0; solid &= ~hot; i = np.where(solid, fb, 0); n = get("n")[i]; kind = get("kind", int)[i]; mat = get("mat", int)[i]; ident = np.where(solid, get("id", int)[i], np.where(hot, -2, -1))
        P = np.stack([xx, yy, zb], -1) - get("at")[i]; r = get("r")[i]; glow = get("glow")[i]; mark = get("mark", int)[i]
        lit = (n * LIGHT).sum(-1); shadow = _shade(zb, *LIGHT); tone = 2.35 + 2.7 * lit - 1.7 * shadow
        tone -= np.clip((-zb - 6) / 55, 0, 1.6) * solid  # What lies further back gets less light.
        tone += (kind == 1) * .55 * (lit > .35)
        side = np.abs(np.stack([(P * get(k)[i]).sum(-1) for k in "uv"], -1)); a, b = side[..., 0] / r, side[..., 1] / r; hexd = np.maximum(b, a * .8660 + b * .5) / .8660
        cap = solid & (kind == 0); groove = cap & (mark > 0) & (np.abs(hexd - .56) < .75 / np.maximum(r, 1)); tone -= groove * 1.6
        tone = np.clip(np.floor(tone + .5), 0, 6).astype(int)
        # Dark lines where one block stands in front of another.
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            z2, i2 = np.roll(zb, (dy, dx), (0, 1)), np.roll(ident, (dy, dx), (0, 1)); tone[solid & (i2 != ident) & (z2 > zb + 1.) & (i2 >= 0)] = 0
        rgb = TONES[mat, tone].astype(float)
        if live:
            foot = np.clip(-(P * get("n0")[i]).sum(-1) / np.maximum(get("long")[i], 1), 0, 1); deep = solid & (kind == 2) & (glow > 0) & (tone > 0)
            for lo, c in ((.42, "5c0f36"), (.62, "95194b"), (.80, "e02f5c")): rgb[deep & (foot * glow > lo)] = tuple(bytes.fromhex(c))
            rgb[groove & (mark > 1)] = (255, 92, 128); rgb[cap & (mark > 2) & (hexd < .26)] = (255, 196, 206); rgb[cap & (mark > 2) & (hexd >= .26) & (hexd < .40)] = (255, 77, 116)
        if hot.any():
            near = np.zeros((h, w)); s = solid
            for d in range(1, 5): near += sum(np.roll(s, m, (0, 1)) for m in ((d, 0), (-d, 0), (0, d), (0, -d))) * (1 / d)
            level = np.clip(3.4 - near * .42 + self.core[2] * 1.6 - shadow, 0, 4.99).astype(int); rgb[hot] = np.array([tuple(bytes.fromhex(c)) for c in (("3a0a26", "6e1238", "b3204f", "ff3f6c", "ff9db0") if live else ("0a0914", "0c0a18", "0f0d1d", "131023", "161228"))], float)[level[hot]]
        there = solid | hot
        # A neon edge on the side away from the light keeps it apart from the night.
        edge = there & ~(np.roll(there, 1, 1) & np.roll(there, -1, 0)); edge[:, 0] = edge[-1] = False; rgb[edge] = rgb[edge] * .4 + np.array(tuple(bytes.fromhex(rim))) * .6
        return Image.fromarray(np.dstack([rgb.astype(np.uint8), there.astype(np.uint8) * 255]), "RGBA")
