# Unity GPU time — Pixel 5, e64fdd0, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.30 | 2.19 | 3.61 | 6.14 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.19 | 2.19 | 2.22 | 2.32 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.19 | 2.19 | 2.22 | 2.49 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.19 | 2.19 | 2.22 | 2.38 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.17 | 2.19 | 2.23 | 2.57 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.17 | 2.19 | 2.22 | 2.45 | 0 |
| A | scene typography | canvas | 2340x1080 | 227 | 1.84 | 1.61 | 1.68 | 52.93 | 13 |
| A | scene typography | canvas | 2340x1080 | 228 | 1.63 | 1.64 | 1.68 | 1.79 | 12 |
| A | scene typography | canvas | 2340x1080 | 229 | 1.64 | 1.64 | 1.68 | 1.78 | 11 |
| A | scene typography | canvas | 2340x1080 | 232 | 1.63 | 1.64 | 1.68 | 1.77 | 8 |
| A | scene typography | canvas | 2340x1080 | 239 | 1.51 | 1.48 | 1.66 | 1.68 | 1 |
| A | scene typography | canvas | 2340x1080 | 230 | 1.64 | 1.64 | 1.69 | 1.80 | 10 |
| A | scene layout | canvas | 2340x1080 | 234 | 2.21 | 2.16 | 2.21 | 15.13 | 6 |
| A | scene layout | canvas | 2340x1080 | 235 | 2.19 | 2.19 | 2.22 | 2.29 | 5 |
| A | scene layout | canvas | 2340x1080 | 238 | 2.18 | 2.18 | 2.22 | 2.28 | 2 |
| A | scene layout | canvas | 2340x1080 | 234 | 2.18 | 2.18 | 2.21 | 2.29 | 6 |
| A | scene layout | canvas | 2340x1080 | 235 | 2.18 | 2.18 | 2.21 | 2.27 | 5 |
| A | scene layout | canvas | 2340x1080 | 233 | 2.18 | 2.18 | 2.22 | 2.28 | 7 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 234 | 1.17 | 1.07 | 1.12 | 24.14 | 6 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 237 | 1.09 | 1.09 | 1.13 | 1.25 | 3 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 232 | 1.09 | 1.09 | 1.14 | 1.27 | 8 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 230 | 1.08 | 1.08 | 1.13 | 1.20 | 10 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 231 | 1.08 | 1.08 | 1.13 | 1.26 | 9 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 224 | 1.08 | 1.08 | 1.12 | 1.20 | 16 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.75 | 0.71 | 0.76 | 10.71 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 232 | 0.73 | 0.73 | 0.77 | 0.82 | 8 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 233 | 0.73 | 0.74 | 0.78 | 0.87 | 7 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 236 | 0.73 | 0.73 | 0.78 | 0.87 | 4 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 229 | 0.73 | 0.73 | 0.77 | 0.84 | 11 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 239 | 0.73 | 0.73 | 0.78 | 0.86 | 1 |
| A | layout: the variant shelf | canvas | 2340x1080 | 238 | 0.60 | 0.57 | 0.75 | 4.79 | 2 |
| A | layout: the variant shelf | canvas | 2340x1080 | 237 | 0.73 | 0.73 | 0.77 | 0.85 | 3 |
| A | layout: the variant shelf | canvas | 2340x1080 | 229 | 0.72 | 0.73 | 0.77 | 0.86 | 11 |
| A | layout: the variant shelf | canvas | 2340x1080 | 239 | 0.73 | 0.73 | 0.78 | 0.85 | 1 |
| A | layout: the variant shelf | canvas | 2340x1080 | 235 | 0.72 | 0.73 | 0.77 | 0.88 | 5 |
| A | layout: the variant shelf | canvas | 2340x1080 | 234 | 0.73 | 0.73 | 0.78 | 0.88 | 6 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240101T165934Z (the device's own clock)
    host      20261223T205755Z (this machine's clock)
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
