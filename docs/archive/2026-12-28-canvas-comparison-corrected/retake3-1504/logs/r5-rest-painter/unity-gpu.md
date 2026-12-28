# Unity GPU time — Pixel 5, unknown, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.06 | 2.02 | 2.10 | 5.83 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.03 | 2.10 | 2.13 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.03 | 2.10 | 2.16 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.04 | 2.03 | 2.10 | 2.99 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.03 | 2.09 | 2.16 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.03 | 2.09 | 2.15 | 0 |
| A | scene typography | painter | 2340x1080 | 214 | 1.52 | 1.53 | 1.56 | 1.95 | 26 |
| A | scene typography | painter | 2340x1080 | 200 | 1.51 | 1.50 | 1.57 | 1.62 | 40 |
| A | scene typography | painter | 2340x1080 | 185 | 1.51 | 1.50 | 1.58 | 1.62 | 55 |
| A | scene typography | painter | 2340x1080 | 194 | 1.51 | 1.51 | 1.58 | 1.68 | 46 |
| A | scene typography | painter | 2340x1080 | 195 | 1.51 | 1.50 | 1.58 | 1.59 | 45 |
| A | scene typography | painter | 2340x1080 | 193 | 1.52 | 1.51 | 1.59 | 1.63 | 47 |
| A | scene layout | painter | 2340x1080 | 210 | 1.46 | 1.46 | 1.51 | 1.56 | 30 |
| A | scene layout | painter | 2340x1080 | 194 | 1.45 | 1.45 | 1.51 | 1.66 | 46 |
| A | scene layout | painter | 2340x1080 | 186 | 1.46 | 1.45 | 1.51 | 1.57 | 54 |
| A | scene layout | painter | 2340x1080 | 187 | 1.45 | 1.45 | 1.51 | 1.57 | 53 |
| A | scene layout | painter | 2340x1080 | 191 | 1.46 | 1.45 | 1.51 | 1.56 | 49 |
| A | scene layout | painter | 2340x1080 | 192 | 1.46 | 1.45 | 1.51 | 1.54 | 48 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 239 | 1.11 | 1.11 | 1.17 | 1.55 | 1 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 1.10 | 1.10 | 1.15 | 1.20 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 1.10 | 1.10 | 1.17 | 1.22 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 1.10 | 1.10 | 1.15 | 1.21 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 1.10 | 1.10 | 1.15 | 1.18 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 1.11 | 1.09 | 1.21 | 1.26 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.66 | 0.65 | 0.70 | 1.12 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.73 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.65 | 0.65 | 0.71 | 0.77 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.66 | 0.65 | 0.73 | 0.79 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.65 | 0.65 | 0.70 | 0.73 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.64 | 0.64 | 0.69 | 0.74 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.65 | 0.65 | 0.70 | 0.74 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.64 | 0.64 | 0.69 | 0.73 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.64 | 0.64 | 0.70 | 0.75 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.64 | 0.64 | 0.69 | 0.73 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.64 | 0.64 | 0.70 | 0.76 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.64 | 0.64 | 0.69 | 0.71 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261228T070425Z (the device's own clock)
    host      20261228T070707Z (this machine's clock)
    commit    unknown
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
