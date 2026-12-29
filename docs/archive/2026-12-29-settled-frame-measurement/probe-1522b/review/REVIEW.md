# Independent review of probe 1522b (Pixel 5, 2026-12-29)

Reviewer: read-only on the probe folder and the worktree, no phone access, no
git change. Every number below is computed by my own scripts from the raw files
under `logs/`, unless a line says "not recomputed". I did not call any script
under `scripts/`. The scripts and their full outputs are beside this file:

- `cost.py` / `cost.out` — every cost window, acceptance, probe 1 comparison
- `ab.py` / `ab.out` — A against B per thread, per-state means at 4, 6, 12
- `delay.py` / `delay.out` — per-stimulus rows, settled gaps, all delay launches
- `delay.py boost` / `boost.out`, `holes.py` / `holes.out` — the candidate
- `settle.py` / `settle.out` — the gap sequence after each return to settled
- `where.py` / `where.out` — where the long wait sits inside a frame
- `votes.py` / `votes.out` — vote buckets and display render rate over time

## Summary

1. Every number in the implementer's table is reproduced. No difference beyond
   floating-point noise (largest: -5.7e-14 on one CPU value).
2. The rendered rate below 60/interval at 4, 6 and 12 is not a property of the
   interval. Two rounds of three ran at exactly 15.0, 10.0 and 5.0 renders/s.
   One round of three ran in a slow state in which the whole loop, Updates
   included, slowed continuously during the window. The same state occurred at
   interval 60 and was removed there by a retake rule. The table therefore
   compares a mixed mean at 4, 6, 12 with a nominal-state mean at 60.
3. The latency from a due input to the first camera render at interval 60 on A
   is 1278 ms median and 4350 ms maximum (measured, 20 stimuli), not the 992 ms
   and 1999 ms of the "wake delay". The rejected first attempt was worse.
4. On B at interval 60 the main loop does the same burst and stall as A while
   settled: 60 Updates in 29 ms, then no Update for 973 ms (median). The 3 ms
   "wake" starts after that stall. Due time to first camera render: 266 ms
   median, 875 ms maximum measured, 1010 ms bound.
5. The post-advance wait disappears with the build setting off. The setting
   also removes the frame-rate vote, so the logs cannot separate the pacing
   library's own wait from the compositor's response to the vote.
6. The boost candidate has a result that the logs support: it renders at 56
   frames/s and runs 3330 Updates/s while settled, so it removes the saving. The
   log holes are at most 26 ms long and none is near a stimulus.

## 1. Recomputation, acceptance, retakes

### Cost

Method as in the first review: CPU from fields 14+15 of the first
`/proc/PID/stat` line of `start` and `end`, parsed after the final `)`, divided
by `hz` and by the difference of the two epoch lines. GPU, camera renders,
samples and Updates from the first and last `[probe] totals` line inside the
window, divided by the Unity realtime difference.

All 18 accepted A windows and both B windows, 13 fields each, against
`tables.txt` (A) and the dict lines of `session.log` (B): largest difference
-5.7e-14 (CPU, `r2-painter-1-0`). **No difference to report.**

| Interval | CPU ms/s | GPU ms/s | Renders/s | Updates/s |
|---|---|---|---|---|
| A 1 | 435.491 [434.998, 435.935] | 121.897 [121.521, 122.198] | 59.989 | 59.989 |
| A 2 | 256.388 [252.604, 259.046] | 44.718 [44.535, 45.050] | 29.998 | 60.022 |
| A 4 | 130.565 [73.995, 159.398] | 27.231 [19.065, 31.372] | 12.002 | 48.008 |
| A 6 | 110.054 [65.127, 134.721] | 17.916 [13.456, 20.196] | 7.924 | 47.596 |
| A 12 | 77.111 [49.512, 91.086] | 8.812 [6.211, 10.116] | 3.942 | 47.300 |
| A 60 | 55.725 [55.216, 56.378] | 2.029 [2.025, 2.033] | 1.000 | 60.004 |
| B 1 (one window) | 368.738 | 121.848 | 57.718 | 57.718 |
| B 60 (one window) | 66.370 | 3.439 | 0.99984 | 59.990 |

### Delay

All six metrics (seen, camera, ten, pre, post, settled) of all eight accepted
delay launches: count, minimum, median, nearest-rank p90 and maximum equal the
implementer's values to the printed digits. All 20 stimuli per launch have both
flags true, a logged deadline, and a camera line. No Update line is missing in
any accepted delay launch (frame numbers consecutive).

### RULES.md

Modification time 00:49:54. First launch (`delay-a-1-0`) 01:18:25. The SHA-256
recorded in `session.log` at 01:18:07 and again at 01:59:46
(`5761a25f…e56d731`) equals the file's hash now. The rules were frozen before
the data.

Two items are outside the frozen text. `session.log` records a "Part 2 user
override" of the temperature wait. The two B cost windows are not in the frozen
order (RULES names only "B delay at 1 then 60"); they use the frozen cost
method.

`scripts/report.py` (01:57:39), `votes.py` (01:35:36) and the three `*_b.py`
files were modified after the first launch. They only read. `tables.py` and
`read.py` are older than the first launch.

### Retakes

| Launch | Stated reason | In the logs | Rule |
|---|---|---|---|
| `delay-a-60-0` | "max() iterable argument is empty" | a 4846 ms Update gap, so no gap starts in one stimulus's 3 s pre-window | none; see below |
| `r2-painter-60-0` | assertion | totals span 21.9975 s; 30.0 Updates/s, 0.500 renders/s | "totals span below 23.5 s": yes |
| `r2-painter-60-1` | assertion | totals span 21.6636 s; Updates/s falling 31.1 to 17.1 | same: yes |
| `delay-boost-60-0/1/2` | Update discontinuity | 325, 345, 386 frame numbers absent | "complete Update continuity": yes |

Retake limit (two per position) respected. Orientation, drawable `2340x1080`,
Vulkan, painter, interval, seed and zero error lines hold in every launch
directory. Worktree diff against `0525198a` equals the saved patch. `a.apk` and
`b.apk` on disk hash to the recorded values.

### Selection on the result

**`delay-a-60-0` was excluded because of the size of a stall.** RULES says
"Never exclude on cost or size of a delay". The launch is complete: 20 stimuli,
20 camera responses, no missing Update. The reporting script failed on a
maximum over an empty list. The accepted retake is the milder launch:

| A interval 60 | attempt 0 (rejected) | attempt 1 (accepted) |
|---|---|---|
| seen median / max ms | 543.4 / 2271.7 | 416.7 / 2354.7 |
| camera median / max ms | 1337.3 / 1998.3 | 992.3 / 1998.6 |
| due to camera median / p90 / max ms | 1740.1 / 3913.6 / 4266.2 | 1278.4 / 2744.9 / 4350.3 |
| settled gap max ms | 4884.0 | 2983.0 |

`RESULTS.md` discloses the exclusion and says it "can understate severe
stalls". It names the 4846 ms gap only; the same launch has a second gap of
4884 ms (frame 4139).

**The span rule removes the slow state at interval 60 only.** The two rejected
cost windows are complete windows in the slow state of section 3 (CPU 36.78 and
33.95 ms/s, 0.500 and 0.369 renders/s). The rule is frozen and correctly
applied, and the exclusion raises the interval-60 cost, so it is not selection
toward a better saving. But the same state is kept at 4, 6 and 12. With all five
interval-60 attempts: CPU 47.58 ms/s, 0.774 renders/s.

Every other position has one attempt.

## 2. The latency a user would feel

### What is logged

The deadline is logged: the firing Update's line carries `_due` as its last
field (zero on every other line). So (i) is measured directly, not
reconstructed. In every stimulus the wait is no longer than the gap before the
firing Update, as it must be.

### Table (ms)

"Seen", "due to camera" and "due to ten-run": measured, 20 stimuli per launch.
"Settled gap": measured, every pair of consecutive Updates whose first has
`needsFrame` false. "Share": part of the settled wall time that lies inside gaps
longer than 33.4 ms. "Wait, uniform": computed from the measured gaps for an
input that arrives at a uniformly random settled instant. "Bound": maximum
settled gap plus maximum camera delay; these two maxima were not observed
together.

| Launch | Seen (i) median / max | Settled gap (ii) median / p90 / p99 / max | Share | Wait, uniform median / p90 | Due to camera (iii) median / p90 / max | Bound | Due to ten-run median / max |
|---|---|---|---|---|---|---|---|
| A 1 | 6.7 / 15.8 | 16.67 / 17.84 / 20.11 / 34.30 | 0.04 % | 8.3 / 15.1 | 20.1 / 27.6 / 30.1 | 50.3 | 20.1 / 30.1 |
| A 2 | 18.7 / 33.5 | 16.99 / 33.58 / 39.38 / 84.53 | 25.7 % | 15.9 / 29.6 | 43.2 / 53.6 / 72.4 | 124.6 | 111.5 / 274.7 |
| A 4 | 33.4 / 121.9 | 0.95 / 65.56 / 136.87 / 250.34 | 96.4 % | 37.3 / 89.2 | 89.9 / 194.8 / 255.2 | 385.6 | 214.8 / 387.4 |
| A 6 | 67.4 / 160.9 | 0.83 / 95.74 / 193.47 / 282.01 | 96.1 % | 52.5 / 106.0 | 121.3 / 250.6 / 356.4 | 477.5 | 277.2 / 455.2 |
| A 12 | 108.9 / 269.5 | 0.71 / 2.08 / 392.57 / 561.95 | 96.7 % | 120.3 / 291.5 | 275.8 / 564.9 / 667.0 | 959.4 | 418.8 / 765.1 |
| A 60 | 416.7 / 2354.7 | 0.45 / 0.81 / 973.96 / 2983.04 | 97.7 % | 802.3 / 2270.9 | 1278.4 / 2744.9 / 4350.3 | 4981.6 | 2264.4 / 4446.2 |
| A 60, rejected attempt | 543.4 / 2271.7 | 0.50 / 0.80 / 1018.21 / 4884.04 | 98.1 % | 996.5 / 2631.5 | 1740.1 / 3913.6 / 4266.2 | 6882.3 | 2413.0 / 4364.5 |
| B 1 | 6.0 / 16.4 | 16.74 / 19.12 / 26.14 / 43.01 | 0.47 % | 8.4 / 15.5 | 18.8 / 27.4 / 30.6 | 60.6 | 19.2 / 216.8 |
| B 60 | 262.1 / 871.4 | 0.57 / 0.87 / 976.80 / 1004.31 | 97.5 % | 475.5 / 875.9 | 265.7 / 688.7 / 874.5 | 1009.9 | 348.0 / 874.5 |

The gap percentiles by count are dominated by the short gaps inside a burst.
The share column is the one that describes the time: from interval 4 upward,
96 % or more of the settled time is inside a gap in which no Update runs.

### Limits of these numbers

- **The end point is the camera-begin callback, not a visible frame.** No
  present time is logged in the delay launches. The first review found that
  sustained presentation started 1 to 2 s after an advance at interval 60; this
  session cannot confirm or refute that.
- **The deadline is always 3.37 to 4.37 s after the first settled Update.** On
  A at interval 60 the settled sequence is not uniform (`settle.out`): the
  first gap after settling is 2.87 s (median of 21; or 0.9 s followed by 2.0 s),
  and the 1 s gaps start only after about 3 s. Deadlines therefore fall mostly
  in a 1 s gap (15 of 20; 4 in a gap of 1.39 to 2.98 s; 1 inside a burst),
  which is why "seen" has a median of 417 ms while the
  wait computed over all settled gaps has a median of 802 ms. An input in the
  first 3 s after settling meets the 2.9 s gap; no stimulus sampled it. The
  same holds at 12 (first gap 523 ms median against 191 ms after), at 6 (230
  against 95) and at 4 (126 against 65).
- **The state long after settling is not sampled by any stimulus.** Stretches
  last 4.4 s at most, plus one 8 s tail. The cost windows show that the loop
  can slow continuously over 25 s (section 3).

### APK B at interval 60

The 3 ms wake and the 1004 ms gap are both correct, and they describe two parts
of one cycle. Per-Update lines, one cycle (`b-delay-60-0`):

```
update 1346 31.6220  False False 60     first settled Update
render 1346 31.6225                     camera of that frame
update 1347 32.6219                     999 ms later
…  1348–1379, 0.3–1.0 ms apart
update 1440 34.6217
…  1441–1499 in 25 ms; render 1499 at 34.6464
update 1500 35.6216  True True 1  due 35.3557     975 ms after the previous Update; fires 266 ms late
update 1501 35.6241
render 1501 35.6256                     4.0 ms after the firing Update
```

This is the burst and stall of the first probe. Between two long gaps there are
60 Updates that take 29.3 ms (median); then one gap of 973 ms (median of 91;
maximum 1004.3). In all 91 settled long gaps the wait is after the camera
render of the frame (`where.out`): the frame with `frameCount % 60 == 59`
renders, then the main loop waits about 1 s before the next Update.

A deadline that falls in the stall is seen by the first Update after it. That
frame does not render; the next frame, 2.5 ms later, does. So on B the whole
latency is the stall.

**Real worst case, due time to camera render, B at interval 60:** measured
maximum 874.5 ms (20 stimuli); bound 1009.9 ms (longest settled gap 1004.3 plus
longest camera delay 5.6). Mean for a uniformly arriving input, computed: 476 ms.
One launch.

### Where the wait sits on A

On A at interval 60, after the firing Update at frame N (`delay-a-60-1`, frame
900): Update N+1 follows 1.3 ms later; its camera render comes 989 ms after
that; frame N+2 renders 47 ms later; frame N+3 waits 936 ms before its camera
render; 60 Hz rendering starts after that. Each stimulus is followed by 2 to 4
Update gaps above 33.4 ms before the ten-run starts; 57 of 65 such gaps are
before the camera render of the frame. The player's own `main max` values
(2933.94, 2876.27, 1407.45, 1261.47, 998.96 ms) confirm single frames of that
length.

## 3. Why rendered frames/s is below 60/interval at 4, 6 and 12

**It is one slow round of three at each interval, not the interval.**

| Window | Updates/s | Renders/s | Updates per render | CPU ms/s | GPU ms/s |
|---|---|---|---|---|---|
| `r2-painter-4-0`, `r3-painter-4-0` | 60.000, 59.995 | 15.000, 14.999 | 4 | 158.30, 159.40 | 31.26, 31.37 |
| `r1-painter-4-0` | 24.030 | 6.007 | 3.75 to 4.25 | 74.00 | 19.07 |
| `r2-painter-6-0`, `r3-painter-6-0` | 60.043, 60.117 | 10.000, 9.999 | 6 | 130.32, 134.72 | 20.10, 20.20 |
| `r1-painter-6-0` | 22.627 | 3.771 | 6 | 65.13 | 13.46 |
| `r1-painter-12-0`, `r3-painter-12-0` | 60.004, 60.000 | 5.000, 5.000 | 12 | 90.73, 91.09 | 10.12, 10.11 |
| `r2-painter-12-0` | 21.896 | 1.825 | 12 | 49.51 | 6.21 |

Evidence from the totals lines (one per 0.5 s or more):

- In the nominal rounds every step is at 60 Updates/s and exactly 60/interval
  renders/s.
- In the slow round the ratio of Updates to renders stays at the interval. The
  whole loop is slower, not the render divider.
- In the slow round the rate falls monotonically during the window:
  `r1-painter-4-0` from 37.3 to 17.7 Updates/s (seconds per render 0.107 to
  0.226); `r1-painter-6-0` from 35.7 to 17.1 (0.168 to 0.353 s);
  `r2-painter-12-0` from 32.9 to 16.4 (0.365 to 0.733 s). It had not stopped
  falling at the end of the window. The 25 s mean of a slow round is therefore
  a function of when the window started.
- The same state at interval 60: `r2-painter-60-0` (30.0 Updates/s, one render
  per 2.00 s, steady) and `r2-painter-60-1` (31.1 falling to 17.1 Updates/s, one
  render per 1.93 rising to 3.51 s). Both were rejected by the span rule.
- GPU time per render is higher in the slow rounds (3.17, 3.57, 3.40 ms against
  2.01 to 2.09 ms). Cause not in the logs (inference: GPU frequency scaling at a
  low duty cycle).

Evidence from the layer's vote: the timestats dump of every cost window, slow
or nominal, shows the same vote on the `SurfaceView … (BLAST)` layer: 15.00,
10.00 and 5.00 at intervals 4, 6 and 12 (30.00 at 2, 1.00 at 60, 60.00 at 1),
compatibility `Default`. The display render rate entering the window is the
same in slow and nominal rounds (30 at interval 4; 20 at 6 and 12). So the
compositor was asked for 15, 10 and 5 Hz in the slow rounds too, and the
application delivered 6.0, 3.8 and 1.8. `votes.csv` (delay launches) agrees:
while settled, frames land only in the bucket with vote 60/interval; while
drawing, in the bucket with vote 60.

Evidence from the per-Update lines (delay launches): the settled loop is a
burst of exactly `interval` Updates in 2.7, 4.2, 8.5 ms (median, at 4, 6, 12)
and one long gap. That gap has distinct values that hold for a whole settled
stretch: about 65 or 130 ms at interval 4, 95 or 195 ms at 6, 190 or 390 ms at
12, and in two stretches at interval 4 it grows inside the stretch (render
period 78 ms at the median, 164 ms at the end). So the slow state also occurs
in the delay launches.

What triggers the slow state is not in the logs. The slow windows are close in
time: `r1-painter-4-0` and `r1-painter-6-0` are consecutive (01:36 to 01:38),
and `r2-painter-60-0`, `r2-painter-60-1` and `r2-painter-12-0` ran between 01:39
and 01:42, with the nominal `r2-painter-60-2` between them. Inference: the
state depends on something that lasts longer than one launch, not on chance per
launch.

Per-state values, if the table is to describe one state: nominal 4: CPU 158.85,
GPU 31.31, 15.00 renders/s; nominal 6: 132.52, 20.15, 10.00; nominal 12: 90.91,
10.11, 5.00.

One more observation on the render frame. While settled, the camera renders in
the frame with `frameCount % interval == interval - 1`, and
`willCurrentFrameRender` reads False in that frame's camera callback (2483 of
2495 settled renders at interval 2; 1066 of 1078 at 4; 758 of 774 at 6; 336 of
355 at 12; 56 of 77 at 60; the rest follow a transition). The property reads
True in the next frame, which does not render. This holds on B too (71 of 92).
A host that reads `willCurrentFrameRender` in `Update` is one frame off. It is
also why a stimulus seen on a frame with `% interval == 0` never renders in its
own frame (camera frame delta 1 in 19 or 20 of 20 at every interval above 1).

## 4. A against B: which wait blocks

### Established by the logs

- **B has no pacing library and no vote.** A's logcat has
  `SwappyWrapper: SwappyWrapperInit() succeeded` and `SwappyDisplayManager`
  lines in every launch; B's has none. B's layer has one bucket in every poll
  and both cost dumps: vote 0.00, compatibility `Undefined`. B's logcat has no
  display render-rate change at all. A's has 42 changes per delay launch, to 30
  (intervals 2, 4) or 20 (6, 12, 60) while settled.
- **On A the display render rate returns to 60 only after the first camera
  render**, in 120 of 120 stimuli at intervals 2 to 60 (both interval-60
  attempts), median 32 to 38 ms after it. Same as the first probe.
- **Post-advance wait.** B at 60: camera 2.1 to 5.6 ms after the firing Update
  in 20 of 20; 19 of 20 stimuli have no Update gap above 33.4 ms before the
  ten-run. A at 60: 2 to 4 such gaps per stimulus, up to 2001 ms.
- **Settled stall.** Both do the burst and stall. B: 973 ms median, 1004 ms
  maximum, always after the camera render, and regular from the first settled
  frame. A: about 980 ms in its 1 s state, but 2.87 s (median) for the first
  gap after settling, and up to 4.88 s; before the camera in 26 gaps, after in
  30.
- **Update cadence at interval 1.** A holds 59.99 Updates/s in every window.
  B's cost window has 57.72, with 0.5 s steps between 49.9 and 60.5.

### Inference

- The post-advance wait on A scales with the interval and not with the display
  render rate. Maximum camera delay: 135.3, 195.5, 397.5, 1998.6 ms at 4, 6, 12,
  60, which is 2.0 times the settled render period in each case (133, 200, 400,
  2000 ms; interval 2 does not fit: 40.1 against 66.7). The display render rate
  is the same 20 Hz at 6, 12 and 60. A
  display-level throttle to 20 Hz cannot produce a 2 s wait, so the wait follows
  the application's own old frame period. This points at the pacing library
  holding the next frame for up to two periods of the interval that was in
  force. A per-application frame-rate override at the voted rate would scale the
  same way, and no file here records the override list.
- The settled stall on B, one render period long and after the render, is
  Unity's own wait for the next scheduled render. No log names the call.

### Can "optimized frame pacing" be named as the cause

As the build setting: yes, with the limit of one launch per arm. Same source,
same seed, same deadlines to the millisecond offsets; with the setting off the
post-advance wait is absent in 20 of 20.

As the mechanism: no. The setting removes the library and the vote together.
The logs do not separate "the library waits" from "the compositor throttles a
layer that voted 1 Hz". For the decision in #1522 the two readings have the same
consequence: with the setting off, neither exists.

### B at interval 1, and what it means for the comparison

The logs support both differences. B's window: CPU 368.74 against A's 435.49
[434.998, 435.935]: -66.75 ms/s. By thread (ms/s, B minus A mean):
`UnityGfxDeviceW` -35.48, `Thread-4` -22.25 (22.25 on A, absent on B), `UnityMain`
-7.52, binder threads +4.52. B rendered 57.72 frames/s against 59.99 (-3.8 %);
CPU per rendered frame is 6.39 ms against 7.26 ms, so the lower frame count
explains about 16 of the 67 ms/s. GPU is equal (121.85 against 121.90).

Consequences:

- A and B have different baselines. Compare each interval 60 with its own
  interval 1: A saves 379.77 ms/s of CPU, B saves 302.37.
- At interval 60 B costs more than A: CPU +10.65 ms/s (outside A's range),
  `UnityChoreograp` 28.39 against 8.53 ms/s, GPU 3.44 against 2.03 ms/s (3.44 ms
  per render against 2.03).
- B does not hold 60 Hz at interval 1. That is a cost of turning the setting
  off, independent of #1522.
- B is one window per interval, so it has no spread. B's cost windows ran 15
  to 30 minutes after A's, at 26.4 °C against 24.6 to 25.0 °C.

## 5. Reproduction of probe 1

Both sessions recomputed with the same script. Probe 1 values are six rounds.

| | Probe 1 mean [min, max] | Probe 2 mean [min, max] | Difference | Inside probe 1 range |
|---|---|---|---|---|
| Interval 1 CPU | 442.293 [438.044, 445.429] | 435.491 [434.998, 435.935] | -6.802 | no; all three rounds below the minimum |
| Interval 1 GPU | 121.332 [121.022, 121.692] | 121.897 [121.521, 122.198] | +0.565 | no; one round of three inside |
| Interval 1 renders/s | 59.9903 | 59.9892 | -0.0011 | yes |
| Interval 60 CPU | 54.105 [51.162, 57.143] | 55.725 [55.216, 56.378] | +1.620 | yes, all three rounds |
| Interval 60 GPU | 2.0266 [2.0029, 2.0399] | 2.0287 [2.0246, 2.0334] | +0.0021 | yes, all three rounds |
| Interval 60 renders/s | 1.0001 | 1.0001 | -0.00003 | yes |

Interval 60 reproduces. Interval 1 CPU does not: -6.80 ms/s (-1.5 %), against a
probe 1 standard deviation of 3.31. By thread: `UnityMain` 164.92 against
169.57, `UnityGfxDeviceW` 141.34 against 145.99, binder threads 35.0 against
39.6, `Background Job.` 14.8 against 8.9. The APK is a different build (probe
patch version 2). The cause is not in the logs. The saving from 1 to 60 is
379.77 ms/s here against 388.19 in probe 1.

GPU per render at interval 1: 2.0320 ms against 2.0225 ms (+0.0095).

One value I cannot explain: at interval 2 the GPU time per render is 1.49 ms in
all three rounds, against 2.01 to 2.09 ms in every other nominal window.

## 6. The boost candidate

"No valid result" is correct under the frozen continuity rule. It is not the
right reading of the logs. The logs support a conclusion.

- **The holes are logcat loss, and small.** 325, 345 and 386 frame numbers are
  absent out of about 282 000 per launch, in 9, 16 and 19 places. The longest
  hole spans 26.3 ms of Unity time. Every hole is in the settled state. The
  nearest hole to a stimulus is 171 frames away. The player logged about 33 000
  logcat lines per second (each line carries a stack trace). All 60 firing lines
  and all 60 camera lines are present.
- **The targets were set.** 21 readbacks of 3600 and 20 of 60 per launch.
- **The vote stayed high.** While settled, frames land in the bucket with vote
  60.00 (attempts 0 and 1) or 3600.01 (attempt 2); the 1.00 bucket holds 1 or 2
  frames per launch.
- **The saving is gone.** While settled: 3365, 3332 and 3330 Updates/s, and
  56.2, 55.7 and 55.7 camera renders/s (a target of 3600 divided by an interval
  of 60 is 60). The candidate renders at the full rate and runs the main loop
  55 times faster than interval 1. There is no CPU figure: delay launches have
  no `/proc` snapshots, and the cost window did not run. That the CPU is above
  interval 1 is inference. The battery rose from 25.0 to 26.5 °C across the
  three launches.
- **The delay.** Due time to camera: 1.4 ms median, 3.4 ms maximum (60
  stimuli). But 8 of 60 stimuli were followed, one frame after the first
  render, by a single frame of 2.92 to 3.00 s (`main max` 2954.47, 2961.15,
  2999.77, 2924.83, 2938.36, 2938.72, 2923.88, 2924.18 ms). Those are the 8
  stimuli that fired on `frameCount % 60 == 0`; none of the other 52 has one.

So the candidate is refuted as a design, and no cost window is needed to say
so. It does not answer whether a host can avoid the block, because it avoids the
settled state itself.

## 7. Statements in RESULTS.md that the logs do not support

1. "The missing Updates prevent a valid latency estimate." Not supported. See
   section 6: holes of at most 26.3 ms, none within 171 frames of a stimulus.
2. "No boost cost or B measurement followed. The relative roles of optimized
   pacing and compositor throttling remain unresolved." The first sentence is
   contradicted by the "APK B" section of the same file. It was written before
   Part 3 and not updated.
3. The cost table rows for 4, 6 and 12, and "Low rates at 4, 6 and 12 remain in
   the means." True and disclosed, but the rows read as the cost of an
   interval. Each is a mean over two states, and interval 60 has the slow state
   removed by rule (section 3).
4. "A60 delay attempt 0 had a 4846 ms gap ending at frame 1020." True and
   incomplete: the same launch has a 4884 ms gap at frame 4139, and the
   exclusion contradicts "Never exclude on cost or size of a delay"
   (section 1).
5. "Despite randomized deadlines, 19 of 20 accepted interval-60 stimuli fired
   on frame multiples of 60." True. The word "despite" suggests a fault. It is
   the expected result: 97.7 % of the settled time is inside the stall, and the
   first Update after the stall is the frame with `% 60 == 0`.
6. The "camera" rows read as the wake delay. On A at interval 60 the latency
   from the deadline is 1278 ms median, 4350 ms maximum. On B it is 266 and
   875 ms, not 3 and 6. `RESULTS.md` prints the "seen" rows, and says for B
   "Deadlines still waited up to 871.41 ms"; it never adds the two.
7. "The remaining one-second Update stalls need neither optimized pacing nor an
   explicit 1 Hz vote, consistent with Unity waiting for the next scheduled
   render." Supported. It omits that on A the first settled gap is 2.9 s, not
   1 s.

Checked and found supported: every table value; "The interval-60 cost windows
show a 1 Hz layer vote"; "All attempts read back both targets"; "Both launches
observed 19 of 20 stimuli on multiples of 60"; "B used more of both in its one
window"; "Disabling pacing also changed the vote to 0.00 Hz with undefined
compatibility in both cost dumps and every readable delay poll"; the Wave 19
comparison lines; "All four attempts passed without retakes".

## 8. Defects of the patch and of the method

Only the first changes a reported number.

- **The pre-window maximum fails on a long stall**, which rejected
  `delay-a-60-0` (section 1). The interval-60 delay row is the milder attempt.
- **The deadline window (3.37 to 4.37 s after settling) is narrower than the
  settled transient on A** (section 2). "Seen" is a sample of that window, not
  of settled time.
- **Per-Update logging with stack traces.** The 60 Updates of a burst take 28
  to 33 ms in the delay launches; most of that is likely the logging
  (inference; the cost windows do not log per Update). It does not change the
  stalls. It caps the boost launch's Update rate and caused its holes.
- **`before` and `after` carry little.** `willCurrentFrameRender` is one frame
  off the frame that renders (section 3).
- **The boost target, 60 times the interval, restores a 60 Hz render rate by
  construction.** RULES anticipated that "the extra Updates may lose the
  saving".
- Checked and sound: the stimulus fires on the first Update at or after the
  deadline, before the tick, and the deadline is logged on that line; the
  deadline is cleared on renewed demand; the camera line is once per frame;
  the cost windows carry no delay instrumentation; `DemoBuild.cs` reads back the
  requested pacing value, and the two build logs print "on" and "off".

## Not recomputed, not checked

- APK hashes on the device and the restored phone state (needs the phone).
- The RenderEngine estimate is recomputed and equal; I did not analyse it.
- The `--latency` dumps of the cost windows: not read.
- Present times in the delay launches: not logged, so nothing to compute.
- The layer's `totalFrames` in A's polls undercounts (36 frames/s at interval 1
  on A against 59 on B; logcat shows `timeRecords is at its maximum size`). I
  used the polls only for which bucket grows, not for rates.

## Still open

1. What triggers the slow state, whether it ends, and how often it occurs. It
   is in 1 of 3 rounds at 4, 6, 12 and 2 of 5 attempts at 60.
2. The 2.9 s first gap after settling on A at interval 60, and an input inside
   it.
3. Time to a visible frame. Every latency here stops at camera begin.
4. B at intervals 2 to 12, and B's spread (one window, one launch per arm).
5. Library wait against compositor throttle on A. A dump of the frame-rate
   override list during a settled A launch would separate them.
6. Interval 1 CPU: -6.80 ms/s against probe 1, outside its range.
