"""The packet: a slim six-sided message case with a carrying loop and one amber
seal. Opened, its two halves slide apart around a strip of light.
Writes effects/packet.png (32x22 cells: sealed, opening, open; the loop hangs from
(16, 2)) and the larger one that lies in the Archive.
Rebuild: py SPRITES-suggestions/global/source/packet.py
"""
from PIL import Image
from artkit import Art, ASSETS, CHAPTER

SLATE = ["0b1020", "1b2540", "31405f", "4f6489", "86a0c2", "d6e6f4"]
AMBER = ["5a2c14", "a85a1c", "e8942c", "ffc85c", "fff0a8", "fffbe6"]


def case(a, cx, top, half, tall, gap=0):
    """Both halves: pointed ends, bright upper bevel, dark foot."""
    mid = tall // 2
    for y in range(tall):
        slope = abs(y - mid); reach = half - max(0, round(slope * .8))
        for side in (-1, 1):
            for x in range(reach + 1):
                px = cx + side * (x + gap)
                edge = x >= reach - 1
                t = 5 if y == 0 else 4 if y == 1 else 1 if y >= tall - 2 else (3 if y < mid else 2)
                if edge: t = min(5, t + 1) if side > 0 and y <= mid else max(1, t - 1)
                a.dot(px, top + y, SLATE[t])
            # The seam runs to both points.
            if y == mid:
                for x in range(3, reach - 1): a.dot(cx + side * (x + gap), top + y, AMBER[2 if x > reach - 5 else 3])
                for x in range(3, reach - 1): a.dot(cx + side * (x + gap), top + y + 1, SLATE[0])
        # Bands that hold it together.
        for side in (-1, 1): a.dot(cx + side * (half - 5 + gap), top + y, SLATE[1 if y > 0 else 3]) if y != mid and reach > half - 5 else None
    if gap:
        for y in range(1, tall - 1):
            for x in range(-gap, gap + 1): a.dot(cx + x, top + y, AMBER[5 if abs(x) < gap - 1 else 4 if abs(x) < gap else 3])
        return
    for y in range(-3, 4):  # The seal, six-sided like everything HEXA wants back.
        wide = 3 if abs(y) < 2 else 2 if abs(y) == 2 else 0
        for x in range(-wide, wide + 1): a.dot(cx + x, top + mid + y, AMBER[4 if abs(x) + abs(y) < 2 else 3 if y < 1 else 2])


def loop(a, cx, top, w):
    a.rect(cx - w + 1, top, w * 2 - 1, 1, SLATE[4]); a.rect(cx - w, top + 1, 1, 3, SLATE[3]); a.rect(cx + w, top + 1, 1, 3, SLATE[4])


sheet = Image.new("RGBA", (96, 22))
for k, gap in enumerate((0, 1, 3)):
    a = Art(32, 22); loop(a, 16, 2, 4); case(a, 16, 5, 11, 11, gap); a.outline(); sheet.alpha_composite(a.im, (k * 32, 0))
sheet.save(ASSETS / "effects/packet.png")

# In the Archive it lies on the roof, already cracked open.
big = Art(44, 34); loop(big, 22, 6, 7); loop(big, 22, 7, 6); case(big, 22, 10, 19, 21, 0)
for p, q in (((24, 10), (20, 15)), ((20, 25), (24, 30))): big.line(*p, *q, AMBER[4]); big.line(p[0] + 1, p[1], q[0] + 1, q[1], AMBER[2])
big.glow(22, 20, 12, AMBER[3], .35); big.outline(); big.im.save(CHAPTER / "districts/archive/packet.png")
