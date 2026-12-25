# Breakwater · integration manifest

Keep `game/breakwater/` intact. The two ready-to-place scenes are `res://breakwater/lighter.tscn` (rigged) and `res://breakwater/husk.tscn` (stripped). The kit is independent of Court of Salt. Everything here is original under [AGPL-3.0](../../LICENSE). [Credits, screenshots and source workflow](README.md).

## Wreck Bay placement

On campaign revision `9647222775bd492937c92dbaff7cd8ed9375d0a0`, substitute the following for the procedural lighter block inside the existing side loop in `game/saltreach.gd`. Keep the existing `if i==1` guard. Do this only in the integrating branch. The salt.gd loader points at Court of Salt, so use these paths directly.

```gdscript
var packed = preload("res://breakwater/lighter.tscn") if side < 0 else preload("res://breakwater/husk.tscn")
var wreck = packed.instantiate()
k.add_child(wreck)
wreck.position = p + Vector3(13 * side, 0, 8)
wreck.rotation.y = 0.0 if side < 0 else PI
```

The two gangways face inward. Preserve a clear corridor at least 1.5 m wide from the outer lip. Check against the current terrain and quest paths before merging. Place sea stacks along the basalt flanks outside road margins. Keep shrubs and thrift in small groups behind the tide line and use marram on the drier approaches. The beach tile slopes toward +Z. Set its origin on the dry bank, with water at −0.31 m, and tile every 6 m along X. Avoid overlapping existing terrain collision under the slope.

## Modules

Each stem below resolves to `res://breakwater/modules/<stem>.scn`. Y up, metres, uniform scale 1. Ship modules use the same keel origin at beach grade. Nest at zero rotation and translation. The bow points toward −Z. The deck stands 1.25 m above grade. Select one of transom or ribs. Remove the shroud for the stripped variant. Damage and rigging are static.

| Stem | Near / far triangles | Switch (m) | Placement and collision |
|---|---:|---:|---|
| waist | 3460 / 332 | 32 | Z −2 to 2, beam about 4. Deck and rail boxes, open starboard side. |
| prow | 3520 / 472 | 32 | Z −5.8 to −2, stem projects to −6.52. Five deck sections and rail boxes. |
| transom | 2872 / 400 | 32 | Z 2 to 5.8 plus tiller. Tapered deck and partially missing rail. |
| ribs | 764 / 324 | 32 | Z 2 to 5.91. Low blocker for damaged afterbody. No walking surface on exposed frames. |
| shroud | 3454 / 306 | 32 | About 7.8 high. Lower mast box only. Ropes and canvas are decorative. |
| gangway | 216 / 36 | 32 | X 1.67 to 5.69, width 1.46. One sloped box. |
| sea_stack | 4016 / 96 | 26 | About 7 wide, 6 high. Three inset blocking boxes. |
| reef | 1152 / 64 | 18 | About 3 wide, 1.3 high. One central box. |
| strand | 2368 / 144 | 16 | 6 wide × 4.5 run, drop 0.5625. Fitted ramp, decorative pebbles. |
| marram | 362 / 46 | 12 | Straw-coloured dune grass up to 1 high. |
| saltbush | 1224 / 192 | 12 | Grey-green shrub about 1.5 across. |
| thrift | 728 / 120 | 12 | Pink and cream flower heads up to 0.6 high. |

Plants have no collision or shadows. Other proxies are static boxes on layer 1. Rock volumes approximate obstacles and are unsuitable for climbing. The ship deck test uses a 0.32 radius, 1.77 high capsule with Vesper’s acceleration and gravity. It checks boarding, foredeck access and disembarkation on both craft, a blocked mast and a round trip over the shoreline. A separate input test enters the real gallery with Tab and boards using W.

## Rendering

Near and Far share material resources. Hard switches use each mesh’s bounds centre, so adjoining pieces can switch independently. Plants cull at 48 m and other modules at 115 m. Far shadows are off. Collision persists beyond the visual range. Use spatially partitioned MultiMeshes for dense planting. Keep only one nearby rigged ship on slower hardware until profiled.

The PBR sets `drift` and `slate` use 1024² maps. Two-sided `flax` uses 512². Each stem under `res://breakwater/` has .tres material, .png albedo, _n.png tangent normal and _r.png roughness. Vertex colours add salt staining and pigment. Painted fasteners share the timber response. With all mip levels the nine maps occupy roughly 4.5–9 MiB at 4–8 bits per texel. The swash shader belongs to the gallery plane only.

Godot 4.8 stable on Linux, Mesa llvmpipe OpenGL Compatibility, 1280 × 720. Whole-stage monitor samples after three rendered frames per camera include the gallery water and shadow passes.

| Capture | Draw calls | Primitives |
|---|---:|---:|
| Lighter | 141 | 137,426 |
| Boarding | 135 | 186,560 |
| Foredeck | 49 | 93,832 |
| Husk | 69 | 137,948 |
| Shore | 141 | 164,194 |
| Tide | 154 | 252,574 |
| Heath | 67 | 109,708 |
| Distance | 119 | 20,700 |

The tide view sees several near rocks and shoreline segments. At distance, many objects still submit individual draws. Batch repeated plants and reduce shoreline density first. No device frame-rate measurement was made.
