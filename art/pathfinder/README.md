# Pathfinder · opening traveler study

[See the updated hair, movement and camera comparisons](hair/README.md). The images, counts and test observations below document the initial 19-bone study at 3a7fee3.

**2026-12-26 · Rose Market pilot.** Launch `godot --path game -- --pathfinder` to equip the study from the first playable frame. The default traveler remains available by omitting the flag. The sole hook is [the existing player hair builder](../../game/traveler_hair.gd). Other travelers and residents retain their visuals.

| Camera | Campaign baseline | Pathfinder |
| --- | --- | --- |
| Opening street | [Front](captures/traveler-front.jpg) | [Front](captures/pathfinder-front.jpg) |
| Nearest zoom | [Head and shoulders](captures/traveler-close.jpg) | [Head and shoulders](captures/pathfinder-close.jpg) |
| Chase at 3.92 | [Back](captures/traveler-back.jpg) | [Back](captures/pathfinder-back.jpg) |
| Sprint at 6.3 m/s | [Stride](captures/traveler-sprint.jpg) | [Stride](captures/pathfinder-sprint.jpg) |

[Silent 3-second comparison](captures/turn.mp4) shows the original on the left and the study on the right. The main scene uses the same sprint, right turn, reversal, stop and attack input in both takes. Each half was rendered at 640 × 360 with a fixed 12 Hz clock. The stills are 1280 × 720 JPEGs from Godot 4.8 on Linux with economy lighting, captured at a fixed 30 Hz. Frame rates here describe the capture clock. Software rendering on a shared host does not predict hardware performance.

## Construction and integration

The [editable Blender scene](Wayfarer.blend) retains weighted anatomy, packed face color, fabric and normal maps, a curved hairline, swept locks and a tied braid. A brass pin gathers the indigo cowl over the shoulder strap and linen shirt. An asymmetric diamond-stitched hem hangs behind the leather satchel, belt and split leg panels. Near geometry contains 62,748 triangles. The second mesh contains 21,334 and reuses all twelve material slots. Both stay resident with the original controller. The economy camera switches out past 2.71 m and back inside 2.39 m. Full lighting uses 3.51 m and 3.19 m.

The [visual adapter](../../game/pathfinder/wayfarer.gd) follows the established pose nodes, including the controller's sword axis. The original renderer layers and shadows are disabled after the scene copies the shared cloak for patrols. The hidden rig continues to supply pose and collision references. The 19-bone visible rig carries two cloak joints and a braid joint. They use the existing damped mantle response to running, turns, stopping and gusts. The cape shortens during a roll. The hair and cloth have no separate collision solver.

The disposable test verified matching rest and bind transforms, normalized weights, both camera levels, a roll, a strike and the switch back from royal armor. Maximum difference between the two normalized blade directions was below 0.000001. Peak hem and braid angles were 0.227 and 0.244 radians. The campaign motion drill recorded three hits and recovery at the market. The turn test settled within 0.026 of neutral. Contact still follows the game's combat logic. Independent finger motion, facial animation, every possible costume intersection and physical mobile performance remain open. Inspect the grip and the thin shoulder edging during fast swings before promoting the pilot.

## Provenance

The shared anatomy workflow follows [Vesper's royal Lark pilot](https://github.com/apv022/vesper/tree/029a4e5335b4de2e09a6cfc99f25ab653e0ddcda/art/lark) and uses the project's [Ash Court rig](../ashcourt/CREDITS.md). Source anatomy comes from [MakeHuman hm08](https://github.com/makehumancommunity/makehuman/tree/a8bc2d54ff0ac92e78ff71431b1023eda42bf482/makehuman/data), under [CC0 1.0](https://github.com/makehumancommunity/makehuman/blob/a8bc2d54ff0ac92e78ff71431b1023eda42bf482/LICENSE.ASSETS.md). The base mesh and two target headers explicitly state CC0, as do both rig metadata files. Credits include Data Collection AB, Joel Palmius, Jonas Hauquier and original target artist Manuel Bastioni. [Five input hashes](SOURCES.sha256) pin the files. Vesper additions follow the [project AGPL v3 license](../../LICENSE). The campaign retains its [existing credits](../../Credits.md).

## Rebuild and verify

From the repository root, set `MH` to the MakeHuman checkout pinned above. The tailoring step rebuilds the Blender file and near GLB. The reduction step reads that saved scene and writes only the second GLB. Godot tests can start directly with the committed exports.

```sh
manifest="$PWD/art/pathfinder/SOURCES.sha256"
(cd "$MH" && sha256sum -c "$manifest")
blender -b --python-exit-code 1 -P art/pathfinder/tailor.py -- "$MH/makehuman/data"
blender -b --python-exit-code 1 -P art/pathfinder/reduce.py
export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
godot --headless --path game --import
godot --headless --path game --fixed-fps 24 --script "$PWD/tests/pathfinder.gd" -- --pathfinder
godot --headless --path game --fixed-fps 24 --script "$PWD/tests/capes.gd" -- --pathfinder
godot --headless --path game --fixed-fps 24 --script "$PWD/tests/motion.gd" -- --pathfinder
godot --path game --fixed-fps 30 --script "$PWD/tests/pathfinder_views.gd" -- --pathfinder
godot --path game --resolution 640x360 --fixed-fps 12 --script "$PWD/tests/pathfinder_turn.gd" -- --pathfinder
```

Repeat the last two commands without the flag for the comparison images. The capture scripts write only to a disposable profile.
