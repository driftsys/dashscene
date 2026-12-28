# Unity GPU time — Pixel 5, unknown, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.06 | 2.02 | 2.10 | 5.85 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.04 | 2.03 | 2.09 | 2.33 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.04 | 2.03 | 2.13 | 2.19 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.03 | 2.10 | 2.16 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.02 | 2.08 | 2.18 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.03 | 2.09 | 2.15 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.52 | 1.51 | 1.58 | 2.13 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.50 | 1.49 | 1.56 | 1.58 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.50 | 1.50 | 1.56 | 1.59 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.50 | 1.50 | 1.56 | 1.59 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.50 | 1.49 | 1.55 | 1.63 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.50 | 1.49 | 1.56 | 1.58 | 0 |
| A | scene layout | painter | 2340x1080 | 209 | 1.46 | 1.46 | 1.51 | 1.54 | 31 |
| A | scene layout | painter | 2340x1080 | 191 | 1.46 | 1.46 | 1.54 | 1.58 | 49 |
| A | scene layout | painter | 2340x1080 | 193 | 1.46 | 1.45 | 1.52 | 1.57 | 47 |
| A | scene layout | painter | 2340x1080 | 189 | 1.46 | 1.45 | 1.51 | 1.59 | 51 |
| A | scene layout | painter | 2340x1080 | 189 | 1.46 | 1.45 | 1.51 | 1.57 | 51 |
| A | scene layout | painter | 2340x1080 | 189 | 1.46 | 1.45 | 1.50 | 1.53 | 51 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 209 | 1.11 | 1.12 | 1.17 | 1.49 | 31 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 180 | 1.11 | 1.11 | 1.17 | 1.19 | 60 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 190 | 1.11 | 1.10 | 1.17 | 1.21 | 50 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 187 | 1.11 | 1.10 | 1.18 | 1.21 | 53 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 193 | 1.11 | 1.10 | 1.16 | 1.20 | 47 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 191 | 1.11 | 1.11 | 1.16 | 1.20 | 49 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 208 | 0.67 | 0.67 | 0.71 | 1.05 | 32 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 187 | 0.66 | 0.66 | 0.73 | 0.76 | 53 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 190 | 0.67 | 0.66 | 0.73 | 0.77 | 50 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 196 | 0.67 | 0.66 | 0.74 | 0.80 | 44 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 197 | 0.66 | 0.66 | 0.74 | 0.79 | 43 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 203 | 0.66 | 0.66 | 0.72 | 0.75 | 37 |
| A | layout: the variant shelf | painter | 2340x1080 | 210 | 0.66 | 0.66 | 0.71 | 0.80 | 30 |
| A | layout: the variant shelf | painter | 2340x1080 | 190 | 0.66 | 0.65 | 0.73 | 0.78 | 50 |
| A | layout: the variant shelf | painter | 2340x1080 | 187 | 0.66 | 0.65 | 0.73 | 0.76 | 53 |
| A | layout: the variant shelf | painter | 2340x1080 | 184 | 0.66 | 0.66 | 0.73 | 0.76 | 56 |
| A | layout: the variant shelf | painter | 2340x1080 | 185 | 0.66 | 0.66 | 0.73 | 0.75 | 55 |
| A | layout: the variant shelf | painter | 2340x1080 | 188 | 0.66 | 0.65 | 0.72 | 0.75 | 52 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261228T073827Z (the device's own clock)
    host      20261228T074109Z (this machine's clock)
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
