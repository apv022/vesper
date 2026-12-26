# Journey previews

Desktop and touch sheets show the original row above the revised view. The individual files include the fresh title, Continue, pause, Load Game and the confirmation shown before replacing an existing slot. Desktop uses 1280 × 720, touch uses 1080 × 486. Godot 4.8 rendered them with Mesa llvmpipe, synthetic controller, keyboard and touch events. No physical controller or phone was tested.

The harness starts the configured main scene in a fresh disposable profile. It uses a damaged first slot and a real new game in the second, stages 37 copper and an active search for Three rays, pauses, saves and returns to title. The first process also checks that cancelling or confirming a changed slot preserves the newer save. A separate headless process then uses Continue on the same profile. The placeholder damaged file stays untouched.

Both previous and current versions used matching visual checks. The revised tests include stick hysteresis, a HUD visibility check, accessibility labels and stale replacement protection. For each desktop or touch session use an empty data directory. Append -- --touch to the first command for touch.

```sh
export XDG_DATA_HOME=$(mktemp -d /tmp/vesper-test-tablet-XXXXXX)
godot --path game --audio-driver Dummy --resolution 1280x720 --fixed-fps 24 --script "$PWD/tests/tablet.gd"
godot --headless --path game --fixed-fps 24 --script "$PWD/tests/tablet.gd" -- --restart
```

The live pause preview uses the active compass. Dynamic saved destinations can show their wider quest, as saved files lack live world positions for some steps. Timestamps use the file's UTC modification date. The card reads the same slot format. The new quest validates its own progression keys.
