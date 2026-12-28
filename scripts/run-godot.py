"""Run the bundled engine with all writable runtime paths inside this workspace."""
from pathlib import Path
import os
import subprocess
import sys
import time

workspace = Path(__file__).resolve().parent.parent
runtime = workspace / "artifacts" / "runtime"
environment = os.environ.copy()
for name, leaf in (("APPDATA", "appdata"), ("LOCALAPPDATA", "localappdata"), ("TEMP", "temp"), ("TMP", "temp")):
    folder = runtime / leaf
    folder.mkdir(parents=True, exist_ok=True)
    environment[name] = str(folder)
environment["__GL_SHADER_DISK_CACHE"] = "0"
for folder in ("artifacts", "tools"):
    # The project is the whole workspace; the engine must not import these.
    if (workspace / folder).is_dir():
        (workspace / folder / ".gdignore").touch()
engine = workspace / "tools" / "godot" / "Godot_v4.7.2-stable_win64_console.exe"
args = sys.argv[1:]
if args[:1] == ["--release-exe"]:
    if len(args) < 2:
        raise SystemExit("Pass a workspace executable after --release-exe.")
    engine = (workspace / args[1]).resolve()
    if not engine.is_relative_to(workspace) or engine.suffix.lower() != ".exe" or not engine.is_file():
        raise SystemExit("--release-exe requires an existing .exe inside the workspace.")
    args = args[2:]
if "--script" in args:
    # The game starts in fullscreen. Tests and tools must not take over the screen.
    args = ["--windowed", *args]
lock = runtime / "import.lock"
if "--import" in args:
    # Only one import at a time; a lock older than three minutes was left by a crash.
    while True:
        try:
            os.close(os.open(lock, os.O_CREAT | os.O_EXCL))
            break
        except FileExistsError:
            try:
                if time.time() - lock.stat().st_mtime > 180:
                    lock.unlink()
            except FileNotFoundError:
                pass
            time.sleep(0.5)
try:
    code = subprocess.call([str(engine), *args], cwd=workspace, env=environment)
finally:
    if "--import" in args:
        lock.unlink(missing_ok=True)
raise SystemExit(code)
