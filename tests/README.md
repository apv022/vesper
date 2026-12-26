# Playing through a build

Import with stock Godot 4.8 from the repo root. The Linux runner creates a fresh XDG data directory for each run and prints its location. Each harness refuses the normal user data directory. For other engine paths set the GODOT environment variable.

```sh
godot --headless --path game --import
tests/run.sh hall
tests/run.sh hall_slots
tests/run.sh cubit
tests/run.sh river
tests/run.sh pathfinder
tests/run.sh folk
tests/run.sh vey
tests/run.sh rites
tests/run.sh roads
tests/run.sh branches
tests/run.sh touch
tests/run.sh campaign
tests/run.sh deliveries
tests/run.sh south
tests/run.sh salvage
tests/run.sh east
tests/run.sh west
tests/run.sh realm
```

- **roads** starts at each road head and runs the player along its centre line. Review a stuck point for physical barriers before moving the itinerary.
- **branches** exercises decisions directly, including an incomplete tune across a save, an inherited crown, both lenses, calls to the bells, the safe conduct, the printed judgment, duplicate delivery rewards and a fatal hit.
- **touch** exercises the overlay hit targets and stick thresholds. Android hardware remains a separate test.
- **campaign** boots the project’s main scene, steers the analog controller, fights, selects dialogue choices and checks the pardon and two optional errands. A fixed simulation clock runs independently of wall time. The test sprints, skips reading time and knows the routes. The timings describe this run only.
- **deliveries** extends the same continuous playthrough with the three exchange markets.

- **south** checks eight connected roads. **tide** starts with a royal save state at Saffron Ford and walks the salt case using player movement.
- **salvage** stages the alternate choices, tests interrupted rescue and a disabled quest contact, selects safe conduct, checks storm damage, evasion and flash suppression, then verifies wages. It directly sets Gale’s health to zero for the council branch.
- **east** and **west** each stage the royal party at Sleepers and play one escort route. Both exercise a separation and a real save reload. The eastern test fights both toll keepers. The western test pays both.
- **realm** extends the uninterrupted fresh campaign with the deliveries, the salt case, the eastern escort and government through the army settlement and flood judgment. The test inputs know the right answers and ignore reading time. The lost silver, lamp inquiry, training bouts, western escort and alternate judgments are separate checks.

To collect real scene samples in a graphics session, use a separate data directory for each command. The views harness stages characters and camera positions, so its pictures demonstrate rendering independently of the campaign run.

```sh
export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
godot --path game --resolution 1280x720 --audio-driver Dummy --script "$PWD/tests/views.gd"
export XDG_DATA_HOME="$(mktemp -d /tmp/vesper-test-XXXXXXXX)"
godot --path game --resolution 960x540 --audio-driver Dummy --script "$PWD/tests/views.gd" -- --touch
```

## Motion test

[The Road to Next-Gen Animation](https://www.gdcvault.com/play/1023280/Motion-Matching-and-The-Road) informed the emphasis on responsive transitions and preserving phase. [Blender Studio’s walking study](https://studio.blender.org/training/animation-fundamentals/5d69afaebdd59b8da08f9f99/) informed the contact and swing breakdown. [Daniel Holden’s spring survey](https://www.theorangeduck.com/page/spring-roll-call) covers damping. [Ashraf Ismail’s combat explanation](https://comicbook.com/gaming/news/assassins-creed-origins-new-combat-details/) informed testing weapon timing against distance. Vesper uses its own joint poses, game collision and motion curves. No motion data was taken from those references.

With a disposable XDG_DATA_HOME as above, use `godot --headless --path game --fixed-fps 60 --script "$PWD/tests/stride.gd"` to sample the left heel during steady mid-stance. The test assumes the initial Traveler and uses a flat stretch southeast of the market. A second run with `godot --path game --fixed-fps 24 --resolution 960x540 --audio-driver Dummy --script "$PWD/tests/motion.gd"` saves 288 PNGs under the disposable directory. The motion harness stages three encounters and sets health to 10 before the last hit. The guard, damage, attack, roll and recovery all run through the live controller. Fixed-rate captures show simulation timing, independent of render throughput.

## Watch

Run `tests/run.sh sandbox` with the same GODOT setting. It boots the configured scene twice, stages the player near Sela, checks collision-timed strikes, a witness response, pursuit, an injured resident and warrant across a reload, restitution, a restored quest, shift changes and an isolated incident. The injury and solitary tests set health and stage positions. Touch covers the Watch panel and service. No user save is read.

Run `tests/run.sh lamps` to stage the player near all four mobile witnesses, test the daylight refusal and both outcomes, and check for duplicate payment. For a street benchmark, substitute tests/crowd.gd for tests/views.gd in the graphics commands above and add `--fixed-fps 24`. The script times 20 rendered frames in Rose Market before staging a witnessed attack and a guard response.

The resident suite checks skin combinations, active recoil, the flee cycle, weapon swing, shield catch, retreat, injury and recovery on the actual gameplay actors. It stages the guard at two metres for the final two counters. Use `-- capture` after tests/crowd.gd to save every frame. The recording is a fixed-step motion check, independent of GPU throughput.

Run `tests/run.sh school` for the watch school. It stages an approach to each patrol and uses game controls for the actual bouts, then checks a repeat, a retreat and a loss. No health or fines should change.

Run `tests/run.sh dusk` to check the night shift, the brighter full-measure lamp and the morning transition. Use tests/dusk.gd in the graphics command with `--fixed-fps 24` for three player-camera samples.

Pass `-- awning` after the dusk script to reproduce the stall angle and assert that the camera retracts. The fabric’s collision volume only participates in the camera ray.

With the same disposable data directory and rendering driver, substitute tests/hair.gd to photograph the Traveler from the chase camera and five inspection angles. Pass `-- circlet` for the royal cloak. The tests/hair_residents.gd script isolates the first non-watch example of each resident face in the main scene. The sandbox suite also rejects closed headwear over buns or full curls.

## Mantle response

Use `tests/run.sh capes` for a headless test at 24 render ticks per second. Both costumes sprint, turn each way and stop. The test checks that the hem lifts, sweeps laterally, lags behind the shoulder and settles. To render the paired clips, follow the motion capture command with tests/capes.gd instead of tests/motion.gd. It writes 224 consecutive frames, 112 per costume. The shader and skeletal overlay share the same spring response and use simulation time.

## Market encounters

Run `tests/run.sh kin` for animated body proportions and contact checks, `tests/run.sh hosts` for protected chapter contacts and the pause behavior of the dialogue clock, and `tests/run.sh quay` for stall camera obstruction, movement, wet paving and a witnessed attack. See [rendered comparisons and exact commands](../art/playtests/second/README.md). Run `tests/run.sh regalia` for the updated armor fit through the first decree.

## Market profile

Substitute tests/profile.gd in the graphics command with `--fixed-fps 24`. The first 24-frame sample is the live street. The following samples temporarily hide people, hide people and landscape, then restore both and try a reduced render scale to isolate contributors to frame cost. Compare only the first sample between builds. On Mesa llvmpipe at 960 × 540 with touch, the c9bdc73 baseline recorded 8.62 fps, 310,946 primitives and 520 calls. Tightening instance bounds, prop ranges, the enclosed street sightline and idle updates recorded 10.58 fps, 234,803 primitives and 492 calls. This short test is sensitive to scheduling and shader caches. It does not establish physical phone performance.

## Saltreach field captures

Use the graphics command above with tests/salt_views.gd for southern landmarks, tests/escort_views.gd for the storm counter and moving crew, or tests/ground_views.gd for seven terrain samples. Set a 1280 × 720 window or use 960 × 540 and pass `-- --touch`. Use 24 fixed frames per second for the storm samples. These tests stage positions in the main scene and save unedited PNG frames under the disposable data directory.

## The bitter cups

Run `tests/run.sh cups` to play through Sen’s case from a staged post-escort state. The route visits three wells and three burial slates, identifies the samples, opens the underworks, defeats the Keeper and supplies the fever ward. Run `tests/run.sh water` for a complementary state test with the reversed gauge, an interrupted save, a truce, grain prices and a second-phase flood. Use tests/vault_views.gd with the disposable graphics command for the underworks.

## The reign and civic cases

Use `tests/run.sh` with one suite name. The realm and river routes use Hall.tscn. Other gameplay harnesses enter Vesper.tscn directly, skipping text and sprinting between known points. The individual chapter routes start with staged progress. The **river** case stages an assembly after the settlement and walks the entire investigation. The continuous **realm** run starts at New Game with an empty profile. Starting a route with a staged state does not measure the time required to unlock it.

| Route | Complementary checks |
| --- | --- |
| vigil | lamplight covers warrants, shifts, search beams and the public roll |
| wax | burn checks an interrupted rescue, the late route, pursuit range and a forced ambush |
| muster | law checks mandates, a wrong signal, interrupted repairs and successive days at the seat |
| silver | assay checks all nine combinations, a mistaken guess, a save after weighing, a cash shortage and the sealed court outcome |

**weapons** samples both signatures in live combat. **notes** checks the field compass over a reload and all nine discoveries. **touch** includes evidence tracking, an assay, three free mandates, armistice and a royal seal. These focused tests set state and position directly where needed.

The capture scripts are vault_views, weapons, fire_views, law_views and record_views. Use the graphics command above, substituting the corresponding script and using a disposable profile. Captures show staged frames independently of the headless route.
