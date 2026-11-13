"""Encode the Godot trailer master, mix music, and create a visual review sheet."""
import json
from pathlib import Path
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "artifacts" / "demo-video"
FFMPEG = Path(shutil.which("ffmpeg") or "ffmpeg")
FFPROBE = FFMPEG.with_name("ffprobe.exe")
MUSIC = ROOT / "rooftop-pursuit/assets/vendor/warped-city/warped city files/demo/assets/sounds/sci_fi_platformer02.ogg"
VIDEO = OUT / "BREAKLINE-demo.mp4"


def run(args, log):
    with (OUT / log).open("w", encoding="utf-8") as output:
        subprocess.run([str(a) for a in args], stdout=output, stderr=subprocess.STDOUT, check=True)


audio = (
    "[0:a]volume=0.85,afade=t=out:st=31:d=2[sfx];"
    "[1:a]atrim=duration=33,asetpts=PTS-STARTPTS,volume=0.18,"
    "afade=t=in:st=0:d=0.6,afade=t=out:st=30.5:d=2.5[music];"
    "[sfx][music]amix=inputs=2:duration=first:normalize=0,alimiter=limit=0.9[audio]"
)
run([
    FFMPEG, "-hide_banner", "-y", "-i", OUT / "breakline-master.avi",
    "-stream_loop", "-1", "-i", MUSIC, "-filter_complex", audio,
    "-map", "0:v:0", "-map", "[audio]", "-t", "33",
    "-c:v", "libx264", "-preset", "slow", "-crf", "18", "-pix_fmt", "yuv420p",
    "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart",
    "-metadata", "title=BREAKLINE - Gameplay Demo",
    "-metadata", "comment=Actual Godot gameplay; staged inputs and course layouts. Music: sci_fi_platformer02 by Pascal Belisle / thetoadz. Full credits in accompanying README.",
    VIDEO,
], "encoding.log")

info = json.loads(subprocess.check_output([
    str(FFPROBE), "-v", "error", "-show_streams", "-show_format", "-of", "json", str(VIDEO)
], text=True))
(OUT / "metadata.json").write_text(json.dumps(info, indent=2), encoding="utf-8")
video = next(stream for stream in info["streams"] if stream["codec_type"] == "video")
assert (video["width"], video["height"], video["r_frame_rate"]) == (1280, 720, "60/1")
assert abs(float(info["format"]["duration"]) - 33) < 0.1
assert any(stream["codec_type"] == "audio" for stream in info["streams"])

moments = (1, 5, 8, 12, 15, 18, 20, 23, 26, 28, 30, 32)
selection = "+".join(f"eq(n,{second * 60})" for second in moments)
run([
    FFMPEG, "-hide_banner", "-y", "-i", VIDEO, "-vf",
    f"select='{selection}',scale=320:180,tile=4x3:padding=4:margin=4:color=0x070b19",
    "-frames:v", "1", "-update", "1", OUT / "contact-sheet.png",
], "contact-sheet.log")
run([FFMPEG, "-hide_banner", "-i", VIDEO, "-af", "volumedetect", "-vn", "-f", "null", "-"], "audio-check.log")
print(f"Created {VIDEO}")
print(f"33 seconds / 1280x720 / 60 fps / H.264 + AAC / {VIDEO.stat().st_size / 1024 / 1024:.1f} MiB")
