# Unity GPU time — Pixel 5, 938c2275, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.08 | 2.09 | 2.15 | 2.23 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.09 | 2.09 | 2.16 | 2.31 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.08 | 2.08 | 2.15 | 2.24 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.08 | 2.08 | 2.16 | 2.35 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.08 | 2.08 | 2.14 | 2.28 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.08 | 2.08 | 2.15 | 2.25 | 0 |
| A | scene typography | canvas | 2340x1080 | 203 | 1.85 | 1.59 | 1.67 | 54.63 | 37 |
| A | scene typography | canvas | 2340x1080 | 189 | 1.59 | 1.59 | 1.67 | 1.69 | 51 |
| A | scene typography | canvas | 2340x1080 | 197 | 1.60 | 1.60 | 1.67 | 1.71 | 43 |
| A | scene typography | canvas | 2340x1080 | 189 | 1.60 | 1.59 | 1.67 | 1.71 | 51 |
| A | scene typography | canvas | 2340x1080 | 197 | 1.60 | 1.59 | 1.68 | 1.71 | 43 |
| A | scene typography | canvas | 2340x1080 | 192 | 1.60 | 1.59 | 1.66 | 1.71 | 48 |
| A | scene layout | canvas | 2340x1080 | 208 | 2.20 | 2.13 | 2.19 | 18.37 | 32 |
| A | scene layout | canvas | 2340x1080 | 193 | 2.13 | 2.13 | 2.19 | 2.25 | 47 |
| A | scene layout | canvas | 2340x1080 | 191 | 2.13 | 2.13 | 2.19 | 2.25 | 49 |
| A | scene layout | canvas | 2340x1080 | 196 | 2.13 | 2.13 | 2.19 | 2.21 | 44 |
| A | scene layout | canvas | 2340x1080 | 187 | 2.13 | 2.13 | 2.19 | 2.25 | 53 |
| A | scene layout | canvas | 2340x1080 | 189 | 2.13 | 2.13 | 2.19 | 2.31 | 51 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 213 | 1.13 | 1.02 | 1.08 | 24.17 | 27 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 191 | 1.01 | 1.01 | 1.08 | 1.15 | 49 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 203 | 1.02 | 1.01 | 1.08 | 1.11 | 37 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 193 | 1.01 | 1.01 | 1.08 | 1.13 | 47 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 206 | 1.01 | 1.01 | 1.08 | 1.12 | 34 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 192 | 1.02 | 1.01 | 1.08 | 1.11 | 48 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 205 | 0.72 | 0.67 | 0.75 | 10.22 | 35 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 188 | 0.67 | 0.67 | 0.75 | 0.76 | 52 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 191 | 0.67 | 0.67 | 0.74 | 0.78 | 49 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 194 | 0.67 | 0.67 | 0.74 | 0.89 | 46 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 205 | 0.67 | 0.67 | 0.73 | 0.79 | 35 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 198 | 0.67 | 0.67 | 0.73 | 0.76 | 42 |
| A | layout: the variant shelf | canvas | 2340x1080 | 205 | 0.71 | 0.66 | 0.73 | 9.96 | 35 |
| A | layout: the variant shelf | canvas | 2340x1080 | 182 | 0.67 | 0.67 | 0.74 | 0.80 | 58 |
| A | layout: the variant shelf | canvas | 2340x1080 | 190 | 0.66 | 0.66 | 0.73 | 0.76 | 50 |
| A | layout: the variant shelf | canvas | 2340x1080 | 191 | 0.67 | 0.66 | 0.73 | 0.79 | 49 |
| A | layout: the variant shelf | canvas | 2340x1080 | 199 | 0.67 | 0.67 | 0.74 | 0.77 | 41 |
| A | layout: the variant shelf | canvas | 2340x1080 | 192 | 0.67 | 0.66 | 0.74 | 0.83 | 48 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261227T074518Z (the device's own clock)
    host      20261227T074807Z (this machine's clock)
    commit    938c2275
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  1 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      none reported, since only a painter draw line names one
    sweeps    1, 25 s per entry
    player    -renderer canvas -pulse 0.5

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
