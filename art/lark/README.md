# Lark · Crimson King armor study

Launch with `godot --path game -- --lark` to use this skin when the player equips the royal armor. The traveling cloak and other actors are untouched. This is an opt-in pilot for visual review. The crown transfer in the campaign still controls when the armor becomes available.

## Compare the same campaign camera

These are 1280 × 720 Godot 4.8 Linux compatibility renderer captures saved as JPEG. The test loads the project's main scene in a disposable profile, stages the coronation in the market, turns the normal player camera and runs with directional input. Crowd positions can vary.

| View | Original | Lark |
| --- | --- | --- |
| Player | [Original](captures/original-front.jpg) | [Lark](captures/lark-front.jpg) |
| Close | [Original](captures/original-close.jpg) | [Lark](captures/lark-close.jpg) |
| Rear | [Original](captures/original-rear.jpg) | [Lark](captures/lark-rear.jpg) |
| Run | [Original](captures/original-stride.jpg) | [Lark](captures/lark-stride.jpg) |

## Construction

The [editable Blender 4.3.2 scene](Lark.blend) has a skinned mesh, packed textures, a skeleton and the Ash Court animation library. The [tailoring script](tailor.py) fits an adult MakeHuman mesh to the existing royal bind pose using the original vertex weights, reprojects the face and curls the sword hand. It cuts buried geometry and builds a fitted cuirass, shoulder lames, scarf, crown, boots, gloves, sword, tabard and mantle. The face chart, fabric normal map and wear maps are generated locally. The cape uses the existing Mantle and Hem animation and spring offsets. The script writes the original campaign animation channels to the GLB by bone name to avoid time quantization in Blender's NLA export.

The pilot has 58,296 triangles, 10 material surfaces and 18 bones. It targets a single near-camera actor. Facial expression and independent finger animation are absent. Thin trim can alias at distance. Armor intersections during extreme poses, mobile frame cost and the full campaign still need review. The launch flag leaves the default visuals unchanged.

## Sources

The body is derived from [MakeHuman hm08](https://github.com/makehumancommunity/makehuman/tree/a8bc2d54ff0ac92e78ff71431b1023eda42bf482/makehuman/data), under [CC0 1.0](https://github.com/makehumancommunity/makehuman/blob/a8bc2d54ff0ac92e78ff71431b1023eda42bf482/LICENSE.ASSETS.md). The OBJ and targets explicitly state CC0 in their headers. Both rig files declare CC0 in their license fields. Credits include Data Collection AB, Joel Palmius, Jonas Hauquier and original target artist Manuel Bastioni. The five source files and SHA-256 hashes are in [SOURCES.sha256](SOURCES.sha256). No MakeHuman software is bundled.

Vesper's [Ash Court](../ashcourt/CREDITS.md) supplied the player rig and combat animation. Original additions here follow the project's [AGPL v3](../../LICENSE). Captures include the campaign's existing [art](../../Credits.md) and [font](../../Font-License.txt).

## Reproduce from the repository root

Set `MH` to a MakeHuman checkout at the pinned revision above. Rebuilding overwrites the pilot scene and export. Running the checks only requires the committed game files and Godot 4.8.

```sh
manifest="$PWD/art/lark/SOURCES.sha256"
(cd "$MH" && sha256sum -c "$manifest")
blender -b --python-exit-code 1 -P art/lark/tailor.py -- "$MH/makehuman/data"
export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
godot --headless --path game --import
godot --headless --path game --script "$PWD/tests/lark.gd"
godot --path game --fixed-fps 30 --script "$PWD/tests/lark_views.gd"
godot --path game --fixed-fps 30 --script "$PWD/tests/lark_views.gd" -- --lark
```

The headless comparison measured maximum joint position differences below 0.000001 m at rest and across 61 samples each of Idle, Walk, Run, Guard, Attack, Dodge, Hit and Death. The two graphical runs check the active model and Idle/Run selection and write PNG frames to the disposable directory.
