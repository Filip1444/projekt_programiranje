"""Import unmodified Ansimuz player PNGs from the public CC0 archives."""
from pathlib import Path
from zipfile import ZipFile
from urllib.request import Request, urlopen
import hashlib
import json

ROOT = Path(__file__).resolve().parents[1]
DEST = ROOT / 'rooftop-pursuit/global/assets/vendor/ansimuz-runners'
CACHE = ROOT / 'tools/asset-downloads'
PACKS = {
    'gunner': ('warped-city-2', 'https://opengameart.org/content/warped-city-2',
               'https://opengameart.org/sites/default/files/cyberpunk_city_2_files.zip',
               'cyberpunk city 2 files/Sprites/Player/'),
    'explorer': ('warped-caves', 'https://opengameart.org/content/warped-caves-pixel-art-pack',
                 'https://opengameart.org/sites/default/files/warped-files.zip',
                 'warped-files/PNG/sprites/player/'),
    'detective': ('sideview-sci-fi', 'https://opengameart.org/content/sideview-sci-fi-patreon-collection',
                  'https://opengameart.org/sites/default/files/Sideview%20Sci-Fi%20-%20Patreon%20Collection.zip',
                  'Sideview Sci-Fi - Patreon Collection/Sprites/cyberpunk-detective/PNG/sprites/'),
}

def series(folder, stem, count, start=1):
    return [f'{folder}/{stem}{i}.png' for i in range(start, start + count)]

def main():
    CACHE.mkdir(parents=True, exist_ok=True)
    DEST.mkdir(parents=True, exist_ok=True)
    sources = {}
    for model, (archive_name, page, url, prefix) in PACKS.items():
        archive_path = CACHE / (archive_name + '.zip')
        if not archive_path.exists():
            with urlopen(Request(url, headers={'User-Agent': 'Breakline asset importer'}), timeout=60) as response:
                archive_path.write_bytes(response.read())
        with ZipFile(archive_path) as archive:
            imported = 0
            for item in archive.infolist():
                if item.filename.startswith(prefix) and item.filename.lower().endswith('.png'):
                    relative = Path(item.filename[len(prefix):])
                    target = (DEST / model / relative).resolve()
                    if not target.is_relative_to(DEST.resolve()):
                        raise ValueError('Archive path escapes asset directory')
                    target.parent.mkdir(parents=True, exist_ok=True)
                    target.write_bytes(archive.read(item))
                    imported += 1
                elif not item.filename.startswith('__MACOSX/') and item.filename.endswith('/public-license.txt'):
                    (DEST / model).mkdir(parents=True, exist_ok=True)
                    (DEST / model / 'public-license.txt').write_bytes(archive.read(item))
            sources[model] = {'author': 'Luis Zuno / Ansimuz', 'source': page, 'license': 'CC0',
                              'archive': 'tools/asset-downloads/' + archive_path.name,
                              'sha256': hashlib.sha256(archive_path.read_bytes()).hexdigest(), 'png_count': imported}
    clips = {
        'biker': {
            'idle': series('gunner/Idle', 'Idle', 4), 'run': series('gunner/Run', 'Run', 8),
            'slide': series('gunner/Duck', 'Duck', 4), 'jump': series('gunner/Jump', 'Jump', 7),
            'hurt': series('gunner/Hurt', 'Hurt', 1, 2), 'climb': series('gunner/Jump', 'Jump', 1, 3),
            'kick': series('gunner/Jump', 'Jump', 3, 3), 'armed': series('gunner/Run', 'Run', 8),
            'shoot': series('gunner/Shoot', 'Shoot', 3),
        },
        'punk': {
            'idle': series('explorer/player-idle', 'player-idle-', 4),
            'run': series('explorer/player-run', 'player-run-', 10),
            'slide': ['explorer/player-duck/player-duck.png'],
            'jump': series('explorer/player-jump', 'player-jump-', 6),
            'hurt': series('explorer/player-hurt', 'player-hurt-', 2),
            'climb': ['explorer/player-cling/player-cling.png'],
            'kick': series('explorer/player-jump', 'player-jump-', 3, 3),
            'armed': series('explorer/player-run-shot', 'player-run-shot-', 10),
            'shoot': series('explorer/player-stand', 'player-stand-', 3),
        },
        'cyborg': {
            'idle': series('detective/walk', 'Layer-', 1), 'run': series('detective/walk', 'Layer-', 6),
            'slide': series('detective/crouch', 'Layer-', 6), 'jump': series('detective/walk', 'Layer-', 1, 3),
            'hurt': series('detective/walk', 'Layer-', 1), 'climb': series('detective/walk', 'Layer-', 1, 3),
            'kick': series('detective/punch', 'Layer-', 4), 'armed': series('detective/gun-walk', 'Layer-', 6),
            'shoot': series('detective/shot', 'Layer-', 3),
        },
    }
    for poses in clips.values():
        for files in poses.values():
            for file in files:
                if not (DEST / file).is_file():
                    raise FileNotFoundError(file)
    (DEST / 'manifest.json').write_text(json.dumps({'sources': sources, 'clips': clips}, indent=2), encoding='utf-8')
    print('Imported Ansimuz gunner, explorer and detective; all animation references verified.')

if __name__ == '__main__':
    main()
