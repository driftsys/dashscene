# Unity GPU time — Pixel 5, unknown, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.05 | 2.02 | 2.10 | 5.80 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.03 | 2.08 | 2.11 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.02 | 2.02 | 2.08 | 2.12 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.02 | 2.02 | 2.08 | 2.12 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.02 | 2.08 | 2.12 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.02 | 2.02 | 2.07 | 2.13 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.51 | 1.50 | 1.55 | 2.07 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.49 | 1.49 | 1.55 | 1.58 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.49 | 1.49 | 1.55 | 1.61 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.50 | 1.49 | 1.55 | 1.58 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.49 | 1.49 | 1.55 | 1.62 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.50 | 1.49 | 1.56 | 1.61 | 0 |
| A | scene layout | painter | 2340x1080 | 207 | 1.46 | 1.46 | 1.51 | 1.56 | 33 |
| A | scene layout | painter | 2340x1080 | 191 | 1.45 | 1.45 | 1.51 | 1.54 | 49 |
| A | scene layout | painter | 2340x1080 | 195 | 1.46 | 1.45 | 1.51 | 1.54 | 45 |
| A | scene layout | painter | 2340x1080 | 191 | 1.46 | 1.45 | 1.51 | 1.58 | 49 |
| A | scene layout | painter | 2340x1080 | 179 | 1.45 | 1.45 | 1.51 | 1.61 | 61 |
| A | scene layout | painter | 2340x1080 | 185 | 1.45 | 1.45 | 1.52 | 1.57 | 55 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 205 | 1.11 | 1.12 | 1.16 | 1.40 | 35 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 183 | 1.11 | 1.11 | 1.17 | 1.22 | 57 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 186 | 1.11 | 1.11 | 1.18 | 1.19 | 54 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 185 | 1.11 | 1.11 | 1.18 | 1.23 | 55 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 189 | 1.11 | 1.10 | 1.16 | 1.18 | 51 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 182 | 1.11 | 1.11 | 1.18 | 1.21 | 58 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 209 | 0.67 | 0.67 | 0.74 | 1.03 | 31 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 189 | 0.67 | 0.67 | 0.74 | 0.79 | 51 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 188 | 0.66 | 0.66 | 0.74 | 0.78 | 52 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 185 | 0.66 | 0.66 | 0.73 | 0.80 | 55 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 186 | 0.66 | 0.66 | 0.74 | 0.76 | 54 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 192 | 0.66 | 0.66 | 0.73 | 0.82 | 48 |
| A | layout: the variant shelf | painter | 2340x1080 | 211 | 0.66 | 0.66 | 0.72 | 0.80 | 29 |
| A | layout: the variant shelf | painter | 2340x1080 | 182 | 0.67 | 0.67 | 0.73 | 0.77 | 58 |
| A | layout: the variant shelf | painter | 2340x1080 | 180 | 0.67 | 0.67 | 0.74 | 0.77 | 60 |
| A | layout: the variant shelf | painter | 2340x1080 | 186 | 0.67 | 0.66 | 0.74 | 0.82 | 54 |
| A | layout: the variant shelf | painter | 2340x1080 | 187 | 0.66 | 0.66 | 0.73 | 0.77 | 53 |
| A | layout: the variant shelf | painter | 2340x1080 | 179 | 0.66 | 0.67 | 0.73 | 0.84 | 61 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261228T073247Z (the device's own clock)
    host      20261228T073530Z (this machine's clock)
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
