# Unity GPU time — Pixel 5, e64fdd0, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.21 | 2.01 | 3.92 | 6.28 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.14 | 2.18 | 2.23 | 2.36 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.18 | 2.19 | 2.23 | 2.34 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.19 | 2.19 | 2.24 | 2.37 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.18 | 2.19 | 2.22 | 2.31 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.19 | 2.19 | 2.23 | 2.34 | 0 |
| A | scene typography | canvas | 2340x1080 | 237 | 1.85 | 1.62 | 1.68 | 58.13 | 3 |
| A | scene typography | canvas | 2340x1080 | 227 | 1.63 | 1.63 | 1.67 | 1.74 | 13 |
| A | scene typography | canvas | 2340x1080 | 234 | 1.63 | 1.64 | 1.68 | 1.76 | 6 |
| A | scene typography | canvas | 2340x1080 | 235 | 1.63 | 1.63 | 1.68 | 1.77 | 5 |
| A | scene typography | canvas | 2340x1080 | 233 | 1.63 | 1.64 | 1.68 | 1.79 | 7 |
| A | scene typography | canvas | 2340x1080 | 231 | 1.63 | 1.64 | 1.68 | 1.78 | 9 |
| A | scene layout | canvas | 2340x1080 | 237 | 2.22 | 2.16 | 2.21 | 18.05 | 3 |
| A | scene layout | canvas | 2340x1080 | 232 | 2.17 | 2.18 | 2.21 | 2.27 | 8 |
| A | scene layout | canvas | 2340x1080 | 234 | 2.17 | 2.17 | 2.21 | 2.27 | 6 |
| A | scene layout | canvas | 2340x1080 | 231 | 2.17 | 2.18 | 2.21 | 2.27 | 9 |
| A | scene layout | canvas | 2340x1080 | 239 | 2.18 | 2.17 | 2.22 | 2.26 | 1 |
| A | scene layout | canvas | 2340x1080 | 239 | 2.18 | 2.18 | 2.21 | 2.29 | 1 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 239 | 1.20 | 1.07 | 1.12 | 30.23 | 1 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.08 | 1.09 | 1.13 | 1.23 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.09 | 1.09 | 1.12 | 1.20 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.09 | 1.09 | 1.13 | 1.21 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.08 | 1.09 | 1.12 | 1.22 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.08 | 1.09 | 1.12 | 1.22 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.74 | 0.73 | 0.79 | 6.58 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.74 | 0.74 | 0.78 | 0.85 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.74 | 0.75 | 0.79 | 0.85 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.74 | 0.75 | 0.78 | 0.88 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.74 | 0.75 | 0.78 | 0.84 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.75 | 0.75 | 0.78 | 0.87 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.75 | 0.73 | 0.77 | 8.02 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.73 | 0.74 | 0.78 | 0.84 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.74 | 0.75 | 0.77 | 0.81 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.75 | 0.75 | 0.78 | 0.89 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.75 | 0.75 | 0.78 | 0.86 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.75 | 0.75 | 0.78 | 0.91 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240101T161215Z (the device's own clock)
    host      20261223T201035Z (this machine's clock)
    commit    e64fdd0
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      none reported, since only a painter draw line names one
    sweeps    1, 25 s per entry
    player    -renderer canvas -pulse 0

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
