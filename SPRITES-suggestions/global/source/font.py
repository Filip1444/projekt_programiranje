"""Pixel letters for the big words in the H.E.X.A fight, cut from Rajdhani Bold (OFL).
Writes effects/letters.png: ASCII 32-126, 16 a row, 24x28 cells, pen at (3, 20).
Prints the advances used in rooftop-pursuit/global/pixel_text.gd.
Rebuild: py SPRITES-suggestions/global/source/font.py
"""
from PIL import Image, ImageDraw, ImageFont
from artkit import ASSETS

font = ImageFont.truetype(str(ASSETS / "vendor/rajdhani/Rajdhani-Bold.ttf"), 20)
sheet = Image.new("RGBA", (16 * 24, 6 * 28)); wide = []
for k in range(95):
    cell = Image.new("L", (24, 28)); d = ImageDraw.Draw(cell); d.fontmode = "1"
    d.text((3, 20), chr(32 + k), font=font, fill=255, anchor="ls")
    white = Image.new("RGBA", cell.size, "white"); white.putalpha(cell)
    sheet.paste(white, (k % 16 * 24, k // 16 * 28)); wide.append(round(font.getlength(chr(32 + k))) + (k > 0 and cell.getbbox()[2] - 3 >= round(font.getlength(chr(32 + k)))))
sheet.save(ASSETS / "effects/letters.png"); print(wide)
