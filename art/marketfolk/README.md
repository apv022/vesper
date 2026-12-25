# Marketfolk • modular adult settlement cast

[Watch the eight actors in Godot](Market.mp4) · [Editable Blender wardrobe](Wardrobe.blend) · [License and studies](CREDITS.md)

![Marketfolk in stock Godot](Market.png)

This addition depends on Ash Court baseline e05377d. It leaves the campaign, old rig and its animations unchanged. Run from the repository root in Godot 4.8.

```sh
godot --headless --path game --import
godot --headless --path game --script res://marketfolk/verify.gd
godot --path game res://marketfolk/Market.tscn
```

The gallery cycles through conversation, work, locomotion, a directional blend, two turns, combat and reactions. Press 1–8 to inspect one actor or 0 for all. Left/right select a scene and stop cycling. Space toggles automatic playback. To reproduce the capture add `--fixed-fps 24 --write-movie /absolute/path/market.avi` before the scene and `-- --market-test` after it. The test writes Market0.png through Market9.png to the project's user data directory and exits. The included MP4 removes audio.

## Cast and module budget

One shared [Wardrobe.glb](../../game/marketfolk/Wardrobe.glb) contains 25 separately skinned meshes on one skeleton. Use [citizen.gd](../../game/marketfolk/citizen.gd) to select a face with matching hands, a suit and equipment **before** displaying the instance. Opening the raw GLB shows all options superimposed. Each selected outfit draws three single-surface meshes. Carry adds an 84-triangle crate. Sizes are rest scales, with a common 1.82 m head reference before hair and headgear.

| Role key | Scale | Source triangles | Silhouette and equipment | Suggested clips |
| --- | ---: | ---: | --- | --- |
| Merchant | .963 | 8,192 | Broad waist, turban, apron, pouch, earrings | Talk, Carry |
| Noble | 1.013 | 10,216 | Narrow waist, puffed sleeves, bun, circlet and pendant | Look, Point |
| Mason | 1.043 | 8,268 | Heavy shoulders, cropped curls, apron, hammer | Work, Rest |
| Scholar | .935 | 10,248 | Long blue coat, grey beard, spectacles, folios and book | Talk, Look |
| Priest | .990 | 8,992 | Ivory robe, high cap, long beard and prayer beads | Point, Idle |
| Guard | 1.067 | 8,196 | Cuirass, brimmed helmet, shield and sword | Guard, Attack |
| Traveler | .917 | 9,428 | Wide hat, braids, layered scarf, bedroll and pack | Carry, Flee |
| Bandit | .975 | 8,156 | Hood, mask, cross-body strap and short blade | Attack, Dodge |

The GLB references **game/ashcourt/Patina.png** relative to its location. The kit uses painted vertex colors and two shared surface responses for fabric and gear. Reuse the existing import sidecars for mips and generated mesh LODs, shadow meshes, named skin binds, root scale 1, 30 fps animation import, no trimming and no animation key reduction. Removing intermediate pelvis keys introduced visible contact errors in tests.

## Integration

```gdscript
var citizen = preload("res://marketfolk/citizen.gd").new()
body.add_child(citizen)
citizen.setup("Merchant", "Scholar", "None", 0.98)
citizen.play_clip("Talk")
var pack_anchor = citizen.socket("Pack")
```

1. Keep the campaign CharacterBody3D, navigation, hit checks and interaction data. Replace its visual child at spawn for selected roles. The arguments are suit, face, gear and optional positive uniform scale. Empty face or gear selects the role default. "None" removes gear. Calling setup again rebuilds the visual and its attachments. Fit-check mixed combinations, especially bulky hair and hats.
2. Bypass pose.gd and legacy Body/Cloak child lookups for this rig. Use the built-in sockets for BoneAttachment3D accessories. Omit built-in gear when replacing a weapon. Bind new props after setup. Keep body translation, collision and combat logic in the controller.
3. Call play_clip once per state entry. Adjust the positive rate for controller speed and scale. Gait changes preserve cycle fraction. Other transitions blend over 160 ms, shortened to 65 ms for strikes, flinch, knockdown and dodge. Use player.animation_finished to choose the next action. Death holds the final pose. Knockdown includes rising again.
4. For continuous diagonal walking call steer_walk(Vector2(local_x,local_z)) each frame while moving. It drives four synchronized AnimationTree points. Stop via play_clip("Idle"). Direction is normalized to the blend diamond. Magnitude does not drive speed. Use the separate Run clips for faster movement. Entering or leaving the tree restarts the player. The tree does not implement acceleration.
5. Turn clips animate a stepped pivot with counter-rotated feet. The component supplies ±90° visual yaw. When transferring completed yaw to the controller, add turn_angle to the body and reset both turn_angle and visual.rotation.y to zero. Do not apply yaw twice. Other clips have no horizontal root motion. The gallery keeps actors on their stands.
6. Align the attack's 43% contact with controller damage timing and tune weapon reach separately. Use Punch with empty hands. The gallery demonstrates responses only. It supplies no aggression decisions, crowd AI, damage or ragdoll.

## Shared rig and motion manifest

Meters, +Y up, +Z forward, +X anatomical left. The first 18 bind names match Ash Court. Match names and rest transforms, never numeric indices. Blender's import conversion changes local bone axes. Retarget in a common rest space and bake before exporting.

```text
Hips
  Body
    Head → Jaw
    Mantle → Hem
    ArmL → ForearmL → HandL → GripL
    ArmR → ForearmR → HandR → Sword
    Pack
  LegL → ShinL → FootL
  LegR → ShinR → FootR
  Belt
```

The four additional bones are Jaw, GripL, Pack and Belt. Mantle/Hem are compatibility bones available for cloaks. Shoulder, sleeve, neck, waist, hip, knee and skirt weights are painted procedurally and editable in Blender Weight Paint. Skirts blend up to three bones. Gear is rigidly bound. The offline IK solve uses two 43 cm leg segments, a lateral bank and ankle counter-rotation. No runtime constraint solver is required.

| Animation names | Duration, seconds | Use |
| --- | --- | --- |
| Idle, Look, Rest | 3, 3.4, 2.6 | Loop breathing, scan and hand on hip |
| Talk, Point | 2, 1.5 | Loop speech with jaw motion, one-shot indication |
| Carry, Work | 2, 1.4 | Loop loaded stance or hammer stroke |
| Walk, WalkBack, WalkLeft, WalkRight | 1 | Loop with 53% stance, 0.932 m/s longitudinal or 0.522 lateral |
| Run, RunBack, RunLeft, RunRight | 2/3 | Loop with 35% stance, 2.966 m/s longitudinal or 1.661 lateral |
| TurnLeft, TurnRight | .86 | Quarter turn in place |
| Flee | .6 | Loop looking back, 3.46 m/s |
| Guard, Attack, Punch, Dodge | 2, 1, .72, .8 | Loop defense, then separate one-shot sword swing, fist strike or roll |
| Flinch, Knockdown, Death | .5, 2.2, 1.3 | Recoil, fall and rise, terminal fall |

## Editing and round trip

[tailor.py](tailor.py) is the canonical generator. It imports the original Ash Court pose function. [workshop.py](workshop.py) builds and verifies the editable Blender 4.3.2 file with packed texture, armature, vertex groups, actions and NLA tracks. In the Outliner hide the Merchant parts and unhide another Face/Suit/Gear set. Toggle render visibility separately for offline renders. Solo an NLA track to preview an action. The IK is baked into FK keys. There is no live Blender control rig.

To preserve manual edits export to a candidate file first. Keep the 25 object names, bone hierarchy and NLA track names. Export uses visible objects after revealing all bound modules, GLB +Y up, rest pose, skinning, NLA tracks and forced sampling. No Draco compression required.

```sh
blender -b --python-exit-code 1 -P art/marketfolk/workshop.py -- export ../candidate.glb
```

The checked Blender export had 25 meshes, 22 joints and 25 animations. It embeds the texture and some actions gain about one frame from sampling. Before replacing the canonical GLB, verify the extracted image, node names, clip timing and contact tests. Runtime validation here used the generator output.

The following rebuild commands **overwrite the GLB and Blender file**. Preserve hand edits first. Python requires NumPy, SciPy and Pillow.

```sh
python3 -B art/marketfolk/tailor.py
blender -b --python-exit-code 1 -P art/marketfolk/workshop.py -- build
```

## Validation and limitations

- Stock Godot 4.8 stable 6b1d9928d, Linux x86-64, Mesa llvmpipe OpenGL compatibility, 1280×720. The ten sampled gallery frames reported 81 draws, 85 with the two crates, and 92,532–92,870 rendered primitives including stands, shadows and labels. Movie Maker rendered 486 frames in 63 seconds with software rendering. The 24 fps video rate is an offline playback setting.
- The verification script exercises all 200 role/clip combinations, a mixed loadout, socket lookup, a diagonal step, phase-preserving WalkLeft → RunLeft, flinch interrupt and 90° turn. It samples 101 times per gait in unit-scale skeleton space. Maximum vertical stance deviation was 2.93 mm. Maximum planar deviation from the intended moving contact was 1.93 mm. This excludes blended frames, slopes and controller velocity error.
- Blender reopened the packed file and checked normalized weights, 430–530 multi-bone vertices per suit and 25 actions. The Godot campaign passed a short startup smoke test. No campaign edits are included.
- The designs are stylized. Hands have no independent fingers and speech uses a simple jaw hinge. The crate follows the torso. Robes, hands, hats and equipment can intersect in extreme poses or mixed sets. There is no terrain IK, cloth simulation, facial capture or automatic combat behavior. The display does not establish Android FPS or a safe crowd size. Profile on target devices before deploying groups, pool prepared actors and reduce distant shadow, equipment and animation updates as needed.
