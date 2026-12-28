# Unity GPU time — Pixel 5, cfff3303, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.00 | 1.97 | 2.04 | 5.82 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.98 | 1.98 | 2.04 | 2.14 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.98 | 1.98 | 2.03 | 2.12 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.98 | 1.98 | 2.03 | 2.09 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.99 | 1.98 | 2.05 | 2.16 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.99 | 1.98 | 2.06 | 2.15 | 0 |
| A | scene typography | painter | 2340x1080 | 207 | 1.53 | 1.53 | 1.60 | 1.93 | 33 |
| A | scene typography | painter | 2340x1080 | 195 | 1.52 | 1.50 | 1.60 | 1.71 | 45 |
| A | scene typography | painter | 2340x1080 | 188 | 1.52 | 1.50 | 1.59 | 1.63 | 52 |
| A | scene typography | painter | 2340x1080 | 191 | 1.52 | 1.51 | 1.60 | 1.68 | 49 |
| A | scene typography | painter | 2340x1080 | 189 | 1.52 | 1.51 | 1.60 | 1.75 | 51 |
| A | scene typography | painter | 2340x1080 | 186 | 1.52 | 1.51 | 1.59 | 1.64 | 54 |
| A | scene layout | painter | 2340x1080 | 213 | 1.45 | 1.46 | 1.50 | 1.58 | 27 |
| A | scene layout | painter | 2340x1080 | 195 | 1.44 | 1.43 | 1.50 | 1.54 | 45 |
| A | scene layout | painter | 2340x1080 | 183 | 1.44 | 1.43 | 1.51 | 1.56 | 57 |
| A | scene layout | painter | 2340x1080 | 187 | 1.44 | 1.44 | 1.50 | 1.53 | 53 |
| A | scene layout | painter | 2340x1080 | 190 | 1.44 | 1.43 | 1.51 | 1.56 | 50 |
| A | scene layout | painter | 2340x1080 | 190 | 1.44 | 1.43 | 1.50 | 1.58 | 50 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 211 | 1.12 | 1.11 | 1.17 | 1.41 | 29 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 177 | 1.12 | 1.11 | 1.18 | 1.22 | 63 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 187 | 1.11 | 1.11 | 1.17 | 1.22 | 53 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 182 | 1.11 | 1.11 | 1.17 | 1.22 | 58 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 188 | 1.12 | 1.11 | 1.17 | 1.29 | 52 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 195 | 1.11 | 1.11 | 1.18 | 1.23 | 45 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 200 | 0.67 | 0.67 | 0.72 | 1.03 | 40 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 189 | 0.67 | 0.67 | 0.74 | 0.83 | 51 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 193 | 0.67 | 0.66 | 0.74 | 0.94 | 47 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 187 | 0.67 | 0.66 | 0.74 | 0.82 | 53 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 185 | 0.67 | 0.67 | 0.75 | 0.81 | 55 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 185 | 0.67 | 0.67 | 0.75 | 0.79 | 55 |
| A | layout: the variant shelf | painter | 2340x1080 | 206 | 0.66 | 0.66 | 0.72 | 0.76 | 34 |
| A | layout: the variant shelf | painter | 2340x1080 | 185 | 0.66 | 0.66 | 0.73 | 0.78 | 55 |
| A | layout: the variant shelf | painter | 2340x1080 | 181 | 0.67 | 0.66 | 0.74 | 0.89 | 59 |
| A | layout: the variant shelf | painter | 2340x1080 | 187 | 0.66 | 0.66 | 0.73 | 0.83 | 53 |
| A | layout: the variant shelf | painter | 2340x1080 | 180 | 0.67 | 0.66 | 0.74 | 0.84 | 60 |
| A | layout: the variant shelf | painter | 2340x1080 | 184 | 0.67 | 0.66 | 0.73 | 0.77 | 56 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261227T232618Z (the device's own clock)
    host      20261227T232900Z (this machine's clock)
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
