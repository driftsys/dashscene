# Unity GPU time — Pixel 5, cfff3303, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.05 | 2.01 | 2.10 | 5.84 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.02 | 2.02 | 2.07 | 2.10 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.02 | 2.02 | 2.07 | 2.12 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.03 | 2.08 | 2.14 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.02 | 2.09 | 2.15 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.02 | 2.02 | 2.08 | 2.14 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.51 | 1.50 | 1.55 | 2.13 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.49 | 1.49 | 1.55 | 1.61 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.49 | 1.49 | 1.56 | 1.68 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.49 | 1.49 | 1.55 | 1.63 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.49 | 1.49 | 1.54 | 1.57 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.49 | 1.49 | 1.55 | 1.61 | 0 |
| A | scene layout | painter | 2340x1080 | 211 | 1.46 | 1.46 | 1.50 | 1.59 | 29 |
| A | scene layout | painter | 2340x1080 | 189 | 1.45 | 1.44 | 1.51 | 1.54 | 51 |
| A | scene layout | painter | 2340x1080 | 184 | 1.45 | 1.45 | 1.51 | 1.60 | 56 |
| A | scene layout | painter | 2340x1080 | 188 | 1.45 | 1.45 | 1.51 | 1.55 | 52 |
| A | scene layout | painter | 2340x1080 | 187 | 1.45 | 1.45 | 1.51 | 1.64 | 53 |
| A | scene layout | painter | 2340x1080 | 193 | 1.45 | 1.44 | 1.50 | 1.52 | 47 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 200 | 1.11 | 1.11 | 1.15 | 1.44 | 40 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 184 | 1.11 | 1.11 | 1.17 | 1.28 | 56 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 189 | 1.11 | 1.10 | 1.17 | 1.21 | 51 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 186 | 1.11 | 1.10 | 1.17 | 1.21 | 54 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 191 | 1.11 | 1.10 | 1.17 | 1.23 | 49 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 194 | 1.11 | 1.11 | 1.17 | 1.23 | 46 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 207 | 0.67 | 0.67 | 0.70 | 1.12 | 33 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 184 | 0.66 | 0.66 | 0.72 | 0.78 | 56 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 190 | 0.67 | 0.67 | 0.73 | 0.77 | 50 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 186 | 0.66 | 0.66 | 0.73 | 0.81 | 54 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 186 | 0.67 | 0.66 | 0.75 | 0.78 | 54 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 184 | 0.66 | 0.67 | 0.73 | 0.81 | 56 |
| A | layout: the variant shelf | painter | 2340x1080 | 210 | 0.66 | 0.67 | 0.72 | 0.75 | 30 |
| A | layout: the variant shelf | painter | 2340x1080 | 191 | 0.66 | 0.66 | 0.73 | 0.79 | 49 |
| A | layout: the variant shelf | painter | 2340x1080 | 185 | 0.66 | 0.66 | 0.73 | 0.76 | 55 |
| A | layout: the variant shelf | painter | 2340x1080 | 183 | 0.66 | 0.66 | 0.73 | 0.87 | 57 |
| A | layout: the variant shelf | painter | 2340x1080 | 185 | 0.67 | 0.67 | 0.74 | 0.79 | 55 |
| A | layout: the variant shelf | painter | 2340x1080 | 185 | 0.66 | 0.66 | 0.73 | 0.82 | 55 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261227T231753Z (the device's own clock)
    host      20261227T232035Z (this machine's clock)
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
