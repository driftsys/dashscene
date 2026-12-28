# Unity GPU time — Pixel 5, unknown, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.07 | 1.92 | 3.70 | 5.76 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.92 | 1.91 | 2.00 | 2.17 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.92 | 1.91 | 1.99 | 2.15 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.94 | 1.92 | 2.11 | 3.36 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.93 | 1.91 | 2.01 | 2.17 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.92 | 1.91 | 1.99 | 2.07 | 0 |
| A | scene typography | canvas | 2340x1080 | 207 | 1.85 | 1.57 | 1.63 | 60.59 | 33 |
| A | scene typography | canvas | 2340x1080 | 192 | 1.56 | 1.55 | 1.61 | 1.67 | 48 |
| A | scene typography | canvas | 2340x1080 | 183 | 1.56 | 1.55 | 1.63 | 1.71 | 57 |
| A | scene typography | canvas | 2340x1080 | 186 | 1.56 | 1.55 | 1.63 | 1.65 | 54 |
| A | scene typography | canvas | 2340x1080 | 188 | 1.56 | 1.55 | 1.63 | 1.66 | 52 |
| A | scene typography | canvas | 2340x1080 | 185 | 1.56 | 1.56 | 1.62 | 1.65 | 55 |
| A | scene layout | canvas | 2340x1080 | 204 | 2.17 | 2.12 | 2.17 | 13.91 | 36 |
| A | scene layout | canvas | 2340x1080 | 186 | 2.12 | 2.11 | 2.18 | 2.23 | 54 |
| A | scene layout | canvas | 2340x1080 | 185 | 2.12 | 2.11 | 2.17 | 2.21 | 55 |
| A | scene layout | canvas | 2340x1080 | 196 | 2.12 | 2.11 | 2.17 | 2.21 | 44 |
| A | scene layout | canvas | 2340x1080 | 184 | 2.12 | 2.11 | 2.17 | 2.21 | 56 |
| A | scene layout | canvas | 2340x1080 | 185 | 2.11 | 2.11 | 2.16 | 2.21 | 55 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 204 | 1.33 | 1.11 | 1.16 | 45.18 | 36 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 194 | 1.10 | 1.10 | 1.17 | 1.21 | 46 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 186 | 1.11 | 1.09 | 1.17 | 1.21 | 54 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 182 | 1.11 | 1.10 | 1.18 | 1.20 | 58 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 192 | 1.11 | 1.11 | 1.17 | 1.22 | 48 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 193 | 1.11 | 1.10 | 1.17 | 1.27 | 47 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 210 | 0.70 | 0.66 | 0.74 | 8.13 | 30 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 192 | 0.67 | 0.66 | 0.73 | 0.76 | 48 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 187 | 0.67 | 0.67 | 0.75 | 0.78 | 53 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 188 | 0.66 | 0.65 | 0.75 | 0.78 | 52 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 184 | 0.67 | 0.67 | 0.73 | 0.81 | 56 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 195 | 0.66 | 0.66 | 0.73 | 0.76 | 45 |
| A | layout: the variant shelf | canvas | 2340x1080 | 206 | 0.68 | 0.66 | 0.71 | 6.05 | 34 |
| A | layout: the variant shelf | canvas | 2340x1080 | 185 | 0.66 | 0.65 | 0.72 | 0.77 | 55 |
| A | layout: the variant shelf | canvas | 2340x1080 | 189 | 0.66 | 0.67 | 0.73 | 0.78 | 51 |
| A | layout: the variant shelf | canvas | 2340x1080 | 181 | 0.66 | 0.66 | 0.73 | 0.83 | 59 |
| A | layout: the variant shelf | canvas | 2340x1080 | 189 | 0.66 | 0.66 | 0.72 | 0.74 | 51 |
| A | layout: the variant shelf | canvas | 2340x1080 | 181 | 0.66 | 0.66 | 0.73 | 0.76 | 59 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261228T065558Z (the device's own clock)
    host      20261228T065840Z (this machine's clock)
    commit    unknown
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
