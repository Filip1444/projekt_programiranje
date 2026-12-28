"""Cinder's shotgun: the fire that leaves the barrels, and one burning pellet.
Rebuild: py DEBUG/art/global/source/blast.py   ->  NECESSARY/global/assets/effects/blast.png (5 cells of 160x72, muzzle at 4,36)
                                             NECESSARY/global/assets/effects/pellet.png (4 cells of 34x12, moving right)
"""
import math
import numpy as np
from PIL import Image
from artkit import ASSETS, ROOT, rgb

FIRE = [rgb(c) for c in ("4a1210", "96260f", "d9480f", "ff8a2e", "ffcf5c", "fff6d8")]
W, H = 160, 72


def noise(rng, w, h, size):
    """Smooth blobs of about `size` pixels, 0 to 1."""
    g = rng.random((h // size + 3, w // size + 3)); y, x = np.mgrid[0:h, 0:w] / size; i, j = y.astype(int), x.astype(int); v, u = y - i, x - j; u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
    return (g[i, j] * (1 - u) + g[i, j + 1] * u) * (1 - v) + (g[i + 1, j] * (1 - u) + g[i + 1, j + 1] * u) * v


def blast():
    out = Image.new("RGBA", (W * 5, H)); y, x = np.mgrid[0:H, 0:W].astype(float); x -= 4; y -= H / 2 - .5
    # reach, half width at the end, heat, how far the hot part has left the gun
    for f, (reach, wide, heat, gone) in enumerate(((58, 15, 1.35, 0), (118, 27, 1.2, 0), (126, 32, .95, 26), (128, 34, .68, 58), (130, 35, .46, 88))):
        rng = np.random.default_rng(40 + f); n = .62 * noise(rng, W, H, 9) + .38 * noise(rng, W, H, 4); t = np.clip(x / reach, 0, 1.3)
        half = 3 + (wide - 3) * np.minimum(t, 1) ** .72; side = np.abs(y) / half
        # Five tongues, so it reads as pellets pushing through and not as one ball.
        tongues = .5 + .5 * np.cos((y / half) * math.pi * 2.5); v = heat * (1.25 - .75 * t) - side ** 2 * .85 - .55 * n + .22 * tongues * t
        v = np.where(x < gone, v - (gone - x) / 26, v); v = v - 5 * np.maximum(0, t - .82 - .16 * tongues); v[x < 0] = -1
        a = np.zeros((H, W, 4), np.uint8)
        for level, c in zip((.02, .14, .28, .44, .64, .86), FIRE): a[v > level] = (*c, 255)
        # Lone pixels are dirt, not sparks.
        solid = np.pad(a[..., 3] > 0, 1); near = sum(np.roll(solid, s, (0, 1)) for s in ((0, 1), (0, -1), (1, 0), (-1, 0)))[1:-1, 1:-1]; a[(near < 2)] = 0
        im = Image.fromarray(a)
        for k in range(9 + f * 2):  # Embers thrown past the flame.
            px, py = int(4 + reach * rng.uniform(.55, 1.04)), int(H / 2 + rng.uniform(-1, 1) * wide * 1.05); s = int(rng.integers(1, 3))
            if 0 <= px < W - 2 and 0 <= py < H - 2: im.paste((*FIRE[3 + k % 3], 255), (px, py, px + s + 1, py + s))
        out.alpha_composite(im, (W * f, 0))
    out.save(ASSETS / "effects/blast.png"); return out


def pellet():
    out = Image.new("RGBA", (34 * 4, 12)); rows = {0: (2, 5), 1: (1, 4), 2: (0, 3), 3: (0, 3)}
    for f in range(4):
        rng = np.random.default_rng(9 + f); p = out.load(); ox = f * 34
        for dy in range(-3, 4):
            tail = int((26 - abs(dy) * 6.5) + rng.integers(-3, 4)); nose = 31 - [0, 0, 2, 4][abs(dy)]
            for x in range(max(0, nose - tail), nose):
                d = (nose - x) / max(1, tail); lvl = 5 - int(d * 5.2) - abs(dy)
                if lvl >= 0: p[ox + x, 6 + dy] = (*FIRE[min(5, lvl)], 255)
    out.save(ASSETS / "effects/pellet.png"); return out


if __name__ == "__main__":
    a, b = blast(), pellet(); s = Image.new("RGBA", (W * 5, H + 20), (26, 14, 16, 255)); s.alpha_composite(a); s.alpha_composite(b, (0, H + 4))
    s.resize((s.width * 2, s.height * 2), 0).save(ROOT / "artifacts/story/w.png")
