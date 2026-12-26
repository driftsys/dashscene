# Unity GPU time — Pixel 5, 15daf8ad, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | diag K400 | painter | 2340x1080 | 235 | 0.81 | 0.69 | 2.11 | 3.51 | 5 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.70 | 0.70 | 0.76 | 0.81 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.70 | 0.70 | 0.77 | 0.88 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.70 | 0.70 | 0.76 | 0.85 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.70 | 0.70 | 0.75 | 0.83 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.70 | 0.69 | 0.74 | 0.83 | 0 |
| A | diag rows33 | painter | 2340x1080 | 240 | 1.59 | 1.61 | 1.70 | 1.75 | 0 |
| A | diag rows33 | painter | 2340x1080 | 240 | 1.60 | 1.60 | 1.64 | 1.68 | 0 |
| A | diag rows33 | painter | 2340x1080 | 240 | 1.60 | 1.60 | 1.66 | 1.74 | 0 |
| A | diag rows33 | painter | 2340x1080 | 240 | 1.59 | 1.60 | 1.66 | 1.71 | 0 |
| A | diag rows33 | painter | 2340x1080 | 240 | 1.60 | 1.61 | 1.64 | 1.71 | 0 |
| A | diag rows33 | painter | 2340x1080 | 240 | 1.60 | 1.60 | 1.65 | 1.70 | 0 |
| A | scene layout | painter | 2340x1080 | 202 | 1.46 | 1.46 | 1.50 | 1.58 | 38 |
| A | scene layout | painter | 2340x1080 | 187 | 1.45 | 1.44 | 1.54 | 1.58 | 53 |
| A | scene layout | painter | 2340x1080 | 188 | 1.44 | 1.44 | 1.50 | 1.55 | 52 |
| A | scene layout | painter | 2340x1080 | 173 | 1.45 | 1.44 | 1.51 | 1.55 | 67 |
| A | scene layout | painter | 2340x1080 | 178 | 1.45 | 1.44 | 1.51 | 1.63 | 62 |
| A | scene layout | painter | 2340x1080 | 182 | 1.44 | 1.44 | 1.49 | 1.53 | 58 |
| A | scene typography | painter | 2340x1080 | 239 | 1.50 | 1.48 | 1.55 | 1.58 | 1 |
| A | scene typography | painter | 2340x1080 | 240 | 1.47 | 1.47 | 1.51 | 1.56 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.47 | 1.47 | 1.53 | 1.63 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.48 | 1.47 | 1.52 | 1.57 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.47 | 1.47 | 1.53 | 1.65 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.48 | 1.47 | 1.53 | 1.64 | 0 |
| A | scene surfaces | painter | 2340x1080 | 239 | 2.01 | 2.00 | 2.07 | 3.41 | 1 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.01 | 2.00 | 2.06 | 2.17 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.01 | 2.00 | 2.07 | 2.16 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.01 | 2.00 | 2.06 | 2.32 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.01 | 2.00 | 2.07 | 2.11 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.01 | 2.00 | 2.06 | 2.11 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261226T183325Z (the device's own clock)
    host      20261226T183541Z (this machine's clock)
    commit    15daf8ad
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0 -draw-every-frame -entries K400,rows33,layout,typography,surfaces

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
