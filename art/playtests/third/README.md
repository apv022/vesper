# Vesper · Third playtest

Playable source [629bff5f99517ce19f0213520cc3ea6178af5872](https://github.com/apv022/vesper/commit/629bff5f99517ce19f0213520cc3ea6178af5872). Linux playtest ZIP SHA-256 `8c4a8e3e6c50b0529b8f1da0359b7abf5992d6aa17f1809fdb7b9fdd13203d5b`.

Linux x86-64, Godot 4.8 stable, Compatibility renderer, Mesa llvmpipe on Xvfb. Captures are engine output. Menus use synthetic input. Combat and location comparisons use staged player positions. Only the normal-speed Jackal run walks the new route end to end without moving the player by script.

## See the changes

- [Eastern mirror first and second framing](sightline.jpg). Raising the boom at the two mirrors and winch clears the player and parapet. [North mirror](beam.jpg), [capstan](tow.jpg) and [Olin](decision.jpg) show the two beams, moving boat and verdict. The paired sightline images are from the camera adjustment before the final pedestal fit.
- [Approach](approach.jpg), [entrance](entrance.jpg), [ink keeper](ink.jpg). Earlier view above, revised view below. Entrance draws fell from 326 to 309 and primitives from 57,790 to 55,688. Approach increased from 324 to 328 draws. The door plank across the entry camera is gone.
- [Collector](collector.jpg), [Gale](gale.jpg). Earlier views above the new warnings. See [test method](../../../tests/feint/README.md). Each stationary player takes a single 24-point hit. The active test separately guards and runs out of range against three bosses.
- [Pause and save](saved.jpg), [Continue](continue.jpg), [restored world](loaded.jpg), [slot list](load-list.jpg) from the exported Linux game with two process launches. [Touch comparison](touch.jpg) and [menu tests](menu-tests.md) cover synthetic input, changed files and confirmation.
- No physical handset, hardware GPU benchmark, player study or signed distribution. The time displayed in the menu reflects the disposable test system clock.

## Reproduce

Start in the repository root with Godot 4.8 on PATH. Use an isolated profile even for manual tests. The graphical tests require an active display. Each run of jackal.sh stages an assembly government, plays the flood case with an automated route, then resumes its slot through Continue. The cutters variant changes the prior ruling in memory only inside its disposable test.

```sh
export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
godot --headless --path game --import
for suite in tablet_goals feint hall_slots hall touch cubit river weapons hosts kin quay law sandbox school campaign; do tests/run.sh "$suite" || exit 1; done
tests/jackal.sh --walk
tests/jackal.sh --touch --crown --cutters --stocked
tests/jackal.sh --views
for view in thoth market_profile; do
  export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
  godot --path game --resolution 960x540 --audio-driver Dummy --fixed-fps 24 --script "$PWD/tests/$view.gd" -- --touch
done
mkdir -p /tmp/vesper-linux
godot --headless --path game --export-release Linux /tmp/vesper-linux/Vesper.x86_64
XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)" /tmp/vesper-linux/Vesper.x86_64
```

## Campaign measurements

The old settlement save returned through Continue. A headless walk with ordinary movement input, mouse yaw and Use covered 109.32 m in 108.20 seconds. This includes 71.4 seconds of automatic reading pauses at 200 words per minute and 36.22 seconds of active game time. Loading and the final verification restart are excluded. The player knew the route. This gives no estimate of blind discovery or full campaign playtime. The separate accelerated river check ran 37 checkpoints in 156.15 simulated seconds. Its earlier reign is staged.

## Crowded street

The market test used a 960 × 540 touch viewport, 24 fixed render steps per simulated second, two llvmpipe threads, ten warmup frames and 36 measured frames per run. The automated story test also occupied a CPU core. Compare the first and last rows with the middle pair. These are measured wall times. The scene remains slow on software rendering.

| Order | Source | Median ms | P95 ms | Draws | Primitives | Texture MiB | Peak process KiB |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | dab9b6f | 207.62 | 387.12 | 472 | 184,051 | 177.95 | 1,124,716 |
| 2 | Third | 208.50 | 385.36 | 472 | 184,051 | 181.49 | 1,129,204 |
| 3 | Third | 191.61 | 326.92 | 472 | 184,051 | 181.49 | 1,129,848 |
| 4 | dab9b6f | 195.02 | 323.51 | 472 | 184,051 | 177.95 | 1,124,608 |

The new Archive artwork adds resident texture memory. These runs do not show a consistent frame-time shift. The market test starts a new game before the river rescue is available. A late-game visit with its lights and pilot is a distinct performance case.

## Close combat

Same software renderer, desktop controls and 960 × 540 window. Each test measures a 25-frame Collector attack and a 20-frame Gale attack at fixed 15 Hz simulation. Each profile uses a fresh process. CPU contention varied. These samples include a second comparison with reversed run order. Medians moved in both directions. The extra geometry is repeatable.

| Order | Source | Collector ms | Gale ms | Peak process KiB |
| --- | --- | ---: | ---: | ---: |
| 1 | dab9b6f | 192.09 | 176.62 | 1,191,796 |
| 2 | Third | 125.10 | 204.45 | 1,198,188 |
| 3 | Third | 154.06 | 144.08 | 1,216,368 |
| 4 | dab9b6f | 137.93 | 175.08 | 1,207,076 |

Framing costs 18 additional draws and 10,034 additional primitives at the Collector, 16 draws and 4,335 primitives at Gale. A separate 0.19 radian variant cut the Collector to 57,356 primitives but pushed Gale to 146 draws and 67,672 primitives. It also crowded the silhouettes. The shipped test uses 0.27 radians at full strength. Check scenery occlusion and GPU timings on physical hardware before widening the use of this camera.

## Evidence

[Functional checks](checks.txt) · [Rescue branches](river.txt) · [Longer campaign](campaign.txt) · [Optional profile](bridge.jpg) · [Start the watch](offer.jpg)

The optional profile in the Linux package is a copy of an automated campaign save from an earlier build, resumed through Hall and walked to the south bridge. It starts before acceptance. Use the separate profile command in PLAY.txt. The profile contains story spoilers and autosaves normally.

The accelerated campaign regression completed 190 checkpoints through the Purple Piper verdict in 943.37 simulated seconds. It uses scripted movement and advances text. Separate tests cover post-coronation and flood gameplay. The prior 628-checkpoint continuous route was not repeated on this revision. The final visual adjustment extends the lamp pedestal down to the parapet. The progression logic, combat camera, Archive and menu are unchanged by this adjustment.
