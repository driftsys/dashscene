# Unity GPU time — Pixel 5, b434a096, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.05 | 1.90 | 3.77 | 5.68 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.90 | 1.90 | 1.96 | 2.13 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.90 | 1.90 | 2.02 | 2.17 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.91 | 1.90 | 1.99 | 2.17 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.90 | 1.90 | 1.97 | 2.18 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.90 | 1.90 | 1.96 | 2.00 | 0 |
| A | scene typography | canvas | 2340x1080 | 207 | 1.87 | 1.59 | 1.68 | 58.07 | 33 |
| A | scene typography | canvas | 2340x1080 | 189 | 1.61 | 1.61 | 1.68 | 1.78 | 51 |
| A | scene typography | canvas | 2340x1080 | 178 | 1.61 | 1.60 | 1.68 | 1.73 | 62 |
| A | scene typography | canvas | 2340x1080 | 185 | 1.60 | 1.60 | 1.68 | 1.71 | 55 |
| A | scene typography | canvas | 2340x1080 | 183 | 1.61 | 1.60 | 1.68 | 1.70 | 57 |
| A | scene typography | canvas | 2340x1080 | 179 | 1.61 | 1.60 | 1.68 | 1.71 | 61 |
| A | scene layout | canvas | 2340x1080 | 205 | 2.19 | 2.13 | 2.21 | 15.88 | 35 |
| A | scene layout | canvas | 2340x1080 | 183 | 2.14 | 2.13 | 2.20 | 2.24 | 57 |
| A | scene layout | canvas | 2340x1080 | 184 | 2.14 | 2.13 | 2.20 | 2.24 | 56 |
| A | scene layout | canvas | 2340x1080 | 182 | 2.14 | 2.13 | 2.20 | 2.26 | 58 |
| A | scene layout | canvas | 2340x1080 | 190 | 2.14 | 2.13 | 2.20 | 2.26 | 50 |
| A | scene layout | canvas | 2340x1080 | 183 | 2.14 | 2.13 | 2.20 | 2.25 | 57 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 239 | 1.69 | 1.48 | 1.53 | 50.15 | 1 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.47 | 1.46 | 1.52 | 1.76 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.47 | 1.46 | 1.51 | 1.61 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.47 | 1.46 | 1.51 | 1.55 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.47 | 1.46 | 1.52 | 1.58 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.47 | 1.47 | 1.52 | 1.57 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.70 | 0.66 | 0.70 | 8.69 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.65 | 0.65 | 0.72 | 0.78 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.65 | 0.65 | 0.70 | 0.72 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.65 | 0.65 | 0.70 | 0.79 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.65 | 0.65 | 0.69 | 0.81 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.88 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.68 | 0.65 | 0.69 | 8.14 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.65 | 0.64 | 0.69 | 0.75 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.72 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.65 | 0.64 | 0.69 | 0.75 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.65 | 0.64 | 0.69 | 0.76 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.64 | 0.64 | 0.69 | 0.72 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261229T193444Z (the device's own clock)
    host      20261229T193726Z (this machine's clock)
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
