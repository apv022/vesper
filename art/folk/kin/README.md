# Resident builds

The campaign camera shows the [market walk](live-walk.jpg) and approaches to [Sela](live-Sela.jpg), [Tavi](live-Tavi.jpg) and [Bram](live-Bram.jpg). These 960 × 540 views use the normal camera, with scripted approach positions and zoom.

Each row pairs two people who share the same Blender study. The source model, layered hair, skeletal action, lighting and camera are the same in each comparison. The close camera is 63 cm from the pair. Each actor is raised or lowered to match the baseline eye line. The outfit camera uses the original heights at ground level. Both are staged in the live market with Godot 4.8, llvmpipe and a 960 × 600 viewport.

| Pair | Original faces | New faces | Original outfits | New outfits |
|---|---|---|---|---|
| Tavi and Olin | [Before](before-Tavi-faces.jpg) | [After](after-Tavi-faces.jpg) | [Before](before-Tavi-fit.jpg) | [After](after-Tavi-fit.jpg) |
| Bram and Giles | [Before](before-Bram-faces.jpg) | [After](after-Bram-faces.jpg) | [Before](before-Bram-fit.jpg) | [After](after-Bram-fit.jpg) |
| Sela and Yali | [Before](before-Sela-faces.jpg) | [After](after-Sela-faces.jpg) | [Before](before-Sela-fit.jpg) | [After](after-Sela-fit.jpg) |
| Daro and Erin | [Before](before-Daro-faces.jpg) | [After](after-Daro-faces.jpg) | [Before](before-Daro-fit.jpg) | [After](after-Daro-fit.jpg) |
| Captain Rull and palace sentry | [Before](before-Captain-faces.jpg) | [After](after-Captain-faces.jpg) | [Before](before-Captain-fit.jpg) | [After](after-Captain-fit.jpg) |

## How the variation works

Ten named residents have hand-set proportions. Others receive stable values from the name without consuming any campaign randomness. These parameters are visual only. A skeleton modifier scales the clothed torso around the sternum, restores the arms in skeleton space and changes the proportions of the head. A shared vertex shader uses the existing projected skin UV chart to displace the nose, cheeks, jaw and chin by a few millimetres. Eye and lip seams remain outside the displacement regions. A small tint variation uses the existing skin color, detail map and normal texture.

The original five Blender studies and all ten runtime meshes stay shared. Costs include a small shader material and skeleton modifier per resident. The game still uses the same four close-up animation shapes and the same street geometry. Hair and garments repeat. Extreme poses may still show cloth intersections. No hardware timing or physical device test was performed.

## Checks

The contact test opens New Game and selects Slot 1 from the configured title scene. The 58 residents registered at this checkpoint produced 58 distinct face settings and 49 chest scale values. Comparing the before and after skeleton transforms across idle, walking, attacking, carrying and falling gave unchanged foot origins and less than 0.001 mm of maximum deviation at the sampled wrist and extended sword positions. These are samples of the skeleton in five poses per resident.

Run from the repository root with Godot 4.8. Rendered checks require a display. Use `--classic-build` to compare the previous proportions independently of other wardrobe options.

```sh
export XDG_DATA_HOME=$(mktemp -d /tmp/vesper-test-kin-XXXXXX)
godot --headless --path game --import
godot --headless --path game --fixed-fps 30 --script "$PWD/tests/kin.gd"
godot --headless --path game --fixed-fps 30 --script "$PWD/tests/folk.gd"
export XDG_DATA_HOME=$(mktemp -d /tmp/vesper-test-kin-XXXXXX)
godot --path game --audio-driver Dummy --fixed-fps 30 --resolution 800x520 --script "$PWD/tests/folk_motion.gd" -- --portraits-only
export XDG_DATA_HOME=$(mktemp -d /tmp/vesper-test-kin-XXXXXX)
godot --path game --audio-driver Dummy --fixed-fps 30 --resolution 960x540 --script "$PWD/tests/folk_views.gd"
for mode in "--classic-build" ""; do
  export XDG_DATA_HOME=$(mktemp -d /tmp/vesper-test-kin-XXXXXX)
  godot --path game --audio-driver Dummy --fixed-fps 30 --resolution 960x600 --script "$PWD/tests/kin_views.gd" -- $mode
done
```
