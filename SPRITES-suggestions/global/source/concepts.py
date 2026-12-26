"""New looks for the crew: three each, to choose between. Not used by the game.

1 is the character as they are, sharpened. 2 is another idea of them. 3 goes furthest.
Nobody has a face, and everyone keeps the broken line.
Rebuild: py SPRITES-suggestions/global/source/concepts.py [name ...]
"""
from math import cos, pi, radians, sin
from pathlib import Path
import random, sys
from PIL import Image
from figure import Fig, W, H, GROUND, INK, STEEL, GOLD, rgb, shade

OUT = Path(__file__).resolve().parents[1] / "bigart/crew-concepts"
NUMBERS = {1: ("010", "110", "010", "010", "111"), 2: ("111", "001", "111", "100", "111"), 3: ("111", "001", "011", "001", "111")}


# --- Vesper, the carrier ------------------------------------------------------

BONE = ("3f3a56", "7c748c", "bcb3b6", "ebe3d8", "ffffff"); RED = ("4a0e2a", "8f1a38", "dc3444", "ff6a5c", "ffb09c"); GLASS = ("03050d", "0a1226", "172548", "31508a", "6fa0dc")

def vesper_head(s, bone, glass, red, crest=0):
    s.head()
    if crest == 1:  # Swept like a bird's
        s.shape(bone, [(16, 6), (4, 1), (-9, 1), (2, 6), (-6, 9), (6, 12), (0, 16), (12, 18)], 3); s.folds([(-4, 2), (10, 6)], [(-2, 9), (12, 10)])
    s.shape(bone, [(3.5, 12), (12, 5.5), (22, 1.5), (31, 3), (36, 9), (36, 20), (32, 28), (24, 31), (16, 28), (11.5, 20)] if crest != 2 else [(9, 13), (13, 5), (22, 1.5), (31, 3), (36, 9), (36, 20), (32, 28), (24, 31), (16, 28), (11, 21)], 9, True)
    s.shape(glass, [(20, 8), (33, 7), (39, 13), (39.6, 18), (36, 25), (31, 30), (24, 28.6), (19.4, 20)] if crest != 1 else [(20, 8), (33, 7), (40, 13), (46, 20), (37, 25), (31, 30), (24, 28.6), (19.4, 20)], 4, False, .04)
    s.line([(20, 8), (33, 7), (39, 13)], c="5a5470"); s.line([(6, 12), (16, 7), (27, 4)], c="ffffff"); s.folds([(8, 15), (17, 12)], [(17, 9), (16, 26)]); s.line([(9, 17), (15, 17)], c="ff6a5c", under="8f1a38"); s.px([(23, 12), (24, 12)], "6fa0dc")
    s.line([(35, 9), (32, 15)], [(36.4, 9), (33.4, 15)], c="b8ffff"); s.line([(30, 19), (27, 26)], [(31.4, 19), (28.4, 26)], c="3ef4f2")

def packet(s, x, y, steel, w=9, h=8):
    s.shape(steel, [(x - w, y - h + 1), (x + w, y - h), (x + w, y + h - 1), (x - w, y + h)], 2); s.border("ecf2fa", "64728e", "top"); s.line([(x - w + 1, y - h + 4), (x + w - 1, y - h + 3)], c="36415c"); s.line([(x - w + 1, y + h - 3), (x + w - 1, y + h - 4)], c="36415c")
    for i in (-4, 0, 4): s.line([(x + i, y - 2), (x + i, y + 3)], c="3ef4f2"); s.line([(x + i + 1, y - 2), (x + i + 1, y + 3)], c="d8ffff")
    s.px([(x - w + 2, y - h + 2), (x - w + 3, y - h + 2)], "dc3444")

def vesper_1():
    """Runner's crouch: the packet held back, everything else going forward."""
    s = Fig((80, 91), 30, 4, ((64, 72), (52, 86)), ((120, 78), (131, 62)), ((58, 105), (36, 131)), ((112, 100), (116, 135))); ink = s.material(*INK); bone = s.material(*BONE); red = s.material(*RED); glass = s.material(*GLASS); steel = s.material(*STEEL); gold = s.material(*GOLD)
    s.free(); s.strip(red, [(92, 62), (74, 50), (56, 58), (36, 44), (18, 52), (3, 40)], 7, .06); s.strip(red, [(90, 66), (72, 62), (54, 72), (34, 62), (14, 72)], 6, -.1)
    s.arm("f", bone); s.cuff("fa", 1, .3, .85, 3.4, ink, "dc3444"); s.bands("fa", 0, (.55, .7), 4, "dc3444"); s.hand("f", ink, -40, 16, 1.05)
    s.leg("f", ink); s.cuff("fl", 1, .12, .8, 4.4, bone, "dc3444", -.4); s.bone("fl", 1).line([(1, .2), (2, .7)], c="3ef4f2"); s.cuff("fl", 0, .55, .72, 5.6, red); s.boot("f", bone, "ff6a5c")
    s.torso().shape(bone, [(1, -3), (10, -2), (13, 14), (8, 27), (4, 17)], 3, False, -.12); s.border("dc3444", "8f1a38", "low")
    s.leg("n", ink); s.bone("nl", 0).line([(3.4, .1), (4.4, .5), (2, .95)], c="33406c"); s.cuff("nl", 0, .42, .5, 6.2, red); s.cuff("nl", 0, .56, .62, 5.8, red); s.cuff("nl", 1, .08, .82, 4.8, bone, "dc3444", -.6); s.bone("nl", 1).shape(bone, [(-3, -.12), (5, -.16), (6, .1), (1, .2), (-4, .1)], 2.4, False, .12); s.line([(2, .24), (2.4, .7)], c="3ef4f2"); s.line([(-4, .45), (4, .5)], c="7c748c"); s.boot("n", bone, "ff6a5c", 24)
    s.body(ink); s.torso(); s.line([(-5, -10), (5, -9)], [(-5, -6), (6, -5)], c="33406c")
    s.shape(bone, [(-9.6, -29), (-6, -34), (8, -34), (11.4, -29), (9, -20), (6.4, -14), (-1, -11), (-7, -14), (-9, -22)], 5, True, -.02); s.folds([(2, -30), (1, -13)], [(-6, -26), (-4, -17)], [(8, -26), (5, -18)]); s.border("dc3444", "8f1a38", "low"); s.line([(3, -31), (2, -14)], c="8f1a38"); s.px([(5, -26), (6, -26), (5, -25)], "dc3444")
    s.shape(ink, [(-8, -2), (8, -3), (8, 2), (-8, 3)], 1.6, False, .14); s.shape(gold, [(0, -3), (4, -3), (4, 2), (0, 2)], 1.2); s.shape(steel, [(5, -1), (9, -1), (9, 5), (5, 5)], 1.4)
    s.shape(bone, [(-7, 1), (3, 2), (2, 12), (-5, 25), (-10, 32), (-13, 20), (-11, 8)], 3); s.pattern("stripes", "dc3444"); s.border("fff6cf", "7c748c", "low"); s.folds([(-5, 5), (-9, 26)])
    for t in (0, 1): s.line([(9, -29 + t), (-7, -3 + t)], c=("33406c", "10152a")[t])
    s.neck(ink); vesper_head(s, bone, glass, red); s.torso(); s.shape(red, [(-7, -34), (-2, -38), (7, -37), (10, -33), (5, -29), (-4, -30)], 3, True, .04); s.folds([(-5, -33), (4, -33), (9, -34)]); s.line([(-5, -36), (6, -36)], c="ffb09c")
    s.free(); s.on(lambda p: (46 + (p[0] - 46) * .92 - (p[1] - 92) * -.38, 92 + (p[0] - 46) * -.38 + (p[1] - 92) * .92)); packet(s, 46, 93, steel)
    s.arm("n", bone, .05); s.bone("na", 0).shape(bone, [(-6, -.12), (5, -.1), (5.6, .42), (0, .56), (-6, .4)], 3, False, .06); s.border("dc3444", "8f1a38", "low"); s.px([(0, .1), (1, .1), (0, .2), (1, .2)], "dc3444"); s.cuff("na", 1, .25, .85, 3.6, ink, "dc3444"); s.fist("n", ink)
    s.free().streak([(4, 92), (26, 92)], "8fa0b8", False); s.streak([(0, 112), (18, 112)], "8fa0b8", False); s.streak([(8, 126), (22, 126)], "7a889e", False)
    return s

def vesper_2():
    """The Night Post: a swallow's head, half a cape, and every letter that was never delivered."""
    s = Fig((84, 84), -3, 2, ((58, 66), (62, 82)), ((114, 62), (124, 52)), ((77, 111), (70, 135)), ((98, 109), (106, 135))); ink = s.material(*INK); bone = s.material(*BONE); red = s.material(*RED); glass = s.material(*GLASS); steel = s.material(*STEEL); gold = s.material(*GOLD); hide = s.material("26141a", "4e2a26", "84503a", "b98558", "e4bd8a"); paper = s.material("8a7a70", "c4b49c", "f0e4c8", "fffaf0")
    s.free().strip(red, [(126, 10), (112, 6), (100, 14), (86, 6), (72, 12)], 8, .02); s.strip(red, [(126, 16), (114, 15), (104, 24), (94, 18)], 5, -.12)
    s.shape(red, [(74, 50), (90, 52), (92, 90), (86, 122), (76, 114), (68, 128), (60, 114), (50, 120), (58, 86)], 4, True, -.16); s.folds([(74, 60), (66, 118)], [(82, 60), (82, 116)], [(66, 80), (56, 114)])
    s.arm("f", ink); s.cuff("fa", 0, .1, .6, 4.4, bone, "dc3444"); s.cuff("fa", 1, .15, .8, 3.4, red, "ffd878")
    s.free().limb(steel, [(126, 140, 1.2), (124, 52, 1.2), (122, 6, 1.2)], .05); s.shape(gold, [(119, 6), (122, -2), (125, 6), (123, 11), (121, 11)], 1.6); [s.shape(gold, [(120 + d, y), (125 + d, y), (125 + d, y + 2.4), (120 + d, y + 2.4)], 1) for y, d in ((22, 0), (64, 1), (96, 1.6), (130, 2.6))]; s.fist("f", ink)
    s.leg("f", ink); s.cuff("fl", 1, .02, .85, 4.4, red, "ffd878", .2); s.bone("fl", 1).line([(0, .1), (0, .8)], c="ffd878", gap=3); s.boot("f", ink, "ffd878", heel=True)
    s.leg("n", ink); s.cuff("nl", 1, -.04, .86, 4.8, red, "ffd878", .2); s.bone("nl", 1).line([(1, .1), (1, .8)], c="ffd878", gap=3); s.shape(gold, [(-3, -.1), (4, -.12), (5, .08), (0, .18), (-4, .06)], 1.8); s.boot("n", ink, "ffd878", heel=True)
    s.body(ink); s.torso(); s.shape(bone, [(-9, -30), (-6, -34), (8, -34), (11, -29), (8.6, -20), (6.4, -10), (7, -1), (-7, -1), (-5.6, -10), (-8, -20)], 4, True); s.folds([(-5, -26), (-3, -12)], [(7, -24), (5, -12)]); s.line([(2, -33), (1.6, -1)], c="7c748c"); s.line([(3, -33), (2.6, -1)], c="ffffff"); [s.gem(5, y, "ffd878") or s.line([(-1, y), (4, y)], c="8a5a24") for y in (-26, -20, -14, -8)]
    s.shape(bone, [(1, 0), (9, 0), (13, 18), (15, 34), (9, 31), (5, 20)], 3, False, -.06); s.border("dc3444", "8f1a38", "low"); s.shape(bone, [(-7, 0), (1, 0), (0, 16), (-4, 30), (-10, 34), (-10, 16)], 3); s.border("dc3444", "8f1a38", "low"); s.folds([(-5, 3), (-8, 28)], [(6, 4), (11, 28)]); s.line([(-9, 25), (-2, 23)], [(9, 24), (14, 26)], c="dc3444")
    s.shape(ink, [(-8, -4), (8, -4), (8.4, 1), (-8.4, 1)], 1.4, False, .14); s.shape(gold, [(-1, -5), (4, -5), (4, 2), (-1, 2)], 1.2); s.px([(1, -2), (2, -2)], "8f1a38")
    for i, (x, l) in enumerate(((6, 11), (9, 15), (12, 10))): s.line([(x, 1), (x + 1, 4 + i)], c="8a5a24"); s.shape(paper, [(x - 1, 4 + i), (x + 3, 4 + i), (x + 4, 4 + i + l * .7), (x, 5 + i + l * .7)], 1, False); s.px([(x + 1, 6 + i)], "dc3444")
    for t in (0, 1): s.line([(8, -30 + t), (-9, 0 + t)], c=("84503a", "4e2a26")[t])
    s.shape(hide, [(-19, -3), (-5, -4), (-4, 11), (-18, 12)], 3); s.shape(hide, [(-20, -4), (-4, -5), (-4.6, 3), (-12, 6), (-19, 4)], 2, False, .1); s.border("ffd878", "84503a", "low"); s.gem(-12, 4, "dc3444", True); s.shape(paper, [(-17, -8), (-10, -9), (-9, -4), (-16, -3.4)], 1, False)
    s.neck(ink); vesper_head(s, bone, glass, red, 1)
    s.arm("n", ink, .04); s.cuff("na", 1, .1, .8, 3.8, red, "ffd878")
    s.free().shape(bone, [(80, 44), (70, 45), (58, 54), (50, 72), (44, 94), (52, 90), (57, 98), (64, 88), (72, 92), (78, 72), (84, 58)], 5, True, .04); s.folds([(72, 50), (56, 88)], [(78, 52), (68, 86)], [(64, 54), (50, 86)]); s.border("dc3444", "8f1a38", "low"); s.line([(47, 87), (54, 84), (59, 91), (66, 82), (74, 85)], c="dc3444"); s.line([(49, 82), (56, 79), (61, 86), (67, 77), (76, 79)], c="7c748c"); s.torso(); s.shape(red, [(-9, -33), (-3, -38), (7, -38), (11, -33), (4, -28), (-5, -29)], 3, True, .04); s.folds([(-6, -32), (3, -32), (9, -34)]); s.gem(-7, -29, "ffd878", True)
    return s

def vesper_3():
    """The Red Line: the relay ribbon has stopped being something they wear."""
    s = Fig((78, 101), 34, -14, ((50, 74), (30, 62)), ((112, 104), (117, 134)), ((52, 111), (32, 134)), ((108, 94), (100, 135))); black = s.material("06070f", "0e1122", "1c2138", "343c60", "66719c"); bone = s.material(*BONE); red = s.material(*RED); glass = s.material(*GLASS); steel = s.material(*STEEL)
    s.free(); s.strip(red, [(30, 62), (18, 50), (30, 38), (48, 40), (56, 26), (44, 12), (26, 14)], 7, .08); s.strip(red, [(92, 66), (70, 52), (62, 34), (74, 20), (68, 4)], 6, -.04); s.strip(red, [(70, 100), (48, 98), (30, 106), (14, 98), (2, 108)], 7, -.06)
    s.leg("f", black); s.cuff("fl", 0, .2, .6, 5.8, bone, "dc3444"); s.cuff("fl", 1, .05, .75, 4.4, bone, "dc3444", -.5); s.boot("f", black, "ff6a5c")
    s.arm("f", black); [s.cuff("fa", 1, t, t + .1, 3.4, red) for t in (.1, .3, .5, .7)]; s.cuff("fa", 0, .1, .6, 4.4, bone, "7c748c"); s.hand("f", black, 78, 22, 1.)
    s.leg("n", black); [s.cuff("nl", 0, t, t + .09, 6.4 - t * 2, red) for t in (.3, .5, .7)]; s.cuff("nl", 1, .0, .3, 4.8, bone, "dc3444"); [s.cuff("nl", 1, t, t + .1, 4.2 - t, red) for t in (.45, .65)]; s.bone("nl", 0).shape(bone, [(1, .02), (7, .05), (7, .4), (4, .5), (1, .3)], 2); s.line([(4, .1), (5, .38)], c="3ef4f2"); s.boot("n", black, "ff6a5c", 34)
    s.body(black); s.torso(); s.shape(bone, [(-9, -29), (-5, -34), (0, -33), (-1, -24), (-5, -18), (-8, -22)], 3); s.shape(bone, [(3, -33), (8, -34), (11.4, -29), (9, -21), (4, -17), (2, -25)], 3, False, -.05); s.line([(1.5, -31), (.6, -12)], c="ff6a5c"); s.line([(2.5, -31), (1.6, -12)], c="8f1a38"); s.gem(1, -24, "3ef4f2", True); s.shape(bone, [(-6, -13), (6, -13), (5, -8), (0, -5), (-5, -8)], 2, False, -.05); s.line([(-4, -10), (4, -10)], c="7c748c")
    s.shape(red, [(-8, -3), (8, -4), (8, 1), (-8, 2)], 1.6); s.line([(-7, -1), (7, -2)], c="ffb09c"); s.shape(red, [(-6, 1), (2, 1), (1, 12), (6, 24), (-2, 20), (-8, 26), (-9, 12)], 3, False, .03); s.border("ffb09c", "4a0e2a", "low"); s.folds([(-3, 3), (-5, 21)]); s.pattern("dots", "4a0e2a")
    s.free(); packet(s, 72, 84, steel, 6, 6)
    s.neck(black); s.head(); s.strip(red, [(16, 6), (4, -4), (6, -16), (-8, -22)], 6, .1); s.strip(red, [(12, 14), (-4, 10), (-10, 0), (-26, -2)], 6, -.04); vesper_head(s, bone, glass, red, 2); s.head().shape(red, [(9, 8), (15, 4), (18, 26), (13, 25)], 2, False, .04); s.line([(12, 7), (15, 24)], c="ffb09c")
    s.arm("n", black, .06); s.bone("na", 0).shape(bone, [(-6, -.14), (4, -.16), (5.6, .2), (3, .55), (-5, .4)], 3, False, .06); s.border("dc3444", "7c748c", "low"); s.line([(-2, .0), (0, .4)], c="3ef4f2"); [s.cuff("na", 1, t, t + .12, 3.4, red) for t in (.1, .34, .58)]; s.fist("n", black)
    s.free(); s.spark([(118, 141, 2), (124, 137, 1), (108, 140, 1), (128, 140, 2), (134, 134, 1), (98, 138, 1)], "c9d2e2"); s.streak([(120, 30), (102, 58)], "8fa0b8", False); s.streak([(132, 26), (116, 52)], "8fa0b8", False); s.streak([(110, 20), (100, 36)], "7a889e", False)
    return s


from concepts_two import *  # Tether, Hush, Cinder
from concepts_three import *  # Parity, Dispatch

GROUNDS = dict(vesper="6a6478", tether="5a6470", hush="6c6878", cinder="5c5a6a", parity="54666e", dispatch="66727a")
CREW = tuple(GROUNDS)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for name in sys.argv[1:] or CREW:
        pics = [globals()[f"{name}_{n}"]().picture(GROUNDS[name]) for n in (1, 2, 3)]; w, h = pics[0].size; sheet = Image.new("RGB", (w * 3 + 4, h), rgb("0b0916"))
        for i, im in enumerate(pics):
            for y, row in enumerate(NUMBERS[i + 1]):
                for x, on in enumerate(row):
                    if on == "1": im.paste(rgb("ffffff"), (5 + x * 2, 5 + y * 2, 7 + x * 2, 7 + y * 2))
            sheet.paste(im, (i * (w + 2), 0))
        sheet.resize((sheet.width * 5, h * 5), Image.NEAREST).save(OUT / f"{name}.png", optimize=True)


if __name__ == "__main__": main()
