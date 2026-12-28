"""Parity and Dispatch, three times each. Drawn by concepts.py."""
from math import cos, pi, radians, sin
import random
from figure import Fig, W, H, GROUND, INK, STEEL, GOLD, rgb, shade

# --- Parity, the defector -------------------------------------------------------

SHELL = ("333f68", "6c7ca8", "a8b6d4", "dfe8f6", "ffffff"); TEAL = ("08222e", "0f4c5a", "1a8a92", "4fd3cc", "b8fff0"); MEND = "f2c14e"

def halo(s, x, y, r, gaps=((-100, -70),), gold=(-60, -10), wide=1.5):
    """The ring WARDEN hung on them, broken; the mended part is gold."""
    shell, au = s.material(*SHELL), s.material(*GOLD); s.free()
    a = -180
    while a < 180:
        b = a + 14
        if not any(g0 <= a < g1 for g0, g1 in gaps): s.limb(au if gold[0] <= a < gold[1] else shell, [(x + cos(radians(t)) * r, y + sin(radians(t)) * r, wide) for t in (a, a + 7, b)], .0, 0)
        a = b

def parity_head(s, kind=1):
    shell, ink, au = s.material(*SHELL), s.material(*INK), s.material(*GOLD); s.head(); s.shape(shell, [(10, 15), (14, 6), (22, 2), (31, 3), (37.4, 10), (37.4, 20), (32.6, 28), (26, 33), (17, 29), (11, 22)], 9, True, .02); s.folds([(18, 4), (14, 14), (17, 28)], [(20, 29), (28, 30), (35, 24)])
    s.shape(ink, [(10, 15), (15, 13.6), (17, 18), (14, 22), (10, 20)], 1.6, True, .1); s.px([(13, 17), (13, 18)], "b8fff0")
    for l in ([(27, 3), (24, 8), (28, 11)], [(21, 31), (20, 26), (23, 23)], [(37, 16), (34, 19)]): s.line(l, c=MEND)
    if kind == 2: s.shape(s.material(*TEAL), [(11, 22), (10, 13), (14, 5), (22, 1), (25, 2), (21, 9), (19, 18), (20, 30), (14, 28)], 5, False); s.line([(24, 2), (21, 9), (19, 18), (20, 29)], c="ffd878"); s.shape(au, [(20, -5), (25, -9), (30, -5), (27, 3), (22, 3)], 2, False); s.px([(25, -4), (25, -3)], "ffffff")
    if kind == 3: s.shape(s.material("06070f", "10152a", "1d2644"), [(9, 6), (15, 4), (19, 9), (17, 14), (20, 18), (12, 22), (6, 18)], 2, False); s.line([(16, 4), (19, 9), (17, 14), (20, 18), (13, 22)], c="ffd878"); s.gem(12, 13, "ffd878", True)
    s.line([(34, 9), (31, 15)], [(35.4, 9), (32.4, 15)], c="d09a3c"); s.line([(29, 19), (26, 26)], [(30.4, 19), (27.4, 26)], c="d09a3c")

def cracks(s, *lines): [s.line(l, c=MEND) for l in lines]

def lantern(s, x, y, k=1.):
    teal, ink = s.material("0f4c5a", "1a8a92", "4fd3cc", "b8fff0", "ffffff"), s.material(*INK); s.on(lambda p: (x + p[0] * k, y + p[1] * k), k); s.line([(0, -4), (-4, 1)], [(0, -4), (4, 1)], c="a0afc6"); s.shape(ink, [(-6, 0), (6, 0), (5, 14), (-5, 14)], 1.4, False, .1); s.shape(teal, [(-4, 2), (4, 2), (3.6, 12), (-3.6, 12)], 4, False, .15); s.line([(-6, 0), (6, 0)], [(-6, 14), (6, 14)], c="ffd878"); s.line([(0, 2), (0, 12)], c="0f4c5a"); s.free()

def parity_1():
    """The Mended Warden: the armour they were issued, and everything they did to it."""
    s = Fig((86, 84), -3, 2, ((66, 64), (72, 82)), ((116, 60), (132, 50)), ((78, 110), (68, 135)), ((100, 109), (108, 135))); ink, shell, teal, au, steel = (s.material(*m) for m in (INK, SHELL, TEAL, GOLD, STEEL)); halo(s, 86, 36, 21, ((-46, -18), (66, 110)), (-100, -46))
    s.free().shape(teal, [(76, 50), (94, 50), (92, 80), (84, 106), (76, 124), (66, 116), (56, 130), (46, 122), (56, 98), (68, 74)], 5, True, -.12); s.folds([(80, 60), (62, 122)], [(86, 60), (78, 112)], [(74, 70), (52, 118)]); s.border("ffd878", "8a5a24", "low"); s.pattern("dots", "4fd3cc")
    s.arm("f", ink); s.bands("fa", 0, (.62, .76), 3.2, "33406c"); s.cuff("fa", 0, -.05, .5, 4.6, shell, "ffd878"); s.cuff("fa", 1, .05, .8, 3.8, shell, "ffd878", -.6); s.bone("fa", 1); cracks(s, [(-1, .1), (2, .4), (-1, .7)]); s.fist("f", ink); lantern(s, 133, 58, 1.2)
    for side in "fn":
        l = side + "l"; s.leg(side, ink); s.bands(l, 0, (.12, .2), 6, "33406c"); s.cuff(l, 0, .28, .84, 6.4, shell, "ffd878", -1.4); s.bone(l, 0); cracks(s, [(-2, .3), (1, .45), (-1, .6), (2, .8)]); s.bone(l, 1).shape(shell, [(-4, -.14), (4, -.18), (6, .02), (2, .18), (-4, .1)], 2.4, False, .06 if side == "n" else -.1); s.gem(1, 0, "ffd878"); s.cuff(l, 1, .2, .86, 4.8, shell, "ffd878", -.8); s.bone(l, 1); cracks(s, [(3, .3), (0, .5), (2, .7)]); s.line([(-2, .24), (-2, .8)], c="6c7ca8"); s.boot(side, shell, "4fd3cc", heel=True)
    s.body(ink); s.torso(); [s.line([(-5, y), (6, y)], c="33406c") for y in (-14, -11, -8)]; s.shape(shell, [(-9.4, -29), (-5, -35), (8, -35), (11.4, -29), (9, -21), (5, -16), (1.6, -14), (-3, -16), (-8, -21)], 4, True, .0); s.line([(1.6, -33), (1.6, -15)], c="6c7ca8"); s.folds([(-7, -23), (-1, -20)], [(4, -20), (9, -23)]); cracks(s, [(9, -31), (6, -27), (8, -23), (4, -20), (5, -17)], [(6, -27), (3, -28)], [(8, -23), (10, -24)]); s.border("ffffff", None, "top"); s.shape(au, [(-4, -31), (0, -33), (4, -31), (3, -27), (0, -25), (-3, -27)], 1.6); s.gem(0, -29, "4fd3cc")
    s.shape(shell, [(-9, -4), (9, -4), (10, 2), (5, 8), (1, 11), (-3, 8), (-9, 3)], 2.6, False, .0); s.border("ffd878", "8a5a24", "low"); s.line([(-8, -2), (8, -2)], c="6c7ca8"); s.shape(shell, [(-10, 2), (-4, 5), (-5, 14), (-12, 13)], 2); s.border("ffd878", "8a5a24", "low"); s.shape(shell, [(5, 4), (11, 1), (14, 12), (8, 14)], 2, False, -.1); s.border("ffd878", "8a5a24", "low")
    s.shape(teal, [(-9, -34), (-5, -36), (11, -4), (7, -2)], 1.8); s.border("4fd3cc", None, "top"); s.shape(teal, [(6, -4), (11, -5), (14, 14), (16, 30), (11, 26), (7, 31), (6, 12)], 2.4); s.pattern("diamonds", "ffd878"); s.border("ffd878", "8a5a24", "low"); s.shape(au, [(6, -7), (12, -8), (12, -1), (6, 0)], 1.6); s.px([(8, -4), (9, -4)], "4a2a14")
    s.neck(ink); parity_head(s, 1); s.torso().shape(shell, [(-8, -33), (-4, -38), (0, -35), (3, -33), (0, -29), (-6, -30)], 2, False, .06); s.shape(shell, [(12, -33), (9, -38), (5, -35), (3, -33), (5, -29), (10, -30)], 2, False, -.04); s.line([(-4, -38), (0, -35), (3, -33), (5, -35), (9, -38)], c="ffd878")
    s.arm("n", ink, .06); s.bands("na", 0, (.62, .76), 3.4, "33406c"); s.bone("na", 0).shape(shell, [(-7, -.24), (2, -.34), (6.6, -.12), (6.4, .3), (0, .5), (-7, .36)], 3.4, False, .06); s.border("ffd878", "8a5a24", "low"); cracks(s, [(3, -.2), (0, .0), (3, .16), (0, .36)]); s.line([(-6, .1), (6, .06)], c="6c7ca8"); s.cuff("na", 1, .05, .8, 4.2, shell, "ffd878", -.6); s.bone("na", 1); cracks(s, [(-2, .1), (1, .34), (-1, .6)]); s.fist("n", ink); s.free(); s.spark([(108, 12, 2), (113, 16, 1), (106, 20, 1), (90, 60, 1)], MEND); return s

def parity_2():
    """The Scales: even, odd, and the staff that decides. Half of them still wears white."""
    s = Fig((84, 82), 2, 0, ((66, 60), (58, 48)), ((114, 58), (122, 42)), ((62, 96), (70, 118)), ((86, 111), (84, 135))); ink, shell, teal, au, steel = (s.material(*m) for m in (INK, SHELL, TEAL, GOLD, STEEL))
    s.free().shape(teal, [(72, 78), (84, 80), (76, 104), (66, 116), (52, 122), (56, 112), (40, 114), (54, 94)], 4, True, -.1); s.folds([(74, 84), (56, 116)], [(78, 86), (66, 112)]); s.border("ffd878", "8a5a24", "low")
    s.leg("f", ink); s.cuff("fl", 1, -.12, .1, 4.8, shell, "ffd878"); s.cuff("fl", 1, .16, .86, 4.4, shell, "ffd878"); s.bone("fl", 1); cracks(s, [(-2, .2), (2, .4), (-1, .6), (1, .8)]); s.boot("f", shell, "4fd3cc", heel=True, bias=.1); s.leg("n", ink); s.cuff("nl", 1, .1, .86, 4.4, teal, "ffd878"); s.bone("nl", 1).line([(0, .2), (0, .8)], c="b8fff0", gap=3); s.boot("n", teal, "ffd878", 30)
    s.free().shape(shell, [(84, 78), (94, 80), (100, 98), (106, 118), (99, 114), (94, 122), (88, 104)], 4, True, -.06); s.folds([(90, 86), (99, 112)]); s.border("ffd878", "8a5a24", "low"); cracks(s, [(94, 86), (92, 94), (97, 100), (96, 108)]); s.shape(teal, [(74, 80), (86, 80), (87, 100), (84, 118), (78, 108), (70, 114), (68, 98)], 4, True, .04); s.pattern("diamonds", "ffd878"); s.folds([(79, 86), (76, 106)]); s.border("ffd878", "8a5a24", "low")
    s.body(ink); s.torso().shape(teal, [(-9.4, -29), (-5, -35), (1.6, -35), (1.6, -2), (-7, -2), (-6, -11), (-8.4, -20)], 4, False); s.pattern("diamonds", "ffd878"); s.shape(shell, [(1.6, -35), (8, -35), (11.4, -29), (9, -20), (6.6, -11), (7.4, -2), (1.6, -2)], 4, False, -.02); cracks(s, [(9, -31), (6, -26), (8, -21), (4, -16), (6, -10), (4, -5)], [(6, -26), (3, -27)], [(4, -16), (2, -14)]); s.line([(1.6, -35), (1.6, -2)], c="ffd878")
    s.shape(au, [(-8.4, -6), (8.6, -6), (8.6, 0), (-8.4, 0)], 1.8, False, -.05); s.line([(-8, -3), (8, -3)], c="8a5a24"); s.shape(ink, [(-2, -8), (5, -8), (6, -3), (1.6, 3), (-3, -3)], 1.6, False, .1); s.gem(1.6, -4, "4fd3cc", True)
    halo(s, 86, 34, 19, ((-120, -60),), (60, 120), 1.3); s.neck(ink); parity_head(s, 2); s.torso().shape(teal, [(-9, -31), (-6, -39), (1.6, -32), (0, -27), (-6, -27)], 2.4, False, .08); s.shape(shell, [(13, -31), (11, -39), (3, -32), (4, -27), (9, -27)], 2.4, False, .0); s.border("ffd878", "8a5a24", "top")
    # The balance, carried across the shoulders like a yoke.
    s.free().limb(au, [(28, 52, 1.6), (58, 48, 1.8), (90, 45, 2.), (122, 42, 1.8), (152, 38, 1.6)], .06); [s.shape(au, [(x - 3, y - 3), (x + 3, y - 3), (x + 3, y + 3), (x - 3, y + 3)], 2, True, .08) for x, y in ((28, 52), (152, 38))]
    s.chain([(28, 55), (18, 78)], "ffd878", "8a5a24"); s.chain([(28, 55), (38, 78)], "ffd878", "8a5a24"); s.chain([(152, 41), (142, 68)], "ffd878", "8a5a24"); s.chain([(152, 41), (162, 68)], "ffd878", "8a5a24")
    s.shape(au, [(14, 78), (42, 78), (37, 85), (19, 85)], 2.4, False); s.shape(shell, [(20, 72), (28, 68), (36, 72), (36, 78), (20, 78)], 2, False, .05); cracks(s, [(28, 68), (26, 72), (30, 77)]); s.shape(au, [(138, 68), (166, 68), (161, 75), (143, 75)], 2.4, False, -.05); lantern(s, 152, 57, .75)
    for side, m, a in (("f", shell, -96), ("n", teal, -100)):
        k = side + "a"; s.arm(side, ink, .04); s.free(); sh, el = s.j[k][:2]; d = 1 if side == "f" else -1; s.shape(m, [(sh[0] - 2 * d, sh[1] - 4), (sh[0] + 7 * d, sh[1] - 2), (el[0] + 5 * d, el[1] - 1), (el[0] + 6 * d, el[1] + 20), (el[0] - 1 * d, el[1] + 14), (el[0] - 6 * d, el[1] + 18), (sh[0] - 1 * d, sh[1] + 10)], 3, False, .04 if side == "n" else -.08); s.folds([(sh[0] + 3 * d, sh[1] + 4), (el[0] + 2 * d, el[1] + 14)]); (s.pattern("diamonds", "ffd878") if side == "n" else None); s.border("ffd878", "8a5a24", "low"); s.cuff(k, 1, .2, .86, 3.4, au if side == "n" else shell, "8a5a24"); s.fist(side, ink)
    s.free(); s.spark([(84, 141, 1), (90, 140, 1)], MEND); return s

def parity_3():
    """Shattered: they stopped holding the pieces together, and the pieces stayed."""
    s = Fig((80, 91), 18, -4, ((56, 82), (34, 88)), ((116, 72), (136, 74)), ((60, 108), (44, 133)), ((110, 101), (114, 135))); ink, shell, teal, au = (s.material(*m) for m in (INK, SHELL, TEAL, GOLD)); core = s.material("8a5a24", "d09a3c", "ffd878", "fff6cf", "ffffff")
    def shard(x, y, r, a, m=shell): s.free().shape(m, [(x + cos(radians(a + t)) * r * q, y + sin(radians(a + t)) * r * q) for t, q in ((0, 1), (70, .6), (150, .8), (215, 1.1), (290, .55))], 1.6); s.border("ffd878", "8a5a24", "low")
    halo(s, 92, 40, 30, ((-150, -122), (-66, -38), (18, 60), (102, 130)), (-38, 4), 1.9); [shard(92 + cos(radians(a)) * r, 40 + sin(radians(a)) * r, z, a * 3) for a, r, z in ((-136, 36, 5), (-52, 37, 6), (40, 35, 5), (114, 34, 4), (-170, 40, 3), (-20, 40, 3))]
    s.free().shape(teal, [(84, 58), (70, 58), (56, 70), (44, 72), (28, 84), (10, 86), (24, 94), (14, 104), (34, 104), (32, 114), (50, 106), (64, 98), (78, 84)], 5, True, -.06); s.folds([(76, 66), (52, 84), (28, 90)], [(76, 72), (56, 96), (38, 108)], [(66, 70), (40, 88)]); s.pattern("dots", "4fd3cc"); s.border("ffd878", "8a5a24", "low")
    s.arm("f", ink); s.cuff("fa", 0, .0, .7, 4.4, shell, "ffd878"); s.bone("fa", 0); cracks(s, [(-2, .1), (1, .3), (-1, .6)]); s.bone("fa", 1).limb(core, [(0, .0, 1.3), (1, .5, 1.), (0, 1., 1.3)], .1); s.cuff("fa", 1, .12, .4, 4, shell, "ffd878"); s.cuff("fa", 1, .56, .86, 3.6, shell, "ffd878"); s.hand("f", shell, -8, 20, 1.2, .1); s.free(); shard(124, 62, 4, 30); shard(132, 84, 3, 100)
    s.leg("f", ink); s.cuff("fl", 0, .24, .9, 5.8, shell, "ffd878", -.8); s.bone("fl", 0); cracks(s, [(-2, .3), (2, .5), (-1, .8)]); s.cuff("fl", 1, -.1, .12, 5, shell, "ffd878"); s.bone("fl", 1).limb(core, [(0, .1, 1.6), (0, .5, 1.4)], .1); s.cuff("fl", 1, .24, .5, 4.8, shell, "ffd878"); s.cuff("fl", 1, .58, .88, 4.2, shell, "ffd878"); s.boot("f", shell, "4fd3cc", bias=.08)
    s.leg("n", ink); s.cuff("nl", 0, .16, .5, 6.8, shell, "ffd878"); s.cuff("nl", 0, .58, .92, 5.8, shell, "ffd878"); s.bone("nl", 0); cracks(s, [(-3, .2), (1, .3), (-1, .46)]); s.cuff("nl", 1, .08, .5, 5, shell, "ffd878", -.4); s.bone("nl", 1); cracks(s, [(2, .1), (-1, .26), (2, .44)]); s.cuff("nl", 1, .58, .88, 4.2, shell, "ffd878"); s.boot("n", shell, "4fd3cc", 26); shard(50, 104, 4, 200); shard(36, 124, 3, 20)
    s.body(ink); s.torso(); s.limb(core, [(1, -27, 2.4), (-1, -18, 1.6), (2, -10, 1.6), (0, -2, 1.8)], .1); s.shape(shell, [(-9.6, -29), (-5, -35), (0, -34), (-2, -28), (1, -24), (-3, -18), (-7, -20)], 3, False, .04); s.border("ffd878", "8a5a24", "front"); s.shape(shell, [(3, -34), (8, -35), (11.4, -29), (9, -20), (4, -17), (5, -23), (2, -28)], 3, False, -.04); s.border("ffd878", "8a5a24", "back"); s.shape(shell, [(-6, -15), (-2, -14), (-1, -8), (-5, -7)], 1.8); s.shape(shell, [(4, -14), (8, -15), (7, -8), (3, -8)], 1.8, False, -.06); s.gem(1, -26, "fffbe0", True)
    s.shape(shell, [(-8.4, -4), (8.4, -5), (9, 1), (3, 7), (-3, 6), (-9, 1)], 2.6); s.border("ffd878", "8a5a24", "low"); cracks(s, [(3, -4), (0, -1), (3, 3)]); s.shape(teal, [(-6, 3), (0, 5), (-4, 18), (-12, 28), (-10, 14)], 2, False, .06); s.border("ffd878", "8a5a24", "low"); s.shape(teal, [(3, 5), (8, 2), (11, 14), (9, 22), (5, 15)], 2, False, -.06); s.border("ffd878", "8a5a24", "low")
    s.neck(ink); parity_head(s, 3); s.head(); hx, hy = s.xf((6, 4)); shard(hx, hy, 4, 40); shard(hx - 7, hy + 5, 3, 160); shard(hx - 3, hy - 8, 3, 260)
    s.arm("n", ink, .04); s.bone("na", 0).shape(shell, [(-7, -.22), (4, -.26), (7, .1), (2, .32), (-6, .26)], 3, False, .06); s.border("ffd878", "8a5a24", "low"); cracks(s, [(3, -.2), (0, .0), (3, .2)]); s.cuff("na", 0, .46, .8, 4.2, shell, "ffd878"); s.bone("na", 1).limb(core, [(0, .0, 1.4), (-1, .5, 1.1), (0, 1., 1.4)], .1); s.cuff("na", 1, .1, .36, 4.2, shell, "ffd878"); s.cuff("na", 1, .52, .84, 3.8, shell, "ffd878"); s.hand("n", shell, 172, 20, 1.25, .12, thumb=1); shard(44, 74, 4, 70); shard(26, 78, 3, 10)
    s.free(); s.spark([(70, 30, 1), (62, 48, 2), (120, 44, 1), (142, 60, 1), (146, 66, 2), (28, 70, 1), (20, 76, 1), (130, 96, 1), (76, 14, 1)], "ffd878"); return s


# --- Dispatch, who kept the last copy ---------------------------------------------

COAT = ("06121c", "0f2c3a", "1d5262", "388290", "74bcbc"); PALE = ("22303f", "4a6379", "829fae", "bcd4d6", "f2fcf6"); PAPER = ("5c7a80", "98bcb8", "d4ece0", "f8fff8"); CY = "72effe"

def dispatch_head(s, kind=1):
    shell, glass, brass, coat = s.material(*PALE), s.material("02070d", "061420", "0b2433", "164458"), s.material(*GOLD), s.material(*COAT); s.head()
    if kind == 3: s.shape(coat, [(3, 14), (8, 3), (20, -3), (33, -2), (39, 5), (34, 7), (22, 5), (17, 12), (16, 26), (20, 34), (10, 36), (3, 28)], 5, True, .04); s.folds([(9, 8), (8, 28)], [(14, 5), (12, 30)]); s.line([(38, 5), (22, 5), (17, 12), (16, 26)], c="ffd878")
    if kind != 3: s.shape(shell, [(9, 15), (13, 6), (22, 1.6), (31, 3), (36, 9), (36, 20), (32, 28), (24, 31), (15, 28), (10, 22)], 9, True); s.folds([(12, 9), (18, 5), (27, 3)], [(17, 8), (16, 27)])
    s.shape(glass, [(19, 8), (34, 7), (39, 13), (38, 23), (32, 30), (23, 29), (18, 20)], 3, False, .02); s.line([(19, 8), (34, 7), (39, 13)], c="4a6379")
    for i, (a, b) in enumerate(((23, 33), (22, 30), (22, 23), (22, 35), (24, 31))): s.line([(a, 11 + i * 3.8), (b, 11 + i * 3.8)], c=("d8ffff", CY, "1d5568", CY, "d8ffff")[i])
    s.shape(brass, [(9, 13), (14, 11), (18, 15), (18, 21), (13, 24), (8, 21)], 2.6, True) if kind != 3 else None; s.shape(coat, [(11, 16), (14, 15), (16, 18), (13.4, 21), (11, 20)], 1.6, True, -.05) if kind != 3 else None
    if kind != 3: s.line([(12, 12), (9, 0), (9, -8)], c="829fae"); s.px([(9, -9)], "ff876b"); s.line([(14, 24), (21, 31), (27, 33)], c="ffd878")
    if kind == 2: s.line([(16, 11), (15, 2), (16, -4)], c="829fae"); s.px([(16, -5)], CY); s.shape(brass, [(13, 5), (22, -2), (32, -1), (31, 1), (23, 1), (16, 7)], 1.6, False)

def big_key(s, x0, y0, x1, y1, brass, k=1.):
    """A key as long as a staff: bow at the first point, teeth at the second."""
    dx, dy = x1 - x0, y1 - y0; l = (dx * dx + dy * dy) ** .5; dx, dy = dx / l, dy / l; s.on(lambda p: (x0 + dx * p[0] - dy * p[1], y0 + dy * p[0] + dx * p[1])); r = 9 * k; s.limb(brass, [(r, 0, 1.9), (l, 0, 1.7)], .02); s.limb(brass, [(cos(a) * r, sin(a) * r, 1.8) for a in [i * pi / 5 for i in range(11)]], .04); s.shape(brass, [(-4, 0), (0, -4), (4, 0), (0, 4)], 1.6); s.gem(0, 0, CY, True); [s.shape(brass, [(t, -3.4), (t + 3, -3.4), (t + 3, 3.4), (t, 3.4)], 1.6) for t in (r + 3, r + 9, l * .55)]; [s.shape(brass, [(l - a, 0), (l - a + 4, 0), (l - a + 4, h), (l - a, h)], 1.4) for a, h in ((4, 11), (10, 7), (16, 10))]; s.line([(r + 13, -1), (l - 2, -1)], c="fff6cf"); s.free()

def card(s, x, y, paper, a=0., k=1., c="ff876b"):
    s.on(lambda p: (x + (p[0] * cos(a) - p[1] * sin(a)) * k, y + (p[0] * sin(a) + p[1] * cos(a)) * k)); s.shape(paper, [(-6, -4), (6, -4), (6, 4), (-6, 4)], 1); s.line([(-4, -1), (3, -1)], c="1d5262"); s.line([(-4, 1), (1, 1)], c="98bcb8"); s.px([(4, -3)], c); s.free()

def dispatch_1():
    """The Archivist: every page in the air at once, and not one of them out of order."""
    s = Fig((86, 84), -5, 3, ((62, 58), (76, 42)), ((116, 60), (134, 66)), ((78, 110), (66, 135)), ((102, 108), (112, 135))); ink, coat, pale, brass, paper, steel = (s.material(*m) for m in (INK, COAT, PALE, GOLD, PAPER, STEEL)); lining = s.material("2a160c", "6a3818", "a8642a", "e0984a")
    s.free().shape(lining, [(76, 60), (94, 60), (102, 88), (114, 116), (104, 122), (92, 110), (80, 128), (68, 118), (48, 132), (40, 120), (54, 96)], 5, True, -.1); s.folds([(78, 74), (54, 124)], [(86, 74), (78, 120)], [(94, 74), (106, 114)])
    s.arm("f", coat); s.folds([(-2, .5), (2, .6)]); s.cuff("fa", 1, .5, .84, 3.8, brass, "8a5a24"); s.cuff("fa", 1, .02, .5, 4.2, coat, "ffd878", .4); s.hand("f", ink, 10, 18, 1.2, .14)
    s.leg("f", ink); s.cuff("fl", 1, .1, .88, 4.4, coat, "ffd878", .2, .04); [s.bone("fl", 1).px([(2, t)], "ffd878") for t in (.3, .5, .7)]; s.boot("f", ink, CY, heel=True); s.leg("n", ink); s.cuff("nl", 0, .4, .56, 6.2, brass, "8a5a24"); s.cuff("nl", 1, .1, .88, 4.8, coat, "ffd878", .2, .06); [s.bone("nl", 1).px([(3, t)], "ffd878") for t in (.3, .5, .7)]; s.boot("n", ink, CY, heel=True)
    s.body(ink); s.torso().shape(pale, [(-6, -34), (7, -34), (8, -20), (6, -10), (7, 0), (-6, 0), (-5, -10), (-7, -20)], 3.4, False, -.1); s.line([(1, -32), (1, -1)], c="22303f"); [s.gem(3, y, "ffd878") for y in (-24, -18, -12)]; s.shape(brass, [(-1, -34), (3, -34), (4, -28), (1, -25), (-2, -28)], 1.4)
    s.shape(coat, [(-10, -29), (-6, -36), (-2, -35), (-3, -24), (0, -14), (-2, -2), (-8, -2), (-6, -11), (-9, -20)], 3, False, .04); s.border("ffd878", "8a5a24", "front"); s.shape(coat, [(11.6, -29), (8, -36), (5, -35), (6, -24), (4, -14), (5, -2), (8, -2), (7, -11), (9.4, -20)], 3, False, -.06); s.border("ffd878", "8a5a24", "back"); s.shape(ink, [(-8.4, -4), (8.4, -4), (8.4, 1), (-8.4, 1)], 1.4, False, .14); s.shape(brass, [(0, -5), (4, -5), (4, 2), (0, 2)], 1.2); s.px([(2, -2)], "4a2a14")
    s.free().shape(coat, [(78, 82), (86, 86), (82, 106), (74, 122), (66, 116), (56, 130), (42, 126), (30, 130), (42, 112), (58, 96), (70, 84)], 5, True, .04); s.folds([(76, 90), (60, 124)], [(80, 92), (72, 116)], [(68, 90), (44, 122)]); s.border("ffd878", "8a5a24", "low"); s.line([(38, 119), (54, 120), (66, 108), (76, 111)], c="388290", gap=2); s.shape(coat, [(92, 82), (97, 84), (104, 100), (116, 116), (122, 124), (112, 122), (106, 128), (98, 108)], 4, True, -.06); s.folds([(98, 92), (112, 118)]); s.border("ffd878", "8a5a24", "low")
    for i, (x, l) in enumerate(((-6, 10), (-3, 14), (6, 9))): s.torso().line([(x, 1), (x, l)], c="ffd878", under=None); s.gem(x, l + 2, "ffd878"); s.px([(x + 1, l), (x + 1, l - 2)], "d09a3c")
    s.neck(ink); dispatch_head(s, 1); s.torso().shape(coat, [(-10, -30), (-9, -42), (-4, -37), (1, -31), (-2, -27), (-8, -27)], 2.6, False, .1); s.shape(coat, [(13, -30), (12, -40), (7, -36), (2, -31), (5, -27), (11, -27)], 2.4, False, -.02); s.line([(-9, -42), (-4, -37), (1, -31)], [(12, -40), (7, -36), (2, -31)], c="ffd878")
    s.arm("n", coat, .06, 1.05); s.cuff("na", 1, .44, .6, 4, brass, "8a5a24"); s.cuff("na", 1, -.02, .44, 4.2, coat, "ffd878", .4, .08); s.hand("n", ink, -58, 12, 1., .16)
    for x, y, a, k in ((146, 58, -.3, 1.1), (154, 42, .3, 1.), (142, 28, -.15, .95), (124, 16, .35, .9), (104, 10, -.2, .8), (152, 78, .2, .95), (138, 92, -.35, .8), (124, 100, .3, .7)): card(s, x, y, paper, a, k)
    s.free(); [s.spark([(x, y, 1)], CY) for x, y in ((136, 48), (150, 66), (132, 36), (116, 24), (146, 90), (160, 56), (92, 6))]; return s

def dispatch_2():
    """The Switchboard: two hundred calls, one conductor."""
    s = Fig((88, 84), -6, -4, ((60, 56), (46, 38)), ((118, 50), (134, 36)), ((76, 110), (72, 135)), ((102, 110), (100, 135))); ink, coat, pale, brass, paper, steel = (s.material(*m) for m in (INK, COAT, PALE, GOLD, PAPER, STEEL)); cords = [s.material(*m) for m in (("4a0e2a", "a01f3c", "ff6a5c"), ("4a2a14", "d09a3c", "ffd878"), ("0f4c5a", "1a8a92", "72effe"), ("2c2060", "6549ab", "b89cf8"))]
    ends = []
    for i, (p, tip) in enumerate((([(80, 56), (54, 72), (36, 62), (20, 74)], (20, 74)), ([(80, 60), (58, 88), (34, 86), (14, 98)], (14, 98)), ([(82, 66), (64, 104), (40, 106), (24, 122)], (24, 122)), ([(80, 52), (52, 50), (30, 40), (12, 50)], (12, 50)), ([(94, 56), (122, 74), (138, 66), (152, 76)], (152, 76)), ([(94, 62), (118, 90), (138, 90), (158, 102)], (158, 102)), ([(92, 66), (112, 104), (132, 108), (146, 124)], (146, 124)), ([(94, 52), (124, 58), (142, 46), (160, 54)], (160, 54)))):
        s.free().limb(cords[i % 4], [q + (1.7,) for q in p], -.04, 1); d = -1 if tip[0] < 80 else 1; s.shape(brass, [(tip[0] - 2, tip[1] - 2.4), (tip[0] + 3, tip[1] - 2.4), (tip[0] + 3, tip[1] + 2.4), (tip[0] - 2, tip[1] + 2.4)], 1.4); s.line([(tip[0], tip[1]), (tip[0] + d * 7, tip[1])], c="ecf2fa"); s.spark([(tip[0] + d * 9, tip[1] - 2, 1), (tip[0] + d * 10, tip[1] + 2, 1), (tip[0] + d * 12, tip[1], 1)], CY)
    s.shape(steel, [(70, 48), (102, 48), (100, 74), (72, 74)], 2, False, -.1); [s.px([(x, y)], "ffd878") for x in range(72, 101, 4) for y in (52, 57, 62)]
    s.leg("f", ink); s.cuff("fl", 0, .0, .98, 6.6, coat, None, -1.4); s.bone("fl", 0).line([(1, .02), (1, .96)], c="74bcbc"); s.cuff("fl", 1, .0, .84, 4.6, coat, None, .4); s.bone("fl", 1).line([(1, .02), (1, .8)], c="74bcbc"); s.cuff("fl", 1, .74, .9, 4.8, pale, "ffd878"); s.boot("f", ink, CY, heel=True); s.leg("n", ink); s.cuff("nl", 0, .0, .98, 7, coat, None, -1.6, .06); s.bone("nl", 0).line([(-3, .02), (-2, .96)], c="ffd878"); s.cuff("nl", 1, .0, .84, 5, coat, None, .4, .06); s.bone("nl", 1).line([(-2, .02), (-2, .8)], c="ffd878"); s.cuff("nl", 1, .74, .9, 5.2, pale, "ffd878"); s.boot("n", ink, CY, heel=True)
    s.arm("f", pale, -.02, 1.1); s.cuff("fa", 0, .56, .68, 4, brass); s.cuff("fa", 1, .6, .86, 3.4, coat, "ffd878"); s.hand("f", ink, -56, 20, 1.2, .14); s.free().line([(136, 32), (150, 14)], c="ecf2fa"); s.px([(151, 13), (150, 13)], CY)
    s.body(pale, 1.04); s.torso().shape(coat, [(-9, -28), (-5, -35), (0, -27), (2, -20), (4, -27), (7.6, -35), (10.8, -28), (8.6, -20), (6.6, -10), (8, 2), (2, 7), (-7, 2), (-6, -10), (-8.4, -20)], 3.4, False, .02); s.pattern("diamonds", "388290"); s.border("ffd878", "8a5a24", "top"); [s.gem(2, y, "ffd878") for y in (-16, -11, -6)]; s.shape(brass, [(0, -33), (4, -33), (5, -26), (2, -19), (-1, -26)], 1.4); s.folds([(2, -32), (2, -21)])
    s.shape(ink, [(-8, -2), (8.4, -2), (8.4, 3), (-8, 3)], 1.4, False, .16); s.shape(brass, [(0, -3), (5, -3), (5, 4), (0, 4)], 1.2); [s.line([(x, y), (x + 3, y + 2)], c=c) for x, y, c in ((-7, -13, "ff6a5c"), (-6, -10, "ffd878"), (5, -14, CY))]; s.line([(-6, -8), (-2, -4), (2, -8)], c="ffd878", gap=2)
    s.shape(coat, [(-8, 2), (-2, 5), (-6, 22), (-14, 36), (-14, 20)], 2.6, False, .08); s.border("ffd878", "8a5a24", "low"); s.shape(coat, [(4, 5), (9, 2), (15, 18), (18, 32), (10, 24)], 2.6, False, -.04); s.border("ffd878", "8a5a24", "low")
    s.neck(ink); dispatch_head(s, 2); s.torso().shape(pale, [(-7, -31), (-6, -37), (1, -32), (8, -37), (10, -31), (5, -29), (1, -31), (-3, -29)], 1.6, False, .08)
    s.arm("n", pale, .06, 1.15); s.cuff("na", 0, .56, .68, 4.4, brass); s.cuff("na", 1, .6, .86, 3.6, coat, "ffd878"); s.hand("n", ink, -118, 20, 1.2, .16, thumb=1)
    for a, b in (((40, 30), (24, 22)), ((46, 26), (38, 12)), ((52, 28), (54, 14))): s.free().streak([a, b], CY, False)
    [card(s, x, y, paper, a, .8) for x, y, a in ((22, 18, -.4), (37, 8, .1), (55, 9, .3))]; return s

def dispatch_3():
    """The Keeper: seated on the archive, with the only key to it."""
    s = Fig((80, 92), 6, 2, ((62, 74), (84, 84)), ((116, 70), (131, 56)), ((106, 91), (117, 115)), ((104, 100), (101, 135))); ink, coat, pale, brass, paper, steel = (s.material(*m) for m in (INK, COAT, PALE, GOLD, PAPER, STEEL)); case = s.material("0a1a26", "123244", "1c5064", "2f7486")
    # The cabinet, a drawer hanging open.
    s.free().shape(case, [(44, 97), (96, 97), (96, 142), (44, 142)], 2, False, -.02)
    for y in (100, 114, 128):
        for x in (46, 63, 80): s.shape(case, [(x, y), (x + 14, y), (x + 14, y + 11), (x, y + 11)], 1.4, False, .12); s.shape(brass, [(x + 4, y + 5), (x + 10, y + 5), (x + 10, y + 8), (x + 4, y + 8)], 1); s.line([(x + 4, y + 2), (x + 10, y + 2)], c="d4ece0")
    s.shape(case, [(30, 114), (60, 114), (60, 127), (30, 127)], 1.6, False, .16); s.shape(brass, [(33, 119), (39, 119), (39, 122), (33, 122)], 1); [s.shape(paper, [(x, 107 - x % 3), (x + 3, 107 - x % 3), (x + 3, 114), (x, 114)], 1, False, -.02 * (x % 4)) for x in range(33, 58, 4)]; [s.px([(x + 1, 107 - x % 3)], c) for x, c in ((33, "ff6a5c"), (41, "ffd878"), (49, CY), (53, "ff6a5c"))]
    s.shape(coat, [(72, 62), (92, 62), (96, 92), (92, 100), (70, 104), (60, 124), (48, 134), (38, 128), (30, 136), (34, 116), (48, 100), (62, 84)], 5, True, -.02); s.folds([(74, 74), (54, 126)], [(80, 78), (66, 106)], [(68, 84), (42, 122)]); s.pattern("code", "0f2c3a"); s.border("ffd878", "8a5a24", "low")
    s.arm("f", coat); s.cuff("fa", 1, .0, .5, 4.6, coat, "ffd878", .8); s.cuff("fa", 1, .5, .84, 3.4, pale, "829fae"); big_key(s, 134, 16, 142, 140, brass, 1.15); s.fist("f", ink, .12, (136, 54))
    s.leg("f", ink); s.cuff("fl", 1, .3, .88, 4.4, pale, "ffd878"); [s.bone("fl", 1).line([(-3, t), (3, t + .04)], c="4a6379") for t in (.42, .56, .7)]; s.boot("f", ink, CY, heel=True, bias=.06); s.body(ink)
    s.torso().shape(coat, [(-9.8, -29), (-5, -35), (8, -35), (11.4, -29), (9, -20), (6.6, -10), (9, 2), (-8, 4), (-6, -10), (-8.6, -20)], 4, True, .02); s.line([(2, -33), (0, 1)], c="06121c"); s.line([(3, -33), (1, 1)], c="ffd878"); [(s.shape(case, [(x, y), (x + 6, y), (x + 6, y + 5), (x, y + 5)], 1, False, .14), s.px([(x + 2, y + 3), (x + 3, y + 3)], "ffd878")) for x, y in ((-7, -24), (-6, -17), (4, -24), (4, -17))]; s.shape(ink, [(-7.6, -6), (8, -7), (8, -2), (-7.6, -1)], 1.4, False, .14); s.shape(brass, [(-1, -8), (4, -8), (4, -1), (-1, -1)], 1.2)
    s.leg("n", ink, .05); s.free().shape(coat, [(72, 86), (92, 84), (112, 88), (113, 98), (100, 101), (88, 102), (92, 116), (84, 112), (80, 122), (70, 112), (68, 98)], 4, True, .06); s.folds([(78, 92), (106, 93)], [(78, 98), (80, 114)], [(84, 98), (88, 110)]); s.border("ffd878", "8a5a24", "low"); s.cuff("nl", 1, .24, .88, 4.6, pale, "ffd878"); [s.bone("nl", 1).line([(-4, t), (4, t + .04)], c="4a6379") for t in (.38, .52, .66, .78)]; s.boot("n", ink, CY, -14, heel=True)
    s.neck(ink); dispatch_head(s, 3); s.torso().shape(coat, [(-12, -28), (-9, -37), (0, -33), (8, -38), (14, -30), (8, -25), (2, -21), (-5, -24)], 3, True, .1); s.folds([(-7, -31), (1, -26), (9, -31)]); s.border("ffd878", "8a5a24", "low"); s.gem(2, -23, CY, True)
    s.arm("n", coat, .06, 1.05); s.cuff("na", 1, .0, .52, 4.8, coat, "ffd878", 1.2, .08); s.cuff("na", 1, .54, .84, 3.4, pale, "829fae"); s.fist("n", ink, .12)
    s.free(); s.limb(brass, [(84 + cos(a) * 5, 91 + sin(a) * 5, .9) for a in [i * pi / 4 for i in range(9)]], .06, 1); [(s.line([(x, 95), (x + d, 95 + l)], c="ffd878"), s.line([(x + 1, 95), (x + d + 1, 95 + l)], c="8a5a24"), s.px([(x + d + 2, 94 + l), (x + d + 2, 92 + l)], "ffd878")) for x, d, l in ((80, -2, 9), (84, 0, 12), (88, 2, 8))]; return s
