"""REGISTRAR, the clerk: Governor of Records, third of HEXA's six sides.

A blank portrait plate where a head would be, a ring of six scanner arms
around it, a long coat of filing plates, and two thin arms that end in stamps.
It hovers ahead of the runner and faces left.
Rebuild: py DEBUG/art/c1/source/registrar.py
"""
import sys, pathlib; sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[3] / "art/global/source"))
from artkit import *
import forge
from forge import Sprite

W, H = 240, 300
forge.W, forge.H, forge.OX, forge.OY = W, H, 0, 0
forge.FLAT = False  # Full round shading, like all of the Governors.
forge.BULGE = .4
FACE = (108, 100)


def turn(p, about, deg):
    a = radians(deg); x, y = p[0] - about[0], p[1] - about[1]
    return about[0] + x * cos(a) - y * sin(a), about[1] + x * sin(a) + y * cos(a)


def hexagon(x, y, r, tilt=0., squash=1.): return [turn((x + r * squash * cos(k * pi / 3), y + r * sin(k * pi / 3)), (x, y), tilt) for k in range(6)]
def oval(x, y, rx, ry, n=14): return [(x + rx * cos(k * 2 * pi / n), y + ry * sin(k * 2 * pi / n)) for k in range(n)]


class Registrar:
    def __init__(self, **pose):
        # near and far: elbow, wrist, angle of the stamp (0 points down).
        self.p = dict(dx=0, dy=0, tilt=0, face=0, ring=0, reach=0, sway=0, scan=None, live=1, loose=0, crack=0, slip=0, void=0, hoop=1, arms=6, plates=6, face_on=1,
                      near=((82, 196), (56, 236), 0), far=((168, 178), (186, 226), 0))
        self.p.update(pose)
        s = self.s = Sprite(); s.pose = {}
        self.white = s.material("3a3558", "68628a", "9a95b8", "c6c2da", "e6e3f2", "ffffff")
        self.plate = s.material("8f89b0", "b9b4d0", "d8d4e8", "eeecf7", "ffffff")
        self.lilac = s.material("1d1536", "372761", "594291", "8567c4", "b498ea", "e4d6ff")
        self.dark = s.material("0b0a16", "171528", "26233d", "3c3858", "5a557a")
        self.back = s.material("16142a", "26233f", "3b3759", "565178", "77719a")
        self.hot, self.glow, self.core = ("ff3d6e", "ff86a0", "ffe8ec") if self.p["live"] else ("4a2a48", "5d3a5a", "6f5070")

    def body(self, p): x, y = turn(p, (124, 170), self.p["tilt"]); return x + self.p["dx"], y + self.p["dy"]
    def head(self, p): return self.body(turn(p, (120, 132), self.p["face"]))
    def coat(self, p):  # The coat trails and sways more the lower it is.
        t = max(0, p[1] - 150) / 140; return self.body((p[0] + self.p["sway"] * t * t, p[1]))

    def arm(self, shoulder, elbow, wrist, angle, back=False):
        s = self.s; s.xf = self.body; m = self.back if back else self.white
        s.limb(self.dark, [shoulder + (4,), elbow + (3,)]); s.limb(m, [turn(shoulder, shoulder, 0) + (5.5,), ((shoulder[0] * 2 + elbow[0]) / 3, (shoulder[1] * 2 + elbow[1]) / 3, 4.6), ((shoulder[0] + elbow[0] * 2) / 3, (shoulder[1] + elbow[1] * 2) / 3, 3.2)])
        s.limb(m, [elbow + (4.4,), ((elbow[0] + wrist[0]) / 2, (elbow[1] + wrist[1]) / 2, 3.2), wrist + (2.4,)])
        s.shape(self.lilac if not back else self.dark, hexagon(*elbow, 6.4), 3, False)
        if not back: s.light([elbow, (elbow[0] + 1, elbow[1])], self.glow)
        at = lambda x, y: turn((wrist[0] + x, wrist[1] + y), wrist, angle)
        s.limb(self.dark, [at(0, -4) + (3,), at(0, 10) + (3,)]); s.shape(self.lilac if not back else self.back, [at(-6, 7), at(6, 7), at(10, 16), at(-10, 16)], 3, False)
        s.shape(m, [at(-15, 15), at(15, 15), at(17, 21), at(17, 27), at(-17, 27), at(-17, 21)], 3, False)
        s.light([at(-15, 28), at(15, 28)], self.hot if not back else "8f2b55"); s.light([at(-13, 29), at(13, 29)], self.glow if not back else "8f2b55")
        if not back: s.seam([at(-12, 21), at(12, 21)], -2)

    def ring(self, front):
        """Six scanner arms on a thin hoop. The far half is drawn first."""
        s = self.s; s.xf = self.head; p = self.p; cx, cy = FACE[0] + 6, FACE[1]; rx, ry = 62, 70
        at = lambda deg, k=1.: (cx + rx * k * cos(radians(deg)), cy + ry * k * sin(radians(deg)))
        if not front:
            for k in range(6 if p["hoop"] else 0):  # Hoop in six pieces, which drift apart when it breaks
                away = p["loose"] * (4 + k * 3 % 7); mid = radians(p["ring"] + k * 60 + 30); ox, oy = cos(mid) * away, sin(mid) * away + p["loose"] * k * 1.2
                pts = [at(p["ring"] + k * 60 + d + p["loose"] * (k % 3 - 1) * 5) for d in range(2, 59, 8)]
                s.limb(self.back, [(x + ox + 3, y + oy + 1, 4.4) for x, y in pts]); s.limb(self.white, [(x + ox, y + oy, 3.6) for x, y in pts])
                s.light([(x + ox, y + oy) for x, y in pts[2:6]], self.hot if k % 2 else self.glow)
        else:
            for k in range(p["arms"]):
                deg = p["ring"] + k * 60; away = p["loose"] * (6 + (k * 5) % 9); ox, oy = cos(radians(deg)) * away, sin(radians(deg)) * away + p["loose"] * (k % 4) * 3
                mv = lambda q: (q[0] + ox, q[1] + oy)
                root, out = mv(at(deg)), mv(at(deg, 1.22)); tip = mv(at(deg + 7, .80 - p["reach"] * .13))
                s.limb(self.dark, [out + (2.4,), root + (3.4,), tip + (2.2,)]); s.shape(self.white, hexagon(*root, 9, deg), 4, False); s.shape(self.lilac, hexagon(*root, 5, deg), 2, False)
                s.shape(self.white, [turn((tip[0] + u, tip[1] + v), tip, deg) for u, v in ((-6, -4), (5, -6), (5, 6), (-6, 4))], 2.5, False)
                e = turn((tip[0] - 6, tip[1]), tip, deg); s.light([turn((tip[0] - 6, tip[1] - 3), tip, deg), e, turn((tip[0] - 6, tip[1] + 3), tip, deg)], self.hot); s.light([root], self.core)

    def robe(self):
        s = self.s; s.xf = self.coat; k = self.p["loose"]
        s.limb(self.dark, [(128, 120, 9), (128, 160, 10), (126, 210, 8), (124, 262, 5), (122, 290, 1.5)])
        # Paper rows pulled from the coat, blank.
        for x, y, n in ((112, 214, 52), (138, 206, 44)):
            s.shape(self.plate, [(x - 5, y), (x + 5, y), (x + 4 + (x - 125) * .3, y + n), (x - 5 + (x - 125) * .3, y + n + 5)], 1.5, False, -.12)
            for j in range(8, n, 7): s.light([(x - 3 + (x - 125) * .3 * j / n, y + j), (x + 2 + (x - 125) * .3 * j / n, y + j)], "9a95b8")
        # Overlapping filing plates, narrower towards the foot.
        for i, (y, w) in reversed(list(enumerate(((152, 24), (172, 22), (192, 19), (212, 16), (232, 12.5), (251, 9))))):
            if i >= self.p["plates"]: continue
            o = k * (6 if i % 2 else -5); m = self.white if i % 2 == 0 else self.lilac
            s.shape(m, [(126 - w + o, y - 5), (126 + w + o, y - 5), (126 + w * .86 + o, y + 21), (126 + o - 2, y + 29), (126 - w * .86 + o, y + 21)], 6, False)
            s.seam([(126 - w * .7 + o, y + 4), (126 + w * .7 + o, y + 4)], -1); s.light([(126 - w * .32 + o, y + 10), (126 + w * .22 + o, y + 10)], self.hot if i % 2 == 0 else self.glow)
        s.light([(123, 283), (122, 291)], self.glow)
        # Shoulders: a wide, thin yoke like a clerk's collar.
        s.xf = self.body
        s.shape(self.lilac, [(88, 158), (102, 146), (126, 141), (152, 146), (168, 157), (156, 168), (126, 174), (100, 169)], 8)
        s.shape(self.white, [(100, 146), (126, 139), (154, 146), (146, 156), (126, 162), (108, 156)], 6); s.seam([(126, 141), (126, 161)], -1); s.seam([(104, 149), (126, 158), (150, 149)], -1)
        for x in (112, 118, 124): s.light([(x, 166), (x, 170)], self.hot)

    def mask(self):
        """The blank plate. No features: only the six-sided light."""
        s = self.s; s.xf = self.head; x, y = FACE; p = self.p
        s.limb(self.dark, [(126, 150, 9), (122, 128, 10), (116, 108, 12)])
        s.shape(self.dark, oval(x + 10, y, 33, 46), 8); s.shape(self.lilac, oval(x + 6, y, 33, 45), 7)
        if not p["face_on"]:  # The plate has come off: an empty tray with a dead socket.
            s.shape(self.dark, oval(x + 2, y, 27, 38), 3, False, shadow=0); s.seam([(x - 14, y - 18), (x + 18, y - 18)], 1); s.seam([(x - 14, y + 18), (x + 18, y + 18)], 1); return
        s.shape(self.white, oval(x + 2, y, 32, 43.5), 5)
        s.shape(self.plate, oval(x - 1, y, 29, 40.5), 16, contrast=.62, bias=.06)
        for r, c in ((13, "9a95b8"), (12, self.hot)): h = hexagon(x - 3, y, r, 30, .92); s.light(h + h[:1], c)
        s.shape(self.dark, hexagon(x - 3, y, 10.5, 30, .92), 2, False, shadow=0)
        for r, c in ((7, self.hot), (6, self.hot), (4, self.glow), (3, self.glow), (2, self.core), (1, self.core)): h = hexagon(x - 3, y, r, 30, .92); s.light(h + h[:1], c)
        s.light([(x - 4, y), (x - 2, y)], self.core)
        if p["scan"] is not None:
            v = p["scan"] * 34; half = 28 * max(.1, 1 - (v / 41) ** 2) ** .5
            for d, c in ((-2, self.glow), (-1, self.hot), (0, self.core), (1, self.hot), (2, self.glow)): s.light([(x - 1 - half, y + v + d), (x - 1 + half, y + v + d)], c)
        if p["void"]:  # Its own stamp, across its own blank portrait.
            for v in range(-7, 8):
                edge = abs(v) > 5; c = "c51f55" if edge or v % 5 else "ff3d6e"
                a, b = turn((x - 25, y + v), (x, y), -18), turn((x + 23, y + v), (x, y), -18)
                if edge: s.light([a, b], c)
            for u in (-24, 22): s.light([turn((x + u, y - 7), (x, y), -18), turn((x + u, y + 7), (x, y), -18)], "c51f55")
            for u in (-16, -5, 6): s.light([turn((x + u, y + 4), (x, y), -18), turn((x + u + 7, y - 4), (x, y), -18)], "ff3d6e")
        if p["crack"]:
            for pts in (((-6, -40), (-2, -27), (-9, -20), (-4, -13)), ((26, -14), (16, -8), (12, -2)), ((-3, 12), (3, 22), (-3, 29), (2, 40)), ((-28, 8), (-18, 6), (-13, 3)))[:p["crack"]]:
                s.light([(x + u, y + v) for u, v in pts], "4a4270"); s.light([(x + u + 1, y + v) for u, v in pts], "8f89b0")

    def draw(self):
        s = self.s
        self.arm((158, 158), *self.p["far"], back=True); self.ring(False); self.robe(); self.mask(); self.ring(True); self.arm((98, 160), *self.p["near"])
        img = s.image(rim="8f7ad0")
        if self.p["slip"]:  # A bad signal: rows shift sideways.
            rng = random.Random(self.p["slip"] * 7); out = Image.new("RGBA", img.size); y = 0
            while y < H:
                n = min(H - y, rng.choice((6, 10, 16, 26))); d = rng.choice((0, 0, 0, -9, 7, -4, 12)); strip = img.crop((0, y, W, y + n))
                if d:
                    ghost = Image.new("RGBA", strip.size, rgb("ff3d6e") + (0,)); ghost.putalpha(strip.getchannel("A").point(lambda v: v * 2 // 5)); out.alpha_composite(shift(ghost, -d), (0, y))
                out.alpha_composite(shift(strip, d), (0, y)); y += n
            img = out
        return img


def shift(im, d):
    out = Image.new("RGBA", im.size); out.paste(im, (d, 0)); return out


def frames():
    hover, scan, stamp, glitch, down = [], [], [], [], []
    for i in range(6):
        a = i * pi / 3
        hover.append(Registrar(dy=2 * sin(a), face=1.5 * cos(a), ring=i * 10, sway=6 * sin(a - .8), near=((81 + cos(a), 197 + 2 * sin(a)), (56 + 2 * cos(a), 234 + 3 * sin(a - .5)), 3 * sin(a)), far=((170, 178), (188 + 2 * cos(a), 224 - 2 * sin(a)), -4 * sin(a))))
    for i in range(4):  # Ring opens, arms spread, a line reads down the plate
        scan.append(Registrar(dx=-2 - i, tilt=-2, face=-3, ring=i * 15, reach=(.4, 1, 1, .7)[i], scan=(-.9, -.3, .35, .95)[i], sway=4 + i * 2, near=((70, 176 - i), (34, 190 - i * 2), 34), far=((178, 172), (207, 196 - i * 2), -34)))
    for (e, w, ang), dx, tilt, sway in ((((70, 150), (50, 176), 40), 5, 5, -4), (((66, 182), (38, 236), 6), -7, -7, 12), (((68, 188), (40, 248), 0), -8, -8, 14), (((76, 190), (50, 234), 4), -3, -3, 6)):
        stamp.append(Registrar(dx=dx, tilt=tilt, face=-tilt * .4, ring=30, reach=.3, sway=sway, near=(e, w, ang), far=((172, 174), (192, 214), -14)))
    for i in range(4):
        glitch.append(Registrar(dx=(4, 8, 5, 2)[i], tilt=(5, 9, 6, 2)[i], face=(8, 12, 7, 2)[i], ring=(8, 27, 41, 55)[i], loose=(.5, 1, .8, .3)[i], crack=i + 1 if i < 3 else 3, slip=(1, 2, 3, 5)[i], sway=(-10, -16, -8, 0)[i],
                                near=((78 - i, 186), (48 + i * 3, 206 + i * 6), 40 - i * 10), far=((176, 176), (206 - i * 4, 204 + i * 5), -36 + i * 9)))
    arm = dict(far=((172, 178), (196, 218), -20))
    down = [Registrar(dx=3, tilt=3, face=5, ring=12, crack=1, slip=2, near=((70, 176), (42, 196), 20), **arm),            # Nobody was there
            Registrar(dx=2, tilt=5, face=-4, ring=30, crack=1, sway=-6, near=((54, 156), (30, 104), -90), **arm),          # The stamp goes up
            Registrar(dx=6, tilt=6, face=7, ring=33, crack=2, reach=.5, sway=-12, near=((62, 150), (62, 101), -90), **arm),  # and lands on its own plate
            Registrar(live=0, dx=4, tilt=5, face=3, ring=33, arms=0, crack=3, void=1, loose=.4, sway=-8, near=((78, 200), (60, 242), -4), far=((166, 190), (174, 238), 4)),
            Registrar(live=0, dy=6, tilt=13, face=16, hoop=0, arms=0, crack=4, void=1, loose=.7, plates=5, sway=-20, near=((86, 206), (74, 250), -8), far=((160, 202), (160, 244), 6)),
            Registrar(live=0, dx=-16, dy=58, tilt=74, face=14, hoop=0, arms=0, plates=3, loose=1.4, face_on=0, near=((112, 206), (128, 238), -40), far=((150, 196), (160, 226), -30))]
    return [[f.draw() for f in row] for row in (hover, scan, stamp, glitch, down)] + [parts()]


def parts():
    """What comes off it, each in the middle of a cell: scanner arm, piece of hoop, two filing plates, its face."""
    out = []
    for kind in range(5):
        r = Registrar(live=0); s = r.s; cx, cy = 120, 150
        if kind == 0:
            s.limb(r.dark, [(cx, cy - 22, 2.4), (cx, cy - 6, 3.4), (cx, cy + 18, 2.2)]); s.shape(r.white, hexagon(cx, cy - 6, 9), 4, False); s.shape(r.lilac, hexagon(cx, cy - 6, 5), 2, False)
            s.shape(r.white, [(cx - 6, cy + 12), (cx + 6, cy + 12), (cx + 5, cy + 23), (cx - 5, cy + 23)], 2.5, False)
        if kind == 1: s.limb(r.white, [(cx - 30, cy + 8, 3.6), (cx - 12, cy - 5, 3.6), (cx + 12, cy - 5, 3.6), (cx + 30, cy + 8, 3.6)])
        if kind in (2, 3): s.shape(r.white if kind == 2 else r.lilac, [(cx - 22, cy - 14), (cx + 22, cy - 14), (cx + 19, cy + 8), (cx, cy + 16), (cx - 19, cy + 8)], 6, False); s.seam([(cx - 15, cy - 5), (cx + 15, cy - 5)], -1)
        if kind == 4:
            r.p.update(void=1, crack=4); s.xf = lambda q: (q[0] + cx - FACE[0], q[1] + cy - FACE[1]); x, y = FACE
            s.shape(r.white, oval(x, y, 31, 43), 5); s.shape(r.plate, oval(x - 1, y, 28, 40), 16, contrast=.62, bias=.06)
            s.xf = lambda q: turn((q[0] + cx - FACE[0], q[1] + cy - FACE[1]), (cx, cy), -18)
            for v in (-7, -6, 6, 7): s.light([(x - 24, y + v), (x + 22, y + v)], "c51f55")
            for u in (-24, 22): s.light([(x + u, y - 7), (x + u, y + 7)], "c51f55")
            for u in (-16, -5, 6): s.light([(x + u, y + 4), (x + u + 7, y - 4)], "ff3d6e")
        out.append(s.image(rim="8f7ad0"))
    return out


if __name__ == "__main__":
    boss_sheet("registrar", frames(), (W, H), "#2a1838")
