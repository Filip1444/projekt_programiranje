"""Export the archived video build with embedded Godot project packs."""
import hashlib
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tarfile
import zipfile

ROOT = Path(__file__).resolve().parents[1]
WORK = ROOT / "artifacts/platform-release"
PROJECT = WORK / "stage/rooftop-pursuit"
TEMPLATES = ROOT / "tools/godot/Godot_v4.7.2-stable_export_templates.tpz"
OUT = WORK / "downloads"


def engine(*args):
    subprocess.run([sys.executable, str(ROOT / "scripts/run-godot.py"), *map(str, args)], cwd=ROOT, check=True)


def main():
    if not (PROJECT / "project.godot").is_file():
        raise SystemExit("Extract the 55cd0c8 source archive into DEBUG/artifacts/platform-release/stage first.")
    manifest = TEMPLATES.with_name("SHA512-SUMS.txt").read_text(encoding="utf-8")
    expected = next(line.split()[0] for line in manifest.splitlines() if line.endswith(TEMPLATES.name))
    with TEMPLATES.open("rb") as f:
        if hashlib.file_digest(f, "sha512").hexdigest() != expected:
            raise SystemExit("The export template archive does not match the official SHA-512 checksum.")
    OUT.mkdir(parents=True, exist_ok=True)
    binaries = WORK / "templates"
    binaries.mkdir(exist_ok=True)
    targets = [
        ("Windows Desktop", "windows_release_x86_64.exe", OUT / "BREAKLINE.exe"),
        ("Linux", "linux_release.x86_64", WORK / "BREAKLINE.x86_64"),
    ]
    with zipfile.ZipFile(TEMPLATES) as archive:
        for _, name, _ in targets:
            with archive.open("templates/" + name) as source, (binaries / name).open("wb") as target:
                shutil.copyfileobj(source, target)
    sections = []
    for index, (platform, template, output) in enumerate(targets):
        opts = ['binary_format/embed_pck=true', 'binary_format/architecture="x86_64"',
                'debug/export_console_wrapper=0', f'custom_template/release="{(binaries / template).as_posix()}"']
        if platform == "Windows Desktop":
            opts.extend(['application/modify_resources=false', 'codesign/enable=false'])
        sections.extend([
            f"[preset.{index}]", f'name="{platform}"', f'platform="{platform}"', "runnable=true",
            'export_filter="all_resources"', 'include_filter=""', 'exclude_filter="tests/*"',
            "", f"[preset.{index}.options]", *opts, "",
        ])
    (PROJECT / "export_presets.cfg").write_text("\n".join(sections), encoding="utf-8")
    for folder in ("warped-city/__MACOSX", "ansimuz-runners", "cyberpunk-characters"):
        if (PROJECT / "assets/vendor" / folder).is_dir():
            (PROJECT / "assets/vendor" / folder / ".gdignore").touch()
    engine("--headless", "--path", PROJECT, "--editor", "--import")
    for platform, _, output in targets:
        engine("--headless", "--path", PROJECT, "--export-release", platform, output)
    linux = targets[1][2]
    with linux.open("rb") as f:
        header = f.read(20)
    assert header[:5] == b"\x7fELF\x02" and header[18:20] == b"\x3e\x00"
    executable = targets[0][2]
    with executable.open("rb") as f:
        assert f.read(2) == b"MZ"
        f.seek(60)
        pe_offset = int.from_bytes(f.read(4), "little")
        f.seek(pe_offset)
        assert f.read(6) == b"PE\x00\x00\x64\x86"
    for filename in (executable, linux):
        with filename.open("rb") as f:
            f.seek(-4, os.SEEK_END)
            assert f.read(4) == b"GDPC", f"Missing embedded project pack in {filename}"
    package_builds(executable, linux)


def package_builds(executable, linux):
    notices = {
        "GODOT-LICENSE.txt": WORK / "GODOT-LICENSE.txt",
        "GODOT-COPYRIGHT.txt": WORK / "GODOT-COPYRIGHT.txt",
        "ASSET-CREDITS.md": PROJECT / "assets/README.md",
        "docs/BREAKLINE - Tehnicka dokumentacija.docx": ROOT / "docs/global/BREAKLINE - Tehnicka dokumentacija.docx",
    }
    for folder in ("warped-city", "warden-mech", "rajdhani", "ui-audio", "impact-sounds", "music-jingles"):
        vendor = PROJECT / "assets/vendor" / folder
        for path in vendor.rglob("*.txt"):
            if "license" in path.name.lower() and "__MACOSX" not in path.parts:
                notices[f"licenses/{folder}/{path.name}"] = path
    package = OUT / "BREAKLINE-linux-x86_64.tar.gz"
    package_root = "BREAKLINE-linux-x86_64/"
    with tarfile.open(package, "w:gz", compresslevel=5) as archive:
        def mode(value):
            def set_mode(info):
                info.mode = value
                return info
            return set_mode
        archive.add(linux, arcname=package_root + linux.name, filter=mode(0o755))
        archive.add(ROOT / "docs/global/LINUX.md", arcname=package_root + "README.md", filter=mode(0o644))
        archive.add(ROOT / "docs/CHANGELOG.md", arcname=package_root + "CHANGELOG.md", filter=mode(0o644))
        for name, file in notices.items():
            archive.add(file, arcname=package_root + name, filter=mode(0o644))
    windows_package = OUT / "BREAKLINE-windows-x86_64.zip"
    with zipfile.ZipFile(windows_package, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=5) as archive:
        archive.write(executable, "BREAKLINE.exe")
        archive.write(ROOT / "docs/CHANGELOG.md", "CHANGELOG.md")
        for name, file in notices.items():
            archive.write(file, name)
    with (OUT / "SHA256SUMS.txt").open("w", encoding="ascii") as sums:
        for file in (executable, package, windows_package):
            with file.open("rb") as f:
                sums.write(f"{hashlib.file_digest(f, 'sha256').hexdigest()}  {file.name}\n")


if __name__ == "__main__":
    if sys.argv[1:] == ["--package-only"]:
        package_builds(OUT / "BREAKLINE.exe", WORK / "BREAKLINE.x86_64")
    else:
        main()
