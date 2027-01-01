# The Unity painter is measured against a faithful Canvas: on GPU, on CPU and in total, at most 1 % of the frame budget above it

    status   **accepted (2026-09-05, owner ruling in session)**. Amended
             2026-09-06 by story #1444, which records under D2 the rules
             its implementation reads differently and why, and by issue #1457,
             which closes D1's own instrument gap and updates its CPU clause to
             say so; and 2026-12-23 by the owner's ruling of 2026-10-11, which
             changes the GPU clauses of D1 and D3. Amended 2026-12-24 by the
             owner's rulings of that date, which withdraw D1's main-thread
             clause and give its CPU comparison a band. How D1 takes the GPU
             comparison was ruled on 2026-12-23 by the agent session the owner
             delegated decisions to; D1 says which of those rules the owner has
             ruled on. Amended 2026-12-27 by three rulings of the owner, made on
             the recommendation of the agent session: the CPU clause at rest,
             the divisor of the CPU comparison, and which GPU mean is compared.
             A fourth ruling of that date, "fix the Canvas", amends rules 2 and 7
             of D2 and adds rule 9; the readings of 2026-12-27 and before are
             older than it. Amended 2026-12-28 by the owner's rulings of
             2026-12-27 and 2026-12-28: one allowance, 1 % of the frame budget,
             for the GPU, for the CPU and for their total; and `surfaces` at rest
             accepted as parity with its excess recorded. Amended 2026-12-29 by
             issue #1524: under rule 5, the host also sets a string that changes.
             **Read against D1 as amended on 2026-12-28, with the Canvas that
             pull request #1521 corrected: five of the six rows meet the three
             comparisons. `surfaces` at rest meets those of the GPU and the CPU;
             its total has no result, with a best estimate slightly over the
             allowance, and the owner accepts the row as parity.** The reading of
             2026-12-27, against the Canvas before that pull request, met the GPU
             clause and the CPU clause on each of the six rows by D1 as it was on
             that date. The first reading, of 2026-12-23, did not meet D1 as it
             was then: the GPU clause failed on every row. "Results against D1"
             below holds the verdicts, the owner's rulings on them and what was
             not read. What is accepted
             is the CRITERION, the rules for building the baseline it is read
             against, and the instruments that read it — D1 to D3 below bind the
             stories of epic #1441. How the criterion is met is those stories'
             own. D4 carried the reading of R-T2 that story #1450's mechanism
             rests on until that story moved it beside the rule, which it did in
             the pull request that landed the pass.
    date     2026-09-05
    source   the owner's ruling of 2026-09-05, gardened from §2, §3, §4 and §9
             of docs/archive/2026-09-05-unity-painter-beside-a-faithful-canvas.md;
             docs/design/android-toolchain.md, "The Unity host's
             presented rate, and what bounds it"; issues #1347, #1406, #1413
    scope    the Unity painter — unity/com.driftsys.dashscene/Runtime/Engine/
             BrgPainter.cs, Runtime/FramePacker.cs, the samples under Samples~/
             and the demo host under unity/demo/ — read on the three showcase
             scenes against a uGUI Canvas built from the same document in the
             same player, on the target device the budget record names. The
             mechanisms that meet the criterion reach the shared side —
             crates/dashpaint, crates/dashscene-core, crates/dashscene-gpu —
             and the lean painter's own obligation stays the budget record's
    related  docs/decisions/the-gpu-frame-on-the-target-device-is-budgeted.md,
             whose D1 is a separate obligation that still binds and whose D2 is
             the compositor's half of the GPU instruments here;
             docs/specification/03-target-hardware-rules.md — R-T2 through
             D4, which is the only rule this record reasons about; R-T4 and
             R-T5 bind the epic's later stories and are not restated here;
             docs/decisions/unity-painter-uses-brg.md and
             docs/decisions/brg-draw-command-order-is-not-guaranteed.md, which
             story #1448 amends where two blended classes leave
             BatchRendererGroup; issue #549, which this record does not close:
             it names one device, one extent and one display mode, not a
             display class

## Context

The owner asked on 2026-09-05, in one sentence, whether a scene built directly
on a uGUI Canvas would consume less CPU or GPU than the same scene drawn through
the Unity painter — and then ruled that the renderer must be better on CPU and
at least on par on GPU with a Unity Canvas, and that the slice must plan for
that. Until that ruling the painter had a budget and no baseline: the budget
record's D1 says the `surfaces` scene shall present at the panel's rate on the
target device, and nothing said how the painter compares with the alternative a
Unity UI team would otherwise ship for the same design.

The assessment the ruling rests on was given in the same session, and is
recorded here so a reader does not re-derive it. Per shaded pixel, a Canvas
`Image` costs one texture sample times a vertex colour, while the overlay path
evaluates an analytic SDF — the box edge, the stroke, the clip loop and the
gradient stops — for every kind, so a plain fill and a gradient cost more on the
painter today, and a rounded rect, a stroke or a blur has no cheap Canvas
primitive at all. That was the shader on the date of the ruling. Since story
#1449, a solid fill on a square, unclipped box returns early without the stroke,
the gradient or the clip loop, and a gradient reads a baked strip instead of
evaluating its stops. Overdraw was the same on both sides on that date: both
drew every element blended, back to front, with no depth test. Since story #1450
the painter shades only the pieces of each rect that no later opaque rect
covers, and the Canvas draws every element whole, but for a stroke's empty
middle and the clipped part of a baked gradient since 2026-12-27. Draw
submission favours the Canvas, which batches by material where the painter
emitted one draw command per visible instance. Since story #1448 the overlay
class and text draw one per contiguous same-material run. CPU under animation
favours the painter and CPU at rest favours the Canvas, because the painter's
host did the same work, on that date, whether or not anything changed and a
Canvas at rest rebuilds nothing. Since story #1445 the host does not draw a
frame whose tick reports no advance, and the reading of 2026-12-23 below no
longer shows the Canvas ahead at rest on every scene. Text is SDF on both sides,
and the engine floor is shared.

Four rulings followed, each an answer to a question put in session, the fourth
later the same day. **The baseline is a faithful Canvas** — the same scenes as a
Unity UI team would ship them, not the cheapest possible Canvas — which D2
defines. **The work is a new gating epic on v0.21**, #1441, beside the two MVP
epics, so the slice does not close before the criterion is measured and met.
**The GPU criterion carried no tolerance above the Canvas**: "within 5 %" was
proposed and refused, and the target is below the Canvas by the fraction story
#1450's occlusion pass removes. Since 2026-12-28 it carries the allowance that
D1 states, by the owner's ruling. **Both painters take what is shared**: the
occlusion pass runs on the shared side so both painters read the same pieces,
and the document's validated kind set specialises the shader. What P1 forbids
baking — resolved layout, glyph positions, and rasterised pixels of the composed
picture — stays out.

## Decision

- **D1 — the criterion is parity with the Canvas on GPU, on CPU and in total,
  within one allowance, per scene and per state.** On the target device the
  budget record names — the Pixel 5, a 1080x2340 panel in the 60 Hz mode, read
  in landscape at the 2340x1080 drawable the player reports — for **each** of
  the three showcase scenes, **at rest** (no transition in flight, the tick
  reporting no advance) and **during a transition** (a spring from the scripted
  pulse in flight — no showcase scene carries a variant transition, so no FLIP
  track runs, which `corpus/showcase/src/layout.rs` records of the set; read
  with `-pulse 0.5`, which the owner confirmed on 2026-12-24), with the same URP
  asset, the same camera and the same player:

  - **The rule: three comparisons per scene and state, each with the same
    allowance**, by the owner's rulings of 2026-12-27 and 2026-12-28. With A = 1
    % of the frame budget, the refresh period (0.167 ms at 60 Hz), D1 is met for
    a scene and state when:

    1. the painter's GPU mean is at most the Canvas's plus A;
    2. the painter's CPU mean per refresh period is at most the Canvas's plus A;
    3. the painter's total, CPU plus GPU, is at most the Canvas's total plus A.

    A comparison whose difference is above A by more than the band has failed.
    One whose difference is above A by the band or less is "no result", and is
    reported as that. The allowance is a fixed share of the time a frame has, so
    it carries to another panel unchanged and does not grow with a scene's cost.

    The owner stated the goal as parity with a Unity Canvas, not a win, and
    ruled in this order: "I would say if we are within 10% of unity canvas we
    should be ok"; "ok 1% of the budget is better"; "same for cpu i guess";
    "Measure cpu and gpu separate : allowance for cpu alloawance for gpu"; "And
    then total"; and, asked which allowance the total has, "1%".

    This replaces what "met" meant until then: on GPU, at or below the Canvas;
    on CPU, at rest not above it by more than the band, and in a transition
    below it by more than the band. It does not change the CPU divisor, which
    GPU mean is compared, or the band's definition, all three below.
  - **GPU, required.** The Unity painter's GPU mean is compared with the
    faithful Canvas's for the same scene in the same state, by comparison 1.
    **Which mean is compared, by the owner's ruling of 2026-12-27**, made on the
    agent session's recommendation: `gpuFrameTime` is the comparison for a scene
    and state where both renderers' `gpuFrameTime` means are below the refresh
    period. The `frameReady` cadence is the comparison where a renderer's
    `gpuFrameTime` mean is at or above the refresh period. The share of
    presented intervals above 17 ms is reported per round, from the layer's
    histogram and from the display's, and no longer selects the comparison. The
    pacer caps the cadence at the refresh period, so the cadence cannot rank two
    renderers that both fit in one frame; and on the Pixel 5 the layer's
    histogram loses records in windows that have missed frames, and only there,
    so the test could not be relied on.

    This supersedes the panel-rate test that the agent session set on 2026-12-23
    and that was not put to the owner. The panel-rate condition in the owner's
    ruling of 2026-10-11 (issue #1488) therefore no longer selects the
    comparison either. The `gpuFrameTime` mean is that of D3's instrument, and
    the cadence mean is recorded in both cases. What the two means read at the
    panel rate: on 2026-10-11 the painter's `frameReady` cadence mean was
    16.63-16.84 ms on all three scenes, while a scratch `gpuFrameTime` probe on
    2026-10-12 read zero on at most one frame in 61, held to ±0.1 ms within an
    arm and moved with load
    (`docs/archive/2026-12-23-v021-canvas-comparison/probe-1488/RESULTS.md`
    sections 2 and 6). The committed instrument's first comparison is story
    #1451's, in "Results against D1" below. **Met when** both cadence readings
    are taken by the budget record's D2 procedure —
    `measure/android/gpu-capture.sh <out> com.driftsys.dashscene.showcase` with
    `DS_GPU_WINDOW=10`, which bounds the `--timestats` window only; the cadence
    is the `frameReady` deltas of the one `--latency` dump the script takes
    after that window, which is the compositor's own ring rather than the
    window. The entry is named by the player's own `[showcase] drew` line; where
    the cadence is the comparison, each take is one run of one player holding
    both renderers; and the painter's compared mean meets comparison 1. **A dump
    of fewer than 100 frame rows is not a reading**: `--latency` returns the
    refresh period and no rows on Android 15, which
    `measure/android/gpu-capture.sh` reports and does not fail on, and an empty
    set would satisfy every comparison here. The state is held for the whole of
    each dump — the entry left untouched for the at-rest reading, the pulse
    driven for the transition one — and the story that takes a reading records
    the procedure it held it with beside the numbers, since a dump spanning both
    states describes neither. Where the cadence is the comparison, the procedure
    is taken at least twice, and the reading and the band are the ones ruled
    below, and the verdicts those of the rule above, with takes in place of
    rounds (ruled 2026-12-23, by the session the next paragraph names).

    **How the `gpuFrameTime` comparison is taken, ruled 2026-12-23** by the
    agent session the owner delegated decisions to on 2026-12-23. On 2026-12-24
    the owner adopted its band definition for the CPU clause below and confirmed
    the rotated display. The other rules here, among them the interleaving and
    the window selection, were not put to the owner. The panel-rate test that
    stood here was removed on 2026-12-27, by the owner's ruling above. The
    painter, the Canvas and the floor are read from one installed APK, its hash
    verified on the device, in launches interleaved within one session: each
    round visits every renderer once, there are at least two rounds, and a
    reading is the mean over the rounds. The display is rotated at its physical
    size (`user_rotation 1`, auto-rotate off), and not overridden with
    `wm size`; `DS_DISPLAY=rotate` is that setup in
    `measure/android/unity-frame-cost.sh`, whose default is the override. The
    two are different readings at one reported extent: on the Pixel 5 on
    2026-12-23, one APK that logged 2340x1080 under both, painter at rest, two
    interleaved rounds with two counted windows each per scene, read `gpu mean`
    11.07-11.08 ms on `surfaces` and 7.49-7.50 ms on `typography` rotated, and
    13.77-13.78 ms and 12.78-13.20 ms under the override
    (`docs/archive/2026-12-23-v021-canvas-comparison/probe-1502-readback/`, the
    `ctl-*.log` files). The cause is not established. The landscape readings of
    2026-10-12 were taken rotated. A per-round mean is the mean of the
    `gpu mean` values of at least three consecutive windows, not counting the
    first window after the launch, an entry change or a renderer change; a round
    in which no window has a frame count above zero is not a reading. **A launch
    at 30 Hz composition is retaken, not kept** (2026-12-28, a rule of procedure
    from the agent session and its review): a timed launch in which the display
    composes fewer than 50 frames per second over the compositor's window for
    any of its entries is recorded, named and taken again. At most two retakes a
    position; if the second is also below 50, the session stops and reports. The
    band for a scene and state is the larger of the two renderers'
    round-to-round spreads, maximum minus minimum of the per-round means. Since
    2026-12-28 the total has a band of the same definition, on the totals of the
    rounds; a round's total is its GPU mean plus its CPU mean. The total is
    defined only where `gpuFrameTime` is the GPU comparison. Where the cadence
    is, comparison 3 is not read, and whether such a row meets D1 is put to the
    owner. The band decides whether a difference was measured, not how large a
    difference is allowed; the allowance does that.
  - **GPU, target.** Below the Canvas's, by an amount whose upper bound is the
    scene's occluded fraction, which story #1450's occlusion pass removes. **Met
    when** the shaded-area instrument of issue #1296 counts the reduction with
    no device — shaded area is the unit the fractions are stated in — and the
    same D2 cadence is read and recorded beside it. **No conversion from area to
    milliseconds is claimed here**, and this clause states no millisecond
    threshold: the one projection that made that conversion was refuted on the
    device, as the Alternatives below record, so the cadence is evidence about
    the target rather than its arithmetic. Being a target, it binds no story to
    a number; the required clause above is what a story is measured by. The
    fractions derived before the pass exists are in
    `driftsys/dashscene-v021-lanes/probe-1412/RESULTS.md`, outside this
    repository, and that file states why they are upper bounds: the derivation
    applied neither corner radii nor clip boxes to a core's interior.
  - **CPU, required.** The Unity painter's **process CPU per refresh period** is
    compared with the Canvas's by comparison 2, in both states.

    The at-rest ruling of 2026-12-27 rested on this: at rest the painter takes
    no frame from the engine, and packs, cuts and uploads nothing; what remains
    is one tick and the submission of the draws. That the Canvas pays a similar
    cost per camera pass is an inference, from two documents that the painter
    draws in one draw, `G1` and `A6`: process CPU at rest was 6.53 and 6.76 ms
    for the painter and 6.63 and 6.77 ms for the Canvas
    (`docs/archive/2026-12-26-painter-remaining-fragment-cost/step2b-1504/session/tables.txt`).
    Story #1518 holds the work that would take the painter lower, and it is
    deferred.

    **The divisor, by the owner's ruling of 2026-12-27**, made on the agent
    session's recommendation: it is the display's composed frames plus its
    missed frames over the window, read from the same compositor dump, which is
    the number of refresh periods of the window. It replaces the frame count of
    the player's layer, because the compositor loses records of the layer on
    this phone (`timeRecords is at its maximum size[64]`). **It counts refresh
    periods in which nothing was composed, so the quantity is process CPU per
    refresh period of the window and no longer per presented frame.** The
    layer's count and the composed count are reported beside it, and a table
    says so where a verdict differs between composed plus missed and composed
    alone. The committed tool does not compute it yet: issue #1519.

    **The main-thread clause that stood beside it was withdrawn on 2026-12-24,
    by the owner's ruling**, in both halves: a main-thread cost above the
    empty-scene floor lower than the Canvas's, and at rest one at or below the
    floor's own p95. The thread-time instrument cannot report that quantity: it
    has no line at rest, none for the floor in a transition, and it reads wall
    time that includes the wait for the pacer. Process CPU per presented frame
    was read on every row and covers all threads. **No instrument reported
    process CPU per presented frame before issue #1457**: the sampler was
    normalised by `measure/android/frame-table.py` over the interval each sample
    covers, as a percentage of one core, and the compositor's frame count came
    from a separate `measure/android/gpu-capture.sh` run with its own window.
    Issue #1457's pull request joined them — one window per entry per sweep, the
    sampler and the compositor read across it, the frame count taken from the
    compositor rather than from the player's own drawn-frame reports, because a
    layer that presents nothing for part of a window makes drawn and presented
    differ, which `docs/design/android-toolchain.md` records happening on
    `typography`. **Met when** `utime + stime` from `/proc/<pid>/stat`, taken by
    `ds_cpu_sampler_start` in `measure/android/lib.sh` — which
    `measure/android/frame-capture.sh` starts for the lean host and, since story
    #1443, `measure/android/unity-frame-cost.sh` for the Unity one — divided by
    the divisor above meets comparison 2, read with the band below.

    **The CPU comparison has a band from the next take onward, by the owner's
    ruling of 2026-12-24.** The definition is the one the `gpuFrameTime`
    comparison uses: for a scene and state, the larger of the two renderers'
    round-to-round spreads, maximum minus minimum of the per-round means. Since
    2026-12-28 the rule above says how the band is used. The band is not applied
    to the table of 2026-12-23, and it was set before the retake that followed
    story #1504.

  A reading on another device, another extent, another scene or another display
  mode is a new row, not a substitute — the budget record's rule, unchanged.

  **What the criterion is not.** It is not a frame budget: the budget record's
  D1, the `surfaces` scene at the panel's rate, still binds the painter on its
  own. The two can disagree — a Canvas that itself misses the panel rate on
  `surfaces` would leave parity met and the budget unmet — and both stand. It is
  not a display-class requirement either: issue #549 is open and this record
  pins no geometry.

- **D2 — the fairness rules, nine of them.** The Canvas is built to be what a
  careful Unity UI team would ship for the same design, and every advantage such
  a team would have is given to it. The rules are a decision record rather than
  prose in a story because they will be argued.

  1. **Geometry is identical by construction.** The Canvas hierarchy is
     generated at load from the runtime's resolved rect table — the same
     `DsFrame` the painter packs, never a second solve — so every
     `RectTransform` sits where the solver put the node. No uGUI `LayoutGroup`
     runs: uGUI's layout is a lossy box model, and a layout that differed would
     make the comparison two scenes rather than two renderers.
  2. **Solid fills, rounded corners and static strokes** are one 9-sliced sprite
     per distinct shape — corner radius, stroke width, stroke alignment —
     rasterised once at load at the shape's pixel size and tinted through
     `Image.color`. A rect whose fill and stroke are both static solid colours
     is one `Image`; otherwise the fill and the stroke are two. **By the owner's
     ruling of 2026-12-27, "fix the Canvas"**: the `Image` of a stroke does not
     draw the stroke's empty middle, and the sprite's border includes the
     stroke's inward reach.
  3. **Linear gradients** are a 256-texel strip stretched across the `Image`;
     **radial, angular and diamond gradients** — the three kinds
     `gradient_colour` in `crates/dashscene-gpu/src/shaders/paint.wgsl` branches
     on, linear being its fall-through — are a texture baked at the node's pixel
     size at load. Both are what a team ships as PNGs, so baking them at load is
     that build step moved to run time and is not counted in any per-frame
     figure.
  4. **Text** is TextMeshPro on the same font files, one text object per glyph
     run, placed at the run's origin, with TextMeshPro's own typesetting. **The
     showcase is not Latin only**: `typography` carries three Arabic runs from a
     second family with its own committed atlas
     (`corpus/showcase/src/resources.rs`, `corpus/showcase/src/typography.rs`),
     so the Canvas side takes both families and TextMeshPro's own bidi, joining
     and mark placement for the Arabic ones. That makes `typography`'s reading a
     comparison of two typesetters as well as two renderers, which is the honest
     shape of it — the painter's runs are shaped by `dashscene-typeset` and the
     Canvas's by TextMeshPro, and neither side is given the other's. A run
     TextMeshPro places unfaithfully is recorded with the reading and is not
     culled, because rule 7 forbids culling.
  5. **Animation drives the Canvas from the same tick**: each frame the host
     reads the committed tables and writes `anchoredPosition`, `sizeDelta` and
     `color` for the rows in the lease's dirty set. The Canvas side receives the
     dirty set; a naive Canvas that rewrote every element would be the painter's
     advantage, and that advantage is not taken.
  6. **Constructs the Unity painter refuses today** are omitted on both sides,
     and are named in each reading with the `drew` line's refusal count. The set
     is `PackDiagnostic` in `unity/com.driftsys.dashscene/Runtime/`, read there
     rather than listed here, because a list here would be a second copy of an
     enumeration that already grows in one place. A refused construct landing
     later reopens the reading, as the budget record already rules for its own
     D1.
  7. **Nothing is culled by hand** on either side. Both renderers draw every
     instance the document holds in the shown root, but for what rule 9
     disables.
  8. **The animated subtree is isolated**, as a careful team isolates it: a rect
     the scene's pulses move sits on its own child Canvas from the first pulse
     that dirties it, so a rebuild covers the moving elements and not the whole
     scene — the structural mirror of the dirty set rule 5 hands over. Pinned at
     run time: the batch-build marker reads zero at rest, and during a pulse the
     rebuilt Canvas holds only isolated elements.
  9. **A clip region is applied, by the cheapest means that keeps the picture**
     (the owner's ruling of 2026-12-27, "fix the Canvas"): an `Image` is
     disabled where the clip leaves nothing of the fill and the stroke, nothing
     is done where no clip box cuts the node's ink, and a gradient with no
     stroke and no rotation that one box cuts is baked at its clipped shape and
     size, until the box moves over it or the node changes size. Other ink takes
     a `RectMask2D` where straight edges alone cut it and a `Mask` where a
     rounded corner does; a rotated node is tested by the box round it.

  **As built, five rules read differently, and the reasons are here rather than
  only in the code.** Each is a departure from this record's letter that keeps
  its intent; a reader auditing the baseline meets them here.

  - **Rule 2's one `Image` is a sprite per shape and pair of colours**, with the
    two colours baked in it and a white tint, because one tint cannot give two
    colours. The first commit that changes a colour or the rect's opacity makes
    it two tinted `Image`s.
  - **Rule 3, every gradient kind is baked at the node's pixel size**, including
    the linear one this record makes a 256-texel strip. A stretched strip cannot
    carry the node's rounded corners or its anti-aliased edge, so a node with
    either would draw a hard square boundary — a different picture, which rule 1
    forbids. On a node with neither the two are the same texels, so what the
    departure costs is load-time texture memory and nothing in any per-frame
    figure, which is the term rule 3 is written about.
  - **Rule 4 places one text object per text NODE, not per glyph run.** Boundary
    B carries shaped glyph ids and no text, so the string comes from the
    producer through the run's anchor rect — which means what it answers is the
    whole node's string. A node the shaper split into two runs would otherwise
    receive that string twice, drawn over itself. The run still names the face
    and the size. **What this leaves open**: a node split across two faces gets
    one object in one face, and the font assets carry no fallback table, so the
    other face's codepoints draw as TextMeshPro's missing-glyph substitute.
  - **Rule 5, the host also sets a text's string** when it changes, since
    2026-12-29. It learns of a change from the glyphs of a dirty row and their
    places, because the lease carries no text. So a new string with the same
    glyphs in the same places is not set; the painter draws the same picture for
    both, and the judged run reports the difference.
  - **Rule 8 isolates from the first pulse AFTER the first commit**, not from
    the first dirty set. The first commit a host sees reports every rect dirty —
    it is the commit that produced them — so isolating on it puts every element
    of the scene on its own child Canvas. Measured: `typography` isolated 16 of
    its 16 elements, which is many batches where a careful team would have one,
    and the opposite of the advantage this rule exists to give.

- **D3 — the instruments, and their definition stated against the two that
  exist.** One player carries both renderers and a floor: the demo player gains
  a Canvas entry per showcase scene beside the painter's, and an **empty entry**
  — the camera, the clear and nothing else — whose readings are the floor. The
  switch is the desktop shell's painter-swap pattern, on a key bound in a new
  sample file so it does not collide with
  `Samples~/Showcase/DashsceneShowcase.cs`.

  - **GPU** gains one instrument, amended 2026-12-23 with D1:
    `Runtime/Engine/DashsceneGpuTime.cs` reads `gpuFrameTime` from Unity's
    `FrameTimingManager` on every frame, drawn or not, and the baseline sample,
    which runs only under `-renderer`, logs it per 240 frames, unless
    `-no-gpu-time` is given or the player is a release player built without
    frame timing stats. `measure/android/unity-frame-cost.sh` tabulates it as
    `unity-gpu.md`. The presented rate stays on the budget record's D2:
    `dumpsys SurfaceFlinger --timestats` over its window for the rate, and
    `--latency`'s `frameReady` cadence for the frame, both taken by
    `measure/android/gpu-capture.sh` with the showcase package named.
  - **CPU** gains one instrument beside the existing frame-cost line, in the
    package — `Runtime/Engine/DashsceneThreadCost.cs`, with its arithmetic
    factored into a Unity-free class placed under `Runtime/` rather than under
    `Runtime/Engine/`, because `unity/ffi-check` compiles the first and excludes
    the second. Placement makes the class reachable; story #1443 also writes the
    `Check` that executes it, as `Program.cs` already does for `CommitPacer`,
    and `unity/package-compat` then compiles it against netstandard2.1 under
    R-E10 — and a reporter in each of two samples.
    `Samples~/Showcase/DashsceneCanvasBaseline.cs` reports the painter and the
    Canvas when `-renderer` names one, which the comparison runs do, and reports
    nothing for the empty entry; `Samples~/Showcase/DashsceneShowcase.cs`
    reports the painter without that argument. In both it is pushed directly
    after the frame-cost sample, so that both lines of a run cover the same
    frames. This record first said "a new sample file", which could not
    guarantee that (issue #1459). It reads `ProfilerRecorder` on the
    `Main Thread` and `Render Thread` counters, whose names story #1443 confirms
    in a device-free test rather than assumes, and on the Canvas rebuild markers
    `Canvas.SendWillRenderCanvases` and `Canvas.BuildBatch`; it reports per 240
    drawn frames in the same shape as `FrameCostSample.Line`, disarmed by the
    same kind of argument. Beside it, the process sampler `ds_cpu_sampler_start`
    in `measure/android/lib.sh`, read over the same window as the compositor —
    it exists, and both the lean host's capture and, since story #1443, the
    Unity one start it; and the empty entry's readings, taken in the same run,
    are the floor. Since the owner's ruling of 2026-12-24, D1's CPU clause reads
    only the process sampler, against the divisor that D1 names; the thread-time
    instrument stays in the package as a diagnostic.
  - **Allocation is part of CPU.** A steady frame — no transition, no
    reallocation — shall allocate zero managed bytes on the main thread,
    measured by `GC.GetAllocatedBytesForCurrentThread` around the host's
    `Update`, on the painter and on the Canvas alike. The two are measured in
    different hosts, because `unity/render-gate` draws two committed documents,
    holds no showcase entry and constructs no `Canvas`: the painter's half is
    story #1445's, in the render gate, and the Canvas's is taken in the demo
    player where story #1444's entries live. The Canvas is expected to fail this
    at rest only if it rebuilds, which rule 5 prevents.

  **The definition is stated against the two instruments that already exist**,
  because a Unity figure taken from `Time.deltaTime` or from the profiler
  measures the engine's frame rather than the painter's work, and a comparison
  built on one is between two harnesses rather than between two renderers —
  which is the trap issue #1347's body names. `demo/src/shell.rs`'s `Timing`
  brackets `tick` and `present` over a fixed sample of presents, and its
  `present` is the whole of the drawing: `paint` plus whatever putting the frame
  on the window costs. `DashsceneFrameCost.cs` brackets the lease acquire,
  `BrgPainter.Draw`, the mark and the release, and excludes everything Unity
  runs after `Update` returns — the culling callback, the render thread's
  encode, the pipeline's own passes and the swapchain present — so its `draw` is
  a strict subset of `shell.rs`'s `present`, and its own header says so. The
  thread-time instrument includes what both exclude, the Canvas rebuild among
  them, and states that in its header. Story #1451 read both painters on one
  device, which issue #1347 asks for: the Unity painter's `gpuFrameTime` and
  process CPU, and the lean painter's `submit`, which is stated against
  `shell.rs` (`docs/design/android-toolchain.md`, "The Unity painter beside a
  faithful Canvas (2026-12-23)" and "The lean painter's row"). They are in two
  tables, because they are different quantities. **What the thread-time
  instrument cannot report** was found by the same story: it has no line at
  rest, none for the floor, and its main-thread term is wall time. D1 no longer
  reads it (ruling 3 below).

- **D4 — R-T2's intent, and the second mechanism that meets it.** R-T2 names one
  mechanism, the depth-tested opaque core. Story #1450's occlusion pass meets
  the rule's intent by another, and the specification is as-built, so while that
  pass did not exist the paragraph below was **not** written into
  `docs/specification/03-target-hardware-rules.md` by this record. This record
  carried it, word for word, as it was accepted:

  ```markdown
  R-T2's intent is that a pixel covered by a later opaque rect is never shaded.
  Two mechanisms satisfy it, and a painter may take either or both: the
  depth-tested opaque core the rule names, and an occlusion pass over the
  resolved rect table before packing, which emits only the visible pieces of
  each rect and needs no depth buffer
  (`docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`).
  The depth-tested form was measured on the Pixel 5 on 2026-09-05 and did not
  shorten the frame (story #1412); the pass form is story #1450's.
  ```

  Story #1450 moved that paragraph beside R-T2 in the pull request that landed
  the pass, in the past tense and with the pass's own reading beside it — the
  shaded area each showcase scene loses, the derivation's figure as its upper
  bound, and the device reading, which was still to be taken then and was taken
  on 2026-10-11. The specification's text is the current one; the quotation
  above is the paragraph as this record accepted it.

  **The depth-tested form is not going in, by the owner's ruling of
  2026-10-11.** Its rejection works on the Pixel 5: a build whose cores were
  constant magenta showed them uncovered on all three scenes. Its core pass
  costs more GPU time than it saves, `surfaces` going from 31.2 to 56.9 ms on
  2026-09-05. PR #1466 was not merged and story #1412 was dropped as not
  planned, so story #1450's pass is R-T2's mechanism in both painters. The pass
  costs the Unity painter about 0.1 ms of main-thread time per drawn frame; its
  GPU saving was counted without a device and has not been measured on one. The
  readings are in `docs/design/android-toolchain.md`, "The panel rate is
  reached, and what stories #1448 and #1450 cost".

## Results against D1

### The table of 2026-12-23

Story #1451 took the table on the Pixel 5 from one player built at `e64fdd0`, in
three interleaved rounds. The readings, their spreads and their dump paths are
in `docs/design/android-toolchain.md`, "The Unity painter beside a faithful
Canvas (2026-12-23)"; this section reads them against D1. Both renderers met the
panel-rate test that D1 had on that date in every take, so `gpuFrameTime` is the
GPU comparison on every row. Milliseconds, means over the rounds:

| scene        | state      | GPU painter | GPU Canvas | difference |  band | GPU   | CPU painter | CPU Canvas | difference | process CPU   |
| ------------ | ---------- | ----------: | ---------: | ---------: | ----: | ----- | ----------: | ---------: | ---------: | ------------- |
| `surfaces`   | rest       |      11.093 |      2.183 |     +8.910 | 0.030 | fails |        6.21 |       7.16 |      -0.95 | lower         |
| `surfaces`   | transition |      10.917 |      2.163 |     +8.753 | 0.010 | fails |        6.76 |       8.50 |      -1.74 | lower         |
| `typography` | rest       |       7.472 |      1.623 |     +5.849 | 0.028 | fails |        7.02 |       7.07 |      -0.05 | lower         |
| `typography` | transition |       7.512 |      1.651 |     +5.861 | 0.030 | fails |        7.71 |       8.17 |      -0.46 | lower         |
| `layout`     | rest       |       6.900 |      2.177 |     +4.723 | 0.008 | fails |        6.83 |       6.74 |      +0.09 | **not lower** |
| `layout`     | transition |       6.852 |      2.186 |     +4.666 | 0.004 | fails |        7.33 |       7.86 |      -0.53 | lower         |

**The agent session the owner delegated decisions to ruled on this table on
2026-12-23. The owner reviewed those rulings on 2026-12-24, and the list below
is the outcome.**

1. **The GPU clause fails on all six rows.** The painter takes 3.1 to 5.1 times
   the Canvas's GPU time, and the smallest excess, 4.666 ms, is more than 1000
   times its band. The owner confirmed this verdict: the GPU clause is not
   changed, epic #1441 stays open, story #1504 carries the work, and the six GPU
   rows are taken again when it lands (they were, on 2026-12-27, below). Where
   the time goes is explained in
   [`../technotes/unity-painter-gpu-cost.md`](../technotes/unity-painter-gpu-cost.md).
2. **Process CPU per presented frame is lower on five rows, and is not lower on
   `layout` at rest**: 6.83 against 6.74 ms, with every painter round above
   every Canvas round. `typography` at rest is lower by 0.05 ms, which is inside
   the round-to-round spread (0.10 and 0.11), and round 2 is reversed, 7.08
   against 7.01. This record gave no band for the CPU side, so the means are
   compared as written. The owner ruled that these rows stand as recorded, and
   that they are read with D1's CPU band when they are retaken after story
   #1504.
3. **Main-thread cost above the floor is not a result on any row, and the owner
   withdrew the clause.** D1's CPU clause states the ground. Process CPU is the
   whole of the required CPU clause.
4. **"During a transition" was read with `-pulse 0.5`.** D1 named no value. The
   owner confirmed this one; any period shorter than the spring's settle of
   about 1.5 s keeps a spring in flight.
5. **The table was taken with the display rotated** (`DS_DISPLAY=rotate`), as D1
   requires and the owner confirmed, with a dwell of 25 s per entry and three
   rounds.
6. **Story #1451 is complete, by the owner's ruling.** Against each item of its
   "Done when" list:
   - _The table is in the record with every reading's dump path_: delivered.
   - _The criterion is met on every row, or the row that fails is named with the
     owner's ruling on it_: met on 2026-12-24. The rows that fail are named here
     with the owner's rulings.
   - _Issue #1347's Unity-beside-lean row is in the same table and that issue is
     told by comment_: delivered, in a table of its own. The lean painter's
     figure is its `submit`, defined against `demo/src/shell.rs`, and it sits
     beside the Unity table because `submit` is not comparable with
     `gpuFrameTime` or with process CPU column by column. The comment on that
     issue was posted on 2026-12-24.
   - _`docs/wip/` holds neither the spec nor the plan_: delivered.

   The epic stays open.

**What the session found that this record did not expect:**

- The painter's process CPU on `surfaces` at rest, 6.21 ms, is below the empty
  floor's, 6.47, in every round. So the floor is not a lower bound for that
  quantity. The cause was not found.
- Unread `gpuFrameTime` frames are mostly the Canvas's, up to 15.9 % on
  `typography` in a transition, and none in the counted windows are the
  painter's. They are left out of the means. The cause was not found.
- One floor window presented 1443 frames where the others presented about 1508,
  with none dropped. Not explained.
- The painter logged `Local keyword DS_HAS_STROKES doesn't exist in the shader`
  as an engine error, three times for each load of a showcase scene and outside
  the counted windows. The player of `938c2275` does not log it (2026-12-27).
- D3's allocation term was not read: a `BuildOptions.None` player registers no
  `GC Allocated In Frame` counter.

### Three interim readings

**An interim reading of 2026-12-24 did not change a verdict above, and the GPU
clause was still not met.** Story #1504's first step moved the per-pixel reads
of the instance, paint, stroke and glyph tables to the vertex stage on the
ordered path; the lit classes still read theirs per pixel. The painter then took
1.7 to 3.2 times the Canvas's GPU time on the three scenes at rest, and was
above the Canvas on every scene in a transition as well. That is two rounds of
that step and not a take of the six rows. The numbers are in
`docs/design/android-toolchain.md`, "The vertex-stage reads, an interim reading
(2026-12-24)".

**A second interim reading, of 2026-12-25, did not rule on the criterion
either.** Story #1504's step 2a moved the arithmetic that is constant or linear
over a quad to the vertex stage, and draws each run with a program for its kind
of paint and its clip state. On two rounds, at rest and in a transition, the
painter's GPU time was below the Canvas's on `layout` and above it on `surfaces`
and `typography`. The numbers are in `docs/design/android-toolchain.md`, "The
run programs, an interim reading (2026-12-25)".

**A third interim reading, of 2026-12-26, did not rule on the criterion
either.** Story #1504's step 2b added programs for square solids and for each
gradient type, and draws a stroke without its empty middle. The painter's
`gpuFrameTime` mean was then below the Canvas's on all six rows, on `typography`
in a transition by less than the band. **That was not a GPU verdict**: the
panel-rate test that D1 had then failed on five of the rows, only `layout` in a
transition passed it, and no `frameReady` cadence was taken. Process CPU had no
result at rest on any scene, by the rule D1 had then, and was below the Canvas's
in a transition, with composed plus missed frames as the divisor, which was not
D1's until 2026-12-27. The six rows were taken again on 2026-12-27, and the
owner's ruling of that date removed the panel-rate test. The numbers are in
`docs/design/android-toolchain.md`, "The remaining fragment cost, an interim
reading (2026-12-26)".

**The budget record's D1 was met by the Unity painter on 2026-12-23**:
`surfaces` at the panel rate in all three takes, at rest and in a transition.

### The retake of 2026-12-27

**The `surfaces` rows here were read against a Canvas that shaded 17.1 % more
pixels than a careful team's**, which pull request #1521 corrected
(`docs/design/unity-csharp-host.md`, "The Canvas baseline"). Under D1 as it
stood on 2026-12-27, the corrected Canvas would give `surfaces` at rest a
failure on GPU (the next section).

The six rows after story #1504's step 2b, on the Pixel 5, from one unpatched
player of `938c2275`, in six interleaved rounds. **Each of the six rows meets
the GPU clause and the CPU clause of D1 as amended on that date.** Milliseconds,
means over the rounds, the CPU per refresh period:

| scene        | state      | GPU painter | GPU Canvas | difference |  band | GPU | CPU painter | CPU Canvas | difference |  band | CPU |
| ------------ | ---------- | ----------: | ---------: | ---------: | ----: | --- | ----------: | ---------: | ---------: | ----: | --- |
| `surfaces`   | rest       |       2.032 |      2.115 |     -0.083 | 0.022 | met |       7.217 |      7.190 |     +0.027 | 0.194 | met |
| `surfaces`   | transition |       1.984 |      2.084 |     -0.100 | 0.012 | met |       7.870 |      8.548 |     -0.678 | 0.181 | met |
| `typography` | rest       |       1.505 |      1.561 |     -0.056 | 0.012 | met |       6.900 |      6.928 |     -0.028 | 0.288 | met |
| `typography` | transition |       1.498 |      1.601 |     -0.103 | 0.044 | met |       7.573 |      7.935 |     -0.362 | 0.163 | met |
| `layout`     | rest       |       1.459 |      2.124 |     -0.665 | 0.010 | met |       6.640 |      6.782 |     -0.142 | 0.285 | met |
| `layout`     | transition |       1.448 |      2.136 |     -0.688 | 0.010 | met |       7.140 |      7.663 |     -0.523 | 0.173 | met |

- **GPU**: every mean is below the refresh period of 16.67 ms, so `gpuFrameTime`
  is the comparison on every row. The painter's mean is lower in each of the 36
  pairs of rounds.
- **CPU**: at rest no difference exceeds the band in either direction, so the
  painter is level with the Canvas and not lower. No verdict differs between
  composed plus missed and composed alone. With the layer's count, the divisor
  before the ruling, the three rows in a transition have no result.
- **Draws**: `surfaces` 19, `typography` 12, `layout` 4. They come from a
  patched build of the same painter source, because the unpatched player does
  not report them.

**The share of presented intervals above 17 ms**, in percent, smallest and
largest of the twelve windows of a row (six rounds, both renderers):

| scene        | state      | 10 s, layer  | 10 s, display | 25 s, layer  | 25 s, display |
| ------------ | ---------- | ------------ | ------------- | ------------ | ------------- |
| `surfaces`   | rest       | 0.00 to 0.74 | 0.00 to 1.01  | 0.07 to 2.50 | 0.07 to 5.74  |
| `surfaces`   | transition | 0.00 to 0.49 | 0.00 to 1.33  | 0.14 to 1.53 | 0.13 to 2.79  |
| `typography` | rest       | 0.00 to 0.42 | 0.00 to 0.33  | 0.21 to 1.81 | 0.20 to 2.37  |
| `typography` | transition | 0.00 to 0.74 | 0.00 to 1.34  | 0.14 to 1.09 | 0.13 to 1.86  |
| `layout`     | rest       | 0.00 to 0.43 | 0.00 to 10.56 | 0.00 to 1.27 | 0.00 to 2.78  |
| `layout`     | transition | 0.00 to 0.19 | 0.00 to 0.17  | 0.00 to 0.81 | 0.00 to 1.20  |

**The player that draws nothing misses frames as well**, so the missed frames
are not a property of either renderer. The compositor missed frames in 25 of its
36 windows of 10 s and in all 18 of its windows of 25 s, and 20 and 18 of them
have intervals above 17 ms in the layer's histogram. The cause of the missed
frames is unknown.

**Not verified**: the clocks of the GPU and the CPU; why some GPU frames have no
reading, which are left out of the means; Vulkan validation; and any other
phone. D3's allocation term and D1's GPU target were not read.

The evidence is in `docs/archive/2026-12-27-canvas-comparison-retake/`. The
times and the shares are derived by `scripts/report.py` and
`scripts/amended.py`, as `tables.txt` and `amended.txt`, and the draws are in
`patched/shots-painter/logcat.log`. The GPU and CPU values of each round and the
procedure are in `docs/design/android-toolchain.md`, "The six rows after step 2b
(2026-12-27)"; the share above 17 ms and the cadence of each round are in
`tables.txt`.

### Against the corrected Canvas (2026-12-28)

The six rows on the Pixel 5 from one unpatched player of `cfff3303`, the commit
of pull request #1521, in six interleaved rounds, by D1 as amended on
2026-12-28. A is 0.167 ms. Milliseconds, means over the rounds; the total of a
round is its GPU plus its CPU:

| scene        | state      | comparison | painter | Canvas | difference |  band | verdict       |
| ------------ | ---------- | ---------- | ------: | -----: | ---------: | ----: | ------------- |
| `surfaces`   | rest       | GPU        |   2.045 |  1.925 |     +0.120 | 0.086 | met           |
| `surfaces`   | rest       | CPU        |   7.361 |  7.209 |     +0.152 | 0.140 | met           |
| `surfaces`   | rest       | total      |   9.406 |  9.134 |     +0.271 | 0.138 | **no result** |
| `surfaces`   | transition | GPU        |   1.985 |  1.926 |     +0.059 | 0.154 | met           |
| `surfaces`   | transition | CPU        |   7.963 |  8.522 |     -0.559 | 0.153 | met           |
| `surfaces`   | transition | total      |   9.948 | 10.448 |     -0.500 | 0.307 | met           |
| `typography` | rest       | GPU        |   1.511 |  1.562 |     -0.051 | 0.082 | met           |
| `typography` | rest       | CPU        |   7.031 |  6.981 |     +0.050 | 0.495 | met           |
| `typography` | rest       | total      |   8.542 |  8.543 |     -0.001 | 0.561 | met           |
| `typography` | transition | GPU        |   1.510 |  1.610 |     -0.100 | 0.042 | met           |
| `typography` | transition | CPU        |   7.666 |  8.042 |     -0.376 | 0.234 | met           |
| `typography` | transition | total      |   9.175 |  9.651 |     -0.476 | 0.243 | met           |
| `layout`     | rest       | GPU        |   1.465 |  2.118 |     -0.653 | 0.066 | met           |
| `layout`     | rest       | CPU        |   6.832 |  6.846 |     -0.014 | 0.372 | met           |
| `layout`     | rest       | total      |   8.297 |  8.964 |     -0.666 | 0.426 | met           |
| `layout`     | transition | GPU        |   1.443 |  2.145 |     -0.702 | 0.050 | met           |
| `layout`     | transition | CPU        |   7.214 |  7.759 |     -0.546 | 0.242 | met           |
| `layout`     | transition | total      |   8.656 |  9.904 |     -1.248 | 0.255 | met           |

Each `gpuFrameTime` mean is below the refresh period, so it is the comparison on
every row.

**`surfaces` at rest was then read alone in twelve rounds**, from the same
player. The standard error is that of the twelve paired differences:

| comparison | painter | Canvas | difference | standard error |  band | painter above | verdict       |
| ---------- | ------: | -----: | ---------: | -------------: | ----: | ------------- | ------------- |
| GPU        |   2.030 |  1.922 |     +0.107 |         0.0012 | 0.012 | 12 of 12      | met           |
| CPU        |   7.276 |  7.181 |     +0.095 |         0.0189 | 0.215 | 11 of 12      | met           |
| total      |   9.306 |  9.104 |     +0.202 |         0.0185 | 0.205 | 12 of 12      | **no result** |

**`surfaces` at rest is accepted as parity with its excess recorded**, by the
owner's ruling of 2026-12-28. The other choice put to the owner was to remove
the excess first. GPU and CPU are each within A. **Comparison 3 is not met on
this row**: the painter's total is 0.202 ms above the Canvas's, which is 1.2 %
of the budget against 1 %. That is above A by 0.036 ms, or 1.9 standard errors.
By the band rule it reads "no result", and the best estimate is slightly over.
Story #1518 carries the excess. In the six rounds above, the total of this row
is above A by 0.105 ms, also inside the band. Both sessions give the same three
verdicts on this row.

- **On the GPU, what moved between the two sessions is the Canvas.** On
  `surfaces` at rest its GPU mean went down by 0.190 ms from 2026-12-27, and the
  painter's, whose code is the same, moved by 0.013 ms. The painter's CPU mean
  rose by 0.143 ms and the Canvas's by 0.019.
- **Three timed launches of the six rounds composed 31 to 34 frames per second**
  and were kept, because the rule on such launches is later: `r4-rest-painter`,
  `r4-transition-canvas` and the floor `r6-rest-none`. The first two read up to
  0.15 ms higher on GPU and 0.37 ms higher on CPU than the mean of the other
  rounds of their rows. Without them every verdict above is the same. The twelve
  rounds have no such launch.
- **With the composed frames alone as the divisor**, the CPU and the total of
  the three rows at rest have no result in the six rounds, because of
  `r4-rest-painter`. Without the two launches of round 4 the verdicts are those
  of the table, and in the twelve rounds they are the same.
- **By D1 as it stood on 2026-12-27**, `surfaces` at rest would fail on GPU in
  both sessions (0.120 ms above, band 0.086; 0.107, band 0.012), and on CPU in
  the six rounds (0.152, band 0.140) but not in the twelve (0.095, band 0.215).
- **The Canvas of these two sessions set a text's string once**, so in the
  `typography` transition it did not typeset the readout that changes, and did
  less work there than a faithful one. The row was read again on 2026-12-29 with
  a Canvas that sets the new string, in the section below (issue #1524).

**Not verified**: the clocks of the GPU and the CPU, the cause of the 30 Hz
composition, why the painter's CPU mean is higher than on 2026-12-27 on every
row, and any other phone.

The evidence is in `docs/archive/2026-12-28-canvas-comparison-corrected/`, where
`recompute.py` derives the numbers of this section from the logs, as
`recompute.txt`. The rounds and the procedure are in
`docs/design/android-toolchain.md`, "The six rows against the corrected Canvas
(2026-12-28)".

### `typography` in a transition, with the changed string set (2026-12-29)

The Canvas now sets the readout's string when a commit changes it (issue #1524).
Six rounds of this row on the same Pixel 5, from one unpatched player of
`b434a096`, by the same rules. Milliseconds, means over the rounds:

| comparison | painter | Canvas | difference |  band | painter above | verdict |
| ---------- | ------: | -----: | ---------: | ----: | ------------- | ------- |
| GPU        |   1.492 |  1.609 |     -0.118 | 0.044 | 0 of 6        | met     |
| CPU        |   7.589 |  8.008 |     -0.419 | 0.167 | 0 of 6        | met     |
| total      |   9.081 |  9.617 |     -0.536 | 0.159 | 0 of 6        | met     |

**The verdicts do not change. The cost of setting the string is not measured**:
no reading with and without it was taken in one session. The rules of this
session predicted a higher CPU mean for the Canvas than on 2026-12-28, and it is
0.034 ms lower, with the painter's 0.077 ms lower, both inside the bands. The
pulse changes one string twice a second, so its cost is spread over about 30
frames.

`b434a096` compared the glyph ids alone. The version that was merged also
compares the places of the glyphs, and creates a text object for a node that was
empty at load. This row was not read again with it.

Three launches composed about 33 frames per second, two of the painter and one
of the Canvas. The rules refuse such a launch, and each was taken again in its
place. The evidence is in `docs/archive/2026-12-29-canvas-text-change/`.

## Consequences

- **The first ten stories of epic #1441 cite D1, D2 and D3 by name**, and no
  story re-derives the criterion, the rules or the instruments. Story #1443
  builds D3's thread-time instrument and the URP floor its own title names;
  story #1444 builds the Canvas entries to D2 and the empty entry that is D3's
  floor, which its `-renderer none` argument selects; and story #1451 read the
  comparison table against D1. That story was to close the epic. It did not,
  because on 2026-12-23 the GPU clause failed (ruling 1 above) and process CPU
  was not lower on `layout` at rest (ruling 2 above). In the reading of
  2026-12-28 five of the six rows meet D1, and the owner accepts the sixth,
  `surfaces` at rest, as parity with its excess recorded; story #1518 carries
  that excess. Story #1504 is an eleventh story of the epic that this record
  binds as well. The owner closed the epic and that story on 2026-12-28.
- **This record binds those stories and does not itself decide when the slice
  closes.** Epic #1441 is gating on v0.21 by the owner's ruling of 2026-09-05,
  which `docs/roadmap.md` records; that gating status, not this record, is what
  held the slice open while the epic was open. Since 2026-12-28 the slice is
  held open by gating epic #1107 alone.
- **The budget record's D1 remains a separate obligation**, and meeting D1 here
  does not meet it. Every compositor reading a story takes under D3 serves both
  records, so a story reports its scene against both; issues #1413 and #1293
  keep the obligations the budget record gives them.
- **Issue #549 stands.** This record names one device, one extent and one
  display mode, exactly as the budget record does. A reading on another device
  or another display class is a new row, and no display geometry is pinned by
  the specification.
- **Every reading this record is met by lives elsewhere.** Where the painter
  stands today is in "Results against D1" above and in
  `docs/design/android-toolchain.md`, "The six rows against the corrected Canvas
  (2026-12-28)". The first per-scene `frameReady` cadence means and the shaded
  areas derived with no device are in that file, "The Unity host's presented
  rate, and what bounds it": PR #1409 landed that section and PR #1431 added the
  per-scene cadence table to it. The first comparison against D1 is the section
  after it, "The Unity painter beside a faithful Canvas (2026-12-23)", and its
  raw readings are under `docs/archive/2026-12-23-v021-canvas-comparison/`. The
  raw readings of the later comparisons are under
  `docs/archive/2026-12-27-canvas-comparison-retake/`,
  `docs/archive/2026-12-28-canvas-comparison-corrected/` and, for `typography`
  in a transition alone, `docs/archive/2026-12-29-canvas-text-change/`.

## Alternatives considered

- **Shader first, baseline later.** Rejected: it optimises against a number that
  does not exist, and the saving the budget record's D3 projects for the opaque
  core — about 7 ms of the 31 — was refuted on the device, where the build that
  took it lengthened every scene instead
  (`driftsys/dashscene-v021-lanes/probe-1412/RESULTS.md`, outside this
  repository; story #1412).
- **Replace `BatchRendererGroup` for every class.** Cleanest parity with the
  lean painter, and the argument is real: no showcase scene draws a lit class
  today. Not taken here, because D1 of `unity-painter-uses-brg.md` put every
  material class on that one path, the lit ones included, and **withdrawing that
  path wholesale is the owner's call rather than this epic's**. What story #1448
  does is narrower and is within the epic: it moves the two blended classes off
  BatchRendererGroup and leaves D1's lit half standing, on the shape
  `brg-draw-command-order-is-not-guaranteed.md` D5 measured — a draw command
  carrying `HasSortingPosition` names exactly one visible instance. Story #1447
  reads what that shape costs on the device before story #1448 is written.
- **A tolerance above the Canvas, 5 %.** Proposed and refused by the owner on
  2026-09-05: the criterion was then at or below, and story #1450's pass was
  what was expected to make "below" reachable. The allowance of 2026-12-28 is a
  share of the frame budget and not of the Canvas's time.
- **An allowance of 10 % of the Canvas's frame** (2026-12-28 amendment, as are
  the two below). The owner's first wording. 1 % of the budget replaced it,
  because a relative allowance scales with the scene's cost and grows on a heavy
  scene.
- **An allowance on the total only.** Not taken: the owner ruled that the GPU
  and the CPU are compared separately, and then the total. A total alone would
  let a gain on one hide a loss on the other.
- **Removing the 0.036 ms on `surfaces` at rest before recording.** Not taken by
  the owner, who accepts the row as parity; story #1518 carries the excess.
- **Keeping "lower" on CPU at rest, and holding the epic open on story #1518**
  (2026-12-27 amendment). Not taken by the owner: what is left at rest is one
  tick and the submission of the draws, and the Canvas probably pays a similar
  cost (D1), so the story is deferred.
- **Waiting for the depth experiment before choosing the overdraw mechanism.**
  Offered and refused: the occlusion pass needs no driver behaviour and is
  derived without a device, so it is committed now, and R-T2's depth-tested form
  was left as a possible further step under story #1412's own experiment, until
  the owner's ruling of 2026-10-11 that D4 records.
- **Reducing resolution or render scale.** The budget record already rejects it
  as a route; it stays a diagnostic.
- **Raising the URP render scale until the renderers leave the panel rate**, so
  that the cadence ranks them (2026-12-23 amendment, as are the four below).
  Refused by the owner on the ground that a screen-space-overlay Canvas ignores
  render scale, which breaks rule 1 of D2; the baseline as built uses
  `RenderMode.ScreenSpaceCamera`, so that ground does not describe it.
- **Heavier variants of the scenes**, for the same purpose. Refused: D1 makes
  another scene a new row, not a reading of the existing one.
- **Recording "met at the panel rate, unranked".** Kept only as the fallback had
  `gpuFrameTime` failed its device check, which it passed on 2026-10-12.
- **Publishing `cpuFrameTime` beside `gpuFrameTime`.** Refused: the same probe
  read 16.67 ms on every arm, which is the paced frame and not work.
- **Counting drawn frames in the GPU-time window, as the thread-cost line
  does.** Refused: a settled scene draws no frames, so the window would never
  close at rest, which is one of the two states D1 requires.
- **The cheapest possible Canvas as the baseline.** Refused as the criterion:
  flat `Image`s and legacy `Text` are not the same picture. It may still be read
  once as a floor, and no story here does so.
- **Placing the work on the non-gating epic #1120.** Refused: the owner wanted
  the slice held open on this criterion, which is why #1441 was made gating.
- **Occlusion in the C# packer alone.** The first draft of the mechanism,
  refused later the same day when the owner asked whether the work benefits the
  lean painter. One pass on the shared side costs a C ABI change and provides
  both painters, with one implementation and one set of tests.
- **Baking more at import.** Weighed and left out, kind by kind: gradient strips
  as a `dashpack` derivation (microseconds at load, and an animated paint needs
  a run-time re-bake anyway), a static-or-dynamic flag per node (the dirty set
  already carries it), pre-shaped static strings as a per-target derivation
  (startup rather than the frame, so the loading-performance class and not this
  epic), a pre-solved layout (refused outright: P1 forbids resolved x/y/w/h in
  the document, whatever it would cost), and pre-composited static subtrees as
  bitmaps (resolution-dependent, bandwidth on a tiler, and P1). Only the kind
  set survived, as story #1449's per-document specialisation.
