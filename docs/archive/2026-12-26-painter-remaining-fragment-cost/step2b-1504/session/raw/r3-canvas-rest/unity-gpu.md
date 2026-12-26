# Unity GPU time — Pixel 5, 15daf8ad, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.29 | 2.12 | 4.10 | 6.26 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.14 | 2.12 | 2.28 | 2.56 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.13 | 2.11 | 2.23 | 2.38 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.12 | 2.11 | 2.20 | 2.43 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.13 | 2.12 | 2.23 | 2.36 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.13 | 2.11 | 2.23 | 2.34 | 0 |
| A | scene typography | canvas | 2340x1080 | 204 | 1.84 | 1.58 | 1.64 | 55.92 | 36 |
| A | scene typography | canvas | 2340x1080 | 187 | 1.57 | 1.56 | 1.64 | 1.68 | 53 |
| A | scene typography | canvas | 2340x1080 | 191 | 1.57 | 1.56 | 1.64 | 1.67 | 49 |
| A | scene typography | canvas | 2340x1080 | 187 | 1.57 | 1.56 | 1.64 | 1.72 | 53 |
| A | scene typography | canvas | 2340x1080 | 185 | 1.57 | 1.56 | 1.65 | 1.71 | 55 |
| A | scene typography | canvas | 2340x1080 | 185 | 1.57 | 1.56 | 1.64 | 1.70 | 55 |
| A | scene layout | canvas | 2340x1080 | 195 | 2.24 | 2.13 | 2.18 | 23.97 | 45 |
| A | scene layout | canvas | 2340x1080 | 179 | 2.13 | 2.12 | 2.18 | 2.20 | 61 |
| A | scene layout | canvas | 2340x1080 | 202 | 2.11 | 2.12 | 2.19 | 2.25 | 38 |
| A | scene layout | canvas | 2340x1080 | 207 | 2.10 | 2.10 | 2.19 | 2.21 | 33 |
| A | scene layout | canvas | 2340x1080 | 192 | 2.13 | 2.12 | 2.18 | 2.23 | 48 |
| A | scene layout | canvas | 2340x1080 | 180 | 2.13 | 2.12 | 2.19 | 2.22 | 60 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261226T185036Z (the device's own clock)
    host      20261226T185202Z (this machine's clock)
    commit    15daf8ad
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      none reported, since only a painter draw line names one
    sweeps    1, 25 s per entry
    player    -renderer canvas -pulse 0 -entries surfaces,typography,layout

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
