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

[The visual adapter](../../game/folk/outfit.gd) retains the Wardrobe skeleton, crate, hand-lantern attachment, steering and reaction clips. Height and gait come from the resident's original role. Pigments vary by stable title. Sela and Isla have separate female morph blends and lengths of swept locks. Bram has a graying beard, Tavi a cropped fringe and the guard a kettle helm, plate shoulders and full-length blade. Close-up hair uses textured scalp geometry, tapered wisps and separate locks. The watch keeps the helmet rigid while hair at the nape moves. Street meshes are unchanged from f0eaf00 and carry no shape keys. Different residents can share a face and outfit, and the cloth can still intersect during movement. These models use no cloth simulation.

All five pairs share the live animation system. Each pair has a close model inside 3.35 m and a street model outside 3.9 m with hysteresis. The adapter caches the meshes once, shares the near materials with the street version and applies individual dye overrides. The second level retains weight normalization, the named binds and the guard sword reach. Godot can also generate lower detail at import.

The rig test measured 18 distinct combinations of study and two cloth dyes among 58 residents. Both levels have 22 matching inverse binds and normalized weights and the watch blade tip reaches 0.818 m in the bind pose. The following counts are before automatic engine reduction.

| Editable scene | Close triangles | Street triangles | Fit check |
|---|---:|---:|---|
| [Sela](Sela.blend) | 27,058 | 5,259 | [Front](captures/FaceSela-front.jpg) |
| [Tavi](Tavi.blend) | 23,712 | 4,546 | [Front](captures/FaceTavi-front.jpg) |
| [Bram](Bram.blend) | 27,757 | 4,977 | [Front](captures/FaceBram-front.jpg) |
| [Isla](Isla.blend) | 27,869 | 5,256 | [Front](captures/FaceIsla-front.jpg) |
| [Watch](Watch.blend) | 22,356 | 4,453 | [Front](captures/FaceWatch-front.jpg), [side](captures/FaceWatch-side.jpg) |

## Facial motion

[Watch Sela turn](captures/turn.mp4) in a staged 48-frame Godot capture at 30 Hz. The [motion check](../../tests/folk_motion.gd) places each resident on a fixed mark in the market with an inspection camera 42 cm from the face. It turns the body through ±0.6 radians while driving the same motion controls as the campaign. These shots isolate the new work. The walk and dialogue views above use normal player controls and camera distances.

| Close study | Eyes open | Mid-blink |
|---|---|---|
| Sela | [Open](captures/SelaOpen.jpg) | [Closed](captures/SelaShut.jpg) |
| Tavi | [Open](captures/TaviOpen.jpg) | [Closed](captures/TaviShut.jpg) |
| Bram | [Open](captures/BramOpen.jpg) | [Closed](captures/BramShut.jpg) |
| Isla | [Open](captures/IslaOpen.jpg) | [Closed](captures/IslaShut.jpg) |
| Watch | [Open](captures/WatchOpen.jpg) | [Closed](captures/WatchShut.jpg) |

An asymmetric blink lasts about 0.21 seconds and uses a stable offset per resident. Knockdown closes both lids. The talk pose moves the jaw and brow without phoneme timing. Damped hair movement comes from turn rate, travel speed and a small idle sway. Porters, lamplighters, carriers and selected workers draw their hair back and have less motion. These deformations use Blender shape keys, with no strand physics or collisions. All controls use campaign time and stop when the clock pauses. At the inspection distance, fine strands can still look angular and the fringe can overlap eyebrows. The front and side costume checks in the table above document the fit before this hair pass.

## Source and license

[The 13 inputs](SOURCES.sha256) come from [MakeHuman hm08 and official targets](https://github.com/makehumancommunity/makehuman/tree/a8bc2d54ff0ac92e78ff71431b1023eda42bf482/makehuman/data) at commit a8bc2d54ff0ac92e78ff71431b1023eda42bf482. The mesh, weights, rig and ten adult macro targets are [CC0 1.0](https://github.com/makehumancommunity/makehuman/blob/a8bc2d54ff0ac92e78ff71431b1023eda42bf482/LICENSE.ASSETS.md). Credits include Manuel Bastioni, Data Collection AB, Joel Palmius and Jonas Hauquier. Vesper's [Vey workflow and watch equipment](../vey/README.md), [Marketfolk rig](../marketfolk/CREDITS.md), new clothing, hair, surface maps and scripts follow [the project license](../../LICENSE). See [campaign credits](../../Credits.md).

## Build and verify

Each Blender 4.3.2 file has packed images and two editable objects. The visible Close object carries the expression keys, and the hidden source retains the unreduced garment. To preserve hand edits, skip the loom command and export with near and far. Running reduce.py with style instead of near regenerates the close object from the base and replaces edits made to that object. The loom command resets both objects. Set MH to the upstream checkout. The runtime files are already provided.

```sh
manifest="$PWD/art/folk/SOURCES.sha256"
(cd "$MH" && sha256sum -c "$manifest")
for model in Sela Tavi Bram Isla Watch; do
  blender -b --python-exit-code 1 -P art/folk/loom.py -- "$model" "$MH/makehuman/data"
  for level in near far; do
    blender -b --python-exit-code 1 -P art/folk/reduce.py -- "$model" "$level"
  done
done
python3 art/folk/pack.py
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


To reproduce the face checks and clip on Linux with a display, use a disposable data directory.

```sh
export XDG_DATA_HOME=$(mktemp -d /tmp/vesper-test-motion-XXXXXX)
godot --path game --audio-driver Dummy --fixed-fps 30 --resolution 800x520 --script "$PWD/tests/folk_motion.gd"
ffmpeg -framerate 30 -i "$XDG_DATA_HOME/turn%02d.png" -c:v libx264 -crf 16 -pix_fmt yuv420p -movflags +faststart "$XDG_DATA_HOME/turn.mp4"
```

The packing pass compares each embedded PNG byte for byte with four shared maps in game/folk. Twill and Mottle serve all five models. Sun and Salt carry the two base skin patterns. Keep the four source files when rebuilding and rerun the packer before importing into Godot. A new or altered texture needs an explicit mapping.
