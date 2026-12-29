# Unity GPU time — Pixel 5, b434a096, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.05 | 1.91 | 3.74 | 5.96 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.91 | 1.90 | 1.99 | 2.22 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.92 | 1.91 | 2.11 | 2.15 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.91 | 1.90 | 2.00 | 2.17 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.92 | 1.91 | 2.13 | 2.21 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.91 | 1.90 | 1.99 | 2.11 | 0 |
| A | scene typography | canvas | 2340x1080 | 207 | 1.89 | 1.59 | 1.70 | 62.00 | 33 |
| A | scene typography | canvas | 2340x1080 | 184 | 1.61 | 1.61 | 1.69 | 1.71 | 56 |
| A | scene typography | canvas | 2340x1080 | 192 | 1.61 | 1.60 | 1.68 | 1.79 | 48 |
| A | scene typography | canvas | 2340x1080 | 183 | 1.61 | 1.60 | 1.68 | 1.70 | 57 |
| A | scene typography | canvas | 2340x1080 | 180 | 1.61 | 1.60 | 1.68 | 1.71 | 60 |
| A | scene typography | canvas | 2340x1080 | 184 | 1.61 | 1.61 | 1.68 | 1.71 | 56 |
| A | scene layout | canvas | 2340x1080 | 207 | 2.23 | 2.12 | 2.19 | 23.44 | 33 |
| A | scene layout | canvas | 2340x1080 | 189 | 2.13 | 2.12 | 2.19 | 2.23 | 51 |
| A | scene layout | canvas | 2340x1080 | 179 | 2.13 | 2.13 | 2.19 | 2.21 | 61 |
| A | scene layout | canvas | 2340x1080 | 186 | 2.13 | 2.13 | 2.19 | 2.23 | 54 |
| A | scene layout | canvas | 2340x1080 | 185 | 2.13 | 2.13 | 2.19 | 2.23 | 55 |
| A | scene layout | canvas | 2340x1080 | 182 | 2.13 | 2.12 | 2.19 | 2.23 | 58 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 209 | 1.71 | 1.49 | 1.54 | 45.89 | 31 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 186 | 1.49 | 1.48 | 1.54 | 1.57 | 54 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 185 | 1.48 | 1.48 | 1.55 | 1.60 | 55 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 194 | 1.49 | 1.48 | 1.56 | 1.60 | 46 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 185 | 1.49 | 1.48 | 1.55 | 1.57 | 55 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 188 | 1.49 | 1.48 | 1.55 | 1.69 | 52 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 206 | 0.72 | 0.67 | 0.74 | 9.06 | 34 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 194 | 0.67 | 0.67 | 0.74 | 0.77 | 46 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 189 | 0.68 | 0.68 | 0.76 | 0.77 | 51 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 187 | 0.67 | 0.67 | 0.75 | 0.92 | 53 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 176 | 0.67 | 0.67 | 0.74 | 0.79 | 64 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 187 | 0.68 | 0.68 | 0.75 | 0.77 | 53 |
| A | layout: the variant shelf | canvas | 2340x1080 | 206 | 0.70 | 0.67 | 0.74 | 6.51 | 34 |
| A | layout: the variant shelf | canvas | 2340x1080 | 190 | 0.67 | 0.67 | 0.75 | 0.83 | 50 |
| A | layout: the variant shelf | canvas | 2340x1080 | 199 | 0.67 | 0.67 | 0.75 | 0.80 | 41 |
| A | layout: the variant shelf | canvas | 2340x1080 | 184 | 0.67 | 0.68 | 0.74 | 0.82 | 56 |
| A | layout: the variant shelf | canvas | 2340x1080 | 192 | 0.67 | 0.66 | 0.74 | 0.86 | 48 |
| A | layout: the variant shelf | canvas | 2340x1080 | 194 | 0.66 | 0.66 | 0.73 | 0.82 | 46 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261229T193154Z (the device's own clock)
    host      20261229T193437Z (this machine's clock)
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
