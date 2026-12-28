# Unity GPU time — Pixel 5, cfff3303, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.05 | 1.92 | 3.36 | 5.48 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.92 | 1.91 | 2.00 | 2.17 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.92 | 1.91 | 2.00 | 2.21 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.93 | 1.92 | 2.02 | 2.17 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.93 | 1.91 | 2.02 | 2.15 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.93 | 1.91 | 2.00 | 2.08 | 0 |
| A | scene typography | canvas | 2340x1080 | 203 | 1.82 | 1.57 | 1.64 | 51.92 | 37 |
| A | scene typography | canvas | 2340x1080 | 191 | 1.57 | 1.56 | 1.63 | 1.66 | 49 |
| A | scene typography | canvas | 2340x1080 | 188 | 1.57 | 1.56 | 1.63 | 1.78 | 52 |
| A | scene typography | canvas | 2340x1080 | 186 | 1.56 | 1.55 | 1.62 | 1.67 | 54 |
| A | scene typography | canvas | 2340x1080 | 189 | 1.56 | 1.55 | 1.62 | 1.63 | 51 |
| A | scene typography | canvas | 2340x1080 | 178 | 1.57 | 1.56 | 1.63 | 1.68 | 62 |
| A | scene layout | canvas | 2340x1080 | 204 | 2.19 | 2.12 | 2.16 | 18.19 | 36 |
| A | scene layout | canvas | 2340x1080 | 177 | 2.12 | 2.11 | 2.17 | 2.23 | 63 |
| A | scene layout | canvas | 2340x1080 | 185 | 2.12 | 2.12 | 2.18 | 2.20 | 55 |
| A | scene layout | canvas | 2340x1080 | 176 | 2.12 | 2.11 | 2.17 | 2.21 | 64 |
| A | scene layout | canvas | 2340x1080 | 183 | 2.12 | 2.11 | 2.17 | 2.20 | 57 |
| A | scene layout | canvas | 2340x1080 | 183 | 2.12 | 2.12 | 2.17 | 2.21 | 57 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 204 | 1.34 | 1.11 | 1.18 | 46.10 | 36 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 190 | 1.11 | 1.11 | 1.17 | 1.20 | 50 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 188 | 1.11 | 1.10 | 1.18 | 1.24 | 52 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 188 | 1.12 | 1.12 | 1.18 | 1.23 | 52 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 188 | 1.12 | 1.11 | 1.18 | 1.21 | 52 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 187 | 1.11 | 1.11 | 1.18 | 1.20 | 53 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 211 | 0.71 | 0.66 | 0.76 | 8.47 | 29 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 181 | 0.67 | 0.67 | 0.75 | 0.81 | 59 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 185 | 0.67 | 0.66 | 0.75 | 0.80 | 55 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 184 | 0.67 | 0.67 | 0.74 | 0.83 | 56 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 188 | 0.67 | 0.67 | 0.74 | 0.80 | 52 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 184 | 0.67 | 0.67 | 0.74 | 0.85 | 56 |
| A | layout: the variant shelf | canvas | 2340x1080 | 211 | 0.71 | 0.66 | 0.72 | 10.30 | 29 |
| A | layout: the variant shelf | canvas | 2340x1080 | 183 | 0.67 | 0.67 | 0.74 | 0.79 | 57 |
| A | layout: the variant shelf | canvas | 2340x1080 | 184 | 0.67 | 0.66 | 0.73 | 0.78 | 56 |
| A | layout: the variant shelf | canvas | 2340x1080 | 191 | 0.66 | 0.66 | 0.73 | 0.79 | 49 |
| A | layout: the variant shelf | canvas | 2340x1080 | 185 | 0.67 | 0.67 | 0.75 | 0.78 | 55 |
| A | layout: the variant shelf | canvas | 2340x1080 | 198 | 0.67 | 0.66 | 0.72 | 0.78 | 42 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261228T011420Z (the device's own clock)
    host      20261228T011701Z (this machine's clock)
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
