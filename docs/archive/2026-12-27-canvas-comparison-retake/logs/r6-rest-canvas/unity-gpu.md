# Unity GPU time — Pixel 5, 938c2275, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.28 | 2.12 | 4.00 | 6.09 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.11 | 2.11 | 2.20 | 2.34 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.12 | 2.11 | 2.22 | 2.38 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.12 | 2.10 | 2.20 | 2.33 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.12 | 2.11 | 2.19 | 2.24 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.13 | 2.12 | 2.23 | 2.32 | 0 |
| A | scene typography | canvas | 2340x1080 | 207 | 1.84 | 1.57 | 1.63 | 57.14 | 33 |
| A | scene typography | canvas | 2340x1080 | 190 | 1.56 | 1.56 | 1.62 | 1.66 | 50 |
| A | scene typography | canvas | 2340x1080 | 190 | 1.56 | 1.56 | 1.63 | 1.65 | 50 |
| A | scene typography | canvas | 2340x1080 | 184 | 1.56 | 1.55 | 1.63 | 1.73 | 56 |
| A | scene typography | canvas | 2340x1080 | 191 | 1.55 | 1.55 | 1.63 | 1.70 | 49 |
| A | scene typography | canvas | 2340x1080 | 183 | 1.56 | 1.56 | 1.63 | 1.67 | 57 |
| A | scene layout | canvas | 2340x1080 | 208 | 2.20 | 2.13 | 2.21 | 16.20 | 32 |
| A | scene layout | canvas | 2340x1080 | 178 | 2.13 | 2.12 | 2.18 | 2.22 | 62 |
| A | scene layout | canvas | 2340x1080 | 185 | 2.13 | 2.12 | 2.18 | 2.21 | 55 |
| A | scene layout | canvas | 2340x1080 | 183 | 2.12 | 2.12 | 2.18 | 2.27 | 57 |
| A | scene layout | canvas | 2340x1080 | 186 | 2.13 | 2.13 | 2.18 | 2.23 | 54 |
| A | scene layout | canvas | 2340x1080 | 187 | 2.12 | 2.12 | 2.18 | 2.20 | 53 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 208 | 1.11 | 1.01 | 1.08 | 20.18 | 32 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 188 | 1.01 | 1.01 | 1.08 | 1.14 | 52 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 192 | 1.01 | 1.01 | 1.08 | 1.14 | 48 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 185 | 1.02 | 1.01 | 1.08 | 1.12 | 55 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 189 | 1.02 | 1.01 | 1.08 | 1.10 | 51 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 190 | 1.01 | 1.01 | 1.09 | 1.11 | 50 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 211 | 0.71 | 0.66 | 0.74 | 9.54 | 29 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 191 | 0.67 | 0.67 | 0.74 | 0.77 | 49 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 191 | 0.67 | 0.66 | 0.75 | 0.79 | 49 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 194 | 0.67 | 0.66 | 0.74 | 0.78 | 46 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 190 | 0.66 | 0.66 | 0.73 | 0.76 | 50 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 197 | 0.67 | 0.66 | 0.74 | 0.78 | 43 |
| A | layout: the variant shelf | canvas | 2340x1080 | 203 | 0.70 | 0.66 | 0.73 | 8.81 | 37 |
| A | layout: the variant shelf | canvas | 2340x1080 | 196 | 0.66 | 0.65 | 0.73 | 0.76 | 44 |
| A | layout: the variant shelf | canvas | 2340x1080 | 196 | 0.67 | 0.67 | 0.74 | 0.76 | 44 |
| A | layout: the variant shelf | canvas | 2340x1080 | 191 | 0.67 | 0.67 | 0.73 | 0.76 | 49 |
| A | layout: the variant shelf | canvas | 2340x1080 | 197 | 0.66 | 0.65 | 0.73 | 0.77 | 43 |
| A | layout: the variant shelf | canvas | 2340x1080 | 192 | 0.66 | 0.65 | 0.73 | 0.78 | 48 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261227T085100Z (the device's own clock)
    host      20261227T085345Z (this machine's clock)
    commit    938c2275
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
