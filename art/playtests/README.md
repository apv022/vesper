# Vesper field captures

These pictures and silent clips come from the playable campaign in stock Godot 4.8 on Linux. The capture scripts stage the camera and starting positions. They exercise the same movement, combat and animation code as the main scene. The videos use a fixed simulation clock at 24 fps. Playback rate is independent of rendering speed.

## Film and stills

- [Original controller](before.mp4) and [royal plate](armour.mp4) run the same 12-second drill. The latter equips the crowned player for the test. The last hit starts at ten health to demonstrate revival.
- [A witnessed strike](watch.mp4) opens Watch, stages a close approach to Sela, then shows flight, an intervention and a raised guard. [Touch menu](watch-menu.png) and [guard response](pursuit.png) use a 960 × 540 window with touch enabled.
- [The Unsworn](touchguard.png), [water mill](touchmill.png), [coronation suit](touchcrown.png) and [roads](touchmap.png) were captured while integrating Ashcourt, before the final crowd pass.

| Scene | Earlier build | Updated build |
| --- | --- | --- |
| Orchard workshop | [Original](orchard-old.png) | [New terrain, trees and frontage](orchard.png) |
| Rose Market | [First street routines](market-old.png) | [Marketfolk wardrobe](market.png) |

## Measurements

The mobile layout ran on the desktop compatibility renderer. It is a layout check. Both samples used Mesa llvmpipe, economy lighting and a 20-frame street sample during concurrent testing. Other work, shader preparation and CPU scheduling affected timings.

| Layout | Scene load | Render rate | Rendered primitives |
| --- | ---: | ---: | ---: |
| 960 × 540 touch | 7.99 s | 5.88 fps | 306,480 |
| 1280 × 720 desktop | 5.40 s | 5.26 fps | 304,118 |

The initial street test before the wardrobe and detail pass reported 357,958 and 364,426 primitives respectively. The scene remains expensive. Test Vulkan Android on a physical device before making a frame-rate claim.

On a level track, the original traveler's median horizontal heel speed during sampled stance went from 1.110 to 0.370 m/s at normal pace and 5.122 to 0.721 m/s at sprint. The separate skinned NPCs use baked animation keys. There is no live foot IK. Occasional clipping and foot slide remain visible.

## Reproduction

The [test guide](../../tests/README.md) explains the disposable save requirement, full campaign traversal and separate checks for routes, choices, motion, residents and combat. Resident tests detected 44 adults on the civic roll using 33 combinations of meshes after the hair and headwear pass. This is a shared wardrobe and a small set of authored patrols. NPCs outside the active area do not simulate continuous travel. Named court figures retain their original story rules.

## Campaign run

The continuous run at 0e5607e used the configured main scene with a fresh disposable slot, analog steering, sprint, automatic dialogue choices and a 60 Hz fixed simulation. It reached the coronation at 598.62 seconds, delivered the pardon at 935.47 seconds, then completed the winter light circuit at 1,411.78 seconds. The runner knew the route, skipped reading time and did not play every branch. This measures one automated route. The later watch school and lantern pass have separate tests.

Nine road runs completed. Moving the western watch fire away from a route centre line and setting the cottages farther back opened two previously blocked approaches. The save migration check used a crowned save generated from 866bf72 with 81 copper, the ferry decree, the names pledge and the smith upgrade. The save file’s checksum was unchanged by the load check.

## Light and occlusion

[Full measure after dusk](dusk22.png) and [day shift](dusk9.png) show the lamplighter’s left-hand socket, hanging brass lantern and local light. A separate camera angle exposed fabric crossing the player camera. Compare the [original awning obstruction](canopy-old.png) and [camera retraction](canopy.png). The boom retracts to a close shoulder view in cramped stalls.

## Hair and headwear

Compare the [old undercut](hair-old.png) and [extended hairline](hair.png) at an identical three-quarter angle. [Player camera](hair-play.png) and [cloak with the royal circlet](circlet.png) show how the hair sits above the collar. Closed headwear could also cut through a bun in the [first wardrobe](bun-old.png). The [revised outfit](bun.png) leaves that style clear.

## Motion of both cloaks

[Watch the matched sprint and turn](capes.mp4). The Traveler runs first. The Crimson King repeats the route in plate. Each takes two turns, brakes and stands still. The camera uses the gameplay boom. Both costumes have a damped response to speed, direction changes, vertical movement and wind. A pinned vertex shader moves the wool and trim together. The armoured suit layers movement over two animated mantle bones. These are approximate cloth effects. The hem can still pass through geometry during a sharp change of pose.

## Saltreach

The terrain covers a 1,010 × 360 m northern stretch and a 576 × 360 m extension. Boundary ridges and water count toward that footprint. The lower right of the overview is outside the map. [See the two panes](salt/atlas.png).

| Southern site | Gameplay captures |
| --- | --- |
| Whitekiln | [Kilns and yards](salt/kilns.png) |
| Wreck Bay | [First pass](salt/bay-old.png), [inhabited shore](salt/bay.png), [touch layout](salt/bay-touch.png), [lighter hull](salt/hull.png) |
| Chain Lift | [Crew in the cages](salt/cage.png), [touch layout](salt/cage-touch.png) |
| Storm Keep | [Approach](salt/storm.png), [countdown](salt/warning.png), [lightning and recovery](salt/strike.png) |
| Sleepers | [Two witnesses on the road](salt/escort.png) |

These site captures precede the road material pass below. The closing ring works with flashes off. The escort and the tower storm were captured during live movement after staging the starting conditions.

## Ground at player height

The following pairs share the same camera and sun. Worn ruts follow a distance field generated from the road curves. Dry mud, coastal vegetation and gravel break up the surface. Thrift, grasses and individual stones add geometry beside the track. The salt flats use the height of the land and slope for crust and wet patches. See [rain over the pan](ground/rain.png) and [the upland pass](ground/high.png).

| Road | Before | Updated desktop | Touch layout |
| --- | --- | --- | --- |
| Western ford | [Earlier](ground/ford-before.png) | [1280 × 720](ground/ford.png) | [960 × 540](ground/ford-touch.png) |
| Salt flats | [Earlier](ground/pan-before.png) | [1280 × 720](ground/pan.png) | [960 × 540](ground/pan-touch.png) |
| Northern pass | [Earlier](ground/road-before.png) | [1280 × 720](ground/road.png) | [960 × 540](ground/road-touch.png) |

## Campaign verification

A stock Godot 4.8 run of the project’s main scene with a disposable fresh profile passed all 311 checkpoints in **35 min 10 s of simulated gameplay**. Coronation was at 9 min 59 s, the Piper’s ruling at 15 min 37 s and the salt judgment at 32 min 12 s. The run included two early errands, the western compact, a duel with the Black Queen, six trade legs, all three salvage floats, both salt bosses and the eastern escort. The controller sprints and advances dialogue immediately. This is a reproducible traversal test with foreknowledge of solutions. Human play time and the several-hour campaign goal remain unverified. The road material changes and the later sentry offsets were tested separately.

After Saltreach, the sandbox checks counted 59 adults and 44 distinct mesh combinations. The six captives are separate visual actors. The two witnesses follow authored routes, with interrupted progress saved. They do not independently navigate the wider world. The wardrobe and armor still use baked keys and the landscape can show repetition on steep slopes.

## Rose Market after Saltreach

The first 24 rendered frames after six warm-up frames in tests/profile.gd, with other game tests stopped, on Linux Mesa llvmpipe 25.0.7, stock Godot 4.8 compatibility renderer. Load measures the change to the main scene through two process frames. It excludes engine startup.

| Build and view | Scene load | Render rate | Primitives | Calls |
| --- | ---: | ---: | ---: | ---: |
| c9bdc73, 960 × 540 touch | 6.30 s | 8.62 fps | 310,946 | 520 |
| 9f8136b, [960 × 540 touch](salt/market-touch.png) | 6.52 s | 13.61 fps | 177,220 | 496 |
| 9f8136b, [1280 × 720 desktop](salt/market-desktop.png) | 6.66 s | 10.44 fps | 176,188 | 316 |

These short CPU-rendered samples are sensitive to shader caches and host scheduling. They do not establish phone performance. The broad outdoor areas and crowds still need profiling on hardware. The final southern road test traversed all eight paths in 344.57 simulated seconds with no blocked centre lines. Separate staged escort checks reached the mill register in 146.58 seconds and the weir register in 150.53 seconds on the controller loop clock. These checks overlap with the continuous route and should not be added to its time.
