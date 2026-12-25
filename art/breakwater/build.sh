#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
blender -b --factory-startup --python-exit-code 1 -P yard.py
blender -b breakwater.blend --python-exit-code 1 -P export.py
"${GODOT:-godot}" --headless --path ../../game --script "$PWD/bake.gd" -- "$PWD/breakwater.glb"
"${GODOT:-godot}" --headless --fixed-fps 60 --path ../../game --script "$PWD/verify.gd"
"${GODOT:-godot}" --headless --fixed-fps 60 --path ../../game --script "$PWD/walk.gd"
