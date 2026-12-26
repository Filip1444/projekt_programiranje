"""Make the demo video: film the shots in Godot, then edit them to the soundtrack.

    py scripts/export-demo.py --film   films the shots again, then edits
    py scripts/export-demo.py          edits the shots already filmed
    py scripts/export-demo.py --sound  only mixes the sound again

Needs ffmpeg on PATH, Pillow and numpy. Everything goes to artifacts/trailer.
"""
from concurrent.futures import ProcessPoolExecutor, ThreadPoolExecutor
from pathlib import Path
import subprocess
import sys
import wave

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "artifacts/trailer"
RAW = OUT / "raw"
GAME = ROOT / "rooftop-pursuit"
VENDOR = GAME / "global/assets/vendor"
FPS, W, H, RATE = 60, 1920, 1080, 48000
LEVEL = "alimiter=limit=0.6:level=false:attack=4:release=80"  # Room for the peaks AAC adds.
INK, CREAM, MINT, PINK = (4, 6, 16), (228, 238, 255), (62, 244, 242), (255, 62, 110)

# Folder: what global/tests/record_demo.gd films. Shots follow each other in one folder.
FILM = {
    "c0": "0 8150:4.5 18550:4.5 35200:4.5", "c1": "1 13900:2.5 35000:2.5 36400:3 53150:4.5",
    "c2": "2 12850:3 23800:3 35900:3.5", "c3": "3 22950:4.5 35450:2.5 51300:3.5",
    "c4": "4 3650:4.5 35900:3.5", "c5": "5 18450:4.5 46350:3 57450:3",
    "c6": "6 24000:4.5",
    "r1": "run vesper 101 1250:4.5", "r2": "run hush 202 8900:4.5",
}
VESPER, TETHER, HUSH = (255, 122, 102), (246, 183, 60), (213, 139, 255)
CINDER, PARITY, SWITCH = (255, 138, 46), (79, 211, 204), (255, 143, 200)

# The final boss is left out on purpose: no H.E.X.A in the video.
# The soundtrack is 120 BPM, so a bar is two seconds and every cut is on a beat.
# (seconds, "card", words, accent words) or (seconds, folder, first frame, options)
EDIT = [
    (2, "card", "THE CITY PREDICTS EVERYONE", "EVERYONE"),
    (4, "c0", 3, {"crop": (60, 176, 800)}),
    (2, "card", "IT ERASES THE ONES IT CAN'T", "ERASES"),
    (2, "c0", 545, {"crop": (270, 92, 940)}),
    (4, "logo", "", ""),
    (4, "c0", 272, {"title": ("1", "THE LOWLINE", "VESPER", VESPER)}),
    (2, "c1", 3, {"title": ("2", "THE SPAN", "TETHER", TETHER)}),
    (2, "c1", 495, {}),
    (2, "c2", 12, {"title": ("3", "SIGNAL WARD", "HUSH", HUSH)}),
    (2, "c2", 185, {}),
    (4, "c3", 3, {"title": ("4", "THE FOUNDRY", "CINDER", CINDER)}),
    (4, "c4", 25, {"title": ("5", "THE ARCHIVE", "VESPER", VESPER)}),
    (4, "c5", 3, {"title": ("6", "SKYBRIDGE", "PARITY", PARITY)}),
    (4, "c6", 3, {"title": ("7", "BLACKOUT", "ALL OF THEM", SWITCH)}),
    (2, "card", "SIX MACHINES STAND IN THE WAY", "SIX MACHINES"),
    (2, "c0", 650, {}),
    (2, "c1", 345, {}),
    (2, "c2", 434, {}),
    (1, "c3", 315, {}),
    (1, "c3", 490, {}),
    (2, "c4", 354, {}),
    (2, "c5", 290, {}),
    (2, "c5", 500, {}),
    (2, "card", "OR JUST KEEP RUNNING", "KEEP RUNNING"),
    (4, "r1", 15, {"title": ("", "ENDLESS RUN", "A NEW ROUTE EVERY TIME", MINT)}),
    (4, "r2", 15, {}),
    (6, "end", "", ""),
]


def film(name):
    folder = RAW / name
    folder.mkdir(parents=True, exist_ok=True)
    for old in folder.glob("f*.*"):
        old.unlink()
    result = subprocess.run(
        [sys.executable, str(ROOT / "scripts/run-godot.py"), "--path", "rooftop-pursuit", "--write-movie", str(folder / "f.png"),
         "--fixed-fps", str(FPS), "--disable-vsync", "--script", "global/tests/record_demo.gd", "--", "shots", *FILM[name].split()],
        cwd=ROOT, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=600)
    log = result.stdout + result.stderr
    (RAW / f"{name}.log").write_text(log, encoding="utf-8")
    shots = [line for line in log.splitlines() if line.startswith("SHOT")]
    if "SCRIPT ERROR" in log or len(shots) != FILM[name].count(":") or not all(s.endswith("running") for s in shots):
        raise SystemExit(f"Filming {name} failed; see {RAW / name}.log")


def font(size, bold=True):
    return ImageFont.truetype(str(VENDOR / "rajdhani" / ("Rajdhani-Bold.ttf" if bold else "Rajdhani-SemiBold.ttf")), size)


def spaced(draw, at, words, face, fill, gap):
    x, y = at
    for letter in words:
        draw.text((x, y), letter, font=face, fill=fill)
        x += face.getlength(letter) + gap
    return x - gap


def width_of(words, face, gap):
    return sum(face.getlength(letter) + gap for letter in words) - gap


def split(layer, by):
    """Pull the color channels of an RGBA layer apart, like the game's own titles."""
    if by < 1:
        return layer
    r, g, b, a = layer.split()
    left, right = ImageChops.offset(a, -by, 0), ImageChops.offset(a, by, 0)
    out = Image.merge("RGBA", (*[Image.new("L", layer.size, c) for c in PINK], left))
    out = Image.alpha_composite(out, Image.merge("RGBA", (*[Image.new("L", layer.size, c) for c in MINT], right)))
    return Image.alpha_composite(out, layer)


def ease(t):
    return 1 - (1 - min(1, max(0, t))) ** 3


def shown(name, at):
    return Image.open(RAW / name / f"f{at:08d}.png").convert("RGB")


def enlarge(frame, crop=None):
    # Double the pixels first so they stay square and sharp, then fit the page.
    if crop:
        x, y, w = crop
        frame = frame.crop((round(x), round(y), round(x + w), round(y + w * 9 / 16)))
    scale = 3 if crop else 2
    frame = frame.resize((frame.width * scale, frame.height * scale), Image.NEAREST)
    return frame.resize((W, H), Image.BOX if not crop else Image.LANCZOS)


def card(words, accent):
    face, gap = font(104), 7
    layer = Image.new("RGBA", (W, H))
    draw = ImageDraw.Draw(layer)
    x = (W - width_of(words, face, gap)) / 2
    before, after = words.split(accent)
    for part, color in ((before, CREAM), (accent, PINK), (after, CREAM)):
        if part:
            x = spaced(draw, (x, 470), part, face, color + (255,), gap) + gap
    return layer


def title(number, name, who, color):
    layer = Image.new("RGBA", (W, H))
    draw = ImageDraw.Draw(layer)
    wide = max(width_of(name, font(84), 4), width_of(who, font(38), 6)) + (90 if number else 0) + 90
    draw.polygon([(0, 58), (wide + 50, 58), (wide, 214), (0, 214)], fill=INK + (205,))
    draw.line([(0, 214), (wide, 214), (wide + 50, 58)], fill=color + (255,), width=4)
    x = 64
    if number:
        draw.text((x, 58), number, font=font(130), fill=color + (255,))
        x += 90
    spaced(draw, (x, 66), name, font(84), CREAM + (255,), 4)
    spaced(draw, (x + 2, 156), who, font(38), color + (255,), 6)
    return layer


def logo(width):
    art = Image.open(GAME / "global/assets/branding/night-velocity.png").convert("RGBA").crop((40, 150, 2140, 600))
    return art.resize((width, round(width * art.height / art.width)), Image.LANCZOS)


def segment(index):
    seconds, kind, first, extra = EDIT[index]
    frames = int(seconds * FPS)
    path = OUT / "parts" / f"{index:02d}.mkv"
    pipe = subprocess.Popen(
        ["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
         "-c:v", "libx264", "-preset", "ultrafast", "-qp", "0", "-threads", "2", str(path)], stdin=subprocess.PIPE)
    if kind == "card":
        layer = card(first, extra)
    elif kind in ("logo", "end"):
        art = logo(1240)
    elif extra.get("title"):
        layer = title(*extra["title"])
    for n in range(frames):
        t = n / FPS
        if kind == "card":
            page = Image.new("RGB", (W, H), INK)
            out = seconds - t
            by = int(26 * (1 - ease(t / 0.3)) + 40 * (1 - min(1, out / 0.1)))
            words = split(layer, by)
            page.paste(words, (0, 0), words)
            draw = ImageDraw.Draw(page)
            half = 560 * ease(t / 0.5)
            draw.line([(W / 2 - half, 606), (W / 2 + half, 606)], fill=MINT, width=4)
        elif kind in ("logo", "end"):
            behind = shown("r1", 20 + n // 2) if kind == "logo" else shown("r2", 90 + n // 2)
            behind = behind.resize((480, 270), Image.BILINEAR).filter(ImageFilter.GaussianBlur(5)).resize((W, H), Image.BILINEAR)
            page = Image.blend(Image.new("RGB", (W, H), INK), behind, 0.4)
            size = 1 + 0.18 * (1 - ease(t / 0.35)) + 0.012 * t
            layer = Image.new("RGBA", (W, H))
            big = art.resize((round(art.width * size), round(art.height * size)), Image.BILINEAR)
            layer.paste(big, ((W - big.width) // 2, (500 if kind == "logo" else 440) - big.height // 2))
            layer = split(layer, int(34 * (1 - ease(t / 0.4))))
            page.paste(layer, (0, 0), layer)
            if kind == "end":
                draw = ImageDraw.Draw(page)
                for words, y, face, gap, color, start in (
                    ("NOBODY PREDICTS YOU", 668, font(62), 12, MINT, 1.0),
                    ("MUSIC  SCI_FI_PLATFORMER02 BY PASCAL BELISLE / THETOADZ     SOUNDS  ANSIMUZ, KENNEY     FONT  RAJDHANI", 986, font(26, False), 2, (155, 178, 203), 2.0)):
                    glow = ease((t - start) / 0.5)
                    if glow > 0:
                        tone = tuple(round(INK[i] + (color[i] - INK[i]) * glow) for i in range(3))
                        spaced(draw, ((W - width_of(words, face, gap)) / 2, y), words, face, tone, gap)
        else:
            page = enlarge(shown(kind, first + n), extra.get("crop"))
            if extra.get("title") and t < 3.2:
                enter = ease(t / 0.3) - ease((t - min(seconds, 3.2) + 0.25) / 0.25)
                moved = Image.new("RGBA", (W, H))
                moved.paste(layer, (round(-900 * (1 - enter)), 0))
                page.paste(moved, (0, 0), moved)
        # A short flash where the music comes back in, and a fade at the very end.
        flash = 1 - t / 0.25 if kind in ("logo", "end") else 0
        if flash > 0:
            page = Image.blend(page, Image.new("RGB", (W, H), CREAM), flash * 0.85)
        if kind == "end" and seconds - t < 1:
            page = Image.blend(Image.new("RGB", (W, H)), page, max(0, seconds - t))
        pipe.stdin.write(page.tobytes())
    pipe.stdin.close()
    if pipe.wait():
        raise RuntimeError(f"ffmpeg failed on part {index}")
    return path


def sound(path, low=None):
    chain = ["-af", f"lowpass=f={low},lowpass=f={low}"] if low else []
    data = subprocess.run(["ffmpeg", "-v", "error", "-i", str(path), *chain, "-ac", "2", "-ar", str(RATE), "-f", "f32le", "-"], capture_output=True, check=True).stdout
    return np.frombuffer(data, np.float32).reshape(-1, 2).copy()


def soundtrack():
    starts = np.cumsum([0] + [part[0] for part in EDIT])
    total = int(starts[-1] * RATE)
    track = VENDOR / "warped-city/warped city files/demo/assets/sounds/sci_fi_platformer02.ogg"
    full, muffled = sound(track)[:total], sound(track, 320)[:total]
    # The music is muffled until the logo.
    at = {kind: starts[i] for i, (_, kind, _, _) in enumerate(EDIT) if kind in ("logo", "end")}
    clear = np.ones(total)
    clear[:int(at["logo"] * RATE)] = 0
    smooth = np.ones(960) / 960
    clear = np.convolve(clear, smooth, "same")[:, None]
    mix = (full * clear + muffled * 0.55 * (1 - clear)) * 0.5
    filmed = {}
    for i, (seconds, kind, first, _) in enumerate(EDIT):
        if not (RAW / kind).is_dir():
            continue
        if kind not in filmed:
            filmed[kind] = sound(RAW / kind / "f.wav")
        clip = filmed[kind][int(first / FPS * RATE):][:int(seconds * RATE)].copy()
        fade = np.linspace(0, 1, 480)[:, None]
        clip[:480] *= fade
        clip[-480:] *= fade[::-1]
        begin = int(starts[i] * RATE)
        mix[begin:begin + len(clip)] += clip * 2.2
    effects = {name: sound(GAME / f"global/assets/effects/{name}.wav") for name in ("boom", "slam", "riser")}

    def hit(name, when, volume):
        begin = int(when * RATE)
        clip = effects[name][:max(0, total - begin)]
        mix[begin:begin + len(clip)] += clip * volume

    for i, (_, kind, _, _) in enumerate(EDIT):
        if kind == "card":
            hit("slam", starts[i], 0.4)
    hit("boom", at["logo"], 0.6)
    hit("boom", at["end"], 0.6)
    long = len(effects["riser"]) / RATE
    hit("riser", max(0, at["logo"] - long), 0.4)
    end = np.ones(total)
    end[-2 * RATE:] = np.linspace(1, 0, 2 * RATE) ** 1.5
    mix *= end[:, None]
    path = OUT / "parts/mix.wav"
    with wave.open(str(path), "wb") as file:
        file.setnchannels(2)
        file.setsampwidth(2)
        file.setframerate(RATE)
        # Rounds off peaks instead of clipping them.
        file.writeframes((np.tanh(mix) * 32000).astype("<i2").tobytes())
    return path


def main():
    (OUT / "parts").mkdir(parents=True, exist_ok=True)
    video = OUT / "BREAKLINE-demo.mp4"
    if "--sound" in sys.argv:
        mixed, fresh = soundtrack(), OUT / "parts/remixed.mp4"
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(video), "-i", str(mixed), "-map", "0:v", "-map", "1:a", "-c:v", "copy",
                        "-af", LEVEL, "-ar", str(RATE), "-c:a", "aac", "-b:a", "256k", "-movflags", "+faststart", str(fresh)], check=True)
        fresh.replace(video)
        print(video)
        return
    if "--film" in sys.argv:
        with ThreadPoolExecutor(3) as pool:
            list(pool.map(film, FILM))
    with ProcessPoolExecutor(6) as pool:
        parts = list(pool.map(segment, range(len(EDIT))))
    mixed = soundtrack()
    listing = OUT / "parts/list.txt"
    listing.write_text("".join(f"file '{part.name}'\n" for part in parts))
    subprocess.run(
        ["ffmpeg", "-v", "error", "-y", "-f", "concat", "-i", str(listing), "-i", str(mixed),
         "-vf", "scale=out_color_matrix=bt709:out_range=tv,format=yuv420p", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709",
         "-c:v", "libx264", "-preset", "medium", "-crf", "17", "-af", LEVEL, "-ar", str(RATE),
         "-c:a", "aac", "-b:a", "256k", "-movflags", "+faststart", "-shortest", str(video)], check=True)
    print(video)


if __name__ == "__main__":
    main()
