# Unity GPU time — Pixel 5, 938c2275, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.06 | 2.02 | 2.09 | 7.37 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.03 | 2.09 | 2.15 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.03 | 2.08 | 2.10 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.03 | 2.09 | 2.18 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.03 | 2.09 | 2.14 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.04 | 2.03 | 2.09 | 2.18 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.52 | 1.52 | 1.57 | 2.10 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.50 | 1.49 | 1.56 | 1.61 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.50 | 1.49 | 1.56 | 1.59 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.50 | 1.50 | 1.56 | 1.66 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.50 | 1.50 | 1.56 | 1.65 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.50 | 1.49 | 1.56 | 1.59 | 0 |
| A | scene layout | painter | 2340x1080 | 213 | 1.47 | 1.46 | 1.52 | 3.55 | 27 |
| A | scene layout | painter | 2340x1080 | 186 | 1.46 | 1.46 | 1.52 | 1.62 | 54 |
| A | scene layout | painter | 2340x1080 | 190 | 1.46 | 1.46 | 1.51 | 1.55 | 50 |
| A | scene layout | painter | 2340x1080 | 181 | 1.46 | 1.46 | 1.51 | 1.59 | 59 |
| A | scene layout | painter | 2340x1080 | 183 | 1.47 | 1.46 | 1.53 | 1.56 | 57 |
| A | scene layout | painter | 2340x1080 | 190 | 1.47 | 1.46 | 1.53 | 1.62 | 50 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 201 | 1.12 | 1.12 | 1.17 | 1.40 | 39 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 194 | 1.12 | 1.11 | 1.18 | 1.19 | 46 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 192 | 1.12 | 1.11 | 1.17 | 1.22 | 48 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 191 | 1.11 | 1.11 | 1.17 | 1.23 | 49 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 185 | 1.12 | 1.11 | 1.18 | 1.25 | 55 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 185 | 1.12 | 1.11 | 1.18 | 1.34 | 55 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 206 | 0.67 | 0.67 | 0.74 | 1.08 | 34 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 187 | 0.67 | 0.67 | 0.74 | 0.84 | 53 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 184 | 0.67 | 0.67 | 0.72 | 0.80 | 56 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 190 | 0.67 | 0.67 | 0.73 | 0.77 | 50 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 177 | 0.67 | 0.67 | 0.74 | 0.75 | 63 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 189 | 0.67 | 0.67 | 0.74 | 0.77 | 51 |
| A | layout: the variant shelf | painter | 2340x1080 | 215 | 0.66 | 0.67 | 0.72 | 0.87 | 25 |
| A | layout: the variant shelf | painter | 2340x1080 | 184 | 0.66 | 0.66 | 0.73 | 0.77 | 56 |
| A | layout: the variant shelf | painter | 2340x1080 | 187 | 0.67 | 0.67 | 0.73 | 0.91 | 53 |
| A | layout: the variant shelf | painter | 2340x1080 | 194 | 0.66 | 0.65 | 0.74 | 0.76 | 46 |
| A | layout: the variant shelf | painter | 2340x1080 | 188 | 0.66 | 0.67 | 0.73 | 0.76 | 52 |
| A | layout: the variant shelf | painter | 2340x1080 | 185 | 0.67 | 0.67 | 0.73 | 0.76 | 55 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261227T081232Z (the device's own clock)
    host      20261227T081515Z (this machine's clock)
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
