# Traveler stance and market turns

[Controller capture](road.mp4) · 60 frames at 24 simulation frames per second, Linux Godot 4.8 compatibility renderer. The camera starts beside the traveler and follows the player's walk, sprint, stop and strike. Landscape, input and player state come from Vesper.tscn. The scene and position are staged. The clip has no audio and its playback rate says nothing about physical frame rate.

## Stance checks

Measured with tests/stride.gd at fixed 60 Hz on the same road. This samples the left heel at stride phases 0.48–2.52 radians, after acceleration. The penetration column is the amount below world y = 0, not a distance from the terrain mesh.

| Version | Mode | Stance samples | Median slide, m/s | Max below zero, mm |
| --- | --- | ---: | ---: | ---: |
| 6edee46 | Walk | 92 | 0.3696 | 14.07 |
| Updated | Walk | 92 | 0.0162 | 14.07 |
| 6edee46 | Sprint | 92 | 0.7209 | 11.55 |
| Updated | Sprint | 92 | 0.0230 | 12.10 |

The correction moves the thigh while the foot bears weight. It releases before toe-off and fades for a dodge, attack, flight or collapse. The right side uses a half-cycle offset. This check covers the jointed Traveler on flat ground. Uneven slopes, the armored skeleton and the full speed range are outside its scope.

The separate reaction test drives a resident through a turn, walk and flinch. It checks that head lead settles and both clip transitions release. The watch school and sandbox suites exercise the existing live guard and resident logic. Combat contact timing, collision, controller speed, routes and damage remain owned by the existing game.

## Reproduce

```sh
godot --headless --path game --import
XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXX)" godot --headless --path game --fixed-fps 60 --script "$PWD/tests/stride.gd"
godot --headless --path game --script "$PWD/tests/reaction.gd"
tests/run.sh school
tests/run.sh sandbox
export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXX)"
godot --path game --resolution 768x432 --fixed-fps 24 --audio-driver Dummy --script "$PWD/tests/weight.gd"
ffmpeg -framerate 24 -i "$XDG_DATA_HOME/%03d.png" -frames:v 60 -c:v libx264 -crf 17 -pix_fmt yuv420p -movflags +faststart road.mp4
```
