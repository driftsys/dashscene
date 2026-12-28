# Unity GPU time — Pixel 5, cfff3303, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.02 | 1.98 | 2.08 | 5.84 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.99 | 1.98 | 2.04 | 2.32 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.98 | 1.98 | 2.04 | 2.16 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.99 | 1.99 | 2.05 | 2.16 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.99 | 1.99 | 2.04 | 2.15 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.99 | 1.99 | 2.04 | 2.12 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.50 | 1.48 | 1.57 | 1.96 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.48 | 1.47 | 1.54 | 1.61 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.47 | 1.47 | 1.52 | 1.56 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.48 | 1.48 | 1.54 | 1.61 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.48 | 1.47 | 1.52 | 1.60 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.48 | 1.48 | 1.53 | 1.60 | 0 |
| A | scene layout | painter | 2340x1080 | 207 | 1.45 | 1.46 | 1.50 | 1.67 | 33 |
| A | scene layout | painter | 2340x1080 | 179 | 1.45 | 1.44 | 1.51 | 1.54 | 61 |
| A | scene layout | painter | 2340x1080 | 182 | 1.45 | 1.44 | 1.51 | 1.61 | 58 |
| A | scene layout | painter | 2340x1080 | 194 | 1.45 | 1.44 | 1.51 | 1.62 | 46 |
| A | scene layout | painter | 2340x1080 | 187 | 1.44 | 1.43 | 1.51 | 1.55 | 53 |
| A | scene layout | painter | 2340x1080 | 177 | 1.45 | 1.44 | 1.50 | 1.70 | 63 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 209 | 1.12 | 1.12 | 1.17 | 1.35 | 31 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 183 | 1.12 | 1.11 | 1.18 | 1.27 | 57 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 184 | 1.12 | 1.11 | 1.17 | 1.30 | 56 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 186 | 1.11 | 1.11 | 1.16 | 1.21 | 54 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 183 | 1.12 | 1.11 | 1.17 | 1.20 | 57 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 187 | 1.12 | 1.11 | 1.18 | 1.23 | 53 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 203 | 0.67 | 0.67 | 0.74 | 1.02 | 37 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 181 | 0.67 | 0.67 | 0.74 | 0.77 | 59 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 188 | 0.67 | 0.67 | 0.74 | 0.78 | 52 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 182 | 0.67 | 0.67 | 0.74 | 0.76 | 58 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 190 | 0.67 | 0.67 | 0.73 | 0.87 | 50 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 182 | 0.67 | 0.66 | 0.75 | 0.84 | 58 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.65 | 0.65 | 0.71 | 0.79 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.73 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.65 | 0.65 | 0.71 | 0.77 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.65 | 0.64 | 0.69 | 0.71 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.75 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.65 | 0.64 | 0.70 | 0.77 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261228T000553Z (the device's own clock)
    host      20261228T000834Z (this machine's clock)
    commit    cfff3303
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
