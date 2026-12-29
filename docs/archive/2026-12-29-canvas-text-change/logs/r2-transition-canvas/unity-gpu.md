# Unity GPU time — Pixel 5, b434a096, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.04 | 1.91 | 3.38 | 8.00 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.90 | 1.90 | 1.97 | 2.09 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.90 | 1.90 | 1.97 | 2.09 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.91 | 1.90 | 1.98 | 2.15 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.91 | 1.90 | 1.98 | 2.21 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.90 | 1.90 | 1.95 | 2.02 | 0 |
| A | scene typography | canvas | 2340x1080 | 206 | 1.85 | 1.59 | 1.68 | 52.08 | 34 |
| A | scene typography | canvas | 2340x1080 | 189 | 1.61 | 1.61 | 1.68 | 1.69 | 51 |
| A | scene typography | canvas | 2340x1080 | 187 | 1.61 | 1.60 | 1.68 | 1.72 | 53 |
| A | scene typography | canvas | 2340x1080 | 186 | 1.61 | 1.60 | 1.68 | 1.71 | 54 |
| A | scene typography | canvas | 2340x1080 | 192 | 1.61 | 1.61 | 1.68 | 1.71 | 48 |
| A | scene typography | canvas | 2340x1080 | 189 | 1.61 | 1.60 | 1.69 | 1.70 | 51 |
| A | scene layout | canvas | 2340x1080 | 203 | 2.21 | 2.13 | 2.19 | 19.03 | 37 |
| A | scene layout | canvas | 2340x1080 | 182 | 2.14 | 2.13 | 2.19 | 2.23 | 58 |
| A | scene layout | canvas | 2340x1080 | 176 | 2.14 | 2.14 | 2.20 | 2.25 | 64 |
| A | scene layout | canvas | 2340x1080 | 185 | 2.14 | 2.14 | 2.19 | 2.22 | 55 |
| A | scene layout | canvas | 2340x1080 | 176 | 2.14 | 2.13 | 2.19 | 2.22 | 64 |
| A | scene layout | canvas | 2340x1080 | 184 | 2.14 | 2.13 | 2.20 | 2.22 | 56 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 239 | 1.71 | 1.48 | 1.52 | 56.11 | 1 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.47 | 1.47 | 1.52 | 1.54 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.47 | 1.47 | 1.52 | 1.55 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.47 | 1.47 | 1.52 | 1.56 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.47 | 1.47 | 1.51 | 1.60 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.48 | 1.47 | 1.58 | 1.68 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.70 | 0.66 | 0.70 | 8.04 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.65 | 0.65 | 0.70 | 0.80 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.65 | 0.65 | 0.70 | 0.87 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.65 | 0.65 | 0.71 | 0.78 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.65 | 0.65 | 0.70 | 0.74 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.65 | 0.65 | 0.70 | 0.76 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.69 | 0.65 | 0.70 | 8.11 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.75 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.77 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.80 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.90 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.82 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261229T192313Z (the device's own clock)
    host      20261229T192559Z (this machine's clock)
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
