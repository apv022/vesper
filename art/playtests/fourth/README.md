# Fourth playtest · the southern crossing

[Playable source](https://github.com/apv022/vesper/commit/a628070704a4442a20545d12c01f4fed2c87b06c) compared with [00a52d9](https://github.com/apv022/vesper/commit/00a52d9). [Matched views](comparison.jpg) show the same staged game cameras, with the old build on the left. The last row isolates the characters for inspection. [Linux export](linux.jpg) shows Hall, walking, Continue, manual load and the optional Jackal profile before and during the offer.

The winged gateway gives the southern approach a landmark. Reused stone, scanned ground materials and plaster carry through the new silhouettes. The coastline breaks up the salt layer away from the path. No new external assets. The gate and rooftop changes preserve the position and size signature of 920 static city bodies. This checks collision layout, not every walkable edge.

The Collector's three lifts now submit bars and frames as two groups per cage. Desktop contact captures went from 195 to 168 calls at the lift and 141 to 145 at Gale with the new columns. Each undefended strike left 76 HP. Touch controls cache the inactive drawings, leaving held states and hit testing live. Fixed-step touch views went from 473 to 331 calls in the market and 475 to 319 on the bridge. Economy uses a cheaper mip filter while retaining all 13 terrain maps. Full retains anisotropic sampling.

## Coverage

See [test excerpts](checks.txt). The 190-checkpoint accelerated campaign reached the Purple Piper verdict in 943.37 simulated seconds. It started before the last coil motion and touch drawing edits. The river run, targeted checks and actual export cover the later build. No full 628-step replay or human completion time in this pass. Combat checks cover the transition to rage mid-swing, guard, dodge, witnesses, flight and retaliation. Linux X11 key input exercised Settings, a fresh slot, movement, saving, title confirmation, restart, Continue and a separate load. Touch and resume were simulated. No physical phone or controller validation.

## Reproduce on Linux

Use stock Godot 4.8 with Linux export templates and a working graphical display for the capture scripts. Run from the repository root.

```sh
set -e
export GODOT=godot LP_NUM_THREADS=2
godot --headless --path game --import
for suite in campaign tablet_goals feint hall_slots hall touch cubit river weapons hosts kin quay law sandbox school salvage folk locks shore
do
  tests/run.sh "$suite"
done
mkdir -p /tmp/vesper-build
godot --headless --path game --export-release Linux /tmp/vesper-build/Vesper.x86_64
for spec in 'pylons 24 touch' 'marks 24 touch' 'locks_views 24 desktop' 'feint_views 15 desktop'
do
  set -- $spec
  export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
  godot --path game --audio-driver Dummy --resolution 960x540 --fixed-fps "$2" --script "$PWD/tests/$1.gd" -- "--$3"
done
export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
godot --path game --audio-driver Dummy --resolution 960x540 --script "$PWD/tests/realtime.gd" -- --touch
```

Unsigned Linux x86-64 archive SHA-256 `075bad168a18bb2f33de1fd255ca7f74c38618d3124df54116aaf8420acc6ee1`. From the extracted Linux folder use `chmod +x Vesper.x86_64` and `XDG_DATA_HOME="$PWD/test-profile" ./Vesper.x86_64`. For the south span choose Continue after launching with `XDG_DATA_HOME="$PWD/jackal-profile" ./Vesper.x86_64`. Unpacking a fresh copy restores the staged profile.

## Normal clock measurements

Same script against each imported game directory, old / new / new / old, Xvfb, llvmpipe, 960×540 touch at 0.68 render scale, two software rendering threads, physics 60 Hz, time scale 1. Hall starts a fresh slot, then the script positions the player and waits for the camera. Each window records 36 frames with a stationary protagonist and requires a live attack and hit in each fight. Readback follows each sample. Simulation can fall behind wall time on this host. These short windows do not predict frame rates on a GPU. A separate CPU-pinned attempt stalled before sampling. All four completed runs use default affinity.

[Raw frame intervals, counters and simulation time](realtime.jsonl). Each pair gives the first and second run. Frame times in milliseconds, lower is better.

| Scene | Old median | New median | Old p95 | New p95 | Old draws | New draws |
|---|---:|---:|---:|---:|---:|---:|
| market | 237.8 / 214.1 | 253.0 / 224.5 | 384.5 / 399.3 | 711.3 / 425.0 | 471.0 / 471.0 | 330.0 / 330.0 |
| tide | 151.9 / 184.0 | 155.0 / 148.5 | 207.2 / 275.8 | 263.4 / 239.9 | 366.0 / 370.0 | 188.0 / 188.0 |
| beacon | 121.5 / 167.3 | 176.3 / 172.9 | 230.8 / 264.6 | 326.9 / 239.8 | 314.0 / 310.0 | 159.0 / 159.0 |

**Performance gate remains open.** Peak process RSS grew from 1,169,612 / 1,168,424 KiB to 1,209,340 / 1,207,784 KiB. Texture memory rose by 3.55 MiB in touch mode. Lower draw counts did not reliably reduce CPU-rendered frame time. Both Storm Keep runs exceeded the slower baseline median. The market also produced a 711 ms p95. Before promoting this candidate, isolate the atlas composite and terrain shading in separate runs and repeat on hardware. The combined test cannot assign the slowdown to a single change.
