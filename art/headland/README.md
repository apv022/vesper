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

On Linux Godot 4.8 with llvmpipe at 1280×720, the morning view reported 58,488 primitives on the original shore and 175,944 with the pilot. That earlier pass used a 0.34 LOD bias. See the [streaming pass](#streaming-pass) for the current settings. This is a geometry count, with physical hardware performance still unmeasured. All eight southern routes passed before the port adjustment. The Chain Lift to Wreck Bay approach was checked again after banking the south cliff. Vertical probes hit all nine shells, sampled depth reached 0.78 m, and the player walked 12.4 m west from the dry shore to y=1.30 under a mean water surface of y=1.94.

## Streaming pass

The pilot keeps the collision shells, pennant and water in the world. Each group of visuals loads in the background within 55 metres of its drawing range, measured from the nearest placement. The camera's far plane limits this range. Travel directly into view may block while meshes and textures load. The groups release their meshes and maps 95 metres beyond their drawing range. That extra 40 metres prevents repeated loads when crossing the boundary.

| Visuals | Maximum range | LOD bias | Imported diffuse / normal / ARM |
| --- | ---: | ---: | --- |
| Cliffs | 195 m | 0.12 | 1024 / 1024 / 512 |
| Reefs | 115 m | 0.18 | 1024 / 1024 / 512 |
| Hull and sail | 125 m | 0.32 | 1024 / 1024 / 512 |
| Rigging | 29 m | 0.26 | Shares hull scene |

Full-resolution sources remain in place. The nine imported texture files total 11,858,074 bytes, down from 27,598,094 on this Linux import. The smaller maps soften fine cliff detail up close. More aggressive mesh LOD can simplify silhouettes at distance. The water retains its one-metre wave grid where exposed. It omits cells whose four terrain corners all clear the highest wave.

Run from the project root on Linux after importing. The headless test visits town and shore twice, checking scene counts, diffuse map residency and persistent collision. The graphical profile uses a staged royal save in the normal game scene. It captures town, shore, port, town and shore in order. Each view has ten settling frames, a screenshot, four more settling frames and twenty timed frame intervals. Timings use the wall clock. Fixed FPS controls simulation steps.

```sh
export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
godot --headless --path game --fixed-fps 60 --script "$PWD/tests/bay_stream.gd" -- --coast-pilot
export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
LP_NUM_THREADS=1 taskset -c 0,1,2 godot --path game --resolution 960x540 --fixed-fps 24 --audio-driver Dummy --script "$PWD/tests/bay_profile.gd" -- --coast-pilot
```

Godot 4.8 on Linux, Mesa llvmpipe, compatibility renderer, 960×540 window with automatic 0.68 render scale. Both builds use the stock royal player with `--coast-pilot` on the `24adbbc` campaign. The captures are direct viewport PNGs. Texture and buffer monitors cover the whole rendered scene.

| View | Baseline → streamed | Primitives | Draw calls | Textures (MiB) | Buffers (MiB) |
| --- | --- | ---: | ---: | ---: | ---: |
| Town | Identical pixels | 165,750 → 165,750 | 398 | 222.05 → 150.05 | 85.27 → 81.47 |
| Shore | [Before](budget/shore-before.png) → [After](budget/shore.png) | 188,632 → 143,124 | 126 | 222.05 → 177.05 | 85.27 → 85.24 |
| Port | [Before](budget/port-before.png) → [After](budget/port.png) | 150,401 → 122,491 | 136 | 222.05 → 177.05 | 85.27 → 85.24 |

Mean absolute RGB differences across the full frame were 0.384 at shore and 0.043 at port on a 0–255 scale. The shore changes are most visible along the reef edges. The port retains the breach, rigging and sails. These views check the existing framing only. They do not test full-resolution desktop shadows or physical devices.

### Warm-cache sample

The baseline ran once to populate the shared Mesa shader cache, then the streamed build and baseline each ran once in fresh processes with isolated game data. See the [baseline log](budget/before.txt) and [streamed log](budget/streamed.txt). Use the same profile script from this revision for both builds. The wrapper sampled Linux `/proc/<pid>/status` VmRSS after each SAMPLE line and read `getrusage(RUSAGE_CHILDREN).ru_maxrss` after process exit. These counters can differ slightly. P95 is the 19th sorted interval of 20.

| View | Median ms before → streamed | P95 ms | Resident MiB |
| --- | ---: | ---: | ---: |
| Town | 255.8 → 203.7 | 409.0 → 568.8 | 1062.4 → 965.3 |
| Shore | 393.8 → 403.9 | 569.0 → 1017.0 | 1176.5 → 1138.3 |
| Port | 378.3 → 330.5 | 665.1 → 441.6 | 1200.4 → 1169.2 |
| Return to town | 350.0 → 458.3 | 583.5 → 756.3 | 1200.4 → 1169.9 |
| Revisit | 1070.4 → 267.4 | 1700.1 → 745.7 | 1200.4 → 1189.5 |

Process peak RSS rose from 1200.0 to 1210.8 MiB. Releasing the maps restored Godot's texture counter to 150.05 MiB, while process memory remained high. The first ten shore frames took 4.54 s before and 4.76 s with streaming. Other campaign and rendering tests shared this CPU, particularly during the baseline revisit. Frame times varied too much to infer a speedup. Test travel hitches and peak memory on target hardware before enabling by default.
