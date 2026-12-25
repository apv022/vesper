# Vesper handoff

## Source of truth and status

Resume from the clean, verified game checkpoint [9c1b98c4933c9ab34af0231bf0f3e202d11682a1](https://github.com/apv022/vesper/commit/9c1b98c4933c9ab34af0231bf0f3e202d11682a1) on main. The subsequent handoff documents are documentation-only; check live main and all relevant branch refs before implementation. The previous campaign worker stopped with no outstanding changes or release. The coordinator's later menu/art work stopped before a verified merge. Local-only changes from that pass are unverified: do not assume they exist remotely or overwrite another checkout.

Vesper is an original, offline single-player fantasy action RPG built in stock Godot 4.8. Existing gameplay is a foundation, **not AA or AAA quality**. The goal is a substantial, visually convincing, coherent campaign in which the protagonist becomes the Crimson King and keeps governing after coronation, with an interactive world and refined combat/animation. Assassin's Creed Origins and GTA-like world responsiveness are quality aspirations, not source material to copy.

**Current creative constraint:** Vesper's named divine pantheon is exclusively Egyptian. See the Production Handbook's Pantheon and divine lore section. An audit of all in-game content is still pending; do not claim it has already been cleared.

## Actual verified checkpoint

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
- `game/Vesper.tscn` is the configured campaign root. Verify the actual entry in project.godot before changing startup.
- [Production Handbook requirements](PRODUCTION_HANDBOOK.md). Expand this into a rigorous individual scene specification, not a vague backlog.

## Asset branches and visual gates

- Integrated prior art: `art/ashcourt/`, `art/marketfolk/`, `art/crimson_env/`, `art/breakwater/`. Use the actual visual wrapper scenes, not raw GLBs with every interchangeable piece visible. Individual Blender rebuild scripts may overwrite editable sources and runtime exports; preserve hand edits first.
- [Lark pilot](https://github.com/apv022/vesper/tree/029a4e5335b4de2e09a6cfc99f25ab653e0ddcda/art/lark) branch `codex/vesper-character-realism` (slimmer detailed anatomy, armor and fabric, MakeHuman CC0 core). One near-camera model at 58,296 triangles, not a crowd budget. No live facial/finger animation. Opt-in pending visual and hardware acceptance.
- [Headland pilot](https://github.com/apv022/vesper/tree/b2f9b98fb66b76145fb15816608d28d4d6aa181b/art/headland) branch `codex/vesper-coast-realism` (CC0 photogrammetry coastal rocks/cliffs). Morning sampled geometry rose from 58,488 to 175,944 primitives; no comparable frame-time result. Opt-in pending optimization and acceptance. Buildings and wreck still need detailed silhouettes.
- [Character branch](https://github.com/apv022/vesper/tree/7c5e9b4861c64b09a7fd9d8699904046ee55fce9), `codex/vesper-character-assets`: Siltroad is a standalone visual/quest investigation, not replacement campaign entry. Review selectively.
- [Environment branch](https://github.com/apv022/vesper/tree/8e04eef626ab83ed0f98ae21d3e4f93ce5df153f), `codex/vesper-environment-assets`: modular Breakwater ship and coastal kit as prototype functionality, not final visual quality. It shares some directory naming with boss art; merge selectively and validate.
- Original code/art remain AGPL-3.0; existing third-party assets retain their credited terms. No ripped game assets, unverified licensing, proprietary generative asset dependencies, or copied music. Preserve editable Blender sources and deterministic export manifests.

## Next work in order

1. **Art direction first:** expand the Production Handbook scene by scene, with specific visual, movement, lighting, clothing/hair, cloth, crowd and interaction acceptance. Use current screenshots and actual scene geometry as starting evidence. Identify what is missing; author original design, no copied game content.
2. **Complete title/menu flow:** polished original title/home, New Game, Continue when valid save, Load/save slots or explicit existing-slot behavior, Settings, Credits, pause/resume/save/return, loading, end/post-coronation transition. Current menu task was interrupted; check main before claiming this is implemented. Protect old saves and platform lifecycle. 
3. **Target visual corrections:** stop generating more angular placeholders. Build one convincing slender adult character with realistic face, hair, limbs, human-scale clothing, hand articulation and secondary motion; one convincing detailed wreck/building from the normal gameplay camera. Test real visuals and frame-time, retain lower-detail fallback for mobile.
4. **Performance and depth:** profile same real route with matched renderer/resolution, frame times, memory, asset loading and budget. Then deepen multi-hour campaign, branching quests and systemic resident behavior over empty-map expansion. Keep gameplay coherent, saves compatible and quest paths recoverable. No AAA claim without visual and playtesting evidence.

## Verify work

Use a separate disposable profile as detailed in tests/README. Stock Godot 4.8, run `godot --headless --path game --import`, and relevant `tests/run.sh` suites. Last checkpoint passed realm, silver, assay, notes, touch, branches, weapons, capes, water, lamplight, burn, law, sandbox and lamps. Test a fresh and older disposable save, actual controller actions and genuine screenshots from game cameras. Distinguish fixed simulation time from measured human playtime and actual hardware FPS. Build Linux and unsigned Android locally where feasible; do not alter signing keys, publish releases, change personal saves or imply physical test results. Commit only verified work normally; no force push.

## Paste into the next design agent

Read this handoff and the current Vesper checkout. Complete the Vesper Production Handbook to a professional scene-by-scene art and gameplay specification. Act as a creative director, character/animation lead, environment artist and systems designer. Audit every existing major area and active quest route against actual screenshots and code, then write precise target direction and acceptance checks down to hairline, face/hand detail, garment construction, cloth motion/wind/collision, material scale, lighting, camera, transitions, animation anticipation/contact/recovery, NPC behavior and scene pacing. Compare modern production references at the level of principles, never reuse their protected assets or create a copy of their worlds. Distinguish what already works from desired changes. Prioritize material fixes and high fidelity at player-camera scale, not another low-poly procedural asset batch. Specify lower-detail variants and hardware budget, not raw asset count as quality. Maintain a coherent road to becoming and governing as the Crimson King; include the title, pause, continue/load, settings, ending and post-game experience. Start with docs and concrete scene-level evidence, then propose ordered milestones. Do not implement concurrently with another active developer unless the owner assigns you direct implementation; leave main stable and refresh this handoff with verified checkpoint facts before another agent takes over.
