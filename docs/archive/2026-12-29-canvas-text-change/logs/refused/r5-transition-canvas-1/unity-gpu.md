# Unity GPU time — Pixel 5, b434a096, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.18 | 2.02 | 3.99 | 5.63 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.07 | 2.05 | 2.20 | 2.45 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.06 | 2.04 | 2.19 | 2.46 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.06 | 2.03 | 2.19 | 2.39 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.05 | 2.05 | 2.19 | 2.36 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.04 | 2.04 | 2.18 | 2.31 | 0 |
| A | scene typography | canvas | 2340x1080 | 215 | 1.87 | 1.64 | 1.69 | 52.90 | 25 |
| A | scene typography | canvas | 2340x1080 | 199 | 1.65 | 1.65 | 1.69 | 1.83 | 41 |
| A | scene typography | canvas | 2340x1080 | 198 | 1.65 | 1.66 | 1.70 | 1.88 | 42 |
| A | scene typography | canvas | 2340x1080 | 205 | 1.65 | 1.65 | 1.69 | 1.76 | 35 |
| A | scene typography | canvas | 2340x1080 | 202 | 1.65 | 1.65 | 1.70 | 1.75 | 38 |
| A | scene typography | canvas | 2340x1080 | 197 | 1.64 | 1.65 | 1.69 | 1.78 | 43 |
| A | scene layout | canvas | 2340x1080 | 214 | 2.22 | 2.16 | 2.23 | 16.87 | 26 |
| A | scene layout | canvas | 2340x1080 | 211 | 2.19 | 2.19 | 2.24 | 2.50 | 29 |
| A | scene layout | canvas | 2340x1080 | 205 | 2.19 | 2.19 | 2.23 | 2.38 | 35 |
| A | scene layout | canvas | 2340x1080 | 211 | 2.18 | 2.19 | 2.24 | 2.40 | 29 |
| A | scene layout | canvas | 2340x1080 | 208 | 2.18 | 2.19 | 2.23 | 2.39 | 32 |
| A | scene layout | canvas | 2340x1080 | 213 | 2.18 | 2.19 | 2.23 | 2.29 | 27 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 239 | 1.71 | 1.52 | 1.60 | 42.59 | 1 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.55 | 1.55 | 1.62 | 1.67 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.55 | 1.54 | 1.61 | 1.69 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.54 | 1.54 | 1.61 | 1.67 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.55 | 1.54 | 1.61 | 1.69 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.55 | 1.55 | 1.61 | 1.67 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.74 | 0.68 | 0.77 | 9.18 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.71 | 0.71 | 0.77 | 0.86 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.71 | 0.70 | 0.77 | 0.92 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.71 | 0.71 | 0.77 | 0.86 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.71 | 0.71 | 0.78 | 0.85 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.71 | 0.71 | 0.78 | 0.92 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.71 | 0.67 | 0.76 | 7.09 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.71 | 0.71 | 0.76 | 0.84 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.71 | 0.71 | 0.76 | 0.88 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.70 | 0.70 | 0.77 | 0.82 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.71 | 0.71 | 0.76 | 0.84 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.71 | 0.71 | 0.76 | 0.81 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261229T194558Z (the device's own clock)
    host      20261229T194839Z (this machine's clock)
    commit    b434a096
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
