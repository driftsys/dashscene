# Unity GPU time — Pixel 5, b434a096, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 234 | 2.05 | 1.99 | 2.14 | 6.23 | 6 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.98 | 1.98 | 2.04 | 2.14 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.99 | 1.98 | 2.05 | 2.14 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.00 | 1.99 | 2.09 | 2.16 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.99 | 1.99 | 2.05 | 2.18 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.99 | 1.98 | 2.04 | 2.19 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.50 | 1.48 | 1.56 | 2.08 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.48 | 1.47 | 1.54 | 1.66 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.48 | 1.47 | 1.58 | 1.64 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.47 | 1.47 | 1.51 | 1.56 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.47 | 1.47 | 1.52 | 1.57 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.47 | 1.47 | 1.53 | 1.57 | 0 |
| A | scene layout | painter | 2340x1080 | 206 | 1.45 | 1.46 | 1.50 | 1.55 | 34 |
| A | scene layout | painter | 2340x1080 | 191 | 1.44 | 1.44 | 1.51 | 1.54 | 49 |
| A | scene layout | painter | 2340x1080 | 183 | 1.44 | 1.43 | 1.50 | 1.51 | 57 |
| A | scene layout | painter | 2340x1080 | 184 | 1.44 | 1.43 | 1.50 | 1.54 | 56 |
| A | scene layout | painter | 2340x1080 | 195 | 1.44 | 1.44 | 1.50 | 1.57 | 45 |
| A | scene layout | painter | 2340x1080 | 185 | 1.44 | 1.43 | 1.51 | 1.55 | 55 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 208 | 1.45 | 1.46 | 1.49 | 1.60 | 32 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 188 | 1.45 | 1.45 | 1.51 | 1.91 | 52 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 189 | 1.45 | 1.45 | 1.51 | 1.54 | 51 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 185 | 1.46 | 1.45 | 1.52 | 1.58 | 55 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 180 | 1.46 | 1.45 | 1.52 | 1.58 | 60 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 187 | 1.46 | 1.45 | 1.53 | 1.65 | 53 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 207 | 0.67 | 0.67 | 0.74 | 1.43 | 33 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 185 | 0.67 | 0.67 | 0.75 | 0.86 | 55 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 187 | 0.67 | 0.67 | 0.74 | 0.76 | 53 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 187 | 0.67 | 0.67 | 0.73 | 0.78 | 53 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 189 | 0.67 | 0.67 | 0.75 | 0.79 | 51 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 179 | 0.67 | 0.67 | 0.74 | 0.81 | 61 |
| A | layout: the variant shelf | painter | 2340x1080 | 204 | 0.67 | 0.67 | 0.72 | 0.80 | 36 |
| A | layout: the variant shelf | painter | 2340x1080 | 183 | 0.67 | 0.67 | 0.74 | 0.78 | 57 |
| A | layout: the variant shelf | painter | 2340x1080 | 189 | 0.67 | 0.67 | 0.72 | 0.81 | 51 |
| A | layout: the variant shelf | painter | 2340x1080 | 189 | 0.66 | 0.66 | 0.73 | 0.79 | 51 |
| A | layout: the variant shelf | painter | 2340x1080 | 180 | 0.67 | 0.66 | 0.75 | 0.81 | 60 |
| A | layout: the variant shelf | painter | 2340x1080 | 185 | 0.66 | 0.66 | 0.73 | 0.77 | 55 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261229T195423Z (the device's own clock)
    host      20261229T195705Z (this machine's clock)
    commit    b434a096
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0.5

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
