#!/bin/bash
# Baut das installierbare Paket pixelkatze-<Version>.plasmoid
set -eu
cd "$(dirname "$0")"
V=$(python3 -c 'import json;print(json.load(open("package/metadata.json"))["KPlugin"]["Version"])')
python3 - "$V" <<'P'
import sys,zipfile,pathlib
with zipfile.ZipFile(f'pixelkatze-{sys.argv[1]}.plasmoid','w',zipfile.ZIP_DEFLATED) as z:
    for p in sorted(pathlib.Path('package').rglob('*')):
        if p.is_file(): z.write(p,p.relative_to('package'))
P
echo "pixelkatze-$V.plasmoid"
