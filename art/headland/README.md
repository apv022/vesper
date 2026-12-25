# Wreck Bay shoreline study

Use Godot 4.8 from the repository root. Run `godot --path game -- --coast-pilot` and look west from the wrecks in Saltreach. The flag changes terrain, collision and dressing only in this area. The ordinary campaign keeps its existing shore. Use a disposable save when testing the inlet.

| Time | Original | Pilot |
| --- | --- | --- |
| 09:15 | [Morning](base-morning.png) | [Morning](pilot-morning.png) |
| 16:15 | [Afternoon](base-shore.png) | [Afternoon](pilot-shore.png) |
| 16:15 at the wreck | [Port approach](base-wreck.png) | [Port approach](pilot-wreck.png) |

These are Godot player-camera captures from the main scene with identical facing, X/Z, weather and time. The small height difference follows the new ground. The shots retain the existing traveler and equipment. The original hull, distant terrain, building kit and actors remain outside this study.

## Sources and export

[Coastal Cliff 01](https://polyhaven.com/a/coastal_cliff_01) and [Coast Rocks 03](https://polyhaven.com/a/coast_rocks_03) are [CC0](https://polyhaven.com/license) scans by Rob Tuytel (photography and processing) and Rico Cilliers (cleanup). [Download URLs and SHA-256 values](sources.tsv) record the original geometry and textures. The existing rocky sand diffuse and dry mud normal used for the wet shore and ripple detail are credited in [Credits](../../Credits.md).

Blender 4.3.2 imported the glTF files, smoothed the faces and applied triangulated collapse ratios of 0.082 and 0.012. Both editable sources have packed maps. Re-export with `blender -b --python-exit-code 1 -P art/headland/export.py`. The export shapes the cliffs, tapers their ends under the bed, recalculates shading and writes tangents. Keep Godot's extracted texture files paired with each GLB.

| Mesh | Source triangles | GLB triangles | Physics triangles | Diffuse, OpenGL normal, ARM |
| --- | ---: | ---: | ---: | --- |
| headland | 461,824 | 37,869 | 1,779 | 2K |
| skerry | 813,464 | 9,761 | 1,073 | 1K |

## Reproduce on Linux

Use a graphical session for the two capture commands. Both load Vesper.tscn and shift the player into the existing campaign district. The PNGs land in the temporary data directory.

```sh
export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
godot --headless --path game --import
godot --path game --fixed-fps 24 --script "$PWD/tests/headland.gd"
godot --path game --fixed-fps 24 --script "$PWD/tests/headland.gd" -- --coast-pilot
godot --headless --path game --fixed-fps 60 --script "$PWD/tests/headland_physics.gd" -- --coast-pilot
godot --headless --path game --fixed-fps 60 --script "$PWD/tests/roads.gd" -- south --coast-pilot
```

The inlet uses the kingdom height field for both the walkable bed and water depth. Water is visual and shallow. Physics uses reduced static shells for the three cliff faces and six reefs. The smaller scattered stones and grasses are decorative.

On Linux Godot 4.8 with llvmpipe at 1280×720, the morning view reported 58,488 primitives on the original shore and 175,944 with the pilot. The scans use a 0.34 LOD bias. This is a geometry count, with physical hardware performance still unmeasured. All eight southern routes passed before the port adjustment. The Chain Lift to Wreck Bay approach was checked again after banking the south cliff. Vertical probes hit all nine shells, sampled depth reached 0.78 m, and the player walked 12.4 m west from the dry shore to y=1.30 under a mean water surface of y=1.94.
