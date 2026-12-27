# Vesper handoff

## Source of truth and status

Check main first. The campaign baseline is [9c1b98c4933c9ab34af0231bf0f3e202d11682a1](https://github.com/apv022/vesper/commit/9c1b98c4933c9ab34af0231bf0f3e202d11682a1). See [Hall and the Egyptian rites](https://github.com/apv022/vesper/commit/140bfdd), [the flood ruling](https://github.com/apv022/vesper/commit/b94208f), [controller and walk test](https://github.com/apv022/vesper/commit/7e9bd70) and [Vey](https://github.com/apv022/vesper/commit/1b575427f54c2a160a7c24ba87208cac5cb69db1). The default opening includes [the traveler](../art/pathfinder/README.md), [Rose Market residents](../art/folk/README.md), [sandstone and plaster](../art/rose/masonry/README.md), the weighhouse, resident reactions and stance work. [Royal dress](../art/regalia/README.md) follows the same face through coronation. See [the two linked route runs](../art/playtests/court/README.md) for save continuity and the checkpoints tested on each revision. Preserve the three slots and read-only legacy import.

Vesper is an original, offline single-player fantasy action RPG built in stock Godot 4.8. Existing gameplay is a foundation, **not AA or AAA quality**. The goal is a substantial, visually convincing, coherent campaign in which the protagonist becomes the Crimson King and keeps governing after coronation, with an interactive world and refined combat/animation. Assassin's Creed Origins and GTA-like world responsiveness are quality aspirations, not source material to copy.

**Current creative constraint:** Vesper's named divine pantheon is exclusively Egyptian. See the Production Handbook's Pantheon and divine lore section. An audit of all in-game content is still pending; do not claim it has already been cleared.

## Seventh pass · Market and hearing

See [the recorded runs, commands and captures](../art/playtests/seventh/README.md). The sixth archive's save instructions still apply. In Economy inspect the market stalls, paving at grazing angles after rain, and sparks near the rest fires. Switch back to Full and check the stone normals. Continue from ada-profile to see the testimony. Check both daytime witnesses against the evening export before changing the camera again.

## Sixth pass · The first boat

See [the Linux test and measured costs](../art/playtests/sixth/README.md) for source 955baa7. Start the separate ada-profile, Continue, speak to Ada with E, hear her with 1 and dismiss the tablet. Follow Bata's moving marker. Try deferring first on a fresh copy. Inspect the duty record after reloading. Keep the original ferry choice and the follow-up order distinct in old saves. Check the remote main ref before integrating.

## Fifth pass · west ferry

Start with [the scene and timing report](../art/playtests/fifth/README.md). The Linux archive includes separate fresh, bridge, ferry and Storm Keep instructions. Use a new copy of each fixture for every run. The ferry is a continued rescue. Gale is a staged combat fixture. Both go through the ordinary Hall. Keep the Full and Economy art bindings intact when changing quality. Never compare draw counts alone.

## Fourth pass from 00a52d9

Use [the comparison sheet, benchmark and Linux checks](../art/playtests/fourth/README.md) first. The Hall remains the entry point. Compare both graphics presets and check touch controls after backgrounding on a real device. The cached marks and cage batches reduce submissions. Frame pacing on hardware, narrow helmet straps and shoulder contact remain open. Keep both profiles isolated as described in PLAY.txt.

## Third pass from dab9b6f

Start with [the playable sequence, measurements and reproduction steps](../art/playtests/third/README.md) and [the Vesper Production Handbook](PRODUCTION_HANDBOOK.md). The Jackal Light starts after either flood verdict. Use the south span, aim both mirrors at the sail, haul from the middle bridge and visit Olin. Keep the campaign entry through Hall. The bridge is a separate playtest profile in the Linux archive. Keep personal saves outside test directories.

The Archive uses original vector art on the existing lime plaster. The Hall shows a journey preview without starting a campaign. Breakwater attacks now display their actual contact phase. Next inspect the overhead line near the north mirror, pilot and winch body animation, additional hairstyles, shoulder clipping and combat draw costs on hardware. Preserve the tested ordinary slot, legacy import and no-ending-replay paths.

## Second pass from 806e7ac

Review [the three witnesses, market and gameplay tests](../art/playtests/second/README.md), [resident comparisons](../art/folk/kin/README.md) and [armor fitting](../art/regalia/README.md). The campaign default uses the new faces and the revised market. Use a fresh profile with the actual Hall to judge gameplay. The earlier occlusion experiment below is distinct from the smaller inset occluder now used near the market. The 58 individual profiles share five original studies and many hair and wardrobe elements. Keep improving costume identity, silhouette and hand performance.

## Historical baseline at 9c1b98c

- 0.571 km² world footprint, including boundaries and water; nine interiors. 59 adult residents, 44 wardrobe combinations in prior sandbox check; daily routines, witnessed combat, guard consequences, fines, recovery, and protected quest contacts.
- Original early story, Western Compact, royal coronation, royal inquiry/market circuit, Saltreach, Names for the living, The bitter cups, The empty beds, The wax road, The empty standard. Lost Silver and lamplight cases and training bouts. Earlier decisions affect later negotiations, governance and rewards.
- Shared skeletal character assets and Breakwater boss attacks timed to weapon contact, responsive cloak shader/bones, provisional market and terrain. Flowing cloaks are approximate dynamics; cloth penetration, angular character detail, baked keys/IK and limited face/hands remain.
- The full fresh-profile route at this checkpoint passed 592 automated checkpoints in 1h 06m 31s simulated sprinting with dialogue skipped; separate Lost Silver route 7m 55s. Not a human playtime measurement. Journal/autosave refinements received separate focused tests.
- Software renderer load: 10.89 s at 960×540 (touch), 8.88 s at 1280×720 (desktop); sampled market ~9.05/9.53 FPS. Earlier results were faster; this is a regression and not a hardware benchmark.
- Linux build/export launched. Unsigned Android export passed alignment, no physical Android validation and no new signed official release. Existing alpha downloads do not contain the current campaign.

## Read before working

- [README and chapter map](../README.md)
- [Actual screenshots, captures and profiling](../art/playtests/README.md)
- [Godot, test suite and sterile-save commands](../tests/README.md)
- Existing scripts in `game/`, especially `campaign.gd`, `journey.gd`, `kingdom.gd`, `city.gd`, `halls.gd`, `markets.gd`, `saltreach.gd`, `reign.gd`, `resident.gd`, `townsfolk.gd`, `pose.gd`, `mantle.gd`, `traveler_hair.gd`, `hud.gd`, `touch.gd`, `climate.gd`, `atmos.gd` and chapter scripts.
- `game/Hall.tscn` is the configured entry. It instantiates `game/Vesper.tscn` after slot selection. Verify the actual entry in project.godot before changing startup.
- [Production Handbook requirements](PRODUCTION_HANDBOOK.md). Expand this into a rigorous individual scene specification, not a vague backlog.

## Asset branches and visual gates

- Integrated prior art: `art/ashcourt/`, `art/marketfolk/`, `art/crimson_env/`, `art/breakwater/`. Use the actual visual wrapper scenes, not raw GLBs with every interchangeable piece visible. Individual Blender rebuild scripts may overwrite editable sources and runtime exports; preserve hand edits first.
- [Lark pilot](https://github.com/apv022/vesper/tree/029a4e5335b4de2e09a6cfc99f25ab653e0ddcda/art/lark) branch `codex/vesper-character-realism` (slimmer detailed anatomy, armor and fabric, MakeHuman CC0 core). One near-camera model at 58,296 triangles, not a crowd budget. No live facial/finger animation. Opt-in pending visual and hardware acceptance.
- [Headland pilot](https://github.com/apv022/vesper/tree/b2f9b98fb66b76145fb15816608d28d4d6aa181b/art/headland) branch `codex/vesper-coast-realism` (CC0 photogrammetry coastal rocks/cliffs). Morning sampled geometry rose from 58,488 to 175,944 primitives; no comparable frame-time result. Opt-in pending optimization and acceptance. Buildings and wreck still need detailed silhouettes.
- [Character branch](https://github.com/apv022/vesper/tree/7c5e9b4861c64b09a7fd9d8699904046ee55fce9), `codex/vesper-character-assets`: Siltroad is a standalone visual/quest investigation, not replacement campaign entry. Review selectively.
- [Environment branch](https://github.com/apv022/vesper/tree/8e04eef626ab83ed0f98ae21d3e4f93ce5df153f), `codex/vesper-environment-assets`: modular Breakwater ship and coastal kit as prototype functionality, not final visual quality. It shares some directory naming with boss art; merge selectively and validate.
- Original code/art remain AGPL-3.0; existing third-party assets retain their credited terms. No ripped game assets, unverified licensing, proprietary generative asset dependencies, or copied music. Preserve editable Blender sources and deterministic export manifests.

## Current checks and priorities

Read the [Vesper Production Handbook](PRODUCTION_HANDBOOK.md) and [export and in-engine evidence](../art/playtests/opening/README.md). Review faces and silhouettes at player distance, in dialogue and during attacks. Give hair and clothing independent follow-through. Keep the old controller transforms, save identities and civilian recovery intact.

- [Lark LOD](https://github.com/apv022/vesper/tree/53ede07/art/lark) and [curved wrecks](https://github.com/apv022/vesper/tree/24adbbc/art/lighter) remain separate pilots. [Measured comparison](../art/playtests/port/README.md) includes both rounds. The [later streaming pass](https://github.com/apv022/vesper/tree/5291d85/art/headland) reduced geometry and resident texture memory, with a higher total trip peak and mixed timings. Require device profiling before rollout.
- Market performance is unresolved. Occlusion trial 3a4c27c reduced draws but increased mean elapsed time in both shared CPU trials. Cutting ground below the quays risked distant holes without a measurable win. Neither change is on by default.
- Recheck the original story, the player’s change of clothing, the new case and civilian responses together after each character pass. Use a different empty profile for every capture. The legacy standalone campaign writes court1.cfg and bypasses the Hall.

## Reproduce

Godot 4.8 stable with matching export templates. From the repository root on Linux run

```sh
godot --headless --path game --import
XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)" godot --path game
for suite in hall hall_slots hosts kin quay folk vey pathfinder regalia capes sandbox school weapons rites law cubit river realm
do
  GODOT=godot tests/run.sh "$suite" || exit 1
done
mkdir -p Linux
godot --headless --path game --export-release Linux "$PWD/Linux/Vesper.x86_64"
chmod +x Linux/Vesper.x86_64
XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)" ./Linux/Vesper.x86_64
```

Keep the PCK beside the executable. Reuse the same temporary directory to test Continue. See [touch and desktop](../art/playtests/hall/README.md), [route boundaries](../tests/README.md) and [Android build requirements](../README.md). A headless pass or synthetic input does not establish physical compatibility. No new signed release is implied.
