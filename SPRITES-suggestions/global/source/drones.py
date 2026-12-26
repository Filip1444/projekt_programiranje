"""HEXA's drones: the hunter that chases you and the six that wait ahead.

They share TRACE's parts: a six-sided scanner for a face, stacked armour
plates and barrier stripes. Each has its own outline, so its attack can be read
before it fires. Every row has four hovering frames and two aiming frames.
Points are measured from the middle of the cell, facing left.
Rebuild: py SPRITES-suggestions/global/source/drones.py
"""
from math import cos, hypot, pi, sin
from pathlib import Path
from PIL import Image
from forge import H, OX, OY, W, Sprite

ROOT = Path(__file__).resolve().parents[3]
GAME = ROOT / "rooftop-pursuit/global/assets/drones"
KINDS = ["hunter", "scout", "shield", "heavy", "sniper", "lane_drone", "shield_support"]
GLOW = {"hunter": ("ff3566", "ff8aa4", "fff0f2"), "scout": ("ff4fa3", "ff96cb", "fff0fa"), "shield": ("2fc4d8", "78eaff", "f0feff"),
        "heavy": ("f08a1c", "ffbe51", "fff5d8"), "sniper": ("e8413f", "ff827b", "fff0ea"), "lane_drone": ("f08a1c", "ffbe51", "fff5d8"),
        "shield_support": ("3f94e0", "83dcff", "f2fbff")}


def ring(x, y, r, squash=1., spin=0.): return [(x + r * squash * cos(k * pi / 3 + spin), y + r * sin(k * pi / 3 + spin)) for k in range(6)]


class Drone:
    def __init__(self, kind, frame):
        self.kind, self.frame, self.aim = kind, frame, frame >= 4
        self.hot, self.glow, self.core = GLOW[kind]
        s = self.s = Sprite(); s.pose = {}
        self.steel = s.material("0c0f1c", "1b2135", "303a54", "4e5d7b", "7f92ad", "bccbd6")
        self.plum = s.material("150b20", "2d173b", "4b2859", "71417c", "a266a0", "d79ac0")
        self.dark = s.material("080a13", "10131f", "1b2030", "2c3347")
        self.amber = s.material("6b3512", "b4661a", "eba02e", "ffd05c", "fff0a8")
        self.ink = s.material("120d18", "1c1522", "2a2030")
        self.paint = s.material(*{"shield": ("0b2433", "134257", "1f6c83", "3b9fb5", "7fd6de", "d5fbf6"), "shield_support": ("0f1c3d", "1b3264", "2c5192", "4a7cc2", "85b4e6", "d6edff"),
                                  "sniper": ("2a0f1b", "4d1a28", "7c2b33", "ad4742", "db7a63", "ffc09a")}.get(kind, ("150b20", "2d173b", "4b2859", "71417c", "a266a0", "d79ac0")))
        bob = (0, -1, 0, 1, 0, 0)[frame] if kind != "sniper" else 0; m = -1 if kind == "hunter" else 1
        s.xf = lambda p: (W / 2 + m * p[0] - OX, H / 2 + p[1] + bob - OY)
        getattr(self, kind)()

    def hexagon(self, mat, x, y, r, squash=1., spin=0., depth=2.5, bias=0.): self.s.shape(mat, ring(x, y, r, squash, spin), depth, False, bias)

    def eye(self, x, y, r):
        """The scanner: turned slightly towards us, brighter while aiming."""
        s = self.s; self.hexagon(self.dark, x + 1.5, y, r + 3, .8); self.hexagon(self.steel, x, y, r + 2, .72, bias=.06); self.hexagon(self.ink, x, y, r, .7, depth=1)
        h = ring(x, y, r - .4, .7); s.light(h + h[:1], self.hot)
        if self.aim:
            for d in range(-1, 2): s.light([(x - 1.6, y + d), (x + 1.6, y + d)], self.glow)
            s.light([(x - 1, y), (x + 1, y)], self.core)
        else:
            dy = (-1, 0, 1, 0)[self.frame]; s.light([(x - 1.6, y + dy), (x + 1.6, y + dy)], self.glow); s.light([(x, y + dy)], self.core)

    def striped(self, a, b, r):
        s = self.s; dx, dy = b[0] - a[0], b[1] - a[1]; n = hypot(dx, dy); ux, uy = dx / n, dy / n
        at = lambda t, v: (a[0] + dx * t - uy * v * r, a[1] + dy * t + ux * v * r)
        s.shape(self.amber, [at(0, -1), at(1, -1), at(1, 1), at(0, 1)], 1.6, False)
        k = max(2, round(n / 7))
        for i in range(k): s.shape(self.ink, [at((i + .15) / k, -1), at((i + .5) / k, -1), at((i + .8) / k, 1), at((i + .45) / k, 1)], 1.4, False, shadow=0)

    def barrel(self, x, y, long, r=2.4):
        s = self.s; s.limb(self.dark, [(x + long, y, r + 1.2), (x + long * .55, y, r + .8)]); s.limb(self.steel, [(x + long * .6, y, r), (x + 1, y, r)], .05)
        s.shape(self.dark, [(x, y - r - 1), (x + 4, y - r - 1), (x + 4, y + r + 1), (x, y + r + 1)], 1.5, False)
        if self.aim:
            s.light([(x - 1, y - 1), (x - 1, y + 1)], self.glow); s.light([(x - 1, y)], self.core)
            if self.frame == 5: s.light([(x - 4, y), (x - 2, y)], self.glow); s.light([(x - 2, y - 2)], self.hot); s.light([(x - 2, y + 2)], self.hot)

    def rotor(self, x, y, r):
        """Ducted fan seen from the side; the blur alternates."""
        s = self.s; f = self.frame % 2
        s.light([(x - r + 1 + f * 3, y - 4), (x + r - 4 + f * 3, y - 4)], "7f92ad"); s.light([(x - r + 4 - f * 2, y - 5), (x - 1, y - 5)], "4e5d7b")
        s.shape(self.steel, [(x - r, y - 3), (x + r, y - 3), (x + r - 2, y + 4), (x - r + 2, y + 4)], 3, False); s.shape(self.dark, [(x - r + 3, y + 4), (x + r - 3, y + 4), (x + r - 5, y + 6), (x - r + 5, y + 6)], 1, False)
        s.light([(x - r + 4, y + 6), (x + r - 4, y + 6)], self.hot); s.light([(x - r + 1, y), (x + r - 1, y)], self.hot if f else self.glow)

    def jet(self, x, y, long, r):
        """Exhaust streaming backwards."""
        s = self.s; n = long + (0, 4, 1, 5, 2, 4)[self.frame]
        for d in range(-r, r + 1): s.light([(x, y + d), (x + max(1, n * (1 - abs(d) / (r + 1)) ** .8), y + d)], self.hot)
        for d in range(-r + 1, r): s.light([(x, y + d), (x + n * .55 * (1 - abs(d) / (r + 1)), y + d)], self.glow)
        s.light([(x, y), (x + n * .3, y)], self.core)

    def hunter(self):
        """TRACE's pup: a hound's head on a jet, ears back, claws tucked."""
        s = self.s; k = 1 if self.aim else 0
        self.jet(29, -3, 9, 3)
        s.shape(self.dark, [(-2, -10), (12, -26), (26, -31), (20, -18), (16, -8)], 2, False)                           # Far fin.
        s.shape(self.dark, [(18, -10), (30, -9), (32, -3), (30, 4), (18, 6)], 3, False); s.light([(31, -7), (32, -3), (31, 2)], self.glow)
        s.shape(self.steel, [(-22, -9), (-8, -15), (10, -14), (24, -10), (25, 3), (8, 9), (-12, 9), (-24, 4)], 8)
        s.shape(self.plum, [(-20, -8), (-8, -15), (8, -15), (22, -11), (18, -5), (2, -4), (-12, -2)], 5, False)
        for i, (x, r) in enumerate(((-4, 6), (5, 7), (14, 6))): self.hexagon(self.steel if i % 2 else self.plum, x, -13 - k * (1 + i % 2), r, 1, .3 + i * .1, 3, .05)
        s.shape(self.plum, [(-14, -10), (-2, -24), (12, -30), (7, -19), (0, -9)], 2.5, False, .05); s.light([(-9, -13), (0, -23), (9, -28)], "d79ac0")   # Near ear.
        for x in (4, 9, 14): s.light([(x, 5), (x + 3, -1)], self.hot)
        s.limb(self.steel, [(10, 5, 4), (17, 14, 3)]); self.striped((17, 14), (3, 18), 2.8); self.hexagon(self.steel, 17, 14, 3.6, spin=.4)      # Claw.
        for dy in (-3, 3): s.limb(self.steel, [(3, 18, 2), (-4, 18 + dy, 1.5), (-9, 18 + dy * (1.6 if self.aim else .6), .7)])
        self.barrel(-33, 6, 22, 2.2)
        self.eye(-22, -3, 8)

    def scout(self):
        s = self.s
        s.limb(self.dark, [(-14, -8, 2.2), (14, -8, 2.2)]); self.rotor(18, -9, 11)
        s.shape(self.steel, [(-18, -7), (-8, -14), (8, -14), (17, -6), (15, 7), (4, 14), (-9, 13), (-18, 6)], 8)
        s.shape(self.plum, [(-14, -10), (-6, -15), (8, -15), (15, -7), (4, -5), (-8, -4)], 4, False); s.seam([(2, -5), (4, 13)], -2)
        self.rotor(-14, -15, 11)
        s.light([(6, 6), (11, 0)], self.hot); s.light([(9, 7), (13, 2)], self.hot)
        for x in (4, 10): s.limb(self.dark, [(x, 12, 1.6), (x + 3, 19, 1)])
        s.light([(6, 19), (8, 20)], self.glow); self.barrel(-30, 0, 14, 2); self.eye(-14, 1, 7)

    def shield(self):
        s = self.s; open_ = 4 if self.aim else 0
        self.jet(23, 2, 4, 2)
        s.shape(self.dark, [(10, -10), (23, -7), (25, 2), (23, 11), (10, 13)], 4, False)
        s.shape(self.steel, [(-14, -12), (4, -16), (16, -9), (17, 9), (4, 16), (-14, 13)], 7, False); s.seam([(4, -15), (3, 15)], -2)
        self.hexagon(self.paint, 7, 0, 7); self.hexagon(self.ink, 7, 0, 4, depth=1); s.light([(6, 0), (8, 0)], self.glow)
        self.barrel(-27, 0, 14, 2)
        for side in (-1, 1):                                                                                          # Two halves of a riot shield.
            y = lambda v: side * (v + open_)
            s.shape(self.paint, [(-24, y(1)), (-25, y(12)), (-19, y(23)), (-9, y(27)), (-12, y(20)), (-15, y(12)), (-15, y(1))], 4, False, .05)
            s.light([(-24, y(3)), (-24, y(12)), (-18, y(22))], "d5fbf6"); s.light([(-19, y(5)), (-19, y(12)), (-16, y(18))], self.hot)
            s.limb(self.dark, [(-14, y(12), 1.8), (-4, y(9) , 1.8)])

    def heavy(self):
        s = self.s
        for y in (-12, 14): self.jet(31, y, 3, 2); s.shape(self.dark, [(20, y - 7), (32, y - 5), (32, y + 5), (20, y + 7)], 3, False)
        s.shape(self.steel, [(-24, -15), (-10, -26), (14, -26), (27, -17), (29, 14), (16, 25), (-12, 25), (-26, 14)], 11, False)
        s.shape(self.plum, [(-22, -16), (-10, -27), (14, -27), (26, -18), (12, -12), (-10, -11)], 5, False)
        for i, x in enumerate((-6, 6, 18)): self.hexagon(self.plum if i % 2 else self.steel, x, -23, 7, 1, .5, 3, .05)
        self.striped((-14, 19), (22, 19), 3.6); s.seam([(8, -12), (10, 15)], -2)
        self.hexagon(self.steel, 14, 1, 9); self.hexagon(self.ink, 14, 1, 6, depth=1); h = ring(14, 1, 5); s.light(h + h[:1], self.hot); s.light([(12, 1), (16, 1)], self.glow)
        self.barrel(-38, 6, 20, 2.8); self.barrel(-38, -6, 20, 2.8); self.eye(-19, 0, 9)

    def sniper(self):
        s = self.s
        s.limb(self.dark, [(3, 6, 2.6), (12, 22, 2), (10, 36, 1.4)])
        for foot, knee in ((-13, -13), (19, 20)):
            s.limb(self.steel, [(2, 8, 3), (knee, 20, 2.4), (foot, 36, 1.5)]); self.hexagon(self.amber, knee, 20, 2.6, depth=1.5); s.shape(self.dark, [(foot - 5, 37), (foot - 3, 34), (foot + 3, 34), (foot + 5, 37)], 1.5, False)
        s.shape(self.steel, [(-10, -7), (6, -11), (17, -6), (18, 6), (6, 11), (-9, 8)], 6, False); s.shape(self.paint, [(-8, -7), (6, -11), (16, -6), (6, -3), (-6, -2)], 3, False)
        self.striped((11, 4), (20, 4), 2.6)
        self.barrel(-46, 0, 38, 1.7); s.limb(self.steel, [(-10, 0, 3.6), (-22, 0, 2.8)]); s.light([(-20, -3), (-11, -4)], "bccbd6")
        s.limb(self.dark, [(4, -10, 2), (4, -16, 2)]); s.shape(self.paint, [(-6, -25), (12, -25), (15, -20), (12, -14), (-6, -14)], 4, False); self.eye(-5, -19, 6)
        s.limb(self.dark, [(13, -24, 1), (17, -33, .7)]); s.light([(17, -34)], self.glow)

    def lane_drone(self):
        s = self.s; f = self.frame % 2
        self.rotor(-20, -13, 12); self.rotor(20, -13, 12); s.limb(self.dark, [(-20, -5, 2.4), (20, -5, 2.4)])
        s.shape(self.steel, [(-24, -5), (-12, -11), (12, -11), (24, -5), (18, 7), (-18, 7)], 6, False); s.shape(self.plum, [(-20, -6), (-11, -12), (11, -12), (20, -6), (10, -3), (-10, -3)], 3, False)
        self.striped((-16, 4), (17, 4), 2.6)
        s.shape(self.dark, [(-9, 7), (9, 7), (6, 15), (-6, 15)], 3, False); s.limb(self.steel, [(0, 14, 5), (0, 21, 4)])                 # The pulse gun hangs low.
        s.limb(self.steel, [(2, 27, 4.4), (-7, 28, 3.2)], .05); s.shape(self.dark, [(-12, 24), (-8, 24), (-8, 33), (-12, 33)], 1.5, False)
        s.light([(-1, 16), (1, 16)], self.hot); s.light([(-2, 19), (2, 19)], self.glow if f else self.hot)
        if self.aim: s.light([(-13, 27), (-13, 30)], self.core); s.light([(-15, 28), (-14, 29)], self.glow)
        self.eye(-15, -3, 5.5)

    def shield_support(self):
        s = self.s; spin = self.frame * pi / 12
        s.limb(self.dark, [(0, 8, 3), (2, 22, 1.6)]); self.jet_down(2, 22)
        halo = ring(2, -2, 25, .92, spin if not self.aim else .2)
        for a, b in zip(halo, halo[1:] + halo[:1]): s.limb(self.paint, [a + (2.2,), b + (2.2,)])
        for i, p in enumerate(halo): self.hexagon(self.steel, *p, 4.4, spin=.3); s.light([p], self.glow if (i + self.frame) % 2 else self.hot)
        for x, y in ((-17, -2), (20, -2)): s.limb(self.dark, [(x, y, 1.6), (0, y, 1.8)])
        s.shape(self.steel, [(-10, -9), (4, -14), (14, -7), (14, 6), (3, 12), (-10, 8)], 6, False); s.shape(self.paint, [(-8, -9), (4, -14), (13, -7), (3, -5), (-6, -3)], 3, False)
        s.light([(6, 5), (10, 0)], self.hot); self.barrel(-22, 0, 10, 1.8); self.eye(-8, -1, 6.5)

    def jet_down(self, x, y):
        n = (3, 5, 4, 6, 4, 5)[self.frame]
        for d in (-1, 0, 1): self.s.light([(x + d, y), (x + d, y + n - abs(d) * 2)], self.glow if d == 0 else self.hot)


def main():
    GAME.mkdir(parents=True, exist_ok=True)
    sheet = Image.new("RGBA", (W * 6, H * len(KINDS)))
    for y, kind in enumerate(KINDS):
        for x in range(6): sheet.alpha_composite(Drone(kind, x).s.image(rim="8a4a86"), (x * W, y * H))
    sheet.save(GAME / "drones.png")
    view = Image.new("RGBA", sheet.size, "#17142c"); view.alpha_composite(sheet)
    pick = Image.new("RGBA", (W * 3, H * len(KINDS)), "#17142c")
    for i, x in enumerate((0, 1, 5)): pick.paste(view.crop((x * W, 0, x * W + W, view.height)), (i * W, 0))
    pick.resize((pick.width * 3, pick.height * 3), 0).save(ROOT / "SPRITES-suggestions/global/drones.png")


if __name__ == "__main__":
    main()
