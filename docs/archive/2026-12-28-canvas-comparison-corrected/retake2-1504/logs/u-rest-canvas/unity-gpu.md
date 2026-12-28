# Unity GPU time — Pixel 5, cfff3303, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.05 | 1.92 | 3.50 | 5.78 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.93 | 1.92 | 2.00 | 2.15 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.93 | 1.91 | 2.01 | 2.05 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.93 | 1.92 | 2.02 | 2.15 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.93 | 1.91 | 1.99 | 2.06 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.93 | 1.92 | 2.00 | 2.07 | 0 |
| A | scene typography | canvas | 2340x1080 | 203 | 1.82 | 1.57 | 1.64 | 52.05 | 37 |
| A | scene typography | canvas | 2340x1080 | 193 | 1.56 | 1.56 | 1.63 | 1.66 | 47 |
| A | scene typography | canvas | 2340x1080 | 191 | 1.57 | 1.56 | 1.63 | 1.66 | 49 |
| A | scene typography | canvas | 2340x1080 | 182 | 1.57 | 1.56 | 1.63 | 1.67 | 58 |
| A | scene typography | canvas | 2340x1080 | 187 | 1.56 | 1.55 | 1.62 | 1.65 | 53 |
| A | scene typography | canvas | 2340x1080 | 181 | 1.57 | 1.56 | 1.64 | 1.68 | 59 |
| A | scene layout | canvas | 2340x1080 | 202 | 2.17 | 2.12 | 2.18 | 13.63 | 38 |
| A | scene layout | canvas | 2340x1080 | 182 | 2.13 | 2.12 | 2.18 | 2.21 | 58 |
| A | scene layout | canvas | 2340x1080 | 185 | 2.12 | 2.11 | 2.17 | 2.20 | 55 |
| A | scene layout | canvas | 2340x1080 | 179 | 2.12 | 2.12 | 2.17 | 2.22 | 61 |
| A | scene layout | canvas | 2340x1080 | 174 | 2.12 | 2.11 | 2.17 | 2.24 | 66 |
| A | scene layout | canvas | 2340x1080 | 180 | 2.12 | 2.11 | 2.18 | 2.21 | 60 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 207 | 1.33 | 1.11 | 1.18 | 44.04 | 33 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 191 | 1.11 | 1.11 | 1.18 | 1.22 | 49 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 191 | 1.12 | 1.11 | 1.18 | 1.23 | 49 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 199 | 1.11 | 1.11 | 1.17 | 1.22 | 41 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 185 | 1.11 | 1.11 | 1.18 | 1.24 | 55 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 189 | 1.11 | 1.11 | 1.19 | 1.23 | 51 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 205 | 0.70 | 0.66 | 0.72 | 7.02 | 35 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 185 | 0.67 | 0.67 | 0.75 | 0.78 | 55 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 186 | 0.67 | 0.67 | 0.74 | 0.79 | 54 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 181 | 0.67 | 0.67 | 0.75 | 0.78 | 59 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 184 | 0.67 | 0.67 | 0.74 | 0.90 | 56 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 189 | 0.67 | 0.67 | 0.75 | 0.83 | 51 |
| A | layout: the variant shelf | canvas | 2340x1080 | 204 | 0.69 | 0.66 | 0.73 | 6.57 | 36 |
| A | layout: the variant shelf | canvas | 2340x1080 | 188 | 0.67 | 0.67 | 0.74 | 0.82 | 52 |
| A | layout: the variant shelf | canvas | 2340x1080 | 182 | 0.67 | 0.67 | 0.75 | 0.78 | 58 |
| A | layout: the variant shelf | canvas | 2340x1080 | 179 | 0.67 | 0.67 | 0.75 | 0.79 | 61 |
| A | layout: the variant shelf | canvas | 2340x1080 | 186 | 0.67 | 0.68 | 0.74 | 0.77 | 54 |
| A | layout: the variant shelf | canvas | 2340x1080 | 185 | 0.66 | 0.65 | 0.74 | 0.78 | 55 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261227T230920Z (the device's own clock)
    host      20261227T231202Z (this machine's clock)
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
