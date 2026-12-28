# Unity GPU time — Pixel 5, unknown, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.05 | 1.91 | 3.54 | 5.65 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.92 | 1.91 | 1.99 | 2.20 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.93 | 1.91 | 2.01 | 2.15 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.93 | 1.92 | 2.01 | 2.14 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.92 | 1.91 | 1.99 | 2.07 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.93 | 1.92 | 2.01 | 2.05 | 0 |
| A | scene typography | canvas | 2340x1080 | 210 | 1.79 | 1.57 | 1.63 | 49.66 | 30 |
| A | scene typography | canvas | 2340x1080 | 181 | 1.56 | 1.56 | 1.63 | 1.67 | 59 |
| A | scene typography | canvas | 2340x1080 | 186 | 1.56 | 1.55 | 1.62 | 1.67 | 54 |
| A | scene typography | canvas | 2340x1080 | 182 | 1.56 | 1.55 | 1.62 | 1.65 | 58 |
| A | scene typography | canvas | 2340x1080 | 189 | 1.56 | 1.55 | 1.62 | 1.65 | 51 |
| A | scene typography | canvas | 2340x1080 | 176 | 1.56 | 1.55 | 1.63 | 1.67 | 64 |
| A | scene layout | canvas | 2340x1080 | 210 | 2.20 | 2.12 | 2.17 | 20.29 | 30 |
| A | scene layout | canvas | 2340x1080 | 186 | 2.12 | 2.12 | 2.18 | 2.21 | 54 |
| A | scene layout | canvas | 2340x1080 | 177 | 2.12 | 2.11 | 2.17 | 2.23 | 63 |
| A | scene layout | canvas | 2340x1080 | 179 | 2.12 | 2.11 | 2.17 | 2.22 | 61 |
| A | scene layout | canvas | 2340x1080 | 189 | 2.12 | 2.11 | 2.17 | 2.21 | 51 |
| A | scene layout | canvas | 2340x1080 | 181 | 2.11 | 2.11 | 2.17 | 2.22 | 59 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 207 | 1.12 | 1.11 | 1.17 | 2.19 | 33 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 192 | 1.11 | 1.11 | 1.17 | 1.21 | 48 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 191 | 1.11 | 1.10 | 1.17 | 1.25 | 49 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 191 | 1.11 | 1.11 | 1.18 | 1.19 | 49 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 185 | 1.11 | 1.11 | 1.18 | 1.19 | 55 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 184 | 1.11 | 1.11 | 1.17 | 1.20 | 56 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 213 | 0.71 | 0.66 | 0.75 | 10.42 | 27 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 204 | 0.66 | 0.65 | 0.72 | 0.77 | 36 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 192 | 0.66 | 0.66 | 0.73 | 0.82 | 48 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 185 | 0.66 | 0.66 | 0.73 | 0.76 | 55 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 189 | 0.67 | 0.66 | 0.75 | 0.79 | 51 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 194 | 0.66 | 0.66 | 0.73 | 0.77 | 46 |
| A | layout: the variant shelf | canvas | 2340x1080 | 214 | 0.69 | 0.66 | 0.74 | 7.27 | 26 |
| A | layout: the variant shelf | canvas | 2340x1080 | 186 | 0.67 | 0.67 | 0.74 | 0.75 | 54 |
| A | layout: the variant shelf | canvas | 2340x1080 | 177 | 0.67 | 0.67 | 0.73 | 0.75 | 63 |
| A | layout: the variant shelf | canvas | 2340x1080 | 188 | 0.66 | 0.66 | 0.73 | 0.76 | 52 |
| A | layout: the variant shelf | canvas | 2340x1080 | 187 | 0.66 | 0.65 | 0.74 | 0.77 | 53 |
| A | layout: the variant shelf | canvas | 2340x1080 | 188 | 0.66 | 0.66 | 0.74 | 0.77 | 52 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261228T074658Z (the device's own clock)
    host      20261228T074940Z (this machine's clock)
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
