# Who owns the light?

[Scene comparisons](ferry.jpg) · [Linux checks](linux.jpg) · [Production Handbook](../../../docs/PRODUCTION_HANDBOOK.md)

## The decision

A fourth-pass capture hid Olin behind a full-height decision panel. In the fifth playtest the camera cuts to the live character. The player sees the recovered boat, royal seal and lamp that the toll bought. The earlier flood order changes Olin's opening line. Choosing the pilots removes the chain. Choosing the watch leaves it in place. Existing reward, slot and journal rules remain intact.

The approach images use the same 1280×720 touch viewport, save, time of day and gameplay lens. The decision deliberately changes field of view to 47°. The two final rulings share that lens, with touch and keyboard prompts respectively. Storm Keep uses the same staged pre-contact frame as main, at 960×540 on desktop. Reproduction uses Godot 4.8 and original game assets, including the existing licensed surface maps. No external concept art or new third-party assets.

Reviewing the first close-up revealed a dark thumb and a lamp behind the fingers. The Blender source, close Tavi export and reproducible material assignment now correct the thumb. The close mesh still has 23,712 triangles. The lamp moved 38 cm along the coping. The seal follows the wrist and has a small oscillation. Finger contact and chain physics still need work. Repeated facial features and bulky cloth are visible in close-up.

## Linux and regression checks

Use stock Godot 4.8 with Linux export templates. Start from the repository root. Use a new temporary directory for every profile. Use an X11 or equivalent graphical session for the rendered tests.

```sh
set -e
export GODOT=godot LP_NUM_THREADS=2
godot --headless --path game --import
for suite in campaign tablet_goals feint hall_slots hall touch cubit river weapons hosts kin quay law sandbox school salvage folk locks shore capes regalia vey rites branches
do
  tests/run.sh "$suite"
done
tests/jackal.sh --touch --cutters --crown --stocked
tests/jackal.sh --walk
mkdir -p /tmp/vesper-fifth
godot --headless --path game --export-release Linux /tmp/vesper-fifth/Vesper.x86_64
```

The playtest archive includes PLAY.txt and three separate automated fixtures. Extract on Linux x86-64, open the Linux directory, keep the PCK beside the binary and use one command per launch.

```sh
chmod +x Vesper.x86_64
XDG_DATA_HOME="$PWD/test-profile" ./Vesper.x86_64
XDG_DATA_HOME="$PWD/jackal-profile" ./Vesper.x86_64
XDG_DATA_HOME="$PWD/ferry-profile" ./Vesper.x86_64
XDG_DATA_HOME="$PWD/gale-profile" ./Vesper.x86_64
```

Choose Continue in the last three profiles. The south span starts before the watch, the west ferry starts after the rescue, and Gale is staged directly at Storm Keep for combat only. Re-extract to a new directory to reset sample profiles. No personal saves or real devices were used.

## Reproduce the ferry

```sh
export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
godot --headless --path game --fixed-fps 60 --script "$PWD/tests/campaign.gd" -- river
godot --headless --path game --fixed-fps 60 --script "$PWD/tests/olin.gd" -- --seed
seed="$XDG_DATA_HOME"
for mode in --touch --crown
do
  export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
  cp -r "$seed/Vesper_Year_of_the_Fox_01" "$XDG_DATA_HOME/"
  godot --path game --audio-driver Dummy --resolution 1280x720 --fixed-fps 24 --script "$PWD/tests/olin.gd" -- "$mode"
done
```

Use tests/gale_profile.gd in an empty temporary profile with the same headless flags to create the combat fixture. Use tests/pylons.gd and tests/marks.gd at 960×540, 24 fixed frames per simulated second and --touch. Use tests/feint_views.gd at 960×540, 15 fixed frames and --desktop. These deterministic views are for visual checks only.

## Timing protocol

All tracked game files in both comparison trees matched their Git objects. Main 00a52d9 had 646 files and fourth 3f5370f had 652. Compare the three builds in forward then reverse order after other Godot and Linux playtests have exited. Use the same fifth test script with each imported project directory. No fixed frame rate or time scaling. Pass the absolute path of each game directory as PROJECT.

```sh
export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
LP_NUM_THREADS=2 godot --path "$PROJECT" --audio-driver Dummy --resolution 960x540 --script "$PWD/tests/realtime.gd" -- --touch
```

The game opens Hall and starts a fresh slot. The test places a stationary player in the market and at the two encounters, settles the camera and samples 36 frames per view. Both fights must show enemy attacks and actual damage. The host runs software OpenGL through Mesa llvmpipe, with Economy rendering at 0.68 scale on every build. The 60 Hz simulation can fall behind wall time. These numbers cannot establish performance on consumer graphics hardware. The promotion check allows 5% median and 15% p95 variance per view against main. Pause promotion if either limit is exceeded.

Full keeps the original 20-sided columns, anisotropic paint filters and full salt shader. Economy uses 12 sides, linear mip filtering on painted reliefs and masonry, and a simpler pool edge. It skips compiling the extra strata and normal-map work. Quality switches rebind the same materials, and the test checks all 13 terrain maps, relief textures and both column meshes. The viewport scale, physics rate, camera far plane and shadow policy are unchanged.

## Results for 3200d32

[Frame samples](timings.jsonl) and [component tests](isolation.txt). Median / p95 wall milliseconds pooled over two 36-frame runs per scene. Tide is the Collector. Beacon is Storm Keep.

| Scene | Main | Fourth | Fifth | Fifth vs main |
|---|---:|---:|---:|---:|
| market | 121.6 / 149.9 | 135.7 / 154.8 | 141.4 / 189.6 | +16.2% / +26.5% |
| tide | 88.6 / 109.5 | 88.4 / 123.1 | 82.8 / 113.0 | -6.6% / +3.2% |
| beacon | 96.0 / 118.5 | 87.9 / 110.5 | 93.3 / 125.5 | -2.8% / +5.9% |

The market exceeded both limits. Keep this checkpoint off main. In tests/storm.gd, holding world motion at the same view isolates the surface work. Substituting a flat ground shader reduced the fifth median from 80.5 to 55.8 ms, at the cost of all ground detail. Returning to the same frozen view measured 66.0 ms. That drift precludes attributing smaller changes to an individual feature. The relief, columns, overlay, cached transparency, fog and actor switches are diagnostic only. Sun shadows stayed off in Economy.

[Functional checks](checks.txt) include 24 suites and two additional rescue routes. The campaign simulation started before the final hand material and dialogue refinements. The later rendered save tests and export cover those edits. The scripted 109 m rescue took 112.5 seconds including 72.3 seconds of reading delays. Linux X11 tests used real key events in a virtual display. The first idle combat attempt ended back at the refuge. Guarding on load allowed the test to capture the spear cue and a counterattack from 604 to 548 HP. Hardware and physical touch remain unverified.

Unsigned Linux archive Vesper-Fifth-Linux.zip uses source 3200d32c7f65f16c3037f265e8b041143bec47e7. SHA-256 is `299d001d8ab11ee222c38dd7305cb384b2c396f87b788c32d4443f64daa87af8`.
