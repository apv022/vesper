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

## Camera distance and economy lighting

The opt-in pilot now uses the original 58,296-triangle mesh for close views and a 17,487-triangle mesh farther out. Only the mesh changes. Both variants use the same materials, skin, skeleton, animation clock, sword hand and cape spring. The additional 702,916-byte GLB contains no images or animation tracks. It stays loaded alongside the portrait mesh so crossing the threshold requires no file access.

Camera distance is measured to the player camera pivot after collision retraction. Full lighting switches out past 3.51 m and switches back inside 3.19 m. At the economy viewport scale the thresholds are 2.71 and 2.39 m. The gap prevents rapid switches near a boundary. At the usual 3.92 zoom both modes use the reduced mesh in open space.

The new [Blender reduction script](reduce.py) reads the finished Lark scene directly. Running it leaves close-view mesh edits intact. Reduction protects the sword, prioritizes facial and finger geometry, limits influences to four and normalizes the weights. Rebuild after editing the portrait scene, then import and run the checks.

```sh
blender -b --python-exit-code 1 -P art/lark/reduce.py
export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
godot --headless --path game --import
godot --path game --fixed-fps 30 --script "$PWD/tests/lark_lod.gd" -- --lark
godot --headless --path game --fixed-fps 24 --script "$PWD/tests/capes.gd" -- --lark
godot --path game --fixed-fps 30 --script "$PWD/tests/lark_views.gd" -- --lark
```

At 3.74 m, the isolated Godot 4.8 Linux compatibility viewport reported the following visible primitives in an identical running pose. Godot's automatic mesh LOD remained enabled for both variants. These are renderer counters for this actor alone. Campaign frame rate and hardware performance require separate tests.

| Lighting | Original mesh | Reduced mesh |
| --- | ---: | ---: |
| Full | 44,236 | 15,493 |
| Economy | 21,614 | 12,153 |

The checks compare all 18 bind transforms and names, validate weights and verify that the animated pose and spring offsets survive switches in both directions. The campaign sprint and turn test also ran on a disposable checkout of `a6698d4` with the pilot applied. The royal cape reached 0.313 lift and 0.296 lateral displacement, then settled within 0.003.

### Campaign captures with the pilot on a6698d4

| View | Full lighting | Economy lighting |
| --- | --- | --- |
| Close 1.35 | — | [Original mesh](captures/lod-close.jpg) |
| Front 3.04 | [Original mesh](captures/lod-full.jpg) | [Reduced mesh](captures/lod-front.jpg) |
| Rear 3.92 | [Reduced mesh](captures/lod-regular.jpg) | [Reduced mesh](captures/lod-rear.jpg) |
| Running 3.35 | — | [Reduced mesh](captures/lod-stride.jpg) |

The front pair shows the lighting and geometry changes together. The rear pair holds geometry constant. Thin gold lines and garment edging lose detail in the reduced mesh, particularly under economy lighting.
