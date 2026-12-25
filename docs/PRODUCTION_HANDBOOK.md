# Vesper Production Handbook

**Status: authoring brief and scene index.** This is the starting document for the next deep production design pass. Descriptions of the target are proposals, not claims of shipped art or game features. Expand each scene into verified current state, detailed desired appearance/behavior, specific assets to create or replace, performance budget, and reproducible acceptance. Keep original lore and use modern games as production-quality references only.

## Creative direction

A grounded, ancient and medieval-influenced fantasy realm with a coherent material and visual language. The campaign follows a traveler into a ruler, then tests what lawful governance actually means. Use architecture, weather, gathered people and everyday work to make places feel lived in. A scene should read in silhouette and detail from the gameplay camera, not only in a close-up gallery.

**Quality bar:** deliberately designed silhouettes, anatomically believable/slimmer characters with varied proportions, detailed hairline and hairstyles, clothing cut and layering, weapons and armor that appear crafted, real texture variation, smooth geometry and credible lighting. Favor a convincing nearby model and building over dozens of blocky meshes. Avoid repetitive generic primitive forms, oversaturated lighting, featureless skin, and unrealistic scale. A polished AA-scale game is the goal; modern AAA references establish taste, not a promise of equivalent production resources.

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

## Scene-by-scene index to expand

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