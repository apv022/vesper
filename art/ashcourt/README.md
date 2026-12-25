# Ash Court | Crimson King and Warden

The king wears a twelve-point coronet, gilded sun and long wine-red mantle. The Warden swaps in a bare sallet, silver fittings and a short teal cape. Both have fluted greaves, a vented visor, layered fauld, riveted pauldrons and a right-hand sword. They share a bone layout and animation set. The gallery is isolated from the campaign.

![Godot gallery](renders/Idle.png)

[Silent gallery capture](renders/Court.mp4) · [Animation reference board](REFERENCES.md)

## Try it

From the repository root with stock Godot 4.8 on PATH

```sh
godot --headless --path game --import
godot --headless --path game --script res://ashcourt/verify.gd
godot --path game res://ashcourt/Court.tscn
```

Use left/right to select a clip and disable cycling, A/D to rotate, and Space to toggle cycling and replay. To capture the [eight sample frames](renders), run the following command with a working display. It replaces the matching PNG names in the project's user data folder and exits after Death.

```sh
godot --path game --fixed-fps 10 res://ashcourt/Court.tscn -- --court-test
godot --path game --write-movie ../show.avi --fixed-fps 24 res://ashcourt/Court.tscn -- --court-test
```

## Files and scale

| Runtime files under game/ashcourt | Purpose |
| --- | --- |
| Crimson.glb | 14,254 source vertices, 27,740 triangles |
| Warden.glb | 13,126 source vertices, 25,580 triangles |
| Patina.png, Scuff.png | Shared 512² color and metallic/roughness maps, keep beside **both** GLBs |
| Court.tscn, court.gd | Two plinths, camera, key/rim lights and AnimationPlayer transitions |
| verify.gd | 101 samples per clip per actor, tests hip movement and stance height |

One unit is one meter. Y points up, +Z forward and +X to the character's left. Rest soles are at ground level. Rest heights are about 1.89 m and 1.84 m. Keep the campaign capsule for initial tests and treat the crown as cosmetic. Each actor has one skinned mesh with five material surfaces and up to two active bone influences per vertex. Most plates follow one bone to preserve hard edges. The cloak blends into the hem.

Import as Scene, root scale 1, named skins, generated LODs and shadow meshes, animations on at 30 fps, trimming off, immutable tracks removed. Keep the committed import sidecars. Both shared textures have mipmaps enabled. Avoid per-instance material copies.

### Skeleton3D

```text
Hips
  Body
    Head
    Mantle → Hem
    ArmL → ForearmL → HandL
    ArmR → ForearmR → HandR → Sword
  LegL → ShinL → FootL
  LegR → ShinR → FootR
```

### Playback

| Clip | Seconds | Intended use |
| --- | ---: | --- |
| Idle | 3 | Loop with breathing |
| Walk | 1 | Loop, 53% stance, 0.93 m/s |
| Run | 0.66 | Loop, 36% stance, 2.91 m/s |
| Guard | 2 | Loop while held |
| Attack | 1 | Anticipation 0–26%, swing 26–49%, follow-through and recovery 49–100% |
| Hit | 0.5 | Recoil and return |
| Dodge | 0.8 | Tuck, forward roll, rise |
| Death | 1.3 | Fall backward, hold last frame |

There is no extracted root motion. The controller supplies world travel and turning. Hips contains vertical displacement and the roll. The offline two-link leg solve moves each planted foot backward at a constant speed relative to Hips. The gallery keeps actors stationary on purpose. Match playback speed to travel speed divided by the authored gait speed to prevent skating on level ground. Preserve normalized gait phase when changing pace. The gallery blends for 140 ms, shortened to 55 ms for Attack, Hit and Dodge.

## Campaign integration for a later change

1. Keep the original Traveler and Guard scenes available. In a separate integration branch instantiate the new PackedScene as a visual child of the corresponding CharacterBody3D in game/journey.gd. Keep collisions, movement and combat on that body.
2. Cache the descendant AnimationPlayer and Skeleton3D per instance. For these visuals replace the call to pose.gd with clip selection using the existing state fields. Do not run both drivers. Use the gallery's loop flags and blends. Handle death first and only start one-shots on state entry.
3. Map normalized attack time to the clip, preserving contact at 43%. Existing duration is 0.64 s for the player and 1.35 s for enemies. Scale Dodge to 0.63 s. Keep damage and invulnerability in the original controller. Add an airborne pose before replacing the Traveler throughout the campaign.
4. The old Cloak and Body child lookups in journey.gd cannot target bones. Keep a legacy cloak template for actors that duplicate it, skip the separate cloak update for these meshes, and use BoneAttachment3D for accessories. The blade is already skinned to Sword. Check coronation swaps, camera clearance, footstep phase, uneven ground and actual Android frame time before switching defaults.

## Editable originals

The procedural source is [forge.py](forge.py). [Crimson.blend](Crimson.blend) and [Warden.blend](Warden.blend) are editable Blender 4.3.2 imports of the authored runtime meshes with packed textures, vertex groups, armature, materials and eight actions per file. In the NLA editor solo a track to inspect a clip. Preserve track and bone names. The committed runtime exports come directly from forge.py.

Run these commands from the repository root. The first two regenerate and **overwrite** the runtime models, maps and Blender files respectively. Preserve manual edits before rebuilding. Python needs NumPy, SciPy and Pillow.

```sh
python3 art/ashcourt/forge.py
blender -b --python-exit-code 1 -P art/ashcourt/workshop.py -- build
```

To export existing Blender edits, run only the following command. It reopens both files and checks the bound mesh, bones, materials, packed images and actions before writing separate candidate files outside the game.

```sh
blender -b --python-exit-code 1 -P art/ashcourt/workshop.py -- export ../ashcourt-candidates
```

Settings are GLB, visible objects, +Y up, rest position, skinning, NLA tracks and forced frame sampling at 30 fps. The Blender candidates embed images. Both test exports had one mesh, five primitives, 18 joints and eight named clips. Blender reported a shared image sampler warning and rounded durations up by as much as one frame. Use normalized timing, inspect material response and rerun import, verification and gallery after substituting candidates. Do not commit redundant texture extracts.

## Validation and limits

Stock 4.8 stable 6b1d9928d on Linux, OpenGL compatibility, Mesa llvmpipe, 1280×720. The gallery reported 48 draw calls at sampled frames with two actors, shadows, plinths and UI. Software rendering with fixed simulation steps is unsuitable for predicting desktop GPU or Android FPS. The imported tracks measured maximum vertical stance errors of 3.2 mm walking and 2.8 mm running against the 80 mm ankle target. Maximum fore-aft deviations from the constant-speed stance targets were 1.93 mm walking and 16.59 mm running. This measures level-ground clips before crossfades. The separate blend check verified both actors retained phase 0.31 on the Walk to Run transition and began Attack. The main scene also passed a short startup smoke test.

The kit uses stylized hard-surface forms and procedural wear. It has no face or finger rig, terrain IK, dynamic cloth or weapon collision. Some armor overlap and cape, crown or blade clipping can occur in deep bends, rolls and falls. Mobile hardware, export builds and a campaign playthrough with these characters remain untested.

See [credits addendum](CREDITS.md).
