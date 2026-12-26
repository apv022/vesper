# Vesper • Year of the Fox

Launch with Godot 4.8 from the repository root.

```sh
godot --headless --path game --import
godot --path game res://Hall.tscn
godot --path game res://Hall.tscn -- --touch
```

The menu opens the existing Vesper scene. The backdrop is a Godot capture of Rose Market in this campaign at 18:07 with the royal armor, HUD hidden and camera offset. Wind, type and credits come from the existing project. These are actual software OpenGL frames from Linux. The touch run uses a wide window and synthetic taps, with no physical phone or gamepad verification.

| Flow | 1280 × 720 | 1080 × 486 touch |
| --- | --- | --- |
| Fresh start | [Title](desktop-title.jpg) | [Title](touch-title.jpg) |
| Existing save | [Continue](desktop-continue.jpg) | [Continue](touch-continue.jpg) |
| Settings | [Options](desktop-settings.jpg) | [Options](touch-settings.jpg) |
| In play | [Pause](desktop-pause.jpg) | [Pause](touch-pause.jpg) |
| Replace slot | [Confirmation](desktop-overwrite.jpg) | [Confirmation](touch-overwrite.jpg) |
| First decree | [Continue your reign](desktop-ending.jpg) | [Continue your reign](touch-ending.jpg) |

Use arrows and Enter, D-pad and A, mouse or touch. Escape, B or Android Back returns through menu pages. Pause with Escape outside dialogue, Start, the touch pause icon or Android Back. Thumbsticks move and look. Shoulders guard and run. A interacts, X attacks, B rolls and Y jumps. Left, up, right and down pick dialogue options 1–4.

Continue selects the last saved slot. The original court1.cfg remains readable via Load Game. Its first import uses a free slot. New games choose one of three slots. Existing valid slots require confirmation and unreadable files stay protected. Each new file retains the campaign ConfigFile fields with an additional save timestamp and integrity check. The standalone Vesper.tscn still uses the original file. Manual edits invalidate the slot checksum. Keep backups before moving data.

## Repeat the checks

Each command uses a fresh disposable profile. The first two produce screenshots in XDG_DATA_HOME. The last test writes an original save through the standalone scene and verifies import, malformed state, non-finite values and changed files.

```sh
XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXX)" godot --path game --fixed-fps 24 --audio-driver Dummy --resolution 1280x720 --script "$PWD/tests/hall.gd"
XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXX)" godot --path game --fixed-fps 24 --audio-driver Dummy --resolution 1080x486 --script "$PWD/tests/hall.gd" -- --touch
XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXX)" godot --headless --path game --fixed-fps 24 --script "$PWD/tests/hall_slots.gd"
```

### After the flood

[Late ending on simulated touch](touch-flood.jpg) follows a river ruling after the settlement. The Hall harness stages both ending conditions, waits for the player to dismiss the verdict, resumes, saves, returns to title and continues. All 18 checks passed in both headless and 960×540 synthetic touch runs. The separate cubit harness covers the actual investigation choices.

The subsequent controller pass adds a pause guide and two headless checks for opening Watch and selecting its fifth choice with X. The 20-check run used synthetic controller events. The earlier pause screenshots predate the Controls row.
