# Unity GPU time — Pixel 5, 15daf8ad, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.23 | 2.10 | 3.91 | 6.31 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.11 | 2.10 | 2.20 | 2.26 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.12 | 2.10 | 2.19 | 2.29 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.12 | 2.10 | 2.19 | 2.99 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.11 | 2.10 | 2.19 | 2.24 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.12 | 2.11 | 2.21 | 2.33 | 0 |
| A | scene typography | canvas | 2340x1080 | 209 | 1.83 | 1.57 | 1.64 | 55.32 | 31 |
| A | scene typography | canvas | 2340x1080 | 194 | 1.57 | 1.56 | 1.64 | 1.69 | 46 |
| A | scene typography | canvas | 2340x1080 | 187 | 1.56 | 1.56 | 1.63 | 1.74 | 53 |
| A | scene typography | canvas | 2340x1080 | 192 | 1.55 | 1.55 | 1.64 | 1.81 | 48 |
| A | scene typography | canvas | 2340x1080 | 190 | 1.57 | 1.57 | 1.64 | 1.67 | 50 |
| A | scene typography | canvas | 2340x1080 | 190 | 1.56 | 1.56 | 1.63 | 1.68 | 50 |
| A | scene layout | canvas | 2340x1080 | 204 | 2.19 | 2.13 | 2.17 | 16.57 | 36 |
| A | scene layout | canvas | 2340x1080 | 182 | 2.13 | 2.12 | 2.19 | 2.23 | 58 |
| A | scene layout | canvas | 2340x1080 | 187 | 2.13 | 2.12 | 2.19 | 2.22 | 53 |
| A | scene layout | canvas | 2340x1080 | 178 | 2.13 | 2.13 | 2.19 | 2.30 | 62 |
| A | scene layout | canvas | 2340x1080 | 183 | 2.13 | 2.12 | 2.19 | 2.21 | 57 |
| A | scene layout | canvas | 2340x1080 | 186 | 2.12 | 2.12 | 2.18 | 2.24 | 54 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261226T181512Z (the device's own clock)
    host      20261226T181638Z (this machine's clock)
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
