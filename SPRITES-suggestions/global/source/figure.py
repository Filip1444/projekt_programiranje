"""A posable figure for concept art: slim, six and a half heads tall, dark outline,
and a kit of small parts (cuffs, bands, plates, patterned cloth) to dress it with.

Everything is still forge.py: rounded forms, stepped tones, whole pixels. Clothes
are written in the frame of the bone they sit on, so a pose can be changed freely.
"""
from math import atan2, cos, degrees, hypot, radians, sin
import random
import numpy as np
from PIL import Image
import forge
from forge import Sprite, rgb

W, H, GROUND = 172, 150, 142
forge.W, forge.H, forge.OX, forge.OY = W, H, 0, 0
OUTLINE = "0b0916"
INK = ("070913", "10152a", "1d2644", "33406c", "5c6fae"); STEEL = ("171d30", "36415c", "64728e", "a0afc6", "ecf2fa"); GOLD = ("4a2a14", "8a5a24", "d09a3c", "ffd878", "fff6cf")


class Fig(Sprite):
    def __init__(self, pelvis, lean, head, near_arm, far_arm, near_leg, far_leg, reach=0):
        """Angles in degrees, positive leans to the right. Arms: elbow, hand. Legs: knee, ankle."""
        super().__init__(); self.pose = {}; self.k = 1.; self.back, self.front = {}, {}; self.gone = np.zeros((H, W), bool); self.world = lambda p: p
        a = radians(lean); px, py = pelvis; self.torso_at = lambda p: (px + p[0] * cos(a) - p[1] * sin(a), py + p[0] * sin(a) + p[1] * cos(a))
        b = radians(head); hx, hy = self.torso_at((2.5 + reach, -45.5)); self.head_at = lambda p: (hx + ((p[0] - 25) * cos(b) - (p[1] - 17) * sin(b)) * .74, hy + ((p[0] - 25) * sin(b) + (p[1] - 17) * cos(b)) * .74)
        t = self.torso_at; self.j = dict(na=(t((-8.6, -29.5)),) + near_arm, fa=(t((9.6, -29.5)),) + far_arm, nl=(t((-3.6, 1)),) + near_leg, fl=(t((4.4, 1)),) + far_leg)

    # --- Frames: which part of the body the next points belong to ---
    def on(self, where, k=1.): self.xf = where; self.k = k; return self
    def free(self): return self.on(self.world)
    def torso(self): return self.on(self.torso_at)
    def head(self): return self.on(self.head_at, .74)
    def bone(self, limb, part):
        """(across, along): across in pixels, forward positive; along from 0 at the top joint to 1."""
        (ax, ay), (bx, by) = self.j[limb][part:part + 2]; dx, dy = bx - ax, by - ay; n = hypot(dx, dy) or 1; return self.on(lambda p: (ax + dx * p[1] + dy / n * p[0], ay + dy * p[1] - dx / n * p[0]))
    def at(self, points): return [tuple(self.xf(p[:2])) + tuple(r * self.k for r in p[2:]) for p in points]

    # --- Drawing ---
    def shape(self, mat, points, depth=3., smooth=False, bias=0., shadow=2, contrast=1.): self.last = super().shape(mat, points, max(.8, depth * self.k), smooth, bias, shadow, contrast); return self.last
    def limb(self, mat, points, bias=0., shadow=2, contrast=1., posed=False): self.last = super().limb(mat, points, bias, shadow, contrast, posed); return self.last
    def px(self, points, color):
        for p in points: self.light([p], color)
    def line(self, *lines, c, under=None, gap=1):
        """Fine lines; `under` puts a darker one below, `gap` makes stitches."""
        for l in lines:
            path = self._path(self.at(l))
            for i, (x, y) in enumerate(path):
                if i % gap or not (0 <= x < W and 0 <= y < H): continue
                self.fixed[(x, y)] = rgb(c)
                if under and y + 1 < H and self.ramp[y + 1, x] >= 0: self.fixed[(x, y + 1)] = rgb(under)
    def folds(self, *lines, change=-1):
        for l in lines: self.seam(l, change)
    def pattern(self, kind, color, mask=None, skip=()):
        """A woven pattern on the last piece of cloth, only where some light reaches it."""
        m = self.last if mask is None else mask
        for y, x in zip(*np.nonzero(m)):
            hit = dict(dots=x % 4 == 0 and y % 4 == (x // 4 % 2) * 2, diamonds=(x + y) % 6 == 0 and (x - y) % 6 == 0 or (x + y) % 6 == 3 and (x - y) % 6 == 3, stripes=(x + y) % 5 < 2, bars=y % 4 == 0, wave=(y + (x // 2 % 2)) % 5 == 0, brick=y % 4 == 0 or (x + (y // 4 % 2) * 3) % 6 == 0, check=(x // 2 + y // 2) % 2 == 0, code=(x * 7 + x // 3) % 5 < 2)[kind]
            if hit and self.tone[y, x] >= 1 and (x, y) not in self.fixed: self.fixed[(x, y)] = rgb(color if self.tone[y, x] >= 2 else shade(color, .6))
    def border(self, light, dark=None, sides="all", mask=None):
        """An edging along the last shape: hem, lapel, rim of a plate."""
        m = self.last if mask is None else mask; e = np.zeros_like(m)
        if sides in ("all", "low"): e[:-1] |= m[:-1] & ~m[1:]
        if sides in ("all", "top"): e[1:] |= m[1:] & ~m[:-1]
        if sides in ("all", "front"): e[:, :-1] |= m[:, :-1] & ~m[:, 1:]
        if sides in ("all", "back"): e[:, 1:] |= m[:, 1:] & ~m[:, :-1]
        for y, x in zip(*np.nonzero(e)): self.fixed[(x, y)] = rgb(light if self.tone[y, x] >= 2 or not dark else dark)
    def gem(self, x, y, c, big=False):
        x, y = (round(v) for v in self.xf((x, y))); r = 2 if big else 1
        for j in range(-r, r + 1):
            for i in range(-r + abs(j), r - abs(j) + 1):
                if 0 <= x + i < W and 0 <= y + j < H: self.fixed[(x + i, y + j)] = rgb(c)
        self.fixed[(x, y - (r > 1))] = rgb("ffffff")

    # --- Body ---
    def leg(self, side, mat, bias=0., size=1.):
        h, k, a = self.j[side + "l"]; b = bias - (.16 if side == "f" else 0); m = lambda p, q, t: (p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t)
        self.free().limb(mat, [h + (6.2 * size,), m(h, k, .4) + (5.7 * size,), k + (3.7 * size,), m(k, a, .3) + (4. * size,), a + (2.5 * size,)], b); self.bone(side + "l", 0).folds([(-4, .2), (3, .34)], [(3, .1), (5, .4)]); self.bone(side + "l", 1).folds([(-3, .06), (3, .1)])
    def boot(self, side, mat, sole, turn=0., flip=1, heel=False, bias=0.):
        """turn: how far the heel is lifted, in degrees."""
        x, y = self.j[side + "l"][2]; a = radians(turn); go = lambda p: (x + (p[0] * cos(a) - p[1] * sin(a)) * flip, y + p[0] * sin(a) + p[1] * cos(a)); self.on(go)
        self.shape(mat, [(-3.6, -4), (3.4, -4), (4.4, 1), (8, 3.4), (11.4, 5), (11.6, 7), (-4, 7), (-4.2, 2)], 3, False, bias - (.14 if side == "f" else 0)); self.line([(-4, 7), (11, 7)], c=sole); self.folds([(-2, 1), (4, 1)], [(4, 3), (3, 6)])
        if heel: self.line([(-5, 3), (-6, 0)], c=sole)
    def arm(self, side, mat, bias=0., size=1.):
        s, e, h = self.j[side + "a"]; b = bias - (.16 if side == "f" else 0); m = lambda p, q, t: (p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t)
        self.free().limb(mat, [s + (4. * size,), m(s, e, .45) + (3.7 * size,), e + (2.7 * size,), m(e, h, .35) + (3. * size,), h + (1.9 * size,)], b); self.bone(side + "a", 0).folds([(-2, .5), (2, .62)])
    def cuff(self, limb, part, a, b, wide, mat, trim=None, flare=0., bias=0., depth=2.6):
        """A sleeve, greave or band round a limb from a to b."""
        far = -.14 if limb[0] == "f" else 0; self.bone(limb, part).shape(mat, [(-wide, a), (wide, a), (wide + flare, b), (-wide - flare, b)], depth, False, bias + far)
        if trim: self.line([(-wide, a), (wide, a)], [(-wide - flare, b), (wide + flare, b)], c=trim if limb[0] == "n" else shade(trim, .75))
    def bands(self, limb, part, spots, wide, c, under=None):
        self.bone(limb, part)
        for t in spots: self.line([(-wide, t), (wide, t + .03)], c=c if limb[0] == "n" else shade(c, .7), under=under)
    def fist(self, side, mat, bias=.08, to=None):
        x, y = to or self.j[side + "a"][2]; self.free().shape(mat, [(x - 2.6, y - 2.6), (x + 2, y - 3), (x + 3.2, y - .6), (x + 2.6, y + 2.6), (x - 2, y + 3), (x - 3.2, y + .6)], 2.2, True, bias - (.1 if side == "f" else 0)); self.folds([(x, y - 1), (x + 3, y - 1)], [(x, y + 1), (x + 3, y + 1)])
    def hand(self, side, mat, angle, fan=20, long=1., bias=.08, thumb=-1):
        x, y = self.j[side + "a"][2]; b = bias - (.1 if side == "f" else 0); go = lambda px, py, a, l: (px + cos(radians(a)) * l, py + sin(radians(a)) * l); self.free()
        for i in range(4): a = angle + (i - 1.5) * fan; k = go(*go(x, y, angle, 2.4), angle + 90, (i - 1.5) * 1.5); self.limb(mat, [k + (.95,), go(*k, a, 2.6 * long) + (.85,), go(*k, a + 8, (4.6, 5.4, 5, 3.6)[i] * long) + (.6,)], b - .06 * (i % 2), 1)
        t = go(x, y, angle + 80 * thumb, 2); self.limb(mat, [t + (1.,), go(*t, angle + 48 * thumb, 3.4 * long) + (.7,)], b, 0); self.limb(mat, [(x, y, 2.2), go(x, y, angle, 2.6) + (2.5,)], b, 0)
    def body(self, mat, wide=1., bias=0.):
        """Shoulders to hips, narrow at the waist."""
        s = wide; self.torso().shape(mat, [(-6.4 * s, -33), (0, -35.5), (7.6 * s, -33), (10.6 * s, -29), (8.6 * s, -21), (6 * s, -11), (7.6 * s, -2), (7 * s, 4), (-6.6 * s, 4), (-7.2 * s, -2), (-5.2 * s, -11), (-8 * s, -21), (-9.6 * s, -29)], 5.4, True, bias); self.folds([(1, -31), (1, -20)], [(1.6, -17), (1, -5)], [(-4, -13), (-2, -6)], [(5, -13), (4, -6)])
    def neck(self, mat, bias=0.): (x, y), (u, v) = self.torso_at((.6, -33)), self.head_at((23, 27)); self.free().limb(mat, [(x, y, 3.2), (u, v, 2.7)], bias)
    def strip(self, mat, points, wide, bias=0., seed=0, twist=.33):
        """A flat ribbon that turns over as it flies: narrow and dark on edge, broad and bright when it faces the light."""
        from PIL import ImageDraw
        c = forge.curve(np.array(self.at(points), float)[:, :2], False, 7); n = len(c); top = len(self.ramps[mat]) - 1; whole = np.zeros((H, W), bool)
        for i in range(n - 1):
            (x0, y0), (x1, y1) = c[i], c[i + 1]; face = cos(i * twist + seed); w = wide / 2 * (.42 + .58 * abs(face)) * min(1, (n - 1 - i) / n * 3 + .15); d = hypot(x1 - x0, y1 - y0) or 1; ox, oy = -(y1 - y0) / d * w * .55, (x1 - x0) / d * w * .55; oy += w * .5 * (1 if oy >= 0 else -1)
            im = Image.new("1", (W, H)); ImageDraw.Draw(im).polygon([(x0 - ox, y0 - oy), (x0 + ox, y0 + oy), (x1 + ox, y1 + oy), (x1 - ox, y1 - oy)], fill=1, outline=1); m = np.array(im)
            tone = int(np.clip(round((.52 + bias + .3 * face * abs(face)) * top), 0, top)); self.ramp[m] = mat; self.tone[m] = tone; whole |= m
            for k in [k for k in self.fixed if m[k[1], k[0]]]: del self.fixed[k]
        low = whole.copy(); low[:-1] &= ~whole[1:]; self.tone[low] = np.maximum(0, self.tone[low] - 1); up = whole.copy(); up[1:] &= ~whole[:-1]; self.tone[up] = np.minimum(top, self.tone[up] + 1); self.last = whole

    def chain(self, points, light="a0afc6", dark="36415c"):
        for i, (x, y) in enumerate(self._path(self.at(points))):
            if 0 <= x < W - 1 and 0 <= y < H: self.fixed[(x, y)] = rgb(light if i % 3 else dark); (i % 3 == 1) and self.fixed.update({(x + 1, y): rgb(dark)})
    def fire(self, x, y, tall, wide, lean=0., seed=0, front=True, tones=("8f1f14", "d8481c", "ff8a2e", "ffd070", "fffbe0")):
        """A flame of flat rows, darkest outside."""
        x, y = self.xf((x, y))
        for n, c in enumerate(tones):
            t, w = tall * (1 - n * .17), wide * (1 - n * .2)
            for j in range(int(t)):
                q = j / t; half = w / 2 * (1 - q) ** .75 * (1 if q > .12 else .72); mid = x + lean * j + sin(j * .5 + seed) * 2. * q
                if half > .3: self.streak_world(round(mid - half), round(mid + half), round(y - j), c, front)
    def streak_world(self, a, b, y, c, front):
        for x in range(a, b + 1):
            if 0 <= x < W and 0 <= y < H: (self.front if front else self.back)[(x, y)] = rgb(c)
    def scatter(self, edge, seed, reach=26, tints=("ff9ad6",)):
        """Everything left of `edge` comes away in blocks, more of it the further left."""
        rng = random.Random(seed)
        for y in range(0, H - 2, 3):
            for x in range(0, W - 2, 3):
                if x > edge or not (self.ramp[y:y + 3, x:x + 3] >= 0).any() or rng.random() > (edge - x) / reach + .12: continue
                dx, dy = rng.randrange(2, 12) + (edge - x) // 5, rng.randrange(-3, 5); keep = rng.random() < .75; size = rng.choice((1, 2, 2, 3))
                for j in range(3):
                    for i in range(3):
                        if self.ramp[y + j, x + i] < 0: continue
                        c = self.fixed.pop((x + i, y + j), None) or self.ramps[self.ramp[y + j, x + i]][self.tone[y + j, x + i]]; self.ramp[y + j, x + i] = -1; self.gone[y + j, x + i] = True; X, Y = x + i - dx, y + j - dy
                        if keep and i < size and j < size and 0 <= X < W and 0 <= Y < H: self.back[(X, Y)] = rgb(rng.choice(tints)) if rng.random() < .06 else c
    def echo(self, dx, dy, a, b):
        """The same person, somewhere else: only an outline and scan lines."""
        m = self.ramp >= 0; e = m & ~(np.roll(m, 1, 0) & np.roll(m, -1, 0) & np.roll(m, 1, 1) & np.roll(m, -1, 1))
        for y, x in zip(*np.nonzero(m)):
            X, Y = x + dx, y + dy
            if 0 <= X < W and 0 <= Y < H and (e[y, x] or y % 3 == 0): self.back[(int(X), int(Y))] = rgb(a if e[y, x] else b)

    # --- Loose light and sparks: no outline, behind or in front ---
    def spark(self, points, color, front=True):
        for p in points:
            x, y = (round(v) for v in self.xf(p[:2]))
            for i in range(p[2] if len(p) > 2 else 1):
                for j in range(p[2] if len(p) > 2 else 1):
                    if 0 <= x + i < W and 0 <= y + j < H: (self.front if front else self.back)[(x + i, y + j)] = rgb(color)
    def streak(self, points, color, front=True):
        for x, y in self._path(self.at(points)):
            if 0 <= x < W and 0 <= y < H: (self.front if front else self.back)[(x, y)] = rgb(color)

    def picture(self, ground="5b5e70", edge=None):
        """On a plain floor that mirrors it a little, so that nothing distracts from the design."""
        im = Image.new("RGBA", (W, H)); solid = (self.ramp >= 0)
        for y, x in zip(*np.nonzero(solid)): im.putpixel((int(x), int(y)), self.ramps[self.ramp[y, x]][self.tone[y, x]] + (255,))
        for (x, y), c in self.fixed.items(): im.putpixel((int(x), int(y)), c + (255,)); solid[y, x] = True
        near = np.zeros_like(solid); near[1:] |= solid[:-1]; near[:-1] |= solid[1:]; near[:, 1:] |= solid[:, :-1]; near[:, :-1] |= solid[:, 1:]
        for y, x in zip(*np.nonzero(near & ~solid & ~self.gone)): im.putpixel((int(x), int(y)), rgb(edge or OUTLINE) + (255,))
        back = Image.new("RGBA", (W, H)); [back.putpixel(k, c + (255,)) for k, c in self.back.items()]; back.alpha_composite(im); [back.putpixel(k, c + (255,)) for k, c in self.front.items()]
        deep = 26; out = Image.new("RGBA", (W, GROUND + deep), rgb(ground) + (255,)); out.paste(rgb(shade(ground, .9)) + (255,), (0, GROUND, W, GROUND + deep)); mirror = back.crop((0, GROUND - deep * 2, W, GROUND)).transpose(Image.FLIP_TOP_BOTTOM).resize((W, deep), Image.NEAREST)
        for y in range(deep):
            for x in range(W):
                r, g, b, a = mirror.getpixel((x, y))
                if a: base = out.getpixel((x, GROUND + y)); t = .34 * (1 - y / deep); out.putpixel((x, GROUND + y), tuple(int(p + (q - p) * t) for p, q in zip(base[:3], (r, g, b))) + (255,))
        out.alpha_composite(back.crop((0, 0, W, GROUND))); return out.convert("RGB")


def shade(c, t): return "".join("%02x" % min(255, int(v * t)) for v in rgb(c))
