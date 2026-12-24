# Unity thread cost — Pixel 5, 85c93064, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. The engine floor is in every figure here: both instruments are inside a Unity frame, so the renderer's share is the difference from the empty entry's row and not the row itself. Name the device beside this table when it is recorded.

These are Unity's own `ProfilerRecorder` counters, not a bracket around code this project executes — so they include what `unity-frames.md` excludes by construction: the culling callback, the render thread's encode, URP's passes and a Canvas rebuild. `canvas` is `Canvas.SendWillRenderCanvases` plus `Canvas.BuildBatch`, which is zero for the painter and is the term a Canvas renderer is judged on. `gc` is `GC Allocated In Frame` divided by the sample's frames. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneThreadCost.cs` states the definition term by term.

**Every column carries the engine floor.** Subtract the empty entry's row, taken in the same run, for a renderer's own share; a figure read off one row alone describes Unity as much as it describes the renderer.

Every row below was drawn at 2340x1080.

One row per reported sample of 240 **drawn** frames, after a warm-up discarded at every entry change — so no row carries an entry's load or its first Canvas bakes. The count is `ThreadCostAccumulator.Sample`, and `unity/package-gate`'s `thread_cost_instrument` re-derives this number from that constant rather than letting the two drift.

| sweep | entry | extent | # | pid | frames | main mean | main p50 | main p95 | main max | render mean | render p50 | render p95 | render max | canvas ms | gc B/frame | wall s | cpu % of one core |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | 2340x1080 | 1 | 23165 | 240 | 16.66 | 16.65 | 17.43 | 19.98 | — | — | — | — | — | — | 4.0 (open) | 41 |
| A | scene surfaces | 2340x1080 | 2 | 23165 | 240 | 16.66 | 16.65 | 17.37 | 18.14 | — | — | — | — | — | — | 4.0 | 41 |
| A | scene surfaces | 2340x1080 | 3 | 23165 | 240 | 16.66 | 16.64 | 17.40 | 18.51 | — | — | — | — | — | — | 4.0 | 42 |
| A | scene surfaces | 2340x1080 | 4 | 23165 | 240 | 16.65 | 16.65 | 17.35 | 18.16 | — | — | — | — | — | — | 4.0 | 42 |
| A | scene surfaces | 2340x1080 | 5 | 23165 | 240 | 16.66 | 16.66 | 17.36 | 18.60 | — | — | — | — | — | — | 4.0 | 41 |
| A | scene surfaces | 2340x1080 | 6 | 23165 | 240 | 16.66 | 16.65 | 17.28 | 18.29 | — | — | — | — | — | — | 4.0 | 42 |
| A | scene typography | 2340x1080 | 1 | 23165 | 240 | 16.65 | 16.66 | 17.46 | 18.57 | — | — | — | — | — | — | 6.6 | 43 |
| A | scene typography | 2340x1080 | 2 | 23165 | 240 | 16.65 | 16.65 | 17.49 | 19.09 | — | — | — | — | — | — | 4.0 | 49 |
| A | scene typography | 2340x1080 | 3 | 23165 | 240 | 16.65 | 16.66 | 17.39 | 18.45 | — | — | — | — | — | — | 4.0 | 47 |
| A | scene typography | 2340x1080 | 4 | 23165 | 240 | 16.65 | 16.66 | 17.39 | 18.66 | — | — | — | — | — | — | 4.0 | 47 |
| A | scene typography | 2340x1080 | 5 | 23165 | 240 | 16.65 | 16.65 | 17.58 | 18.13 | — | — | — | — | — | — | 4.0 | 47 |
| A | scene layout | 2340x1080 | 1 | 23165 | 240 | 16.65 | 16.65 | 17.22 | 18.97 | — | — | — | — | — | — | 9.7 | 44 |
| A | scene layout | 2340x1080 | 2 | 23165 | 240 | 16.65 | 16.66 | 17.36 | 18.37 | — | — | — | — | — | — | 4.0 | 44 |
| A | scene layout | 2340x1080 | 3 | 23165 | 240 | 16.66 | 16.67 | 17.16 | 18.43 | — | — | — | — | — | — | 4.0 | 44 |
| A | scene layout | 2340x1080 | 4 | 23165 | 240 | 16.65 | 16.66 | 17.26 | 18.18 | — | — | — | — | — | — | 4.0 | 44 |
| A | scene layout | 2340x1080 | 5 | 23165 | 240 | 16.65 | 16.66 | 17.21 | 19.68 | — | — | — | — | — | — | 4.0 | 44 |

CPU is `utime + stime` from `/proc/<pid>/stat` over the interval each sample covers, at 100 jiffies per second, as a percentage of one core — so a value above 100 is a process using more than one. `—` means the sampler was not running across that interval, which is not the same as an idle process. A `(open)` interval begins when the sampler started rather than at a sample boundary.

## Unreadable

None. Every `unity-threads` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240102T093736Z (the device's own clock)
    host      20261224T133622Z (this machine's clock)
    commit    85c93064
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -arm before -pulse 0.5

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
