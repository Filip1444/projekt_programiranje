"""Run the bundled engine with all writable runtime paths inside this workspace."""
from pathlib import Path
import os
import subprocess
import sys

workspace = Path(__file__).resolve().parent.parent
runtime = workspace / "artifacts" / "runtime"
environment = os.environ.copy()
for name, leaf in (("APPDATA", "appdata"), ("LOCALAPPDATA", "localappdata"), ("TEMP", "temp"), ("TMP", "temp")):
    folder = runtime / leaf
    folder.mkdir(parents=True, exist_ok=True)
    environment[name] = str(folder)
environment["__GL_SHADER_DISK_CACHE"] = "0"
engine = workspace / "tools" / "godot" / "Godot_v4.7.2-stable_win64_console.exe"
raise SystemExit(subprocess.call([str(engine), *sys.argv[1:]], cwd=workspace, env=environment))
