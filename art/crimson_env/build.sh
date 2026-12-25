#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
python3 forge.py
g=${GODOT:-godot}
"$g" --headless --path ../../game --script "$PWD/bake.gd"
blender -b --factory-startup --python-exit-code 1 -P studio.py -- --create
blender -b court.blend --python-exit-code 1 -P studio.py
"$g" --headless --path ../../game --script "$PWD/verify.gd" -- "$PWD/court.glb"
python3 - <<'PY'
from pathlib import Path
import json
root = Path('../../game/crimson_env')
meta = root/'build.json'
for name,item in json.loads(meta.read_text()).items():
    for key in ['near','far']:
        for i,n in enumerate(item[key]):
            if n:
                (root/f'{name}_{key}{i}.bin').unlink()
meta.unlink()
PY
