"""Fetch Ansimuz's CC0 collection and retain only the Warden mech and blast frames."""
from pathlib import Path
from urllib.request import urlopen, Request
from zipfile import ZipFile
import io

ROOT = Path(__file__).resolve().parents[1]
DEST = ROOT / "rooftop-pursuit/global/assets/vendor/warden-mech"
URL = "https://opengameart.org/sites/default/files/Sideview%20Sci-Fi%20-%20Patreon%20Collection.zip"

def extract(data):
    DEST.mkdir(parents=True, exist_ok=True)
    with ZipFile(io.BytesIO(data)) as archive:
        for item in archive.infolist():
            name = item.filename
            if name.startswith("__MACOSX/"):
                continue
            if "/mech-unit/sprites/mech-unit-export" in name and name.endswith(".png"):
                (DEST / Path(name).name.replace("mech-unit-export", "mech-")).write_bytes(archive.read(item))
            elif "/Explosion/sprites/explosion-animation" in name and name.endswith(".png"):
                (DEST / Path(name).name.replace("explosion-animation", "blast-")).write_bytes(archive.read(item))
            elif name.endswith("/public-license.txt"):
                (DEST / "public-license.txt").write_bytes(archive.read(item))

if __name__ == "__main__":
    cached = DEST / "source.zip"
    extract(cached.read_bytes() if cached.exists() else urlopen(Request(URL, headers={"User-Agent": "Breakline asset importer"}), timeout=60).read())
