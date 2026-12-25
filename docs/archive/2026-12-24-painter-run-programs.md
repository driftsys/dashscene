# The Unity painter draws each ordered run with a program for its kind

    status    ARCHIVED 2026-12-25 — specification of step 2a of story #1504,
              implemented. The owner chose the three steps and their order and
              delegated the decisions inside them. Every ruling here is the
              session's unless a sentence names the owner. Amended on
              2026-12-24 after a cross-check. The clip key has three states,
              from a measurement added on 2026-12-25 (section 5, alternative
              E). Its content is owned by "Two draw paths" of
              docs/design/unity-csharp-host.md, and its reading by "The run
              programs, an interim reading (2026-12-25)" of
              docs/design/android-toolchain.md.
    not as    Four statements below differ from what was built, and the records
    built     above are right:
              - 6.2, 6.3 and 7: a program with one clip box needs 9
                interpolant locations. It has 8, one with the loop 6 and any
                other 5.
              - 6.4: a rotated instance keeps the loop, and a NaN selects it.
                Both select clip code. With exactly one clip box that is the
                one-box program of a kind program, and otherwise the loop.
              - 6.4: the clip test. It also keeps clip code where the edge
                width is small against the coordinates.
              - 6.4: `MostOrderedRuns` is provisional. It was measured, and
                stays 64.
    scope     the ordered draw path of `unity/com.driftsys.dashscene`:
              `Runtime/Shaders/DashsceneInstance.hlsl` under
              `DASHSCENE_PROCEDURAL`, `Runtime/DrawRouting.cs`,
              `Runtime/Engine/BrgPainter.cs`,
              `crates/dashscene-gpu/src/shaders/sdf.wgsl`, the gates in
              `unity/package-gate`, `unity/editor-compat`, `unity/render-gate`
              and `unity/ffi-check`, and the records named in section 9
    evidence  docs/archive/2026-12-24-painter-run-programs/, whose README lists
              what it holds of `probe2-1504/` and `step2a-1504/`

## 1. Intent and why

After step 1 the painter's GPU frame time at rest on the Pixel 5 is 6.92, 3.01
and 3.73 ms on `surfaces`, `typography` and `layout`. The Canvas reads 2.19,
1.61 and 2.17 ms. The criterion in
`docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md` asks
for the painter's GPU time to be at or below the Canvas's, so epic #1441 stays
open.

The probe of 2026-12-24 found three causes for what remains.

- **Arithmetic per pixel that is constant per corner.** The fragment stage
  centres the position, clamps the radii, and computes gradient coordinates,
  stroke limits and atlas coordinates for every pixel. All of these are linear
  in the position or constant over the quad.
- **One program for every kind of paint.** A solid pixel runs a program that
  also holds the gradient, stroke and glyph code.
- **Clip code for every instance when one is clipped.** `DS_HAS_CLIPS` is set
  for the whole document. On `typography` one glyph of 375 is cut by a clip, on
  `surfaces` 4 instances of 88, and every other instance runs the clip loop.

The probe's arm XC removes all three and reads 3.12, 1.57 and 1.50 ms. That is
at the Canvas on `typography` and `layout`. `surfaces` needs step 2b (a program
per gradient type and for square solids, and strokes without their empty
middle), which is a separate design.

## 2. Goals, non-goals, anti-goals

**Goals**

- G1. On the ordered path, the vertex stage computes every value that is
  constant or linear over the quad, and the fragment stage only evaluates.
- G2. Each ordered run is drawn by a program that holds the code of its own kind
  (solid, gradient, stroke, glyph) and no other.
- G3. A run whose instances all lie fully inside their clip boxes is drawn by a
  program with no clip code.
- G4. The shading formulas stay single-sourced (R-T5): no formula of `sdf.wgsl`
  is repeated by hand in HLSL.
- G5. Measured on the Pixel 5 as a whole, at rest and in a transition, GPU and
  CPU, against the Canvas and the empty floor in the same session.

**Non-goals**

- The BatchRendererGroup path (`LitOpaque`, `LitCutout`). It keeps today's
  `DsShade` and today's use of the `DS_HAS_*` keywords.
- Step 2b: a program per gradient type, a program for square solids, hollow
  strokes.
- A run on OpenGL ES. Issue #1492 holds that limit.
- Meeting the criterion on `surfaces`. This step is expected to leave it near
  3.1 ms against 2.2.
- Warming the new programs before their first draw. A first use during a
  transition may stall on pipeline creation; the transition rows of section 8.3
  show whether it does.

**Anti-goals**

- A document that alternates kinds must not cost one draw per instance without a
  bound (section 6.4).
- No picture change except the one named in section 8.2.
- No second copy of a shading formula.
- No change to what the native painter in `dashscene-gpu` draws.

## 3. How it works today

- `DrawRouting.CutRuns` cuts contiguous instances where `OrderedKeyOf` changes:
  the class material, or a glyph's atlas index. Runs are never sorted.
  `BrgPainter.CutRuns` maps each key to a material, and
  `OrderedDrawPass.RecordRenderGraph` issues one `DrawProcedural` of 6 vertices
  per instance for each run. `BrgPainter.Draw` packs and recuts on every call.
- Materials: one class material, made in the constructor, and one text material
  per atlas, made in `SetAtlases`. `BrgPainter.ApplyKindSet` sets `DS_HAS_CLIPS`
  and `DS_HAS_STROKES` on every material from the document's kind set (story
  #1449). Both are local keywords. The render gate requires every material to
  agree (`KindSetKeywordAgreement`, `JudgeKindSetAcrossMaterials`).
- `DsVaryings` under `DASHSCENE_PROCEDURAL` carries `local`, `placed` and six
  flat members (`quad`, `corners`, `opacity`, `paint`, `row0`, `row1`): 8
  locations. `DsShade` branches at run time on the kind in the paint row.
- `DsClipCoverage` loops over the instance's clip boxes in the fragment stage
  and reads `_DsClipBoxes` there. No CPU code knows whether an instance lies
  inside its clip.
- The edge width is one uniform, `BrgPainter.EdgeWidth`, constant over a quad.
  The frame-loop sample sets it again on every commit.

## 4. Constraints

- **R-T5.** `Sdf.hlsl` is generated from `sdf.wgsl` by `just sdf-hlsl`, and
  `sdf_hlsl_is_generated.rs` checks it. The probe's per-corner arms repeated the
  box distance, the edge ramp, the stroke and the gradient formulas by hand. A
  real change must not. The glyph's atlas mapping is not in `sdf.wgsl`: it is
  hand-written in `DsMsdfSample`, which the rule's gate allows, and it stays
  there.
- **R-E6.** Every declared variant is kept. `UnlitOverlay` has 16 keyword
  combinations today.
- **Storage buffers in the vertex stage.** At most four per program
  (`MostVertexBuffers` in the editor gate), which is the most Vulkan guarantees
  per stage.
- **Draw order.** Blended instances are drawn in document order. A run cannot be
  reordered to join another of the same kind.
- **Never nest a conditional inside an `#ifdef DASHSCENE_PROCEDURAL` block**
  (the repository's shader rule from story #1448).
- **Gates that pin today's shape.** Each is updated in the same commit as the
  code it pins:
  - editor gate (`unity/editor-compat/DashsceneEditorCompat.cs`): `KindSets`,
    `GlesTextSets`, `DotsTextSets`, `CheckGlesText`, `CheckDotsGlesText`,
    `RowsPerPath`;
  - package gate (`unity/package-gate/tests/`): `fragment_reads.rs`,
    `procedural_variant.rs`, `kind_set_keywords.rs`,
    `single_instance_commands.rs`, `ordered_draw_path.rs`,
    `paint_heap_binding.rs`, `settle_path.rs`, `sdf_hlsl_is_generated.rs`,
    `layer2_conformance.rs`;
  - render gate (`unity/render-gate/DashsceneRenderGate.cs`):
    `JudgeKindSetKeywords`, `JudgeKindSetAcrossMaterials`, and
    `BrgPainter.KindSetKeywordAgreement` which they call;
  - `unity/ffi-check/Program.cs`, which calls `OrderedKeyOf`, `CutRuns` and
    `KeyedRun`;
  - conformance: `SdfConformance.compute`, `conformance.wgsl`, the pins in
    `DashsceneHlslConformance.cs`, `conformance/layer2-probes.json`.
- **`KindSets` enumerates only `DS_HAS_*` words and takes their power set**, and
  it also feeds `CheckDotsGlesText`. A keyword with another prefix is silently
  not compiled by the gate, and one-of-many keywords would be combined. The
  gate's enumeration is extended so every program that can be drawn is compiled
  and scanned, without multiplying `DotsTextSets`.

## 5. Alternatives considered

- **A. Per-corner arithmetic only (probe arm D).** 4.18, 2.36 and 2.13 ms.
  Reaches the Canvas on `layout` only. Rejected as the whole step; kept as a
  part, and as the fallback program of section 6.4.
- **B. Programs per kind only (arm E).** 4.96, 2.43 and 3.12 ms. Pictures
  identical. Rejected as the whole step; kept as a part.
- **C. A and B and a clip key together (arm XC).** 3.12, 1.57 and 1.50 ms.
  **Chosen.** The probe showed that the parts do not add up (DE is slower than D
  on `surfaces` by 0.13 ms; EC is slower than E on `typography` by 0.18 ms, not
  explained), so the step is built and measured as a whole.
- **D. Everything in one change, including step 2b (arm XG).** 2.11, 1.59 and
  1.51 ms. Rejected for this step: hollow strokes change the vertex count per
  draw and the picture on 210 pixels, and the review of step 1 took two passes
  on a smaller change. It is the next step.
- **E. The states of the clip key.** XC had three: none, one box passed from the
  vertex stage, the loop. Every clipped instance in the three scenes has one
  box, so XC never ran the loop. The one-box state costs three more interpolant
  locations (9, where today uses 8) and a second way to evaluate a clip. In a
  kind program its vertex stage still reads four tables, so the buffer limit is
  not the obstacle there; the general program with strokes would read five and
  would keep two states. **Ruled: three states in the kind programs.** A key
  with two states was preferred if it cost the same. The added probe arm XC2
  (`probe2-1504/xc2/`) measured it with per-corner arithmetic: equal on
  `typography` and `layout`, and 0.22 ms above XC on `surfaces` (3.355 against
  3.135, spread 0.010), where four clipped gradients take the loop. `surfaces`
  ends 0.08 ms below the Canvas with every step of the probe, so 0.22 ms decides
  the criterion there.
- **F. Dynamic branching on a per-instance flag in place of keywords.** Not
  probed. Rejected without a measurement, on the reading that cost follows what
  a program contains more than what it executes. EC against E on `typography`
  does not fit that reading, so this is a judgement, not a finding.
- **G. New keywords for the clip state.** Rejected. `DS_HAS_CLIPS` is already
  local and per material, and the probe set it per run. A new pair would take
  `UnlitOverlay` from 16 combinations to 128; reusing `DS_HAS_CLIPS` gives 64.
- **H. Materials created on first use.** Rejected. A late material misses the
  heap binding (`BindHeap` runs only when a binding is pending), and a text
  material also misses its atlas, `_DsGlyphs` and `EnableProcedural`. All
  materials are made where today's are made.

## 6. The design

### 6.1 The shading formulas split in two, in `sdf.wgsl`

Each formula the fragment stage evaluates today is split into a part that takes
the quad's constants and a part that takes the interpolated value:

- **The rounded box distance.** The centred position and the clamped radii are
  per corner; the distance from them is per pixel. The radius is still selected
  per pixel, because the quadrant changes inside a quad. The existing function
  becomes the exact composition of the two parts.
- **The edge ramp and the stroke.** The per-pixel part takes distances already
  divided by the edge width, so it has no division. The native painter does not
  call it: `stroke_coverage` stays the expression it is today, so that neither
  the native painter nor the BatchRendererGroup path pays for the split, and a
  test shows that the two agree for a width above zero. The Unity vertex stage
  passes the quad's limits divided by the edge width, and the fragment stage
  subtracts. The two differ in rounding only, and only on the Unity side.
- **An edge width of zero or less.** `coverage` has a branch for it today. The
  split keeps that behaviour, and a conformance probe checks it.
- **The gradient.** `gradient_local` is per corner; the `_t` functions and the
  ramp are per pixel. Today each `_t` function calls `gradient_local` itself, so
  each is split into a part that takes the local coordinate, with the existing
  function as the composition.

The existing WGSL functions keep their names, signatures and results, so the
native painter and its golden images do not change. `Sdf.hlsl` is regenerated.
The conformance layer gains probes for each new part.

### 6.2 The vertex stage and the interpolants

Under `DASHSCENE_PROCEDURAL`, `DsVertex` calls the per-corner parts and writes
their results. Linear values are interpolated; constants are `nointerpolation`.
The probe needed 6 locations without clips and 7 with the loop, for every kind.
A program with one clip box needs 9, one more than today; the others stay
within 8. The vertex stage of each program reads at most four tables.

### 6.3 One program per kind, and the clip key

**Kind.** One new one-of-many local keyword group on `UnlitOverlay`: solid,
gradient, stroke, or none. With none, the fragment stage compiles the general
program, which draws any kind and honours `DS_HAS_STROKES` as today. `Text` has
the glyph kind only and gains no keyword. With the clip group below,
`UnlitOverlay` goes from 16 keyword combinations to 96.

**Clip.** `DS_HAS_CLIPS` becomes one name of a one-of-three local group: no clip
code; one box, read by the vertex stage and passed in interpolants; or the loop
in the fragment stage (`DS_HAS_CLIPS`). On the ordered path the state is set per
material from the run, no longer from the document. An instance is "one box"
when it has exactly one clip box and the test of section 6.4 does not say
"none". The one-box arithmetic calls the same parts of section 6.1 as the loop.
The general program has two states only (none, or the loop): with strokes its
vertex stage would read a fifth table.

Both the general program and the kind programs use the per-corner arithmetic of
section 6.2, so the choice of program changes no pixel.

The BatchRendererGroup path's materials keep both `DS_HAS_*` keywords set from
the document.

### 6.4 Cutting runs

`OrderedKeyOf` gains the kind and the clip state, so `CutRuns` also cuts where
either changes. The kind comes from the packed instance. The clip state is
computed in the cut, on every `BrgPainter.Draw`, from the current `EdgeWidth`: a
value kept in the packed frame would go stale, because `TryPackDirty` rewrites
dirty instances only and the edge width can change without dirtying any.

**The clip state of an instance is "none" only when its clip coverage is 1 over
its whole quad.** The test has the geometry of the probe's
(`ProbeClipsNothing`): the instance's grown quad, enlarged by the edge width on
every side, lies inside each of its clip boxes, with the box's corner radius
taken off on one axis. It is conservative. A rotated instance keeps the loop,
and every comparison is written so that a NaN selects the loop, which the
probe's code does not do, so that code is not copied. This is new CPU logic with
its own tests: an instance that touches the clip edge, one inside a rounded
corner's square, a rotated one, and a NaN.

**A bound on the number of draws.** When the cut by kind and clip state gives
more than `MostOrderedRuns` runs, the frame is cut as today (class material and
atlas only) and drawn with the general program and the document's `DS_HAS_*`
keywords. That program has the per-corner arithmetic, so crossing the bound
changes the cost and no pixel, and needs no hysteresis. The fallback costs at
most what arm D costs, which is below today.

`MostOrderedRuns` starts at 64, a provisional value: the three scenes need 18,
12 and 3 runs. Section 8.3 measures the CPU cost per draw on a document made for
it, and the value is revised from that reading.

### 6.5 Materials

All materials are made where today's are made: the class materials (three kinds
by three clip states, and the general program by two: 11) in the constructor,
and the text materials (three clip states per atlas) in `SetAtlases`.
`BindHeap`'s loop, `EnableProcedural`, `ReleaseAtlases` and `Dispose` cover
every one. `ApplyKindSet` sets `DS_HAS_STROKES` on the general materials and
leaves `DS_HAS_CLIPS` to the variant.

The render gate's agreement checks change from "every material carries the
document's keywords" to "every material carries the keywords of its own kind and
clip state", so a material that is wired wrongly still fails.

## 7. Left to the builder

- The names of the keywords, the new WGSL functions and the new interpolants.
- The exact layout of the interpolants, within 8 locations, or 9 with one clip
  box.
- How the editor gate enumerates the new programs, provided every program that
  can be drawn is compiled and scanned.
- How the split keeps the zero-width branch.

## 8. How it is verified

### 8.1 Gates

- `just test`, `just lint`, `just build`. The native painter's golden images do
  not change.
- `just sdf-hlsl` leaves no difference; `just unity-conformance` passes with the
  new probes.
- `just unity-editor`, `just unity-render`, `just unity-ffi`,
  `just unity-demo 6000.3.23f1 compare`.
- The editor gate compiles every kind and clip program on the ordered path and
  checks, per program, on the compiled text:
  - the vertex stage reads at most four tables;
  - a solid or gradient program reads neither `_DsStrokes` nor `_DsGlyphs`, and
    a stroke program does not read `_DsGlyphs`;
  - a solid or stroke program samples no texture;
  - the fragment stage reads `_DsClipBoxes` when `DS_HAS_CLIPS` is set and no
    table otherwise;
  - the row loads per program equal a value stated per kind (`RowsPerPath`
    becomes a table).
- Each new or changed check is mutated once to show it fails.

### 8.2 Pictures

The work is ordered so the two kinds of change are checked apart.

- **Programs per kind, the clip key and the bound change no pixel.** Checked on
  the Mac against pictures taken from `main` before the first task, and on the
  phone against the pictures of the step 1 confirmation.
- **The per-corner arithmetic changes pixels at edges and glyphs**, because a
  value is interpolated after a division and not before it. The probe saw 23, 60
  and 3 pixels on the three scenes, by at most 2 levels of 255. Accepted when:
  every differing pixel is within 2 levels, the count per scene is at most 200,
  and the edges of `layout` pass. On the phone that is `edges.py` with no edge
  above 0.015. On the Mac the same limit applies when the base picture passes
  it; if the base is already over on an edge, that edge may not move from its
  base value by more than 2 levels of 255. A difference outside that is a defect
  to explain, not to accept. The count of 200 is for the three showcase scenes.
  Any other picture, such as a render-gate frame, may differ by 1 level on more
  pixels than that when sampled pixels are shown to be the correct rounding of
  the exact value.

**A limit of the one-box program, measured with a float32 port of both forms and
not on a GPU.** The one-box program computes `ramp(sdf((p-c)/w, h/w, R/w))`,
where the loop computes `ramp(sdf(p-c, h, R)/w)`. On samples at the edges of
clip boxes, the largest difference between the two, in levels of 255, was 0.033
at an edge width of 1 and 0.069 at 0.5, both with coordinates up to 1300; 0.50
at an edge width of 1 with coordinates up to 20000; and 5.6 at an edge width of
0.01 with coordinates up to 1300. In the last case float32 rounding limits both
forms. The difference is accepted, and no routing rule is added for it.

### 8.3 The phone session

One player, built from the branch plus the probe's documents, with the Canvas
and the empty floor. The criterion's procedure (D1 of the decision record):

- display rotated, `measure/android/unity-frame-cost.sh`, the installed hash
  checked before each launch, launches interleaved, at least two rounds;
- a reading is at least three windows after the first is dropped;
- the three scenes at rest and with `-pulse 0.5`;
- GPU frame time and process CPU per presented frame are both read. The CPU
  comparison uses the band the owner ruled on 2026-12-24: the larger
  round-to-round spread of the two renderers, and a difference inside it is no
  result. `layout` at rest was 0.09 ms above the Canvas on CPU in the last take.
- Draw counts are recorded per scene.
- **The CPU cost per draw** is read on a document made for it: several hundred
  instances whose kinds alternate, drawn once with the cut of section 6.4 and
  once with today's cut, on the same player. The three scenes add 14, 1 and 2
  draws, which is too few to resolve against a spread near 0.1 ms.

Expected at rest, from the probe: near 3.1 ms on `surfaces` and 1.5 on `layout`.
On `typography` 1.6 is XC's reading and depends on alternative E. The probe
selected its controls inside the player and did not measure a transition or CPU,
so these are expectations, not acceptance values. The result is recorded as an
interim reading. The criterion is ruled on only after step 2b, with the six-row
retake.

## 9. Trace links and records

- Story #1504; epic #1441; issue #1492 (OpenGL ES and storage buffers in the
  vertex stage); issue #1512.
- `docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`
  (the criterion), `docs/decisions/tables-the-vertex-stage-reads.md`,
  `docs/decisions/unity-painter-uses-brg.md` (one `DrawProcedural` per run),
  `docs/decisions/brg-draw-command-order-is-not-guaranteed.md`.
- `docs/design/unity-csharp-host.md`, sections "Two draw paths (story #1448)",
  "The shading specialises by the document's kind set (story #1449)" and "What
  the gates see, and what none of them does".
- `docs/design/android-toolchain.md`,
  `docs/technotes/unity-painter-gpu-cost.md`,
  `docs/technotes/batch-renderer-group.md`, `docs/features.md` section 9, the
  package `CHANGELOG.md` and `README.md`.
- `docs/specification/03-target-hardware-rules.md`, R-T5;
  `docs/specification/07-embedding-and-distribution.md`, R-E6.
- Step 1: `docs/archive/2026-12-24-painter-fragment-reads.md`.
