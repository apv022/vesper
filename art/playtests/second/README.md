# Rose Market and the three witnesses

Godot 4.8 on Linux. The original is 806e7ac. All images come from Godot and use original game assets or the existing credited sources. Both views use the same scene start, input script and camera placement. Small changes in flame, sky and actor pose are expected.

| Encounter | Earlier | Revised |
| --- | --- | --- |
| New Game, slot 1 | [Gate](before-opening.jpg) | [Gate](final-opening.jpg) |
| Weighhouse and awning | [Lane](before-cloth.jpg) | [Lane](final-cloth.jpg) |
| Looking toward the east stalls | [Cloth](before-river.jpg) | [Cloth](final-river.jpg) |
| Ilan at Hart’s Rest | [Letter](before-Ilan.jpg) | [Letter](final-Ilan.jpg) |
| Nefra at the Archive of Thoth | [Names](before-Nefra.jpg) | [Names](final-Nefra.jpg) |
| Teren at the workshop | [Forge](before-Teren.jpg) | [Forge](final-Teren.jpg) |

[Watch Nefra speak](archive.mp4). The 72 frames show three simulated seconds at 24 Hz. Mouth motion is timed and silent. The near mesh remains active for the speaker at normal chase distance. The game clock stops while the text is open. Pause stops the speaker as well. The host drill stages the quest chapters and moves the player into each room. It tests the actual letter, disclosure choice and forge interaction. These contacts retain campaign immunity and never enter the civilian warrant roll. They share hair and outfits with market residents and still need individual work clothes.

[Paired faces and builds](../../folk/kin/README.md) · [Royal scarf and armor in motion](../../regalia/README.md). The five body studies remain visible in the crowd. Nose, chin and cheek contours, head proportions and the upper torso vary between individuals. The artist still needs to improve beard edges, high-guard shoulder overlap and the range of hairstyles.

## Witnessed attack

The [quay test](../../../tests/quay.gd) selects New Game and the first slot, sends a mouse turn and keyboard walk, and checks all four sides of a stall for camera obstruction. It then stages a confrontation at Sela’s stall. The test enables civilian combat, strikes, checks the [witness response](response.jpg), [flight](flight.jpg), [guard contact](guard.jpg), then surrenders and verifies treatment and a cleared warrant. The camera turns to the left following the attack input to keep the brazier out of the way. These shots use the first combined cast and market build, before the final dialogue clock change.

## Reproduction

Run after importing with Godot 4.8. Use a display for the views. The hosts script accepts --baseline after the separator when run against 806e7ac, using the current test script. To inspect normal zoom instead of the staged closer view use --chase. For a reference comparison change --path to a separately imported checkout and keep the same test script and renderer.

```sh
for test in hosts kin quay regalia rites; do GODOT=godot tests/run.sh "$test" || exit 1; done
for view in awning_views hosts; do
  export XDG_DATA_HOME=$(mktemp -d /tmp/vesper-test-XXXXXXXX)
  godot --path game --resolution 1280x720 --audio-driver Dummy --fixed-fps 24 --script "$PWD/tests/$view.gd" -- --film
done
ffmpeg -framerate 24 -i "$XDG_DATA_HOME/speech%03d.png" -c:v libx264 -crf 17 -pix_fmt yuv420p -movflags +faststart -an archive.mp4
XDG_DATA_HOME=$(mktemp -d /tmp/vesper-test-XXXXXXXX) godot --path game --resolution 960x540 --audio-driver Dummy --fixed-fps 30 --script "$PWD/tests/quay.gd"
```

## Rendering changes

The canopy uses one shared folded surface per stall with moving hems. The red, gold and blue dye uses the existing [CC0 rough linen maps](../../pathfinder/materials/README.md). The stone uses one projection on each axis-aligned quay face and the original cobblestone color and normal. Dampness drives tint, specular and roughness. The two moving boats batch their boards and rims by material while preserving rocking. Inside the market, the renderer uses inset opaque volumes to skip hidden geometry. Heading out of town restores the previous viewport setting.

| Scripted view at 1280 × 720 | Draws before → after | Submitted primitives before → after |
| --- | --- | --- |
| First playable frame after settling | 380 → 320 | 217,518 → 200,113 |
| Weighhouse | 337 → 311 | 255,610 → 224,976 |
| East stalls | 459 → 283 | 225,895 → 171,730 |

These counts describe three frames at the normal desktop render scale of 0.68. The touch benchmark below uses a different view.

### Touch profile

[806e7ac](refA.jpg) · [Revision](revisedA.jpg) · [Samples](timing.txt) · [Harness](../../../tests/market_profile.gd)

Two fresh-process pairs, in A–B then B–A order. Godot 4.8, Linux Mesa llvmpipe with two raster threads, dummy audio, 960 × 540 simulated touch, 16:00 in Rose Market at XZ (0, 14.5). Each process opened New Game and entered slot 1, moved to the mark, warmed up ten frames and recorded 36 consecutive wall-clock intervals. A separate headless campaign was active throughout. The fixed 24 Hz simulation does not represent achieved frame rate.

| Run | Load s | Median ms | p95 ms | Peak RSS KiB |
| --- | ---: | ---: | ---: | ---: |
| A, 806e7ac | 9.42 | 201.51 | 290.28 | 1072264 |
| A, revised | 7.83 | 181.41 | 314.73 | 1121796 |
| B, revised | 9.12 | 247.94 | 412.81 | 1124080 |
| B, 806e7ac | 9.71 | 296.54 | 548.23 | 1071948 |

Median frame time improved 10.0% and 16.4% within pairs. The p95 increased in A and decreased in B. The renderer reported 537 → 472 calls, 210,813 → 184,051 submitted primitives and 177.92 → 177.95 MiB of texture memory in both pairs. Peak process memory rose 48–51 MiB. This host remains too slow for a good live play experience. Repeat on a physical GPU before drawing hardware conclusions. The variation in wall time across runs is larger than some of the differences between builds.

```sh
export XDG_DATA_HOME=$(mktemp -d /tmp/vesper-test-XXXXXXXX)
LP_NUM_THREADS=2 /usr/bin/time -v godot --path game --audio-driver Dummy --resolution 960x540 --fixed-fps 24 --script "$PWD/tests/market_profile.gd" -- --touch
```

## Export and saves

The 1280 × 720 Linux x86-64 playtest used a virtual X display, operating-system keyboard events and dummy audio. The first process opened [Settings](linux-settings.jpg), entered New Game, walked, turned, [saved in slot 1](linux-saved.jpg), returned to the [title](linux-continue.jpg) and quit normally. A second process used [Continue](linux-loaded.jpg), paused, returned to title and opened [Load Game](linux-load-list.jpg). [Slot 1 restored the street again](linux-reloaded.jpg). Both exits used the confirmation prompt. The X driver could not change V-Sync. The build has no physical phone or controller certification.

1. Install the stock Godot 4.8 editor and matching Linux export template.
2. In the repository root, run the commands below. Keep the PCK beside the executable.
3. To check Continue, run the last command again with the same temporary profile.

```sh
godot --headless --path game --import
mkdir -p Linux
godot --headless --path game --export-release Linux "$PWD/Linux/Vesper.x86_64"
chmod +x Linux/Vesper.x86_64
export XDG_DATA_HOME=$(mktemp -d /tmp/vesper-test-XXXXXXXX)
./Linux/Vesper.x86_64 --resolution 1280x720
```

## Route coverage

The [tested source](https://github.com/apv022/vesper/commit/56447d811c1d2f0eae8c9ee006897fc17772eeef) is the basis of the second Linux playtest. ZIP SHA-256 is `4517dede0db29458e8d57858f0d6967d7a5ef4be0ec92904258d231dc71d8f8d`. All times below are simulated active seconds. The harness sprints, skips text and stages some cases. These are regression runs and do not estimate human playtime.

- [Current campaign](cycle-campaign.txt) runs the direct campaign harness from a clean profile to the first decree and the Purple Piper, 190 checkpoints in 943.37 seconds.
- [Staged river case](cycle-river.txt) starts at the Hall, places the player in the late royal chapter and walks the 37 checkpoints in 156.15 seconds.
- [Older save through Continue](pass2-resume.txt) starts with a disposable copy of the earlier [592-checkpoint slot](../court/hall-to-court.txt). The current game opens the petition seat through Continue and walks the case in 151.92 seconds. The drill requires the second ending and reads the saved clinic ruling back from slot 1.
- [Final focused checks](checks.txt) cover three protected contacts, the camera and watch incident, the cast, regalia, menu and slot integrity, touch inputs, civilian law and the shrine choices.

Run `GODOT=godot tests/run.sh campaign` and `GODOT=godot tests/run.sh river`. For the old save, follow the [disposable-copy instructions](../court/README.md). The longer route uses `GODOT=godot tests/run.sh realm`.

**Uninterrupted baseline run.** [628 checkpoints from Hall to the second ending](realm-806e7ac.txt) passed on an isolated copy of 806e7ac in 4,147.42 simulated seconds. This verifies the continuity of the earlier build from New Game through the river ruling. The revised build was checked in the separate runs above. It has not completed that entire sequence in one process.
