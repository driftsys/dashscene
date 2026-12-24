# Unity thread cost — Pixel 5, 85c93064, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. The engine floor is in every figure here: both instruments are inside a Unity frame, so the renderer's share is the difference from the empty entry's row and not the row itself. Name the device beside this table when it is recorded.

These are Unity's own `ProfilerRecorder` counters, not a bracket around code this project executes — so they include what `unity-frames.md` excludes by construction: the culling callback, the render thread's encode, URP's passes and a Canvas rebuild. `canvas` is `Canvas.SendWillRenderCanvases` plus `Canvas.BuildBatch`, which is zero for the painter and is the term a Canvas renderer is judged on. `gc` is `GC Allocated In Frame` divided by the sample's frames. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneThreadCost.cs` states the definition term by term.

**Every column carries the engine floor.** Subtract the empty entry's row, taken in the same run, for a renderer's own share; a figure read off one row alone describes Unity as much as it describes the renderer.

Every row below was drawn at 2340x1080.

One row per reported sample of 240 **drawn** frames, after a warm-up discarded at every entry change — so no row carries an entry's load or its first Canvas bakes. The count is `ThreadCostAccumulator.Sample`, and `unity/package-gate`'s `thread_cost_instrument` re-derives this number from that constant rather than letting the two drift.

| sweep | entry | extent | # | pid | frames | main mean | main p50 | main p95 | main max | render mean | render p50 | render p95 | render max | canvas ms | gc B/frame | wall s | cpu % of one core |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | 2340x1080 | 1 | 28757 | 240 | 16.66 | 16.66 | 17.18 | 20.41 | — | — | — | — | — | — | 4.1 (open) | 47 |
| A | scene surfaces | 2340x1080 | 2 | 28757 | 240 | 16.65 | 16.66 | 17.14 | 18.44 | — | — | — | — | — | — | 4.0 | 47 |
| A | scene surfaces | 2340x1080 | 3 | 28757 | 240 | 16.65 | 16.67 | 17.24 | 19.80 | — | — | — | — | — | — | 4.0 | 46 |
| A | scene surfaces | 2340x1080 | 4 | 28757 | 240 | 16.65 | 16.65 | 17.19 | 17.93 | — | — | — | — | — | — | 4.0 | 46 |
| A | scene surfaces | 2340x1080 | 5 | 28757 | 240 | 16.65 | 16.65 | 17.15 | 18.31 | — | — | — | — | — | — | 4.0 | 46 |
| A | scene surfaces | 2340x1080 | 6 | 28757 | 240 | 16.65 | 16.66 | 17.15 | 18.99 | — | — | — | — | — | — | 4.0 | 47 |
| A | scene typography | 2340x1080 | 1 | 28757 | 240 | 16.65 | 16.66 | 17.55 | 18.62 | — | — | — | — | — | — | 6.7 | 44 |
| A | scene typography | 2340x1080 | 2 | 28757 | 240 | 16.66 | 16.70 | 17.65 | 18.45 | — | — | — | — | — | — | 4.0 | 46 |
| A | scene typography | 2340x1080 | 3 | 28757 | 240 | 16.65 | 16.72 | 17.53 | 18.55 | — | — | — | — | — | — | 4.0 | 47 |
| A | scene typography | 2340x1080 | 4 | 28757 | 240 | 16.66 | 16.69 | 17.52 | 18.10 | — | — | — | — | — | — | 4.0 | 46 |
| A | scene typography | 2340x1080 | 5 | 28757 | 240 | 16.66 | 16.65 | 17.62 | 18.82 | — | — | — | — | — | — | 4.0 | 47 |
| A | scene layout | 2340x1080 | 1 | 28757 | 240 | 16.65 | 16.66 | 17.58 | 18.23 | — | — | — | — | — | — | 9.8 | 44 |
| A | scene layout | 2340x1080 | 2 | 28757 | 240 | 16.66 | 16.67 | 17.59 | 18.08 | — | — | — | — | — | — | 4.0 | 44 |
| A | scene layout | 2340x1080 | 3 | 28757 | 240 | 16.65 | 16.67 | 17.49 | 18.39 | — | — | — | — | — | — | 4.0 | 44 |
| A | scene layout | 2340x1080 | 4 | 28757 | 240 | 16.65 | 16.68 | 17.24 | 18.23 | — | — | — | — | — | — | 4.0 | 42 |
| A | scene layout | 2340x1080 | 5 | 28757 | 240 | 16.65 | 16.69 | 17.51 | 18.50 | — | — | — | — | — | — | 4.0 | 45 |

CPU is `utime + stime` from `/proc/<pid>/stat` over the interval each sample covers, at 100 jiffies per second, as a percentage of one core — so a value above 100 is a process using more than one. `—` means the sampler was not running across that interval, which is not the same as an idle process. A `(open)` interval begins when the sampler started rather than at a sample boundary.

## Unreadable

None. Every `unity-threads` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240102T095009Z (the device's own clock)
    host      20261224T134855Z (this machine's clock)
    commit    85c93064
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -arm after-float -pulse 0.5

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
