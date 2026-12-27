# Unity GPU time — Pixel 5, 938c2275, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.23 | 2.10 | 3.88 | 6.18 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.11 | 2.10 | 2.19 | 2.31 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.10 | 2.10 | 2.18 | 2.26 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.11 | 2.10 | 2.19 | 2.28 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.11 | 2.10 | 2.20 | 2.36 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.11 | 2.10 | 2.19 | 2.28 | 0 |
| A | scene typography | canvas | 2340x1080 | 210 | 1.82 | 1.57 | 1.63 | 54.11 | 30 |
| A | scene typography | canvas | 2340x1080 | 197 | 1.57 | 1.56 | 1.64 | 1.71 | 43 |
| A | scene typography | canvas | 2340x1080 | 191 | 1.56 | 1.56 | 1.63 | 1.65 | 49 |
| A | scene typography | canvas | 2340x1080 | 200 | 1.56 | 1.56 | 1.63 | 1.68 | 40 |
| A | scene typography | canvas | 2340x1080 | 197 | 1.57 | 1.56 | 1.64 | 1.69 | 43 |
| A | scene typography | canvas | 2340x1080 | 195 | 1.57 | 1.56 | 1.63 | 1.73 | 45 |
| A | scene layout | canvas | 2340x1080 | 203 | 2.21 | 2.13 | 2.17 | 20.26 | 37 |
| A | scene layout | canvas | 2340x1080 | 191 | 2.12 | 2.12 | 2.17 | 2.22 | 49 |
| A | scene layout | canvas | 2340x1080 | 185 | 2.12 | 2.12 | 2.17 | 2.22 | 55 |
| A | scene layout | canvas | 2340x1080 | 184 | 2.12 | 2.12 | 2.18 | 2.38 | 56 |
| A | scene layout | canvas | 2340x1080 | 189 | 2.13 | 2.12 | 2.18 | 2.25 | 51 |
| A | scene layout | canvas | 2340x1080 | 202 | 2.12 | 2.12 | 2.18 | 2.25 | 38 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 204 | 1.13 | 1.02 | 1.07 | 23.57 | 36 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 190 | 1.01 | 1.01 | 1.08 | 1.15 | 50 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 195 | 1.01 | 1.00 | 1.07 | 1.15 | 45 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 202 | 1.01 | 1.01 | 1.08 | 1.16 | 38 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 188 | 1.01 | 1.01 | 1.08 | 1.10 | 52 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 196 | 1.01 | 1.01 | 1.08 | 1.11 | 44 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 212 | 0.72 | 0.67 | 0.76 | 9.54 | 28 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 197 | 0.67 | 0.67 | 0.74 | 0.80 | 43 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 191 | 0.67 | 0.67 | 0.74 | 0.82 | 49 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 193 | 0.67 | 0.67 | 0.74 | 0.87 | 47 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 197 | 0.67 | 0.67 | 0.74 | 0.77 | 43 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 186 | 0.67 | 0.67 | 0.75 | 0.87 | 54 |
| A | layout: the variant shelf | canvas | 2340x1080 | 211 | 0.70 | 0.66 | 0.73 | 7.95 | 29 |
| A | layout: the variant shelf | canvas | 2340x1080 | 201 | 0.67 | 0.66 | 0.74 | 0.80 | 39 |
| A | layout: the variant shelf | canvas | 2340x1080 | 191 | 0.67 | 0.66 | 0.75 | 0.89 | 49 |
| A | layout: the variant shelf | canvas | 2340x1080 | 189 | 0.67 | 0.67 | 0.74 | 0.83 | 51 |
| A | layout: the variant shelf | canvas | 2340x1080 | 198 | 0.67 | 0.67 | 0.74 | 0.81 | 42 |
| A | layout: the variant shelf | canvas | 2340x1080 | 195 | 0.67 | 0.67 | 0.74 | 0.82 | 45 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261227T063233Z (the device's own clock)
    host      20261227T063517Z (this machine's clock)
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
