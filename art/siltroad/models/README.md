# Silt Road | scenery geometry

[loom.py](loom.py) generates all four original props, including the swept rope,
folded cloth, beveled frames, pottery and pigment piles. Run from the repository
root with Python 3.10+ and NumPy. Rebuilding overwrites the four generated GLBs.

```sh
python3 art/siltroad/models/loom.py
godot --headless --path game --import
```

Keep game/siltroad/models next to game/siltroad/surfaces. All glTF image paths
are relative to the GLB. Each model batches static faces by material and uses
OpenGL normal maps. Retain generated tangents and LODs during import. One meter
is one game unit, Y is up and +Z is the front. All module origins are at ground
level. They have no collision shapes or behavior.

| Key | XYZ size in meters | Source triangles | Material surfaces | Placement |
| --- | --- | ---: | ---: | --- |
| stall | 3.01 × 3.04 × 1.72 | 22,080 | 7 | Along a market edge with the hanging stamps facing the lane |
| hoist | 1.29 × 3.52 × 1.21 | 11,504 | 4 | On level planking at freight or bridge crossings |
| reeds | .86 × 1.56 × .63 | 7,100 | 4 | At a scribe’s table or behind a skiff landing |
| sun | .92 × 2.08 × .92 | 3,568 | 6 | At a turn in a processional path, visible from either direction |

```gdscript
var kit = preload("res://siltroad/models/kit.gd").new()
var display = kit.make("stall")
add_child(display)
```

Use these close-up assets selectively. Repeated rope coils and tied reed bundles
are modeled geometry, so cull distant displays and preserve clear navigation
lanes around them. Original geometry and generator follow the repository
[GNU AGPL v3.0](../../../LICENSE). No third-party mesh files were used.
