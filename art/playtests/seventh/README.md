# Rose Market and the clay tablet

[Hearing and exported scenes](hearing.jpg) · [Opening, save and load](linux.jpg) · [Matched performance route](route.jpg) · [Suite outputs](checks.txt) · [Per-frame data](timings.jsonl)

## Why the market changed

[Diagnostic run](isolation.txt) on the sixth build. Use tests/market_cost.gd with the same command as realtime.gd below. After entering through Hall it holds the same camera while disabling one component at a time for 20 frames. With player physics held, the market took 115.0 and 100.4 ms at either end. Replacing terrain shading with a flat tint took 117.0 ms. Hiding the city took 79.8 ms. Hiding the touch controls took 100.1 ms. These overlapping costs and run-to-run variation make individual savings uncertain.

The seventh build retains the scanned paving, rain response and tint. Economy avoids the additional anisotropic normal lookup, groups small produce by 12 m cells with 18 m visibility, and draws 12 sparks within 20 m per fire. Full retains the paving normal, 30 sparks and long-range fruit. The shore test switches quality four times and checks that the same road material, color map and relief map survive. Stalls retain their trays and collision. Compare the distant baskets and the foreground stones in route.jpg.

Ada shows her palm. Bata presents a tablet with incised lines and two impressions. Both speak with a smaller jaw motion. Three rays check witness framing before the cut. The tablet reuses [dry_mud_field_001](https://polyhaven.com/a/dry_mud_field_001) from the [existing manifest](../../../art-sources.tsv). The shot uses a wrist anchor and a camera-facing surface. Finger clearance can vary, and the hair still reads as a solid mass in places. The first two rows of hearing.jpg compare the sixth and seventh scenes using the same post-rescue save, touch mode and 1280×720 viewport. Lower rows are from the exported Linux game.

## Reproduce

Use stock Godot 4.8, the matching Linux templates and a graphical X11 session. Extract the playtest and run from its Linux directory. Use a fresh copy of each fixture for repeat choices. Never point these commands at a personal save.

```sh
chmod +x Vesper.x86_64
XDG_DATA_HOME="$PWD/test-profile" ./Vesper.x86_64
# After quitting, start the separate evening hearing.
XDG_DATA_HOME="$PWD/ada-profile" ./Vesper.x86_64
```

Continue, press E by Ada, choose 1 and dismiss the tablet. The compass follows Bata. See PLAY.txt for the bridge and Storm Keep fixtures.

From the repository root run

```sh
set -e
export GODOT=godot LP_NUM_THREADS=2
godot --headless --path game --import
for suite in campaign river shore hall_slots hall tablet_goals touch feint kin quay folk sandbox law school weapons hosts locks cubit
do
  tests/run.sh "$suite"
done
mkdir -p /tmp/vesper-seventh
godot --headless --path game --export-release Linux /tmp/vesper-seventh/Vesper.x86_64
```

Use the [post-rescue procedure](../sixth/README.md) for the four testimony combinations. For rendered choices use a fresh copy of the post-rescue slot, replace --headless with --audio-driver Dummy --resolution 1280x720 and use --fixed-fps 24. The harness repositions the protagonist between witnesses. The campaign and river checks are accelerated simulations.

## Frame timing

Use the same absolute seventh checkout test script for both trees. Set PROJECT to each imported game directory. Use no other game processes while timing.

```sh
XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)" LP_NUM_THREADS=2 godot --path "$PROJECT" --audio-driver Dummy --resolution 960x540 --script "$PWD/tests/realtime.gd" -- --touch
```

The clock runs normally. The test starts a slot through Hall, stages a market view and two fights, and checks that the enemy swings and lands a hit. It captures only after timing. Each view contributes 36 wall-clock frame intervals per run. Tide is the Collector and beacon is Storm Keep. The limits are +5% for median and +15% for p95 in every view. Values below are median / p95 milliseconds, lower is better. All runs use llvmpipe with a 0.68 render scale. Results describe this software renderer only.

Source [ca70209](https://github.com/apv022/vesper/commit/ca70209066f0cd127298875e5beaa764bfd85c3f) against main at 00a52d9. All 646 baseline and 672 candidate game files matched their Git objects. Each group uses fresh profiles and separate processes in sequence. A and B went main, seventh, seventh, main. C and D reverse the order. The first market baseline median was 111.4 ms and the second was 151.8 ms, which prompted the additional runs. See timings.jsonl for each run's frames, loads, texture memory and peak RSS.

### First comparison

| Scene | Main | Seventh | Seventh vs main |
|---|---:|---:|---:|
| market | 134.2 / 197.0 | 115.8 / 171.6 | -13.7% / -12.9% |
| tide | 90.5 / 140.4 | 69.0 / 90.8 | -23.7% / -35.3% |
| beacon | 97.5 / 124.1 | 77.5 / 111.1 | -20.5% / -10.5% |

### Reverse comparison

| Scene | Main | Seventh | Seventh vs main |
|---|---:|---:|---:|
| market | 137.2 / 182.6 | 108.2 / 134.1 | -21.1% / -26.6% |
| tide | 94.8 / 121.9 | 68.1 / 87.6 | -28.2% / -28.2% |
| beacon | 86.1 / 184.1 | 72.9 / 92.1 | -15.3% / -50.0% |

### All four runs per version, 144 samples per view

| Scene | Main | Seventh | Seventh vs main |
|---|---:|---:|---:|
| market | 136.8 / 182.6 | 112.5 / 148.2 | -17.8% / -18.9% |
| tide | 93.3 / 128.5 | 68.2 / 88.2 | -26.8% / -31.4% |
| beacon | 91.4 / 138.1 | 74.8 / 104.2 | -18.1% / -24.6% |

Both comparisons cleared the thresholds. The market still takes 112.5 ms at the median on this system. Changes should be judged again on a real GPU.

## Entry point and limitations

All 18 suites passed against this same source, including the camera and gesture changes. Campaign reached checkpoint 189 from 0 in 943.37 simulated seconds. River reached checkpoint 36 from 0 in 156.15 simulated seconds. Four extra cases covered each combination of ferry choice and follow-up ruling, including deferral, persistence, shift times and rejection of an inconsistent order. The rotate and crown wage cases used rendered touch events and keyboard input respectively. The other two ran headlessly.

The unsigned Linux x86-64 export ran in fresh X11 sessions with automated keyboard input. The check opened Settings, started a new slot, walked in Rose Market, saved, confirmed return to title, restarted, continued and loaded the slot explicitly. Separate fixture copies verified Ada at dusk, the compass after testimony, the bridge briefing, guard and strike at Storm Keep. The damage exchange and roll input do not establish a complete victory or a successful dodge. The audio driver was disabled. Mobile input was simulated. No physical device, hardware GPU benchmark or continuous human playthrough was performed.

Linux ZIP SHA-256 `3588d29015adec8e8763e47b257e589de66ee7221cbca04bedee369f97b5969b`.
