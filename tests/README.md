# Playing through a build

Import with stock Godot 4.8 from the repo root. The Linux runner creates a fresh XDG data directory for each run and prints its location. Each harness refuses the normal user data directory. For other engine paths set the GODOT environment variable.

```sh
godot --headless --path game --import
tests/run.sh roads
tests/run.sh branches
tests/run.sh touch
tests/run.sh campaign
tests/run.sh deliveries
```

- **roads** starts at each road head and runs the player along its centre line. Review a stuck point for physical barriers before moving the itinerary.
- **branches** exercises decisions directly, including an incomplete tune across a save, an inherited crown, both lenses, calls to the bells, the safe conduct, the printed judgment, duplicate delivery rewards and a fatal hit.
- **touch** exercises the overlay hit targets and stick thresholds. Android hardware remains a separate test.
- **campaign** boots the project’s main scene, steers the analog controller, fights, selects dialogue choices and checks the pardon and two optional errands. A fixed simulation clock runs independently of wall time. The test sprints, skips reading time and knows the routes. The timings describe this run only.
- **deliveries** extends the same continuous playthrough with the three exchange markets.

To collect real scene samples in a graphics session, use a separate data directory for each command. The views harness stages characters and camera positions, so its pictures demonstrate rendering independently of the campaign run.

```sh
export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
godot --path game --resolution 1280x720 --audio-driver Dummy --script "$PWD/tests/views.gd"
export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
godot --path game --resolution 960x540 --audio-driver Dummy --script "$PWD/tests/views.gd" -- --touch
```
