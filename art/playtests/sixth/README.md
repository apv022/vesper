# The first boat

[Hearing gallery](hearing.jpg) · [Linux captures](linux.jpg) · [Market comparison](market.jpg) · [Frame samples](timings.jsonl) · [Checks](checks.txt)

Source 955baa7145ff1176656afc6e66624612ef9905c9 follows [the ferry](../fifth/README.md). Look for Ada in Rose Market after deciding who runs the crossing. Deferring leaves the complaint open. Taking testimony adds a moving marker for Bata. Under the pilots, order a rota. Under the watch, order a single seal covering both banks. Either way, you can instead fund night work. Check Decisions and Ada's shift after loading. The camera stays on the live witness. Hands, hair and expressions still need close work. No new third-party materials were introduced.

## Build and play

Use Godot 4.8 with matching Linux templates and an X11 session for graphics checks. From the repository root run

```sh
set -e
export GODOT=godot LP_NUM_THREADS=2
godot --headless --path game --import
mkdir -p /tmp/vesper-sixth
godot --headless --path game --export-release Linux /tmp/vesper-sixth/Vesper.x86_64
XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)" /tmp/vesper-sixth/Vesper.x86_64
```

For the unsigned playtest ZIP, extract the Linux directory, keep the PCK next to the executable and run the following inside Linux. Use a fresh copy for each choice. For a clean opening substitute test-profile for ada-profile.

```sh
chmod +x Vesper.x86_64
XDG_DATA_HOME="$PWD/ada-profile" ./Vesper.x86_64
```

Choose Continue. Press E near Ada, 1 to hear her, E to close the tablet. Follow the compass to Bata. The included late-game fixtures skip earlier play. Automated checks start from a copy of the post-rescue slot and stage travel between witnesses. Touch uses simulated events. No physical mobile device or hardware GPU test.

## Repeat the checks

```sh
for suite in campaign hall_slots hall tablet_goals touch feint kin quay folk sandbox law school weapons hosts shore locks cubit river
do
  tests/run.sh "$suite"
done
export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
godot --headless --path game --fixed-fps 60 --script "$PWD/tests/campaign.gd" -- river
godot --headless --path game --fixed-fps 60 --script "$PWD/tests/olin.gd" -- --seed
seed="$XDG_DATA_HOME"
for mode in "--touch" "--desktop --crown" "--touch --wage" "--desktop --crown --wage"
do
  export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
  cp -r "$seed/Vesper_Year_of_the_Fox_01" "$XDG_DATA_HOME/"
  godot --headless --path game --fixed-fps 60 --script "$PWD/tests/ada.gd" -- $mode
done
```

The route clocks of 943.37 seconds and 156.15 seconds are accelerated campaign and river simulations. The 18 suites preceded the exported camera cleanup fix and sample placement adjustment. Both witness paths were rechecked after the camera fix. The corrected sample enters Ada's conversation through the exported Hall.

## Performance

Economy coalesces ambient poses on physics catch-up frames and uses the existing masonry color map for grain. Full keeps its detailed material. Combat and active reactions retain pose updates. For each checkout launch the sixth test script by absolute path with a new profile. Run baseline, candidate, candidate, baseline sequentially.

```sh
XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)" LP_NUM_THREADS=2 godot --path game --audio-driver Dummy --resolution 960x540 --script "$PWD/tests/realtime.gd" -- --touch
```

Main 00a52d9 and sixth 955baa7 on llvmpipe at 0.68 scale, normal clock. Median / p95 wall milliseconds over 72 frames per scene per version. Tide is the Collector fight and beacon is Storm Keep. The limits are +5% median and +15% p95 for each scene. Short software-renderer runs are noisy and do not predict phone performance.

| Scene | Main | Sixth | Sixth vs main |
|---|---:|---:|---:|
| market | 125.6 / 153.6 | 132.2 / 168.4 | +5.3% / +9.6% |
| tide | 88.8 / 115.3 | 76.7 / 105.6 | -13.6% / -8.5% |
| beacon | 98.8 / 140.1 | 88.1 / 106.3 | -10.8% / -24.1% |

Both fights passed. Rose Market missed the median limit by 0.3 percentage points, so keep this build off main. The fifth comparison measured a 16.2% market penalty against its own paired baseline. The two sets are independent. A follow-up should isolate market stalls, crowd skinning and ground fill cost on a hardware GPU. The comparison shows main above and the sixth build below using tests/pylons.gd at fixed 24 fps with the same touch viewport, camera and seed.

Linux ZIP SHA-256 `eeccf6bd8a2383bd76a4a350ed422df7a320d53eb524f384b3d744ff94077f29`.

## Export review

The captures show the stock Linux executable with X11 keyboard input. New Game, Settings, save, return confirmation, Continue, load after relaunch, the south bridge briefing, Olin's watch ruling and Gale's stagger and spear telegraph were visible. The first unattended combat load ended back in the market. On a fresh copy, holding guard during load and striking reduced Gale from 65 to 58 before the player fell. The next frame after roll input was already a respawn. A successful dodge, a complete boss victory and a continuous human playthrough remain unverified. The bridge, ferry and market scenes used separate saves. Both market views produced the same 920-entry collision hash.
