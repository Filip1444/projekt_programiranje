"""The six Breakline runners. Each function draws one runner in any pose.

Coordinates describe the standing design; `on`, `arm`, `leg`, `soft`, `cloak`
and `skirt` say which bone or piece of cloth the following parts follow.
"""
from forge import Sprite
from rig import Rig, GROUND

INK = ("060814", "0e1328", "1a2140", "2b3560", "465487")
STEEL = ("1b2136", "343d5a", "5b678a", "93a1c0", "d3def0")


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
    s.leg("f", cloth, [(36.4, 41, 3.6), (39.2, 53, 2.7), (40.4, 64, 2.1)], -.13)
    s.on("ffoot")
    s.shape(boot, [(38.2, 61), (42.8, 61), (43.2, 65.5), (47.6, 68), (47.8, 70), (38.2, 70)], 2.6, False, -.10)
    s.light([(38, 70), (47, 70)], dim(sole))
    s.leg("n", cloth, [(30.5, 41, 4.1), (28.8, 53, 3.1), (27.6, 64, 2.3)], near_bias)
    s.on("nfoot")
    s.shape(boot, [(25, 60.5), (30.2, 60.5), (30.6, 65.2), (34.8, 68), (35, 70), (24.6, 70)], 2.8, False)
    s.light([(25, 70), (34, 70)], sole)


def dim(color): return "".join("%02x" % int(v * .55) for v in bytes.fromhex(color))


def vesper(pose):
    """The lead. Carries the packet the whole story turns on."""
    s = Actor(dict(n=((27.4, 24), (25.6, 30.5), (27.6, 37)), f=((38, 23.5), (41.2, 31), (40.4, 37.5))), pose)
    ink = s.material(*INK); steel = s.material(*STEEL); bone = s.material("4b4660", "847d92", "bdb5b8", "e8e0d4", "fffaf0")
    red = s.material("5c1230", "a01f3c", "e63b46", "ff7a66"); glass = s.material("04060f", "0a1022", "162040", "31487a")
    # Twin streamers: the broken ends of a relay ribbon.
    s.soft("chest", (27, 21), False)
    s.limb(red, [(27, 21, 1.6), (20, 22.5, 1.9), (13.5, 20.5, 1.5), (7, 23, .7)], .05)
    s.soft("chest", (27, 23), False)
    s.limb(red, [(27, 23, 1.4), (20.5, 27, 1.6), (15, 27, 1.2), (11, 30, .6)], -.12)
    s.arm("f", bone, [(38, 23.5, 2.7), (41.2, 31, 2.3), (40.4, 37, 2)], -.16)
    s.arm("f", ink, [(40.4, 37.5, 1.9), (39.6, 41, 1.8)], .05)
    s.weapon(ink, steel, "3ef4f2")
    legs(s, ink, bone, "ff5a4f")
    # The packet rides on the back hip, clear of the body so it is never lost in motion.
    s.on("pelvis")
    s.shape(steel, [(16.6, 32.6), (25.6, 31.6), (26.6, 42), (17.4, 43)], 2.2, False, -.06)
    s.seam([(17, 36), (26, 35)], -2)
    s.light([(19, 38), (19, 40)], "3ef4f2"); s.light([(21, 38), (21, 39)], "3ef4f2"); s.light([(23, 40), (23, 40)], "1a7f96")
    s.on("nthigh")
    s.seam([(33, 44), (31, 52)], 1); s.seam([(27, 54), (32, 53)], -1)
    s.shape(red, [(25.8, 51.5), (31.8, 51), (31.6, 54.6), (25.8, 55)], 2, False)
    s.on("pelvis")
    s.shape(ink, [(28, 30), (38, 30), (37.6, 37), (39.2, 42.5), (33, 45), (26.6, 42.5), (28.6, 37)], 4)
    # Cropped storm jacket, cut on the diagonal.
    s.on("chest")
    s.shape(bone, [(27, 20.5), (33, 19), (38.6, 21), (40, 26), (39, 34.5), (33.5, 32.5), (27.2, 37.5), (25.6, 29)], 4.5)
    s.light([(38, 22), (28, 34)], "1a2140"); s.light([(38, 23), (28, 35)], "2b3560")
    # Swept helmet and closed collar.
    s.neck(ink, (32.5, 17, 2.4), (32.2, 21, 2.8))
    s.on("head")
    s.shape(bone, [(24, 8.5), (28.5, 4.6), (35, 4), (39.4, 7.5), (39.6, 12), (37.4, 16.4), (32, 17.4), (28.6, 14.5), (26.5, 11)], 5)
    s.shape(glass, [(33, 7), (38.6, 7), (40, 10.5), (39, 14.5), (36.4, 17), (33.6, 14.8), (32.4, 10.5)], 3, True, .02)
    s.seam([(25, 9), (31, 8)], -1); s.light([(28, 12), (30, 12)], "e63b46")
    # The breakline: one stroke, interrupted.
    s.light([(38, 8), (37, 10)], "9ffcff"); s.light([(36, 12), (35, 14)], "3ef4f2")
    s.on("chest")
    s.shape(bone, [(27.4, 18.6), (33, 17), (38.4, 17.4), (39, 20.8), (33.4, 22.8), (27.4, 22)], 2.6)
    # Near arm, hand close to the packet.
    s.arm("n", bone, [(27.4, 24, 3.1), (25.6, 30.5, 2.6), (27.4, 36, 2.2)], .02)
    s.arm("n", ink, [(27.6, 37, 2.0), (29.2, 40.6, 1.8)], .14)
    s.on("chest")
    s.shape(red, [(24, 23.5), (29, 22), (29, 25.4), (24, 26.8)], 1.6, False)
    return s.image()


def tether(pose):
    """Bridge rigger. Makes the crossings other runners use."""
    s = Actor(dict(n=((27, 24.4), (23.6, 31.5), (25.5, 36.3)), f=((39, 24), (42.6, 31.5), (43.2, 41))), pose)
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
    s.arm("f", canvas, [(39, 24, 2.9), (42.6, 31.5, 2.6), (43, 35, 2.4)], -.12)
    s.on("ffore")
    s.shape(steel, [(40.4, 34.4), (45.8, 33.8), (46, 40.4), (41, 41)], 2.4, False); s.light([(42, 37), (44, 37)], "ffbe51")
    s.arm("f", ink, [(43.4, 41.6, 2.1), (43, 44, 1.9)], .1)
    s.weapon(ink, steel, "ffbe51")
    legs(s, canvas, ink, "f6b73c")
    s.on("nshin")
    s.shape(ochre, [(26.4, 50.5), (32.6, 50), (32.4, 56), (27, 56.4)], 2, False)
    if s.apart: s.on("fshin"); s.under(lambda: s.shape(ochre, [(35.6, 51), (40.6, 51), (40.4, 55.6), (36, 55.6)], 2, False, -.12))
    else: s.on("fshin"); s.shape(ochre, [(35.6, 51), (40.6, 51), (40.4, 55.6), (36, 55.6)], 2, False, -.12)
    s.on("pelvis")
    s.shape(canvas, [(27.4, 30), (39, 30), (38, 37), (39.4, 43), (33, 45), (26.4, 43), (28, 37)], 4)
    s.on("chest")
    s.shape(ochre, [(26.4, 21.4), (33, 19.6), (39.6, 21.6), (41, 27), (39.4, 36), (33, 37), (27, 36), (25.4, 28)], 4.6)
    s.seam([(35, 21), (36, 36)], -2); s.seam([(28, 33), (34, 34)], -1)
    # Load harness crossing at a sternum ring.
    s.light([(28, 21), (32, 27), (37, 34)], "2c1a20"); s.light([(39, 23), (34, 28), (28, 35)], "2c1a20")
    s.light([(33, 27), (34, 27)], "d3def0"); s.light([(33, 28), (34, 28)], "93a1c0")
    s.on("pelvis")
    s.shape(ink, [(26.6, 37), (39, 37), (39, 40), (26.6, 40)], 1.6, False, .1); s.light([(34, 38), (35, 38)], "ffe08a")
    s.soft("pelvis", (38, 40), True, 14, .8)
    s.light([(38, 40), (40, 45), (38, 49), (36, 46), (37, 41)], "93a1c0")
    # Welder's plate: he worked with his back to the city and his face to the arc.
    s.neck(ink, (33, 17, 2.7), (32.6, 21, 3))
    s.on("head")
    s.shape(canvas, [(26.6, 9), (29.6, 5), (35, 4.4), (38.6, 7), (38, 14), (33, 17), (28, 15.4)], 5)
    s.shape(steel, [(32.4, 5.6), (40, 6.4), (41.2, 9.6), (39.8, 16.8), (36, 19), (32, 15.6)], 2.8, False, -.02)
    s.seam([(34, 17), (38, 17)], -1)
    s.light([(39, 8), (37, 11)], "ffe08a"); s.light([(36, 13), (34, 16)], "f6b73c")
    s.shape(ochre, [(26.6, 7.6), (32.6, 7), (32.6, 9.4), (26.6, 10.2)], 1.4, False)
    s.arm("n", canvas, [(27, 24.4, 3.4), (23.6, 31.5, 2.9), (25.4, 36, 2.5)], .02)
    s.arm("n", ink, [(25.6, 36.6, 2.7), (28, 40, 2.4)], .14)
    s.on("chest")
    s.shape(ochre, [(23.4, 23), (28.6, 20.6), (30.6, 24), (28.6, 27), (23.6, 28)], 2.4)
    return s.image()


def hush(pose):
    """Walked through a scanner once and never fully came back."""
    s = Actor(dict(n=((27, 25), (25.6, 32), (26.4, 39)), f=((38.6, 24), (40, 31), (40, 38))), pose)
    ink = s.material(*INK); void = s.material("020308", "04060f", "080b1a")
    cloak = s.material("120d2a", "241a4a", "3f2d78", "6549ab", "9a7be0"); lining = s.material("4a1450", "96277f", "e24fae", "ff9ad6")
    # Arms stay hidden in the cloak until a move needs them.
    s.arm("f", ink, [(38.6, 24, 1.9), (40, 31, 1.7), (40, 37, 1.6)], .1); s.arm("f", lining, [(40, 37.6, 1.7), (40, 39, 1.6)])
    s.weapon(ink, cloak, "ff9ad6")
    legs(s, ink, ink, "9a7be0", .04)
    s.on("pelvis")
    s.shape(ink, [(29, 28), (38, 28), (38, 44), (29, 44)], 4)
    s.cloak()
    s.shape(lining, [(33, 24), (40, 26), (42.6, 40), (44.5, 54), (40.6, 57), (38, 46), (34.6, 36)], 3, True, -.10)
    s.on("chest")
    s.shape(ink, [(31.6, 26), (36.4, 26), (37.6, 42), (35, 50), (31.4, 44)], 3)
    s.light([(34, 30), (33, 34)], "ff9ad6"); s.light([(33, 37), (32, 40)], "e24fae")
    s.arm("n", ink, [(27, 25, 2.2), (25.6, 32, 1.9), (26.4, 37.5, 1.7)], .12); s.arm("n", lining, [(26.4, 38, 1.8), (26.5, 40, 1.6)])
    # Long cloak, heavier on the near side.
    s.cloak()
    s.shape(cloak, [(28.6, 19), (33.4, 20.4), (32.8, 30), (31.6, 42), (33, 53), (31, 61), (26.4, 57.6), (22.6, 63), (19.8, 57), (21.4, 44), (22.8, 32), (24.6, 23)], 5)
    s.shape(cloak, [(34, 20.4), (39.4, 21.4), (42.6, 30), (44, 43), (43, 45), (40.4, 36), (37.4, 28)], 3, True, -.05)
    for fold in ([(27, 27), (25, 42), (24, 56)], [(30, 32), (28, 46), (29, 57)]): s.seam(fold, -1)
    s.seam([(24, 34), (22, 50)], 1); s.seam([(31, 26), (30, 40)], 1)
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
    s = Actor(dict(n=((27.4, 24), (24.6, 30.5), (24.8, 42)), f=((38.4, 24), (41.6, 31), (41.6, 38.6))), pose)
    ink = s.material(*INK); coal = s.material("0f0c17", "201b2b", "373044", "57506a", "8b84a2")
    rust = s.material("3d0f1c", "7a1e24", "bf3a2a", "f06a35", "ffb068"); ember = s.material("a82a12", "f2611d", "ffb02e", "fff0a0")
    glass = s.material("1a0a10", "4a1418", "a8321c", "ff8a2e", "ffe08a")
    # Braid, burnt bright at the tip.
    s.soft("head", (28, 9), True, 26, 1.8)
    s.limb(coal, [(28, 9, 2.6), (22.6, 14, 2.4), (19.4, 21, 2.2), (17.8, 28, 1.9)], .05)
    s.limb(ember, [(17.8, 29, 1.8), (16.4, 34, 1.3), (17, 37.5, .6)], .05)
    for y in (13, 17, 21, 25): s.seam([(17 + (28 - y) // 4, y), (22 + (28 - y) // 4, y + 2)], -1)
    s.arm("f", ink, [(38.4, 24, 2.5), (41.6, 31, 2.2), (41.6, 38, 1.9)], -.02); s.arm("f", coal, [(41.6, 38.6, 2), (41, 42, 1.8)])
    s.weapon(ink, coal, "ff8a2e")
    legs(s, ink, coal, "ff8a2e")
    s.on("nfoot"); s.light([(26, 62), (29, 62)], "f2611d")
    if s.apart: s.on("ffoot"); s.under(lambda: s.light([(39, 62), (42, 62)], "a8321c"))
    else: s.on("ffoot"); s.light([(39, 62), (42, 62)], "a8321c")
    s.on("pelvis")
    s.shape(ink, [(28.4, 29), (38, 29), (37.2, 37), (38.6, 43), (28, 43), (29, 36)], 4)
    # Split furnace apron over a fitted vest.
    s.on("chest")
    s.shape(rust, [(28, 21), (33, 20), (38.4, 21.6), (39.4, 27), (37.4, 34), (37.8, 37), (28.6, 37.4), (28.4, 33), (26.6, 27)], 4.2)
    s.skirt("fthigh")
    s.shape(rust, [(36.4, 38), (38.8, 38), (41.6, 46), (42.4, 54), (39.4, 51.5), (37.6, 45)], 2.4, True, -.12)
    s.skirt("nthigh")
    s.shape(rust, [(28.2, 38), (36, 38), (35.4, 46), (33.6, 57), (29.6, 54.6), (24, 57.4), (25.6, 46)], 4)
    s.seam([(30, 41), (28, 54)], -1); s.seam([(33, 41), (32, 54)], 1)
    s.on("chest"); s.seam([(34, 22), (33, 36)], -1)
    s.on("pelvis")
    s.shape(coal, [(27.8, 36), (38.6, 35.6), (38.8, 38.6), (27.6, 39)], 1.6, False, .05); s.light([(34, 37), (35, 37)], "ffe08a")
    s.on("chest")
    s.light([(37, 24), (35, 27)], "ffe08a"); s.light([(34, 29), (32, 32)], "f2611d")
    # Heat glass: a mirror the furnace looks back out of.
    s.neck(ink, (32.8, 17, 2.2), (32.4, 21, 2.6))
    s.on("head")
    s.shape(coal, [(26, 9.4), (28.8, 5), (34.4, 4), (38.4, 6.4), (38, 14), (33, 17), (28, 14.6)], 5, True, .04)
    s.shape(glass, [(32, 6.4), (38.6, 6), (40.8, 10), (40, 14.6), (36.8, 18), (33, 16.4), (31.2, 11)], 4, True, .0)
    s.light([(39, 8), (37, 11)], "fff0a0"); s.light([(36, 13), (35, 15)], "fff0a0")
    # Filter canister at the jaw, and the raised welding brim.
    s.shape(coal, [(28.6, 12.6), (33, 13.6), (33.4, 18), (29, 17.6)], 2, True, .06); s.light([(30, 15), (31, 15)], "f2611d")
    s.limb(coal, [(27.6, 7.6, 1.6), (33, 4.8, 1.8), (40, 5.6, 1)], .1)
    # Forge gauntlet, still venting.
    s.arm("n", ink, [(27.4, 24, 2.8), (24.6, 30.5, 2.5)], .02)
    s.on("chest")
    s.shape(rust, [(24, 21.6), (29.4, 20.4), (30.4, 25), (25, 26.6)], 2.2)
    s.on("nfore")
    s.shape(coal, [(22.4, 30), (27.6, 29.4), (28.4, 37), (27.8, 43.6), (24.6, 45.4), (21.6, 42), (21.4, 35)], 3.2, True, .06)
    for y in (33, 35, 37): s.light([(23, y), (26, y)], ("ffb02e", "f2611d", "a82a12")[(y - 33) // 2])
    s.seam([(22, 40), (28, 40)], -2)
    return s.image()


def parity(pose):
    """Built to stop couriers. Repaired by one."""
    s = Actor(dict(n=((27.4, 24), (23.9, 32), (24.5, 41)), f=((38.4, 24), (41, 31.8), (41.8, 41))), pose)
    ink = s.material(*INK); shell = s.material("3c4a74", "7484ae", "aebcd8", "dfe8f6", "ffffff")
    gold = s.material("6e3d16", "b87a26", "f2c14e", "fff0a8"); cloth = s.material("0c2f3c", "125463", "1b8f98", "4fd3cc")
    # Broken halo: a Warden antenna, snapped and no longer listening.
    s.on("head")
    s.limb(shell, [(24.6, 17, .9), (20.6, 13, 1.0), (20, 7.6, 1.0), (23, 3.2, 1.0), (27, 1.6, .8)], -.05)
    s.limb(gold, [(33.6, 1.6, .8), (38, 2.6, .9), (40.4, 4.4, .6)])
    s.arm("f", ink, [(38.4, 24, 2.2), (41, 31.5, 1.8)], .1)
    s.arm("f", shell, [(41, 32.6, 2.3), (41.8, 40, 1.9)], -.06); s.arm("f", ink, [(41.8, 41.6, 1.7), (41.4, 44, 1.4)], .12)
    s.weapon(ink, shell, "4fd3cc")
    # Thin joints, floating armour.
    s.leg("f", ink, [(36.2, 41, 2.6), (39, 53, 2), (40.2, 64, 1.6)], .05)
    s.leg("f", shell, [(36.8, 43.4, 3.1), (38.4, 49, 2.6)], -.12); s.leg("f", shell, [(39.4, 55.5, 2.6), (40.2, 62.5, 2.1)], -.10)
    s.on("ffoot")
    s.shape(shell, [(38.2, 64.6), (42.4, 64.6), (47.2, 68.4), (47.4, 70), (38, 70)], 2.2, False, -.08); s.light([(38, 70), (47, 70)], "146a72")
    s.on("fshin"); s.light([(39, 53), (40, 53)], "b87a26")
    s.leg("n", ink, [(30.6, 41, 2.9), (28.8, 53, 2.2), (27.6, 64, 1.8)], .08)
    s.leg("n", shell, [(30.6, 43.6, 3.6), (29.8, 49.4, 2.9)]); s.leg("n", shell, [(28.6, 55.4, 3), (27.6, 62.5, 2.3)])
    s.on("nfoot")
    s.shape(shell, [(25.2, 64.4), (29.8, 64.4), (34.8, 68.4), (35, 70), (24.6, 70)], 2.4, False); s.light([(25, 70), (34, 70)], "4fd3cc")
    s.on("nshin"); s.light([(28, 53), (29, 53)], "f2c14e")
    s.on("pelvis")
    s.shape(ink, [(29.4, 30), (37, 30), (36.2, 36), (37.6, 41.6), (33, 44), (28.4, 41.6), (30, 36)], 3.4, True, .08)
    s.seam([(33, 32), (33, 40)], 1); s.seam([(31, 35), (35, 35)], -1)
    s.shape(shell, [(27.8, 38.6), (32.4, 40.4), (37.8, 38.6), (38, 42), (33.4, 45.6), (28, 42.4)], 2.4)
    s.on("chest")
    s.shape(shell, [(27, 21.6), (33, 20), (38.6, 21.4), (40, 26), (37.4, 31.6), (32.6, 33), (28.6, 31), (26, 26)], 4.6)
    s.seam([(35, 21), (34, 32)], -1)
    # Kintsugi: the crack that freed it, filled with gold.
    s.light([(39, 23), (36, 25), (36, 27)], "f2c14e"); s.light([(34, 28), (31, 29), (30, 32)], "f2c14e"); s.light([(38, 23)], "fff0a8")
    # A courier's sash, tied over the serial number.
    s.shape(cloth, [(27, 21), (30, 20), (38.4, 35.4), (37.6, 38.4), (35, 37)], 1.8, False)
    s.soft("chest", (36.6, 38), True, 14, 1.2)
    s.limb(cloth, [(36.6, 38, 1.6), (39.4, 44, 1.7), (38.6, 50, .9)], .05)
    s.neck(ink, (32.8, 16, 1.8), (32.6, 21, 2.2), .1)
    s.on("head")
    s.shape(shell, [(27.2, 9), (30, 5), (35, 4), (39, 6.6), (40, 11), (38, 16), (34.6, 18.2), (30.4, 16), (27.8, 13)], 5.4)
    s.seam([(30, 6), (29, 14)], -1); s.light([(28, 11), (28, 12)], "1b8f98")
    s.light([(38, 6), (37, 8), (38, 10)], "f2c14e"); s.light([(36, 12), (35, 14), (36, 17)], "f2c14e"); s.light([(37, 7)], "fff0a8")
    s.arm("n", ink, [(27.4, 24, 2.4), (24, 31.6, 1.9)], .1)
    s.on("chest")
    s.shape(shell, [(23.6, 23), (27.4, 20.6), (30, 23), (28, 27.4), (24.2, 28)], 2.8)
    s.arm("n", cloth, [(23.8, 32.6, 2.5), (24.4, 40, 2)], .02)
    s.on("nfore"); s.seam([(22, 35), (26, 34)], -1); s.seam([(22, 38), (26, 37)], -1)
    s.arm("n", ink, [(24.6, 41.6, 1.9), (25, 44.4, 1.6)], .14)
    return s.image()


def switch(pose):
    """The seventh Governor, who lit the lamps and voted no."""
    s = Actor(dict(n=((27.2, 24), (24.8, 31), (26, 38.5)), f=((38.4, 23.6), (41.4, 31), (41.2, 38.5))), pose)
    ink = s.material(*INK); steel = s.material(*STEEL)
    rose = s.material("3a1238", "7c2a62", "c44c8c", "f48abc", "ffd3e8"); lining = s.material("1d1238", "37246a", "5a3f9c", "8a6fd0")
    glass = s.material("05040e", "0e0a20", "1e1638", "44356c"); lamp = s.material("a8501c", "f2a02e", "ffd76a", "fff6cf")
    s.arm("f", rose, [(38.4, 23.6, 2.7), (41.4, 31, 2.3), (41.3, 36.4, 2.1)], -.16)
    s.arm("f", ink, [(41.2, 38, 1.9), (40.8, 41.4, 1.7)], .06)
    s.weapon(ink, steel, "ff8fc8")
    # Tailcoat, split behind for walking a long round. The lining is the night.
    s.cloak()
    s.shape(lining, [(29, 34), (36, 35), (35, 46), (31, 57), (27.6, 60), (28, 46)], 3, True, -.06)
    legs(s, ink, ink, "ff8fc8", .05)
    s.on("nfoot"); s.light([(26, 62), (29, 62)], "c44c8c")
    s.on("pelvis")
    s.shape(ink, [(28.4, 30), (38, 30), (37.4, 37), (38.8, 42.6), (33, 45), (27.4, 42.6), (28.8, 37)], 4)
    s.cloak()
    s.shape(rose, [(26, 33), (31.6, 34), (31, 43), (28.6, 53), (24.4, 63), (22.6, 56.5), (18.6, 60), (21.4, 47), (24, 39)], 3.6)
    s.seam([(27, 38), (23, 57)], -1); s.seam([(30, 38), (28, 50)], 1)
    s.on("chest")
    s.shape(rose, [(26.6, 21), (33, 19.4), (38.8, 21), (40.2, 26), (38.4, 33), (36.4, 38), (28, 38.4), (26, 29)], 4.4)
    s.seam([(35.6, 21), (34.6, 37)], -2)
    # The place where the seventh tile was. Only light is left in it.
    s.light([(36, 25), (38, 25), (39, 27), (38, 29), (36, 29), (35, 27), (36, 25)], "3a1238")
    s.light([(36, 26), (38, 26)], "fff6cf"); s.light([(36, 27), (38, 27)], "ffd76a"); s.light([(36, 28), (38, 28)], "ffd76a")
    s.on("pelvis")
    s.shape(ink, [(27, 36.4), (38.6, 36), (38.6, 38.6), (27, 39)], 1.5, False, .08); s.light([(35, 37), (36, 37)], "ffd76a")
    # The lantern from the last round, still lit.
    s.soft("pelvis", (25, 38), True, 16, .8)
    s.light([(25, 38), (24, 42)], "93a1c0")
    s.shape(steel, [(21.4, 42), (26.8, 42), (27.6, 44), (20.6, 44)], 1.2, False)
    s.shape(lamp, [(21.4, 44), (26.8, 44), (26.4, 49.4), (21.8, 49.4)], 2.2, False, .16)
    s.shape(steel, [(21, 49.4), (27.2, 49.4), (27.2, 51), (21, 51)], 1.2, False, -.1)
    # A street lamp grows over the shoulder and lights the way ahead.
    s.neck(ink, (32.6, 17, 2.2), (32.4, 21, 2.7))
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
    s.arm("n", rose, [(27.2, 24, 3.1), (24.8, 31, 2.6), (25.8, 36.6, 2.4)], .03)
    s.on("nfore"); s.light([(24, 36), (28, 36)], "ffd3e8")
    s.arm("n", ink, [(26, 38.4, 2), (27.6, 41.6, 1.8)], .14)
    return s.image()


# Style numbers give the same moves a different body language.
ROSTER = {
    "vesper": dict(draw=vesper, role="THE CARRIER", accent="ff7a66", style=dict(lean=30, stride=1.0, arms=46, back=-4, elbow=78)),
    "tether": dict(draw=tether, role="THE RIGGER", accent="f6b73c", style=dict(low=4, lean=25, stride=.94, arms=38, back=-2, elbow=66)),
    "hush": dict(draw=hush, role="THE PHASED", accent="e24fae", style=dict(low=12, lean=33, stream=.8, stride=1.02, arms=10, back=-42, elbow=14)),
    "cinder": dict(draw=cinder, role="THE FURNACE HAND", accent="ff8a2e", style=dict(low=6, lean=31, stride=1.0, arms=46, back=0, elbow=86)),
    "parity": dict(draw=parity, role="THE DEFECTOR", accent="4fd3cc", style=dict(low=5, lean=21, stride=1.0, arms=40, back=2, elbow=90)),
    "switch": dict(draw=switch, role="THE LAMPLIGHTER", accent="ff8fc8", style=dict(low=10, lean=28, stride=1.0, arms=42, back=-6, elbow=74)),
}
