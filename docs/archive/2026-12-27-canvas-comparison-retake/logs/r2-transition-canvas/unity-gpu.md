# Unity GPU time — Pixel 5, 938c2275, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.21 | 2.08 | 3.80 | 6.16 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.08 | 2.08 | 2.15 | 2.24 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.09 | 2.08 | 2.18 | 2.36 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.08 | 2.08 | 2.17 | 2.39 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.08 | 2.08 | 2.15 | 2.24 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.08 | 2.08 | 2.16 | 2.25 | 0 |
| A | scene typography | canvas | 2340x1080 | 207 | 1.87 | 1.59 | 1.69 | 58.45 | 33 |
| A | scene typography | canvas | 2340x1080 | 190 | 1.61 | 1.60 | 1.69 | 1.75 | 50 |
| A | scene typography | canvas | 2340x1080 | 191 | 1.61 | 1.60 | 1.67 | 1.70 | 49 |
| A | scene typography | canvas | 2340x1080 | 193 | 1.60 | 1.59 | 1.67 | 1.74 | 47 |
| A | scene typography | canvas | 2340x1080 | 196 | 1.60 | 1.59 | 1.67 | 1.99 | 44 |
| A | scene typography | canvas | 2340x1080 | 189 | 1.60 | 1.59 | 1.68 | 1.70 | 51 |
| A | scene layout | canvas | 2340x1080 | 210 | 2.23 | 2.13 | 2.19 | 23.26 | 30 |
| A | scene layout | canvas | 2340x1080 | 191 | 2.14 | 2.14 | 2.19 | 2.25 | 49 |
| A | scene layout | canvas | 2340x1080 | 190 | 2.13 | 2.13 | 2.19 | 2.25 | 50 |
| A | scene layout | canvas | 2340x1080 | 179 | 2.14 | 2.13 | 2.19 | 2.28 | 61 |
| A | scene layout | canvas | 2340x1080 | 182 | 2.14 | 2.13 | 2.20 | 2.23 | 58 |
| A | scene layout | canvas | 2340x1080 | 186 | 2.14 | 2.14 | 2.20 | 2.24 | 54 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 204 | 1.12 | 1.01 | 1.09 | 20.27 | 36 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 186 | 1.02 | 1.01 | 1.09 | 1.12 | 54 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 197 | 1.01 | 1.01 | 1.08 | 1.09 | 43 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 193 | 1.01 | 1.01 | 1.08 | 1.10 | 47 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 198 | 1.01 | 1.01 | 1.08 | 1.12 | 42 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 200 | 1.01 | 1.01 | 1.07 | 1.29 | 40 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 208 | 0.72 | 0.67 | 0.75 | 10.02 | 32 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 195 | 0.67 | 0.67 | 0.74 | 0.79 | 45 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 194 | 0.67 | 0.67 | 0.74 | 0.79 | 46 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 186 | 0.67 | 0.67 | 0.74 | 0.77 | 54 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 195 | 0.67 | 0.67 | 0.74 | 0.77 | 45 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 191 | 0.67 | 0.67 | 0.76 | 0.82 | 49 |
| A | layout: the variant shelf | canvas | 2340x1080 | 203 | 0.71 | 0.66 | 0.73 | 10.61 | 37 |
| A | layout: the variant shelf | canvas | 2340x1080 | 187 | 0.67 | 0.67 | 0.74 | 0.80 | 53 |
| A | layout: the variant shelf | canvas | 2340x1080 | 184 | 0.67 | 0.67 | 0.75 | 0.77 | 56 |
| A | layout: the variant shelf | canvas | 2340x1080 | 189 | 0.67 | 0.67 | 0.73 | 0.80 | 51 |
| A | layout: the variant shelf | canvas | 2340x1080 | 197 | 0.68 | 0.67 | 0.74 | 0.76 | 43 |
| A | layout: the variant shelf | canvas | 2340x1080 | 182 | 0.67 | 0.67 | 0.74 | 0.78 | 58 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261227T071113Z (the device's own clock)
    host      20261227T071409Z (this machine's clock)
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
