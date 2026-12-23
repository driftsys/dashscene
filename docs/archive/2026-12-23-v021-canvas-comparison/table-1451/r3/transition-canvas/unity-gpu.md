# Unity GPU time — Pixel 5, e64fdd0, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.29 | 2.17 | 3.90 | 6.16 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.16 | 2.17 | 2.21 | 2.34 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.16 | 2.17 | 2.21 | 2.33 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.16 | 2.17 | 2.21 | 2.26 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.15 | 2.17 | 2.21 | 2.33 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.16 | 2.17 | 2.21 | 2.33 | 0 |
| A | scene typography | canvas | 2340x1080 | 217 | 1.89 | 1.65 | 1.73 | 57.99 | 23 |
| A | scene typography | canvas | 2340x1080 | 193 | 1.66 | 1.67 | 1.71 | 1.81 | 47 |
| A | scene typography | canvas | 2340x1080 | 226 | 1.52 | 1.49 | 1.69 | 1.78 | 14 |
| A | scene typography | canvas | 2340x1080 | 207 | 1.65 | 1.67 | 1.72 | 1.76 | 33 |
| A | scene typography | canvas | 2340x1080 | 197 | 1.67 | 1.67 | 1.71 | 1.77 | 43 |
| A | scene typography | canvas | 2340x1080 | 186 | 1.66 | 1.67 | 1.73 | 1.75 | 54 |
| A | scene layout | canvas | 2340x1080 | 227 | 2.23 | 2.16 | 2.22 | 17.40 | 13 |
| A | scene layout | canvas | 2340x1080 | 213 | 2.19 | 2.19 | 2.22 | 2.31 | 27 |
| A | scene layout | canvas | 2340x1080 | 214 | 2.19 | 2.19 | 2.23 | 2.29 | 26 |
| A | scene layout | canvas | 2340x1080 | 210 | 2.18 | 2.19 | 2.24 | 2.29 | 30 |
| A | scene layout | canvas | 2340x1080 | 217 | 2.19 | 2.19 | 2.23 | 2.29 | 23 |
| A | scene layout | canvas | 2340x1080 | 210 | 2.19 | 2.19 | 2.23 | 2.29 | 30 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 236 | 1.03 | 0.93 | 1.10 | 17.71 | 4 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 224 | 1.08 | 1.08 | 1.13 | 1.24 | 16 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 227 | 1.09 | 1.09 | 1.13 | 1.22 | 13 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 227 | 1.08 | 1.08 | 1.12 | 1.22 | 13 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 228 | 1.09 | 1.09 | 1.14 | 1.20 | 12 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 223 | 1.08 | 1.08 | 1.12 | 1.38 | 17 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 237 | 0.73 | 0.71 | 0.78 | 6.40 | 3 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 234 | 0.73 | 0.73 | 0.77 | 0.87 | 6 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 227 | 0.73 | 0.73 | 0.77 | 0.85 | 13 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 225 | 0.73 | 0.73 | 0.78 | 0.84 | 15 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 231 | 0.73 | 0.73 | 0.78 | 0.91 | 9 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 237 | 0.73 | 0.73 | 0.77 | 0.87 | 3 |
| A | layout: the variant shelf | canvas | 2340x1080 | 230 | 0.74 | 0.71 | 0.77 | 9.68 | 10 |
| A | layout: the variant shelf | canvas | 2340x1080 | 229 | 0.73 | 0.73 | 0.77 | 0.84 | 11 |
| A | layout: the variant shelf | canvas | 2340x1080 | 235 | 0.73 | 0.73 | 0.77 | 0.84 | 5 |
| A | layout: the variant shelf | canvas | 2340x1080 | 223 | 0.72 | 0.72 | 0.77 | 0.93 | 17 |
| A | layout: the variant shelf | canvas | 2340x1080 | 234 | 0.70 | 0.71 | 0.78 | 0.84 | 6 |
| A | layout: the variant shelf | canvas | 2340x1080 | 234 | 0.72 | 0.73 | 0.77 | 0.84 | 6 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240101T170742Z (the device's own clock)
    host      20261223T210602Z (this machine's clock)
    commit    e64fdd0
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
