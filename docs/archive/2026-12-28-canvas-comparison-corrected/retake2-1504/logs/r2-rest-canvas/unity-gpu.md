# Unity GPU time — Pixel 5, cfff3303, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.03 | 1.91 | 3.35 | 5.71 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.92 | 1.91 | 2.01 | 2.18 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.93 | 1.92 | 2.07 | 2.17 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.92 | 1.91 | 2.00 | 2.28 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.92 | 1.91 | 1.99 | 2.18 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.93 | 1.91 | 2.01 | 2.17 | 0 |
| A | scene typography | canvas | 2340x1080 | 216 | 1.80 | 1.58 | 1.64 | 49.50 | 24 |
| A | scene typography | canvas | 2340x1080 | 188 | 1.57 | 1.56 | 1.63 | 1.66 | 52 |
| A | scene typography | canvas | 2340x1080 | 195 | 1.56 | 1.56 | 1.64 | 1.74 | 45 |
| A | scene typography | canvas | 2340x1080 | 184 | 1.56 | 1.56 | 1.63 | 1.65 | 56 |
| A | scene typography | canvas | 2340x1080 | 188 | 1.56 | 1.56 | 1.63 | 1.68 | 52 |
| A | scene typography | canvas | 2340x1080 | 200 | 1.56 | 1.56 | 1.64 | 1.72 | 40 |
| A | scene layout | canvas | 2340x1080 | 240 | 2.16 | 2.12 | 2.17 | 14.20 | 0 |
| A | scene layout | canvas | 2340x1080 | 240 | 2.11 | 2.11 | 2.16 | 2.21 | 0 |
| A | scene layout | canvas | 2340x1080 | 240 | 2.11 | 2.10 | 2.16 | 2.22 | 0 |
| A | scene layout | canvas | 2340x1080 | 240 | 2.11 | 2.11 | 2.17 | 2.28 | 0 |
| A | scene layout | canvas | 2340x1080 | 240 | 2.11 | 2.11 | 2.15 | 2.19 | 0 |
| A | scene layout | canvas | 2340x1080 | 240 | 2.11 | 2.11 | 2.17 | 2.23 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.27 | 1.10 | 1.15 | 37.76 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.10 | 1.09 | 1.15 | 1.23 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.10 | 1.10 | 1.16 | 1.22 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.10 | 1.09 | 1.14 | 1.21 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.10 | 1.09 | 1.18 | 1.23 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 240 | 1.10 | 1.09 | 1.15 | 1.23 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.68 | 0.65 | 0.71 | 6.67 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.73 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.65 | 0.64 | 0.69 | 0.75 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.77 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.64 | 0.64 | 0.69 | 0.75 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 240 | 0.65 | 0.64 | 0.69 | 0.80 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.68 | 0.65 | 0.70 | 8.32 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.64 | 0.64 | 0.69 | 0.71 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.77 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.75 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.65 | 0.64 | 0.71 | 0.75 | 0 |
| A | layout: the variant shelf | canvas | 2340x1080 | 240 | 0.64 | 0.64 | 0.69 | 0.75 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261227T235148Z (the device's own clock)
    host      20261227T235429Z (this machine's clock)
    commit    cfff3303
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
