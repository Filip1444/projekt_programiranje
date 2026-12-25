"""Encode and verify the Godot gameplay overview, with navigable MP4 chapters."""
import json
from pathlib import Path
import re
import shutil
import subprocess


ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "artifacts" / "overview-video"
MASTER = OUT / "breakline-overview-master.avi"
VIDEO = OUT / "BREAKLINE-gameplay-overview.mp4"
MUSIC = ROOT / "rooftop-pursuit/assets/vendor/warped-city/warped city files/demo/assets/sounds/sci_fi_platformer02.ogg"
FFMPEG = Path(shutil.which("ffmpeg") or "ffmpeg")
FFPROBE = FFMPEG.with_name("ffprobe.exe")
CAPTURE_SCRIPT = ROOT / "rooftop-pursuit/tests/overview_video.gd"


def run(args, log):
    with (OUT / log).open("w", encoding="utf-8") as output:
        subprocess.run([str(arg) for arg in args], stdout=output, stderr=subprocess.STDOUT, check=True)


def main():
    sections = re.findall(r'^\s*\["([a-z]+)", (\d+), "([^"]+)", "([^"]+)"\],$', CAPTURE_SCRIPT.read_text(encoding="utf-8"), re.M)
    if not sections:
        raise ValueError("No sections found in the capture script")
    chapters = OUT / "chapters.ffmetadata"
    timeline = []
    with chapters.open("w", encoding="utf-8") as metadata:
        metadata.write(";FFMETADATA1\n")
        duration = 0
        for key, seconds, title, caption in sections:
            start = duration
            duration += int(seconds)
            safe_title = title.replace("&", r"\&")
            metadata.write(f"[CHAPTER]\nTIMEBASE=1/1000\nSTART={start * 1000}\nEND={duration * 1000}\ntitle={safe_title}\n")
            timeline.append({"id": key, "start": start, "end": duration, "title": title, "caption": caption})
    audio = (
        f"[0:a]volume=0.90,afade=t=out:st={duration - 2}:d=2[sfx];"
        f"[1:a]atrim=duration={duration},asetpts=PTS-STARTPTS,volume=0.21,"
        f"afade=t=in:st=0:d=0.45,afade=t=out:st={duration - 2.5}:d=2.5[music];"
        "[sfx][music]amix=inputs=2:duration=first:normalize=0,alimiter=limit=0.9[audio]"
    )
    run([
        FFMPEG, "-hide_banner", "-y", "-i", MASTER, "-stream_loop", "-1", "-i", MUSIC,
        "-f", "ffmetadata", "-i", chapters, "-filter_complex", audio,
        "-map", "0:v:0", "-map", "[audio]", "-map_chapters", "2", "-t", duration,
        "-c:v", "libx264", "-preset", "fast", "-crf", "19", "-pix_fmt", "yuv420p",
        "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart",
        "-metadata", "title=BREAKLINE | Gameplay Overview",
        "-metadata", "comment=Captured in Godot from scripted inputs and selected starting positions. Music by Pascal Belisle / thetoadz.",
        VIDEO,
    ], "encoding.log")

    info = json.loads(subprocess.check_output([
        str(FFPROBE), "-v", "error", "-show_streams", "-show_format", "-show_chapters", "-of", "json", str(VIDEO)
    ], text=True))
    video = next(stream for stream in info["streams"] if stream["codec_type"] == "video")
    assert (video["codec_name"], video["width"], video["height"], video["r_frame_rate"]) == ("h264", 1280, 720, "60/1")
    assert abs(float(info["format"]["duration"]) - duration) < 0.1
    assert any(stream["codec_name"] == "aac" for stream in info["streams"])
    assert len(info["chapters"]) == len(timeline)
    info["timeline"] = timeline
    (OUT / "metadata.json").write_text(json.dumps(info, indent=2), encoding="utf-8")
    selection = "+".join(f"eq(n,{(item['start'] + 1) * 60})" for item in timeline)
    run([
        FFMPEG, "-hide_banner", "-y", "-i", VIDEO, "-vf",
        f"select='{selection}',scale=320:180,tile=4x7:padding=4:margin=4:color=0x070b19",
        "-frames:v", "1", "-update", "1", OUT / "contact-sheet.png",
    ], "contact-sheet.log")
    run([FFMPEG, "-hide_banner", "-i", VIDEO, "-af", "volumedetect", "-vn", "-f", "null", "-"], "audio-check.log")
    print(f"{VIDEO}\n{duration} seconds / 720p60 / {len(timeline)} chapters / {VIDEO.stat().st_size / 2**20:.1f} MiB")


if __name__ == "__main__":
    main()
