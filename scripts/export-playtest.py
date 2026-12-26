"""Build the Windows playtest: one zip with the game, a short readme and the licenses.

    py scripts/export-playtest.py

Needs the official 4.7.2 export templates (.tpz) and SHA512-SUMS.txt in tools/godot.
Everything goes to artifacts/playtest.
"""
import hashlib
from pathlib import Path
import re
import shutil
import subprocess
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT / "rooftop-pursuit"
VENDOR = GAME / "global/assets/vendor"
TEMPLATES = ROOT / "tools/godot/Godot_v4.7.2-stable_export_templates.tpz"
OUT = ROOT / "artifacts/playtest"
# Packs the game no longer uses stay in the repository, but not in the build.
USED = ("rajdhani", "warped-city", "ui-audio", "impact-sounds", "music-jingles")
CREDITED = USED + ("warden-mech",)


def engine(*args):
    run = subprocess.run([sys.executable, str(ROOT / "scripts/run-godot.py"), *map(str, args)],
                         cwd=ROOT, capture_output=True, text=True, encoding="utf-8", errors="replace")
    log = run.stdout + run.stderr
    if run.returncode or "ERROR" in log:
        raise SystemExit(log)


def template():
    expected = next(line.split()[0] for line in TEMPLATES.with_name("SHA512-SUMS.txt").read_text(encoding="utf-8").splitlines()
                    if line.endswith(TEMPLATES.name))
    with TEMPLATES.open("rb") as file:
        if hashlib.file_digest(file, "sha512").hexdigest() != expected:
            raise SystemExit("The export template archive does not match the official SHA-512 checksum.")
    path = OUT / "template.exe"
    with zipfile.ZipFile(TEMPLATES) as archive, archive.open("templates/windows_release_x86_64.exe") as source, path.open("wb") as target:
        shutil.copyfileobj(source, target)
    return path


def preset(base):
    unused = [f"global/assets/vendor/{folder.name}/*" for folder in VENDOR.iterdir() if folder.is_dir() and folder.name not in USED]
    left_out = ",".join(["global/tests/*", "chapter_*/tests/*", "global/assets/vendor/warped-city/__MACOSX/*", *sorted(unused)])
    return "\n".join([
        "[preset.0]", 'name="Playtest"', 'platform="Windows Desktop"', "runnable=true", 'export_filter="all_resources"',
        'include_filter=""', f'exclude_filter="{left_out}"', "", "[preset.0.options]",
        f'custom_template/release="{base.as_posix()}"', "binary_format/embed_pck=true", 'binary_format/architecture="x86_64"',
        "debug/export_console_wrapper=0", "codesign/enable=false", "application/modify_resources=true",
        'application/icon="res://icon.svg"', 'application/product_name="BREAKLINE"', 'application/file_description="BREAKLINE"',
        'application/file_version="0.1.0.0"', 'application/product_version="0.1.0.0"', ""])


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    version = re.search(r'config/version="(.+)"', (GAME / "project.godot").read_text(encoding="utf-8"))[1]
    name = "BREAKLINE-" + version.replace(" ", "-")
    presets, exe, licenses = GAME / "export_presets.cfg", OUT / "BREAKLINE.exe", OUT / "GODOT-LICENSES.txt"
    if presets.exists():
        raise SystemExit("rooftop-pursuit/export_presets.cfg already exists; move it away first.")
    presets.write_text(preset(template()), encoding="utf-8")
    try:
        engine("--headless", "--path", GAME, "--import")
        engine("--headless", "--path", GAME, "--export-release", "Playtest", exe)
    finally:
        presets.unlink()
    engine("--headless", "--path", GAME, "--script", ROOT / "scripts/godot-licenses.gd", "--", licenses.as_posix())
    data = exe.read_bytes()
    if data[:2] != b"MZ" or data[-4:] != b"GDPC":
        raise SystemExit("The exported game has no embedded data.")
    package = OUT / f"{name}.zip"
    with zipfile.ZipFile(package, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as archive:
        archive.write(exe, f"{name}/BREAKLINE.exe")
        archive.writestr(f"{name}/README.txt", (ROOT / "scripts/playtest-readme.txt").read_text(encoding="utf-8").replace("\n", "\r\n"))
        archive.write(licenses, f"{name}/licenses/GODOT-LICENSES.txt")
        archive.write(GAME / "global/assets/README.md", f"{name}/licenses/ASSET-CREDITS.md")
        for folder in CREDITED:
            for path in (VENDOR / folder).rglob("*.txt"):
                if ("license" in path.name.lower() or path.name == "OFL.txt") and "__MACOSX" not in path.parts:
                    archive.write(path, f"{name}/licenses/{folder}/{path.name}")
    print(f"{package}  {package.stat().st_size / 1e6:.0f} MB")
    print(hashlib.sha256(package.read_bytes()).hexdigest())


if __name__ == "__main__":
    main()
