# Unity GPU time — Pixel 5, 938c2275, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.21 | 2.08 | 3.88 | 6.25 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.09 | 2.09 | 2.15 | 2.32 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.08 | 2.09 | 2.15 | 2.23 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.09 | 2.09 | 2.16 | 2.38 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.09 | 2.09 | 2.16 | 2.25 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.08 | 2.08 | 2.15 | 2.22 | 0 |
| A | scene typography | canvas | 2340x1080 | 208 | 1.86 | 1.59 | 1.68 | 56.95 | 32 |
| A | scene typography | canvas | 2340x1080 | 187 | 1.60 | 1.59 | 1.68 | 1.74 | 53 |
| A | scene typography | canvas | 2340x1080 | 189 | 1.60 | 1.60 | 1.68 | 1.73 | 51 |
| A | scene typography | canvas | 2340x1080 | 196 | 1.61 | 1.61 | 1.68 | 1.72 | 44 |
| A | scene typography | canvas | 2340x1080 | 193 | 1.61 | 1.60 | 1.68 | 1.73 | 47 |
| A | scene typography | canvas | 2340x1080 | 182 | 1.61 | 1.61 | 1.68 | 1.72 | 58 |
| A | scene layout | canvas | 2340x1080 | 204 | 2.19 | 2.13 | 2.19 | 15.50 | 36 |
| A | scene layout | canvas | 2340x1080 | 178 | 2.14 | 2.14 | 2.20 | 2.22 | 62 |
| A | scene layout | canvas | 2340x1080 | 179 | 2.14 | 2.13 | 2.20 | 2.29 | 61 |
| A | scene layout | canvas | 2340x1080 | 179 | 2.14 | 2.14 | 2.20 | 2.23 | 61 |
| A | scene layout | canvas | 2340x1080 | 184 | 2.14 | 2.13 | 2.19 | 2.21 | 56 |
| A | scene layout | canvas | 2340x1080 | 182 | 2.14 | 2.13 | 2.19 | 2.22 | 58 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 204 | 1.14 | 1.02 | 1.08 | 24.29 | 36 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 185 | 1.02 | 1.01 | 1.09 | 1.13 | 55 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 181 | 1.02 | 1.01 | 1.08 | 1.12 | 59 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 182 | 1.02 | 1.02 | 1.08 | 1.17 | 58 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 184 | 1.01 | 1.01 | 1.07 | 1.10 | 56 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 189 | 1.01 | 1.01 | 1.07 | 1.09 | 51 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 203 | 0.70 | 0.67 | 0.74 | 6.96 | 37 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 188 | 0.67 | 0.67 | 0.73 | 0.89 | 52 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 185 | 0.67 | 0.67 | 0.74 | 0.77 | 55 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 186 | 0.67 | 0.67 | 0.74 | 0.79 | 54 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 189 | 0.67 | 0.67 | 0.73 | 0.77 | 51 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 183 | 0.67 | 0.67 | 0.74 | 0.92 | 57 |
| A | layout: the variant shelf | canvas | 2340x1080 | 209 | 0.70 | 0.66 | 0.73 | 11.50 | 31 |
| A | layout: the variant shelf | canvas | 2340x1080 | 182 | 0.67 | 0.67 | 0.73 | 0.75 | 58 |
| A | layout: the variant shelf | canvas | 2340x1080 | 194 | 0.68 | 0.67 | 0.74 | 0.79 | 46 |
| A | layout: the variant shelf | canvas | 2340x1080 | 188 | 0.67 | 0.67 | 0.74 | 0.77 | 52 |
| A | layout: the variant shelf | canvas | 2340x1080 | 186 | 0.67 | 0.67 | 0.73 | 0.76 | 54 |
| A | layout: the variant shelf | canvas | 2340x1080 | 192 | 0.67 | 0.67 | 0.74 | 0.81 | 48 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261227T080102Z (the device's own clock)
    host      20261227T080346Z (this machine's clock)
    commit    938c2275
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
