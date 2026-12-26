# Unity GPU time — Pixel 5, 15daf8ad, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | none | 2340x1080 | 209 | 0.86 | 0.69 | 2.21 | 3.51 | 31 |
| A | scene surfaces | none | 2340x1080 | 194 | 0.69 | 0.69 | 0.71 | 0.86 | 46 |
| A | scene surfaces | none | 2340x1080 | 201 | 0.69 | 0.69 | 0.71 | 0.77 | 39 |
| A | scene surfaces | none | 2340x1080 | 226 | 0.69 | 0.69 | 0.71 | 0.82 | 14 |
| A | scene surfaces | none | 2340x1080 | 206 | 0.69 | 0.69 | 0.71 | 0.80 | 34 |
| A | scene surfaces | none | 2340x1080 | 193 | 0.69 | 0.69 | 0.71 | 0.84 | 47 |
| A | scene typography | none | 2340x1080 | 216 | 0.68 | 0.67 | 0.71 | 0.72 | 24 |
| A | scene typography | none | 2340x1080 | 199 | 0.69 | 0.69 | 0.72 | 0.77 | 41 |
| A | scene typography | none | 2340x1080 | 193 | 0.69 | 0.69 | 0.71 | 0.77 | 47 |
| A | scene typography | none | 2340x1080 | 194 | 0.69 | 0.69 | 0.71 | 0.81 | 46 |
| A | scene typography | none | 2340x1080 | 200 | 0.69 | 0.69 | 0.71 | 0.80 | 40 |
| A | scene typography | none | 2340x1080 | 198 | 0.69 | 0.69 | 0.71 | 0.76 | 42 |
| A | scene layout | none | 2340x1080 | 213 | 0.68 | 0.67 | 0.70 | 0.75 | 27 |
| A | scene layout | none | 2340x1080 | 201 | 0.69 | 0.69 | 0.72 | 0.84 | 39 |
| A | scene layout | none | 2340x1080 | 198 | 0.69 | 0.69 | 0.71 | 0.74 | 42 |
| A | scene layout | none | 2340x1080 | 200 | 0.69 | 0.69 | 0.71 | 0.79 | 40 |
| A | scene layout | none | 2340x1080 | 197 | 0.69 | 0.69 | 0.71 | 0.84 | 43 |
| A | scene layout | none | 2340x1080 | 196 | 0.69 | 0.69 | 0.71 | 0.80 | 44 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261226T181647Z (the device's own clock)
    host      20261226T181813Z (this machine's clock)
    commit    15daf8ad
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      none reported, since only a painter draw line names one
    sweeps    1, 25 s per entry
    player    -renderer none -pulse 0 -entries surfaces,typography,layout

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
