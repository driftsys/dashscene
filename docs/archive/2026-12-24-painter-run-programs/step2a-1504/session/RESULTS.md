# Step 2a on the Pixel 5: an interim reading (story #1504, 2026-12-25)

**This is an interim reading. It does not rule on the criterion of epic #1441**, which waits for step 2b.

- **GPU at rest is below step 1 on all three scenes**: 2.70, 1.73 and 1.65 ms, against 6.92, 2.99 and 3.73.
- **Against the Canvas at rest**: `layout` is 0.52 ms below, `typography` 0.11 ms above, `surfaces` 0.52 ms above.
- **How much of that is the new cut**: 29 %, 45 % and 33 % of the gain since step 1. The rest is present without it
  (section 1).
- **CPU per frame**: at rest there is no firm result on any scene. `typography` is 0.12 ms below the Canvas in the
  interleaved pair, but other launches of the same scene reach the Canvas's value. In a transition all three are 0.50 to
  0.76 ms below.
- **CPU per draw, two rates**: about 10.8 us on K400, and about 22 us per extra draw on `surfaces`, where the
  attribution to draws is an inference (section 6). 64, 128 and 256 draws cost 0.69, 1.39 and 2.77 ms at the first rate and 1.42, 2.83 and 5.67 ms at the second. A draw also
  costs 8.2 us of GPU time on K400.
- **Pictures**: every comparison is inside its limit.

## What was built and how it was read

`e4281870` plus `applied.patch` and `session.patch`; no shader is changed (`README.md`). Unity 6000.3.23f1, one APK,
sha256 `c9c187ba3fd33f1cf2eaf2fa94299c02338444872c0b1cc89ca3d8b2f41f99df`. Pixel 5, Adreno 620, Vulkan, 2340x1080,
rotated display at physical size. The installed hash was equal to the built one before and after each launch.

A GPU reading is the mean of five 240-frame windows after the first is dropped (`r*/sweep-A.log`). A CPU reading is
process CPU per presented frame (`r*/unity-cpu.md`). Every value is the mean of two rounds, the second in reverse
order. Spread is the difference between the rounds. Governor `schedutil` and cores 0 to 7 online were recorded before
and after each launch, not during it. The sampled thread, the activity's own, was mostly on core 6 or 7
(`check-cores.txt`). On the scenes it was on core 0 for `surfaces` in `r2-painter-pulse`, `r1-none-rest`,
`r1-clip-product`, `r1-clip-noneloop` and both rounds of `rest-unbounded`, and for `layout` in `r1-clip-noneloop`. It
was on core 1 for `typography` in `r2-every-unbounded`.

## 1. The six rows

From `six.txt`; launches `r1-` and `r2-` of `painter-rest`, `painter-pulse`, `canvas-rest`, `canvas-pulse` and
`none-rest`. Battery 27.5 to 28.3 C (`session.log`).

**GPU frame time, ms (spread)**

| scene | state | painter | Canvas | painter minus Canvas | ratio | floor, at rest |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| `surfaces` | rest | 2.698 (0.020) | 2.178 (0.004) | +0.520 | 1.24 | 0.708 (0.004) |
| `surfaces` | pulse | 2.654 (0.000) | 2.164 (0.004) | +0.490 | 1.23 | |
| `typography` | rest | 1.728 (0.024) | 1.622 (0.000) | +0.106 | 1.07 | 0.702 (0.000) |
| `typography` | pulse | 1.752 (0.036) | 1.647 (0.034) | +0.105 | 1.06 | |
| `layout` | rest | 1.648 (0.004) | 2.170 (0.000) | -0.522 | 0.76 | 0.703 (0.002) |
| `layout` | pulse | 1.628 (0.024) | 2.186 (0.004) | -0.558 | 0.74 | |

**Process CPU per presented frame, ms (spread)**

| scene | state | painter | Canvas | difference | band | floor, at rest |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| `surfaces` | rest | 7.20 (0.07) | 7.24 (0.02) | -0.04 | 0.07, no result | 6.47 (0.02) |
| `surfaces` | pulse | 7.88 (0.01) | 8.65 (0.08) | -0.76 | 0.08 | |
| `typography` | rest | 6.92 (0.04) | 7.04 (0.03) | -0.12 | 0.04, no firm result, see below | 6.36 (0.02) |
| `typography` | pulse | 7.72 (0.03) | 8.23 (0.01) | -0.50 | 0.03 | |
| `layout` | rest | 6.80 (0.04) | 6.79 (0.05) | +0.01 | 0.05, no result | 6.37 (0.02) |
| `layout` | pulse | 7.26 (0.06) | 7.91 (0.01) | -0.65 | 0.06 | |

**`typography` at rest is 0.12 ms below the Canvas in the interleaved pair, and that is not firm.** The same document at
rest, with the same 12 runs, was read in four more painter launches, the two `clip-product` and the two
`rest-unbounded` ones. The table puts them beside the interleaved pair, `painter-rest` and `canvas-rest`
(`check-rates.txt`):

| launches | CPU, ms, round 1 / round 2 | battery, C |
| --- | --- | --- |
| `painter-rest` | 6.90 / 6.94 | 27.5 to 28.3 |
| `clip-product` | 6.94 / 6.99 | 32.1 to 33.8 |
| `rest-unbounded` | 7.02 / 7.01 | 30.5 to 33.9 |
| `canvas-rest` | 7.05 / 7.02 | 27.8 to 28.2 |

The painter's values cover 0.12 ms, the size of the difference, so the two-round band of 0.04 is too narrow. The four
added launches were on a warmer phone and were not interleaved with the Canvas, so they do not show equality either. The
three differences in a transition are 0.50 ms or more and stand.

**At rest, against what was expected**

| scene | this session | step 1 | difference | probe arm XC | difference |
| --- | ---: | ---: | ---: | ---: | ---: |
| `surfaces` | 2.698 | 6.923 | -4.225 | 3.123 | -0.425 |
| `typography` | 1.728 | 2.988 | -1.260 | 1.567 | **+0.161** |
| `layout` | 1.648 | 3.734 | -2.086 | 1.504 | **+0.144** |

Every difference from the probe is above the spread. The Canvas and the floor moved by at most 0.018 ms from the
probe's values. That the phone does not account for the differences is an inference from those two controls. The
conditions were not the same (`<lanes>/probe2-1504/RESULTS.md`): the probe's battery was at 19.7 to 21.5 C, its arms were
switched inside one launch, with one launch per entry, and a reading was the mean of four windows, not five. The GPU
clock was read in neither session.

What the documents show (`six.txt`):

- A solid pixel costs more than in the probe. A6, six full layers, reads 2.996 ms against 2.582 for XC and 2.575 for
  the Canvas. Above the floor that is 0.31 ms per megapixel, against 0.25 for the Canvas. The area is 1.2312 Mpx a layer,
  which the probe took from its screenshots; it was not measured again. These two rates are from A6 only. The documents
  with one layer show a smaller difference: S1 0.283 against 0.266, and RR1 0.283 against 0.275 (`check-rates.txt`).
- A linear gradient costs less: G1 reads 1.240 ms against 1.508.
- The cause of either was not looked for. The solid program is where `typography` and `layout` could still gain.

**Where the gain since step 1 comes from** (GPU at rest, ms; `check-rates.txt`)

| scene | step 1 | this build, bound 0 | this build, product | gain without the new cut | gain of the runs |
| --- | ---: | ---: | ---: | ---: | ---: |
| `surfaces` | 6.923 | 3.942 | 2.698 | 2.981 (71 %) | 1.244 (29 %) |
| `typography` | 2.988 | 2.292 | 1.728 | 0.696 (55 %) | 0.564 (45 %) |
| `layout` | 3.734 | 2.337 | 1.648 | 1.397 (67 %) | 0.689 (33 %) |

**More than half of the gain on each scene is present with every run on the general program**, so it comes from the other
changes between the two builds. The runs, with their programs and clip states, add the last column. Step 1 is from
another session (`<step1>/confirm/RESULTS.md`), and bound 0 is from later rounds than the product column, on a warmer
phone. The unbounded launches of those later rounds read 2.711, 1.758 and 1.648, within 0.03 ms of the product column.

## 2. Draws, clip states and programs (item B)

Read back from the painter (`[session] runs` lines). No run had a material with other keywords than its own.

| entry | draws before / probe / now | none | one box | loop | runs per program | bound of 64 crossed |
| --- | --- | ---: | ---: | ---: | --- | --- |
| `surfaces` | 4 / 18 / **18** | 84 in 16 runs | 4 in 2 | 0 | solid 5, gradient 6, stroke 5, text 2 | no |
| `typography` | 11 / 12 / **12** | 392 in 11 runs | 1 in 1 | 0 | solid 5, text 7 | no |
| `layout` | 1 / 3 / **3** | 91 in 3 runs | 0 | 0 | solid 2, stroke 1 | no |
| K400 | 1 / - / **1** | 400 in 1 run | 0 | 0 | general 1 | **yes** |

- `typography` has the 392 "none" instances and 12 draws that were expected. The other instance is in the one-box
  state and not in the loop, because it has one box and Task 6b added that state after the expectation was written.
- Under `-pulse 0.5`, `layout` changes between 3 runs and 1. The other two scenes keep their number of runs.

## 3. Pictures (items C and the brief's step 1)

From `pictures.txt`. Limit: 200 pixels per picture and 2 levels.

| comparison | `surfaces` | `typography` | `layout` | S1, RR1, G1, A6 |
| --- | --- | --- | --- | --- |
| step 1 against product arguments | 23 px, 1 level | 60 px, 2 levels | 3 px, 1 level | equal |
| product against a second launch of it | equal | equal | equal | equal |
| product against `none-as-loop` | equal | equal | equal | equal |
| product against `onebox-as-loop` | 4 px, 1 level | equal | equal | equal |
| product against bound 0, every run general | 4 px, 1 level | equal | equal | equal |

- `edges.py` on `layout`: exit 0, 0 of 10 edges above 0.015.
- K400 with bound 0 and without a bound: equal.
- The 4 pixels are (1234,515), (1191,563), (1222,717) and (1543,706). Each lies on the edge of a circular clip.
- **The seams of the two angular gradients**: 0 of 1016 and 0 of 776 pixels differ from step 1, in the 8 rows about
  each seam: y 335 to 342 over 127 px, and y 617 to 624 over 97 px. The same holds with bound 0. Script
  `scripts/seams.py`, output `check-seams.txt`.
- `none-as-loop` gives identical pictures, so on this phone the "none" state changes no pixel of these entries.

## 4. Vulkan (item D)

`scripts/logsearch.sh` read the whole device log of the first launch of each renderer after the installation, with the
app's data cleared, and of the six picture launches: `shader-log-search.txt`. It searches the player's process for
shader, pipeline, variant, compile, link and Vulkan errors, and for every line of error level.

- **No shader compile or link error, no missing variant and no pipeline error.** Strict variant matching was on in the
  build. No picture is pink: seven are within 2 levels of step 1, and K400 was looked at.
- "Local keyword DS_... doesn't exist in the shader" appears four times per text run, once per entry. Its stack trace
  names the session's own keyword readback.
- The allocator errors (`AdrenoUtils`, `qdgralloc`, `Gralloc4`) appear in the same number with the Canvas.
- No validation layer was on, so the absence of a validation line proves nothing.

## 5. GPU cost of the clip states (item E)

From `clip.txt`, launches `r*-clip-*`, painter at rest, two interleaved rounds, ms (spread). Battery 32.1 to 35.2 C,
with thermal status 1 during `r2-clip-oneloop` and at the start of `r2-clip-noneloop`.

| scene | product | one box drawn with the loop | difference | "none" drawn with the loop | difference |
| --- | ---: | ---: | ---: | ---: | ---: |
| `surfaces` | 2.700 (0.020) | 2.859 (0.002) | **+0.159** | 3.196 (0.004) | **+0.496** |
| `typography` | 1.764 (0.008) | 1.749 (0.022) | -0.015, no result | 2.084 (0.000) | **+0.320** |
| `layout` | 1.654 (0.012) | 1.647 (0.002) | no such instance | 1.889 (0.014) | **+0.235** |

So the one-box state gains 0.16 ms on `surfaces` and nothing that can be measured on `typography`, where it holds one
glyph. `layout` has no clip in its document, so its last column is the cost of an empty loop, not a gain of the clip key.

## 6. CPU and GPU cost per draw, and the bound (item G)

From `draws.txt`, launches `r*-rest-*` and `r*-every-*`. K400: 400 instances whose kinds alternate, 1 draw with bound 0
and 400 draws without a bound. Difference 399 draws. Battery 30.2 to 33.9 C.

| K400, painter at rest | bound 0 | no bound | per draw | lowest to highest pair |
| --- | ---: | ---: | ---: | --- |
| CPU, ms | 6.75 (0.18) | 11.07 (0.12) | **10.83 us** | 10.45 to 11.20 |
| CPU with a draw on every frame, ms | 7.21 (0.03) | 11.38 (0.01) | **10.45 us** | 10.40 to 10.50 |
| GPU, ms | 0.795 (0.030) | 4.085 (0.014) | **8.2 us** | 8.19 to 8.30 |
| GPU with a draw on every frame, ms | 0.760 (0.004) | 4.039 (0.010) | **8.2 us** | 8.20 to 8.24 |

| draws | CPU at 10.83 us | GPU at 8.2 us |
| ---: | ---: | ---: |
| 64 | 0.69 ms | 0.53 ms |
| 128 | 1.39 ms | 1.05 ms |
| 256 | 2.77 ms | 2.10 ms |

- These costs come back on every frame, also at rest, because the render pass issues every draw each frame.
- Each draw of K400 changes the material, so this is the rate for alternating kinds. The nodes are 12 px wide, so their
  pixels are a small part of the GPU difference; that part was not separated.
- **`surfaces` shows a higher rate.** Its 18 draws cost 0.31 ms more CPU than its 4 (7.22 against 6.91, spreads 0.02 and
  0.08). Per extra draw, over 14 draws (`check-rates.txt`):

| `surfaces` against bound 0 | rounds | per extra draw | extreme pairs | 64 / 128 / 256 draws |
| --- | --- | ---: | --- | --- |
| no bound, at rest | 2 against 2 | **22.1 us** | 18.6 to 25.7 | 1.42 / 2.83 / 5.67 ms |
| no bound, draw on every frame | 1 against 2 | 22.5 us | 17.9 to 27.1 | 1.44 / 2.88 / 5.76 ms |
| product, draw on every frame | 2 against 2 | 25.4 us | 16.4 to 34.3 | 1.62 / 3.25 / 6.49 ms |

- **That the extra time on `surfaces` belongs to the draws is an inference.** The number of materials also changes, from 3
  to 6. The pair at rest also differs in the core of the sampled thread: core 0 in both rounds without a bound, core 7 in both
  rounds with bound 0. The pairs with a draw on every frame had it on core 6 or 7 on both sides, and give a similar rate
  (`check-cores.txt`).
- The clock of the threads was not recorded. Under `schedutil` a heavier scene may run at a higher clock and so read a
  lower CPU time per draw. That could make K400's rate too low for a light scene. It was not tested.
- `layout` with a draw on every frame reads 0.08 ms lower without a bound, with 2 more draws. That is inside the spread
  (0.08), so it is no result. `typography` differs by one draw and gives no result either.
- What the runs save on the GPU, bound 0 against no bound: `surfaces` 3.942 to 2.711 ms, `typography` 2.292 to 1.758,
  `layout` 2.337 to 1.648. K400 loses 3.29 ms.
- **No scene crosses the bound with product arguments.** The largest needs 18 runs. K400 crosses it.

The value of `MostOrderedRuns` is the controller's to revise.

## 7. CPU cost of the cut (item F)

**The unit is microseconds per call of `BrgPainter.Draw`**: one whole cut of the frame (`RoutingTicks / Cuts`), not a cost
per draw call. Mean of the windows after the first, two rounds, with a draw on every frame (`draws.txt`; K400 without a
bound also in `check-rates.txt`). "Cut" is `DrawRouting.CutRuns`, with the clip test. "With materials" adds the lookup of
each run's material.

| entry | cut, new | cut, bound 0 | with materials, new | with materials, bound 0 | whole `BrgPainter.Draw`, new |
| --- | ---: | ---: | ---: | ---: | ---: |
| `surfaces`, product | 17.2 (1.1) | 16.3 (0.0), no result | 22.6 (2.4) | 19.8 (0.3) | 260 |
| `typography`, product | 53.4 (0.7) | 31.1 (0.1) | 58.9 (0.8) | 35.6 (0.6) | 419 |
| `layout`, product | 15.4 (0.0) | 21.2 (0.3) | 19.6 (0.0) | 24.8 (0.2) | 236 |
| K400, product, over the bound | 40.0 (0.4) | 33.3 (0.5) | 43.2 (0.5) | 36.3 (0.6) | 362 |
| K400, no bound, 400 runs | 38.9 (0.4) | 33.3 (0.5) | 70.6 (0.3) | 36.3 (0.6) | 350 |

- On `surfaces` the difference of the cut, 0.9 us, is inside the spread of 1.1. With materials it is 2.8 against a
  spread of 2.4.
- The new cut adds at most 0.023 ms per drawn frame on the scenes (`typography`), and 0.034 ms on K400 without a bound,
  most of it the lookup of 400 materials. A settled document is cut once.
- With bound 0 a frame is cut twice: the first cut stops as soon as it has more runs than the bound. K400 with product
  arguments also starts twice, and stops the first cut at run 65. This is read from the code (`TryCut` returns false
  once `into.Count > most`). It would explain why `layout` is dearer with bound 0, but was not measured separately.
- Under `-pulse 0.5` the cut costs 18.1 / 17.7, 58.1 / 60.0 and 15.2 / 14.6 us per call on the three scenes
  (rounds 1 / 2).

## 8. The first window of an entry

Longest interval between two updates in the first 240 frames, after the frame that loads the entry, ms. From the
`[session] first window` line, which every launch has (`scripts/checks.py first`, output `check-first.txt`). Launches in
the order they ran. Bold: 34 ms or more, at the first frame after the load. `*-pulse` and `first-*` launches ran with
`-pulse 0.5`, the others at rest.

| launch | `surfaces` | `typography` | `layout` | S1 | RR1 | G1 | A6 | K400 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `first-painter` | **41.5** | **44.0** | 17.7 | 18.7 | 17.8 | 18.0 | 18.2 | **50.2** |
| `first-canvas` | **34.0** | 17.5 | 17.6 | 17.8 | 17.6 | 19.2 | 17.6 | 18.7 |
| `shots/product` | **40.9** | **35.4** | 17.6 | 17.8 | 17.7 | 17.7 | 17.6 | **49.8** |
| `shots/none-as-loop` | **43.2** | **36.8** | 17.4 | 17.5 | 17.9 | 17.8 | 18.0 | **45.6** |
| `shots/onebox-as-loop` | **41.7** | **51.8** | 17.9 | 17.7 | 17.7 | 17.8 | 18.2 | **46.3** |
| `shots/bound0` | **52.1** | **40.6** | **39.3** | **38.3** | 17.5 | 17.7 | 18.5 | 17.5 |
| `shots/unbounded` | **41.2** | **34.2** | 18.7 | 17.8 | 17.7 | 17.6 | 17.9 | 20.8 |
| `shots/product-2` | **44.2** | **44.2** | 17.7 | 18.4 | 17.5 | 17.6 | 19.2 | **46.7** |
| `r1-painter-rest` | **41.4** | **35.5** | 19.0 | 18.9 | 17.9 | 19.6 | 18.8 | **43.0** |
| `r1-painter-pulse` | **40.8** | **38.0** | 18.7 | 18.1 | 18.4 | 17.6 | 18.9 | **44.7** |
| `r1-canvas-rest` | 28.4 | 18.4 | 17.9 | 17.7 | 17.9 | 17.7 | 17.9 | 18.5 |
| `r1-canvas-pulse` | 29.4 | 19.0 | 18.1 | 17.9 | 18.7 | 18.0 | 19.2 | 18.5 |
| `r1-none-rest` | 19.1 | 18.3 | 18.8 | 17.8 | 18.7 | 18.7 | 19.0 | 17.7 |
| `r2-none-rest` | 19.0 | 18.5 | 19.3 | 19.3 | 18.2 | 18.2 | 18.0 | 18.2 |
| `r2-canvas-pulse` | 21.6 | 18.0 | 18.0 | 18.6 | 18.6 | 17.6 | 17.9 | 18.6 |
| `r2-canvas-rest` | **34.6** | 17.9 | 18.8 | 18.9 | 18.8 | 18.8 | 18.2 | 18.7 |
| `r2-painter-pulse` | **40.5** | **35.9** | 18.1 | 18.5 | 18.4 | 19.5 | 17.8 | **42.9** |
| `r2-painter-rest` | **40.7** | **35.4** | 18.4 | 18.2 | 18.8 | 18.3 | 19.6 | **47.5** |
| `interrupted/r1-clip-product` | **41.8** | **35.9** | 17.9 | 17.9 | 18.6 | 17.7 | 18.5 | - |
| `interrupted/r1-clip-oneloop` | **51.5** | **51.7** | 19.2 | 17.8 | 18.4 | 17.8 | 18.5 | **42.0** |
| `interrupted/r2-clip-noneloop` | 22.4 | 18.5 | 18.2 | 17.9 | 18.5 | 17.8 | 18.5 | **41.1** |
| `interrupted/r1-rest-bound0` | **49.3** | **52.9** | **40.8** | **37.2** | 18.2 | 19.6 | 18.2 | 18.6 |
| `interrupted/r1-every-bound0` | **52.8** | **44.9** | **49.2** | **37.9** | 18.7 | 19.2 | 18.9 | 19.7 |
| `interrupted/second/r1-clip-product` | 19.4 | 17.7 | 17.7 | 17.8 | 19.1 | 17.9 | 18.1 | **45.4** |
| `interrupted/third/r1-clip-product` | 23.5 | - | - | - | - | - | - | - |
| `r1-clip-product` | 23.3 | 18.1 | 18.9 | 18.5 | 17.8 | 18.7 | 18.3 | **44.9** |
| `r1-clip-noneloop` | 22.6 | 17.8 | 18.8 | 18.9 | 17.9 | 18.0 | 18.4 | **44.3** |
| `r1-clip-oneloop` | **52.1** | **49.2** | 18.2 | 18.1 | 18.1 | 18.3 | 18.6 | **42.5** |
| `r2-clip-oneloop` | **63.1** | **50.6** | 18.9 | 18.9 | 17.9 | 18.8 | 19.4 | **43.2** |
| `r2-clip-noneloop` | 22.7 | 17.9 | 19.0 | 18.3 | 18.6 | 18.3 | 18.2 | **41.0** |
| `r2-clip-product` | 22.7 | 18.4 | 17.8 | 18.5 | 18.7 | 18.2 | 18.1 | **49.0** |
| `r1-rest-bound0` | **52.4** | **44.8** | **44.2** | **37.6** | 17.8 | 17.6 | 18.4 | 18.7 |
| `r1-rest-unbounded` | 22.8 | 18.0 | 17.9 | 17.5 | 18.6 | 17.8 | 18.6 | 21.2 |
| `r1-every-bound0` | **51.8** | **45.2** | **48.3** | **42.7** | 18.7 | 18.7 | 19.1 | 17.8 |
| `r1-every-unbounded` | 21.4 | 18.7 | 19.3 | 18.4 | 18.6 | 18.0 | 17.9 | 20.8 |
| `r1-every-product` | 19.7 | 18.0 | 18.8 | 18.1 | 18.4 | 18.6 | 20.0 | **46.8** |
| `r2-every-product` | 18.3 | 18.0 | 17.7 | 18.2 | 18.0 | 19.4 | 17.9 | **38.4** |
| `r2-every-unbounded` | 21.2 | 18.9 | 17.8 | 18.0 | 18.1 | 18.3 | 18.4 | 21.0 |
| `r2-every-bound0` | **50.0** | **45.0** | **48.6** | **41.1** | 18.9 | 18.6 | 18.6 | 18.9 |
| `r2-rest-unbounded` | 19.3 | 18.2 | 18.6 | 18.1 | 18.7 | 18.0 | 18.4 | 20.9 |
| `r2-rest-bound0` | **51.5** | **40.4** | **43.5** | **44.0** | 18.0 | 18.1 | 18.1 | 17.9 |

**What the table shows**

- The painter's long frame is the first one after the load. It is present at rest too, so a transition is not needed.
- **`surfaces` and `typography` with product arguments**: present in each launch up to 13:31 (`first-painter`,
  `shots/product`, `shots/product-2`, `painter-rest`, `painter-pulse`, the first `r1-clip-product`), at 35 to 44 ms.
  **Absent in every later one**: in the later clip and draw rounds (from 13:50) 18.3 to 23.3 ms on `surfaces` and 18.0 to 18.9 on `typography`,
  with product arguments and without a bound.
- `none-as-loop` changes in the same way: present in its picture launch, absent from 13:38 on.
- **`onebox-as-loop` and bound 0 keep it in every launch**, also in the final rounds: 49 to 63 ms and 40 to 52 ms on
  those two scenes. So the later launches did not lose it in general. Bound 0 also has it on `layout` and S1. That would
  fit a new variant of the general program for each (clip loop or not, strokes or not), but the variants were not read
  back, so this is an inference.
- **K400 with product arguments has it in every launch**, 38 to 50 ms. K400 is then the first entry that draws with the
  general program.
- **K400 does not have it when that program has already drawn** (`*-bound0`: 17.5 to 19.7 ms), **nor when it draws only
  with programs that earlier entries used** (`*-unbounded`: 20.8 to 21.2 ms, not at the first frame).
- The Canvas has one on `surfaces` in some launches only (21.6 to 34.6 ms), and none elsewhere. `none` has none.
- The compositor reported 0 dropped frames for each entry of the pulse rounds, for both renderers. An interval of 40 ms
  still covers more than two refreshes.
- The loading frame itself is shorter with the painter on `typography` (32 to 37 ms against 69 to 74, under the pulse).

**The session does not explain why the product launches lost it.** Pipeline creation at the first use of a program is an
inference. The K400 lines support it; no log line names it. Candidates for the change, none tested:

- **A pipeline cache that lasts between launches.** The last product launch with the long frame is that of 13:31, and
  the next product launch, at 13:50, has none; `none-as-loop` has none from 13:38. No product launch ran in between,
  so the session bounds the change no closer than 13:31 to 13:50. The launch
  of 13:31 is the only one in the table that a person sent to the background; the scripts stopped the others with
  `am force-stop`. If a cache is written when the player leaves the foreground, it would hold the programs of the
  product scenes and not the general program, because K400 was not reached. That does not explain `none-as-loop`, which
  draws other materials than that launch and lost the long frame too.
- **The app data clear.** `pm clear` ran once, after the installation of this APK and before `first-painter` at
  12:42:20. `session.log` has no line for the clear or for the installation. It shows the same installed hash before and
  after each launch, and no script that ran afterwards clears data or installs. So neither happened between the launches
  with the long frame and those without it.

Whether step 1 had the same pause was not measured.

## 9. Refused readings and interruptions

- **Someone used the phone at 13:34 host time.** The log of the first `r1-clip-product` shows a swipe up and then
  the native demo app opened from the recent apps. That reading is refused. The script now refuses any reading with a
  touch gesture or another app started. The demo app's process used no CPU while the player was in front, and was left alone.
- Four launches in the same period did not start, because Android wrote `user_rotation` back to 0 just after auto-rotate
  was turned off. The script now waits between the two settings.
- **The clip and draw rounds were started again from their first launch three times** (`session.log`):
  - **13:50:52**, after the interruption at 13:34 and the four launches that did not start.
  - **13:57:34**, because `r1-clip-noneloop` was refused: "`r1-clip-noneloop` exists"
    (`interrupted/second/clip.log`). An empty directory was left from the first attempt.
  - **14:03:47**, because the frame-cost script of the launch of 13:54, which I had left running at the second restart,
    pressed a key and stopped the player of 13:57.
- **Five complete launches were discarded.** Their arguments, hash and rotation checks passed. Four ran between the
  launches that did not start, so their rounds were not interleaved. The fifth was the first of the second attempt, and
  its round was stopped. What they read, GPU and CPU in ms, beside the two final rounds (`check-discarded.txt`, which
  also has the documents):

| launch | entry | GPU | GPU, final | CPU | CPU, final |
| --- | --- | ---: | --- | ---: | --- |
| `r1-clip-oneloop` | `surfaces` | 2.862 | 2.860 / 2.858 | 7.26 | 7.19 / 7.25 |
| `r1-clip-oneloop` | `typography` | 1.750 | 1.738 / 1.760 | 7.01 | 7.03 / 7.22 |
| `r1-clip-oneloop` | `layout` | 1.654 | 1.648 / 1.646 | refused | 6.84 / 6.97 |
| `r1-clip-oneloop` | K400 | 0.788 | 0.762 / 0.780 | 6.81 | 6.67 / 6.86 |
| `r2-clip-noneloop` | `surfaces` | 3.200 | 3.198 / 3.194 | refused | 7.21 / 7.20 |
| `r2-clip-noneloop` | `typography` | 2.088 | 2.084 / 2.084 | 7.06 | 7.00 / 7.05 |
| `r2-clip-noneloop` | `layout` | 1.906 | 1.896 / 1.882 | 6.82 | 6.79 / 6.78 |
| `r2-clip-noneloop` | K400 | 0.782 | 0.796 / 0.782 | 6.76 | 6.90 / 6.80 |
| `r1-rest-bound0` | `surfaces` | 3.922 | 3.940 / 3.944 | 6.85 | 6.95 / 6.87 |
| `r1-rest-bound0` | `typography` | 2.302 | 2.308 / 2.276 | refused | 7.06 / 6.93 |
| `r1-rest-bound0` | `layout` | 2.346 | 2.340 / 2.334 | 6.74 | 6.74 / 6.76 |
| `r1-rest-bound0` | K400 | 0.792 | 0.810 / 0.780 | 6.70 | 6.84 / 6.66 |
| `r1-every-bound0` | `surfaces` | 3.928 | 3.924 / 3.902 | 7.32 | 7.34 / 7.21 |
| `r1-every-bound0` | `typography` | 2.308 | 2.302 / 2.280 | 7.54 | 7.53 / 7.47 |
| `r1-every-bound0` | `layout` | 2.330 | 2.340 / 2.340 | 7.05 | 7.18 / 7.10 |
| `r1-every-bound0` | K400 | 0.772 | 0.762 / 0.758 | 7.15 | 7.19 / 7.22 |
| `second/r1-clip-product` | `surfaces` | 1.9e10, corrupt | 2.710 / 2.690 | 7.28 | - / 7.12 |
| `second/r1-clip-product` | `typography` | 1.774 | 1.768 / 1.760 | 7.07 | 6.94 / 6.99 |
| `second/r1-clip-product` | `layout` | 1.664 | 1.660 / 1.648 | 6.81 | 6.80 / 6.79 |
| `second/r1-clip-product` | K400 | 0.794 | 0.786 / 0.782 | 6.73 | 6.68 / 6.76 |

  A dash is a CPU value refused for a short frame count.

- **`second/r1-clip-product` holds one corrupt GPU window** on `surfaces`: its mean is 9.7e10 ms and its largest frame
  1.8e13 ms, so the mean of the five windows is 1.9e10 ms. The other four read 2.72 to 2.73. **`analyse.py` has no check
  that refuses such a window.** So every window behind the final rounds was checked (`scripts/checks.py windows`, output
  `check-windows.txt`): 1040 windows in 26 launches, none with a mean or a largest frame outside 0.1 to 100 ms.
  The largest mean is 4.10 ms and the largest single frame 4.28 ms.
- Everything before the last start is in `interrupted/`. Only this section and section 8 use it.
- **CPU readings refused**: the compositor's frame count for the player's layer is sometimes 60 to 130 frames short of
  its count of composed frames, while the player's own windows show 60 frames a second. The CPU per frame is then too
  high. `report.py` refuses such a CPU reading below 98 % and lists it at the top of `six.txt`, `clip.txt` and
  `draws.txt`: 9, 7 and 8 readings. None is in section 1 or among K400's in section 6. For `layout` without a bound at
  rest both rounds are refused, so that cell has no CPU value.
- No GPU reading of the final rounds was refused.
- `player1/` is an earlier build of the same session. Its keyword readback logged errors inside the timed windows, so it
  was replaced before any cost reading. Its pictures gave the same counts.

## Not verified

- The one-box programs of a solid and of a stroke. No entry draws them, so no picture and no cost of them exists here.
- `none-as-loop` on K400, which is over the bound, where that argument has no effect.
- Why the long first frame left the product launches after 13:31 (section 8).
- The core and the clock of Unity's threads, and the GPU clock. The recorded core is that of the activity's own thread.
- Which thread pays for a draw: the player cannot record the render thread's time.
- The cause of the dearer solid pixel, of the cheaper gradient, and of the higher rate per draw on `surfaces`.
- Whether the GPU cost per draw is the same for draws that do not change the program.
- OpenGL ES, a rotated instance with one clip box, and any other phone or driver.
- The pictures are at rest. No picture was taken in a transition.
