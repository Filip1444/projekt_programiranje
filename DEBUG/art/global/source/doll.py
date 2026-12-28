"""The crew at the size the game draws them: a jointed figure, its moves, and cloth that is really simulated.

Poses keep the convention of rig.py: limb angles in degrees from hanging straight down, positive forward.
"n" is the limb nearest the viewer (the wearer's right), "f" the far one. One unit is one pixel.
"""
import sculpt
from wardrobe import *
import rig
from rig import STRIDE, RISE, APEX, FALL, LAND, SETTLE, BALL, WALL_A, WALL_B, mix
import falls

sculpt.DIST = 1e6  # This small, perspective would only blur where the feet stand.
W, H, FEET = 96, 104, (50, 98)
SEAT = 25.
HANDS = ((13, -65), (11, -67), (9, -69), (7, -70), (4, -70))  # Where the cable meets the fist, a frame of the swing each.
REST = dict(out=0, loose=0, lean=0, head=0, spin=0, dy=0, dx=0, chest=0, lift=0, air=False, settle=False, stream=0, vert=0, phase=0, tuck=0, gun=False, wave=1., hold=None, seat=False,
            nthigh=-11, nshin=-14, nfoot=0, fthigh=15, fshin=5, ffoot=0, nupper=-16, nfore=8, fupper=12, ffore=28, nout=.16, fout=.16)
SIZE = dict(thigh=14.8, shin=14.6, hip=2.9, waist=4.6, trunk=13., sh=6.9, upper=9.8, fore=8.8, neck=8.0, foot=.62, plat=0., hand=.66, yaw=(72, 56, 54), girth=1.)


class Doll(Body):
    def __init__(b, pose, size=None):
        p = b.pose = {**REST, **pose}; z = b.size = {**SIZE, **(size or {})}; b.k = .53; g = z["girth"]; b.g = g
        twist = p.get("twist", float(np.clip((p["nupper"] - p["fupper"]) * .13, -15, 15))); yh, yc, yd = (y + p.get("turn", 0) for y in z["yaw"])
        a = math.radians(-p["spin"]); R = np.array(((math.cos(a), -math.sin(a), 0), (math.sin(a), math.cos(a), 0), (0, 0, 1)))
        def fr(yaw, pitch, roll=0): f = facing(yaw, pitch, roll); return Frame((0, 0, 0), R @ f.f, R @ f.u)
        b.hips, b.chest, b.head = fr(yh - twist * .4, p["lean"] * .35), fr(yc + twist, p["lean"]), fr(yd + p.get("look", 0), p["lean"] * .35 + p["head"], p.get("cock", 0))
        b.waist = b.hips(0, z["waist"]); b.chest.o = b.waist + b.chest.u * (z["trunk"] - p["chest"]); b.head.o = b.chest.o + b.chest.u * 1.2 + b.head.u * z["neck"] + b.head.f * 1.
        down = R @ V(0, -1, 0); leg, arm = R @ facing(yh).f, R @ facing(yc + 8).f
        def bone(fwd, side, deg, out): q = math.radians(deg); return unit(fwd * math.sin(q) + down * math.cos(q) + side * out), unit(fwd * math.cos(q) - down * math.sin(q))
        b.sh, b.el, b.wr, b.hip, b.kn, b.an, b.pole, b.toe, b.top = {}, {}, {}, {}, {}, {}, {}, {}, {}
        for q, c, s in (("r", "n", 1), ("l", "f", -1)):
            b.sh[q] = b.chest(-.2, -2.6, s * z["sh"]); u, pu = bone(arm, b.chest.s * s, p[c + "upper"], p[c + "out"]); f, pf = bone(arm, b.chest.s * s, p[c + "fore"], p.get(c + "in", p[c + "out"] * -.1)); b.el[q] = b.sh[q] + u * z["upper"]; b.wr[q] = b.el[q] + f * z["fore"]; b.pole["a" + q] = -unit(pu + pf)
            b.hip[q] = b.hips(0, -1, s * z["hip"]); t, pt = bone(leg, b.hips.s * s, p[c + "thigh"], .05); h, ph = bone(leg, b.hips.s * s, p[c + "shin"], .0); b.kn[q] = b.hip[q] + t * z["thigh"]; b.an[q] = b.kn[q] + h * z["shin"]; b.pole["l" + q] = unit(pt + ph)
            e = math.radians(p[c + "foot"]); fwd = R @ facing(yh - s * 12).f; b.toe[q] = fwd * math.cos(e) + down * math.sin(e); b.top[q] = -down * math.cos(e) + fwd * math.sin(e)
        k = z["foot"]; sole = [b.an[q] + b.toe[q] * x * k - b.top[q] * (6.4 * k + z["plat"]) for q in "rl" for x in (-4.6, 11.8)]
        low = min(v[1] for v in sole); stand = z["thigh"] + z["shin"] + 1 + 6.4 * k + z["plat"]; b.shift = V(p["dx"], stand - p["dy"], 0)
        if p["settle"]: b.shift[1] = -min([low] + [min(m[1], n[1]) - r for m, n, r in b._caps(True)]) - p["dy"] * 0
        elif p["seat"]: b.shift[1] = SEAT + 3.4
        elif not p["air"]: b.shift[1] = -low + p["lift"]
        if p["hold"] is not None: w = b.wr["l"] + unit(b.wr["l"] - b.el["l"]) * 2.4; b.shift = V(p["hold"][0], -p["hold"][1], 0) - w * V(1, 1, 0)
        for d in (b.sh, b.el, b.wr, b.hip, b.kn, b.an):
            for q in d: d[q] = d[q] + b.shift
        b.waist = b.waist + b.shift
        for f in (b.hips, b.chest, b.head): f.o = f.o + b.shift
        kc = b.k * g; b.spine = Curve([b.hips(0, -4.), b.hips(0, .4), b.waist + (b.hips.f + b.chest.f) * .2, b.chest(0, -7.8), b.chest(0, -2.8), b.chest(0, .8)]); fl = [b.hips.f, b.hips.f, lerp(b.hips.f, b.chest.f, .5), b.chest.f, b.chest.f, b.chest.f]; b.front = np.array(fl)

    def _caps(b, low=False):
        g = b.g; c = [(b.hip[q], b.kn[q], 3.7 * g) for q in "rl"] + [(b.kn[q], b.an[q], 2.7 * g) for q in "rl"]
        if low: return c + [(b.el[q], b.wr[q], 2.) for q in "rl"] + [(b.sh[q], b.el[q], 2.2) for q in "rl"] + [(b.hips(0, 0), b.chest(0, -3), 4.4 * g), (b.head(0, -1), b.head(0, 1), 6.4)]
        return c + [(b.hips(0, -1, s * 2.2), b.chest(0, -4, s * 2.9), 3.8 * g) for s in (1, -1)] + [(b.head(0, -1), b.head(0, 1), 6.)]
    def capsules(b): k = 1 - .8 * b.pose.get("empty", 0); return np.array([[*m, *n, r * k] for m, n, r in b._caps()])
    def torso(b, more=0., **k): return Body.torso(b, more=more / b.k, rx=(4.8, 7., 5.6, 7., 6., 4.), rz=(6.8, 9.6, 7.8, 10.8, 11.6, 5.), **k)
    def fist(b, q, m, curl=60, k=None, palm=None):
        """A closed or open hand, big enough to read."""
        d = unit(b.wr[q] - b.el[q]); n = b.pole["a" + q] * -1 if palm is None else palm; r = (k or b.size["hand"]) * 3.1; return loft([b.wr[q] - d * .4, b.wr[q] + d * r * .7, b.wr[q] + d * r * 1.5], [r * .62, r * .72, r * .5], [r * .72, r * .86, r * .62], front=n)
    def waist_frame(b): return Frame(b.waist, b.hips.f, b.hips.u)
    def grip(b, q): return b.wr[q] + unit(b.wr[q] - b.el[q]) * 2.2


# --- Moves -----------------------------------------------------------------------------

def keys(*poses):
    """A pose at any moment between the first (0) and the last (1)."""
    def at(t): x = np.clip(t, 0, 1) * (len(poses) - 1); i = min(int(x), len(poses) - 2); return mix(poses[i], poses[i + 1], x - i)
    return at

_ring = {n: CubicSpline(np.arange(9), v + v[:1], bc_type="periodic") for n, v in STRIDE.items()}
_lift = CubicSpline(np.arange(9), (1, 0, 1, 4) * 2 + (1,), bc_type="periodic")
# Ten drawings a stride: twelve looked smoother than everything around them. Even, so that both legs do the same.
RUN, RUN_FPS = 10, 22.5

def run_pose(i, style):
    t = i / RUN * 8; out = dict(phase=i / RUN, lift=float(max(_lift(t % 8), 0)), lean=style["lean"], head=-style["lean"] * .85, stream=style.get("stream", 1.), chest=.4 - .4 * math.cos(math.tau * t / 4))
    for side, k in (("n", t), ("f", t + 4)):
        for name, f in _ring.items(): out[side + name] = float(f(k % 8)) * (style["stride"] if name == "thigh" else 1)
        swing = -math.cos(math.tau * (k % 8) / 8) * style["arms"]; out[side + "upper"] = -6 + swing + style["back"]; out[side + "fore"] = out[side + "upper"] + style["elbow"] + swing * .25
    return out

def aim(pose, kick=0): return dict(pose, gun=True, fupper=66 + kick * .5, ffore=88 + kick, fout=.05)

def moves(style):
    """name: (poses, frames a second, loops, groups). A group is (first, last, where its loop starts or None), for the cloth."""
    ride = style.get("ride", {}); bob = [.5 - .5 * math.cos(math.tau * i / 6) for i in range(6)]; own = style.get("idle", {})
    idle = [dict(own, phase=i / 6, chest=.9 * bob[i], nupper=own.get("nupper", REST["nupper"]) + 2 * bob[i], fupper=own.get("fupper", REST["fupper"]) - 2 * bob[i], stream=.24) for i in range(6)]
    run = [run_pose(i, style) for i in range(RUN)]; shoot = [aim(p, 10 * max(0, math.cos(math.tau * (i / RUN * 2 - .17)))) for i, p in enumerate(run)]
    pair = lambda p: [dict(p, phase=0), dict(p, phase=.5)]
    jump = pair(RISE) + pair(APEX) + pair(FALL)
    wall = [dict(mix(WALL_A, WALL_B, .5 - .5 * math.cos(math.tau * i / 8)), phase=i / 8, dy=-abs(math.sin(math.tau * i / 8))) for i in range(8)]
    old = rig.moves(style); vault, kick = (lambda k: [dict(k(t), phase=t) for t in np.linspace(0, 1, 6)]), None
    vault = vault(keys(*old["vault"][0])); kick = [dict(keys(*old["wall_kick"][0])(t), phase=t) for t in np.linspace(0, 1, 6)]
    ball = [dict(BALL, settle=True, spin=s) for s in (55, 110, 165, 220, 275, 320)]; first = dict(LAND, air=True, lean=78, head=22, fupper=28, ffore=10, nupper=36, nfore=20, tuck=.6, vert=0, settle=True); roll = [first] + ball + [dict(LAND, phase=.3)]
    drop = old["slide"][0][:2]; low = [dict(p, settle=True) for p in old["slide"][0][2:]]; slide = [dict(p, settle=i > 0, dy=0 if i else 6) for i, p in enumerate(drop)] + low
    swings = [dict(p, hold=h, fout=.02, stream=.8, phase=i / 5) for i, (p, h) in enumerate(zip([keys(*old["swing"][0])(t) for t in np.linspace(0, 1, 5)], HANDS))]
    if style.get("hang"): swings = [dict(p, **{q: p[q] + style["hang"] * k for q, k in (("nthigh", 1), ("fthigh", 1), ("nshin", -1.1), ("fshin", -1.1))}) for p in swings]  # Long legs are drawn up.
    sit = [dict(p, air=False, seat=True) for p in old["sit"][0]]
    def hold(pose): start = dict(idle[0]); full = {**REST, **own, **pose}; return [mix({**REST, **start}, full, t) for t in (.35, .75)] + [dict(full, phase=i / 4, chest=.8 * (.5 - .5 * math.cos(math.tau * i / 4))) for i in range(4)]
    reach = hold({k: v for k, v in old["reach"][0][3].items() if k not in ("phase", "chest")}); lift = hold({k: v for k, v in old["raise"][0][3].items() if k not in ("phase", "chest")})
    for p in reach + lift + idle:
        if style.get("holds"): p.update(style["holds"])
    pull = keys(LAND, SETTLE)
    out = {"idle": (idle, 6, True, [(0, 6, 0)]), "run": (run, RUN_FPS, True, [(0, RUN, 0)]), "run_shoot": (shoot, RUN_FPS, True, [(0, RUN, 0)]),
           "jump": (jump, 10, False, [(0, 2, 0), (2, 4, 2), (4, 6, 4)]), "jump_shoot": ([aim(APEX), aim(APEX, 12)], 8, False, [(0, 2, None)]), "land": ([pull(t) for t in (0, .5, 1)], 24, False, [(0, 3, None)]),
           "slide": (slide, 12, True, [(0, 6, 2)]), "wall_run": (wall, 18, True, [(0, 8, 0)]), "wall_kick": (kick, 21, False, [(0, 6, None)]), "vault": (vault, 15, False, [(0, 6, None)]),
           "roll": (roll, 21, False, [(0, 8, None)]), "swing": (swings, 8, False, [(0, 5, None)]), "hurt": (old["hurt"][0], 8, False, [(0, 2, None)]), "sit": (sit, 6, True, [(0, 6, 0)]),
           "reach": (reach, 6, True, [(0, 6, 2)]), "raise": (lift, 6, True, [(0, 6, 2)]), "defeat": (falls.FALLS[style.get("defeat", "plain")](), falls.FPS, False, [(0, falls.FRAMES, None)])}
    return {k: ([dict(p, **ride, move=k) for p in v[0]],) + v[1:] for k, v in out.items()}


# --- Cloth -----------------------------------------------------------------------------

@nb.njit(cache=True)
def _sim(P, Q, pins, caps, back, wind, wave, rv, rh, dt, drag, grav, flut, turn, bend, tilt, fan, iters):
    T, n, m = pins.shape[0], P.shape[0], P.shape[1]; out = np.zeros((T, n, m, 3)); damp = .985
    for t in range(T):
        for i in range(n):
            for q in range(3): P[i, 0, q] = pins[t, i, q]; Q[i, 0, q] = pins[t, i, q]
        speed = math.sqrt(wind[t, 0] ** 2 + wind[t, 1] ** 2)
        for i in range(n):
            for j in range(1, m):
                w = j / (m - 1.); g = grav * (1 + tilt * (i / (n - 1.) - .5)) if n > 1 else grav; s = math.sin(wave[t] - w * turn + i * .55) * flut * speed * w
                for q in range(3):
                    v = (P[i, j, q] - Q[i, j, q]) * damp; a = drag * (wind[t, q] - v / dt + (abs(wind[t, 0]) * fan * (i / (n - 1.) - .5) * w if q == 1 and n > 1 else 0.)) + (-g if q == 1 else 0.) + s * (0. if q == 0 else (.75 if q == 1 else .6)); o = P[i, j, q]; P[i, j, q] += v + a * dt * dt; Q[i, j, q] = o
        for it in range(iters):
            for i in range(n):
                for j in range(m):
                    for (di, dj, rest, soft) in ((0, 1, 0., 1.), (1, 0, 0., 1.), (1, 1, 0., .35), (1, -1, 0., .35), (0, 2, 0., bend)):
                        i2, j2 = i + di, j + dj
                        if i2 >= n or j2 >= m or j2 < 0: continue
                        if di == 0: r = rv * dj
                        elif dj == 0: r = rh[j]
                        else: r = math.sqrt(((rh[j] + rh[j2]) * .5) ** 2 + rv * rv)
                        dx, dy, dz = P[i2, j2, 0] - P[i, j, 0], P[i2, j2, 1] - P[i, j, 1], P[i2, j2, 2] - P[i, j, 2]; d = math.sqrt(dx * dx + dy * dy + dz * dz) + 1e-9
                        if dj == 2 and d > r * .92: continue
                        if di == 1 and dj == 0 and d < r and d > r * .82: continue
                        a = 0. if j == 0 else 1.; b = 0. if j2 == 0 else 1.
                        if a + b == 0: continue
                        c = (d - r) / d * soft / (a + b); P[i, j, 0] += dx * c * a; P[i, j, 1] += dy * c * a; P[i, j, 2] += dz * c * a; P[i2, j2, 0] -= dx * c * b; P[i2, j2, 1] -= dy * c * b; P[i2, j2, 2] -= dz * c * b
            for i in range(n):
                for j in range(1, m):
                    for k in range(caps.shape[1]):
                        ax, ay, az, bx, by, bz, r = caps[t, k]; ex, ey, ez = bx - ax, by - ay, bz - az; h = ((P[i, j, 0] - ax) * ex + (P[i, j, 1] - ay) * ey + (P[i, j, 2] - az) * ez) / (ex * ex + ey * ey + ez * ez + 1e-9); h = min(max(h, 0.), 1.); dx, dy, dz = P[i, j, 0] - ax - ex * h, P[i, j, 1] - ay - ey * h, P[i, j, 2] - az - ez * h; d = math.sqrt(dx * dx + dy * dy + dz * dz) + 1e-9; r += .7
                        if d < r: c = (r - d) / d; P[i, j, 0] += dx * c; P[i, j, 1] += dy * c; P[i, j, 2] += dz * c
                    over = P[i, j, 0] * back[t, 0] + P[i, j, 1] * back[t, 1] + P[i, j, 2] * back[t, 2] - back[t, 3]
                    if over > 0:
                        for q in range(3): P[i, j, q] -= back[t, q] * over
                    if P[i, j, 1] < .8:
                        P[i, j, 1] = .8; Q[i, j, 0] += (P[i, j, 0] - Q[i, j, 0]) * .3
        out[t] = P
    return out


class Cloth:
    """A hanging sheet (or, with one column, a cord). pins(b) gives the places it is sewn on, a column each.
    fan: the wind lifts one side edge and holds the other down, so that a wide sheet is seen from the side."""
    def __init__(c, pins, length, rows=7, flare=1., drag=2.6, grav=430., flut=5., turn=4.2, bend=.25, wind=1., body=True, waves=1, tilt=0., behind=None, fan=0.): c.tilt, c.behind, c.fan = tilt, behind, fan; c.pins, c.length, c.rows, c.flare, c.drag, c.grav, c.flut, c.turn, c.bend, c.wind, c.body, c.waves = pins, length, rows, flare, drag, grav, flut, turn, bend, wind, body, waves
    def run(c, dolls, fps, groups):
        """Its shape in every frame. Loops are played until they settle into themselves."""
        n = len(dolls); pins = np.array([np.asarray(c.pins(b), float).reshape(-1, 3) for b in dolls]); caps = np.array([b.capsules() for b in dolls])
        if not c.body: caps = caps[:, :0]
        # A cape stays on the back: nothing of it may pass this plane through the chest.
        back = np.array([[*b.chest.f, b.chest(0 if c.behind is None else c.behind, 0) @ b.chest.f + (1e6 if c.behind is None else 0)] for b in dolls])
        poses = [b.pose for b in dolls]; air = np.array([(-270. * p["stream"] * c.wind, -230. * p["vert"] * c.wind + 14 * p["stream"], 0.) for p in poses]); step = max(4, round(260 / fps)); dt = 1 / fps / step; rv = c.length / (c.rows - 1); out = np.zeros((n, pins.shape[1], c.rows, 3))
        base = np.linalg.norm(np.diff(pins[0], axis=0), axis=1).mean() if pins.shape[1] > 1 else 1.; rh = base * np.linspace(1, c.flare, c.rows)
        for a, z, loop in groups:
            order = [a] * max(2, int(fps * .7)) + list(range(a, z)); mark_ = {}
            if loop is not None:
                turns = max(3, int(np.ceil(1.6 * fps / (z - loop)))); order = ([a] * max(2, int(fps * .5)) + list(range(a, loop)) if loop > a else []) + list(range(loop, z)) * turns
            order = order + [order[-1] if loop is None else loop]; K = len(order) - 1
            for i, f in enumerate(order[:-1]): mark_[f] = i
            u = np.arange(K * step) / step; i = u.astype(int); t = (u - i)[:, None, None]; o = np.array(order); A, B = o[i], o[i + 1]; pp = pins[A] * (1 - t) + pins[B] * t; cc = caps[A] * (1 - t) + caps[B] * t; bb = back[A] * (1 - t[:, 0]) + back[B] * t[:, 0]; ww = air[A] * (1 - t[:, 0]) + air[B] * t[:, 0]
            span = (z - (loop if loop is not None else a)); wave = 2 * math.pi * c.waves * u / span * max(1, round(span / fps * 2.6))
            # Start flung away from the body, so nothing begins tangled in the legs.
            axis = dolls[a].chest(0, -4) if pins[a][:, 1].mean() > dolls[a].waist[1] + 5 else dolls[a].waist; away = (pins[a] - axis) * V(1, .15, 1); away = unit(away) + V(0, -.5, 0); away = away / np.linalg.norm(away, axis=1, keepdims=True)
            P = np.array([[q + w * rv * j for j in range(c.rows)] for q, w in zip(pins[a], away)]); all_ = _sim(P, P.copy(), pp, cc, bb, ww, wave, rv, rh, dt, c.drag, c.grav, c.flut, c.turn, c.bend, c.tilt, c.fan, 12)
            for f, i in mark_.items(): out[f] = all_[i * step]
        return out


class Small(Scene):
    quick = True
    def add(s, surf, m, u=(0, 1), v=(0, 1), **k): return super().add(surf, m, u, v, **({"step": .55} if isinstance(m, str) and k.get("cut") is None else {}), **k) if "step" not in k else super().add(surf, m, u, v, **k)
    def __init__(s): super().__init__(W, H, FEET[0], FEET[1] - 1); s.sun = (240, 4.4, 80)

def frame(runner, b, loose):
    """One finished frame. Whoever is on the floor lies on it, not in it."""
    S = Small(); runner["dress"](S, b, loose); im = np.array(S.render())
    if b.pose["move"] == "defeat" and "fade" in runner: im = runner["fade"](S, b, im)
    if b.pose["settle"]:
        y = np.nonzero(im[..., 3].any(1))[0].max(); im = np.roll(im, FEET[1] - y, 0) if y != FEET[1] else im
    im[FEET[1] + 1:] = 0 if not b.pose["air"] else im[FEET[1] + 1:]; return Image.fromarray(im)

def surf(grid, wide=None): return cloth(grid) if len(grid) > 1 else None
def cord(grid): return Curve(grid[0])
