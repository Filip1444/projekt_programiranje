"""The design sheet of Tether's crew: the five beside him, and all six as black shapes.
Taken from the finished sheets. Rebuild: py DEBUG/art/global/source/crew_board.py  (writes DEBUG/artifacts/story/characters/crew.png)
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
ROOT = Path(__file__).resolve().parents[3]; A = ROOT.parent / "NECESSARY/global/assets/characters"; W, H = 96, 104
WHO = [("tether", "runners", "THE RIGGER", "f6b73c"), ("oren", "crew", "THE WELDER", "d98e52"), ("ines", "crew", "THE KNOTS", "f0d8a8"), ("hollis", "crew", "THE LIFTING", "a9bc6c"), ("greta", "crew", "THE PLANS", "dbe4e2"), ("pip", "crew", "THE SIGNALS", "ffdc4a")]
MOVES = ((1, 2), (13, 2), (15, 4), (16, 5), (16, 11))
font = lambda n: ImageFont.truetype(str(ROOT.parent / "NECESSARY/global/assets/vendor/rajdhani/Rajdhani-Bold.ttf"), n)

def main():
    k, cw = 5, 440; o = Image.new("RGBA", (cw * 6, 1230), (30, 34, 62, 255)); d = ImageDraw.Draw(o); d.rectangle((0, 610, o.width, 860), fill=(120, 150, 176, 255))
    for i, (n, folder, role, c) in enumerate(WHO):
        s = Image.open(A / folder / f"{n}.png").convert("RGBA"); cell = lambda r, f: s.crop((f * W, r * H, f * W + W, r * H + H)); x = i * cw
        if i % 2: d.rectangle((x, 0, x + cw - 1, 609), fill=(36, 41, 72, 255))
        d.line((x, 10 + 98 * k, x + cw, 10 + 98 * k), fill=(62, 244, 242, 255), width=2); a = cell(0, 0); o.alpha_composite(a.resize((W * k, H * k), 0).crop((20, 0, 20 + cw, H * k)), (x, 10))
        d.text((x + cw // 2, 546), n.upper(), font=font(40), fill=(244, 247, 255), anchor="mm"); d.text((x + cw // 2, 582), role, font=font(20), fill="#" + c, anchor="mm")
        black = Image.new("RGBA", a.size, (8, 10, 20, 255)); black.putalpha(a.getchannel("A")); o.alpha_composite(black.resize((W * 2, H * 2), 0), (x + cw // 2 - 100, 640))
        for j, (r, f) in enumerate(MOVES): o.alpha_composite(cell(r, f).resize((W * 2, H * 2), 0).crop((8, 40, 184, 208)), (x + (j % 3) * 140 + (0 if j < 3 else 40), 870 + j // 3 * 180))
    p = ROOT / "artifacts/story/characters/crew.png"; p.parent.mkdir(parents=True, exist_ok=True); o.convert("RGB").save(p)
if __name__ == "__main__": main()
