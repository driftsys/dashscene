# Unity GPU time — Pixel 5, 938c2275, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.01 | 1.97 | 2.06 | 5.82 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.98 | 1.98 | 2.04 | 2.11 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.99 | 1.98 | 2.05 | 2.16 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.99 | 1.98 | 2.07 | 2.17 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.98 | 1.98 | 2.05 | 2.16 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.99 | 1.98 | 2.05 | 2.15 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.51 | 1.48 | 1.57 | 2.12 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.48 | 1.47 | 1.52 | 1.58 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.47 | 1.47 | 1.53 | 1.60 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.48 | 1.47 | 1.54 | 1.62 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.48 | 1.48 | 1.54 | 1.58 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.48 | 1.47 | 1.52 | 1.66 | 0 |
| A | scene layout | painter | 2340x1080 | 204 | 1.45 | 1.46 | 1.50 | 1.57 | 36 |
| A | scene layout | painter | 2340x1080 | 194 | 1.45 | 1.44 | 1.51 | 1.62 | 46 |
| A | scene layout | painter | 2340x1080 | 192 | 1.45 | 1.44 | 1.51 | 1.66 | 48 |
| A | scene layout | painter | 2340x1080 | 194 | 1.45 | 1.44 | 1.51 | 1.55 | 46 |
| A | scene layout | painter | 2340x1080 | 186 | 1.45 | 1.44 | 1.51 | 1.59 | 54 |
| A | scene layout | painter | 2340x1080 | 187 | 1.45 | 1.44 | 1.51 | 1.59 | 53 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 239 | 1.11 | 1.11 | 1.16 | 1.41 | 1 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 1.11 | 1.10 | 1.16 | 1.20 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 1.10 | 1.10 | 1.15 | 1.18 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 1.10 | 1.10 | 1.16 | 1.21 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 1.11 | 1.10 | 1.16 | 1.19 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 1.10 | 1.10 | 1.16 | 1.29 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.66 | 0.66 | 0.71 | 1.14 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.65 | 0.65 | 0.70 | 0.73 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.65 | 0.65 | 0.70 | 0.74 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.65 | 0.65 | 0.71 | 0.73 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.65 | 0.65 | 0.70 | 0.75 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.78 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.65 | 0.65 | 0.69 | 0.76 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.64 | 0.64 | 0.70 | 0.74 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.75 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.64 | 0.64 | 0.69 | 0.76 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.76 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.77 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261227T084515Z (the device's own clock)
    host      20261227T084801Z (this machine's clock)
    commit    938c2275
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
