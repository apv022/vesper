# Rose Market wall occlusion experiment

Keep this opt-in. Two runs of the same market camera showed fewer submitted primitives and calls with slower mean elapsed times. A promising earlier 18-frame screening pass did not hold up across the longer samples.

[Original view](original.png) · [With occlusion](optimized.png) · [Frame data](frames.json)

Godot 4.8, Linux Mesa llvmpipe software OpenGL, economy lighting, 960 × 540 touch layout, 0.68 render scale. Same profile.gd camera at (0, 0.1, 14.5), 16:00, clear weather, 24 simulation frames/s. Each run interleaves four blocks per mode with 24 live frames per block after shader warmup. Nothing was paused until the comparison stills. The baseline disables viewport occlusion, keeping the same 6edee46 meshes and animation. Both modes share the occluder nodes. Other jobs ran concurrently. Absolute timings cannot be compared to old isolated runs or physical hardware.

| Run | Culling | Mean ms | Median ms | p95 ms | CPU ms/frame | Median primitives | Median calls | Static MiB |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | Off | 414.8 | 355.6 | 867.3 | 337.2 | 176,860 | 495 | 195.12 |
| 1 | On | 433.8 | 388.4 | 764.1 | 296.5 | 150,440 | 439 | 195.35 |
| 2 | Off | 279.0 | 249.0 | 553.7 | 329.8 | 176,878 | 495 | 195.12 |
| 2 | On | 289.3 | 265.1 | 559.9 | 332.5 | 150,470 | 439 | 195.35 |

CPU is the process-wide user and system tick delta divided by sample frames. Static memory comes from Godot, excluding driver memory. The frozen camera pair differed in the three animated braziers, accounting for 583 out of 518,400 pixels. A single screenshot cannot rule out occlusion errors from all viewpoints. Activation ends outside the two quays, verified by travelling to the archive.

```sh
export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXX)"
LP_NUM_THREADS=2 godot --path game --audio-driver Dummy --fixed-fps 24 --resolution 960x540 --script "$PWD/tests/market_wall.gd" -- --touch --market-walls
```
