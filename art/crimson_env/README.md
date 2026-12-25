# Court of Salt

Thirteen static modules for the Crimson King campaign. Copy or cherry-pick `game/crimson_env/` intact. Place the packed scenes directly in a Godot 4.8 world. Only the gallery depends on existing city code. The normal game start and campaign files are unchanged.

| Existing city arch | Court gate |
|---|---|
| [![Existing arch](shots/original.png)](shots/original.png) | [![Court gate](shots/gate.png)](shots/gate.png) |

Same gallery, camera, lighting and arch radius. [Reference board and four views](REFERENCES.md) · [Placement, performance and license manifest](MANIFEST.md)

From the repository root with Godot 4.8 stable on PATH, run

```sh
godot --headless --path game --import
godot --path game res://crimson_env/gallery.tscn
```

Left and right change views. Space swaps the gate. Escape exits. To recapture all five PNGs append `-- --capture="$PWD/art/crimson_env/shots"` to the second command.

For a 4 m wall grid, attach this to an existing Node3D setup function or use the editor equivalent.

```gdscript
var gate = preload("res://crimson_env/modules/court_gate.scn").instantiate()
add_child(gate)
for side in [-1, 1]:
    var wall = preload("res://crimson_env/modules/rampart.scn").instantiate()
    add_child(wall)
    wall.position.x = side * 4.7
```

## Editable source

Open [court.blend](court.blend) in Blender 4.3.2 with the repository layout intact. The two rows contain 13 near and 13 distant editable triangle meshes, with UVs, Pigment corner colors and node materials linking six PNGs via relative paths. Static pieces have no rigs or animation. [court.glb](court.glb) is an exchange sheet with the 13 near meshes in display positions. Reset individual transforms to place them. GLB carries pigment, normals, tangents and UVs. Remap tufa and cedar to the corresponding game .tres files when importing for PBR. Only the .scn files include collision and range switching.

Run from this directory to export an edited .blend with +Y up, active color, UVs and tangents, excluding images, Draco and animation.

```sh
blender -b court.blend --python-exit-code 1 -P studio.py
godot --headless --path ../../game --script "$PWD/verify.gd" -- "$PWD/court.glb"
```

The verification expects matching triangle counts with the baked scenes. For topology edits replace the corresponding Near or Far mesh in Godot and recheck bounds, proxies and ranges. The procedural originals are authoritative for a full rebuild. This **overwrites** the Blender file, GLB and packed scenes. Save manual edits separately first.

```sh
python3 surfaces.py
godot --headless --path ../../game --import
bash build.sh
```

Tested with Python 3.12, NumPy 2.3.5, SciPy 1.17.0 and Pillow 13.0.0. The script runs forge.py and bake.gd, constructs the Blender source, reopens it to validate links and export, then runs verify.gd to compare geometry and exercise capsule traversal.
