# Unity GPU time — Pixel 5, cfff3303, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.17 | 2.06 | 3.56 | 5.63 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.05 | 2.02 | 2.17 | 2.41 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.04 | 2.02 | 2.19 | 2.25 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.05 | 2.04 | 2.18 | 2.40 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.04 | 2.03 | 2.17 | 2.45 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.06 | 2.05 | 2.19 | 2.29 | 0 |
| A | scene typography | canvas | 2340x1080 | 219 | 1.90 | 1.64 | 1.70 | 62.07 | 21 |
| A | scene typography | canvas | 2340x1080 | 206 | 1.63 | 1.65 | 1.69 | 1.74 | 34 |
| A | scene typography | canvas | 2340x1080 | 202 | 1.64 | 1.65 | 1.68 | 1.74 | 38 |
| A | scene typography | canvas | 2340x1080 | 195 | 1.64 | 1.65 | 1.69 | 1.74 | 45 |
| A | scene typography | canvas | 2340x1080 | 205 | 1.64 | 1.64 | 1.69 | 1.76 | 35 |
| A | scene typography | canvas | 2340x1080 | 197 | 1.62 | 1.64 | 1.68 | 1.74 | 43 |
| A | scene layout | canvas | 2340x1080 | 215 | 2.23 | 2.17 | 2.22 | 17.31 | 25 |
| A | scene layout | canvas | 2340x1080 | 198 | 2.19 | 2.19 | 2.24 | 2.45 | 42 |
| A | scene layout | canvas | 2340x1080 | 200 | 2.18 | 2.19 | 2.23 | 2.31 | 40 |
| A | scene layout | canvas | 2340x1080 | 198 | 2.18 | 2.18 | 2.23 | 2.35 | 42 |
| A | scene layout | canvas | 2340x1080 | 192 | 2.18 | 2.18 | 2.24 | 2.39 | 48 |
| A | scene layout | canvas | 2340x1080 | 199 | 2.18 | 2.19 | 2.23 | 2.47 | 41 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.32 | 1.15 | 1.22 | 37.82 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.17 | 1.16 | 1.22 | 1.29 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.16 | 1.15 | 1.23 | 1.32 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.17 | 1.16 | 1.24 | 1.32 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.17 | 1.17 | 1.22 | 1.30 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.17 | 1.16 | 1.23 | 1.30 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.73 | 0.69 | 0.74 | 8.95 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.70 | 0.70 | 0.74 | 0.83 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.70 | 0.71 | 0.74 | 0.81 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.71 | 0.71 | 0.77 | 0.85 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.71 | 0.71 | 0.76 | 0.83 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.70 | 0.71 | 0.74 | 0.83 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.72 | 0.69 | 0.74 | 10.02 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.70 | 0.70 | 0.75 | 0.86 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.70 | 0.70 | 0.75 | 0.91 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.71 | 0.70 | 0.78 | 1.27 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.70 | 0.70 | 0.75 | 0.89 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.70 | 0.71 | 0.75 | 0.85 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261228T002306Z (the device's own clock)
    host      20261228T002548Z (this machine's clock)
    commit    cfff3303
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
