"""How everybody goes down: the "defeat" move, twelve frames each, the last one held.

Poses are those of doll.py. Besides the limbs they may carry
  spin    the whole body turned, 90 is face down with the head to the right, -90 on the back, head to the left
  turn    the body turned towards the viewer (negative) or away from them
  out     how much of their light is gone, 0 to 1. The outfits decide what that means.
  loose   how far whatever they carried has fallen, 0 to 1
"""
from rig import mix

FRAMES, FPS = 12, 12
BASE = dict(lean=0, head=0, spin=0, turn=0, dx=0, dy=0, lift=0, chest=0, cock=0, look=0, stream=0, vert=0, tuck=0, phase=0, out=0, loose=0, empty=0, air=False, settle=False, gun=False, wave=1.,
            nthigh=-11, nshin=-14, nfoot=0, fthigh=15, fshin=5, ffoot=0, nupper=-16, nfore=8, fupper=12, ffore=28, nout=.16, fout=.16)
# A hit from the front: what every one of them starts from.
HIT = dict(lean=-18, head=-14, nthigh=26, nshin=4, nfoot=-6, fthigh=-8, fshin=-26, ffoot=14, nupper=52, nfore=96, fupper=74, ffore=122, stream=-.2, vert=-.3)
KNEE = dict(settle=True, nthigh=-4, nshin=-92, nfoot=70, fthigh=84, fshin=2, ffoot=0)       # One knee down, the near one.
KNEES = dict(settle=True, nthigh=4, nshin=-90, nfoot=78, fthigh=14, fshin=-86, ffoot=78)    # Both.
HEELS = dict(settle=True, nthigh=62, nshin=-90, nfoot=84, fthigh=70, fshin=-88, ffoot=84)   # Sitting back on them.
PRONE = dict(settle=True, spin=90, lean=-4, head=2, nthigh=-3, nshin=-4, nfoot=74, fthigh=4, fshin=2, ffoot=78)
SEATED = dict(settle=True, nthigh=92, nshin=88, nfoot=-66, fthigh=130, fshin=48, ffoot=-10)  # On the floor, one knee up.
BACK = dict(settle=True, spin=-90, lean=6, head=6, nthigh=6, nshin=2, nfoot=20, fthigh=34, fshin=-24, ffoot=40)

FALLS = {}
def fall(f): FALLS[f.__name__] = f; return f

def act(*keys):
    """Frames from (frame, pose) pairs. A pose only names what changes; the rest stays as it was."""
    at, now = [], dict(BASE)
    for k, change in keys: now = {**now, **change}; at.append((k, now))
    out = []
    for i in range(FRAMES):
        a = max((q for q in at if q[0] <= i), key=lambda q: q[0]); later = [q for q in at if q[0] > i]
        out.append(dict(a[1] if not later else mix(a[1], later[0][1], (i - a[0]) / (later[0][0] - a[0])), phase=i / FRAMES))
    return out


@fall
def plain():
    """Down on the knees, and over."""
    return act((0, HIT), (2, dict(KNEES, lean=14, head=20, nupper=-10, nfore=30, fupper=20, ffore=50, vert=-.5)), (4, dict(lean=26, head=34, nupper=-14, nfore=6, fupper=8, ffore=20, vert=0)), (5, dict(lean=34)),
               (8, dict(PRONE, lean=0, nupper=150, nfore=172, fupper=164, ffore=178, head=4, vert=-.4, out=.6)), (9, dict(lean=-6, nshin=-14, vert=0)), (10, dict(PRONE, out=1)))

@fall
def vesper():
    """Too fast to stop: down on the front, a skid, and the scarf comes down last."""
    return act((0, dict(HIT, lean=20, head=-6, stream=.8, vert=0, dx=-8)),
               (2, dict(settle=False, air=True, dy=6, spin=34, lean=22, head=-20, nthigh=-20, nshin=-60, nfoot=60, fthigh=24, fshin=-50, ffoot=50, nupper=96, nfore=120, fupper=120, ffore=140, stream=.9, vert=-.5, dx=-6)),
               (4, dict(settle=True, dy=0, spin=88, lean=-14, head=-20, nthigh=-14, nshin=-62, nfoot=60, fthigh=-6, fshin=-40, ffoot=60, nupper=142, nfore=164, fupper=150, ffore=176, stream=1., vert=-.6, dx=-4)),
               (6, dict(spin=92, lean=-8, head=-8, nthigh=-8, nshin=-34, fthigh=0, fshin=-14, nupper=150, nfore=170, stream=.9, vert=-.2, dx=0)), (8, dict(PRONE, dx=3, nupper=128, nfore=166, fupper=164, ffore=178, stream=.35, vert=0, head=2, out=.4)),
               (9, dict(stream=.1, head=6, out=.7)), (10, dict(stream=0, vert=0, head=8, dx=3.5, out=1)))

@fall
def tether():
    """One knee, a hand on the other, and over onto his side. The line goes slack."""
    return act((0, HIT), (2, dict(KNEE, lean=20, head=18, nupper=-6, nfore=18, fupper=22, ffore=58, stream=0, vert=-.4, loose=.15)), (3, dict(lean=26, head=26, vert=0)), (5, dict(lean=30, head=32, nupper=-2, nfore=4, fupper=6, ffore=46, loose=.35, out=.2)),
               (7, dict(spin=46, turn=-26, lean=20, head=22, nthigh=30, nshin=-60, fthigh=60, fshin=-30, nupper=30, nfore=50, fupper=60, ffore=80, loose=.6, out=.5, dx=0)),
               (8, dict(spin=92, turn=-58, lean=6, head=0, nthigh=22, nshin=-34, nfoot=50, fthigh=40, fshin=-30, ffoot=40, nupper=30, nfore=64, fupper=150, ffore=120, vert=-.3, loose=.8, dx=0)),
               (9, dict(spin=87, lean=0, head=-6, vert=0, out=.8, loose=.9)), (10, dict(spin=90, lean=8, head=8, nupper=24, nfore=60, out=1, loose=1)))

@fall
def hush():
    """Two states that no longer agree. What is left is the cloak."""
    return act((0, dict(HIT, stream=.1)), (2, dict(lean=6, head=22, nthigh=8, nshin=-16, fthigh=18, fshin=-6, nupper=8, nfore=40, fupper=20, ffore=50, vert=0, stream=.05, out=.12)), (4, dict(KNEES, lean=18, head=24, out=.4, empty=.3, vert=-.5)),
               (6, dict(HEELS, lean=40, head=30, out=.7, empty=.8, vert=-.5)), (8, dict(spin=30, lean=58, head=20, out=.92, empty=1., vert=-.2)), (9, dict(tuck=.4)), (10, dict(spin=44, lean=62, head=10, vert=0, out=1, tuck=.85)), (11, dict(tuck=1)))

@fall
def cinder():
    """Sits down hard. The fire goes out."""
    seat = dict(SEATED)
    return act((0, dict(HIT, vert=0)), (2, dict(lean=-22, head=10, nthigh=74, nshin=6, nfoot=-10, fthigh=88, fshin=26, ffoot=-20, nupper=-40, nfore=-30, fupper=50, ffore=100, vert=-.8, stream=0, out=.1, dx=-4)),
               (3, dict(seat, lean=-14, head=34, nupper=-46, nfore=-34, fupper=10, ffore=60, vert=-1., out=.2, dx=-7)), (4, dict(lean=-24, head=-6, nthigh=98, nshin=94, vert=.2, out=.3)), (6, dict(seat, lean=-10, head=10, vert=0, nupper=-34, nfore=-18, fupper=20, ffore=50, out=.6)),
               (9, dict(lean=22, head=26, nupper=16, nfore=40, fupper=22, ffore=52, out=.9)), (11, dict(lean=28, head=30, nupper=20, nfore=44, out=1)))

@fall
def parity():
    """Locks up joint by joint, from the feet to the head, and topples as one piece. Then the arm that only light held gives way."""
    legs = dict(nthigh=-9, nshin=-9, nfoot=0, fthigh=13, fshin=13, ffoot=0); arms = dict(nupper=-34, nfore=20, fupper=48, ffore=112)
    return act((0, dict(HIT, nupper=30, nfore=70)), (1, dict(legs, lean=-6, head=8, nupper=10, nfore=50, fupper=60, ffore=100, vert=0, stream=0, out=.2)), (2, dict(lean=4, head=16, nupper=-20, out=.38)), (3, dict(arms, lean=2, out=.55)), (4, dict(head=20, out=.8)), (5, dict(cock=8, out=1)),
               (6, dict(settle=True, spin=9, loose=.1, dx=0)), (7, dict(spin=30, loose=.35, dx=0)), (8, dict(spin=72, loose=.7, dx=-2, vert=-.5)), (9, dict(spin=76, loose=.9, vert=0)), (10, dict(spin=91, loose=1., fupper=140, ffore=172, dx=-2)), (11, dict(spin=89, fupper=138, ffore=170)))

@fall
def switch():
    """The lamp gutters, catches once more, and is dark."""
    return act((0, dict(HIT, vert=0)), (2, dict(lean=8, head=20, nthigh=16, nshin=-20, fthigh=30, fshin=-14, nupper=-10, nfore=20, fupper=30, ffore=100, stream=.1, loose=.1, out=.3)), (4, dict(KNEES, lean=10, head=16, nupper=-14, nfore=12, fupper=24, ffore=84, loose=.6, vert=-.6)),
               (5, dict(lean=16, head=26, vert=0, loose=1)), (6, dict(lean=12, head=10, loose=1)), (8, dict(HEELS, lean=22, head=26, nupper=6, nfore=26, fupper=14, ffore=36, out=.8)), (10, dict(lean=30, head=36, nupper=14, nfore=34, fupper=22, ffore=42, out=1)))


# --- Tether's crew ---------------------------------------------------------------------

@fall
def oren():
    """The bottles on his back pull him over. He ends up leaning on them."""
    return act((0, HIT), (2, dict(lean=-26, head=10, nthigh=60, nshin=-14, fthigh=40, fshin=-30, ffoot=10, nupper=60, nfore=100, fupper=70, ffore=120, vert=-.5, stream=0, out=.2, loose=.1)),
               (4, dict(SEATED, lean=-24, head=10, nupper=-10, nfore=30, fupper=30, ffore=70, vert=-.9, dx=-4, out=.3, loose=.5)), (5, dict(lean=-48, head=-10, nthigh=104, nshin=96, vert=.2, loose=.8)), (6, dict(SEATED, lean=-40, head=24, vert=0, loose=1, out=.5)),
               (9, dict(lean=-44, head=52, nupper=-8, nfore=6, fupper=8, ffore=30, out=.8)), (11, dict(head=58, nupper=-4, nfore=2, out=1)))

@fall
def ines():
    """Lets herself down on both knees, and the last coil runs out over the edge of the picture's floor."""
    return act((0, HIT), (2, dict(lean=4, head=18, nthigh=18, nshin=-24, fthigh=30, fshin=-20, nupper=6, nfore=40, fupper=30, ffore=60, vert=0, stream=0, loose=.1)), (4, dict(KNEES, lean=12, head=22, nupper=-4, nfore=30, fupper=14, ffore=60, vert=-.5, loose=.3, out=.2)),
               (6, dict(HEELS, lean=24, head=24, vert=0, loose=.6, out=.4)), (8, dict(HEELS, spin=30, turn=-24, lean=34, head=20, nupper=30, nfore=70, fupper=60, ffore=90, loose=.8, out=.6)), (9, dict(spin=66, turn=-46, lean=26, head=14, vert=-.3)), (10, dict(spin=88, turn=-60, lean=16, head=14, nthigh=64, nshin=-46, fthigh=74, fshin=-40, nupper=60, nfore=110, fupper=130, ffore=120, vert=0, loose=1, out=.9)), (11, dict(out=1)))

@fall
def hollis():
    """Down on one knee, both hands on the hammer. He does not lie down for anybody."""
    return act((0, dict(HIT, loose=0)), (2, dict(lean=2, head=14, nthigh=20, nshin=-24, fthigh=40, fshin=-10, ffoot=0, nupper=20, nfore=70, fupper=40, ffore=84, vert=0, stream=0, loose=.6)), (4, dict(KNEE, lean=18, head=16, nupper=30, nfore=78, fupper=40, ffore=86, vert=-.6, loose=1)),
               (5, dict(lean=26, head=24, vert=0, out=.2)), (7, dict(lean=16, head=0, out=.4)), (9, dict(lean=26, head=26, nupper=26, nfore=74, fupper=36, ffore=80, out=.8)), (11, dict(lean=30, head=36, nupper=24, nfore=72, out=1)))

@fall
def greta():
    """Slowly, the way she does everything: down to sit on her heels, the staff beside her, the plan unrolled."""
    return act((0, dict(HIT, lean=-10)), (2, dict(lean=8, head=12, nthigh=10, nshin=-24, fthigh=30, fshin=-8, nupper=-10, nfore=20, fupper=40, ffore=70, vert=0, stream=0, loose=.2)), (4, dict(KNEE, lean=14, head=16, nupper=-6, nfore=10, fupper=30, ffore=64, vert=-.4, loose=.5, out=.2)),
               (6, dict(KNEES, lean=10, head=14, vert=0, loose=.8, out=.4)), (8, dict(HEELS, lean=18, head=20, nupper=16, nfore=40, fupper=24, ffore=50, loose=1, vert=-.2, out=.7)), (11, dict(lean=26, head=36, nupper=20, nfore=48, fupper=28, ffore=54, vert=0, out=1)))

@fall
def pip():
    """Off the feet and flat on the back, and the helmet that was always too big slides down."""
    return act((0, HIT), (1, dict(settle=False, air=True, dy=10, spin=-24, lean=-10, head=-10, nthigh=70, nshin=10, fthigh=90, fshin=40, nupper=90, nfore=120, fupper=110, ffore=140, stream=-.4, vert=-.4, loose=.05)), (3, dict(dy=12, spin=-66, lean=10, head=0, nthigh=70, nshin=30, nupper=130, nfore=150, fupper=150, ffore=160, vert=-.9, dx=2, loose=.3)),
               (4, dict(BACK, dy=0, air=False, lean=10, head=10, nthigh=60, nshin=20, fthigh=80, fshin=30, nupper=120, nfore=130, fupper=60, ffore=100, vert=-.8, stream=0, loose=.5, dx=4)), (5, dict(nthigh=30, nshin=16, vert=.2, out=.2)), (7, dict(BACK, lean=4, head=4, nthigh=8, nshin=2, fthigh=44, fshin=-34, nupper=20, nfore=8, fupper=60, ffore=30, vert=0, loose=.8, out=.4)),
               (9, dict(fthigh=40, fupper=30, ffore=16, loose=1, out=.7)), (11, dict(head=12, fupper=24, ffore=8, out=1)))
