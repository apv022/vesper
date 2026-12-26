# Rose Market sandstone and limewash

The changes apply to existing wall, cut stone, plaster and grey material batches in the market and its approaches. The southern corner house gets a plastered upper floor with an original sun and water lily painting. Its weathering follows the scanned plaster. The placement preserves the city's seeded building choices, navigation and collision.

| Camera | Before at 1b57542 | New material |
| --- | --- | --- |
| New Game, first playable view | [Opening](before-opening.jpg) | [Opening](opening.jpg) |
| West stalls | [Weighhouse](before-weighhouse.jpg) | [Weighhouse](weighhouse.jpg) |
| Looking across the river | [East lane](before-street.jpg) | [East lane](street.jpg) |
| Palace approach | [Gateway](before-gate.jpg) | [Gateway](gate.jpg) |

## Sources

* [Sandstone Blocks 05](https://polyhaven.com/a/sandstone_blocks_05), Rob Tuytel, [Poly Haven CC0](https://polyhaven.com/license). The 1K diffuse, OpenGL normal and roughness JPGs matched the [provider file manifest](https://api.polyhaven.com/files/sandstone_blocks_05). The tile spans the published three metres. The tower wrap rounds to complete repeats around the circumference.
* [Plaster 007](https://ambientcg.com/a/Plaster007), ambientCG, [CC0 1.0](https://docs.ambientcg.com/license/). The [1K JPG archive](https://ambientcg.com/get?file=Plaster007_1K-JPG.zip) supplies Color, NormalGL and Roughness. The provider's [asset metadata](https://ambientcg.com/api/v2/full_json?id=Plaster007&include=downloadData) identifies height field photogrammetry and gives no physical dimensions. I chose a 2.8 m repeat for the upper walls.

These are material references for a fictional district. Neither provider identifies the source as a specific Egyptian site. The colour treatment, rain splash marks at ground level and painted motif are editable in [masonry.gdshader](../../../game/rose/masonry.gdshader).

## Rebuild and check

The [packing recipe](pack.sh) verifies SHA-256 for every download before producing four JPEGs (977,801 bytes total). Rebuilds use ImageMagick 6, curl, unzip and sha256sum. Keep the Godot import settings with mipmaps enabled. Each material samples one colour texture and one linear data texture. The latter stores tangent-space normal X and Y in RG and roughness in B, with 4:4:4 sampling. The shader recentres the sandstone scan at the measured mean of its red and green channels, approximately 157/255. Its shape relief is retained on the economy renderer.

Run from the project root with Godot 4.8 on Linux. Repacking overwrites the four runtime files and is optional.

```sh
sh art/rose/masonry/pack.sh
godot --headless --path game --import
sh tests/run.sh hall
export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
LP_NUM_THREADS=1 godot --path game --audio-driver Dummy --fixed-fps 24 --resolution 1280x720 --script "$PWD/tests/masonry_views.gd"
```

For the baseline, run the same script with `--path` pointing at the imported game from `1b57542`. The script presses Enter through Hall, New Game and Slot 1. It captures the original player camera before staging the three additional views at 15:00. The PNGs in the disposable data directory are encoded here as full-size JPEGs. Measurements sample twelve wall-clock intervals after each saved frame and three settling frames. The fixed rate controls simulation only.

## Measurement

Godot 4.8, Linux llvmpipe, 1280×720 at automatic economy scale 0.68. The camera positions, draw calls and primitive counts agree across builds. Whole-scene texture memory increased from 173.32 to 178.57 MiB. The [original](before.txt) and [updated](after.txt) runs shared a CPU with other tests. In particular, the east lane recorded slower frames. These short samples cannot establish a speed change on target hardware.

| View | Draw calls | Primitives | Median ms before → after |
| --- | ---: | ---: | ---: |
| Opening | 301 | 181,645 | 971.8 → 486.6 |
| Weighhouse | 234 | 231,968 | 761.9 → 562.1 |
| East lane | 411 | 212,688 | 604.4 → 886.1 |
| Gateway | 192 | 132,194 | 437.4 → 395.3 |

All 20 Hall checks passed, including a new slot and return to play after loading. Physical mobile hardware and full-quality desktop rendering remain untested.
