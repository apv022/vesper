# Court of Salt · integration manifest

All file stems below resolve to `res://crimson_env/modules/<stem>.scn`. One Godot unit is one metre. Origin is at grade, horizontally centered on the structural footprint. Y is up and the decorated façade faces +Z. Model at scale 1. Use uniform scale only for natural pieces. Volumes below are design dimensions in metres, excluding projecting trim. Each scene owns a Near mesh, a Far mesh and, where listed, Solid with simple layer 1 boxes. Leave the pivot at ground level even when stacking.

| Stem | Placement and collision | Near / far triangles | Range |
|---|---|---:|---|
| court_gate | 5.4 wide, 1.6 deep, 5.43 high. Six boxes leave a 2.6 wide passage to 2.86 high, then narrower overhead. | 4436 / 612 | A |
| rampart | Snap on 4 m centres. Wall top 4.8, depth 1.6. One base and four merlon boxes. | 3592 / 356 | A |
| sun_pier | 4 high, 1.35 capital, one 0.94 square proxy. | 1224 / 128 | A |
| river_steps | 3 wide, 2.16 run toward −Z, 1 rise. Ramp and base boxes. Supply a level landing. | 864 / 72 | A |
| lime_house | 4 × 3.6, 3.72 to roof. Solid façade shell with one box, no interior. | 3128 / 168 | A |
| cedar_door | 1.68 × 2.6 closed leaf pair, one box. Mount at local Z +1.84 on house. | 2928 / 168 | A |
| wine_jar | 0.91 high. Decorative, no collision. | 768 / 160 | B |
| votive | 1.36 high stand, single box. Static candle tips. | 960 / 256 | B |
| scree | About 2 wide. Decorative scatter, no collision. | 266 / 40 | B |
| escarpment | About 4 wide and 2.7 high. One inset box for blocking, unsuitable for climbing. | 128 / 64 | A |
| fan_aloe | About 0.9 high. Opaque two-sided blades, no collision or shadows. | 200 / 80 | B |
| dune | Tile 4 × 4 on grade. Flat box top at 0.04, minor foot clipping on ripples. | 392 / 32 | A |
| incense_cypress | About 6 high. One 0.36 square trunk proxy. | 692 / 96 | A |

## Budget

A switches at 29 m and culls at 115 m. B switches at 13 m and culls at 55 m. Distances use mesh bounds centres. Hard swaps can pop. Far meshes drop shadows. Collision remains active through culling. Check long sightlines and stream entire groups out beyond playable bounds. Bake repeated scenery into spatially partitioned MultiMeshes using the two mesh resources separately, preserving range and collision. A bare instance costs one surface per active level, two for house and door. Shadow passes add draws.

Two shared StandardMaterial3D resources at `res://crimson_env/{tufa,cedar}.tres` use vertex pigment, tangent-space normals and roughness. Each stem has three 1024² PNGs with suffixes empty, _n and _r. VRAM compression, mipmaps and anisotropic filtering are enabled. Approximate total 4–8 MiB compressed with mipmaps at 4–8 bits per texel. Gold and iron are painted accents sharing the stone roughness response, without a metalness map. No lights, physics scripts, navigation, particle systems or audio ship in the modules.

All new artwork, generators, geometry and gallery code are original Vesper work under the repository [AGPL-3.0](../../LICENSE). The comparison invokes existing city.gd geometry and its medieval_blocks_05 and rough_plaster_03 maps, already documented under [CC0](../../Credits.md). No other artist's files were added.

## Reproduction checks

Godot 4.8 stable on Linux x86-64, Mesa llvmpipe GL Compatibility, 1280 × 720, stock project settings. Godot Performance monitors after three rendered frames per view reported these totals for the whole gallery, including shadows. These are workload samples, without an Android frame-time claim.

| Capture | Draw calls | Primitives |
|---|---:|---:|
| Gate | 239 | 280,848 |
| Settlement | 183 | 230,102 |
| Detail | 116 | 137,972 |
| Distance | 120 | 29,458 |
| Existing gate | 259 | 270,304 |

The gate trades extra triangles for fewer submissions in this test. Start with isolated landmarks on mobile. Retest after adding characters and weather, especially near repeated shadow casters. verify.gd uses a radius 0.32, height 1.77 capsule to check the open arch, blocked jamb and stair landing. Launching the gallery leaves the campaign unchanged. It offers fixed inspection cameras only.
