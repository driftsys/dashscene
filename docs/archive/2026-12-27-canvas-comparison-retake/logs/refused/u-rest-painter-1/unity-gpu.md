# Unity GPU time — Pixel 5, 938c2275, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.05 | 2.02 | 2.09 | 5.86 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.02 | 2.09 | 2.21 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.02 | 2.09 | 2.14 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.03 | 2.08 | 2.19 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.02 | 2.08 | 2.10 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.02 | 2.09 | 2.12 | 0 |
| A | scene typography | painter | 2340x1080 | 213 | 1.52 | 1.53 | 1.58 | 1.94 | 27 |
| A | scene typography | painter | 2340x1080 | 191 | 1.51 | 1.51 | 1.58 | 1.63 | 49 |
| A | scene typography | painter | 2340x1080 | 195 | 1.51 | 1.50 | 1.57 | 1.64 | 45 |
| A | scene typography | painter | 2340x1080 | 198 | 1.51 | 1.50 | 1.58 | 1.65 | 42 |
| A | scene typography | painter | 2340x1080 | 192 | 1.51 | 1.50 | 1.59 | 1.61 | 48 |
| A | scene typography | painter | 2340x1080 | 193 | 1.51 | 1.50 | 1.58 | 1.68 | 47 |
| A | scene layout | painter | 2340x1080 | 216 | 1.46 | 1.47 | 1.51 | 1.59 | 24 |
| A | scene layout | painter | 2340x1080 | 204 | 1.46 | 1.45 | 1.52 | 1.61 | 36 |
| A | scene layout | painter | 2340x1080 | 199 | 1.45 | 1.45 | 1.51 | 1.57 | 41 |
| A | scene layout | painter | 2340x1080 | 184 | 1.45 | 1.45 | 1.51 | 1.57 | 56 |
| A | scene layout | painter | 2340x1080 | 203 | 1.46 | 1.45 | 1.52 | 1.63 | 37 |
| A | scene layout | painter | 2340x1080 | 203 | 1.46 | 1.45 | 1.52 | 1.58 | 37 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 239 | 1.11 | 1.10 | 1.15 | 1.42 | 1 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 1.09 | 1.10 | 1.15 | 1.23 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 1.10 | 1.10 | 1.15 | 1.18 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 1.10 | 1.10 | 1.15 | 1.28 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 1.10 | 1.10 | 1.14 | 1.28 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 1.10 | 1.09 | 1.15 | 1.23 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.66 | 0.65 | 0.70 | 1.12 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.81 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.65 | 0.64 | 0.71 | 0.80 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.77 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.75 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.77 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.65 | 0.66 | 0.71 | 0.79 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.64 | 0.64 | 0.71 | 0.77 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.65 | 0.64 | 0.71 | 0.79 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.65 | 0.64 | 0.72 | 0.84 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.64 | 0.64 | 0.69 | 0.87 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.92 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261227T062937Z (the device's own clock)
    host      20261227T063225Z (this machine's clock)
    commit    938c2275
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
