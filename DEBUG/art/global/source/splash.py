"""Splash art for the runner menu: concepts only, not used by the game.
Rebuild: py DEBUG/art/global/source/splash.py [name ...]
"""
import sys
from illustrate import *
from artkit import PREVIEWS

OUT = PREVIEWS.parents[2] / "NECESSARY/WIP/splash"
SUIT = ("04040c", "080a18", "0e1228", "171d3e", "242e5c", "3b4a86", "7f92cc")
THIGH_L = ((0, 15), (.12, 21), (.3, 24), (.7, 18), (.95, 13.5), (1.08, 13), (1.35, 15), (1.7, 9.5), (2, 7)); THIGH_R = ((0, 15), (.12, 20.5), (.35, 23), (.7, 17), (.95, 13), (1.1, 12), (1.32, 14), (1.65, 9), (2, 7))
ARM_L = ((0, 12), (.2, 12.4), (.5, 10), (.95, 7.8), (1.25, 9), (1.7, 6.4), (2, 5)); ARM_R = ((0, 11), (.3, 11), (.6, 9), (.95, 7.4), (1.25, 8.4), (1.7, 6), (2, 5))


def hush():
    """Entangled: two states of one person, and a hand on each of them."""
    CLOAK = ("0b0820", "150f38", "231855", "38267c", "553bab", "7d5fd8", "b49cff"); LINING = ("2b0a36", "57124f", "8f1f74", "cc3b98", "f069bb", "ffb0de")
    VIOLET = ("2a1a68", "5b3cc0", "9d7dff", "efe6ff"); CYAN = ("0c4a66", "1c93b4", "62e4f2", "e8ffff"); rng = random.Random(8)

    # Behind: the two states tear away from each other.
    back = Painting()
    back.ink_sweep([(250, 498), (110, 486), (34, 386), (38, 250), (104, 140), (206, 74)], 78, ("05040f", "0a0719", "160e38", "3a2585", "8d6cf0"), 3)
    back.ink_sweep([(210, 40), (330, 38), (420, 130), (432, 262), (374, 384), (258, 452)], 66, ("05040f", "080a1c", "0d1c3c", "17628a", "62e4f2"), 5)
    back.ink_sweep([(120, 60), (62, 122), (44, 208), (62, 282)], 26, ("160e38", "3a2585", "7c5ce0"), 9, .8)
    back.ink_sweep([(352, 478), (420, 420), (446, 340), (440, 262)], 24, ("0d1c3c", "17628a", "4cc6da"), 12, .8)
    burst = Painting(); floor = Painting()
    for rx, ry, c, w in ((196, 34, "38267c", 3), (182, 30, "7d5fd8", 2), (128, 20, "553bab", 2)):
        for k in range(120):
            if (k * 7) % 23 > 4: a0, a1 = k * pi / 60, (k + 1) * pi / 60; floor.d.line([((216 + cos(q) * rx) * SS, (494 + sin(q) * ry) * SS) for q in (a0, a1)], fill=rgb("62e4f2" if cos(a0) > .35 and w == 2 else c) + (255,), width=w * SS // 2)
    for foot in (158, 292):
        for k in range(9):
            a = rng.uniform(0, 2 * pi); x, y = foot, 498 if foot < 200 else 486
            for _ in range(4): nx, ny = x + cos(a) * rng.uniform(8, 20), y + sin(a) * rng.uniform(2, 5); floor.d.line([(x * SS, y * SS), (nx * SS, ny * SS)], fill=rgb("b49cff" if foot < 200 else "62e4f2") + (255,), width=SS); x, y = nx, ny; a += rng.uniform(-.7, .7)
    for x in (54, 82, 116, 214, 238, 338, 366, 398): floor.shard(x, 482 - rng.uniform(0, 16) + abs(x - 216) * -.05, -90 + (x - 216) * .16, rng.uniform(26, 62), rng.uniform(6, 12), VIOLET if x < 220 else CYAN)
    for cx, cy, tones, angles in ((104, 236, VIOLET, range(100, 270, 15)), (354, 150, CYAN, range(-96, 70, 14))):
        for k, a in enumerate(angles):
            r = rng.uniform(26, 74); burst.shard(cx + cos(radians(a)) * r, cy + sin(radians(a)) * r, a + rng.uniform(-9, 9), rng.uniform(26, 74), rng.uniform(5, 12), tones)

    # The runner.
    s = Painting()
    hem = lambda u: 1 - .10 * abs(((u * 7.3) % 1) * 2 - 1) - .05 * sin(u * 31) ** 2
    # Cloak behind, torn open by the force of it.
    s.cloth([(196, 116), (150, 160), (110, 250), (74, 350), (44, 446)], [(214, 116), (208, 200), (200, 300), (190, 390), (182, 462)], LINING, 6, .30, -.12, hem, bow=.05, seed=4)
    s.cloth([(216, 116), (232, 200), (248, 300), (268, 390), (306, 470)], [(236, 112), (286, 158), (330, 246), (366, 330), (424, 386)], LINING, 6, .30, -.16, hem, bow=-.05, seed=7)
    # Far arm lifts one state.
    far = [(256, 138), (298, 174), (338, 134)]
    s.limb(far, ARM_L, ARM_R, SUIT, 0, 2, -.02, .3)
    # Body: the hips are drawn first, so that each leg grows out of them.
    body = s.blob([(200, 116), (226, 116), (250, 123), (264, 134), (260, 156), (248, 180), (237, 202), (241, 224), (250, 246), (244, 268), (212, 276), (178, 268), (172, 246), (180, 224), (185, 202), (175, 180), (163, 156), (160, 136), (175, 123)], SUIT, 14, .02, edge=.9)
    def boot(knee, ankle, foot, heel, bias):
        """Tall boot with a plated shin."""
        m = s.blob(foot, SUIT, 7, bias + .04); f = np.array(foot, float); toe = f[np.argmax(f[:, 1] + abs(f[:, 0] - ankle[0]) * .8)]; a = np.array(ankle, float)
        for q in (.42, .62): c = a + (toe - a) * q; s.stroke([tuple(c + (-17, -3)), tuple(c + (0, 3)), tuple(c + (17, -4))], 3.4, "231855", clip=m); s.stroke([tuple(c + (-17, -5)), tuple(c + (0, 1)), tuple(c + (17, -6))], 1.3, "9a7bff", clip=m)
        s.stroke([tuple(a + (toe - a) * .74 + (-14, 2)), tuple(a + (toe - a) * .74 + (0, -4)), tuple(a + (toe - a) * .74 + (15, 1))], 1.8, "04040c", clip=m); s.stroke([tuple(a + (toe - a) * .8 + (-5, 0)), tuple(a + (toe - a) * .9 + (6, -1))], 2.4, "7f92cc", taper=(.2, .2), clip=m)
        s.stroke(heel, 3.4, "9a7bff", taper=(.6, .4)); s.stroke(heel, 1.4, "efe6ff", taper=(.4, .2))
        s.limb([knee, ((knee[0] * 1.02 + ankle[0]) / 2.01, (knee[1] + ankle[1]) / 2), ankle], ((0, 16), (.5, 17.4), (1.1, 15), (1.7, 11), (2, 11.4)), ((0, 15.4), (.5, 16.4), (1.1, 14), (1.7, 10.6), (2, 11)), SUIT, .16, 2, bias + .03, .36, edge=1.1)
        k = np.array(knee, float); d = np.array(ankle, float) - k; n = np.array([-d[1], d[0]]) / hypot(*d); at = lambda u, v: tuple(k + d * u + n * v)
        s.blob([at(-.10, -11), at(-.15, 0), at(-.10, 11), at(.10, 12), at(.22, 4), at(.62, 2), at(.80, 0), at(.62, -3), at(.22, -5), at(.10, -12)], CLOAK, 5, bias + .06, smooth=False)
        s.stroke([at(-.02, -8), at(.05, 0), at(-.02, 8)], 1.8, "f069bb"); s.stroke([at(.2, -.5), at(.68, -.5)], 1.6, "b49cff", taper=(.2, .1))
        for u in (.42, .60, .78): s.stroke([at(u, -15.5 + u * 4), at(u + .03, 0), at(u, 15 - u * 4)], 1.7, "04040c", taper=(.6, .6)); s.stroke([at(u - .018, 5), at(u - .02, 14.6 - u * 4)], 1.2, "3b4a86")
    s.limb([(231, 246), (258, 344), (276, 446)], THIGH_L, THIGH_R, SUIT, 0, 1.3, -.05, .34)
    boot((258, 344), (276, 446), [(265, 438), (287, 438), (292, 456), (308, 468), (318, 480), (316, 488), (290, 488), (268, 482), (264, 462)], [(267, 485), (290, 490), (317, 489)], -.05)
    s.limb([(194, 248), (176, 348), (160, 456)], THIGH_L, THIGH_R, SUIT, 0, 1.3, .03, .36)
    boot((176, 348), (160, 456), [(148, 448), (171, 448), (174, 466), (176, 486), (172, 504), (158, 509), (142, 505), (138, 490), (144, 468)], [(139, 503), (156, 511), (174, 505)], .03)
    for pts in ([(180, 262), (196, 274), (209, 292)], [(246, 262), (232, 274), (217, 290)]): s.stroke(pts, 2, "04040c", taper=(.1, .1))
    for pts in ([(168, 292), (190, 302), (204, 301)], [(228, 300), (248, 303), (262, 296)]): s.stroke(pts, 5, "110d2a", taper=(.8, .8)); s.stroke([(x, y - 2) for x, y in pts], 1.3, "7d5fd8", taper=(.8, .8))  # Thigh straps
    for pts, w, c in (([(214, 134), (216, 172), (214, 206), (213, 262)], 1.6, "04040c"), ([(174, 160), (192, 175), (213, 174)], 2, "04040c"), ([(254, 158), (238, 174), (216, 174)], 2, "04040c"), ([(188, 196), (195, 222), (205, 252)], 1.4, "04040c"), ([(238, 196), (232, 224), (222, 252)], 1.4, "04040c"), ([(200, 188), (213, 191), (228, 188)], 1.2, "04040c"), ([(201, 205), (213, 208), (226, 205)], 1.2, "04040c"), ([(178, 153), (190, 143), (206, 146)], 2.4, "5a6db0"), ([(226, 144), (242, 139), (253, 145)], 3.2, "7f92cc"), ([(240, 184), (234, 202), (240, 222)], 1.8, "5a6db0"), ([(204, 180), (208, 184), (206, 200)], 1.4, "3b4a86"), ([(222, 180), (225, 188), (223, 200)], 1.4, "3b4a86")): s.stroke(pts, w, c, taper=(.1, .1), clip=body)
    # A crack of light where the scanner stopped: the half that never came back.
    crack = [(224, 126), (214, 148), (221, 160), (208, 184), (217, 197), (210, 218), (216, 232), (211, 262)]
    for w, c in ((6, "57124f"), (3.4, "cc3b98"), (1.5, "ffe4f4")):
        for p, q in zip(crack, crack[1:]): s.stroke([p, q], w, c, taper=(.8, .7), clip=body)
    for p, q in (((214, 148), (203, 153)), ((208, 184), (197, 188)), ((221, 160), (231, 165)), ((217, 197), (226, 203))): s.stroke([p, q], 1.8, "f069bb", taper=(1, .1), clip=body)
    # Harness and belt.
    s.stroke([(174, 218), (206, 230), (246, 216)], 6, "110d2a", clip=body); s.stroke([(174, 215), (206, 227), (246, 213)], 1.4, "7d5fd8", clip=body); s.blob([(205, 222), (214, 219), (222, 223), (220, 234), (212, 237), (205, 232)], LINING, 3, .1)
    wrap = lambda joints: s.limb(joints, [(t, w + 1.4) for t, w in ARM_L], [(t, w + 1.4) for t, w in ARM_R], LINING, 1.42, 1.98, -.04, 0, wrap=26)
    wrap(far)
    # Hands, fingers wide.
    s.blob([(332, 140), (331, 129), (338, 116), (350, 112), (357, 119), (354, 131), (344, 142)], LINING, 5, .0)
    for base, a, b, w in (((353, 128), 12, (10, 8, 6), 2.9), ((356, 122), -16, (12, 10, 7), 3.1), ((352, 116), -42, (13, 10, 8), 3.1), ((345, 114), -68, (11, 9, 7), 2.8)): s.finger(base, a, b, (w, w * .92, w * .8, w * .55), LINING, .06, -11)
    s.finger((335, 122), -112, (9, 8), (3.3, 2.9, 1.9), LINING, .06, 18)
    # Cloak in front: short over the shoulders, long at the sides.
    s.cloth([(196, 112), (150, 128), (104, 196), (62, 284), (14, 356)], [(210, 124), (174, 152), (152, 232), (126, 330), (92, 440)], CLOAK, 4, .34, .02, hem, bow=.06, seed=11)
    s.cloth([(218, 124), (254, 152), (276, 228), (300, 304), (346, 384)], [(232, 110), (276, 126), (318, 190), (362, 256), (428, 300)], CLOAK, 4, .34, .06, hem, bow=-.06, seed=15)
    s.stroke([(211, 125), (175, 152), (153, 232), (127, 330), (94, 434)], 2, "b49cff", taper=(.2, 0)); s.stroke([(218, 125), (254, 153), (276, 228), (300, 304), (344, 380)], 2, "b49cff", taper=(.2, 0))
    # Near arm presses the other state down.
    near = [(166, 138), (134, 188), (106, 226)]
    s.limb(near, ARM_L, ARM_R, SUIT, 0, 2, .03, .34)
    wrap(near)
    s.blob([(110, 217), (115, 226), (109, 240), (99, 250), (90, 246), (90, 236), (99, 222)], LINING, 5, .0)
    for base, a, b, w in (((92, 238), 168, (10, 8, 6), 3.0), ((91, 243), 146, (12, 10, 8), 3.2), ((96, 248), 124, (13, 11, 8), 3.2), ((102, 248), 100, (11, 9, 7), 2.9)): s.finger(base, a, b, (w, w * .92, w * .8, w * .55), LINING, .04, -9)
    s.finger((111, 236), 62, (9, 8), (3.4, 3, 2), LINING, .06, 16)
    s.blob([(156, 133), (178, 114), (213, 108), (246, 112), (268, 130), (256, 142), (232, 137), (214, 149), (196, 139), (170, 146)], CLOAK, 9, .04)
    for pts in ([(184, 128), (199, 124), (212, 138)], [(246, 126), (230, 123), (216, 137)], [(194, 116), (206, 122), (213, 130)]): s.stroke(pts, 1.7, "150f38", taper=(.1, .1))
    s.blob([(208, 128), (214, 121), (220, 128), (214, 139)], LINING, 3, .22, smooth=False); s.stroke([(214, 125), (214, 134)], 1.4, "ffffff")
    # The hood, head lowered, and nobody in it.
    s.blob([(170.0, 46.0), (188.3, 47.6), (208.2, 44.3), (229.8, 50.9), (243.1, 69.2), (243.9, 90.8), (236.4, 109.0), (221.5, 121.5), (206.5, 120.7), (192.4, 110.7), (184.9, 92.4), (184.9, 72.5), (180.0, 57.6)], CLOAK, 12, .02)
    v = s.blob([(213.2, 64.2), (226.4, 65.9), (235.6, 75.8), (237.2, 90.8), (232.3, 104.9), (221.5, 114.8), (210.7, 112.4), (203.2, 100.7), (200.7, 85.8), (204.0, 71.7)], ("010106", "03030c", "060616", "090a1f", "0d0f2b", "131638"), 9, -.12)
    s.stroke([(204.0, 70.9), (214.0, 62.6), (228.1, 65.1), (237.2, 75.8), (238.9, 92.4)], 2.4, "9a7bff", taper=(.1, .1)); s.stroke([(202.4, 74.2), (199.9, 87.5), (203.2, 102.4), (210.7, 114.0)], 2.4, "0b0820", taper=(.1, .1))
    for pts in ([(178.3, 49.3), (194.9, 55.9), (207.4, 64.2)], [(186.6, 72.5), (193.2, 82.5), (198.2, 97.4)], [(189.9, 62.6), (198.2, 70.9), (201.6, 80.8)], [(193.2, 107.4), (201.6, 112.4), (209.8, 117.3)]): s.stroke(pts, 2, "150f38", taper=(.05, .1))
    for pts in ([(188.3, 49.3), (209.0, 46.8), (228.9, 54.3), (240.6, 69.2)], [(183.3, 57.6), (194.9, 60.9), (204.9, 67.5)]): s.stroke(pts, 1.6, "b49cff", taper=(.1, .1))
    # The breakline: one stroke, interrupted.
    for w, c in ((5, "57124f"), (2.8, "f069bb"), (1.3, "ffffff")): s.stroke([(232, 70), (225.6, 84)], w, c, taper=(.5, .9), clip=v); s.stroke([(222.4, 91), (216, 105)], w, c, taper=(.9, .3), clip=v)
    figure = s.im

    # The other state: the same person, turned away, arriving in pieces.
    a = np.array(figure.transpose(Image.FLIP_LEFT_RIGHT)); lit = a[..., :3].mean(2) / 255; ghost = np.zeros_like(a); yy, xx = np.mgrid[0:H * SS, 0:W * SS]; cell = 4 * SS
    noise = np.random.RandomState(5).rand(H // 4 + 1, W // 4 + 1)[yy // cell, xx // cell]; ghost[..., :3] = (np.array(rgb("0a2b45")) + (np.array(rgb("8ff4ff")) - np.array(rgb("0a2b45"))) * np.clip(lit * 1.9, 0, 1)[..., None]).astype(np.uint8)
    ghost[..., 3] = (a[..., 3] > 0) * (noise > .12 + .55 * np.clip((yy / SS - 250) / 260, 0, 1)) * 150; twin = layer(); twin.paste(Image.fromarray(ghost), (66 * SS, -14 * SS))

    # In front: the thread between the two, and what it is tied to.
    f = Painting(); t = np.linspace(0, 2 * pi, 200); A, B = np.array([92, 274.]), np.array([372, 78.]); mid, axis = (A + B) / 2, (B - A) / 2; side = np.array([-axis[1], axis[0]]) / hypot(*axis)
    for wide, twist, c1, c2 in ((92, 0, "62e4f2", "c86bff"), (74, .5, "3aa6cf", "8d5cf0")):
        loop = np.array([mid + axis * cos(q) * 1.02 + side * wide * sin(2 * q + twist) * .55 for q in t]); front = []
        for i in range(199):
            q = t[i]; col = c1 if cos(q) > 0 else c2; w = 1.1 + 1.1 * (sin(q + twist) > 0); (f if sin(q + twist) > -.2 else back).d.line([tuple(loop[i] * SS), tuple(loop[i + 1] * SS)], fill=rgb(col) + (255,), width=round(w * SS))
    for (x, y), tones in ((A, VIOLET), (B, CYAN)):
        for r, c in ((17, tones[0]), (13, tones[1]), (8.5, tones[2]), (4.5, "ffffff")): f.d.ellipse([(x - r) * SS, (y - r) * SS, (x + r) * SS, (y + r) * SS], fill=rgb(c) + (255,))
        f.flare(x, y, 58, tones[2], 8, .5, .035)
    for _ in range(26):
        q = rng.random(); x, y = lerp(A, B, q) + side * rng.uniform(-190, 190); tones = VIOLET if q < .5 else CYAN
        if hypot(x - 212, (y - 190) * .7) > 88: f.shard(x, y, rng.uniform(0, 360), rng.uniform(8, 30), rng.uniform(3, 7), tones)
    for _ in range(150):  # The hem comes apart into pixels
        q = rng.random() ** .7; left = rng.random() < .6; x = (rng.uniform(20, 170) if left else rng.uniform(290, 430)) + rng.gauss(0, 10); y = (380 if left else 330) + q * 130 + rng.gauss(0, 14); z = rng.choice([1, 2, 2, 3, 4])
        f.d.rectangle([int(x) * SS, int(y) * SS, (int(x) + z) * SS - 1, (int(y) + z) * SS - 1], fill=rgb(rng.choice(["7d5fd8", "b49cff", "f069bb", "553bab"] if left else ["62e4f2", "7d5fd8", "1c93b4", "f069bb"])) + (255,))
    for x, y, r, c in ((60, 128, 20, "b49cff"), (408, 214, 24, "62e4f2"), (150, 58, 13, "ffb0de"), (300, 452, 16, "b49cff"), (404, 60, 12, "e8ffff")): f.flare(x, y, r, c, 4, 0, .06)

    out = layer()
    haze = Painting(); haze.d.ellipse([90 * SS, 60 * SS, 360 * SS, 420 * SS], fill=rgb("4a2fae") + (255,)); out.alpha_composite(glow(haze.im, 34, "5a36d0", .8))
    out.alpha_composite(glow(burst.im, 9, None, .9)); out.alpha_composite(back.im); out.alpha_composite(glow(floor.im, 5, None, .9)); out.alpha_composite(floor.im); out.alpha_composite(burst.im); out.alpha_composite(twin); out.alpha_composite(glow(figure, 5, "9a7bff", .9)); out.alpha_composite(figure); out.alpha_composite(glow(f.im, 5, None, .9)); out.alpha_composite(f.im)
    return out


CAST = {"hush": hush}
if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    for name in sys.argv[1:] or CAST: cut, shown = finish(CAST[name]()); cut.save(OUT / f"{name}-cutout.png"); shown.save(OUT / f"{name}.png")
