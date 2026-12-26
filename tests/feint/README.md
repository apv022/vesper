# Reading a Breakwater attack

The two tips on the bar meet when the weapon first becomes dangerous. They stay together until the sweep connects, is interrupted, or passes its last possible hit. The bar uses the contact phase even with flashes disabled. A turned or distant player gets the ordinary camera back. The lens orbits with the collision boom and leaves input yaw alone.

Run at the repository root with a Godot 4.8 import. Use fresh disposable save directories on Linux.

```sh
XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)" godot --path game --headless --fixed-fps 60 --script "$PWD/tests/feint.gd" -- --touch
tests/run.sh weapons
tests/run.sh touch

for mode in desktop touch; do
  export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
  echo "$mode captures in $XDG_DATA_HOME"
  godot --path game --resolution 960x540 --fixed-fps 15 --audio-driver Dummy --script "$PWD/tests/feint_views.gd" -- "--$mode"
done
```

The capture harness launches slot 1 through the title menu and stages a fight at each boss's home. The player stands still at 1.59 m with normal zoom. The ranged attack is delayed to isolate melee. The harness saves four frames per attack, from preparation through contact and recovery. It samples draw calls and primitives during attacks. Wall times include software rendering and scheduling, so these are unsuitable for estimating device frame rates.

## Combat render sample

Godot 4.8 Compatibility with Mesa llvmpipe on Xvfb, 960 × 540 window, fixed 15 Hz render steps, desktop HUD. These are medians over 25 Collector and 20 Gale attack frames. Orbiting the camera exposes more scenery at these two approaches. The guard and run tests use simulated touch on desktop.

| Fight | Draws at dab9b6f | Draws with warning and orbit | Primitives before | Primitives after |
| --- | ---: | ---: | ---: | ---: |
| Collector | 177 | 195 | 49,690 | 59,724 |
| Gale | 125 | 141 | 61,547 | 65,882 |

For matched images, run the same script against both builds. Compare tide1.png and beacon1.png just before contact, then tide2.png and beacon2.png with 76 HP. Both versions deliver a single 24 damage hit. The lightning toggle was off. The original damage vignette remains.
