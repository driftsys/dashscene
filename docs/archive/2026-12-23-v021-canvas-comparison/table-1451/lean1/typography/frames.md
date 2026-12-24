# Frame costs — Pixel 5 (redfin), Android 14 / API 34, device, release build

Device result. Name the device beside this table when it is recorded, and read `docs/design/android-toolchain.md` for what the adapter probe adds to it.

`paint` is this project's own instance packing, pure CPU. `submit` is the upload, the encode, the submit and the swapchain — named `submit` rather than `present` because `demo`'s desktop host prints `present` for paint plus present, and one word must not name two quantities. They are reported apart because they are different optimisation targets. `glyphs` is the glyph-quad count of the frame that **closed** the sample — a snapshot rather than a per-sample constant, since a scene whose text changes moves it: consecutive samples of `typography` reported 444 and 446. Read it as the order of magnitude the sample was drawing, never as a denominator exact for every frame in it.

Every row below was drawn at 2340x1080.

One row per reported sample of 240 **drawn** frames (`demo-android/src/timing.rs`). Rows are not averaged: the first sample of a scene carries pipeline warm-up, which reaches `max` and not `p50`.

`fps if unpaced` is **not the frame rate** — the loop is paced by vsync, and this is the rate the measured work alone would allow, which is what says how much headroom there is. `wall` is how long the 240 drawn frames took, and it exceeds 240 vsyncs whenever the scene idles between pulse phases: the loop skips a frame that would draw nothing.

| scene | extent | # | pid | frames | tick ms | paint mean | paint p50 | submit mean | p50 | p95 | max | glyphs | fps if unpaced | wall s | cpu % of one core |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| typography | 2340x1080 | 1 | 25856 | 240 | 0.44 | 0.10 | 0.10 | 3.85 | 2.63 | 6.78 | 138.14 | 443 | 227.9 | 10.2 (open) | 14 |
| typography | 2340x1080 | 2 | 25856 | 240 | 0.41 | 0.10 | 0.10 | 3.39 | 3.16 | 5.71 | 18.54 | 445 | 257.0 | 7.5 | 17 |
| typography | 2340x1080 | 3 | 25856 | 240 | 0.41 | 0.10 | 0.10 | 3.45 | 3.22 | 5.15 | 17.70 | 445 | 252.7 | 7.5 | 18 |

CPU is `utime + stime` from `/proc/<pid>/stat` over the interval each sample covers, at 100 jiffies per second, as a percentage of one core — so a value above 100 is a process using more than one. `—` means the sampler was not running across that interval, which is not the same as an idle process. A `(open)` interval begins when the sampler started rather than at a sample boundary.

## Unreadable

None. Every `lean` line in these captures parsed whole.
