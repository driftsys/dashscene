# Unity GPU time — the fixture capture

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 1080x2340.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| unity-gpu-time | scene surfaces | canvas | 1080x2340 | 240 | 7.53 | 7.56 | 14.25 | 15.00 | 0 |
| unity-gpu-time | scene typography | painter | 1080x2340 | 0 | — | — | — | — | 240 |

## Unreadable

1 line(s) carried the `unity-gpu` marker and did not parse — a record the logcat ring cut, or an instrument whose line shape changed without this parser. Each is quoted verbatim; none of them is in the table above.

- `unity-gpu-time.log`: `1705482070.100 23903 23922 I Unity   : [showcase] gpu time — scene typography at 1080x2340 over 237 frames — gpu mean 6.21 p50 6.18 p95 6.90 max 8.42 ms,`
