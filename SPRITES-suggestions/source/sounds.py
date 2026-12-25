"""Original sounds for H.E.X.A's entrance and end, made from noise and sine waves.
Rebuild: py SPRITES-suggestions/source/sounds.py
"""
import wave
import numpy as np
from artkit import ASSETS

RATE = 32000
rng = np.random.default_rng(6)


def low(x, hz):
    """Gentle low-pass that can sweep: hz is a number or one value per sample."""
    k = 1 - np.exp(-2 * np.pi * np.broadcast_to(hz, x.shape) / RATE); out = np.empty_like(x); y = 0.
    for i in range(len(x)): y += k[i] * (x[i] - y); out[i] = y
    return out


def save(name, x, peak=.95):
    x = np.tanh(x * 1.6); x = x / np.abs(x).max() * peak; fade = min(len(x), 400); x[-fade:] *= np.linspace(1, 0, fade)
    (ASSETS / "effects").mkdir(exist_ok=True)
    with wave.open(str(ASSETS / f"effects/{name}.wav"), "wb") as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(RATE); f.writeframes((x * 32767).astype("<i2").tobytes())


def time(seconds): return np.arange(int(RATE * seconds)) / RATE
def sweep(hz): return np.sin(2 * np.pi * np.cumsum(hz) / RATE)


t = time(.8)   # A word hits the screen: thud, metal, grit.
save("slam", 1.3 * sweep(38 + 120 * np.exp(-t * 24)) * np.exp(-t * 6) + .8 * low(rng.standard_normal(len(t)), 2600) * np.exp(-t * 26) + .18 * sum(np.sin(2 * np.pi * f * t) * np.exp(-t * d) for f, d in ((311, 9), (467, 11), (739, 15))))
t = time(.34)  # A strike: air, then a ringing edge.
save("slash", low(rng.standard_normal(len(t)), 900 + 9000 * np.exp(-((t - .06) / .05) ** 2)) * np.exp(-((t - .07) / .07) ** 2) * 1.6 + .35 * sweep(2400 - 3600 * t) * np.exp(-t * 14), .7)
t = time(2.2)  # Everything tightens before the blow.
save("riser", (.5 * sweep(70 * 2 ** (t * 1.7)) + .3 * sweep(105 * 2 ** (t * 1.7)) + .7 * low(rng.standard_normal(len(t)), 200 + 1900 * (t / 2.2) ** 2)) * (t / 2.2) ** 1.8 * (1 - .35 * np.sin(2 * np.pi * (4 + 9 * t / 2.2) * t) ** 2), .8)
t = time(4.2)  # The end of H.E.X.A.
crackle = low(rng.standard_normal(len(t)) * (rng.random(len(t)) > .995) * 14, 3200)
save("boom", 1.7 * sweep(27 + 95 * np.exp(-t * 7)) * np.exp(-t * 1.25) + 1.5 * low(rng.standard_normal(len(t)), 260 + 5200 * np.exp(-t * 5)) * np.exp(-t * 1.5) + crackle * np.exp(-t * 1.1))
