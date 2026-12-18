"""Create a static-hosting archive around a Windows export of Countdown."""
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZIP_DEFLATED, ZIP_STORED, ZipFile
import sys

root = Path(__file__).resolve().parent
game = root / 'game'
site = root / 'site'
exe = Path(sys.argv[1]).resolve()
output = root.parent / 'psx-complete-hosting.zip'
if not exe.is_file():
    raise SystemExit('Windows executable not found: ' + str(exe))

def add_tree(archive, directory, prefix):
    for file in sorted(directory.rglob('*')):
        if file.is_file() and '.godot' not in file.parts:
            archive.write(file, prefix + file.relative_to(directory).as_posix(), compress_type=ZIP_DEFLATED)

with TemporaryDirectory() as tmp:
    tmp = Path(tmp)
    source = tmp / 'Countdown-source.zip'
    builds = tmp / 'Descent-Windows.zip'
    with ZipFile(source, 'w') as archive:
        add_tree(archive, game, 'game/')
    with ZipFile(builds, 'w') as archive:
        archive.write(exe, 'Descent.exe', compress_type=ZIP_DEFLATED)
        archive.writestr('README.txt', 'Extract all files and run Descent.exe. Controls and credits are in source/game/README.txt.\n', compress_type=ZIP_DEFLATED)
    with ZipFile(output, 'w') as archive:
        archive.writestr('index.html', '<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta http-equiv="refresh" content="0; url=./site/"><title>Countdown</title></head><body><a href="./site/">Open Countdown</a></body></html>', compress_type=ZIP_DEFLATED)
        archive.writestr('README.txt', 'Extract this entire archive into your static hosting root. Open the site at / or /site/. Keep the folder structure intact.\n\nsite/ — plain HTML, CSS and JS site\nsource/game/ — Godot project\nsource/Countdown-source.zip — source download\nbuilds/Descent-Windows.zip — Windows x64 game download\n\nThe Windows game runs on a computer, not in a web browser.\n', compress_type=ZIP_DEFLATED)
        add_tree(archive, site, 'site/')
        add_tree(archive, game, 'source/game/')
        archive.write(source, 'source/Countdown-source.zip', compress_type=ZIP_STORED)
        archive.write(builds, 'builds/Descent-Windows.zip', compress_type=ZIP_STORED)
    with ZipFile(output) as archive:
        required = {'index.html', 'site/index.html', 'site/style.css', 'site/app.js', 'source/game/project.godot', 'source/Countdown-source.zip', 'builds/Descent-Windows.zip'}
        assert required.issubset(archive.namelist()), 'Package is missing files'
        assert archive.testzip() is None, 'Package contains corrupt files'
        app = archive.read('site/app.js').decode('utf-8')
        assert '../builds/Descent-Windows.zip' in app and '../source/Countdown-source.zip' in app
print('Created', output)
