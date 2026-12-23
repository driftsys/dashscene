# Unity GPU time — Pixel 5, e64fdd0, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.28 | 2.17 | 3.56 | 5.86 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.17 | 2.18 | 2.21 | 2.29 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.16 | 2.17 | 2.21 | 2.28 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.16 | 2.18 | 2.21 | 2.36 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.16 | 2.17 | 2.21 | 2.43 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.17 | 2.18 | 2.22 | 2.38 | 0 |
| A | scene typography | canvas | 2340x1080 | 223 | 1.90 | 1.65 | 1.73 | 61.89 | 17 |
| A | scene typography | canvas | 2340x1080 | 201 | 1.67 | 1.67 | 1.72 | 1.80 | 39 |
| A | scene typography | canvas | 2340x1080 | 211 | 1.66 | 1.67 | 1.71 | 1.80 | 29 |
| A | scene typography | canvas | 2340x1080 | 206 | 1.66 | 1.67 | 1.71 | 1.77 | 34 |
| A | scene typography | canvas | 2340x1080 | 207 | 1.66 | 1.67 | 1.72 | 1.84 | 33 |
| A | scene typography | canvas | 2340x1080 | 215 | 1.66 | 1.67 | 1.72 | 1.78 | 25 |
| A | scene layout | canvas | 2340x1080 | 230 | 2.22 | 2.17 | 2.22 | 17.04 | 10 |
| A | scene layout | canvas | 2340x1080 | 225 | 2.18 | 2.18 | 2.23 | 2.34 | 15 |
| A | scene layout | canvas | 2340x1080 | 226 | 2.18 | 2.19 | 2.22 | 2.32 | 14 |
| A | scene layout | canvas | 2340x1080 | 225 | 2.19 | 2.19 | 2.23 | 2.29 | 15 |
| A | scene layout | canvas | 2340x1080 | 229 | 2.18 | 2.19 | 2.23 | 2.27 | 11 |
| A | scene layout | canvas | 2340x1080 | 232 | 2.19 | 2.19 | 2.23 | 2.32 | 8 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 234 | 1.21 | 1.07 | 1.13 | 34.04 | 6 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 235 | 1.08 | 1.08 | 1.13 | 1.23 | 5 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 235 | 1.08 | 1.08 | 1.13 | 1.19 | 5 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 232 | 1.08 | 1.09 | 1.13 | 1.20 | 8 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 231 | 1.08 | 1.09 | 1.13 | 1.37 | 9 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 233 | 1.09 | 1.09 | 1.14 | 1.29 | 7 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.75 | 0.71 | 0.76 | 10.69 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 238 | 0.67 | 0.71 | 0.76 | 0.81 | 2 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 239 | 0.66 | 0.71 | 0.76 | 0.87 | 1 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 236 | 0.72 | 0.73 | 0.77 | 0.85 | 4 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 236 | 0.73 | 0.73 | 0.77 | 0.87 | 4 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 236 | 0.72 | 0.72 | 0.76 | 0.87 | 4 |
| A | layout: the variant shelf | canvas | 2340x1080 | 237 | 0.74 | 0.71 | 0.76 | 9.81 | 3 |
| A | layout: the variant shelf | canvas | 2340x1080 | 233 | 0.72 | 0.73 | 0.77 | 0.86 | 7 |
| A | layout: the variant shelf | canvas | 2340x1080 | 235 | 0.72 | 0.72 | 0.77 | 0.99 | 5 |
| A | layout: the variant shelf | canvas | 2340x1080 | 239 | 0.72 | 0.72 | 0.76 | 0.84 | 1 |
| A | layout: the variant shelf | canvas | 2340x1080 | 238 | 0.72 | 0.72 | 0.76 | 0.85 | 2 |
| A | layout: the variant shelf | canvas | 2340x1080 | 238 | 0.73 | 0.72 | 0.77 | 0.87 | 2 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240101T163148Z (the device's own clock)
    host      20261223T203009Z (this machine's clock)
    commit    e64fdd0
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      none reported, since only a painter draw line names one
    sweeps    1, 25 s per entry
    player    -renderer canvas -pulse 0.5

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
