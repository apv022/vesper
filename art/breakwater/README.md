# Breakwater · Wreck Bay

Two beached coastal traders share twelve Godot 4.8 modules with the shoreline kit. The rigged lighter has a split teal sail, sprung planking, snapped mast and broken transom. The stripped hull exposes the ribs and keel. Both have a walkable gangway, grating and foredeck.

| [Rigged lighter](shots/lighter.png) | [Salvaged hull](shots/husk.png) |
|---|---|
| ![Lighter](shots/lighter.png) | ![Stripped hull](shots/husk.png) |

[Boarding](shots/boarding.png) · [Foredeck](shots/foredeck.png) · [Cliffs](shots/shore.png) · [Wet sand](shots/tide.png) · [Coastal plants](shots/heath.png) · [Distance](shots/distance.png) · [Integration manifest](MANIFEST.md)

## Play the inspection scene

Run from the repository root on Godot 4.8 stable.

```sh
godot --headless --path game --import
godot --path game res://breakwater/gallery.tscn
```

Use the arrow keys to cycle cameras. Tab enters walk mode at the foot of the gangway. Hold W to board, then turn left toward the bow. Use WASD to move, Q/E or right-drag to turn. Tab returns to the cameras. Escape exits. The beach is a test stage with an open edge. Falling off returns to a fixed view. To recapture the images append `-- --capture="$PWD/art/breakwater/shots"` to the second command.

## Editable originals

[breakwater.blend](breakwater.blend) was built and reopened in Blender 4.3.2. It contains 24 meshes laid out in two groups, linked to nine PNGs via relative paths. Each retains editable faces, UVs and a Pigment corner colour layer. Linked Blender materials preview the colours and maps. Keep the repository layout. A module’s origin defines its placement, so edit in mesh space. The display grid transforms are discarded on bake.

[breakwater.glb](breakwater.glb) is the exchange file used by the Godot bake. Export triangulates the opened meshes in memory, leaves the saved .blend untouched, and uses +Y up, normals, tangents, UVs and active vertex colours. Material names select shared Godot resources. No embedded images, animation or Draco compression. To publish hand edits, run from this directory after importing the project.

```sh
blender -b breakwater.blend --python-exit-code 1 -P export.py
godot --headless --path ../../game --script "$PWD/bake.gd" -- "$PWD/breakwater.glb"
godot --headless --fixed-fps 60 --path ../../game --script "$PWD/verify.gd"
godot --headless --fixed-fps 60 --path ../../game --script "$PWD/walk.gd"
```

For a full procedural rebuild, save hand edits elsewhere first. The following replaces the maps, Blender source, exchange file and baked resources. patina.py uses Python 3.12, NumPy, SciPy and Pillow. build.sh invokes Blender, Godot and both tests.

```sh
python3 patina.py
godot --headless --path ../../game --import
bash build.sh
```

## References and credits

All new meshes, PBR maps and scripts are original work under Vesper’s [AGPL-3.0 license](../../LICENSE). The gallery’s shallow-water shader is local to the inspection scene. No external assets or music were added.

* [Viking Ship Museum, Skuldelev 3](https://www.vikingeskibsmuseet.dk/en/visit-the-museum/exhibitions/the-five-viking-ships/skuldelev-3) gives a 14 m coastal trader as a scale reference. The fictional lighter has an 11.6 m hull and a deliberately broad working deck to fit Wreck Bay.
* [Weathered pirate ship breakdown](https://80.lv/articles/creating-weathered-pirate-ship-with-unreal-engine) informed the choice to vary plank tone while sharing a small material palette. The boarding capture shows chipped colour bands, exposed pegs and darker wet timber.
* [Swapnil Dam’s Scottish coastline](https://80.lv/articles/stunning-scotland-coastal-cliff-environment-brought-to-life-with-houdini-ue5) informed the stepped skyline, shadowed undercuts and plant clusters. This kit uses faceted ledges and opaque leaves to keep distant variants inexpensive.
