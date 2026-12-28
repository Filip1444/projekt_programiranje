"""Shared pixel-art tools for districts and bosses. Light falls from the upper right.

Start a district with:  from artkit import *
Art(w, h, wrap=True) tiles sideways. Ramps run dark to light; t picks a step (0-5).
Every drawing call takes a hex string or RGB colour and an optional alpha.
"""
from math import atan2, cos, hypot, pi, radians, sin
from pathlib import Path
import random
from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
# What every chapter shares, and what belongs to chapter 1.
ASSETS = ROOT.parent / "NECESSARY/global/assets"
CHAPTER = ROOT.parent / "NECESSARY/c1/assets"
PREVIEWS = ROOT / "art/global"
SHOWN = ROOT / "art/c1"

def district(name):
    """Where a district's pictures are. The city of the endless Run belongs to no chapter."""
    return (ASSETS if name == "city" else CHAPTER) / "districts" / name

BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
INK = "150b1f"
# Ramps run dark to light.
STEEL = ["221a33", "3a2f4c", "574a68", "7f7189", "b3a3a8", "e6d3c4"]
IRON = ["1b1228", "2c203c", "42324f", "5f4a64", "8a6d7c", "bd9a96"]
WOOD = ["2e1626", "4e2430", "7a3b37", "a85a3f", "d58a52", "f5bd78"]
CLAY = ["35122a", "5e1d35", "93323b", "c65140", "ec8152", "ffbb7c"]
CREAM = ["4b2f49", "7a5160", "ab7f78", "d5ae92", "f2d8b2", "fff1d2"]
GOLD = ["4a2230", "7e3d32", "b8662f", "e39a3a", "ffc85c", "fff0a8"]
PLUM = ["28123a", "44205a", "68357a", "925197", "c07bb0", "ebaeca"]
ALARM = ["3d0a2c", "7a123f", "c51f55", "ff3d6e", "ff86a0", "ffe0e4"]


def rgb(h): return tuple(bytes.fromhex(h))
def mix(a, b, t): return tuple(round(p + (q - p) * t) for p, q in zip(a, b))


class Art:
    def __init__(self, w, h, wrap=False):
        self.w, self.h, self.wrap = w, h, wrap
        self.im = Image.new("RGBA", (w, h)); self.p = self.im.load()

    def dot(self, x, y, c, a=255):
        x, y = int(x), int(y)
        if self.wrap: x %= self.w
        if not (0 <= x < self.w and 0 <= y < self.h): return
        c = rgb(c) if isinstance(c, str) else c
        if a < 255:
            old = self.p[x, y]
            if old[3]: c, a = mix(old[:3], c, a / 255), old[3]
        self.p[x, y] = tuple(c) + (a,)

    def rect(self, x, y, w, h, c, a=255):
        for j in range(int(y), int(y + h)):
            for i in range(int(x), int(x + w)): self.dot(i, j, c, a)

    def line(self, x0, y0, x1, y1, c, a=255):
        n = int(max(abs(x1 - x0), abs(y1 - y0), 1))
        for i in range(n + 1): self.dot(round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n), c, a)

    def sag(self, x0, y0, x1, y1, drop, c, a=255):
        """Hanging wire. Returns the height at each x."""
        ys = {}
        for x in range(int(x0), int(x1) + 1):
            t = (x - x0) / max(1, x1 - x0); y = round(y0 + (y1 - y0) * t + drop * 4 * t * (1 - t)); ys[x] = y
            for k in range(min(y, ys.get(x - 1, y)), max(y, ys.get(x - 1, y)) + 1):
                if k == y or abs(k - y) > 1: self.dot(x, k, c, a)
        return ys

    def poly(self, pts, c):
        ys = [p[1] for p in pts]
        for y in range(int(min(ys)), int(max(ys)) + 1):
            hits = []
            for (ax, ay), (bx, by) in zip(pts, pts[1:] + pts[:1]):
                if (ay > y + .5) != (by > y + .5): hits.append(ax + (bx - ax) * (y + .5 - ay) / (by - ay))
            hits.sort()
            for a, b in zip(hits[::2], hits[1::2]): self.rect(round(a), y, max(1, round(b) - round(a)), 1, c)

    def box(self, x, y, w, h, ramp, t=2):
        """Lit block: bright top and right edge, dark left and foot."""
        self.rect(x, y, w, h, ramp[t]); self.rect(x, y, 1, h, ramp[t - 1]); self.rect(x, y + h - 1, w, 1, ramp[t - 1])
        self.rect(x + w - 1, y, 1, h, ramp[t + 1]); self.rect(x, y, w, 1, ramp[min(t + 2, 5)])

    def disc(self, cx, cy, r, ramp, lo=1, hi=5):
        for y in range(int(cy - r - 1), int(cy + r + 2)):
            for x in range(int(cx - r - 1), int(cx + r + 2)):
                dx, dy = x + .5 - cx, y + .5 - cy
                if hypot(dx, dy) <= r:
                    lit = (dx * .5 - dy * .62) / max(r, 1) + .45
                    self.dot(x, y, ramp[max(lo, min(hi, lo + int(lit * (hi - lo + 1))))])

    def glow(self, cx, cy, r, c, strength=.5):
        for y in range(int(cy - r), int(cy + r) + 1):
            for x in range(int(cx - r), int(cx + r) + 1):
                xx = x % self.w if self.wrap else x
                if 0 <= xx < self.w and 0 <= y < self.h and self.p[xx, y][3]:
                    f = 1 - hypot(x - cx, y - cy) / r
                    if f > 0: self.dot(x, y, c, int(255 * strength * int(f * 4 + 1) / 4 * .8))

    def hexagon(self, cx, cy, r, c, fill=None):
        """Symmetrical on the pixel grid, at any size."""
        cx, cy, r = int(cx), int(cy), max(1, round(r)); wide = max(1, round(r * .87)); rows = {}
        for d in range(-r, r + 1): rows[d] = wide if abs(d) <= r / 2 else round(wide * (r - abs(d)) / (r / 2))
        for d, half in rows.items():
            if fill: self.rect(cx - half, cy + d, half * 2 + 1, 1, fill)
            inner = min(half, rows.get(d - 1 if d < 0 else d + 1, -1) + 1)
            for x in range(max(0, inner), half + 1): self.dot(cx - x, cy + d, c); self.dot(cx + x, cy + d, c)

    def mark(self, cx, cy, r, c, core):
        self.hexagon(cx, cy, r, c); self.hexagon(cx, cy, max(1, r * .34), core, core)

    def outline(self, c=INK):
        """Dark line inside the canvas around the drawing, so props read on any backdrop."""
        solid = {(x, y) for x in range(self.w) for y in range(self.h) if self.p[x, y][3]}
        for x, y in list(solid):
            for q in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if q not in solid: self.dot(*q, c)

    def save(self, folder, name):
        """folder: the district's id."""
        path = district(folder); path.mkdir(parents=True, exist_ok=True); self.im.save(path / f"{name}.png")


def gradient(w, h, stops):
    """Dithered vertical sky. stops: [(height 0-1, hex), ...] from the top."""
    a = Art(w, h)
    for y in range(h):
        for x in range(w):
            t = min(.999, max(0, y / h + (BAYER[y % 4][x % 4] - 7.5) / 16 * .05)); k = max(i for i, s in enumerate(stops) if s[0] <= t)
            a.dot(x, y, stops[k][1] if (t - stops[k][0]) / ((stops[min(k + 1, len(stops) - 1)][0] - stops[k][0]) or 1) < .5 else stops[min(k + 1, len(stops) - 1)][1])
    return a


def boss_sheet(name, rows, cell, preview="#2a1838"):
    """rows: [[RGBA images], ...]. Writes the game sheet and a preview beside Vesper."""
    w, h = cell; sheet = Image.new("RGBA", (w * max(map(len, rows)), h * len(rows)))
    for y, row in enumerate(rows):
        for x, frame in enumerate(row): sheet.alpha_composite(frame, (x * w, y * h))
    (CHAPTER / "bosses").mkdir(parents=True, exist_ok=True); (SHOWN / "bosses").mkdir(parents=True, exist_ok=True); sheet.save(CHAPTER / f"bosses/{name}.png")
    vesper = Image.open(PREVIEWS / "vesper/standing.png").convert("RGBA")
    view = Image.new("RGBA", (sheet.width + 80, sheet.height), preview); view.alpha_composite(sheet, (80, 0)); view.alpha_composite(vesper, (8, h - 72))
    view.save(SHOWN / f"bosses/{name}.png")


def pose_sheet(name, rows, cell, paint, preview="#2a1838"):
    """boss_sheet() for rows of poses, painted side by side. Row numbers on the command line redraw only those."""
    import sys
    from multiprocessing import Pool
    only = [int(n) for n in sys.argv[1:]] or range(len(rows)); w, h = cell; old = None
    if len(only) < len(rows): old = Image.open(CHAPTER / f"bosses/{name}.png").convert("RGBA")
    with Pool(3) as pool: done = iter(pool.map(paint, [pose for r in only for pose in rows[r]], 2))
    boss_sheet(name, [[next(done) for _ in row] if r in only else [old.crop((x * w, r * h, x * w + w, r * h + h)) for x in range(len(row))] for r, row in enumerate(rows)], cell, preview)


def backdrop_check(folder):
    """The three layers twice side by side, to look for seams."""
    path = district(folder); view = Image.new("RGBA", (1280, 270))
    for x in (0, 640):
        for layer in ("far", "mid", "near"): view.alpha_composite(Image.open(path / f"{layer}.png").convert("RGBA"), (x, 0))
    return view
