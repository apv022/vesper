# Breakwater • Tide Jack and the Beacon Sentinel

[Watch the Godot trial](Trial.mp4) · [Tide Jack from behind the player](Tide.png) · [Beacon Sentinel from behind the player](Beacon.png) · [Editable Blender file](Breakwater.blend)

![Breakwater pair in stock Godot](Pair.png)

This additive kit depends on Ash Court and Marketfolk at 1d06307. It has no campaign, AI or damage changes. Use Godot 4.8 from the repository root.

```sh
godot --headless --path game --import
godot --headless --path game --script res://breakwater/verify.gd
godot --path game res://breakwater/Trial.tscn
```

Left and right select a sequence. Space toggles cycling. The trial shows the pair, then each full signature attack from a shoulder camera behind the Ash Court Warden. The segmented demonstration uses the hook choreography on both actors so the same tracks can be compared across proportions. To capture, add `--write-movie /absolute/path/trial.avi --fixed-fps 24` before the scene and `-- --breakwater-test` after it. This also writes Trial0.png through Trial12.png in the project user data folder.

## Role presets and budgets

| setup key | Modules | Default scale | Source triangles | Read at combat distance |
| --- | --- | ---: | ---: | --- |
| Tide | TideWeave, TidePlate, TideHelm, TideHook | 1.19 | 21,892 | Broad copper diver, bolted grille, high left spines and hooked anchor. Raises the shaft above shoulder height before a cross-body sweep. |
| Beacon | BeaconWeave, BeaconPlate, BeaconHelm, BeaconSpear | 1.23 | 20,188 | Tall blue-black plate, paired vanes, sun ring and forked spear. Coils with a lowered point before extending down the target lane. |

The cloth and plate use shared vertex colors, tiled Patina and Scuff texture maps from game/ashcourt. Keep those two images and sidecars. Each preset retains four skinned meshes and four surfaces, with generated mesh LODs and shadow meshes. The raw GLB includes both outfits overlaid. Instantiate through the selector.

## Controller integration

```gdscript
var boss = preload("res://breakwater/champion.gd").new()
body.add_child(boss)
boss.setup("Beacon")
boss.perform(boss.signature)
```

- Retain the CharacterBody3D and choose an appropriately sized capsule. Inspect headroom with the crest. Bypass the legacy named-part pose driver and separate cloak update. World translation and yaw remain on the controller.
- Call setup(role, helmet, weapon) once per loadout. Empty strings choose defaults. Helm choices are TideHelm and BeaconHelm. Weapon choices are TideHook and BeaconSpear. "None" removes a module for a custom replacement. The helmet is the complete head. Rebuilding removes all previously attached props.
- For external equipment, call boss.socket("Head") or boss.socket("Sword") and parent a Node3D to the returned BoneAttachment3D. GripL, Pack and Belt are available too. Right-hand weapons extend along local +Z from the Sword bind pivot. A swapped weapon does not change the signature name. Choose the matching full clip and collision profile explicitly.
- The visual scales uniformly below its parent. Meters, +Y up, +Z forward, anatomical left +X. All 22 bone names, parents and local rest transforms were checked against the [Marketfolk skeleton](../marketfolk/README.md). The Ash Court subset shares 18 names. Match by name and rest, never raw array order. Blender bone axes are converted on import. Bake retargeted motion back into glTF rest space.
- Use perform(name, positive_speed) on state entry. It keeps normalized gait phase between walk and run and uses 150 ms transitions, 55 ms for interruptions and no fade between already matching segments. Wait for animation_finished before leaving one-shots. The host decides when to guard or resume a gait.

### Motion library

| Clip | Time in seconds | Purpose |
| --- | ---: | --- |
| Idle, Guard | 3, 2 | Loop ready stance or brace |
| Walk, WalkLeft, WalkRight, WalkBack | 1 | Loop in place, 0.932 m/s longitudinal or 0.522 lateral at unit scale |
| Run, RunLeft, RunRight, RunBack | 0.667 | Loop in place, 2.966 m/s longitudinal or 1.661 lateral at unit scale |
| HookSweep | 1.8 | Tide signature, high windup, lateral strike, full recovery |
| BeaconThrust | 1.5 | Beacon signature, retraction, aimed thrust and withdrawal |
| Windup → Attack → Follow → Recovery | 0.6 → 0.4 → 0.4 → 0.4 | Separately addressable samples from the continuous HookSweep |
| GuardBreak, Stagger | 0.7, 0.9 | Arms spread and torso opens, or shorter shoulder recoil and recovery |
| Death | 2 | Delayed backward collapse with terminal hold |

**Contact timing matters.** In the imported GLB, sampling the hook center at Sword + 0.933 m along local Z gave peak forward extension at 55% (0.99 s, 1.801 m at unit scale). The spear center point at +1.365 m peaked at 58% (0.87 s, 2.228 m). During phases 40–65% the hook center ranged up to 0.923 m off axis while the spear stayed within 0.071 m. These are visual landmarks. Sweep the actual weapon volume during the active frames and tune contact for the target distance. The campaign's existing 43% contact check would precede both peaks. For a fixed attack duration use source length divided by desired duration as playback speed. Adjust gait playback for scale as well.

## Authoring

The canonical [armory.py](armory.py) uses the Marketfolk bind data, mesh helpers and gait solves. The shoulder, elbow, wrist, torso, pelvic drive, neck counterpose and mantle overlap are keyed procedurally. The spear uses a wrist aim solve and the legs use two-link IK. Their rotations are baked to FK tracks. There is no live control rig. Plate details are rigid on individual bones, abdominal bands use waist gradients, coat tails blend Mantle and Hem, and skirts blend Hips and both thighs.

The [Blender 4.3.2 source](Breakwater.blend) contains one armature, eight mesh objects, packed textures, normalized editable vertex groups and 19 NLA actions. Hide Tide modules and unhide Beacon modules in the Outliner to switch. Set render visibility separately for offline renders. Solo the desired action in NLA. Inspect deform groups in Weight Paint. Blender checked 483/470 blended vertices on Tide/Beacon fabrics and 557 on each plate module using a 0.001 weight cutoff.

Export hand edits to a candidate first. The helper reveals bound modules and exports visible objects, rest position, skins, +Y up, NLA tracks and forced sampling. The generated candidate had eight meshes, 22 joints and 19 clips. Blender's exporter added a frame to the signature durations. Recheck sampled timing and split seams in Godot before promotion. Runtime tests use the canonical generator output.

```sh
blender -b --python-exit-code 1 -P art/breakwater/workshop.py -- export ../breakwater-candidate.glb
```

Regeneration **overwrites both source and runtime files**. Preserve manual edits first. Python requires NumPy, SciPy and Pillow.

```sh
python3 -B art/breakwater/armory.py
blender -b --python-exit-code 1 -P art/breakwater/workshop.py -- build
```

Keep the import sidecar for scene scale 1, named skins, 30 fps animation, no trimming, immutable tracks removed and key optimization disabled to preserve contacts.

## Verification and limits

The script checks both presets against the actual Marketfolk rests, plays all 38 combinations, samples the weapon endpoints, compares rotation and position at split seams, checks a phase-preserving gait switch, guard interruption, sockets and a helmet swap. Peak split joint offset was below 0.001 mm. The campaign's default scene passed a short startup smoke test.

In stock Godot 4.8 stable 6b1d9928d on Linux with Mesa llvmpipe OpenGL compatibility at 1280×720, the pair sampled at 41 draw calls. Shoulder views with the foreground Warden sampled at 55 and 57. These include shadow passes, UI and scenery. Movie Maker runs at an offline simulation cadence. This is not an Android or desktop GPU frame-rate benchmark.

The designs are stylized. The gallery stages attacks with a stand-in, without campaign combat, collision, damage, live IK or simulated cloth. Expect some overlap around faulds, shoulders, capes and the ground during deep poses or death. The animation samples target a level surface. Mobile devices, retargeted controller play and the Blender candidate's runtime import remain untested.

See [credits and motion studies](CREDITS.md).
