# Independent review of probe 1522 (Pixel 5, 2026-12-29)

Reviewer: read-only on the probe folder, no phone access, no git change. Every
number below is computed by my own scripts from the raw files under `logs/`,
unless a line says "implementer's number, not recomputed". The scripts and their
full outputs are beside this file:

- `cost.py` / `cost.out` — cost table, every launch, acceptance checks
- `extra.py` / `extra.out` — GPU coverage, per-thread CPU, RenderEngine, pictures
- `delay.py` / `delay.out` — advance/render pairs, present timeline
- `vote.py` / `vote.out` — the compositor's frame-rate vote and display render rate

I did not call `read.py` or `tables.py`. I read `session.py` to learn what each
raw file contains.

## Summary

1. The cost table is reproduced exactly. No number differs.
2. At interval 60 the main loop does **not** run at a 60 Hz cadence. It runs 60
   Updates per second on average, but in a burst: 59 Updates inside less than
   0.5 s, then no Update for at least 0.5 s, once per second.
3. The long delay is not caused by Update frames passing without a render. It is
   one main-thread frame that blocks for 1 to 2.5 s. The logs contain direct
   evidence of the cause: at interval 60 the player's surface carries a
   `setFrameRate` vote of **1.00 Hz**, and Android lowers the display render
   rate to 20 Hz. The vote returns to 60 only after the first camera render that
   follows the advance. `RESULTS.md` does not mention the vote.
4. The camera delay understates the visible delay. In every interval-60 pair,
   including the "fast" 40 ms pairs, sustained 60 Hz presentation starts 1.05 s
   or about 2.0 s after the advance.
5. The probe's pulse timer made every advance land on the same phase of the
   render cycle (frame count a multiple of 60). The delay sample is therefore
   not a sample of advances at arbitrary times.

## 1. Cost table

### Recomputation

Method: CPU from fields 14+15 of the first `/proc/PID/stat` line of `start` and
`end`, parsed after the final `)`, divided by `hz` (100) and by the difference
of the two `date +%s.%N` lines. GPU, camera renders, FrameTiming samples and
Updates from the first and last `[probe] totals` line whose logcat epoch lies
inside the window, divided by the difference of the Unity realtime in those two
lines. Composed and missed from the first legacy block of `sf`. Layer from the
`SurfaceView ... (BLAST)` block of `sf`, `totalFrames` divided by the span.

Result against `tables.txt`, all 24 accepted launches, 12 fields each (cpu, gpu,
render, composed, missed, present, updates, samples, display, seconds,
unitySeconds, averageFPS): the largest difference is -5.7e-14 (cpu,
`r2-none-1-0`), which is floating-point noise. **No difference to report.**

| Arm | CPU ms/s | GPU ms/s | Camera /s | Updates /s | Composed | Missed | Layer /s |
|---|---|---|---|---|---|---|---|
| painter 1 | 442.293 [438.044, 445.429] | 121.332 [121.022, 121.692] | 59.990 | 59.990 | 1502.83 | 3.83 | 53.711 |
| painter 60 | 54.105 [51.162, 57.143] | 2.0266 [2.0029, 2.0399] | 1.0001 | 60.006 | 26.00 | 25.33 | 0.9262 |
| none 1 | 387.221 [378.038, 394.289] | 36.170 [32.158, 41.627] | 59.994 | 59.994 | 1502.00 | 4.83 | 52.240 |
| none 60 | 47.656 [38.358, 57.982] | 0.6546 [0.6012, 0.6736] | 0.9168 | 55.009 | 23.67 | 22.67 | 0.8598 |

Paired 60 minus 1: painter CPU -388.188, GPU -119.305; none CPU -339.565, GPU
-35.515. Painter reduction beyond the floor: CPU -48.623 [-64.083, -31.621],
GPU -83.790 [-88.191, -78.045]. All equal to `RESULTS.md`.

`r6-none-60-0` ran at half rate (29.998 Updates/s, 0.49997 renders/s, totals
lines 2.000 s apart). It is accepted correctly under RULES.md (the low-rate
retake rule applies to interval 1 only). It moves the none-60 mean. Rounds 1 to
5 only: none 60 CPU 49.515, GPU 0.6653, camera 1.0002/s, Updates 60.011/s. With
round 6 excluded from both arms the painter 60 CPU is 54.693.

### Acceptance and retakes

`accepted` lists 24 cost launches and `delay-1-0`. Attempt directories that were
not accepted, with what their logs show:

| Launch | Stated reason | In the logs | Rule in RULES.md |
|---|---|---|---|
| `r1-painter-60-0` | short totals span, portrait | 12 totals lines spanning 21.999 s; drawable `1080x2340`; 30.0 Updates/s | "totals spanning under 23.5 s": yes |
| `r1-painter-60-1` | portrait | drawable `1080x2340`; window otherwise complete (25 totals, 23.994 s) | Not in the retake list. "rotation 1" is in the setup sentence only |
| `r1-none-1-0` | portrait | drawable `1080x2340`; window otherwise complete | Same as above |
| `r1-none-1-1` | portrait, stopped | drawable `1080x2340`; no `start`/`end` files | No cost window exists |

The stated reasons are true in the logs. Two retakes per position, the maximum.
`r1-painter-60-1` and `r1-none-1-0` were first accepted by the script
(`logs/rotation-pause/accepted`) and removed afterwards, on a criterion that
RULES.md states as setup and not as a retake reason. The criterion is
orientation, it is readable from the player's own `drawable:` line, and it does
not depend on cost.

Selection on cost: the excluded complete windows are `r1-painter-60-1` (CPU
56.37, GPU 3.148) against the accepted 53.55 / 2.034, and `r1-none-1-0` (CPU
396.55, GPU 72.30) against the accepted 394.29 / 41.38. The GPU differs because
the portrait drawable is a different picture. Every other position has exactly
one attempt. **I find no selection on cost.**

One reservation about "written before the data": `RULES.md` has a modification
time of 00:05:49, after five complete cost windows had run (first `start` file at
00:01:39). The appended "Clock clarification" paragraph cites the cost dumps, so
that edit is declared. I cannot verify from the files that the first paragraphs
were unchanged by that edit.

## 2. The Update rate at interval 60

`Time.frameCount` difference between first and last totals line, divided by the
Unity realtime difference:

| Arm | Updates/s mean [min, max] | Totals lines apart (s) | frameCount step between totals lines |
|---|---|---|---|
| painter 1 | 59.990 [59.987, 59.995] | 0.500 to 0.518 | 30 or 31 |
| painter 60 | 60.006 [59.999, 60.012] | 0.993 to 1.006 | 60, always |
| none 1 | 59.994 [59.991, 60.001] | 0.500 to 0.521 | 30 or 31 |
| none 60 | 55.009 [29.998, 60.016] | 0.997 to 1.003 (round 6: 1.998 to 2.002) | 60, always |

**The average is 60 Updates per second. The cadence is not 60 Hz.** The patch
prints a totals line at the first Update whose realtime is at least 0.5 s after
the previous line. At interval 1 the lines are 0.5 s apart, 30 or 31 frames. At
interval 60 the lines are 1.000 s apart, exactly 60 frames, and always at
`frameCount % 60 == 0`, in all 12 accepted interval-60 launches. Therefore the
59 Updates after each totals line all ran less than 0.5 s after it, and then no
Update ran for at least 0.5 s. This is a bound from the data, not an inference.

The delay launches give the size of the burst (inference from the pulse timer):
the pulse fires after 4 s of scaled `Time.deltaTime`, and at interval 60 it
fires every 360 or 420 frames, so mean `Time.deltaTime` is 9.5 to 11.1 ms while
the mean real frame time is 22 to 36 ms. Scaled time loses the stall because
Unity clamps `deltaTime` (default maximum 1/3 s; default not checked here).

Consequence for a host: at interval 60 the tick does not run at a steady rate.
An input or a producer mutation that arrives during the gap is seen by the next
Update up to 1 s later (2 s in the half-rate state).

## 3. The delay at interval 60

### The pairs

Full table in `delay.out`. Columns: frame and Unity realtime at the advance,
`willCurrentFrameRender` as logged, frame and realtime at the first camera
event, frame delta, delay. All 9 + 9 + 11 interval-60 pairs and all 20
interval-1 pairs are listed there. Extract (`delay-60-0`):

| Advance frame | Realtime | willRender | Camera frame | Realtime | Delta | Delay ms |
|---|---|---|---|---|---|---|
| 600 | 20.5251 | True | 601 | 23.0113 | 1 | 2486.19 |
| 602 | 23.0159 | True | 602 | 23.1421 | 0 | 126.19 |
| 1020 | 38.1651 | True | 1021 | 40.1601 | 1 | 1995.05 |
| 1380 | 48.4044 | True | 1381 | 48.4433 | 1 | 38.95 |
| 1800 | 60.4561 | True | 1801 | 62.3787 | 1 | 1922.61 |
| 2220 | 71.6518 | True | 2221 | 71.6918 | 1 | 39.97 |
| 2580 | 80.8021 | True | 2581 | 80.8411 | 1 | 39.03 |
| 3000 | 93.3471 | True | 3001 | 95.2781 | 1 | 1930.99 |
| 3360 | 104.6500 | True | 3361 | 106.3653 | 1 | 1715.29 |

Min / median / max, mine: interval 1: 11.22 / 14.46 / 17.28 (20 pairs, delta 0
in all). Interval 60: 38.95 / 1715.29 / 2486.19 (9), 38.11 / 1643.14 / 1827.71
(9), 2.29 / 40.31 / 2140.22 (11). Equal to `RESULTS.md`. Delays above 1000 ms:
5 of 9, 5 of 9, 1 of 11. No pending advance was overwritten in any launch.

### How many Update frames pass during a 1.7 s delay

**One.** The frame delta is 1 in every long pair. Three independent readings
agree that the main thread is blocked inside a single frame:

- Frame counts. Advance at frame N, camera event at frame N+1.
- The next Update's time, twice. The advance at frame 602 logs 2.4886 s since
  the last `needsFrame`, which places that Update at 20.52732, 2.24 ms after the
  advance at frame 600 (20.52508). So Update 601 ran 2.24 ms after Update 600,
  with `needsFrame` true, and the camera event of frame 601 came 2.484 s later.
  The same holds in `delay-60-2`: Update 3361 ran 1.65 ms after the advance at
  frame 3360, and its camera event came 2.139 s later.
- The player's own main-thread recorder. The `thread cost` lines over the drawn
  frames report `main max` 1998.73, 1934.43, 1772.22, 1831.34, 2141.8 ms. These
  match the delays 1995.05, 1930.99, 1766.57, 1827.71, 2140.22 ms. The `frame
  cost` lines report `draw max` 8.74 ms or less, so the tick and the painter's
  draw are not where the time goes.

### Is the interval back at 1 during that time

In managed code, yes. `Probe` sets `renderFrameInterval = 1` in Update N and
again in Update N+1 (`needsFrame` was true in both where I can read it), and no
other Update runs until the camera event, so nothing can set it back to 60.

In the compositor, no. See the next section: the display render rate returns to
60 only after the camera event.

### The mechanism: evidence in the logs

1. **The player's surface votes for 1 Hz at interval 60.** The timestats dump of
   each cost launch has, in the `SurfaceView[...](BLAST)` block, the lines
   `SetFrateRate vote for this layer:` / `frameRate = 1.00`. All 12 accepted
   interval-60 launches show 1.00. All 12 interval-1 launches show 60.00. The
   patch contains no frame-rate call, so Unity makes this vote from
   `renderFrameInterval` (60 / 60 = 1).
2. **Android changes the display render rate.** `DisplayDeviceRepository`
   logcat lines in every interval-60 launch report `renderFrameRate 20.0` at
   rest. The global timestats buckets of the interval-60 launches are (30, 30),
   against (60, 60) at interval 1. In the delay launches the render rate toggles
   20 to 60 to 20 around every advance.
3. **The vote returns to 60 only after the first camera render.** In the three
   interval-60 delay launches the change to `renderFrameRate 60` is logged 5 to
   51 ms after the camera event (median 33 to 35 ms; one case 1023 ms), and
   never before it. In the long pairs that is 1.7 to 2.0 s after the advance.
4. **Presentation is quantised to 1 s.** At rest the presents are 1.00 s apart.
   After an advance, buffers are queued and then held: 16, 18 and 28 `--latency`
   rows per launch have more than 300 ms (up to 3825 ms) between frame-ready and
   actual present.
   At interval 1 no row is held.
5. **Sustained presentation always starts late.** Time from the advance to the
   first run of three presents within 110 ms: interval 1: 12.9 / 14.5 / 28.8 ms.
   Interval 60: 160.2 / 2002.6 / 2651.0, 1051.6 / 2002.8 / 2015.2, 140.6 /
   1053.8 / 2283.9 ms. The values cluster at 1.05 s and 2.0 s. The two values
   near 150 ms belong to the artefact pairs described below. In a "fast" pair
   (camera after 39 ms) one frame is presented about 54 ms after the advance and
   the next present is 1.000 s later; the main thread spends that second in one
   frame (`main max 990.22 ms` in `delay-60-2`).

Alignment between logcat epoch and the compositor's monotonic clock uses the
session's `clock` samples and the gfxinfo `Realtime - Uptime` value (281610999
ms at both ends). Its uncertainty is about 20 ms. Items 1 to 3 do not depend on
it.

### Defects of the patch and of the measuring logic

None of these produces the delay. They limit what the delay numbers mean.

- **`willCurrentFrameRender` is logged after the interval is set to 1.** With an
  interval of 1 the property is true on every frame, so "True" in every line
  carries no information. (I state the property's definition, `frameCount %
  renderFrameInterval == 0`, from memory of Unity's C# reference source; not
  checked in this session.) RULES.md asked for exactly this order, so this is a
  design gap, not a deviation.
- **Every advance lands on the same phase.** The pulse accumulates scaled
  `Time.deltaTime`. In the burst pattern of section 2 the Update after the gap
  carries the largest `deltaTime`, so the pulse fires there. All 27 real
  advances at interval 60 are at `frameCount % 60 == 0`. That Update is 10 to
  340 ms before the periodic render in the cost launches. The "fast" pairs
  therefore time the periodic render that was already scheduled, not a wake from
  the middle of a period. No pair samples an advance during the gap.
- **Two pairs are artefacts.** Frames 602 (`delay-60-0`) and 3362
  (`delay-60-2`) are logged as advances because the stall itself exceeded the
  rule "2 s since the last `needsFrame`". They are the second frame of the same
  animation. The real pair counts are 8, 9 and 10, not 9, 9 and 11.
- **The 20-pair target was unreachable at interval 60.** Scaled time runs slow,
  so the 4 s pulse fires every 9 to 15 s of real time. All three attempts are
  the same condition; the retakes could not have changed the outcome.
- **The delay stops at the first camera event.** It does not see the second
  frame, which is 1 s late even in the fast pairs (item 5 above).
- Checked and found sound: the pulse reaches the tick (`PulseDemoScene` before
  `_runtime.Tick` in the same Update, so the advance is in the pulse's Update);
  `Probe` runs before the draw in the same Update; `_waiting` is not
  overwritten; `CommitPacer` is constructed with 0 (its body not read); `SettleLoop.ShouldDraw`
  is the unmodified decision.

### Verdict

**Not (a). The cause is (b) acting through (c).** Unity translates
`renderFrameInterval = 60` into a 1 Hz frame-rate vote on the Android surface
(observed, items 1 and 2). Android then paces the application at that rate, and
the vote goes back to 60 only with the first frame rendered after the advance
(observed, item 3). That first frame has to wait for the slow pacing that it is
supposed to end.

**Not decidable from these logs (d):** which wait blocks the main thread — the
frame-pacing library that `optimizedFramePacing` enables, or the compositor's
per-application throttle of vsync callbacks and buffer latching. Both are
consistent with the held buffers. It is also not decidable why the wait is 1 s
in some cycles and 2 s in others (`r6-none-60-0`, `r1-painter-60-0`, and the
long pairs).

**The single launch that would decide it:** one interval-60 delay launch of a
build with `PlayerSettings.Android.optimizedFramePacing = false`, with the pulse
driven by unscaled realtime at a random phase, a per-Update realtime log, and
`dumpsys SurfaceFlinger` polled for the layer's vote and the frame-rate
override list. If the 1 s and 2 s waits remain, the compositor's response to
Unity's vote is the cause, and a host cannot avoid it while it uses
`renderFrameInterval`. If they disappear, the frame-pacing library is the cause.

## 4. The interval-60 CPU figure

54.1 ms/s is plausible with the loop state of section 2. Per-thread CPU, same
TID and start time at both ends, summed by name, mean of six rounds (ms/s):

| Thread | painter 1 | painter 60 | none 1 | none 60 |
|---|---|---|---|---|
| UnityMain | 169.57 | 18.26 | 151.37 | 13.40 |
| UnityGfxDeviceW | 145.99 | 4.73 | 124.45 | 4.27 |
| binder threads | 39.58 | 0.93 | 39.57 | 0.53 |
| all others | 86.02 | 28.65 | 70.69 | 28.06 |
| sum of threads | 441.16 | 52.57 | 386.09 | 46.26 |
| process | 442.29 | 54.10 | 387.22 | 47.66 |

UnityMain per Update: 2.83 ms at painter 1, 0.304 ms at painter 60. The delay
launches' `frame cost` lines report a tick of 0.25 ms, so 60 Updates of tick
plus bookkeeping account for the 18 ms/s. The threads that lose the time are
UnityMain (-151.3), UnityGfxDeviceW (-141.3), the binder threads (-38.6) and the
job workers. 339.6 of the 388.2 ms/s reduction is also present in the `none`
arm: it is Unity's own cost of rendering a camera at 60 Hz, not the painter's.

The figure is measured with the display render rate at 20 Hz and the
application paced at 1 Hz. It is the cost of that state, including whatever the
1 Hz pacing removes from the choreographer and binder threads.

## 5. The GPU figure

Coverage, FrameTiming samples against camera renders and against Updates:

- Interval 1, both arms: samples / renders = 1.000 and samples / Updates = 1.000
  in all 12 launches. The sample counter trails the render counter by 3 frames
  at every totals line.
- Interval 60, both arms: 1440 samples for 24 renders (60.0 per render) and
  samples / Updates = 1.000. Unity produces one timing record per Update, also
  for Updates that do not render.

GPU time per camera render: painter 1: 2.0225 ms [2.0174, 2.0285] (per 0.5 s
step: 1.980 to 2.084). Painter 60: 2.0264 ms [2.0026, 2.0397] (per 1 s step:
1.928 to 2.135). The per-render cost is the same at both intervals, so the
1440 records at interval 60 sum to the cost of the 24 rendered frames. That the
1416 other records carry zero is inference from the sum; the patch does not log
individual records.

Agreement with earlier sessions: 121.33 ms/s is 2.0225 ms per frame. The
decision record `the-unity-painter-is-measured-against-a-faithful-canvas.md`
gives 2.045 ms for `surfaces` at rest. Difference -0.022 ms. They agree.

The `none` floor is 0.603 ms per frame at interval 1 and 0.755 ms per render at
interval 60 (1.202 ms in the half-rate round). Painter minus floor at interval
1: 85.16 ms/s, 1.420 ms per frame.

The KGSL nodes returned "Permission denied" in every launch, so there is no
second GPU instrument. The compositor's RenderEngine estimate (histogram count
times mean, per wall second) recomputes to 238.82 / 10.71 (painter) and 238.19 /
9.15 (none), equal to `RESULTS.md`.

## 6. The picture check

`pictures/r1-painter-1-0.png` and `pictures/r1-painter-60-2.png` are the same
file byte for byte (137038 bytes, SHA-256 prefix `83f56f4047eeeed0`, 2340 x
1080). I viewed the image: it is the `surfaces` scene. The other two pictures
are the rejected portrait attempts and are identical to each other.

What it proves: a settled `surfaces` frame rendered at interval 60 is pixel
identical to one rendered at interval 1.

What it does not prove: that the picture stays on screen without rendering. The
camera rendered once per second throughout (camera age 0.913 s at the totals
line before the capture, render count 34 then 35 across it). It also says
nothing about a frame during or just after a transition, which is where the
delay of section 3 would show.

## 7. Statements in RESULTS.md that the logs do not support

1. "The 60 target and optimized pacing permit roughly 60 Updates/s and 1
   render/s." The count is right (60.006/s). The reading that the loop keeps its
   rate is not supported: totals lines are 1.000 s and 60 frames apart, so the
   Updates come in one burst per second with a gap of at least 0.5 s
   (section 2).
2. "Every willCurrentFrameRender readback was True." True and without content:
   the value is read after the interval is set to 1 (section 3).
3. The delay table's "Pairs" 9 / 9 / 11. Two of these (frames 602 and 3362) are
   the second frame of an animation whose first frame stalled, not separate
   advances.
4. The delay table's "Next present proxy ms" column (medians 53.75, 376.29,
   53.06). In at least two real pairs the next present is a buffer that was ready
   before the advance (frame 600: ready 338 ms before it). The text below the
   table says this can happen; the column still reads as a response time. The
   time to sustained presentation is 1.05 s or about 2.0 s in every real pair.
5. "Each interval 60 attempt had median frameCount delta +1. A frame count step
   could take seconds." Supported, and incomplete: it omits that the application
   had asked the compositor for 1 Hz, which is in the session's own `sf` dumps
   and logcat.
6. "No interval 60 launch reached 20 pairs within 110 s." Supported. The stated
   context omits that the target was unreachable: the pulse period was 9 to 15 s
   of real time.
7. "I would hold this policy back until the wake delay is understood." This is a
   judgement and I agree with it. The delay can be understood from the files
   that were already captured (section 3).

Statements I checked and found supported: the cost table and all paired
differences; 48.62 and 83.79; UnityMain 169.57 to 18.26 and UnityGfxDeviceW
145.99 to 4.73; "24 camera events typically accompany 1440 unique timing
records" (exactly, in all six painter rounds); the `r1-painter-60-2` GPU log
(4 readable frames, mean 2.03 ms, 236 unread, final block); round six at 30
Updates/s and 0.5 renders/s; recent present rates 58.91 / 1.000 / 59.45 / 0.917
Hz; maximum poll gap 1.228 s; clock brackets (16.65, 18.98, 19.50, 19.40 ms
medians; the text says 17 to 20); the worktree diff equals the saved patch at
base 0525198a; `DemoBuild.cs` pins Vulkan; 32 launch directories; thermal status
0 at every endpoint and 235 to 250 tenths of a degree.

Not checked (needs the phone): the APK hashes on the device and the restored
phone state.
