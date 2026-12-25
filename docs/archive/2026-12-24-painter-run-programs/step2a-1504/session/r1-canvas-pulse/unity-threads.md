# Unity thread cost — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. The engine floor is in every figure here: both instruments are inside a Unity frame, so the renderer's share is the difference from the empty entry's row and not the row itself. Name the device beside this table when it is recorded.

These are Unity's own `ProfilerRecorder` counters, not a bracket around code this project executes — so they include what `unity-frames.md` excludes by construction: the culling callback, the render thread's encode, URP's passes and a Canvas rebuild. `canvas` is `Canvas.SendWillRenderCanvases` plus `Canvas.BuildBatch`, which is zero for the painter and is the term a Canvas renderer is judged on. `gc` is `GC Allocated In Frame` divided by the sample's frames. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneThreadCost.cs` states the definition term by term.

**Every column carries the engine floor.** Subtract the empty entry's row, taken in the same run, for a renderer's own share; a figure read off one row alone describes Unity as much as it describes the renderer.

Every row below was drawn at 2340x1080.

One row per reported sample of 240 **drawn** frames, after a warm-up discarded at every entry change — so no row carries an entry's load or its first Canvas bakes. The count is `ThreadCostAccumulator.Sample`, and `unity/package-gate`'s `thread_cost_instrument` re-derives this number from that constant rather than letting the two drift.

| sweep | entry | extent | # | pid | frames | main mean | main p50 | main p95 | main max | render mean | render p50 | render p95 | render max | canvas ms | gc B/frame | wall s | cpu % of one core |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | 2340x1080 | 1 | 2307 | 240 | 16.66 | 16.69 | 17.73 | 18.75 | — | — | — | — | — | — | 4.3 (open) | 51 |
| A | scene surfaces | 2340x1080 | 2 | 2307 | 240 | 16.66 | 16.72 | 17.62 | 18.62 | — | — | — | — | — | — | 4.0 | 52 |
| A | scene surfaces | 2340x1080 | 3 | 2307 | 240 | 16.65 | 16.72 | 17.72 | 19.48 | — | — | — | — | — | — | 4.0 | 52 |
| A | scene surfaces | 2340x1080 | 4 | 2307 | 240 | 16.66 | 16.72 | 17.78 | 18.51 | — | — | — | — | — | — | 4.0 | 53 |
| A | scene surfaces | 2340x1080 | 5 | 2307 | 240 | 16.65 | 16.72 | 17.60 | 18.37 | — | — | — | — | — | — | 4.0 | 52 |
| A | scene surfaces | 2340x1080 | 6 | 2307 | 240 | 16.65 | 16.70 | 17.59 | 18.52 | — | — | — | — | — | — | 4.0 | 53 |
| A | scene typography | 2340x1080 | 1 | 2307 | 240 | 16.65 | 16.65 | 17.20 | 17.86 | — | — | — | — | — | — | 6.4 | 48 |
| A | scene typography | 2340x1080 | 2 | 2307 | 240 | 16.66 | 16.65 | 17.10 | 18.56 | — | — | — | — | — | — | 4.0 | 50 |
| A | scene typography | 2340x1080 | 3 | 2307 | 240 | 16.66 | 16.67 | 17.24 | 17.62 | — | — | — | — | — | — | 4.0 | 50 |
| A | scene typography | 2340x1080 | 4 | 2307 | 240 | 16.66 | 16.65 | 17.17 | 17.91 | — | — | — | — | — | — | 4.0 | 50 |
| A | scene typography | 2340x1080 | 5 | 2307 | 240 | 16.65 | 16.65 | 17.26 | 18.39 | — | — | — | — | — | — | 4.0 | 50 |
| A | scene layout | 2340x1080 | 1 | 2307 | 240 | 16.66 | 16.65 | 17.14 | 17.48 | — | — | — | — | — | — | 9.7 | 47 |
| A | scene layout | 2340x1080 | 2 | 2307 | 240 | 16.66 | 16.66 | 17.20 | 17.84 | — | — | — | — | — | — | 4.0 | 48 |
| A | scene layout | 2340x1080 | 3 | 2307 | 240 | 16.66 | 16.64 | 17.14 | 17.86 | — | — | — | — | — | — | 4.0 | 48 |
| A | scene layout | 2340x1080 | 4 | 2307 | 240 | 16.66 | 16.65 | 17.29 | 17.79 | — | — | — | — | — | — | 4.0 | 48 |
| A | scene layout | 2340x1080 | 5 | 2307 | 240 | 16.66 | 16.66 | 17.18 | 17.56 | — | — | — | — | — | — | 4.0 | 49 |

CPU is `utime + stime` from `/proc/<pid>/stat` over the interval each sample covers, at 100 jiffies per second, as a percentage of one core — so a value above 100 is a process using more than one. `—` means the sampler was not running across that interval, which is not the same as an idle process. A `(open)` interval begins when the sampler started rather than at a sample boundary.

## Unreadable

None. Every `unity-threads` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T080849Z (the device's own clock)
    host      20261225T120800Z (this machine's clock)
    commit    e4281870
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      none reported, since only a painter draw line names one
    sweeps    1, 25 s per entry
    player    -renderer canvas -pulse 0.5

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
