# The Rose Market wardrobe

These five shared adult body studies replace the 58 ordinary registered residents. Lieutenant Vey still has his own costume and switch. Use `--classic-folk` after Godot's `--` separator to compare the original residents. The player and other characters outside this roll are unchanged.

| View | Original | New wardrobe |
|---|---|---|
| Walking in Rose Market | [Before](captures/old-walk.jpg) | [After](captures/new-walk.jpg) |
| Approaching Sela | [Before](captures/old-Sela.jpg) | [After](captures/new-Sela.jpg) |
| Sela's errand | [Before](captures/old-SelaTalk.jpg) | [After](captures/new-SelaTalk.jpg) |
| Tavi at the stall | [Before](captures/old-Tavi.jpg) | [After](captures/new-Tavi.jpg) |
| Tavi's prices | [Before](captures/old-TaviTalk.jpg) | [After](captures/new-TaviTalk.jpg) |
| Sela, inspection | [Before](captures/old-SelaClose.jpg) | [After](captures/new-SelaClose.jpg) |
| Tavi, inspection | [Before](captures/old-TaviClose.jpg) | [After](captures/new-TaviClose.jpg) |
| Bram, inspection | [Before](captures/old-BramClose.jpg) | [After](captures/new-BramClose.jpg) |

Godot 4.8 on Linux with Mesa llvmpipe at 1280 × 720. The view test sends W to the running game and moves the player to fixed marks for conversation. The first five rows use the campaign camera, including its short zoom and the usual dialogue overlay. Inspection frames move the camera into the scene and pause physics. The fit test stages each model in an idle pose to check the seams and accessories. Fixed-step simulation at 30 Hz is for repeatability. Physical hardware performance is unmeasured.

## How it fits together

[The visual adapter](../../game/folk/outfit.gd) retains the Wardrobe skeleton, crate, hand-lantern attachment, steering and reaction clips. Height and gait come from the resident's original role. Pigments vary by stable title. Sela and Isla have separate female morph blends and lengths of swept locks. Bram has a graying beard, Tavi a cropped fringe and the guard a kettle helm, plate shoulders and full-length blade. Hair is textured geometry bound to the head. Expressions are fixed. Different residents can share a face and outfit, and the cloth can still intersect during movement. These models use no cloth simulation.

All five pairs share the live animation system. Each pair has a close model inside 3.35 m and a street model outside 3.9 m with hysteresis. The adapter caches the meshes once, shares the near materials with the street version and applies individual dye overrides. The second level retains weight normalization, the named binds and the guard sword reach. Godot can also generate lower detail at import.

The rig test measured 18 distinct combinations of study and two cloth dyes among 58 residents. Both levels have 22 matching inverse binds and normalized weights and the watch blade tip reaches 0.818 m in the bind pose. The following counts are before automatic engine reduction.

| Editable scene | Close triangles | Street triangles | Fit check |
|---|---:|---:|---|
| [Sela](Sela.blend) | 24,658 | 5,259 | [Front](captures/FaceSela-front.jpg) |
| [Tavi](Tavi.blend) | 21,312 | 4,546 | [Front](captures/FaceTavi-front.jpg) |
| [Bram](Bram.blend) | 23,337 | 4,977 | [Front](captures/FaceBram-front.jpg) |
| [Isla](Isla.blend) | 24,653 | 5,256 | [Front](captures/FaceIsla-front.jpg) |
| [Watch](Watch.blend) | 20,956 | 4,453 | [Front](captures/FaceWatch-front.jpg), [side](captures/FaceWatch-side.jpg) |

## Source and license

[The 13 inputs](SOURCES.sha256) come from [MakeHuman hm08 and official targets](https://github.com/makehumancommunity/makehuman/tree/a8bc2d54ff0ac92e78ff71431b1023eda42bf482/makehuman/data) at commit a8bc2d54ff0ac92e78ff71431b1023eda42bf482. The mesh, weights, rig and ten adult macro targets are [CC0 1.0](https://github.com/makehumancommunity/makehuman/blob/a8bc2d54ff0ac92e78ff71431b1023eda42bf482/LICENSE.ASSETS.md). Credits include Manuel Bastioni, Data Collection AB, Joel Palmius and Jonas Hauquier. Vesper's [Vey workflow and watch equipment](../vey/README.md), [Marketfolk rig](../marketfolk/CREDITS.md), new clothing, hair, surface maps and scripts follow [the project license](../../LICENSE). See [campaign credits](../../Credits.md).

## Build and verify

Each Blender 4.3.2 file is an editable weighted model with packed images. To keep hand edits, skip the loom command and use only the two reductions. Set MH to the upstream checkout. The runtime files are already provided.

```sh
manifest="$PWD/art/folk/SOURCES.sha256"
(cd "$MH" && sha256sum -c "$manifest")
for model in Sela Tavi Bram Isla Watch; do
  blender -b --python-exit-code 1 -P art/folk/loom.py -- "$model" "$MH/makehuman/data"
  for level in near far; do
    blender -b --python-exit-code 1 -P art/folk/reduce.py -- "$model" "$level"
  done
done
export XDG_DATA_HOME=$(mktemp -d /tmp/vesper-test-folk-XXXXXX)
godot --path game --headless --import
godot --headless --path game --fixed-fps 30 --script "$PWD/tests/folk.gd"
for mode in "--classic-folk" ""; do
  export XDG_DATA_HOME=$(mktemp -d /tmp/vesper-test-folk-XXXXXX)
  godot --path game --audio-driver Dummy --fixed-fps 30 --resolution 1280x720 --script "$PWD/tests/folk_views.gd" -- $mode
done
export XDG_DATA_HOME=$(mktemp -d /tmp/vesper-test-folk-XXXXXX)
godot --path game --audio-driver Dummy --fixed-fps 30 --resolution 900x720 --script "$PWD/tests/folk_fit.gd"
```
