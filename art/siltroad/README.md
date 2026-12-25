# Silt Road • Vesper environment pass

| Rose Market before | Same player camera with Silt Road |
| --- | --- |
| [![Before](views/before.png)](views/before.png) | [![After](views/after.png)](views/after.png) |

[Inspect the dyer](views/dyer.png) · [Complete the trail](views/daro.png) · [Market at night](views/night.png) · [Underworks](views/gauge.png)

## Play

Cherry-pick the scenery commit alone onto the campaign checkout. Run from the repository root in stock Godot 4.8.

```sh
godot --headless --path game --import
godot --path game res://siltroad/World.tscn
```

World inherits Vesper.tscn. To ship it, select res://siltroad/World.tscn as the project's main scene in the integration build. The existing launch setting is untouched. The underlying game still uses its normal saves.

Walk up to the indigo dyer’s stall on the left as you enter Rose Market. Press **C** or tap the inspection card within 3.2 m. Follow the cloth and stamps east through Salt Bridge to the Silk Exchange. The three locations work in any order. Each inspection unfolds a marker. All three turn gold when the evidence connects. This optional investigation lasts for the session and leaves the campaign journal, saves and rewards alone.

The strongest changes are around the market and crossings. Roads, villages, court interiors, western settlements, Saltreach, Underworks and Counting House get selected trade props, decoration and wayfinding where the campaign provides those areas. The [scene plan](SCENE_PLAN.md) covers the wider route and marks the proposed work. Architecture, terrain and most story consequences still belong to the base game. Props use no new collision, so players can walk through details and some placements may intersect existing furniture.

## Four-agent workflow

1. The scene director owns **SCENE_PLAN.md** only. For each route beat record the approach, main activity, visible consequence, exit, coordinates and constraints against a named campaign revision.
2. The art agent owns [surface sources](surfaces/README.md) and game/siltroad/surfaces. Agree on tile names, motif orientation, scale and normal convention with geometry before either build.
3. In parallel the geometry agent owns [mesh sources](models/README.md) and game/siltroad/models. Return ground pivots, front direction, bounds, material keys, costs and lane clearance. Rebuild textures before final GLB import.
4. Once the texture set is frozen, the art agent takes the gameplay assignment in evidence.gd and evidence_test.gd. Check the interaction in arbitrary order, cancel touch and guard against campaign state mutations.
5. The lead owns placement, procedural palms, cloth motion, shadow treatment, inherited scene, capture and regression. Review player views, compare budgets and run the inherited entry before merging. Keep campaign files outside the pass.

## Verification

The stock 4.8 Compatibility renderer on Mesa llvmpipe produced the screenshots. These single-frame economy samples on campaign 9647222 include the whole viewport. The paired screenshots precede a small banner placement adjustment and the later interior additions. The other market shots use higher lighting settings. The Underworks view uses the upstream vault camera on 860d3ea.

| Camera | Draws before → after | Primitives before → after |
| --- | ---: | ---: |
| Rose | 339 → 362 | 178708 → 227418 |
| Bridge | 433 → 453 | 192688 → 229262 |
| Archive | 208 → 217 | 79646 → 97086 |
| Sun | 312 → 323 | 409204 → 423220 |
| Ford | 312 → 326 | 119430 → 143444 |
| Salt | 232 → 254 | 68288 → 92278 |

The layer groups repeated surfaces into 32 m MultiMesh cells and limits visibility distance. The runtime folder is about 8.8 MiB on disk before import. Profile on device before raising density. Android frame time and physical touch remain untested.

The upstream campaign route through World on 9647222 reached the verdict at step 189 and returned COMPLETE true before the mobile input ordering fix and later interior pass. On 860d3ea keyboard and simulated touch investigation, upstream touch, water, lamplight and weapons suites passed with the final runtime. The older character branch also passed keyboard inspection. The wrapper substitutes the entry path in temporary copies of upstream tests and uses disposable save directories.

```sh
for test in evidence touch_evidence touch water lamplight weapons campaign; do
  sh art/siltroad/regression.sh "$test" || exit 1
done
for arg in --baseline --dressed --full; do
  dir=$(mktemp -d /tmp/vesper-test-XXXXXXXX)
  echo "$dir"
  XDG_DATA_HOME="$dir" godot --path game --fixed-fps 24 --script "$PWD/art/siltroad/views.gd" -- "$arg"
done
```

## Credits addendum

Original generated geometry, artwork, shaders and scripts follow Vesper’s [AGPL v3](../../LICENSE). The investigation reuses the existing [book font](../../Font-License.txt). See the two workshop guides above for source and regeneration. [Ubisoft developer reference](https://www.youtube.com/watch?v=kjuSQ_x9yEA) informed the emphasis on local trades, landmark views and lived-in spaces. No external game assets or footage are included.
