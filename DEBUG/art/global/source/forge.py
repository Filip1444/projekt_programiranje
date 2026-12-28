"""Small sprite renderer: rounded forms, one light, stepped tones, crisp pixels.

Parts are written in the coordinates of the standing design. `xf` moves each
point to where the current bone or piece of cloth has gone in this frame.
"""
import numpy as np
from PIL import Image

W, H, SS = 112, 88, 4
OX, OY = 24, 14  # Standing design (64x72) to animation cell.
FLAT = False  # True for bosses and props: plain planes in three tones with a lit edge, no roundness.
BULGE = 0.  # How far big plates curve inwards, as a part of their smaller side. 0 leaves them level behind the edge.


def window(points, pad):
    """Whole-pixel box around a part, so only its own area is computed."""
    p = np.array(points, float)
    x0, y0 = np.clip(np.floor(p.min(0) - pad).astype(int), 0, (W - 1, H - 1))
    x1, y1 = np.clip(np.ceil(p.max(0) + pad).astype(int), (x0 + 1, y0 + 1), (W, H))
    yy, xx = np.mgrid[y0 * SS:y1 * SS, x0 * SS:x1 * SS]
    return (x0, y0, x1, y1), (xx + .5) / SS, (yy + .5) / SS


LIGHT = np.array([.50, -.62, .60]); LIGHT /= np.linalg.norm(LIGHT)


def rgb(h): return tuple(bytes.fromhex(h))


def curve(points, closed=True, steps=8):
    p = np.array(points, float); n = len(p); out = []
    for i in range(n if closed else n - 1):
        g = (lambda k: p[k % n]) if closed else (lambda k: p[min(max(k, 0), n - 1)])
        a, b, c, d = g(i - 1), g(i), g(i + 1), g(i + 2)
        for t in np.linspace(0, 1, steps, endpoint=False):
            out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    if not closed: out.append(p[-1])
    return np.array(out)


class Sprite:
    def __init__(self):
        self.ramp = np.full((H, W), -1); self.tone = np.zeros((H, W), int)
        self.fixed = {}; self.ramps = []
        self.xf = lambda p: p

    def at(self, points):
        return [tuple(np.add(self.xf((p[0], p[1])), (OX, OY))) + tuple(p[2:]) for p in points]

    def material(self, *colors):
        self.ramps.append([rgb(c) for c in colors]); return len(self.ramps) - 1

    def _place(self, box, height, mask, mat, bias, shadow, contrast):
        gy, gx = np.gradient(height, 1 / SS)
        nz = 1 / np.sqrt(gx ** 2 + gy ** 2 + 1)
        lit = (-gx * LIGHT[0] - gy * LIGHT[1] + LIGHT[2]) * nz
        c = slice(SS // 2, None, SS)
        m, lit = mask[c, c], lit[c, c]
        x0, y0, x1, y1 = box; h, w = m.shape
        n = len(self.ramps[mat])
        tone = np.clip(np.floor((lit * contrast + (1 - contrast) * .6 + bias) * n), 0, n - 1).astype(int)
        if FLAT:
            # One plain tone per plane. Light is a thin edge above, shade a thin edge below.
            base = np.clip(int(round((.62 + bias) * (n - 1))), 1, max(1, n - 2)); edge = lit * contrast + (1 - contrast) * .6 + bias
            tone = np.where(edge > .82, min(n - 1, base + 1), np.where(edge < .16, base - 1, base)).clip(0, n - 1).astype(int)
        # Remove single-pixel noise so each tone reads as a deliberate shape.
        for _ in range(2):
            fixed = tone.copy()
            for y, x in zip(*np.nonzero(m)):
                near = [tone[j, i] for j, i in ((y-1, x), (y+1, x), (y, x-1), (y, x+1)) if 0 <= j < h and 0 <= i < w and m[j, i]]
                if near and tone[y, x] not in near: fixed[y, x] = max(set(near), key=near.count)
            tone = fixed
        full = np.zeros((H, W), bool); full[y0:y1, x0:x1] = m; toned = np.zeros((H, W), int); toned[y0:y1, x0:x1] = tone
        m, tone = full, toned
        if shadow:
            cast = np.zeros_like(m)
            cast[1:, :] |= m[:-1, :]; cast[:, :-1] |= m[:, 1:]; cast[1:, :-1] |= m[:-1, 1:]
            cast &= ~m & (self.ramp >= 0)
            self.tone[cast] = np.maximum(0, self.tone[cast] - shadow)
        self.ramp[m] = mat; self.tone[m] = tone[m]
        for key in [k for k in self.fixed if m[k[1], k[0]]]: del self.fixed[key]
        return m

    def limb(self, mat, points, bias=0., shadow=1, contrast=.8, posed=False):
        """Tapered tube through (x, y, radius) points."""
        c = curve(points if posed else self.at(points), False)
        box, PX, PY = window(c[:, :2], c[:, 2].max() + 1)
        height = np.zeros_like(PX); mask = np.zeros_like(PX, bool)
        for (ax, ay, ar), (bx, by, br) in zip(c[:-1], c[1:]):
            dx, dy = bx - ax, by - ay
            t = np.clip(((PX - ax) * dx + (PY - ay) * dy) / max(dx * dx + dy * dy, 1e-6), 0, 1)
            r = ar + (br - ar) * t
            d2 = (PX - ax - dx * t) ** 2 + (PY - ay - dy * t) ** 2
            height = np.maximum(height, np.sqrt(np.maximum(r * r - d2, 0))); mask |= d2 <= r * r
        return self._place(box, height, mask, mat, bias, shadow, contrast)

    def shape(self, mat, points, depth=4., smooth=True, bias=0., shadow=1, contrast=.8):
        """Filled outline, rounded over `depth` pixels at its edge."""
        points = self.at(points)
        p = curve(points) if smooth else np.array(points, float)
        if BULGE:
            across = min(np.ptp(p[:, 0]), np.ptp(p[:, 1]))
            if across > 20 and depth > 1.5: depth = max(depth, across * BULGE); contrast = max(contrast, .92)
        box, PX, PY = window(p, 1)
        q = np.roll(p, -1, 0); inside = np.zeros_like(PX, bool); dist = np.full_like(PX, 1e9)
        left, top = PX[0, 0], PY[0, 0]
        # Each edge only counts within `depth` of itself, so only that much is computed.
        reach = lambda low, high, start: slice(max(0, int((low - start) * SS) - 1), max(0, int((high - start) * SS) + 3))
        for (ax, ay), (bx, by) in zip(p, q):
            dx, dy = bx - ax, by - ay
            part = reach(min(ay, by) - depth, max(ay, by) + depth, top), reach(min(ax, bx) - depth, max(ax, bx) + depth, left); X, Y = PX[part], PY[part]
            t = np.clip(((X - ax) * dx + (Y - ay) * dy) / max(dx * dx + dy * dy, 1e-6), 0, 1)
            gx, gy = X - ax - dx * t, Y - ay - dy * t; dist[part] = np.minimum(dist[part], gx * gx + gy * gy)
            if ay != by:
                rows = reach(min(ay, by), max(ay, by), top); X, Y = PX[rows], PY[rows]
                inside[rows] ^= ((ay > Y) != (by > Y)) & (X < dx * (Y - ay) / dy + ax)
        dist = np.sqrt(dist)
        e = np.clip(dist / depth, 0, 1)
        height = np.where(inside, depth * np.sqrt(1 - (1 - e) ** 2), 0)
        return self._place(box, height, inside, mat, bias, shadow, contrast)

    def _path(self, points):
        seen = []
        for (ax, ay), (bx, by) in zip(points[:-1], points[1:]):
            n = int(np.ceil(max(abs(bx - ax), abs(by - ay), 1)))
            for i in range(n + 1):
                k = (int(round(ax + (bx - ax) * i / n)), int(round(ay + (by - ay) * i / n)))
                if k not in seen: seen.append(k)
        return seen

    def seam(self, points, change=-1):
        """Panel line or fold: shift the tones already there."""
        for x, y in self._path(self.at(points)):
            if 0 <= x < W and 0 <= y < H and self.ramp[y, x] >= 0:
                self.tone[y, x] = np.clip(self.tone[y, x] + change, 0, len(self.ramps[self.ramp[y, x]]) - 1)

    def light(self, points, color):
        """Unshaded pixels: glow lines and metal glints."""
        for x, y in self._path(self.at(points * 2 if len(points) == 1 else points)):
            if 0 <= x < W and 0 <= y < H: self.fixed[(x, y)] = rgb(color)

    def image(self, rim="7a4a9c"):
        out = Image.new("RGBA", (W, H)); r = rgb(rim)
        for y in range(H):
            for x in range(W):
                if self.ramp[y, x] < 0: continue
                ramp = self.ramps[self.ramp[y, x]]; c = ramp[self.tone[y, x]]
                # Neon bounce along the unlit back edge separates dark cloth from the night.
                if x and self.ramp[y, x - 1] < 0 and self.tone[y, x] < len(ramp) - 2:
                    c = tuple(int(a * .45 + b * .55) for a, b in zip(c, r))
                out.putpixel((x, y), c + (255,))
        for (x, y), c in self.fixed.items(): out.putpixel((x, y), c + (255,))
        if self.pose.get("settle"):  # Rolls and slides rest on whatever part is lowest.
            box = out.getbbox(); grounded = Image.new("RGBA", out.size)
            grounded.alpha_composite(out.crop(box), (box[0], OY + 71 - (box[3] - box[1]))); out = grounded
        return out
