# Unity GPU time — Pixel 5, 15daf8ad, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.10 | 2.07 | 2.18 | 5.85 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.11 | 2.09 | 2.20 | 2.33 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.11 | 2.10 | 2.19 | 2.26 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.11 | 2.09 | 2.19 | 2.34 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.11 | 2.09 | 2.19 | 2.33 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.11 | 2.10 | 2.19 | 2.40 | 0 |
| A | scene typography | painter | 2340x1080 | 203 | 1.56 | 1.56 | 1.65 | 2.13 | 37 |
| A | scene typography | painter | 2340x1080 | 192 | 1.58 | 1.58 | 1.65 | 1.78 | 48 |
| A | scene typography | painter | 2340x1080 | 197 | 1.58 | 1.58 | 1.65 | 1.73 | 43 |
| A | scene typography | painter | 2340x1080 | 192 | 1.58 | 1.57 | 1.65 | 1.77 | 48 |
| A | scene typography | painter | 2340x1080 | 207 | 1.58 | 1.57 | 1.66 | 1.84 | 33 |
| A | scene typography | painter | 2340x1080 | 198 | 1.58 | 1.57 | 1.66 | 1.74 | 42 |
| A | scene layout | painter | 2340x1080 | 210 | 1.50 | 1.48 | 1.60 | 1.72 | 30 |
| A | scene layout | painter | 2340x1080 | 193 | 1.52 | 1.50 | 1.60 | 1.72 | 47 |
| A | scene layout | painter | 2340x1080 | 188 | 1.51 | 1.50 | 1.59 | 1.65 | 52 |
| A | scene layout | painter | 2340x1080 | 189 | 1.51 | 1.50 | 1.60 | 1.73 | 51 |
| A | scene layout | painter | 2340x1080 | 184 | 1.52 | 1.51 | 1.60 | 1.75 | 56 |
| A | scene layout | painter | 2340x1080 | 197 | 1.52 | 1.50 | 1.59 | 1.73 | 43 |
| A | diag rows33 | painter | 2340x1080 | 210 | 1.66 | 1.65 | 1.70 | 5.13 | 30 |
| A | diag rows33 | painter | 2340x1080 | 207 | 1.64 | 1.65 | 1.69 | 1.75 | 33 |
| A | diag rows33 | painter | 2340x1080 | 212 | 1.65 | 1.65 | 1.69 | 1.80 | 28 |
| A | diag rows33 | painter | 2340x1080 | 201 | 1.64 | 1.65 | 1.70 | 1.74 | 39 |
| A | diag rows33 | painter | 2340x1080 | 206 | 1.64 | 1.65 | 1.70 | 1.82 | 34 |
| A | diag rows33 | painter | 2340x1080 | 209 | 1.64 | 1.65 | 1.69 | 1.73 | 31 |
| A | diag K400 | painter | 2340x1080 | 239 | 0.79 | 0.76 | 0.89 | 1.76 | 1 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.68 | 0.64 | 0.85 | 0.91 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.80 | 0.77 | 0.88 | 0.93 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.80 | 0.77 | 0.88 | 0.96 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.80 | 0.77 | 0.88 | 1.07 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.77 | 0.88 | 0.94 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261226T182832Z (the device's own clock)
    host      20261226T183049Z (this machine's clock)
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
