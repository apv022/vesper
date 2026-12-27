# Vesper Production Handbook

**Working scene index and acceptance guide.** Descriptions of the target are proposals, not claims of shipped art or game features. Expand each scene into verified current state, detailed desired appearance/behavior, specific assets to create or replace, performance budget, and reproducible acceptance. Keep original lore and use modern games as production-quality references only.

## Rose Market · The first boat

[Hearing and evidence](../art/playtests/sixth/README.md) · game/jackal/porter.gd and witness.gd. Return from the west ferry as the Crimson King. Ada asks who pays for the rescue. Under the pilots, she works twice. Under the watch, a cart pays twice. Let the player walk away without closing the case. Bata checks the marks and records a dawn rota, a return seal or paid night duty. Check Ada's actual shift after loading the order.

**Implemented.** The hearing stays in the street. The camera follows the speaker, the lower panel leaves the face visible and the route follows Bata. [Seventh playtest](../art/playtests/seventh/README.md). Ada shows an open palm. Bata raises a clay tablet with two stamped impressions, glances down and then looks back. The surface uses the existing Poly Haven dry mud scan. The presentation is staged for the hearing camera. It has no pickup physics or finger contact solver.

**Next art review.** Check that Ada's palm stays clear of her cheek. Follow Bata's fingertips around the edge on the way down. The gaze still needs independent eye motion and the tablet needs a modeled back before using a reverse angle. Differentiate their profiles in side light. Break up the rigid hair edges with tapered locks and delayed settling through the turn. Check the collar against the jaw and the wrist against the sleeve at rest, during the nod and on exit. Compare dusk and daylight at gameplay distance and close up. Verify a passing trader cannot hide either face, touch choices clear the hands and dismissal restores the previous lens and movement.

## West ferry · Who owns the light?

[Scene evidence and test route](../art/playtests/fifth/README.md). After both mirrors and the capstan, approach Olin beside the parapet. A parent has just brought a child ashore. Let the player see who paid for the rescue and decide who pays next. The child and the detail in Olin's account depend on the earlier river order. No new pantheon, quest flag or save version.

**Current composition.** The gameplay camera gives way to a 47° vertical field of view at the speaker's eye level. Read the rescued sail on the left, Olin's head against the far bank, the raised eye seal, then the warm lotus lamp on the right. A short chain hangs from the stamp. The king remains off camera. Keep both charges and benefits above the touch controls. The resident's existing talking clip, hand and head poses carry the performance. Returning to gameplay restores the camera and player visibility.

**Acceptance.** Approach on the post-rescue save. Check an open palm in the first second, clear thumb pigmentation, four fingers against the skyline and no lamp behind the seal. The pilots' answer should remove the physical chain, add two loaves and grant free passage. The watch should retain the chain, preserve existing passes and supply a draught or four copper if stocked. Reopen the slot and confirm neither ruling can pay twice. Check the alternate river order separately before considering all lines reviewed.

**Still to improve.** Olin shares a base face with other residents. The seal follows the hand but lacks individual finger contact and a simulated hanging chain. The cloak remains stiff near the collar. The visible toll chain changes state immediately. Stage a real unpinning gesture and a look toward the rescued family next. Maintain player control on exit and keep the passage unobstructed. Test long text and touch placement on physical devices.

## Fourth playtest · gateways and attack timing

Review the [matched frames and timing protocol](../art/playtests/fourth/README.md). Follow the lamp to the south span and watch the gate at dusk. The painted disk should remain a readable landmark above the crowd as the market closes. Pylons taper into a curved cornice. Roof terraces replace steep silhouettes. Check the repeated rectangular windows and bare bridge underside at water level before widening the kit.

At the chain lift, follow the hook against the broken salt crust and confirm each cage moves alone. At Storm Keep, keep the spear tip clear of the new papyrus capitals. Cross the rage threshold during wind-up. The current attack keeps its original period and the next attack can accelerate. Orbit past the edge of the frame and reverse direction. Framing must ease out without changing stick or mouse direction.

Inspect Yali next to Sela from the side. Five residents now gather hair into moving coils. Watch the anchored roots and delayed ends during a turn and on return from pause. Ten guards have fitted bands. Close views still show repeated face structure, rigid sections of fringe and a gap along some narrow jaws. Check shoulder and cape contact during overhead strikes before accepting costume fit. The current studies do not demonstrate a new facial rig.

## Creative direction

A grounded, ancient and medieval-influenced fantasy realm with a coherent material and visual language. The campaign follows a traveler into a ruler, then tests what lawful governance actually means. Use architecture, weather, gathered people and everyday work to make places feel lived in. A scene should read in silhouette and detail from the gameplay camera, not only in a close-up gallery.

**Quality bar:** deliberately designed silhouettes, anatomically believable/slimmer characters with varied proportions, detailed hairline and hairstyles, clothing cut and layering, weapons and armor that appear crafted, real texture variation, smooth geometry and credible lighting. Favor a convincing nearby model and building over dozens of blocky meshes. Avoid repetitive generic primitive forms, oversaturated lighting, featureless skin, and unrealistic scale. A polished AA-scale game is the goal; modern AAA references establish taste, not a promise of equivalent production resources.

## Pantheon and divine lore

The game's named gods belong exclusively to the historical Egyptian pantheon. Retain Ra, Thoth and appropriately grounded Egyptian deities, symbols, mythic roles and temple traditions from the relevant periods; verify names, attributions and variation against primary or scholarly sources rather than treating every period as identical. The fantasy plot and original characters (including the Crimson King) remain fictional. Do not bring in named Greek, Norse, Roman, Hindu or other non-Egyptian gods as Vesper deities. Audit dialogue, quests, temples, texts, icons, environmental props and item names for incompatible divine references; replace or remove them coherently rather than leave broken objectives. Do not erase secular characters or cultures merely because they are not Egyptian. Test the altered narrative routes and maintain save compatibility.

**Verified in the game.** [The shrine drill](../tests/rites.gd) fixes the four pairs to Sobek and Thoth, Anubis and Osiris, Horus and Ra, Seth and Isis. Each is checked at the matching map location with both choices. The rites and their mechanical effects are fictional. Assess future art and dialogue separately from this runtime list.

## Characters, hair, cloth and animation

- Use verified original or licensed realistic base anatomy, smooth skin normals, believable eyes, jaw, hands and ears, face detail at gameplay distances, proportion variation and actual retopology/LOD. Avoid merely stretching cubes or recoloring one body. Distinguish hero and crowd model budgets. Keep editable Blender source, rig, skin weights, texture maps, export recipe and legal provenance.
- Hair needs believable hairlines, temples and nape, coherent strands or cards with proper shading and volume, character-appropriate styles, hair/accessory combinations without intersections, controlled secondary movement. Do not add dense strands to every distant NPC; design near/mid/far silhouettes and test close and chase-camera shots. 
- Establish a clothing system by occupation, climate, status and faction. Define layering of base garment, belt/fasteners, armor, mantle and cuffs; material-specific PBR cloth/leather/metal, folds and wear, believable thickness. Check shoulders/knees/hips throughout motion and body/weapon collision. 
- Cloth and hair: specify pinned points at the shoulder/neck, mass and flexibility, gravity, wind direction/gust response, sprint lift, lateral turns, stop damping, jump/fall, dodge, seated poses, contact constraints around body/weapon/terrain. Use appropriate safe simulated or secondary-bone approximations, controlled fallbacks for mobile. Test stationary idle, walk/run/sprint, 90/180-degree turn, halt, stairs, melee, roll and recovery. No persistent clipping or infinitely shaking hems, no claiming full physical simulation when using authored approximation.
- Rig with compatible rest transforms and animation retarget. Give player/NPC roles movement character: grounded stance, believable weight shift, foot placement, turn-in-place, directional blends, locomotion phase, object/weapon sockets, speech gestures, hand placement, face/head/eye direction, breathing, fatigue and hit response. A strike's anticipation, active collision and follow-through must correspond to visible contact. Distinct enemies need readable tells and tactics; guards and civilians need context-appropriate idle, flee, help and recover.
- Acceptance: paired close-up and normal-camera screenshots; silent motion comparison for stride/turn, mantle, combat impact, and NPC interruptions. Track source/clip timing/rig budget, actual measured frame time and memory on matched hardware, realistic claims. 

## Environment and lighting

- Start from regional layout and function, not arbitrary ornaments. Build plausible masonry/joinery, damaged wood and iron, doors and supports with meaningful depth, roofs and cloth awnings, natural clutter placed where people use it, believable wear and scale. Detailed wreck geometry and damaged rigs/decks with coherent boarding routes; cliff shape, erosion and tides should survive camera movement from ground level. Use imported CC0/compatible scan meshes or handmade geometry with attribution, real PBR material variation (normal/roughness maps), controlled decals, collision proxy and navigation clearance.
- Compose player-readable landmarks, exits, objective silhouettes and combat arenas; stage day, overcast, night and special celestial events. Use local warm sources and plausible bounce/contrast, weather that affects material surfaces, shadow and fog as atmosphere rather than hiding geometry. Establish dark visuals with legibility, disable flash setting works, keep camera from clipping canopy or walls.
- Detail budgets: use close LOD on hero/interactables; mid and far object visibility with culling, bounded textures, instancing for repeated props/ground cover, separate collision proxies, streaming/proxies where supported. Profile same route, scene, resolution and hardware; raw triangles and draw calls are diagnostic only. Optimize obvious crowded areas before making high-detail pilot assets universal.

## Playable sequence • 26 December 2026

The following cards describe the source at [b94208f](https://github.com/apv022/vesper/commit/b94208f52303feb1393feefb0a9c2959a765116a). Each **Target** paragraph is direction for the next pass. Check [actual opening frames](../art/playtests/opening/README.md) and [the coastal comparison](../art/playtests/port/README.md) before changing the models. Study the readable navigation and sunlit material separation of Assassin’s Creed Origins without taking names, layouts, models, animations, audio or code. Use [Blender Studio’s animation fundamentals](https://studio.blender.org/training/animation-fundamentals/) to review anticipation, contact and spacing.

### 01 • The Hall to Rose Market

**Live.** The default Hall.tscn loads a dusk view of the campaign behind bone-white lettering and a gold rule. New Game asks for a slot. Continue appears for a readable journey. Original saves import to a free slot. Entering Vesper holds across scene construction. Escape pauses an unobstructed world. See [title, settings, overwrite, pause and ending states](../art/playtests/hall/README.md).

**Target.** Set the crown against the copper sky to foreshadow a burden the player has yet to earn. Preserve a quiet, dark text column. On ultrawide screens protect the crown silhouette and avoid stretching the horizon. Keep navigation stable under touch and keyboard focus. Let wind fade into stall canvas and footsteps when the first frame is playable. Use only cleared recordings. Profile long stalls during world assembly before introducing a loading animation.

**Gate.** Start empty. Cancel an overwrite, resume after focus loss, return and reload. Check a damaged file stays intact. Run hall, hall_slots and the synthetic touch flow. Require physical Back, recents, rotation and gamepad evidence before calling platform work complete.

### 02 • The street and the weighhouse

**Live.** Face down the lane from (0.25, 20.3) in XZ. Braziers frame the objective. Vey stands at (−1, 15). At (−3, 15.45) turn west to the weighhouse with carved shutters, arched masonry and a scale sign. It is a closed house. Its pane follows the city light. Inlay, shutters and arcade fade from the render at 22, 43 and 78 m. The Pathfinder carries a bound braid, layered teal mantle and a sword. The visible rig uses 82,774 triangles nearby and 23,423 at distance. The reference rig still supplies control pivots. See [source and credits](../art/pathfinder/README.md), [facade](../art/rose/README.md) and [stance video](../art/playtests/weight/README.md).

**The people on this street.** [58 residents](../art/folk/README.md) share five fitted Blender studies with 18 combinations of mesh and dyes. [Vey](../art/vey/) uses his own rigged model. Inspect Sela while taking the errand and Tavi at the stall. Match the painted corner house against the [masonry study](../art/rose/masonry/README.md). Check both speakers above the panel on wide and touch views. At arm’s length look for a moving jaw, a full blink, staggered locks and a hairline that remains attached to the scalp. At street distance the simpler mesh loses the expression keys. Interrupt a line and step across the detail switch. Reject stuck speech, a jumping head or exposed scalp.

**Second pass.** [Five paired studies](../art/folk/kin/README.md) show the same base mesh on two different characters. With 58 resident profiles the body modifier produces 49 upper torso scales. Nose projection, cheek and chin relief and skull dimensions supplement the shared sculpts. Look for repetition in beard edges and hair silhouettes. Verify the wrist, boot and weapon positions at both extremes during turns and hits. [Market captures](../art/playtests/second/README.md) show a bent cloth roof with a moving scalloped edge. Compare both sides of the stalls, approach the posts with the camera and check the street after rain.

**Target.** Make the first errand feel like an interruption to working lives. Keep the officer readable against the red stalls. Break the uniform merchant spacing. Favor repaired linen, load-bearing stall braces, compressed walk paths and grime beneath sills. Match stone courses across the corner, terminate trim inside real reveals and vary fabric wear by sun exposure. At dusk avoid uniform amber panes. Use one off-axis warm source, cooler fill under eaves and wet stone with a broken highlight after rain.

**Motion gate.** Watch a standing turn, sprint stop, missed swing, guarded impact, roll and conversation from both sides. A planted heel must stay planted. Check blade axis at contact. Allow the braid to follow the skull with a delay, settle after the head stops and stay outside the shoulder plate. Check mantle compression under a roll and hem recovery. The traveler now has fitted fingers, a swept hairline, a three-part braid, independent wisps and expression keys. Test blinks at rest and effort during attacks. Improve eye focus, beard edges and shoulder clearance. Neither the hair nor the fabric has full contact simulation. Speech is approximate. Avoid repeating the same face and body across jobs. Replay Vey → Sela → toad → Olin → Daro → Vey and inspect witness recovery after aggression.

### 03 • Wreck Bay, the salvage approach

**Live pilot only.** Compare the exact 16:15 port view and the 09:15 shore and portrait views. The curved breach, tilted hull, broken ribs and stays replace the squared boat profile in the pilot. Lark is a close hero study. Do not instantiate that rig across the crowd. See [frame time, memory, raw logs and matched views](../art/playtests/port/README.md).

**Target.** Read the breach from boat length before seeing individual pegs. Place rope tension at real tie points and wetness below a consistent tide line. Create a dark pocket below the lifted bow with a reflective water edge. Keep collision out of the salvage lead, ensure lamps clear timber and check the silhouette from both shore and deck. Use irregular shingle steps and a few near-camera rock scans. Preserve wind direction across sail, hair and cloak. Check cable vibration, contact splashes and restrained creaking against the visible motion.

**Gate.** Preserve hand-edited sources. Block default rollout until the route, silhouettes, materials, side-by-side motion, loaded memory, p50 and p95 pass on representative hardware. Measure at fixed resolution, camera, weather, quality and renderer. Do not convert a simulated tick rate into a frame-rate claim.

### Hart’s Rest, the Archive and the workshop • Three witnesses

**Live.** [Ilan, Nefra and Teren](../art/playtests/second/README.md) use the fitted resident meshes and distinct profiles. Open the actual dialogue at default zoom and at arm’s length. The speaker continues blinking and making timed mouth movements as the world waits. No recorded performance is implied. Check that a pause also suspends the face and that the street detail level returns after leaving. Keep the contacts protected when civilian combat is enabled.

**Next art review.** At (402, −1) preserve the warmth and worry in Ilan’s offer of bread. Restore a baker’s apron with a worn flour line, and keep the hearth a soft side light. At (452, −1) hold Nefra’s gaze on the player as the names or cipher choice appears. Keep the stained glass clear of the brow line and give the clerk an ink-stained cuff. At (502, −1) separate Teren’s profile from the furnace. Tie back loose locks and fit a dark leather apron with hand-sized wear around the tools. Check that the actual lens interaction remains reachable. These occupational details are targets. The current three figures still share parts of the street wardrobe.

### Palace • The face beneath the crown

**Live.** At Iven’s transfer the [regalia](../art/regalia/README.md) shares the traveler’s skin, face and expression controls. A lined neck wrap and articulated plates now cover the shoulder seams. Four added armor surfaces raise the combined budget to 107,334 near and 33,491 distant triangles before engine reductions. Reserve it for the player. The normal handover is at the arch. The matched interior inspection shots use a staged transfer.

**Gate.** Carry a recognizable, tired face through the title change. Let the circlet catch the window light as the head lifts. Leave the eyes visible below the metal. At the first decree, return from the ending, roll, guard, strike and switch back to the traveler. The blue mantle must return without inherited red dye. Check the full 23-joint rest pose, mouth and blink, hilt alignment and braid recovery. Inspect overlap at the scarf and shoulder edge during a turn. Keep cloth clear of the lower jaw and allow the mantle to settle after the stop. Check continuity again when loading the late court case.

### 04 • The missing cubit and the open court

**Live.** The first decree opens the reign. After the army settlement, visit the petition seat at (−4, −7). A child brings oarlocks from two confiscated boats. The king’s own record may be false. Investigate either witness first after the toll. Prayers still work. Coordinates below are shrine anchors in metres. These proceedings are fictional.

| Location | Live evidence | Target art and performance direction |
|---|---|---|
| Sobek and Thoth (−38, 108.4) | The claim is nine. Two hulls are cut under wax. | Put a damp wax tablet beside a reed cord. Show the thumb smear in raking light and give the cord a physical anchor. |
| Anubis and Osiris (−125, 91) | The burial tally puts the step six cubits above the bed. | Distinguish worn family cuts from the tax mark. A quiet cloth pull and a downward glance take priority over exposition. |
| Horus and Ra (−58, −87.35) | The water rose one cubit above the step. | Show a rusted pin and a narrow chalk band. Keep the clue readable in overcast weather and without waiting for noon. |
| Seth and Isis (62, −96.65) | Enter the true level. A failed reading can be retried. | Hold the cord with two hands. Delay the brass sound until contact, preserve the numbered choices and never require color recognition. |
| Petition seat | Return the boats for an extra daily loaf or redirect the levy to a public ferry clinic. | Stage the family, give the oarlocks physical continuity and show the result at the quay. The current exchange uses text and changes gameplay rewards. |

**Gate.** Run cubit for both witness orders, mid-case reloads, prayer, wrong-answer recovery, both settlements and daily reward limits. Run hall to dismiss the verdict into After the flood, return to play, save and reload without repeating the ending. Inspect the [touch ending](../art/playtests/hall/touch-flood.jpg). A fully walked run of the new chapter remains a separate requirement from staged tests.

## The Jackal Light

**Live after the flood settlement.** Return from the ending or Continue a settled journey. The clinic ruling strands a sick child. Returning the boats to the cutters strands the girl with the oarlocks and her father. The chain on the wreck bears the king’s own seal. The player must save the boat before deciding who will control the crossing.

| Place in Heliopolis (X, Z metres) | Action and evidence | Next art and animation gate |
| --- | --- | --- |
| South span (19, 16.25) | Inspect the amber lamp. Declining leaves the clock alone. Accepting sets clear dusk. | Read the brass rim against masonry without the compass. Add a bank-side witness following the mast with her eyes. |
| Eastern mirror (33, 16.25) | Face the striped sail. The raised view must clear the parapet. Alignment turns the light blue and shows text. Use locks it. | Check the sightline at narrow aspect ratios and low zoom. Stage an articulated pilot reflecting the signal. |
| Northern mirror (33, 1.7) | The earlier beam stays visible across a reload. Lock the second eye from the middle bridge. | Move the overhead pennant line clear of the mast across the full orbit. |
| Capstan (19, 1.7) | Start winding and stay within 2.1 m for four seconds. Stepping away or entering combat suspends the haul. Restart at the winch. A reload preserves both locks and resets partial tension. | Add two-handed inverse kinematics, a braced stance and cloth clearance around the moving spokes. The current motion drives the equipment only. |
| Olin (15.7, 13) | Pilots get a toll-free ferry and award two loaves. The watch keeps fares, honours prior passes and offers a draught or four copper for a full flask. Test the second visit for ordinary ferry behaviour. Ask the porter, lamplighter and scribe after the judgment. | Show the handover of the seal and distinct reactions on the landing. The patient and family are conveyed through dialogue. |

**Runtime.** See [capture notes and repeatable tests](../art/playtests/third/README.md). The boat uses an original curved hull, rigging, an animated sail with existing linen and a noncombat pilot. Its motion is authored. It cannot be boarded. The rescued population and cargo still need physical staging.

## Archive, combat and return flow

- **Archive of Thoth.** Follow the lit aisles from the entrance to Nefra. Preserve the clear camera path and sightline to the ibis beyond the papyrus columns. Test the keeper, ink choice and exit. Next, vary the identical book banks and show the keeper actively preparing ink.
- **Breakwater.** Look for the narrowing tips before a sweep or thrust. A held guard and a clean sidestep should each avoid damage. Verify the nearest imminent contact wins, even without flashes. The shoulder orbit must clear walls, preserve aiming and retract when turning away. Review distant detail costs at both beaches.
- **Hall.** Saved journey cards use the recorded location, broad task, supplies, date and UTC write time. Pause uses the live compass. Compare two slots before loading and verify the same state after a process restart. Recheck long translations and safe areas on physical handsets.

## Campaign scene index

For every row below, read real code and the [campaign README](../README.md), [test guide](../tests/README.md) and [field captures](../art/playtests/README.md) before adding the actual breakdown. Identify all additional named scenes and interiors from campaign scripts. The directions below are specific starting targets, not definitive final implementation.

| Experience / location | Story and gameplay focus | Detailed production target and scene proof |
| --- | --- | --- |
| Title, profile, continue, loading | Establish mood and make entry/return deliberate | Original atmospheric backdrop, clean small menus and save-card readability, keyboard/controller/touch, preserve prior single-slot save and no unintended overwrites; resume/load/end-to-main verification. |
| Rose Market and first errands | Civilian life, forged seal, first interactions and guard response | Lived-in market silhouettes, layered stalls/materials, varied merchant clothing, gestures/trades, day-night change and witness responses; player-camera route with visible signs and crowd interruption/recovery. |
| Ruins and orchard workshop | Exploration, craft, signs of conquest, alchemical discovery | Irregular aged stone, exposed beams, believable tools, orchard foliage and wet/dry path material transitions; interaction affordances and crafted-object close-ups. |
| Ra's sanctuary | Light/mirror puzzle and sacred architecture | Monumental yet plausible pillars, dust/shafts, readable mirror orientation and light paths, sacred motif provenance; test both routes and no-flash mode. |
| Philosopher's Stone and Black Queen | Alchemical milestone and central confrontation | Artifact/workbench with credible materials and distinct Queen silhouette, telegraphed phases, precisely timed animation contacts, readable arena perimeter and meaningful aftermath. |
| Court and Crimson King coronation | Transformation, decrees, governance and royal identity | Detailed Crown/plate/hair/cloth layers; court crowd and ritual staging; original cinematic pacing, alternate choices, replay-safe save and continue logic. |
| Western roads, reed beds and Saffron Ford | Interconnected travel, delivery circuit, local trade | Roads with real wear and signage, ford water edge and settlement occupation; unique inn/vendor structures, NPC routes, delivery arrival and off-road exploration. |
| High Choir and Ash Weir | Guild politics, bells, river judgment, industrial labor | Choir silhouette/loft and guild interiors; believable mill/water engineering, workers' outfits and motion, visual cues for alternate decisions. |
| Piper's court and missing third bow | Investigation and choice consequences | Legible tribunal layout, witnesses' positions and detailed props, tense but quiet staging; multiple evidence paths, decision journal and daily return. |
| Whitekiln and salt flats | Exposure, transport and contested labor | Realistic kilns, smoke and rough masonry, salt crust and wet patches, tools/carts at work; safe navigation and environmental cues. |
| Sleepers and Names for the living | Witness escort and alternate identities | Distinct wardrobe and subtle gestures, readable shelter, trail obstruction, story-critical interaction recovery; two escort routes, save/resume and consequences. |
| Wreck Bay and Chain Lift | Salvage, sea travel, ownership and labor | High-fidelity irregular wreck hull and carved timber/deck/rigging, scanned shore/cliffs, wet rock/materials, detailed lift mechanics and hazards; boarding, collision, crowd performance and matching before/after views. |
| Wind Stair and Storm Keep | Approach tension, boss encounters, storm mechanics | Wind exposure visually affecting hair and mantle, signal rings and flashes disabled, original symbolic fortification, distinct enemy armor and phase animation contact; evasion/guard and arena readability. |
| Lake of Thoth and three wells | Multiple burials, contaminated water and investigation | Distinct lake temple identity and water/stone material palette, readable well detail and evidence, protagonist reaction; route, claim and source consistency. |
| Teren's workshop and underworks | Mechanical puzzles, Keeper, clean water judgment | Layered machinery, plausible pipes/gates/wheel controls, claustrophobic lights and water/surface changes; collision, camera and safe escape across both choices. |
| Archive, counting house and empty beds | Stolen identities, civil effects and tracking | Distinct written records, interiors with depth, daytime vs lantern-lit witness, guard response and hidden paths; readable evidence and save state. |
| Orchard fire and wax road | Rescue and courier pursuit | Believable smoky fire lighting and water response, safe readable rescue routes, cloth/animation reactions, damaged structures and rebuilding consequences. Use flash/smoke accessibility. |
| Whitekiln / Wreck Bay / Saffron Ford: Lost Silver | Optional multi-place investigation | Craft dies, balance scales, worn coins and day/night clerk silhouettes; evidence navigation and restitution vs sealed ledger decision. |
| Choir loft, Sleepers and Empty Standard | Military levy, peace/force, final settlement | Distinct guild identities and original boss silhouette, visible tether mechanics, soldiers' movement and morale; consequences for existing choices and coherent reign ending. |
| Post-coronation and aftermath | Long-form progression, repeat civic life | Court petition cycles, evolving settlements, clear completed chapter recap, meaningful optional exploration and return to menu; no pretend infinite content. |

## Template for each expanded scene

Create a subsection with the following exact headings. Attach direct repository screenshot and source paths, not opaque asset claims.

1. **Current verified state**: scene/script, geometry, quest states, evidence, user-visible flaws, current tests.
2. **Scene objective and pacing**: what the player sees first, emotional tone, navigation and interaction sequence, optional branches, combat, failure and recovery, entrances/exits and camera.
3. **Spatial design**: map sketch with measurements, landmark silhouettes, sightlines, traversable spaces/collision, spawn density, interior/transition behavior. 
4. **Asset production list**: meshes, scale, anatomy or construction, topology and texture/material detail, wardrobe/props, LOD/collision, editable file, license/provenance. State replacements vs reusable assets.
5. **Animation and cloth plan**: player/NPC animations, transitions and interrupts, hair and wardrobe, cloth/wind/contact, weapon sockets and strike event timing, body/facial/hand expression, physics approximation and fallback.
6. **Lighting, weather, audio and UI**: original mood references, actual light sources, material changes and effects, original/rights-cleared ambience, readable cues, accessibility/no-flash mode, menu and touch layouts.
7. **Implementation sequence**: prioritized artists/systems work, dependency and ownership, integration into actual main scene and save compatibility, milestone deliverables.
8. **Acceptance check**: real before/after renders at gameplay camera, reproducible input/camera positions, movement/combat/quest tests, failure branches, device profile and measured performance. Label what is not yet verified.

Record a dated status against each scene, what remains at the next checkpoint, and update the handoff before passing to another worker. Avoid status claims based on mockups or asset counts.