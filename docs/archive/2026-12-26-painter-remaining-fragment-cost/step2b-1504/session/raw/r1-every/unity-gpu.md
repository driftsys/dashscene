# Unity GPU time — Pixel 5, 15daf8ad, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.04 | 1.99 | 2.09 | 5.82 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.00 | 2.00 | 2.06 | 2.17 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.01 | 2.00 | 2.05 | 2.16 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.01 | 2.00 | 2.07 | 2.24 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.01 | 2.00 | 2.06 | 2.19 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.01 | 2.00 | 2.06 | 2.14 | 0 |
| A | scene typography | painter | 2340x1080 | 209 | 1.52 | 1.53 | 1.57 | 1.92 | 31 |
| A | scene typography | painter | 2340x1080 | 190 | 1.50 | 1.50 | 1.58 | 1.69 | 50 |
| A | scene typography | painter | 2340x1080 | 182 | 1.51 | 1.50 | 1.59 | 1.61 | 58 |
| A | scene typography | painter | 2340x1080 | 235 | 1.47 | 1.47 | 1.54 | 1.68 | 5 |
| A | scene typography | painter | 2340x1080 | 240 | 1.47 | 1.47 | 1.53 | 1.61 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.48 | 1.47 | 1.54 | 1.59 | 0 |
| A | scene layout | painter | 2340x1080 | 205 | 1.45 | 1.47 | 1.50 | 1.56 | 35 |
| A | scene layout | painter | 2340x1080 | 186 | 1.45 | 1.44 | 1.51 | 1.66 | 54 |
| A | scene layout | painter | 2340x1080 | 188 | 1.45 | 1.44 | 1.51 | 1.55 | 52 |
| A | scene layout | painter | 2340x1080 | 191 | 1.44 | 1.44 | 1.50 | 1.60 | 49 |
| A | scene layout | painter | 2340x1080 | 182 | 1.45 | 1.44 | 1.51 | 1.67 | 58 |
| A | scene layout | painter | 2340x1080 | 184 | 1.45 | 1.44 | 1.51 | 1.60 | 56 |
| A | diag rows33 | painter | 2340x1080 | 208 | 1.65 | 1.64 | 1.74 | 3.66 | 32 |
| A | diag rows33 | painter | 2340x1080 | 183 | 1.62 | 1.62 | 1.68 | 1.80 | 57 |
| A | diag rows33 | painter | 2340x1080 | 183 | 1.62 | 1.62 | 1.68 | 1.78 | 57 |
| A | diag rows33 | painter | 2340x1080 | 183 | 1.61 | 1.61 | 1.68 | 1.77 | 57 |
| A | diag rows33 | painter | 2340x1080 | 184 | 1.60 | 1.60 | 1.67 | 1.70 | 56 |
| A | diag rows33 | painter | 2340x1080 | 194 | 1.61 | 1.62 | 1.67 | 1.70 | 46 |
| A | diag K400 | painter | 2340x1080 | 239 | 0.73 | 0.71 | 0.77 | 1.52 | 1 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.70 | 0.70 | 0.74 | 0.84 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.70 | 0.70 | 0.75 | 0.78 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.70 | 0.70 | 0.75 | 0.84 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.67 | 0.66 | 0.73 | 0.79 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.69 | 0.69 | 0.74 | 0.82 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261226T183058Z (the device's own clock)
    host      20261226T183316Z (this machine's clock)
    commit    15daf8ad
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0 -draw-every-frame -entries surfaces,typography,layout,rows33,K400

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
