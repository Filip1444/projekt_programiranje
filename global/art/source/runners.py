"""The six Breakline runners. Each function draws one runner in any pose.

Coordinates describe the standing design; `on`, `arm`, `leg`, `soft`, `cloak`
and `skirt` say which bone or piece of cloth the following parts follow.
"""
from forge import Sprite
from rig import Rig, GROUND, LEGS

INK = ("060814", "0e1328", "1a2140", "2b3560", "465487")
STEEL = ("1b2136", "343d5a", "5b678a", "93a1c0", "d3def0")

# Limb thickness along its length: 0 is the shoulder or hip, 1 the elbow or knee, 2 the wrist or ankle.
ARM = ((0, 3.0), (.45, 2.75), (.95, 2.0), (1.3, 2.35), (2, 1.6), (2.6, 1.7))
LEG = ((0, 4.2), (.4, 3.9), (.95, 2.7), (1.3, 3.0), (2, 2.0))


def muscle(joints, profile, start, end, size):
    """Tube points for part of a limb, swelling and narrowing like the muscle under it."""
    a, b, c = joints; out = []
    for t in sorted({start, end, *(k for k, _ in profile if start < k < end)}):
        (p, q), u = ((a, b), t) if t <= 1 else ((b, c), t - 1)
        radius = next(r0 + (r1 - r0) * (t - k0) / (k1 - k0) for (k0, r0), (k1, r1) in zip(profile, profile[1:]) if t <= k1)
        out.append((p[0] + (q[0] - p[0]) * u, p[1] + (q[1] - p[1]) * u, radius * size))
    return out


class Actor(Sprite):
    def __init__(self, arms, pose):
        super().__init__(); self.rig = Rig(arms, pose); self.pose = self.rig.pose; self.arms = arms
        # Once the legs cross, far-side trim has to stay behind the near leg.
        self.apart = "nthigh" in pose

    def on(self, bone): self.xf = self.rig.bone(bone)
    def soft(self, bone, anchor, hanging, reach=22., amount=1.4): self.xf = self.rig.loose(bone, anchor, hanging, reach, amount)
    def cloak(self): self.xf = self.rig.cloak()
    def skirt(self, thigh): self.xf = self.rig.skirt(thigh)

    def _posed(self, mat, points, bias):
        self.xf = lambda p: p
        return self.limb(mat, self.at(points), bias, posed=True)

    def arm(self, side, mat, points, bias=0.): self._posed(mat, self.rig.chain(side, "arm", points), bias)
    def leg(self, side, mat, points, bias=0.):
        covered = self._posed(mat, self.rig.chain(side, "leg", points), bias)
        if side == "n": self.near_leg = covered
    def sleeve(self, side, mat, start, end, size=1., bias=0.):
        self.arm(side, mat, muscle(self.arms[side], ARM, start, end, size if side == "n" else size * .9), bias)
    def trouser(self, side, mat, start=0, end=2, size=1., bias=0.):
        self.leg(side, mat, muscle(LEGS[side], LEG, start, end, size if side == "n" else size * .9), bias)
    def hips(self, mat, bias=0.):
        """Narrow athletic hips, the seat behind and a flat front."""
        self.on("pelvis")
        self.shape(mat, [(30, 35.4), (36.8, 35.4), (38.2, 39), (38.6, 42.6), (34, 45), (28, 44.6), (26.6, 41.8), (28, 38.4)], 3.6, True, bias)
    def waist(self, mat, bias=0.):
        """Stomach: drawn before the chest, whose shadow falls on it."""
        self.on("chest")
        self.shape(mat, [(28.6, 26), (38.8, 26), (37.6, 31), (36.8, 35), (37.4, 39.6), (29.2, 39.6), (30, 35), (29.2, 31)], 3.4, True, bias)
        self.seam([(35, 31), (35, 38)], -1); self.seam([(32, 33), (32, 37)], -1)
    def neck(self, mat, top, base, bias=0.):
        self._posed(mat, [self.rig.bone(b)(p[:2]) + (p[2],) for b, p in (("head", top), ("chest", base))], bias)

    def under(self, draw):
        """Draw far-side trim only where the near leg has not covered it."""
        # Legs are drawn far to near, so near-leg pixels are found by re-tracing it.
        ramp, tone, fixed = self.ramp.copy(), self.tone.copy(), dict(self.fixed)
        cover = self.near_leg
        draw()
        self.ramp[cover], self.tone[cover] = ramp[cover], tone[cover]
        self.fixed = {k: v for k, v in self.fixed.items() if not cover[k[1], k[0]]}
        self.fixed.update({k: v for k, v in fixed.items() if cover[k[1], k[0]]})

    def weapon(self, grip, body, glow):
        """Compact courier pistol, held along the far forearm."""
        if not self.pose["gun"]: return
        self.on("ffore"); x, y = self.arms["f"][2]
        self.shape(grip, [(x - 3.4, y + 1), (x + .4, y + 1), (x + .4, y + 4), (x - 3.4, y + 3.2)], 1.4, False)
        self.shape(body, [(x - .8, y), (x + 2.2, y), (x + 2.2, y + 8), (x + .2, y + 9.6), (x - .8, y + 9)], 1.6, False, .12)
        self.light([(x + 1, y + 3), (x + 1, y + 6)], glow)

    def motes(self):
        """Hush's loose pixels drift behind the hem and re-form."""
        p = self.pose; hem = self.rig.cloak()((24, 60)); k = p["phase"]
        def move(q):
            dx, dy = q[0] - 24, q[1] - 60; own = (q[0] * 7 + q[1] * 3) % 5 / 5
            drift = ((k + own) % 1 - own) if self.apart else 0
            grow = 1 + .5 * p["stream"]
            y = hem[1] + dy * (1 - .3 * p["stream"]) - 4 * p["stream"] * drift - 6 * p["vert"] * (-dx / 14)
            return (hem[0] + dx * grow - 4 * drift, y if p["air"] else min(y, GROUND - 2))
        self.xf = move


def legs(s, cloth, boot, sole, near_bias=0.):
    s.trouser("f", cloth, bias=-.13)
    s.on("ffoot")
    s.shape(boot, [(38.2, 61), (42.8, 61), (43.2, 65.5), (47.6, 68), (47.8, 70), (38.2, 70)], 2.6, False, -.10)
    s.light([(38, 70), (47, 70)], dim(sole))
    s.trouser("n", cloth, bias=near_bias)
    s.on("nfoot")
    s.shape(boot, [(25, 60.5), (30.2, 60.5), (30.6, 65.2), (34.8, 68), (35, 70), (24.6, 70)], 2.8, False)
    s.light([(25, 70), (34, 70)], sole)


def dim(color): return "".join("%02x" % int(v * .55) for v in bytes.fromhex(color))


def vesper(pose):
    """The lead. Carries the packet the whole story turns on."""
    s = Actor(dict(n=((25.8, 23.8), (22.8, 30.6), (24.6, 37.4)), f=((40, 23.6), (43.2, 30.8), (43.4, 37.6))), pose)
    ink = s.material(*INK); steel = s.material(*STEEL); bone = s.material("4b4660", "847d92", "bdb5b8", "e8e0d4", "fffaf0")
    red = s.material("5c1230", "a01f3c", "e63b46", "ff7a66"); glass = s.material("04060f", "0a1022", "162040", "31487a")
    # Twin streamers: the broken ends of a relay ribbon.
    s.soft("chest", (27, 21), False)
    s.limb(red, [(27, 21, 1.6), (20, 22.5, 1.9), (13.5, 20.5, 1.5), (7, 23, .7)], .05)
    s.soft("chest", (27, 23), False)
    s.limb(red, [(27, 23, 1.4), (20.5, 27, 1.6), (15, 27, 1.2), (11, 30, .6)], -.12)
    s.sleeve("f", bone, 0, 1.9, 1.05, -.16)
    s.sleeve("f", ink, 2, 2.5, 1.1, .05)
    s.weapon(ink, steel, "3ef4f2")
    legs(s, ink, bone, "ff5a4f")
    # The packet rides on the back hip, clear of the body so it is never lost in motion.
    s.on("pelvis")
    s.shape(ink, [(21, 35), (31, 35.6), (31, 40.4), (21, 40)], 2, False, .1)  # Mount: holds it to the belt.
    s.shape(steel, [(15.6, 32.6), (24.6, 31.6), (25.6, 42), (16.4, 43)], 2.2, False, -.06)
    s.seam([(16, 36), (25, 35)], -2)
    s.light([(18, 38), (18, 40)], "3ef4f2"); s.light([(20, 38), (20, 39)], "3ef4f2"); s.light([(22, 40), (22, 40)], "1a7f96")
    s.on("nthigh")
    s.seam([(33, 44), (31, 52)], 1); s.seam([(27, 54), (32, 53)], -1)
    s.shape(red, [(25.8, 51.5), (31.8, 51), (31.6, 54.6), (25.8, 55)], 2, False)
    s.hips(ink)
    s.waist(ink, .04)
    # Cropped storm jacket, cut on the diagonal, close over the ribs.
    s.on("chest")
    s.shape(bone, [(26, 21), (31, 18.6), (36, 18.8), (40, 21.4), (41, 25), (38.8, 29.4), (34.4, 30.4), (30, 33.6), (28.6, 29.6), (25.8, 25)], 4.4, True, -.08)
    s.seam([(31, 28), (34, 29), (39, 27)], -1)
    s.light([(39, 21), (30, 31)], "1a2140"); s.light([(39, 22), (30, 32)], "2b3560")
    # Swept helmet and closed collar.
    s.neck(ink, (32.6, 17, 2.7), (32.6, 18.6, 2.8))
    s.on("head")
    s.shape(bone, [(24, 8.5), (28.5, 4.6), (35, 4), (39.4, 7.5), (39.6, 12), (37.4, 16.4), (32, 17.4), (28.6, 14.5), (26.5, 11)], 5)
    s.shape(glass, [(33, 7), (38.6, 7), (40, 10.5), (39, 14.5), (36.4, 17), (33.6, 14.8), (32.4, 10.5)], 3, True, .02)
    s.seam([(25, 9), (31, 8)], -1); s.light([(28, 12), (30, 12)], "e63b46")
    # The breakline: one stroke, interrupted.
    s.light([(38, 8), (37, 10)], "9ffcff"); s.light([(36, 12), (35, 14)], "3ef4f2")
    s.on("chest")
    s.shape(bone, [(28.4, 18.2), (33, 16.8), (37.6, 17.2), (38.4, 20.2), (33.6, 22), (27.6, 21.2)], 2.6)
    # Near arm, hand close to the packet.
    s.sleeve("n", bone, 0, 1.85, 1.08, .06)
    s.sleeve("n", ink, 2, 2.55, 1.1, .14)
    s.on("nupper")
    s.shape(red, [(21.8, 25), (27.4, 26.6), (26.6, 29), (21, 27.4)], 1.6, False)
    return s.image()


def tether(pose):
    """Bridge rigger. Makes the crossings other runners use."""
    s = Actor(dict(n=((25.2, 24), (21.8, 31.4), (23, 38.6)), f=((40.6, 24), (43.8, 31.5), (44.4, 40.6))), pose)
    ink = s.material(*INK); steel = s.material(*STEEL)
    ochre = s.material("4a2418", "8a4a1c", "cf8425", "f6b73c", "ffe08a"); canvas = s.material("171c2c", "2c3546", "4b5764", "74827f", "a3ad98")
    # Winch drum on the back, hook hanging ready.
    s.on("chest")
    s.shape(steel, [(18, 24), (22, 21), (27, 23), (28.5, 28), (26, 33), (21, 33.5), (17.6, 29.5)], 2.6, True, -.08)
    s.shape(ochre, [(20.6, 26), (23.4, 25), (25.4, 27.6), (23.6, 30.4), (20.8, 29.8)], 2)
    s.light([(22, 27), (23, 28)], "171c2c")
    s.soft("chest", (19, 31), True)
    s.light([(19, 31), (18, 34), (17, 40), (18, 47)], "93a1c0")
    s.light([(18, 47), (20, 49), (19, 52), (16, 52), (15, 50)], "f6b73c"); s.light([(18, 47), (18, 49)], "ffe08a")
    s.sleeve("f", canvas, 0, 1.4, 1.15, -.12)
    s.on("ffore")
    s.shape(steel, [(41.4, 34.4), (46.8, 33.8), (47, 39.8), (42, 40.4)], 2.4, False); s.light([(43, 37), (45, 37)], "ffbe51")
    s.sleeve("f", ink, 2, 2.35, 1.25, .1)
    s.weapon(ink, steel, "ffbe51")
    legs(s, canvas, ink, "f6b73c")
    s.on("nshin")
    s.shape(ochre, [(26.4, 50.5), (32.6, 50), (32.4, 56), (27, 56.4)], 2, False)
    if s.apart: s.on("fshin"); s.under(lambda: s.shape(ochre, [(35.6, 51), (40.6, 51), (40.4, 55.6), (36, 55.6)], 2, False, -.12))
    else: s.on("fshin"); s.shape(ochre, [(35.6, 51), (40.6, 51), (40.4, 55.6), (36, 55.6)], 2, False, -.12)
    s.hips(canvas)
    s.waist(canvas, .02)
    # Work vest: broad across the shoulders, strapped in at the ribs.
    s.on("chest")
    s.shape(ochre, [(25.4, 21.4), (30, 19), (36, 19), (40.8, 21.6), (41.8, 25.4), (39, 30.6), (37.2, 34.6), (33.6, 35.4), (29.6, 34.6), (28.6, 30.6), (24.8, 25.4)], 4.6)
    s.seam([(30, 29), (34, 30), (39, 28)], -1); s.seam([(35, 30), (35, 35)], -1)
    # Load harness crossing at a sternum ring.
    s.light([(28, 20), (33, 26), (38, 32)], "2c1a20"); s.light([(39, 21), (34, 26), (29, 33)], "2c1a20")
    s.light([(33, 26), (34, 26)], "d3def0"); s.light([(33, 27), (34, 27)], "93a1c0")
    s.on("pelvis")
    s.shape(ink, [(28, 37), (38.2, 37), (38.4, 39.6), (27.6, 39.6)], 1.6, False, .1); s.light([(34, 38), (35, 38)], "ffe08a")
    s.soft("pelvis", (38, 40), True, 14, .8)
    s.light([(38, 40), (40, 45), (38, 49), (36, 46), (37, 41)], "93a1c0")
    # Welder's plate: he worked with his back to the city and his face to the arc.
    s.neck(ink, (33, 17, 2.9), (32.8, 19, 3))
    s.on("head")
    s.shape(canvas, [(26.6, 9), (29.6, 5), (35, 4.4), (38.6, 7), (38, 14), (33, 17), (28, 15.4)], 5)
    s.shape(steel, [(32.4, 5.6), (40, 6.4), (41.2, 9.6), (39.8, 16.8), (36, 19), (32, 15.6)], 2.8, False, -.02)
    s.seam([(34, 17), (38, 17)], -1)
    s.light([(39, 8), (37, 11)], "ffe08a"); s.light([(36, 13), (34, 16)], "f6b73c")
    s.shape(ochre, [(26.6, 7.6), (32.6, 7), (32.6, 9.4), (26.6, 10.2)], 1.4, False)
    s.sleeve("n", canvas, 0, 1.7, 1.18, .02)
    s.sleeve("n", ink, 1.75, 2.45, 1.4, .14)
    s.on("chest")
    s.shape(ochre, [(21.4, 23.4), (25.4, 20.2), (28.6, 21.8), (27.8, 25.4), (22, 27.2)], 2.4)
    return s.image()


def hush(pose):
    """Walked through a scanner once and never fully came back."""
    s = Actor(dict(n=((27, 24.6), (25.4, 32), (26.4, 39)), f=((38.8, 24), (40.4, 31), (40.4, 38))), pose)
    ink = s.material(*INK); void = s.material("020308", "04060f", "080b1a")
    cloak = s.material("120d2a", "241a4a", "3f2d78", "6549ab", "9a7be0"); lining = s.material("4a1450", "96277f", "e24fae", "ff9ad6")
    # Arms stay hidden in the cloak until a move needs them.
    s.sleeve("f", ink, 0, 1.9, .88, .1); s.sleeve("f", lining, 2, 2.3, 1.08)
    s.weapon(ink, cloak, "ff9ad6")
    legs(s, ink, ink, "9a7be0", .04)
    s.hips(ink)
    s.cloak()
    s.shape(lining, [(33, 24), (40, 26), (42.6, 40), (44.5, 54), (40.6, 57), (38, 46), (34.6, 36)], 3, True, -.10)
    s.waist(ink, .06)
    s.on("chest")
    s.shape(ink, [(27, 21.6), (32, 19.6), (37, 20), (39.8, 23), (39.6, 27), (37.4, 31), (33, 31.6), (29, 30.4), (26.8, 26)], 4, True, .06)
    s.light([(36, 25), (35, 29)], "ff9ad6"); s.light([(35, 32), (34, 35)], "e24fae")
    s.sleeve("n", ink, 0, 1.9, .92, .12); s.sleeve("n", lining, 2, 2.3, 1.08)
    # Long cloak, heavier on the near side.
    s.cloak()
    s.shape(cloak, [(28.6, 19), (32.6, 20.4), (31.6, 28), (29.6, 37), (30.8, 50), (30.4, 60), (26.4, 57), (22.6, 63), (19.8, 57), (22, 45), (23.8, 35), (23.2, 28), (24, 22.6)], 5)
    s.shape(cloak, [(35, 20.4), (39.8, 21.4), (42.4, 25.4), (42.6, 33), (44, 43), (43, 45), (40.6, 36), (39, 27)], 3, True, -.05)
    for fold in ([(27, 27), (25, 42), (24, 56)], [(29, 32), (27, 46), (28, 57)]): s.seam(fold, -1)
    s.seam([(24, 34), (22, 50)], 1); s.seam([(30, 25), (28, 38)], 1)
    # The hem has not caught up with the rest of the body.
    s.motes()
    for x, y, c in ((18, 60, "6549ab"), (16, 57, "9a7be0"), (17, 64, "3f2d78"), (14, 61, "e24fae"), (12, 56, "6549ab"), (20, 66, "6549ab"), (15, 66, "9a7be0"), (10, 60, "9a7be0"), (24, 66, "3f2d78")):
        s.light([(x, y)], c)
    for x, y, c in ((18, 56, "3f2d78"), (12, 63, "3f2d78")): s.light([(x, y), (x + 1, y), (x + 1, y + 1), (x, y + 1)], c)
    # Peaked hood holding nothing at all.
    s.on("head")
    s.shape(cloak, [(21.6, 5.6), (28, 3.6), (35, 3.6), (40, 7.6), (41.2, 13), (39, 19), (33, 22.4), (27, 20.6), (25.4, 14), (24.8, 9)], 5)
    s.shape(void, [(33.6, 7.4), (38, 8.4), (39.8, 12.6), (38.4, 17.4), (35, 19.8), (32.4, 16.6), (31.8, 11.4)], 3)
    s.seam([(24, 7), (30, 7)], 1); s.seam([(28, 12), (29, 19)], -1)
    s.light([(37, 10), (37, 12)], "ffd0ec"); s.light([(36, 14), (35, 16)], "e24fae")
    s.on("chest")
    s.shape(cloak, [(26.6, 19.6), (33, 21.4), (39, 19.4), (40.4, 23), (34, 26.4), (25.6, 24.6)], 2.6, True, .03)
    s.light([(34, 23), (35, 23)], "ff9ad6")
    return s.image()


def cinder(pose):
    """Foundry crew. The machines took the shift; she took the heat."""
    s = Actor(dict(n=((26, 24), (22.8, 30.6), (22.6, 42)), f=((39.6, 24), (42.8, 31), (43.2, 38.6))), pose)
    ink = s.material(*INK); coal = s.material("0f0c17", "201b2b", "373044", "57506a", "8b84a2")
    rust = s.material("3d0f1c", "7a1e24", "bf3a2a", "f06a35", "ffb068"); ember = s.material("a82a12", "f2611d", "ffb02e", "fff0a0")
    glass = s.material("1a0a10", "4a1418", "a8321c", "ff8a2e", "ffe08a")
    # Braid, burnt bright at the tip.
    s.soft("head", (28, 9), True, 26, 1.8)
    s.limb(coal, [(28, 9, 2.6), (22.6, 14, 2.4), (19.4, 21, 2.2), (17.8, 28, 1.9)], .05)
    s.limb(ember, [(17.8, 29, 1.8), (16.4, 34, 1.3), (17, 37.5, .6)], .05)
    for y in (13, 17, 21, 25): s.seam([(17 + (28 - y) // 4, y), (22 + (28 - y) // 4, y + 2)], -1)
    s.sleeve("f", ink, 0, 1.9, 1., -.02); s.sleeve("f", coal, 1.95, 2.5, 1.15)
    s.weapon(ink, coal, "ff8a2e")
    legs(s, ink, coal, "ff8a2e")
    s.on("nfoot"); s.light([(26, 62), (29, 62)], "f2611d")
    if s.apart: s.on("ffoot"); s.under(lambda: s.light([(39, 62), (42, 62)], "a8321c"))
    else: s.on("ffoot"); s.light([(39, 62), (42, 62)], "a8321c")
    s.hips(ink)
    # Split furnace apron over a fitted vest.
    s.waist(rust, -.06)
    s.on("chest")
    s.shape(rust, [(26.4, 21.4), (31, 19.2), (35.6, 19.2), (39.6, 21.6), (40.8, 25.6), (38.6, 29.6), (34, 30.8), (29.4, 29.6), (26, 25.6)], 4.2)
    s.skirt("fthigh")
    s.shape(rust, [(35.8, 38), (38, 38), (41, 46), (42.4, 54), (39.4, 51.5), (37.6, 45)], 2.4, True, -.12)
    s.skirt("nthigh")
    s.shape(rust, [(28.6, 38), (35.6, 38), (35.2, 46), (33.6, 57), (29.6, 54.6), (24, 57.4), (25.6, 46)], 4)
    s.seam([(30, 41), (28, 54)], -1); s.seam([(33, 41), (32, 54)], 1)
    s.on("chest"); s.seam([(35, 21), (35, 30)], -1)
    s.on("pelvis")
    s.shape(coal, [(29.2, 36.2), (37.4, 35.8), (37.8, 38.4), (28.6, 38.8)], 1.6, False, .05); s.light([(34, 37), (35, 37)], "ffe08a")
    s.on("chest")
    s.light([(38, 23), (36, 26)], "ffe08a"); s.light([(34, 28), (33, 30)], "ffb068")
    # Heat glass: a mirror the furnace looks back out of.
    s.neck(ink, (32.8, 17, 2.4), (32.8, 19, 2.5))
    s.on("head")
    s.shape(coal, [(26, 9.4), (28.8, 5), (34.4, 4), (38.4, 6.4), (38, 14), (33, 17), (28, 14.6)], 5, True, .04)
    s.shape(glass, [(32, 6.4), (38.6, 6), (40.8, 10), (40, 14.6), (36.8, 18), (33, 16.4), (31.2, 11)], 4, True, .0)
    s.light([(39, 8), (37, 11)], "fff0a0"); s.light([(36, 13), (35, 15)], "fff0a0")
    # Filter canister at the jaw, and the raised welding brim.
    s.shape(coal, [(28.6, 12.6), (33, 13.6), (33.4, 18), (29, 17.6)], 2, True, .06); s.light([(30, 15), (31, 15)], "f2611d")
    s.limb(coal, [(27.6, 7.6, 1.6), (33, 4.8, 1.8), (40, 5.6, 1)], .1)
    # Forge gauntlet, still venting.
    s.sleeve("n", ink, 0, 1.1, 1.06, .02)
    s.on("chest")
    s.shape(rust, [(22.4, 23), (25.6, 20.4), (28.8, 21.4), (28, 24.8), (23, 26.4)], 2.4)
    s.on("nfore")
    s.shape(coal, [(20.4, 30), (25.4, 29.4), (26.4, 34.4), (25, 39.4), (25.8, 43.4), (22.8, 45.4), (19.8, 42.6), (20.2, 39), (19.2, 34.4)], 3.2, True, .06)
    for y in (33, 35, 37): s.light([(21, y), (24, y)], ("ffb02e", "f2611d", "a82a12")[(y - 33) // 2])
    s.seam([(20, 40), (26, 40)], -2)
    return s.image()


def parity(pose):
    """Built to stop couriers. Repaired by one."""
    s = Actor(dict(n=((25.8, 24), (22.2, 31.8), (22.4, 41)), f=((39.8, 24), (42.8, 31.8), (43.6, 41))), pose)
    ink = s.material(*INK); shell = s.material("3c4a74", "7484ae", "aebcd8", "dfe8f6", "ffffff")
    gold = s.material("6e3d16", "b87a26", "f2c14e", "fff0a8"); cloth = s.material("0c2f3c", "125463", "1b8f98", "4fd3cc")
    # Broken halo: a Warden antenna, snapped and no longer listening.
    s.on("head")
    s.limb(shell, [(24.6, 17, .9), (20.6, 13, 1.0), (20, 7.6, 1.0), (23, 3.2, 1.0), (27, 1.6, .8)], -.05)
    s.limb(gold, [(33.6, 1.6, .8), (38, 2.6, .9), (40.4, 4.4, .6)])
    s.sleeve("f", ink, 0, 1, .95, .1)
    s.sleeve("f", shell, 1.12, 1.9, 1.08, -.06); s.sleeve("f", ink, 2, 2.35, 1.05, .12)
    s.weapon(ink, shell, "4fd3cc")
    # Thin joints, floating armour.
    s.trouser("f", ink, size=.8, bias=.05)
    s.trouser("f", shell, .15, .72, 1., -.12); s.trouser("f", shell, 1.16, 1.9, 1.02, -.10)
    s.on("ffoot")
    s.shape(shell, [(38.2, 64.6), (42.4, 64.6), (47.2, 68.4), (47.4, 70), (38, 70)], 2.2, False, -.08); s.light([(38, 70), (47, 70)], "146a72")
    s.on("fshin"); s.light([(39, 53), (40, 53)], "b87a26")
    s.trouser("n", ink, size=.8, bias=.08)
    s.trouser("n", shell, .15, .72); s.trouser("n", shell, 1.16, 1.9, 1.04)
    s.on("nfoot")
    s.shape(shell, [(25.2, 64.4), (29.8, 64.4), (34.8, 68.4), (35, 70), (24.6, 70)], 2.4, False); s.light([(25, 70), (34, 70)], "4fd3cc")
    s.on("nshin"); s.light([(28, 53), (29, 53)], "f2c14e")
    s.hips(ink, .06)
    s.shape(shell, [(27.4, 39), (32.6, 40.6), (38.4, 39), (38.4, 42), (33.8, 45.4), (27.4, 43)], 2.4)
    s.waist(ink, .14)
    s.shape(shell, [(26, 21.6), (31, 19.2), (36, 19.2), (40.2, 21.6), (40.8, 26), (38.6, 30), (34, 31.4), (29.2, 30), (26, 26)], 4.4)
    s.seam([(35, 20), (35, 30)], -1); s.seam([(29, 28), (33, 29)], -1)
    # Kintsugi: the crack that freed them, filled with gold.
    s.light([(39, 23), (36, 25), (36, 27)], "f2c14e"); s.light([(34, 28), (31, 29), (30, 32)], "f2c14e"); s.light([(38, 23)], "fff0a8")
    # A courier's sash, tied over the serial number.
    s.shape(cloth, [(28, 20.8), (30.4, 19.8), (37.4, 35.4), (37.2, 38.4), (35.2, 37)], 1.8, False)
    s.soft("chest", (36.6, 38), True, 14, 1.2)
    s.limb(cloth, [(36.6, 38, 1.6), (39.4, 44, 1.7), (38.6, 50, .9)], .05)
    s.neck(ink, (32.8, 16, 2.2), (32.8, 19, 2.4), .1)
    s.on("head")
    s.shape(shell, [(27.2, 9), (30, 5), (35, 4), (39, 6.6), (40, 11), (38, 16), (34.6, 18.2), (30.4, 16), (27.8, 13)], 5.4)
    s.seam([(30, 6), (29, 14)], -1); s.light([(28, 11), (28, 12)], "1b8f98")
    s.light([(38, 6), (37, 8), (38, 10)], "f2c14e"); s.light([(36, 12), (35, 14), (36, 17)], "f2c14e"); s.light([(37, 7)], "fff0a8")
    s.sleeve("n", ink, 0, 1, .98, .1)
    s.on("chest")
    s.shape(shell, [(21.8, 23), (25.4, 20.2), (28.6, 21.8), (27.8, 25.6), (22.2, 27.2)], 2.8)
    s.sleeve("n", cloth, 1.1, 1.9, 1.1, .02)
    s.on("nfore"); s.seam([(20, 35), (24, 34)], -1); s.seam([(20, 38), (24, 37)], -1)
    s.sleeve("n", ink, 2, 2.4, 1.12, .14)
    return s.image()


def switch(pose):
    """The seventh Governor, who lit the lamps and voted no."""
    s = Actor(dict(n=((25.8, 24), (22.6, 31), (23.8, 38.5)), f=((39.8, 23.6), (43, 31), (43.2, 38.5))), pose)
    ink = s.material(*INK); steel = s.material(*STEEL)
    rose = s.material("3a1238", "7c2a62", "c44c8c", "f48abc", "ffd3e8"); lining = s.material("1d1238", "37246a", "5a3f9c", "8a6fd0")
    glass = s.material("05040e", "0e0a20", "1e1638", "44356c"); lamp = s.material("a8501c", "f2a02e", "ffd76a", "fff6cf")
    s.sleeve("f", rose, 0, 1.8, 1.06, -.16)
    s.sleeve("f", ink, 1.95, 2.45, 1.1, .06)
    s.weapon(ink, steel, "ff8fc8")
    # Tailcoat, split behind for walking a long round. The lining is the night.
    s.cloak()
    s.shape(lining, [(29, 34), (36, 35), (35, 46), (31, 57), (27.6, 60), (28, 46)], 3, True, -.06)
    legs(s, ink, ink, "ff8fc8", .05)
    s.on("nfoot"); s.light([(26, 62), (29, 62)], "c44c8c")
    s.hips(ink)
    s.cloak()
    s.shape(rose, [(28, 33), (32, 34), (31, 43), (28.6, 53), (24.4, 63), (22.6, 56.5), (18.6, 60), (21.8, 47), (26, 39)], 3.6)
    s.seam([(27, 38), (23, 57)], -1); s.seam([(30, 38), (28, 50)], 1)
    s.on("chest")
    # Tailored: cut in at the waist, full across the chest.
    s.shape(rose, [(26, 21.4), (31, 19), (36, 19), (40.2, 21.4), (41, 25.4), (38.6, 30.4), (37, 34.4), (37.6, 38), (29, 38.4), (30, 34.4), (28.6, 30.4), (25.6, 25.4)], 4.4, True, -.05)
    s.seam([(35, 21), (35, 37)], -2); s.seam([(29, 29), (33, 30)], -1)
    # The place where the seventh tile was. Only light is left in it.
    s.light([(36, 25), (38, 25), (39, 27), (38, 29), (36, 29), (35, 27), (36, 25)], "3a1238")
    s.light([(36, 26), (38, 26)], "fff6cf"); s.light([(36, 27), (38, 27)], "ffd76a"); s.light([(36, 28), (38, 28)], "ffd76a")
    s.on("pelvis")
    s.shape(ink, [(29.4, 36.4), (37.4, 36), (37.6, 38.4), (29, 38.8)], 1.5, False, .08); s.light([(35, 37), (36, 37)], "ffd76a")
    # The lantern from the last round, still lit.
    s.soft("pelvis", (25, 38), True, 16, .8)
    s.light([(25, 38), (24, 42)], "93a1c0")
    s.shape(steel, [(21.4, 42), (26.8, 42), (27.6, 44), (20.6, 44)], 1.2, False)
    s.shape(lamp, [(21.4, 44), (26.8, 44), (26.4, 49.4), (21.8, 49.4)], 2.2, False, .16)
    s.shape(steel, [(21, 49.4), (27.2, 49.4), (27.2, 51), (21, 51)], 1.2, False, -.1)
    # A street lamp grows over the shoulder and lights the way ahead.
    s.neck(ink, (32.6, 17, 2.5), (32.4, 21, 3.3))
    s.on("head")
    s.limb(steel, [(25.4, 19, 1.1), (22.6, 12, 1.0), (23.4, 4.6, 1.0), (28.6, -.6, 1.0), (36, -1.6, .9), (41.4, .6, .9)], .04)
    s.shape(rose, [(26.4, 9), (29.2, 5.2), (34.4, 4.4), (38.4, 6.4), (39, 11), (37, 16), (32.6, 17.6), (28.4, 15), (26.6, 12)], 5)
    s.shape(glass, [(32.6, 6.6), (38, 6.4), (40, 10.4), (39, 14.6), (36.2, 17.6), (33, 15.4), (31.8, 10.8)], 3.2, True, .02)
    s.seam([(28, 8), (31, 7)], 1); s.seam([(30, 14), (32, 16)], -1)
    s.light([(38, 8), (37, 10)], "fff6cf"); s.light([(36, 13), (35, 15)], "ffd76a")
    s.shape(steel, [(39.6, .6), (44, .6), (45.6, 3.4), (38, 3.4)], 1.3, False, -.04)
    s.light([(39, 4), (45, 4)], "fff6cf"); s.light([(40, 5), (44, 5)], "ffd76a"); s.light([(41, 6), (43, 6)], "f2a02e")
    # Stand-up collar.
    s.on("chest")
    s.shape(rose, [(26, 15.6), (29.4, 18), (33.4, 20), (38.2, 17.6), (39, 21), (33.6, 23.6), (26.8, 22.6)], 2.4)
    s.seam([(28, 21), (33, 22)], -1)
    s.sleeve("n", rose, 0, 1.8, 1.08, .03)
    s.on("nfore"); s.light([(22, 36), (25, 36)], "ffd3e8")
    s.sleeve("n", ink, 2, 2.5, 1.15, .14)
    return s.image()


# Style numbers give the same moves a different body language.
ROSTER = {
    "vesper": dict(draw=vesper, role="THE CARRIER", accent="ff7a66", style=dict(lean=30, stride=1.0, arms=46, back=-4, elbow=78, sit=dict(lean=20, head=2, nupper=26, nfore=44, fupper=32, ffore=50, sway=3))),
    "tether": dict(draw=tether, role="THE RIGGER", accent="f6b73c", style=dict(low=4, lean=25, stride=.94, arms=38, back=-2, elbow=66, sit=dict(lean=-16, head=8, nupper=-42, nfore=-30, fupper=8, ffore=42, sway=2))),
    "hush": dict(draw=hush, role="THE PHASED", accent="e24fae", style=dict(low=12, lean=33, stream=.8, stride=1.02, arms=10, back=-42, elbow=14, sit=dict(lean=10, head=6, nupper=14, nfore=40, fupper=14, ffore=42, tuck=.8, sway=2))),
    "cinder": dict(draw=cinder, role="THE FURNACE HAND", accent="ff8a2e", style=dict(low=6, lean=31, stride=1.0, arms=46, back=0, elbow=86, sit=dict(lean=-6, head=-6, nupper=-24, nfore=-12, fupper=16, ffore=44, sway=16))),
    "parity": dict(draw=parity, role="THE DEFECTOR", accent="4fd3cc", style=dict(low=5, lean=21, stride=1.0, arms=40, back=2, elbow=90, sit=dict(lean=0, head=0, nupper=4, nfore=48, fupper=6, ffore=50, sway=0))),
    "switch": dict(draw=switch, role="THE LAMPLIGHTER", accent="ff8fc8", style=dict(low=10, lean=28, stride=1.0, arms=42, back=-6, elbow=74)),
}
