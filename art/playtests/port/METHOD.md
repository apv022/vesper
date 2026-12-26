# How to replay the comparison

Use a Linux machine with a graphical session, Git, tar, Python 3, taskset and Godot 4.8 stable. Run from the repository root in a full clone that contains all five source commits. Fetch the pilot branches if they are missing. Set `evidence` to the path of this folder. The script writes to a new temporary directory and prints its location.

```sh
git fetch origin main codex/vesper-coast-realism codex/vesper-port codex/vesper-lark-lod
GODOT=godot python3 "$evidence/replay.py"
```

The checked runs used Xvfb, Godot 4.8 stable 6b1d9928d, Mesa 25.0.7 llvmpipe LLVM 19.1.7, OpenGL Compatibility, 960×540, internal 3D scale 0.68, two llvmpipe threads and CPU affinity 0–2. The resource limit on the shared host was four CPU equivalents. Keep the same render path, quality, driver, affinity and scene order when comparing timings. Change the affinity in the script if those cores are unavailable and identify the change in your results. Driver warnings about unsupported V-Sync were present throughout.

Each build loads the actual game entry scene with a disposable staged royal save. The harness seeds the game, sets the time and weather and uses the player camera. Each shot settles for ten frames, writes a PNG and waits four more frames. It then records twenty consecutive wall-clock intervals between process frames. Fixed 24 Hz controls simulation steps, not rendering throughput. The coordinate log is the actual resulting camera position. No PNG encoding or scene startup falls inside the timing window.

The data covers three *combined* snapshots. Every source file in the prepared game directories, excluding generated .godot caches, was checked against these Git blobs before comparison.

| ID | Files | Content |
| --- | ---: | --- |
| base | 517 | [Campaign](https://github.com/apv022/vesper/commit/9c1b98c4933c9ab34af0231bf0f3e202d11682a1) |
| old | 549 | Campaign plus [coast](https://github.com/apv022/vesper/commit/b2f9b98fb66b76145fb15816608d28d4d6aa181b) and [Lark](https://github.com/apv022/vesper/commit/029a4e5335b4de2e09a6cfc99f25ab653e0ddcda) |
| new | 563 | Campaign plus [wrecks and coast](https://github.com/apv022/vesper/commit/24adbbcdc0391e0f7cb4274cc0c93335e61c7a1e) and [Lark distance mesh](https://github.com/apv022/vesper/commit/53ede07de89c779623488a121aa8dc03d9dc4a2c) |

[replay.py](replay.py) lists the precise overlays. Only old and new pass `--coast-pilot --lark`. The comparison predates the Hall, new traveler, Rose Market pilot and subsequent integration work. The combined results cannot isolate the cost of one mesh or shader.

Recalculate metrics from this directory with `python3 collect.py base1 old1 new1 new2 old2 base2`. Each row reports the median, nearest-rank p95 (19th of 20 sorted observations), end-of-window primitives and draw calls, process peak resident set, Godot static allocation and camera position. Linux ru_maxrss is divided by 1,024 to convert KiB to MiB. That peak covers the entire process including startup and PNG encoding. It repeats across all three views. The static allocator figure is separate and excludes many driver and other allocations. Neither value measures dedicated GPU memory.
