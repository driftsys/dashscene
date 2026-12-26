# Unity GPU time — Pixel 5, 15daf8ad, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | diag A6 | canvas | 2340x1080 | 235 | 2.66 | 2.53 | 3.97 | 6.81 | 5 |
| A | diag A6 | canvas | 2340x1080 | 240 | 2.50 | 2.48 | 2.59 | 2.62 | 0 |
| A | diag A6 | canvas | 2340x1080 | 240 | 2.53 | 2.53 | 2.59 | 2.68 | 0 |
| A | diag A6 | canvas | 2340x1080 | 240 | 2.54 | 2.54 | 2.59 | 2.63 | 0 |
| A | diag A6 | canvas | 2340x1080 | 240 | 2.54 | 2.54 | 2.60 | 2.64 | 0 |
| A | diag A6 | canvas | 2340x1080 | 240 | 2.54 | 2.54 | 2.60 | 2.70 | 0 |
| A | diag G1 | canvas | 2340x1080 | 206 | 1.11 | 1.02 | 1.10 | 16.19 | 34 |
| A | diag G1 | canvas | 2340x1080 | 182 | 1.03 | 1.03 | 1.11 | 1.17 | 58 |
| A | diag G1 | canvas | 2340x1080 | 183 | 1.03 | 1.02 | 1.10 | 1.14 | 57 |
| A | diag G1 | canvas | 2340x1080 | 186 | 1.03 | 1.03 | 1.12 | 1.22 | 54 |
| A | diag G1 | canvas | 2340x1080 | 191 | 1.03 | 1.02 | 1.11 | 1.19 | 49 |
| A | diag G1 | canvas | 2340x1080 | 190 | 1.03 | 1.02 | 1.11 | 1.16 | 50 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261226T184333Z (the device's own clock)
    host      20261226T184433Z (this machine's clock)
    commit    15daf8ad
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      none reported, since only a painter draw line names one
    sweeps    1, 25 s per entry
    player    -renderer canvas -pulse 0 -entries A6,G1

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
