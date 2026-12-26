# Lieutenant Vey at Rose Market

Start with `godot --path game`. The officer stands beside the fire at the first objective. Adding `-- --classic-vey` keeps his original Marketfolk costume. This isolated study changes one named resident in [registration](../../game/townsfolk.gd).

| Rose Market camera | Guard | Officer |
| --- | --- | --- |
| Standard zoom, 5.77 m to chest | [Street](captures/guard-street.jpg) | [Street](captures/officer-street.jpg) |
| Minimum zoom, 2.26 m | [Conversation](captures/guard-talk.jpg) | [Conversation](captures/officer-talk.jpg) |
| Side at 2.54 m | [Profile](captures/guard-profile.jpg) | [Profile](captures/officer-profile.jpg) |
| Hostile swing | [Strike](captures/guard-strike.jpg) | [Strike](captures/officer-strike.jpg) |
| Paused inspection, camera moved to 0.83 m | [Detail](captures/guard-detail.jpg) | [Detail](captures/officer-detail.jpg) |

These JPEGs come from the main scene on Godot 4.8, Linux, llvmpipe, economy lighting at 1280 × 720. The capture clock is fixed at 30 Hz. The view script positions the traveler and sets weather and time. Only the inspection frame overrides the normal camera position. Hostility is set directly to demonstrate a strike.

## Model and budget

The [Blender scene](Vey.blend) retains an editable weighted mesh, packed fabric relief, surface wear and a facial color map with a fine brow scar. Vey wears a cheek guard helm with a short madder crest, matching wrapped mantle, a fluted breastplate and overlapping waist guards. His oval shield carries the same sunburst and enamel as his armor. The tapered beard, weathered face and gray strands belong to this officer. His expression is fixed. The crest and collar follow the skeleton without independent simulation.

The [adapter](../../game/vey/officer.gd) replaces only the rendered costume. Both meshes share twelve materials on the live Marketfolk skeleton. The original animation player, Crate prop, steering, gameplay capsule, quest ID, blade reach and combat timing stay in place. The near mesh has 27,915 triangles and the standard street mesh has 7,581 before automatic engine reductions. Both are resident. The adapter switches to the detailed mesh inside 3.15 m and back outside 3.6 m. Close inspection still shows some angular trim, especially on the beard and crest. Inspect further poses for intersections before wider use. Hardware performance and physical mobile rendering remain unverified.

The disposable test exercises first conversation and a staged return with proof. Vey grants the pass and 15 copper, then attacks when hostility is forced. Both runs recorded 24 damage to the player, knockdown and revival of the officer. The pilot test checks both levels, 22 named inverse binds against live rest transforms, normalized weights, shield attachment and sword reach. At the conversation mark the boot soles sat 9.7 to 10.1 mm into the physics floor. The top of the iris was 1.686 m in bind space at both levels, close to the original eye center at 1.687 m.

## Sources

The [Marketfolk rig and motion](../marketfolk/CREDITS.md) and [royal study workflow](https://github.com/apv022/vesper/tree/029a4e5335b4de2e09a6cfc99f25ab653e0ddcda/art/lark) come from Vesper. New modeling, material work and scripts follow the [project AGPL v3 license](../../LICENSE). The [campaign credits](../../Credits.md) also apply.

The anatomy uses the [MakeHuman hm08 mesh, morphs and rig data](https://github.com/makehumancommunity/makehuman/tree/a8bc2d54ff0ac92e78ff71431b1023eda42bf482/makehuman/data) under [CC0 1.0](https://github.com/makehumancommunity/makehuman/blob/a8bc2d54ff0ac92e78ff71431b1023eda42bf482/LICENSE.ASSETS.md). The six files in [SOURCES.sha256](SOURCES.sha256) carry CC0 declarations. Credits include Data Collection AB, Joel Palmius, Jonas Hauquier and original target artist Manuel Bastioni.

## Reproduction

Set MH to the pinned upstream checkout. Run from the Vesper root with Blender 4.3.2. The first command after verification rebuilds the editable source from Wardrobe. To keep manual edits to Vey.blend, run only the reduction commands.

```sh
manifest="$PWD/art/vey/SOURCES.sha256"
(cd "$MH" && sha256sum -c "$manifest")
blender -b --python-exit-code 1 -P art/vey/forge.py -- "$MH/makehuman/data"
blender -b --python-exit-code 1 -P art/vey/reduce.py -- near
blender -b --python-exit-code 1 -P art/vey/reduce.py -- far
```

The committed exports suffice for these Linux checks. The view script requires a display.

```sh
export XDG_DATA_HOME=$(mktemp -d /tmp/vesper-test-vey-XXXXXX)
godot --headless --path game --import
for flag in "--classic-vey" ""; do
  export XDG_DATA_HOME=$(mktemp -d /tmp/vesper-test-vey-XXXXXX)
  godot --headless --path game --fixed-fps 24 --script "$PWD/tests/vey.gd" -- $flag
  export XDG_DATA_HOME=$(mktemp -d /tmp/vesper-test-vey-XXXXXX)
  godot --path game --audio-driver Dummy --fixed-fps 30 --script "$PWD/tests/vey_views.gd" -- $flag
done
```
