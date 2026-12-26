# Step 2b on the Pixel 5: an interim reading (story #1504, 2026-12-26)

**This is an interim reading. It does not rule on the criterion of epic #1441.**

- **GPU at rest, `gpuFrameTime`: the painter's mean is below the Canvas's on all three scenes**, by 0.098 ms
  (`surfaces`), 0.056 (`typography`) and 0.666 (`layout`), each more than the band, and in each of the six rounds.
- **These are `gpuFrameTime` readings and not D1 verdicts.** D1's test of the panel rate is not met on any scene at rest,
  nor on `surfaces` and `typography` in a transition. D1 then compares the `frameReady` cadence, and none was taken
  (section 3).
- **CPU at rest: no result on any scene by D1's rule.** On `surfaces` the painter's mean is 0.14 ms above the Canvas's
  and it is above in all six rounds. That is inside the band of 0.25, so it is neither a pass nor a failure.
- **CPU in a transition**: 0.33 to 0.49 ms below the Canvas on the three scenes, more than the band, from two rounds.
- **The hole opens.** Thin strokes: 0.891 ms hollow against 2.774 full-quad. Thick strokes, hollow: 1.962.
- **Pictures**: every comparison is inside its limit. **Logs**: no shader, variant or pipeline error.
- **The count of frames under the CPU values was changed twice during the session** (section 2). The verdicts are the
  same with the three usable counts. The layer's count, by which D1's tool divides, is broken in this session.

## 1. What was built

`15daf8ad` plus `applied.patch`, then `session.patch`. Unity 6000.3.23f1, release player, Vulkan, Adreno 620, 2340x1080,
rotated display at physical size. One APK, sha256
`2bc03db9234913b12117866c4c4b725387cf34a93a14bc7776b42f0bae20146d`. `DASHSCENE_RENDER_GATE` is on in this player for every
arm, the product arm and the Canvas included; the published player does not have it. The installed hash was checked after
the install and before and after each launch (`session.log`).

Battery 20.2 C before the session and 22.6 C at its end, thermal status 0 at every check, governor `schedutil`, no pause
to cool. The clocks of the GPU and of the CPU were not read.

## 2. How it was read, and what was changed on the way

- **GPU**: the mean of five 240-frame windows after the first is dropped (`raw/*/sweep-A.log`). 420 windows counted, none
  refused.
- **CPU**: the process CPU of an entry's 25 s (`raw/*/unity-cpu.md`) over the number of frames.
- **Spread**: largest round minus smallest. **Band**: the larger spread of the two sides.
- Six rounds for the painter and the Canvas at rest, two for every other arm. Even rounds have the arms and the entries
  in reverse order.

**The count of frames.** D1 divides by the compositor's frame count, and its tool (`unity-cpu.md`) by the count for the
player's layer. That count is broken in this session: it holds 667 to 1507 of about 1510 frames. The compositor's own
log says why: `timeRecords is at its maximum size[64]`. Each such line goes with about 65 frames lost, 33607 over 516
lines (`panel-rate.txt`). The rule was changed twice:

1. **19:13:30.** Step 2a's rule refuses an entry whose layer count is below 98 % of the composed frames. It had refused all
   of the first three painter launches. From then on CPU was taken over the composed frames, and an entry was refused
   outside 1450 to 1560 of them. No launch had been accepted yet. The accepted launches of round 1, `r1-painter-rest` to
   `r1-every`, were taken under this rule.
2. **19:32:23.** CPU is taken over composed plus missed frames, because the player did draw the missed ones. An entry with
   more than 5 % missed frames is refused, except in the arm `every`, which is read for the time of the cut only. By then
   the painter and Canvas launches of round 1, at rest and in a transition, had been seen. No table of differences had
   been made. All launches, those before included, are computed with this rule.

Composed plus missed is the player's own count, or at most 11 of about 1510 below it, over 100 entries
(`framecount.txt`). D1 rejects the player's own count, because a layer that presents nothing for a while makes the drawn
and the presented frames differ.

`cpu-counts.txt` has the comparison with four counts. The composed frames, the sum and the player's own count give the
same verdicts. **With the layer's count, the one of D1's tool, the verdicts at rest are the same, "no result". In a
transition `surfaces` (-0.54, band 4.99) and `typography` (+1.73, band 4.31) become "no result"**, and `layout` stays
below. Those bands show the broken count and not the renderers.

The CPU values can be compared with step 2a's: there the layer's count is 2 frames below the composed one on the scenes
and no frame was missed, a difference of 0.13 %.

**Launches not used** (`session.log`, `refused/`, `interrupted/`):

- `refused/r1-painter-rest-1`, `-2` and `-3`: refused by step 2a's rule (the first also by an error in my check of the
  graphics line, the second also by one in my check of the window lines, which looked at too few lines after a `layout`
  window). With the final rule they would have been accepted. They read 2.018 to 2.030, 1.498 to 1.500 and 1.458 to
  1.460 ms GPU, and 7.13 to 7.25, 6.87 to 7.03 and 6.71 to 6.77 ms CPU. They have no Canvas launch beside them.
- `refused/r1-rows-general-1`, `r2-rows-general-1` and `r1-every-1`: the compositor reported 578 to 710 missed frames in
  25 s, while the player drew at a steady 60 per second.
- `interrupted/`: two launches that I stopped to correct the reading script.

## 3. The scenes against the Canvas

From `tables.txt`; launches `raw/r1-` to `raw/r6-` of `painter-rest` and `canvas-rest`, `r1` and `r6` of `none-rest`, `r1`
and `r2` of the `pulse` arms.

**GPU, ms**

| scene | state | painter (spread) | Canvas (spread) | difference | band | floor | expected in design 8.5: painter / Canvas |
| --- | --- | ---: | ---: | ---: | ---: | ---: | --- |
| `surfaces` | rest | **2.038** (0.018) | **2.136** (0.044) | **-0.098** | 0.044 | 0.693 | 2.080 / 2.187 |
| `typography` | rest | **1.506** (0.036) | **1.562** (0.022) | **-0.056** | 0.036 | 0.692 | 1.564 / 1.615 |
| `layout` | rest | **1.457** (0.016) | **2.123** (0.016) | **-0.666** | 0.016 | 0.694 | 1.500 / 2.162 |
| `surfaces` | pulse | 1.984 (0.012) | 2.131 (0.090) | -0.147 | 0.090 | | |
| `typography` | pulse | 1.500 (0.040) | 1.570 (0.076) | -0.070 | 0.076; below, inside the band | | |
| `layout` | pulse | 1.433 (0.038) | 2.122 (0.036) | -0.689 | 0.038 | | |

On the GPU the band matters only for a painter above the Canvas: D1 says that a mean at or below meets the clause. All six
rows are below, five by more than the band. No row is a D1 verdict, for the reason that follows.

**The test of the panel rate.** D1 compares `gpuFrameTime` only where both renderers present at the panel rate: in every
round, at most one presented interval in a hundred above 17 ms, `averageFPS` at or above 59 and 0 dropped frames. Else
the `frameReady` cadence is the comparison. The rate (60.5 to 62.5) and the dropped frames (0) pass in every round. The
intervals do not. Share of the layer's presented intervals above 17 ms, % (`scripts/panel-rate.py`, `panel-rate.txt`,
from `raw/*/A-entry-*-sf-timestats.txt`); bold is above 1 %:

| scene | state | renderer | r1 | r2 | r3 | r4 | r5 | r6 | test |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `surfaces` | rest | painter | 0.31 | 0.21 | 0.67 | **1.70** | **1.18** | **1.42** | fails |
| `surfaces` | rest | Canvas | 0.43 | **1.26** | **1.67** | **1.83** | 0.82 | **1.04** | fails |
| `typography` | rest | painter | 0.22 | 0.40 | **1.27** | 0.99 | 0.88 | **1.03** | fails |
| `typography` | rest | Canvas | 0.40 | 0.77 | **1.50** | **1.25** | **1.42** | 0.54 | fails |
| `layout` | rest | painter | 0.07 | 0.00 | 0.91 | **1.18** | **1.12** | **1.18** | fails |
| `layout` | rest | Canvas | 0.52 | 0.67 | 0.97 | 0.92 | **1.32** | **1.18** | fails |
| `surfaces` | pulse | painter | 0.23 | **1.07** |  |  |  |  | fails |
| `surfaces` | pulse | Canvas | 0.51 | 0.97 |  |  |  |  | passes |
| `typography` | pulse | painter | 0.39 | **1.42** |  |  |  |  | fails |
| `typography` | pulse | Canvas | 0.30 | 0.59 |  |  |  |  | passes |
| `layout` | pulse | painter | 0.32 | 0.23 |  |  |  |  | passes |
| `layout` | pulse | Canvas | 0.42 | 0.23 |  |  |  |  | passes |

- **The three scenes at rest fail for both renderers. In a transition `surfaces` and `typography` fail by the painter's
  round 2. Only `layout` in a transition passes.**
- **No cadence was taken**, so this session gives no D1 verdict on the GPU for the five rows that fail. The six-row retake
  must pass this test, or take the cadence.
- The windows are 25 s and not the 10 s of D1's procedure, and they contain the change of entry.
- The layer's count is short, so its share is not exact. That does not make it too high in general: the display's own
  histogram in the same dumps, which loses no batch, has the larger share in 33 of the 54 entries of these arms and of the
  floor, and the smaller one in 17. By it the three scenes at rest fail too.
- Step 2a's scene launches have at most 0.27 %, or 0.07 % without the bucket from 17 to 18 ms (`panel-rate-2a.txt`). That
  bucket changes no verdict here.

**GPU frames that could not be read.** 8391 of 100800 counted frames have no `gpuFrameTime`, 8.3 % (`unread.txt`). They
are in some entries only, 9 to 25 % of the frames there, with both renderers and the floor. Unread frames of the 1200
counted ones, at rest:

| scene | renderer | r1 | r2 | r3 | r4 | r5 | r6 |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `surfaces` | painter | 0 | 0 | 0 | 0 | 0 | 0 |
| `surfaces` | Canvas | 0 | 252 | 0 | 241 | 0 | 279 |
| `typography` | painter | 0 | 227 | 261 | 0 | 253 | 220 |
| `typography` | Canvas | 247 | 0 | 265 | 251 | 254 | 0 |
| `layout` | painter | 266 | 0 | 257 | 0 | 248 | 0 |
| `layout` | Canvas | 284 | 0 | 240 | 0 | 274 | 0 |

The rounds with unread frames read higher: the Canvas on `surfaces` 2.152 with them and 2.119 without, and `typography`
1.514 against 1.491 (painter) and 1.569 against 1.550 (Canvas). Like with like, `typography` is at -0.054 with them and
-0.059 without, and `layout` at -0.665 and -0.667. On `surfaces` the painter has no such round; against the Canvas's
three rounds without them the difference is -0.082 and not -0.098. The signs hold.

The expectations are not acceptance values. The Canvas also reads 0.04 to 0.05 ms below its value in probe 3, so the
painter's distance below the expected values is about that of the session, not a gain.

**GPU at rest, each round, ms**

| scene | renderer | r1 | r2 | r3 | r4 | r5 | r6 |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `surfaces` | painter | 2.026 | 2.034 | 2.040 | 2.042 | 2.040 | 2.044 |
| | Canvas | 2.116 | 2.152 | 2.130 | 2.156 | 2.112 | 2.148 |
| `typography` | painter | 1.484 | 1.510 | 1.520 | 1.498 | 1.520 | 1.506 |
| | Canvas | 1.562 | 1.550 | 1.570 | 1.570 | 1.572 | 1.550 |
| | **painter minus Canvas** | -0.078 | -0.040 | -0.050 | -0.072 | -0.052 | -0.044 |
| `layout` | painter | 1.460 | 1.448 | 1.462 | 1.450 | 1.464 | 1.456 |
| | Canvas | 2.128 | 2.118 | 2.120 | 2.120 | 2.134 | 2.118 |

**`typography`**: the paired differences run from -0.078 to -0.040 with a mean of -0.056. The mean is below the Canvas and
outside the band of 0.036. The margin is small: 1.6 times the band, and 3.6 % of the Canvas's value.

**CPU per frame, ms**

| scene | state | painter (spread) | Canvas (spread) | difference | band | by D1's rule |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| `surfaces` | rest | 7.29 (0.18) | 7.15 (0.25) | +0.14 | 0.25 | **no result** |
| `typography` | rest | 6.89 (0.28) | 6.97 (0.27) | -0.08 | 0.28 | **no result** |
| `layout` | rest | 6.77 (0.37) | 6.84 (0.28) | -0.07 | 0.37 | **no result** |
| `surfaces` | pulse | 7.93 (0.03) | 8.41 (0.04) | -0.48 | 0.04 | below |
| `typography` | pulse | 7.65 (0.19) | 7.98 (0.19) | -0.33 | 0.19 | below |
| `layout` | pulse | 7.30 (0.06) | 7.79 (0.36) | -0.49 | 0.36 | below |

Floor at rest: 6.17, 6.13 and 6.21 ms.

D1's rule, from design 8.4: "A painter mean below the Canvas's by more than the band meets the clause; one above it by
more than the band fails it; a difference of the band or less, in either direction, is not a result either way, and the
table says so."

**CPU at rest, painter minus Canvas, each round, ms**

| scene | r1 | r2 | r3 | r4 | r5 | r6 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `surfaces` | +0.02 | +0.20 | +0.09 | +0.07 | +0.22 | +0.22 |
| `typography` | -0.04 | +0.03 | +0.05 | -0.23 | -0.02 | -0.27 |
| `layout` | -0.01 | +0.08 | -0.01 | -0.15 | -0.16 | -0.18 |

**`surfaces` has the painter above the Canvas in six rounds of six.** The band rule gives no result, but the sign is the
same each time, so the next session should expect a painter that costs more CPU there at rest. The same holds with the
player's own count (+0.125, six of six). With the composed frames only it is +0.081, with two rounds of six below.

The bands are wider than step 2a's (0.05 to 0.07), from six rounds in place of two.

## 4. Draws and programs

Read back from the painter in every launch (`tables.txt`, "draws and runs").

| entry | step 2a | expected | now, on the phone | runs |
| --- | ---: | ---: | ---: | --- |
| `surfaces` | 18 | 19 | **19** | solid 5, stroke 5, linear 2, radial 2, angular 2, diamond 1, text 2 |
| `typography` | 12 | 12 | **12** | solid 4, square 1, text 7 (one of them with one clip box) |
| `layout` | 3 | 4 | **4** (2 in part of a transition) | solid 2, square 1, stroke 1 |
| K400 | 1 | | 1 | general 1 |
| 33 rows | | | 66 | square 33, text 33 |

**`typography` draws 12 on the phone, not the Mac's 13.** The Mac's readback (`<out>/task-10`) has two text runs with one
clip box, and the phone has one. The other runs are equal. Why the Mac has one more was not looked for.

A stroke run draws 24 vertices an instance. No scene has a stroke run with one clip box, so the hollow side of the picture
comparison is the product arm on the scenes.

## 5. The hole

GPU, ms (spread), two rounds, `raw/r*-strokes-hollow` and `-full`. Both documents have the same 16 boxes of 620x380.

| document | hollow | full-quad | difference |
| --- | ---: | ---: | ---: |
| thin, 8 px | 0.891 (0.002) | 2.774 (0.000) | **-1.883** |
| thick, 200 px | 1.962 (0.008) | 2.763 (0.006) | -0.801 |
| thin minus thick | **-1.071** | +0.011 | |

Both conditions are met by far more than the larger spread, 0.008: **the hole opens**. The full-quad arm draws with the
general program (its readback says `General` with 6 vertices), so its column differs by the program as well as by the
hole. The comparison of thin with thick, both hollow, has one program and is the one that isolates the hole.

## 6. One-layer documents, and the 33 rows

| reading | painter or product | Canvas or General | difference | band |
| --- | ---: | ---: | ---: | ---: |
| G1, GPU, against the Canvas | 1.020 | 1.012 | +0.008 | 0.036, no result |
| A6, GPU, against the Canvas | 2.508 | 2.539 | -0.031 | 0.018 |
| 33 rows, GPU, product against `General` | 1.632 | 1.746 | -0.114 | 0.012 |
| 33 rows, CPU, product against `General` | 7.74 | 7.72 | +0.01 | 0.11, no result |

G1 was 1.240 and A6 2.996 in step 2a. The 33 rows keep 66 draws in both arms, so the 0.114 ms is the program and not the
number of draws.

## 7. Time of the cut

Microseconds per call of `BrgPainter.Draw`, mean of the windows after the first (spread), two rounds.

| entry | state | `DrawRouting.CutRuns` | step 2a | with materials | step 2a | largest call |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| `surfaces` | every frame, rest | 20.5 (0.4) | 17.2 | 25.5 (0.4) | 22.6 | 107 |
| `typography` | every frame, rest | 62.4 (6.4) | 53.4 | 66.8 (6.3) | 58.9 | 159 |
| `layout` | every frame, rest | 18.8 (1.2) | 15.4 | 22.8 (1.3) | 19.6 | 116 |
| 33 rows | every frame, rest | 87.3 (7.1) | | 96.0 (6.7) | | 293 |
| K400 | every frame, rest | 59.4 (2.5) | 40.0 | 62.6 (3.3) | 43.2 | 154 |
| `surfaces` | pulse | 22.5 (0.1) | 17.9 | 27.5 (0.1) | | 111 |
| `typography` | pulse | 74.3 (1.0) | 59.1 | 78.6 (0.5) | | 722 |
| `layout` | pulse | 20.5 (0.0) | 14.9 | 23.6 (0.6) | | 120 |

**The cut costs more than in step 2a on every entry**, by 3 to 19 us a call at rest and 5 to 15 us in a transition. It is
another session. **The likely cause, not tested, is the change of `DrawRouting.CutRuns` on this branch**: it now reads the
four corner radii of each solid and the type of each gradient, and chooses among three cuts in one walk. The 33 rows and K400 have no reading in a transition: `-pulse` moves the scenes
only. A settled document is cut once and not on each
frame, and 3 us is 0.05 % of the CPU of a frame. So this cannot explain the +0.14 ms on `surfaces` at rest.

## 8. Pictures

From `pictures.txt` (`scripts/compare-shots.sh`).

| comparison | limit | `surfaces` | `typography` | `layout` | documents |
| --- | --- | --- | --- | --- | --- |
| hollow against full-quad | 1 level | 27 px, 1 level | equal | 208 px, 1 level | thin 1942 px, thick 2554 px, stroke fixture 2188 px (`LoopForOneBox`): 1 level; the rest equal |
| full-quad against step 2a | 200 px, 2 levels | equal | **equal** | equal | |
| product against a second launch | none set | equal | equal | equal | equal |

`edges.py` on `layout`: exit 0, 0 of 10 edges above 0.015. Seam rows of `surfaces`: 0 pixels differ from step 1.
**`typography`: 0 pixels differ from step 2a on the phone.** The 3 glyph-edge pixels of the Mac do not appear here.

## 9. First windows and logs

First windows: `first.txt` and `issue-1513.md`. `shader-log-search.txt` covers 52 device logs: no shader compile or link
error, no missing variant and no pipeline error. The allocator errors (`AdrenoUtils`, `qdgralloc`, `Gralloc4`) appear in
the same number with the painter, the Canvas and the floor. The one Unity error is the refusal that `refuse-cut` asked for.
The search by process found no player in the log of `refuse-entries`, whose player stops before it names its renderer; it
draws nothing.
No validation layer was on, so the absence of a validation line proves nothing.

## 10. The phone

Restored: physical size, auto-rotate 0, `user_rotation` 0, player stopped, launcher in front, step 2a's APK
(`c9c187ba...`) installed again and its hash checked. `phone-initial-state.txt` and `phone-final-state.txt` differ in
temperature, uptime, load, log contents and the APK's install path. The application's data was cleared, and the device log
was cleared; neither can be put back.

## 11. The missed frames: what differs from step 2a

The compositor missed no frame in step 2a's scene launches. Here it missed 0 to 19 an entry in the accepted launches of
round 1, 0 to 56 in round 2 and 12 to 50 from round 3 on, and in three refused launches nearly every second frame. Its own
frame also took longer: 10.2 to 11.1 ms on the scenes, against 9.5 to 9.8 (`panel-rate.txt`, `panel-rate-2a.txt`).
**The cause is not verified.** What the logs say of each candidate:

| candidate | what the logs say | state |
| --- | --- | --- |
| the painter | the floor, which draws nothing, missed 43, 34 and 20 frames in round 6 | not needed for it |
| 25 s windows | step 2a used the same 25 s | ruled out as a difference |
| `-draw-every-frame` | not in the arguments of the arms at rest and in a transition | ruled out for them |
| a restart of the phone | uptime 5 d 1:41 and, 30 h 11 min later, 6 d 7:52 | ruled out |
| heat | 20 to 23 C and thermal status 0; step 2a was warmer | ruled out |
| another application opened by a person | no start of another activity in a log | ruled out |
| `DASHSCENE_RENDER_GATE` and the session patch | one APK in all rounds, so they do not explain the rise; they can add to the level | open |
| three entries a launch in place of eight | differs from step 2a | open |
| Google Play's game service | it starts a game session with an overlay at each of the 32 launches, and never in step 2a's logs. The compositor's dumps name no layer of it | **open** |
| the phone's network after its reconnection | lines about Wi-Fi networks in this session and none in step 2a's; the phone's clock was wrong then (January 2024) and is right now | **open** |

## Measured

- Every number in sections 3 to 9, on one phone, with one APK, in one session.
- The painter's `gpuFrameTime` mean at rest is below the Canvas's on the three scenes, by more than the band.
- D1's test of the panel rate fails on five of the six rows.
- CPU at rest has no result on any scene; on `surfaces` the painter is above in six rounds of six.
- The hole opens. The phone draws `typography` in 12 draws. The pictures are inside their limits.

## Inferred

- That the hole, and not something else in the document, makes thin cheaper than thick: from equal boxes, one program and
  the full-quad arm, where the two differ by 0.011 ms.
- That composed plus missed is the right count for CPU: from its agreement with the player's own count.
- That a full record list loses about 65 frames of the layer's count: from the log line and the arithmetic.
- That the painter's distance below design 8.5's values belongs to the session: from the Canvas's equal shift.
- That the 0.114 ms of the 33 rows is the program: both arms have the same draws and instances.

## Not verified

- The clocks of the GPU and the CPU, and whether they were equal for the two renderers.
- Why `surfaces` costs the painter more CPU at rest, and why the bands are wider than in step 2a.
- The `frameReady` cadence.
- What makes the compositor miss frames (section 11).
- That the change of `CutRuns` makes the cut slower than in step 2a, and why the Mac has one more text run on `typography`.
- A player without `DASHSCENE_RENDER_GATE`, and any other phone.
- Which program a slow first frame belongs to (`issue-1513.md`).
- Vulkan validation.

## To repeat it

`scripts/build.sh`, `scripts/start.sh`, `scripts/rounds.py 1,2,3,4,5,6 <battery C>`, `scripts/compare-shots.sh`. Then
`scripts/report.py > tables.txt`, `first.py > first.txt`, `framecount.py raw/r* refused/* > framecount.txt`, `shortage.py`
with the same arguments, `cpu-counts.py > cpu-counts.txt`, `unread.py > unread.txt`,
and `panel-rate.py raw > panel-rate.txt` (for step 2a: its session directory, into `panel-rate-2a.txt`).
