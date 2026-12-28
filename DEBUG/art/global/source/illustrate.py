"""Illustration tools for the splash art: human figures, hanging cloth, ink and light.

Forms are meshes with a cel-shaded value at every point. Everything is painted
large, then brought down to real pixels and a small palette by `finish`.
"""
from math import atan2, cos, hypot, pi, radians, sin
import random
import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

W, H, SS = 460, 540, 3
LIGHT = np.array([.52, -.62, .59])


def rgb(h): return tuple(bytes.fromhex(h))
def lerp(a, b, t): return a + (b - a) * t
def layer(): return Image.new("RGBA", (W * SS, H * SS))


def curve(points, n=60, closed=False):
    """Smooth line through the points, evenly spaced."""
    p = np.array(points, float); m = len(p); out = []
    for i in range(m if closed else m - 1):
        g = (lambda k: p[k % m]) if closed else (lambda k: p[min(max(k, 0), m - 1)])
        a, b, c, d = g(i - 1), g(i), g(i + 1), g(i + 2)
        for t in np.linspace(0, 1, 16, endpoint=False): out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    out.append(p[0] if closed else p[-1]); out = np.array(out)
    s = np.r_[0, np.cumsum(np.hypot(*np.diff(out[:, :2], axis=0).T))]; at = np.linspace(0, s[-1], n)
    return np.stack([np.interp(at, s, out[:, k]) for k in range(out.shape[1])], 1)


def normals(c):
    d = np.gradient(c[:, :2], axis=0); d /= np.maximum(np.hypot(d[:, 0], d[:, 1]), 1e-6)[:, None]
    return np.stack([-d[:, 1], d[:, 0]], 1)


class Painting:
    def __init__(self, im=None): self.im = im or layer(); self.d = ImageDraw.Draw(self.im)

    def poly(self, pts, color, a=255): self.d.polygon([(x * SS, y * SS) for x, y in pts], fill=(rgb(color) if isinstance(color, str) else tuple(color)) + (a,))

    def mesh(self, P, V, ramp, ink="05050f", edge=1.0, ends=(False, False)):
        """P: rows of points, V: brightness 0-1 at each."""
        n = len(ramp); cols = [rgb(c) + (255,) for c in ramp]; Q = P * SS
        v = (V[:-1, :-1] + V[1:, :-1] + V[:-1, 1:] + V[1:, 1:]) / 4; tone = np.clip((v * n).astype(int), 0, n - 1)
        for i in range(len(P) - 1):
            for j in range(P.shape[1] - 1):
                self.d.polygon([tuple(Q[i, j]), tuple(Q[i, j + 1]), tuple(Q[i + 1, j + 1]), tuple(Q[i + 1, j])], fill=cols[tone[i, j]], outline=cols[tone[i, j]])
        if edge:
            sides = [P[:, 0], P[:, -1]] + ([P[0]] if ends[0] else []) + ([P[-1]] if ends[1] else [])
            for s in sides: self.d.line([tuple(q) for q in s * SS], fill=rgb(ink) + (255,), width=max(1, round(edge * SS)), joint="curve")

    def limb(self, joints, left, right, ramp, start=0., end=2., bias=0., gloss=.0, ink="05050f", edge=1.0, bend=.0, wrap=0.):
        """A human limb: `left` and `right` give the outline either side, as (t, width); t runs 0-2 over the two bones."""
        a, b, c = map(np.array, joints); t = np.linspace(0, 2, 81)
        line = np.array([lerp(a, b, k) if k <= 1 else lerp(b, c, k - 1) for k in t], float)
        for _ in range(5): line[1:-1] = (line[:-2] + 2 * line[1:-1] + line[2:]) / 4  # Soft joint
        n = normals(line); keep = (t >= start - 1e-6) & (t <= end + 1e-6); line, n, t = line[keep], n[keep], t[keep]
        wl, wr = (np.interp(t, *zip(*q)) for q in (left, right)); us = np.linspace(-1, 1, 25)
        P = np.stack([line + n * (np.where(u < 0, wl, wr) * u)[:, None] for u in us], 1); V = np.zeros(P.shape[:2])
        for j, u in enumerate(us):
            nz = max(0, 1 - u * u) ** .5; lit = n[:, 0] * u * LIGHT[0] + n[:, 1] * u * LIGHT[1] + nz * LIGHT[2]
            V[:, j] = .16 + .62 * np.clip(lit, 0, 1) + bias
            if gloss: V[:, j] += gloss * (np.abs(lit - .93) < .05) * (np.sin(t * 5 + 1) > -.55)
            if wrap: V[:, j] -= .13 * (np.sin(t * wrap + u * 1.7) > .82)
        self.mesh(P, V, ramp, ink, edge); return P

    def cloth(self, left, right, ramp, folds=5, depth=.34, bias=0., hem=None, nu=90, nv=70, bow=0., ink="05050f", edge=1.1, twist=1.2, seed=1, fade=0.):
        """A hanging sheet between two edges, given from the top down. hem(u) is how far down it reaches."""
        rng = random.Random(seed); A, B = curve(left, nv), curve(right, nv); us = np.linspace(0, 1, nu); vs = np.linspace(0, 1, nv)
        k1, k2, k3 = rng.random() * 6, rng.random() * 6, rng.random() * 6; P = np.zeros((nv, nu, 2)); V = np.zeros((nv, nu))
        for j, u in enumerate(us):
            reach = hem(u) if hem else 1.; at = np.clip(vs * reach, 0, 1); a = np.stack([np.interp(at, vs, A[:, q]) for q in (0, 1)], 1); b = np.stack([np.interp(at, vs, B[:, q]) for q in (0, 1)], 1)
            P[:, j] = a + (b - a) * u; span = b - a; long = np.maximum(np.hypot(span[:, 0], span[:, 1]), 1e-6); nrm = np.stack([-span[:, 1], span[:, 0]], 1) / long[:, None]
            P[:, j] += nrm * (bow * sin(pi * u) * long * at)[:, None]
            uu = u + .055 * sin(u * 9 + k3) + .03 * sin(u * 21 + k2); ph = uu * folds * 2 * pi + k1 + np.sin(at * 5 + u * 7 + k3) * .35 + np.sin(at * 3.1 + k2) * twist; amp = np.clip(.25 + at * 1.1, 0, 1) * (.62 + .38 * sin(u * 13 + k1))
            wave = np.sin(ph) * .75 + np.sin(ph * 2.3 + k3 + at * 2) * .32
            V[:, j] = .46 + depth * wave * amp + bias - fade * at
        self.mesh(P, V, ramp, ink, edge, (False, True)); return P

    def blob(self, points, ramp, round_=8., bias=0., ink="05050f", edge=1.1, smooth=True, light=.62):
        """Any outline, swelling towards the middle."""
        pts = curve(points, 140, True) if smooth else np.array(points, float); m = Image.new("L", self.im.size); ImageDraw.Draw(m).polygon([tuple(q) for q in pts * SS], fill=255)
        x0, y0, x1, y1 = m.getbbox(); pad = int(round_ * SS * 2); box = (max(0, x0 - pad), max(0, y0 - pad), min(m.width, x1 + pad), min(m.height, y1 + pad)); mm = m.crop(box)
        h = np.zeros((mm.height, mm.width)); solid = np.array(mm) > 0
        for f in (1., .5): h += np.array(mm.filter(ImageFilter.GaussianBlur(round_ * SS * f)), float) / 255 * round_ * SS * f * 1.6
        gy, gx = np.gradient(h); nz = 1 / np.sqrt(gx * gx + gy * gy + 1); lit = (-gx * LIGHT[0] - gy * LIGHT[1] + LIGHT[2]) * nz
        tone = np.clip(((.16 + light * np.clip(lit, 0, 1) + bias) * len(ramp)).astype(int), 0, len(ramp) - 1); out = np.zeros((*tone.shape, 4), np.uint8)
        out[..., :3] = np.array([rgb(c) for c in ramp], np.uint8)[tone]; out[..., 3] = solid * 255; self.im.alpha_composite(Image.fromarray(out), box[:2])
        if edge: self.d.line([tuple(q) for q in pts * SS] + [tuple(pts[0] * SS)], fill=rgb(ink) + (255,), width=max(1, round(edge * SS)), joint="curve")
        return m

    def stroke(self, points, width, color, a=255, taper=(.0, .0), n=60, clip=None):
        """Brush line, thin at the ends."""
        c = curve(points, n); nrm = normals(c); t = np.linspace(0, 1, n); w = width / 2 * np.where(t < .5, lerp(taper[0], 1, np.minimum(1, t * 2.6)), lerp(taper[1], 1, np.minimum(1, (1 - t) * 2.6)))
        pts = [tuple(q * SS) for q in np.r_[c[:, :2] + nrm * w[:, None], (c[:, :2] - nrm * w[:, None])[::-1]]]; tgt = layer(); ImageDraw.Draw(tgt).polygon(pts, fill=rgb(color) + (a,))
        if clip is not None: tgt.putalpha(ImageChops.multiply(tgt.getchannel("A"), clip))
        self.im.alpha_composite(tgt)

    def finger(self, base, angle, bones, widths, ramp, bias=0., curl=0.):
        """bones: lengths. Each joint turns by `curl` degrees."""
        pts = [np.array(base, float)]
        for k, l in enumerate(bones): a = radians(angle + curl * k); pts.append(pts[-1] + l * np.array([cos(a), sin(a)]))
        c = curve(pts, 22); n = normals(c); w = np.interp(np.linspace(0, 1, 22), np.linspace(0, 1, len(widths)), widths); w[-1] *= .35; w[-2] *= .75; us = np.linspace(-1, 1, 9)
        P = np.stack([c + n * (w * u)[:, None] for u in us], 1); V = np.stack([.16 + .62 * np.clip(n[:, 0] * u * LIGHT[0] + n[:, 1] * u * LIGHT[1] + max(0, 1 - u * u) ** .5 * LIGHT[2], 0, 1) + bias for u in us], 1)
        for q in np.linspace(0, 21, len(bones) + 1)[1:-1]: V[int(q)] -= .16
        self.mesh(P, V, ramp, edge=.7)

    # --- Force ---------------------------------------------------------------

    def ink_sweep(self, points, width, colors, seed=1, rough=.5, n=170, strands=54):
        """A dry-brush sweep: solid where it starts, torn into bristles where it ends. colors: core to edge."""
        rng = random.Random(seed); c = curve(points, n); nrm = normals(c); t = np.linspace(0, 1, n); body = np.sin(np.clip(t * 1.08, 0, 1) ** .62 * pi) ** .8 * width / 2
        for k in range(strands):
            u = (k + .5) / strands * 2 - 1; s = rng.random() * .10 + abs(u) ** 3 * .14; e = 1 - rng.random() * rough * (.35 + abs(u)); wob = rng.random() * 6; col = colors[min(len(colors) - 1, int(abs(u) ** 1.7 * len(colors) + rng.random() * .7))]
            on = (t >= s) & (t <= e)
            if on.sum() < 4: continue
            mid = c[on, :2] + nrm[on] * (body[on] * u * (1 + .05 * np.sin(t[on] * 14 + wob)))[:, None]; tt = np.linspace(0, 1, on.sum()); w = np.maximum(body[on] / strands * 1.9, .35) * np.minimum(1, np.minimum(tt * 9, (1 - tt) * 5)) + .12
            pts = np.r_[mid + nrm[on] * w[:, None], (mid - nrm[on] * w[:, None])[::-1]] * SS; self.d.polygon([tuple(q) for q in pts], fill=rgb(col) + (255,))

    def shard(self, x, y, angle, long, wide, tones):
        """Crystal splinter with four facets. tones: dark, mid, light, edge."""
        a = radians(angle); ax, n = np.array([cos(a), sin(a)]), np.array([-sin(a), cos(a)]); o = np.array([x, y], float); tip, tail = o + ax * long * .64, o - ax * long * .36; l, r = o + n * wide / 2, o - n * wide / 2; m = o + ax * long * .06 + n * wide * .10
        for tri, c in (((tip, l, m), 1), ((tail, l, m), 0), ((tip, r, m), 2), ((tail, r, m), 1)): self.poly(tri, tones[c])
        self.d.line([tuple(tip * SS), tuple(m * SS), tuple(tail * SS)], fill=rgb(tones[3]) + (255,), width=2)

    def flare(self, x, y, r, color, spikes=4, turn=0., thin=.05, core="ffffff"):
        for k in range(spikes):
            a = turn + k * 2 * pi / spikes; z = r * (1 if k % 2 == 0 or spikes < 6 else .55); q = a + pi / 2; w = r * thin
            self.poly([(x + cos(q) * w, y + sin(q) * w), (x + cos(a) * z, y + sin(a) * z), (x - cos(q) * w, y - sin(q) * w)], color)
        self.d.ellipse([(x - r * .11) * SS, (y - r * .11) * SS, (x + r * .11) * SS, (y + r * .11) * SS], fill=rgb(core) + (255,))


def glow(im, radius, color=None, power=1.):
    """Soft light spilling out of a layer."""
    a = im.getchannel("A").filter(ImageFilter.GaussianBlur(radius * SS)).point(lambda v: min(255, int(v * power)))
    if color: out = Image.new("RGBA", im.size, rgb(color) + (0,))
    else:
        b = im.filter(ImageFilter.GaussianBlur(radius * SS)); arr = np.array(b).astype(float); out = Image.fromarray(arr.clip(0, 255).astype(np.uint8))
    out.putalpha(a); return out


def finish(im, back=None, colors=128, scale=2):
    """To real pixels and a small palette. Returns (cut-out, picture on `back`)."""
    a = np.array(im).astype(float).reshape(H, SS, W, SS, 4); al = a[..., 3:].sum((1, 3)); c = (a[..., :3] * a[..., 3:]).sum((1, 3)) / np.maximum(al, 1); al = al[..., 0] / (SS * SS)
    cut = np.dstack([c, np.floor(al / 255 * 6 + .5) / 6 * 255]).clip(0, 255).astype(np.uint8); cut = Image.fromarray(cut)
    pal = Image.fromarray(np.array(cut)[..., :3]).quantize(colors, Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB"); pal.putalpha(cut.getchannel("A")); shown = (back or Image.new("RGBA", (W, H), "#090b1a")).copy(); shown.alpha_composite(pal)
    return pal, shown.convert("RGB").resize((W * scale, H * scale), Image.NEAREST)
