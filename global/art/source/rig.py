"""Skeleton, cloth and the shared move set.

Limb angles are degrees from hanging straight down; positive swings forward
(right). Lean and head are degrees of forward tilt. Feet: positive is toe down.
"""
import math
import numpy as np

GROUND = 70.0
PELVIS, WAIST, NECK = (33, 41), (33, 38), (32.6, 18)
LEGS = {"n": ((30.5, 41), (28.8, 53), (27.6, 64)), "f": ((36.4, 41), (39.2, 53), (40.4, 64))}
SOLES = {"n": ((24.6, 70), (35, 70)), "f": ((38.2, 70), (47.8, 70))}


def turn(p, degrees, pivot):
    a = math.radians(degrees); x, y = p[0] - pivot[0], p[1] - pivot[1]
    return (pivot[0] + x * math.cos(a) - y * math.sin(a), pivot[1] + x * math.sin(a) + y * math.cos(a))


def angle(a, b): return math.degrees(math.atan2(b[0] - a[0], b[1] - a[1]))


def near_segment(p, a, b):
    d = np.subtract(b, a); t = np.clip(np.dot(np.subtract(p, a), d) / np.dot(d, d), 0, 1)
    return np.hypot(*(np.subtract(p, a) - d * t))


class Rig:
    """Places every bone for one pose, relative to one runner's standing joints."""

    def __init__(self, arms, pose):
        self.pose = p = dict(lean=0, head=0, spin=0, dy=0, chest=0, air=False, stream=0, vert=0, phase=0, tuck=0, gun=False, wave=1.)
        p.update(pose)
        self.arms = arms
        self.bones = {}
        shift = lambda q: (q[0], q[1] + p["dy"])
        pelvis = lambda q: shift(turn(q, p["lean"] * .35, PELVIS))
        waist = pelvis(WAIST)
        chest = lambda q: turn((q[0] - WAIST[0] + waist[0], q[1] - WAIST[1] + waist[1] + p["chest"]), p["lean"], waist)
        neck = chest(NECK)
        head = lambda q: turn((q[0] - NECK[0] + neck[0], q[1] - NECK[1] + neck[1]), p["lean"] * .35 + p["head"], neck)
        self.bones.update(pelvis=pelvis, chest=chest, head=head)
        for side in "nf":
            foot = self._chain(side, "thigh", "shin", LEGS[side], pelvis)
            ankle = LEGS[side][2]; placed = foot(ankle); tilt = p.get(side + "foot", 0)
            self.bones[side + "foot"] = lambda q, a=ankle, b=placed, t=tilt: turn((q[0] - a[0] + b[0], q[1] - a[1] + b[1]), t, b)
            self._chain(side, "upper", "fore", arms[side], chest)
        drop = 0 if p["air"] else GROUND - max(self.bones[s + "foot"](q)[1] for s in "nf" for q in SOLES[s])
        drop -= p.get("lift", 0)
        centre = pelvis(PELVIS)
        for name, bone in list(self.bones.items()):
            self.bones[name] = lambda q, bone=bone: (lambda r: (r[0] + p.get("dx", 0), r[1] + drop))(turn(bone(q), p["spin"], centre))

    def _chain(self, side, upper, lower, joints, parent):
        a, b, c = joints; start = parent(a)
        def bone(first, second, origin, name):
            rest = angle(first, second); want = self.pose.get(side + name)
            th = 0 if want is None else rest - want
            return lambda q: turn((q[0] - first[0] + origin[0], q[1] - first[1] + origin[1]), th, origin)
        self.bones[side + upper] = one = bone(a, b, start, upper)
        self.bones[side + lower] = two = bone(b, c, one(b), lower)
        return two

    def bone(self, name): return self.bones[name]

    def chain(self, side, kind, points):
        """Pose tube points, each by whichever half of the limb it sits on."""
        joints = LEGS[side] if kind == "leg" else self.arms[side]
        names = ("thigh", "shin") if kind == "leg" else ("upper", "fore")
        out = []
        for p in points:
            low = near_segment(p[:2], *joints[1:]) < near_segment(p[:2], *joints[:2])
            out.append(self.bones[side + names[int(low)]](p[:2]) + tuple(p[2:]))
        return out

    def _wave(self, amount, lag): return math.sin(math.tau * self.pose["phase"] - lag) * amount * self.pose["wave"]

    def loose(self, bone, anchor, hanging, reach=22., amount=1.4):
        """Ribbon, braid or cable: pinned at one end, then follows the air."""
        p = self.pose; origin = self.bones[bone](anchor)
        swing = (62 * p["stream"] - 38 * p["vert"]) if hanging else -34 * p["vert"]
        if p.get("settle") and hanging: swing = 82  # Low to the ground: trail level.
        short = 1 - .6 * p["tuck"]
        def move(q):
            u = min(1.3, math.hypot(q[0] - anchor[0], q[1] - anchor[1]) / reach)
            q = (q[0], q[1] + self._wave(amount * u, u * 3.4)) if not hanging else (q[0] + self._wave(amount * u, u * 3.4), q[1])
            x, y = turn(q, swing * min(1, .55 + u * .5), anchor)
            x, y = anchor[0] + (x - anchor[0]) * short, anchor[1] + (y - anchor[1]) * short
            y = y - anchor[1] + origin[1]
            return (x - anchor[0] + origin[0], y if p["air"] else min(y, GROUND - 1))
        return move

    def cloak(self, top=24., drop=38.):
        p = self.pose; chest = self.bones["chest"]
        def move(q):
            if p["tuck"]:  # Wrapped around the body.
                q = (31 + (q[0] - 31) * (1 - .25 * p["tuck"]), 24 + (q[1] - 24) * (1 - .55 * p["tuck"]))
            u = min(1.1, max(0, (q[1] - top) / drop)); x, y = chest(q)
            x += -15 * p["stream"] * u ** 1.4 + self._wave(1.5 * u * (.35 + p["stream"]), u * 3)
            y += -6 * p["stream"] * u * u + (16 if p["vert"] < 0 else 3) * p["vert"] * u ** 1.5 + self._wave(1.6 * u * p["stream"], u * 3 + 1)
            return (x, y if p["air"] else min(y, GROUND - 2))
        return move

    def skirt(self, thigh, top=38., drop=18.):
        """Apron panel: hangs from the belt and is pushed by the leg under it."""
        p = self.pose; a, b = self.bones["pelvis"], self.bones[thigh]
        def move(q):
            u = min(1, max(0, (q[1] - top) / drop)); w = .62 * u
            m, n = a(q), b(q)
            return (m[0] * (1 - w) + n[0] * w - 5 * p["stream"] * u * u + self._wave(.9 * u, u * 3), m[1] * (1 - w) + n[1] * w + 3 * p["vert"] * u * u)
        return move


def mix(a, b, t):
    out = dict(b if t >= .5 else a)
    for k in set(a) & set(b):
        if type(a[k]) in (int, float) and type(b[k]) in (int, float): out[k] = a[k] + (b[k] - a[k]) * t
    return out


# A sprint: the foot lands under the body, drives far behind it, and the knee comes up high.
#            contact  load   mid   push   off   fold   pass  reach
STRIDE = dict(thigh=(38, 18, -8, -36, -44, -4, 60, 76), shin=(14, -8, -26, -48, -82, -118, -56, -8), foot=(-6, 0, 8, 38, 70, 84, 40, 4))


def run_pose(i, style):
    out = dict(phase=i / 8, lift=(1, 0, 1, 4)[i % 4], lean=style["lean"], head=-style["lean"] * .85, stream=style.get("stream", 1.))
    for side, k in (("n", i), ("f", i + 4)):
        for name, values in STRIDE.items(): out[side + name] = values[k % 8] * (style["stride"] if name == "thigh" else 1)
        swing = -math.cos(math.tau * (k % 8) / 8) * style["arms"]
        out[side + "upper"] = -6 + swing + style["back"]; out[side + "fore"] = out[side + "upper"] + style["elbow"] + swing * .25
    out["chest"] = (0, .8, .4, 0)[i % 4]
    return out


def gun(pose, kick=0): return dict(pose, gun=True, fupper=66 + kick * .5, ffore=88 + kick)


RISE = dict(air=True, dy=-1, lean=13, head=-12, nthigh=72, nshin=-12, nfoot=25, fthigh=-22, fshin=-48, ffoot=52, nupper=-58, nfore=6, fupper=64, ffore=132, vert=.9, stream=.55, phase=.1)
APEX = dict(air=True, dy=-1, lean=9, head=-6, nthigh=82, nshin=-24, nfoot=22, fthigh=38, fshin=-62, ffoot=48, nupper=-38, nfore=34, fupper=48, ffore=104, vert=.1, stream=.7, phase=.35)
FALL = dict(air=True, dy=-1, lean=-3, head=8, nthigh=36, nshin=2, nfoot=6, fthigh=-6, fshin=-44, ffoot=34, nupper=-86, nfore=-118, fupper=92, ffore=138, vert=-.8, stream=.45, phase=.6)
LAND = dict(lean=36, head=-20, nthigh=72, nshin=-50, nfoot=0, fthigh=84, fshin=-34, ffoot=0, nupper=-46, nfore=-10, fupper=34, ffore=62, vert=-.45, stream=.35, phase=.8)
SETTLE = dict(lean=17, head=-10, nthigh=34, nshin=-30, nfoot=0, fthigh=48, fshin=-14, ffoot=0, nupper=-26, nfore=8, fupper=20, ffore=52, stream=.3, phase=.95)
BALL = dict(air=True, lean=70, head=30, nthigh=84, nshin=-78, nfoot=62, fthigh=96, fshin=-66, ffoot=62, nupper=62, nfore=-52, fupper=70, ffore=-40, tuck=1., stream=0, wave=.3)
WALL_A = dict(air=True, lean=5, head=-16, nthigh=98, nshin=18, nfoot=-74, fthigh=6, fshin=-34, ffoot=20, nupper=42, nfore=112, fupper=148, ffore=164, vert=.75, stream=.1)
WALL_B = dict(air=True, lean=5, head=-16, nthigh=6, nshin=-34, nfoot=20, fthigh=98, fshin=18, ffoot=-74, nupper=136, nfore=158, fupper=58, ffore=118, vert=.75, stream=.1)


def moves(style):
    """Every action the game asks for, as (frames, frames per second, loops)."""
    bob = (0, 0, .6, 1, 1, .6)
    idle = [dict(phase=i / 6, chest=bob[i], stream=0) for i in range(6)]
    run = [run_pose(i, style) for i in range(8)]
    wall = [dict(mix(WALL_A, WALL_B, (0, .35, .75, 1, .65, .25)[i]), phase=i / 6, dy=(0, -1, -1, 0, -1, -1)[i]) for i in range(6)]
    vault = [dict(air=True, dy=-1, lean=44, head=-26, nthigh=34, nshin=-62, nfoot=40, fthigh=-34, fshin=-72, ffoot=60, nupper=34, nfore=16, fupper=60, ffore=80, stream=.8, vert=.4, phase=.1),
             dict(air=True, dy=-7, lean=50, head=-30, nthigh=92, nshin=14, nfoot=10, fthigh=104, fshin=36, ffoot=10, nupper=6, nfore=-2, fupper=70, ffore=110, stream=.35, vert=.1, phase=.35),
             dict(air=True, dy=-4, lean=10, head=-4, nthigh=78, nshin=48, nfoot=-8, fthigh=60, fshin=16, ffoot=5, nupper=-62, nfore=-30, fupper=70, ffore=110, stream=.8, vert=-.2, phase=.6),
             dict(FALL, nthigh=48, nshin=14, dy=-1)]
    roll = [dict(LAND, air=True, dy=17, lean=78, head=22, fupper=28, ffore=10, nupper=36, nfore=20, tuck=.6, vert=0, settle=True)]
    roll += [dict(BALL, spin=s, settle=True) for s in (70, 145, 220, 290)] + [dict(LAND, phase=.3)]
    kick = [dict(air=True, lean=16, head=-12, nthigh=112, nshin=34, nfoot=-66, fthigh=84, fshin=-40, ffoot=10, nupper=40, nfore=100, fupper=88, ffore=128, vert=.2, stream=.2, phase=.1),
            dict(air=True, dy=-2, lean=-10, head=4, nthigh=66, nshin=52, nfoot=-40, fthigh=70, fshin=-46, ffoot=20, nupper=-40, nfore=10, fupper=100, ffore=150, vert=.8, stream=.3, phase=.35),
            dict(air=True, dy=-4, lean=20, head=-16, nthigh=-30, nshin=-44, nfoot=62, fthigh=76, fshin=-18, ffoot=20, nupper=-70, nfore=-20, fupper=118, ffore=156, vert=1., stream=.6, phase=.6),
            dict(RISE, phase=.85)]
    # Drop in, then hold: front leg out, back knee folded under, weight on the near forearm with the elbow below the shoulder.
    drop = [dict(air=True, lean=-16, head=6, nthigh=74, nshin=-72, nfoot=50, fthigh=78, fshin=40, ffoot=-40, nupper=-48, nfore=8, fupper=48, ffore=104, stream=.8, vert=-.2, phase=.1, settle=True),
            dict(air=True, lean=-46, head=22, nthigh=84, nshin=-88, nfoot=70, fthigh=86, fshin=68, ffoot=-68, nupper=-46, nfore=38, fupper=46, ffore=104, tuck=.2, stream=.7, phase=.2, settle=True)]
    low = style.get("low", 0)  # tall hoods and helmets lie flatter to clear the beams
    slide = drop + [dict(air=True, lean=-66 - low + b, head=38 + low * .6 - b, nthigh=90, nshin=-94, nfoot=82, fthigh=84, fshin=72 - b * .5, ffoot=-74 + b * .5, nupper=-42 + b, nfore=74 + b, fupper=48 + b * 3, ffore=106 + b * 3, tuck=.35, stream=.6, phase=k / 4, settle=True, wave=.8)
                    for k, b in enumerate((0, 1.5, 2, .5))]
    hurt = [dict(lean=-20, head=-16, nthigh=26, nshin=4, nfoot=-6, fthigh=-8, fshin=-26, ffoot=14, nupper=52, nfore=96, fupper=74, ffore=122, stream=-.2, vert=-.3, phase=.2),
            dict(lean=-9, head=14, nthigh=22, nshin=-8, nfoot=0, fthigh=2, fshin=-20, ffoot=4, nupper=22, nfore=70, fupper=36, ffore=88, stream=.1, phase=.6)]
    swing = [dict(air=True, lean=l, head=-l * .6, nthigh=a, nshin=b, nfoot=40, fthigh=a + 16, fshin=b - 14, ffoot=40, nupper=-22 - l * .6, nfore=6 - l * .6, fupper=160 + l * .5, ffore=176, vert=v, stream=w, phase=k)
             for l, a, b, v, w, k in ((22, -26, -48, -.2, .9, 0), (4, 14, -34, 0, .9, .33), (-16, 62, 22, .4, .6, .66))]
    # On the lip of a roof: the seat is 25 above where the feet would stand, and the legs hang over the edge.
    own = dict(style.get("sit", {})); sway = own.pop("sway", 5)
    base = dict(dict(air=True, lean=6, head=-2, nthigh=78, fthigh=84, nfoot=4, ffoot=4, nupper=12, nfore=44, fupper=14, ffore=48), **own)
    sit = [dict(base, phase=i / 6, chest=bob[i], nshin=4 + sway * math.sin(math.tau * i / 6), fshin=12 - sway * math.sin(math.tau * i / 6)) for i in range(6)]
    # The door in Blackout: a hand held out to somebody, and a hand raised to the lamps. Two frames to get there, then they hold.
    hold = lambda pose: [mix(dict(idle[0], lean=0, head=0, nupper=0, nfore=12, fupper=4, ffore=16), pose, t) for t in (.35, .75)] + [dict(pose, phase=i / 4, chest=(0, .5, 1, .5)[i]) for i in range(4)]
    reach = hold(dict(lean=13, head=-9, nthigh=-16, nshin=-24, nfoot=6, fthigh=24, fshin=6, ffoot=0, nupper=-30, nfore=-6, fupper=84, ffore=98, stream=.25, wave=.6))
    lift = hold(dict(lean=-3, head=-7, nthigh=-7, nshin=-9, nfoot=0, fthigh=9, fshin=4, ffoot=0, nupper=-10, nfore=2, fupper=118, ffore=146, stream=.1, wave=.6))
    return {"idle": (idle, 6, True), "run": (run, 18, True), "run_shoot": ([gun(p, (0, 10)[i % 4 == 1]) for i, p in enumerate(run)], 18, True),
            "jump": ([RISE, APEX, FALL], 6, False), "jump_shoot": ([gun(APEX), gun(APEX, 12)], 8, False), "land": ([LAND, SETTLE], 16, False),
            "slide": (slide, 12, True), "wall_run": (wall, 14, True), "wall_kick": (kick, 14, False), "vault": (vault, 10, False),
            "roll": (roll, 16, False), "swing": (swing, 6, False), "hurt": (hurt, 8, False), "sit": (sit, 6, True),
            "reach": (reach, 6, True), "raise": (lift, 6, True)}
