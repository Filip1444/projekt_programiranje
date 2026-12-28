"""The fans of Run's duct, six frames of a fifth of a turn. py DEBUG/art/global/source/duct_fan.py"""
from math import atan2, cos, hypot, pi, radians, sin
from pathlib import Path
from PIL import Image

ASSETS = Path(__file__).resolve().parents[4] / "NECESSARY/global/assets/districts/city"
SIZE, MID, FRAMES = 29, 14, 6

def main():
    duct = Image.open(ASSETS / "duct.png").convert("RGBA")
    k = duct.width / 94
    at = lambda x, y: duct.getpixel((int((x + .5) * k), int((y + .5) * k)))
    dark, blade = at(30, 24), at(19, 26)
    strip = Image.new("RGBA", (SIZE * FRAMES, SIZE))
    for f in range(FRAMES):
        for y in range(SIZE):
            for x in range(SIZE):
                dx, dy = x - MID, y - MID; r = hypot(dx, dy)
                if r > 13.4: continue
                turn = ((atan2(dy, dx) - f / FRAMES * radians(72)) % radians(72)) - radians(20)
                strip.putpixel((f * SIZE + x, y), blade if 4 < r < 13 and abs(turn) < radians(5 + 11 * (r - 4) / 9) else dark)
                if r <= 4: strip.putpixel((f * SIZE + x, y), at(25 + dx, 35 + dy) if at(25 + dx, 35 + dy) != blade else dark)
    strip.save(ASSETS / "duct_fan.png")

main()
