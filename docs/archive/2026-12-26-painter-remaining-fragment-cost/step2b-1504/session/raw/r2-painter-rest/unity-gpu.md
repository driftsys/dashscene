# Unity GPU time — Pixel 5, 15daf8ad, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene layout | painter | 2340x1080 | 235 | 1.53 | 1.43 | 2.84 | 4.83 | 5 |
| A | scene layout | painter | 2340x1080 | 240 | 1.44 | 1.44 | 1.49 | 1.50 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 1.45 | 1.44 | 1.50 | 1.51 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 1.45 | 1.44 | 1.50 | 1.55 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 1.45 | 1.45 | 1.50 | 1.54 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 1.45 | 1.45 | 1.50 | 1.53 | 0 |
| A | scene typography | painter | 2340x1080 | 206 | 1.51 | 1.52 | 1.57 | 1.65 | 34 |
| A | scene typography | painter | 2340x1080 | 197 | 1.51 | 1.50 | 1.58 | 1.59 | 43 |
| A | scene typography | painter | 2340x1080 | 198 | 1.51 | 1.51 | 1.58 | 1.60 | 42 |
| A | scene typography | painter | 2340x1080 | 193 | 1.51 | 1.50 | 1.57 | 1.69 | 47 |
| A | scene typography | painter | 2340x1080 | 193 | 1.51 | 1.51 | 1.58 | 1.62 | 47 |
| A | scene typography | painter | 2340x1080 | 192 | 1.51 | 1.51 | 1.57 | 1.60 | 48 |
| A | scene surfaces | painter | 2340x1080 | 238 | 2.04 | 2.03 | 2.10 | 3.43 | 2 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.04 | 2.03 | 2.09 | 2.13 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.04 | 2.03 | 2.09 | 2.12 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.03 | 2.09 | 2.15 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.03 | 2.09 | 2.15 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.03 | 2.03 | 2.08 | 2.12 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261226T184726Z (the device's own clock)
    host      20261226T184852Z (this machine's clock)
    commit    15daf8ad
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0 -entries layout,typography,surfaces

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
