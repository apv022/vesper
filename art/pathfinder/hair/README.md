# Pathfinder hair study

[Watch the turn and stop](turn.mp4). Left shows the original braid on commit 3a7fee3. Right shows the articulated version. Both takes use the main campaign, the same sprint and directional changes, and 54 frames recorded at a fixed 15 Hz. Each view is 800 × 450. The clip is silent.

| Game view | Original | Articulated |
| --- | --- | --- |
| Conversation distance | [Front](old-front.jpg) | [Front](new-front.jpg) |
| Nearest zoom | [Rear](old-back.jpg) | [Rear](new-back.jpg) |
| Standard 3.92 zoom, second mesh | [Street](old-street.jpg) | [Street](new-street.jpg) |
| Paused inspection camera | [Detail](old-detail.jpg) | [Detail](new-detail.jpg) |

The stills are 1280 × 720 Godot 4.8 captures on Linux with economy lighting. The final inspection frame places the camera 54 cm from the head. The gameplay frames use regular zoom and tilt. Software rendering here does not establish mobile or hardware performance.

## Motion

The [editable Blender source](../Wayfarer.blend) carries the asymmetric fringe, chestnut accents, temple wisps, low knot and a woven braid with a narrow brass tie. Each section of the plait blends between the adjacent bones. The two temple locks respond more quickly to changes of direction. All five animated hair bones retain weighted vertices at both detail levels.

[Wayfarer](../../../game/pathfinder/wayfarer.gd) feeds the existing filtered turn, wind and travel response into three damped sections on the physics clock. Each section follows the last with a delay. Positions remain attached to the head while the angle of each section is solved relative to the torso. Minimum backward pitch keeps the braid away from the collar, with extra clearance during a roll. These angular limits approximate contact. Hair can still cross fabric in untested poses. The fringe and crown stay attached to the head.

## Verification

The near model contains 79,646 triangles and the gameplay model contains 22,538 before automatic engine reductions. Relative to the previous traveler that adds 16,898 at conversation distance and 1,204 in the regular street view. The near mesh retained the exact original eye and skin vertex positions below 1.69 m. The scalp material now leaves a higher forehead beneath the offset fringe. The underlying animation sources, sword axis and player collision shape are unchanged.

The [campaign motion check](../../../tests/pathfinder.gd) verified all 23 rest and bind transforms at both levels, normalized weights, a roll, a strike, the change to royal armor and the return to the traveler. During the turn sequence the maximum separation between root and tip angle inputs was 0.494 radians. The tip input settled within 0.053 radians of neutral. The middle joint stayed at least 0.190 m behind the torso origin. This checks the swing limit at one point on the chain. It does not prove clearance for every vertex.

## Reproduce

Follow the [source and import instructions](../README.md). Run from the repository root with a disposable Linux profile and a display. Omit the last two commands to run the motion checks only.

```sh
export XDG_DATA_HOME=$(mktemp -d /tmp/vesper-test-hair-XXXXXX)
godot --headless --path game --fixed-fps 24 --script "$PWD/tests/pathfinder.gd" -- --pathfinder
godot --path game --resolution 1280x720 --audio-driver Dummy --fixed-fps 15 --script "$PWD/tests/tress_views.gd" -- --pathfinder
godot --path game --resolution 800x450 --audio-driver Dummy --fixed-fps 15 --script "$PWD/tests/tress_views.gd" -- --pathfinder --film
```

To capture the original, run the same view script against the game directory at 3a7fee3 in a second disposable profile. The view script accepts either version of the player.
