# The two salt lighters

[Before](before.png) and [after](port.png) use the same Wreck Bay port camera with the coastal pilot enabled. [The breach](hull.png) is visible from the east. These are Linux Godot 4.8 gameplay captures at 1280×720. The original coast checkpoint is b2f9b98. The western boat now lists into the sand. One existing route lamp moves seven metres along the road to clear its bow. The eastern mast carries the cargo choice.

Original geometry and rigging for Vesper. [Weathered Brown Planks](https://polyhaven.com/a/weathered_brown_planks) by Dimitrios Savva and Rico Cilliers are [CC0](https://polyhaven.com/license). The three 1K JPEG inputs are the diffuse, OpenGL normal and ARM maps from the [Poly Haven download directory](https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/weathered_brown_planks/weathered_brown_planks_diff_1k.jpg). Sails and rigging use authored vertex colors and static folds. Blender 4.3.2 source has packed textures. Run the following from the project root on Linux.

```sh
blender -b --python-exit-code 1 -P art/lighter/build.py
export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
godot --headless --path game --import
godot --path game --fixed-fps 24 --script "$PWD/tests/wreck_views.gd" -- --coast-pilot
godot --headless --path game --fixed-fps 60 --script "$PWD/tests/wreck_physics.gd" -- --coast-pilot
godot --headless --path game --fixed-fps 60 --script "$PWD/tests/salvage.gd" -- --coast-pilot
```

The hull and sail have 20,192 triangles. Rigging and fasteners add 9,236 triangles within 29 metres. Godot generates mesh LODs and culls the hull at 125 metres. Each wreck has a 920-triangle double-sided collision shell with a low breach, deck, thwarts and mast. Both hulls, decks, masts and cargo flag states passed probes. The salvage quest, Chain Lift approach and west inlet walk passed. Complete deck traversal and physical device performance remain unverified.
