# Unity GPU time — Pixel 5, cfff3303, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.05 | 2.02 | 2.10 | 5.82 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.03 | 2.08 | 2.15 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.03 | 2.09 | 2.13 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.04 | 2.03 | 2.09 | 2.11 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.04 | 2.03 | 2.12 | 2.18 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.02 | 2.08 | 2.12 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.52 | 1.52 | 1.58 | 2.06 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.50 | 1.50 | 1.56 | 1.61 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.50 | 1.50 | 1.56 | 1.59 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.50 | 1.50 | 1.56 | 1.59 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.50 | 1.50 | 1.57 | 1.62 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.50 | 1.50 | 1.57 | 1.63 | 0 |
| A | scene layout | painter | 2340x1080 | 203 | 1.46 | 1.47 | 1.52 | 1.57 | 37 |
| A | scene layout | painter | 2340x1080 | 182 | 1.46 | 1.45 | 1.52 | 1.54 | 58 |
| A | scene layout | painter | 2340x1080 | 179 | 1.46 | 1.45 | 1.52 | 1.56 | 61 |
| A | scene layout | painter | 2340x1080 | 185 | 1.46 | 1.45 | 1.52 | 1.53 | 55 |
| A | scene layout | painter | 2340x1080 | 182 | 1.46 | 1.45 | 1.51 | 1.53 | 58 |
| A | scene layout | painter | 2340x1080 | 187 | 1.46 | 1.45 | 1.52 | 1.57 | 53 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 205 | 1.12 | 1.12 | 1.18 | 1.41 | 35 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 188 | 1.11 | 1.11 | 1.17 | 1.20 | 52 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 188 | 1.11 | 1.11 | 1.19 | 1.24 | 52 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 190 | 1.11 | 1.11 | 1.18 | 1.24 | 50 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 189 | 1.11 | 1.11 | 1.17 | 1.28 | 51 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 190 | 1.12 | 1.11 | 1.18 | 1.20 | 50 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 205 | 0.67 | 0.67 | 0.74 | 1.03 | 35 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 188 | 0.67 | 0.66 | 0.73 | 0.87 | 52 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 190 | 0.67 | 0.66 | 0.74 | 0.81 | 50 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 185 | 0.67 | 0.67 | 0.73 | 0.78 | 55 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 192 | 0.66 | 0.66 | 0.72 | 0.78 | 48 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 187 | 0.67 | 0.66 | 0.73 | 0.80 | 53 |
| A | layout: the variant shelf | painter | 2340x1080 | 204 | 0.66 | 0.67 | 0.73 | 0.76 | 36 |
| A | layout: the variant shelf | painter | 2340x1080 | 188 | 0.66 | 0.66 | 0.73 | 0.80 | 52 |
| A | layout: the variant shelf | painter | 2340x1080 | 188 | 0.67 | 0.66 | 0.74 | 0.82 | 52 |
| A | layout: the variant shelf | painter | 2340x1080 | 187 | 0.67 | 0.66 | 0.74 | 0.79 | 53 |
| A | layout: the variant shelf | painter | 2340x1080 | 188 | 0.66 | 0.66 | 0.73 | 0.84 | 52 |
| A | layout: the variant shelf | painter | 2340x1080 | 189 | 0.66 | 0.66 | 0.73 | 0.83 | 51 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261227T235727Z (the device's own clock)
    host      20261228T000009Z (this machine's clock)
    commit    cfff3303
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
