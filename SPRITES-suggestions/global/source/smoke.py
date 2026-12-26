"""Smoke for the drop between the roofs: three tiling banks, back to front.
Light grey with stepped alpha, so the game can tint it for each district.
Rebuild: py SPRITES-suggestions/global/source/smoke.py
"""
import numpy as np
from PIL import Image
from artkit import ASSETS

W, H = 256, 100


def noise(seed, stretch):
    """Tiling noise with big soft lumps and a little fine curl."""
    rng = np.random.default_rng(seed); spectrum = np.fft.fft2(rng.standard_normal((H * 2, W)))
    fy, fx = np.meshgrid(np.fft.fftfreq(H * 2) * H * 2, np.fft.fftfreq(W) * W, indexing="ij")
    r = np.hypot(fx, fy * stretch); r[0, 0] = 1
    n = np.real(np.fft.ifft2(spectrum * np.where(r < 2, 0, r ** -1.75))); return (n - n.min()) / (n.max() - n.min())


def bank(seed, rise):
    n = noise(seed, .55)[:H]; depth = np.linspace(0, 1, H)[:, None]
    # Lumpy tops, solid further down.
    body = np.clip((n * 1.25 + depth * 1.35 - rise) * 1.9, 0, 1) * np.clip(depth * 7, 0, 1)
    alpha = np.floor(body * 6 + .5) / 6
    # Light catches the upper side of each lump.
    lit = np.clip(.55 + (np.roll(n, -3, 0) - np.roll(n, 3, 0)) * 3.2, 0, 1) * (1 - .3 * depth); lit = np.floor(lit * 6 + .5) / 6
    out = np.zeros((H, W, 4), np.uint8); out[..., :3] = (70 + 185 * lit)[..., None]; out[..., 3] = alpha * 255
    return Image.fromarray(out, "RGBA")


sheet = Image.new("RGBA", (W, H * 3))
for k, (seed, rise) in enumerate(((3, .72), (11, .88), (24, 1.05))): sheet.paste(bank(seed, rise), (0, k * H))
(ASSETS / "effects").mkdir(exist_ok=True); sheet.save(ASSETS / "effects/smoke.png")
