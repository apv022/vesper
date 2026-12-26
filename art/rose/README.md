# Rose Market · West weighhouse

2026-12-26. Single opt-in frontage on the three-floor west house near Lieutenant Vey. Start with `godot --path game -- --rose-pilot` and look west from the opening market fire. This remains a closed house. The balance and twin pan sign marks its trade without adding a quest or vendor.

| Player camera | Original | Weighhouse |
| --- | --- | --- |
| Morning lane | [Before](base-lane.png) | [After](rose-lane.png) |
| At the shutters | [Before](base-shop.png) | [After](rose-shop.png) |
| Gate approach | [Before](base-gate.png) | [After](rose-gate.png) |
| Dusk | [Before](base-dusk.png) | [After](rose-dusk.png) |

## Source

The editable Blender 4.3.2 model and its authoring script are original to Vesper. The facade has nine stone arches, projecting keystones, ground-level awnings, shutters, curved upper rails and a pair of carved doors. The game binds the existing [court kit](../crimson_env/README.md) cedar and tufa color, roughness and normal maps to the facade's UVs. The cloth and glass use the city's plaster-backed materials, credited in [Credits](../../Credits.md). The game clock controls window emission. The awnings are static. No new external assets are required.

The three authoring layers export to one GLB. Godot generates mesh LODs. The 6,824-triangle inlay layer drops out beyond 22 m, the 8,332-triangle shutters and awnings beyond 43 m, and the 8,124-triangle arcade beyond 78 m. The existing building collider stays in place, with a 32 cm frontage extension. The original eight window random draws are consumed to preserve the surrounding city.

## Reproduce

Run from the root on Linux. The two capture commands use a graphical Godot 4.8 session with the project main scene, gameplay camera, normal HUD, weather and people. Save data and PNGs go to the temporary directory.

```sh
blender -b --python-exit-code 1 -P art/rose/build.py
export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
godot --headless --path game --import
godot --headless --path game --script "$PWD/art/rose/check.gd"
godot --headless --path game --script "$PWD/art/rose/check.gd" -- --rose-pilot
godot --path game --fixed-fps 24 --script "$PWD/art/rose/views.gd"
godot --path game --fixed-fps 24 --script "$PWD/art/rose/views.gd" -- --rose-pilot
```

## Checks

Godot 4.8 Linux, OpenGL Compatibility, llvmpipe, 1280×720. The lane view increased from 217,422 to 238,204 reported primitives and 286 to 294 draw calls. Startup city random state matched exactly in both runs. The physical query hit the front wall at x = −10.33. All eight GLB surfaces had finite unit normals and tangents. The first 18 steps of the campaign harness passed through Vey, Sela, Olin, Daro, the return to Vey and the south exit at stage 3. The rest of the campaign, actual hardware timing and touch play remain unverified for this pilot.
