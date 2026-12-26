# From the Hall to Rose Market

Godot 4.8 stable, Linux x86-64, 1280×720 compatibility renderer on llvmpipe, 26 December 2026. This is a local export of [b94208f](https://github.com/apv022/vesper/commit/b94208f52303feb1393feefb0a9c2959a765116a), using an empty data directory. Default startup, no scene overrides, scripts, pilot switches or imported player profiles. Inputs came from a virtual keyboard on a disposable display.

1. [Title](title.png) → Enter → [slot selection](pick.png) → Enter → [loading](start.png).
2. [First steps](walk.png) → Escape → Down → Enter on [Save Game](saved.png). The saved position was (0.25, −0.014, 18.836).
3. Restart the executable with that same data directory. [Continue](continue.png) → Enter → [restored traveler](loaded.png) → [pause](repause.png).

## Art review

These additional frames use the source scene and fixed camera harnesses, separate from the export test. Compare [original traveler](../../pathfinder/captures/traveler-close.jpg) with [current close-up](pathfinder-close.png), [chase](pathfinder-back.png) and [sprint](pathfinder-sprint.png). Compare the [original lane](../../rose/base-lane.png) with the combined [morning facade](rose-lane.png) and [dusk](rose-dusk.png). The sleeve hems, braid and clasp now resolve at close range. The face still holds one expression and the market repeats stall fabrics. At the side angle the officer overlaps the hero. Review those together with the next costume pass.

Run after importing the project. These scripts write to their temporary data folders.

```sh
export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
godot --path game --resolution 1280x720 --fixed-fps 24 --audio-driver Dummy --script "$PWD/tests/pathfinder_views.gd"
godot --path game --resolution 1280x720 --fixed-fps 24 --audio-driver Dummy --script "$PWD/art/rose/views.gd"
```

## The missing cubit

[Walk log](river.txt) • After New Game the harness sets the government to an assembly, positions the player beside the petition seat, and then uses normal movement and interaction. No teleport between shrines. All 37 points passed, including return, clinic ruling, ending and slot-state assertion. 156.15 simulated seconds at a sprint with dialogue skipped. Run `tests/run.sh river` to reproduce it. The full realm test now appends this circuit after the original 592 points.

## Officer and traveler together

Later integration of [Vey](../../vey/README.md) • [street](officer-street.png), [interaction](officer-talk.png), [profile](officer-profile.png), [inspection](officer-detail.png), [hostile swing](officer-strike.png). The detail camera is staged at 0.83 m, closer than normal zoom. Test the combined cast with `tests/vey.gd` headless at fixed 24 fps and `tests/vey_views.gd` with rendering at fixed 30 fps. Use a fresh disposable profile per script. Bind, weapon reach, quest, damage and recovery passed. Both boots were within 11 mm below the paving in Look. The beard and crest still show hard edges at inspection distance.
