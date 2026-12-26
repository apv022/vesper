# A moving face and a fitted shoulder

The near mesh includes two Blender shape keys. Blink draws the upper and lower lids together and recesses the sclera while they meet. Exertion moves the jaw and brow in response to breathing, attacks and damage. The street mesh omits both keys. These are simple expressions without gaze tracking, speech or lip sync.

The shoulder is cut into overlapping strips with a leather binding, raised edge and inset fastenings. The weapon hand follows the metacarpal fan and curls about a 34 mm grip. The wrist carries part of the aiming rotation up to a limit. The inverse correction keeps the blade on its original attack axis. Fingers use a posed grip, without independent finger animation.

[Standing](ready.png) · [Rest](rest.png) · [Blink](blink.png) · [Exertion](strain.png)

These are actual in-engine inspection views with fixed lighting. The first camera is 1.2 m from the subject. The last three are staged at 58 cm. The script freezes the body to isolate expression controls. For ordinary camera movement see the [groom comparison](../hair/README.md).

```sh
XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)" godot --path game --resolution 1280x720 --audio-driver Dummy --fixed-fps 24 --script "$PWD/tests/portrait.gd"
GODOT=godot tests/run.sh pathfinder
```

The combined model measures 82,774 triangles near and 23,423 at ordinary chase distance. The 23 bind transforms match. The close mesh is reserved for the protagonist. No crowd or hardware budget follows from these counts. Check extreme sword poses, overlap under the cowl, crown strands and hair against the back of the neck before treating this as final.
