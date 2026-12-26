# Crimson King • A fitted crown

After Iven hands over the crown, the player keeps the traveler’s face and swept hair. The royal costume adds an open circlet with eight pierced finials, an enameled sun, fluted steel breastplate, bracers, fitted greaves and a crimson mantle embroidered with gold. Switch between the cloak and royal dress through the inventory. The existing `--classic-traveler` option retains the original royal model.

## Shoulder and scarf fitting

The [capture drill](../../tests/regalia_fit.gd) enters a fresh Hall save, stages the charter handoff, takes the crown through Iven’s dialogue, issues a decree and resumes from the ending screen. It then places the player in the palace for a fixed sequence at 24 Hz. Every sheet pairs the original fit from 806e7ac above with the revised fit below. The first sheet uses the regular game camera. The others use a closer inspection camera following the head during normal gameplay motion.

| Matched frames | What to inspect |
| --- | --- |
| [Crowned and street distance](fitting/crown.jpg) | Both detail levels |
| [Left and right views](fitting/scarf.jpg) | Inside the scarf folds and at the shoulder seam |
| [Sprint and turn](fitting/run.jpg) | Arm swing, collar line and braid |
| [Profile and raised guard](fitting/profile.jpg) | Moving upper plates and hair clearance |
| [Strike and follow-through](fitting/strike.jpg) | Fit around the raised sword arm |

A continuous fabric lining joins the scarf rolls at the base of the neck. The inner edge follows the head and the outer edge follows the chest. The lining shares the royal garment’s double-sided scanned fabric. A pair of articulated steel plates with turned edges spans the shoulder seams. The outer edges follow up to 76 percent of the upper arm’s movement. The existing cape, braid and player rig are unchanged.

Run this capture from the repository root with a display. Each run needs a new temporary directory.

```sh
export XDG_DATA_HOME=$(mktemp -d /tmp/vesper-test-tailor-XXXXXX)
godot --path game --resolution 960x540 --audio-driver Dummy --fixed-fps 24 --script "$PWD/tests/regalia_fit.gd"
```

## Original camera comparison

[The wearer before the transfer](captures/traveler.jpg) and [a paused inspection of the crowned face](captures/detail.jpg) show the underlying character. The inspection frame uses a camera 54 cm from the head.

| Palace | Prior royal costume | Fitted costume |
| --- | --- | --- |
| Closest gameplay zoom | [Crown](captures/old-crown.jpg) | [Crown](captures/crown.jpg) |
| Normal 3.92 zoom | [Full figure](captures/old-full.jpg) | [Full figure](captures/full.jpg) |
| Rear view | [Mantle](captures/old-back.jpg) | [Mantle](captures/back.jpg) |
| Swing | [Strike](captures/old-strike.jpg) | [Strike](captures/strike.jpg) |

The JPEGs were captured in Godot 4.8 on Linux with llvmpipe, 1280 × 720 and a fixed 24 Hz clock. The [view script](../../tests/regalia_views.gd) launches the campaign from Hall, stages the transfer at the palace and sets the same time and camera angles for each comparison. The original build is d3e9ff2. The normal transfer happens outside at the arch. The stills stage it indoors for consistent illumination.

## Construction and checks

The [adapter](../../game/regalia/sunplate.gd) borrows the exact near and distant Pathfinder meshes and named skin, including its close facial shapes and expression controller. Only the royal instances receive new garment colors. The same 18 Ash Court bones continue to drive the gait, guard, sword, dodge and two cape joints. Five hair joints extend the live skeleton. Each bone uses the corresponding traveler rest transform. The existing animation player and collision capsule are unchanged. The Warden does not use this adapter.

The independent armor adds four surfaces and 24,560 close or 10,068 distant triangles before Godot’s automatic reductions. The combined totals on this build are 107,334 and 33,491. The armor and body use the same camera thresholds. The original hidden royal mesh is still loaded with its animation resource. No new character texture set is loaded.

The [transfer drill](../../tests/regalia.gd) starts a disposable Hall save and sets stage 13 with the western charter at 8. It invokes Iven’s dialogue, accepts the crown, issues the first decree, resumes after the ending screen, exercises both camera levels, checks the facial response, runs, dodges, guards, strikes and switches clothing twice. It verifies shared mesh and skin references, normalized armor weights, rest transforms and finite poses. The campaign motion drill scored three hits and recovered after fatal damage. The cape drill retained lift, lateral motion and settling for both costumes.

The circlet and armor follow the skeleton without cloth collision. The liner closes the exposed neck gap in the matched run and scarf views. At close inspection the red wrap is still visible between plates from the side, and leather can intersect the lower plate edge during a high guard. The ten matched frames recorded the same clip names, detail levels and braid angle values before and after fitting. The hair and cloth are not independently collision simulated. Physical performance, all possible intersections and a complete playthrough are outside this check.

## Provenance and rebuild

[Sunplate.blend](Sunplate.blend) contains the editable fitting and a reference copy of [Pathfinder](../pathfinder/README.md), including its documented [MakeHuman CC0 data](../pathfinder/SOURCES.sha256). The traveler’s [scanned fabrics](../pathfinder/materials/README.md) and [Ash Court](../ashcourt/CREDITS.md) metal color and roughness maps are reused at runtime. The armor, scripts, copied Pathfinder modeling helpers and campaign capture files follow Vesper’s [AGPL v3 license](../../LICENSE). See the existing [credits](../../Credits.md).

From the repository root, Blender 4.3.2 can regenerate the fitting against the existing traveler source. Skip the first command to retain hand edits to Sunplate.blend. Only the independent armor is exported.

```sh
blender -b --python-exit-code 1 -P art/regalia/fit.py
blender -b --python-exit-code 1 -P art/regalia/export.py
```

The committed exports suffice for the following Linux checks. The final command requires a display.

```sh
export XDG_DATA_HOME=$(mktemp -d /tmp/vesper-test-regalia-XXXXXX)
godot --headless --path game --import
for drill in regalia pathfinder capes branches motion; do
  export XDG_DATA_HOME=$(mktemp -d /tmp/vesper-test-regalia-XXXXXX)
  godot --headless --path game --fixed-fps 24 --script "$PWD/tests/$drill.gd" -- plate
done
export XDG_DATA_HOME=$(mktemp -d /tmp/vesper-test-regalia-XXXXXX)
godot --path game --audio-driver Dummy --fixed-fps 24 --script "$PWD/tests/regalia_views.gd"
```
