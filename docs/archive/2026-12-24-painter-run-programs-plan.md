# Plan — each ordered run is drawn with a program for its kind

    status    ARCHIVED 2026-12-25 — plan, executed, for
              docs/archive/2026-12-24-painter-run-programs.md. The controller
              ruled on 2026-12-25 that the clip key has three states (Task 6).
              Its content is owned by "Two draw paths" of
              docs/design/unity-csharp-host.md.
    spec      docs/archive/2026-12-24-painter-run-programs.md

| task | what                                                       | editor | phone |
| ---- | ---------------------------------------------------------- | ------ | ----- |
| 1    | Base pictures and base compiled text                       | yes    | no    |
| 2    | Split the shading formulas in `sdf.wgsl`                   | yes    | no    |
| 3    | Per-corner arithmetic in the vertex stage, general program | yes    | no    |
| 4    | One program per kind, compiled and checked, not yet drawn  | yes    | no    |
| 5    | Runs cut by kind, the materials, the bound                 | yes    | no    |
| 6    | The clip state                                             | yes    | no    |
| 7    | Every Mac gate and picture, on the whole branch            | yes    | no    |
| 8    | One player, one phone session                              | yes    | yes   |
| 9    | Records, archive, ledger                                   | no     | no    |

## Global constraints

From the design (sections 2, 4 and 6), which decides where this plan is silent:

- **R-T5.** `Sdf.hlsl` is generated from `sdf.wgsl` by `just sdf-hlsl`, and
  `sdf_hlsl_is_generated.rs` checks it. No formula of `sdf.wgsl` is repeated by
  hand in HLSL. `just sdf-hlsl` must leave no difference. The glyph's atlas
  mapping is not in `sdf.wgsl`: it is hand-written in `DsMsdfSample`, and it
  stays there.
- **R-E6.** Every declared variant is kept.
- **Storage buffers in the vertex stage.** At most four in any program that can
  be drawn. At most 8 interpolant locations, or 9 in a program with one clip
  box.
- **Draw order.** Blended instances are drawn in document order. A run cannot be
  reordered to join another of the same kind.
- **Never nest a conditional inside an `#ifdef DASHSCENE_PROCEDURAL` block.**
  `procedural_blocks` in `shader_pragmas.rs` and the span scan in
  `ordered_draw_path.rs` take the first `#endif` as the block's end. Where the
  ordered path needs a conditional, define a macro once from
  `DASHSCENE_PROCEDURAL` and test that macro in an `#if` outside every such
  block.
- The BatchRendererGroup path keeps today's `DsShade` and today's use of the
  `DS_HAS_*` keywords, set from the document.
- The native painter's results and its golden images do not change.
- A document that alternates kinds must not cost one draw per instance without a
  bound.

Added for this plan:

- Branch `story/v021-fragment-cost-2`, worktree
  `<worktrees>/v021-fragment-cost-2`. Absolute paths and `git -C`; never the
  primary checkout. Run each `just` recipe from the worktree's root.
- Test first. Each failing test is run, and its message recorded in the task's
  report, before the code that makes it pass.
- A gate is updated in the same commit as the code it pins. Each new or changed
  check is mutated once to show that it fails, and the mutation is reverted.
- Shipped docs and comments describe the system as built. A sentence that the
  change makes false is corrected in the task that makes it false.
- Comments, commits and docs are in plain, literal English, with no idioms. Cite
  symbols, not line numbers.
- `just test` and `just lint` pass before each commit. After any editor run,
  `git status` shows no stray `.meta` file.
- An implementer never dispatches subagents and never uses the phone except in
  Task 8. **A Unity build stops the adb server**, so before each editor run make
  sure that no other lane is in a phone session.
- One commit per task that changes the repository. Subject under 100 characters.
  Issues are named as `Refs #N` only, and never in a sentence with an inflection
  of close, fix or resolve. Every commit message ends with:

      Refs #1504

      Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
      Claude-Session: https://claude.ai/code/session_01Fi6Xaj1iSCYkq2eqJW3YNu

Below, `<lanes>` is `driftsys/dashscene-v021-lanes`, `<step1>` is
`<lanes>/step1-1504`, `<probe>` is `<lanes>/probe2-1504`, `<out>` is
`<lanes>/step2a-1504`, and `<unity>` is
`/Applications/Unity/Hub/Editor/6000.3.23f1/Unity.app/Contents/MacOS/Unity`.
Shortened file names:

- `DashsceneInstance.hlsl` is in
  `unity/com.driftsys.dashscene/Runtime/Shaders/`; `UnlitOverlay.shader` and
  `Text.shader` are in `Runtime/Resources/Dashscene/` of that package;
- `DrawRouting.cs` and `KindSetKeywords.cs` are in its `Runtime/`, and
  `BrgPainter.cs` in its `Runtime/Engine/`;
- a `*.rs` gate is in `unity/package-gate/tests/`, except
  `layer2_conformance.rs`, which is in `crates/dashscene-gpu/tests/`;
- "the editor gate" is `unity/editor-compat/DashsceneEditorCompat.cs`, "the
  render gate" is `unity/render-gate/DashsceneRenderGate.cs`.

The probe's patch, `<probe>/patches/player2-on-fb1be677.patch`, shows one way to
write each part. It repeats formulas by hand, which R-T5 forbids. Read it, do
not copy it.

### Task 1: Base pictures and base compiled text — editor

Files: none in the repository, so no commit. Everything is under `<out>/base/`
and `<out>/scripts/`. No file outside `docs/wip/` has changed on the branch yet:
`git diff --stat fb1be677 -- . ':!docs/wip'` prints nothing. Record that.

1. `just unity-editor`. It prints `unity-editor: OK` and leaves the project
   `target/unity-editor-compat`.
2. Copy `<step1>/DumpGles.cs` to `<out>/scripts/`, and from there into
   `target/unity-editor-compat/Assets/Editor/`. Run it:

       DS_DUMP=<out>/base/gles <unity> -batchmode -quit \
         -projectPath <worktree>/target/unity-editor-compat \
         -executeMethod DumpGles.Run -logFile <out>/base/dump.log

   Pass: 20 files, none empty, and 20 `[dump]` lines that say `True`. Six are
   `*-DASHSCENE_PROCEDURAL*`, 14 are `*-DOTS_INSTANCING_ON*`.
3. `just unity-render`. It prints `unity-render: OK — frames in …`. Copy the
   frames to `<out>/base/render/`.
4. `just unity-demo 6000.3.23f1 compare`. It prints
   `PASS — every entry within the 0.28 band`. Copy `painter/` of the directory
   that it names to `<out>/base/compare/`.
5. Write `<out>/scripts/compare.py <dir-a> <dir-b> <most pixels> <most levels>`.
   For each picture it prints the number of pixels that differ and the largest
   channel difference, and it exits 1 when a picture is over a limit, when the
   shapes differ, or when the two directories do not hold the same names.
6. Take steps 2 to 4 a second time into `<out>/base-2/`. `compare.py … 0 0`
   exits 0 for both picture directories, and `cmp` finds every text equal.
   Without that, no later "identical" means anything: stop and report.
7. Control for `compare.py`: change one pixel of a copy by 3 levels. It exits 1
   with limits 0 0 and with limits 200 2.
8. Run `<step1>/mac-edges.py` on the `layout` picture, `base/compare/02.png`. It
   prints each edge's exact and measured coverage and has no exit code. Write
   `<out>/scripts/mac-edges-check.py`, which reads the same samples and exits 1
   where a measured value is more than 0.015 from the exact one, the limit of
   `edges.py`. **If the base picture is over that limit on an edge on the Mac,
   that edge's rule in later tasks is: its measured coverage may not move from
   the base value by more than 2 levels of 255 (0.008). Record which edges, and
   make the script take the base values as an argument (design 8.2).**

Write every command and exit code to `<out>/base/README.md`.

### Task 2: Split the shading formulas in `sdf.wgsl` — editor

Files: `crates/dashscene-gpu/src/shaders/sdf.wgsl`; the generated
`unity/com.driftsys.dashscene/Runtime/Shaders/Sdf.hlsl`;
`layer2_conformance.rs`; `crates/dashscene-gpu/tests/shaders/conformance.wgsl`;
`conformance/layer2-probes.json`; `unity/hlsl-conformance/`
(`SdfConformance.compute`, `DashsceneHlslConformance.cs`, `README.md`);
`sdf_hlsl_is_generated.rs`; `justfile` (`unity-conformance-negative`);
`docs/design/unity-csharp-host.md` ("The SDF math is generated, not ported").

**What is split** (design 6.1; the names are the builder's):

- `rounded_box_sdf`: a part that takes the centred point, the half size and
  radii that are **already clamped**. `clamp_radii` is the per-corner part. The
  corner's radius is still selected in the per-pixel part.
- `coverage`: a part that takes a distance already divided by the width, and has
  no division. **The branch for a width of zero or less stays in `coverage`.**
- `stroke_coverage`: a per-corner part that gives the band's two limits from
  width and alignment, and a per-pixel part that takes the two distances already
  divided by the edge width. **Amended after the task's review:**
  `stroke_coverage` stays the expression it was, composed from the band's limits
  and `coverage`, and does not call the per-pixel part; a test shows that the
  two agree for a width above zero.
- The four `gradient_*_t` functions: each calls `gradient_local` itself today,
  so each needs a part that takes the local coordinate. The design says they are
  already separate; they are not.

Every existing function keeps its name, signature and result, and becomes the
composition of its parts in the same order of operations.

**Test first.** Add the new functions to `sdf.wgsl` and run
`cargo test -p dashscene-gpu --test layer2_conformance`.
`every_function_in_the_shader_library_is_probed_or_named_as_a_helper` fails and
names each new function. Run `just test`:
`the_committed_hlsl_is_what_the_wgsl_compiles_to` and
`every_function_the_wgsl_declares_survives_into_the_hlsl` (`DECLARED_TODAY`, 17
today) fail too.

**Then:**

1. Probe every new function. None goes into `UNPROBED_HELPERS`. In
   `layer2_conformance.rs`: `probed_functions!`, `reference_value`,
   `entry_point_for`, `CASE_SPECS`, `fixture_args`. In `conformance.wgsl`, one
   `probe_*` entry point each. The expected value comes from the Rust reference,
   not from the shader.
2. The probes include: points in all four corners, and radii that were clamped;
   scaled distances at, inside and outside both ends of the ramp; `coverage` and
   `stroke_coverage` at widths of 0 and below 0, with `d` below, at and above 0.
   Add those last rows only where the table has none.
3. `cargo test -p dashscene-gpu --test layer2_conformance -- --ignored record_the_probe_table`,
   then `prim fmt --no-primignore conformance/layer2-probes.json`. In
   `git diff`, the rows of the existing functions are unchanged except for added
   ones.
4. `just sdf-hlsl`; raise `DECLARED_TODAY`.
5. In `SdfConformance.compute`, one `#pragma kernel` and kernel per function. In
   `DashsceneHlslConformance.cs`: `Pinned`, `PinnedProbes`, `PinnedValues`,
   `Pack`, and the remarks that count functions. naga appends `_` to a name that
   ends in a digit, so do not end a name in one.
6. Correct the counts in prose and in checks: "2 of 2555" and "exactly two of
   2555" in `unity-conformance-negative`; "thirteen", "eleven of the thirteen",
   "Twelve of thirteen" and 2555 in `unity/hlsl-conformance/README.md`; "the
   library's seventeen functions" in `unity-csharp-host.md`.

Mutations, each run and reverted:

| mutation                                               | caught by                                      |
| ------------------------------------------------------ | ---------------------------------------------- |
| the box part selects the left radius on the right      | `the_shader_matches_the_committed_probe_table` |
| `coverage` without its zero-width branch               | the same test                                  |
| swap the stroke's two limits                           | the same test                                  |
| one gradient part without its clamp or lift            | the same test                                  |
| edit one line of a new function in `Sdf.hlsl` by hand  | `the_committed_hlsl_is_what_the_wgsl_…`        |
| a kernel of `SdfConformance.compute` calls another one | `just unity-conformance`                       |

Verified by: `just test`; `just build`, with no file under `goldens/` changed;
`just sdf-hlsl` leaves no difference; editor: `just unity-conformance` passes,
`just unity-conformance-negative` passes with the new total. Then dump the GLES
text again (Task 1, step 2) to `<out>/task2/gles` and compare it with the base.
Expected: all 20 byte-identical, because the compositions are inlined. A
difference in a `DOTS_INSTANCING_ON` text is not accepted silently: record each
one, show that the arithmetic is the same, and report it before the commit.

Commit:
`refactor(gpu): split the shading formulas into per-corner and per-pixel parts`

### Task 3: Per-corner arithmetic in the vertex stage — editor

Files: `DashsceneInstance.hlsl`; `fragment_reads.rs`;
`sdf_hlsl_is_generated.rs`; `shader_pragmas.rs`, `ordered_draw_path.rs`,
`procedural_variant.rs` and `paint_heap_binding.rs` where a needle moves; the
"Two draw paths" section of `docs/design/unity-csharp-host.md`; the package's
`CHANGELOG.md`.

The general program only: no keyword and no C# change.

**Test first**, in `fragment_reads.rs`:

- `the_varyings_carry_the_instance_row_flat` pins the six flat members `quad`,
  `corners`, `opacity`, `paint`, `row0` and `row1`, their writes and their
  restore. Rewrite it for the new members: exactly which are interpolated and
  which are `nointerpolation`, that each is written once in `DsVertex`, and that
  the whole struct has at most 8 `TEXCOORD` locations. Fails: the old members
  are there.
- A new scan, `the_ordered_fragment_stage_only_evaluates`: the fragment stage's
  ordered path calls the per-pixel parts of Task 2 and calls none of
  `clamp_radii`, `gradient_local`, the stroke's limit function,
  `rounded_box_sdf`, `stroke_coverage` or the four original `gradient_*_t`. The
  one exception is `DsClipCoverage`, whose loop calls `rounded_box_sdf` and
  `coverage` as today. `DsVertex` calls each per-corner part. Fails: `DsShade`
  calls the whole functions.
- `FRAGMENT_FUNCTIONS`, `VERTEX_FUNCTIONS`, `one_function_reads_the_fixed_rows`,
  `the_fragment_stage_changes_no_value_that_crosses` and
  `the_fragment_stage_reads_only_what_crosses`: name the new functions and
  members. `the_stage_wrappers_pass_the_interpolants_through` stays.
- `sdf_hlsl_is_generated.rs`,
  `the_heap_row_widths_agree_across_the_three_places_that_state_them`: it pins
  `shape = stroke_coverage(d, params.x, params.y, aa);`. Keep that for the
  BatchRendererGroup path, and add the ordered path's use of stroke word 1.

**Then the shading** (design 6.2). `DsVertex` computes, for the ordered path:

- node kinds: the centred position and the half size divided by the edge width;
  the radii, clamped and then divided by it; for a gradient, `gradient_local`
  and the strip's v coordinate; for a stroke, the two limits divided by the edge
  width;
- a glyph: the atlas coordinate, its two clamp limits, and the pixel range;
- the colour, with the node's opacity multiplied into its alpha.

What is linear in the position is interpolated, and what is constant over the
quad is `nointerpolation`. `placed` stays, because `DsClipCoverage` needs it.

- The layout is the builder's, within 8 locations. The probe needed 6 without
  clips and 7 with the loop.
- **An edge width of zero or less** (`BrgPainter.EdgeWidth` is a public float).
  The division then gives an infinity or a NaN. The ordered path must still give
  1 for a distance of zero or less and 0 outside. How is the builder's choice.
  The fragment stage may read the uniform `_DsGlobals`, which is no table.
- **An unresolved glyph row** (`w` of the row is 0) still draws nothing.
- **`DsMsdfSample`'s mapping stays one piece of HLSL.** Split it in two there,
  and let both paths call the parts.
- `DsFixedRows` stays the only reader of `_DsPaints`, `_DsStrokes` and
  `_DsGlyphs`. The strip's v expression, `((float)row + 0.5) / _DsGlobals.w`,
  occurs once, in a function that both paths call:
  `both_painters_address_the_strip_row_the_same_way` reads it.
- The BatchRendererGroup path runs the code it runs today.
- Correct the comments that become false: the file header, `DsVaryings`,
  `DsInstance`'s static row, `DsShadeRows` and `DsShade`.

Mutations:

| mutation                                         | caught by                         |
| ------------------------------------------------ | --------------------------------- |
| drop one `nointerpolation`                       | the varyings scan                 |
| write one member from another's value            | the varyings scan                 |
| call `clamp_radii` in the ordered fragment stage | the new scan                      |
| a ninth `TEXCOORD`                               | the varyings scan                 |
| swap the stroke's two limits in `DsVertex`       | a scan or a picture: record which |
| remove the treatment of an edge width of zero    | see the next paragraph            |

**The zero width on the ordered path has no gate today.** Add a scan for the
guard, and show it in a picture once: set `EdgeWidth` to 0 in a scratch edit of
the render gate, compare the frame with one that the base gives under the same
edit, and revert the edit. Edges must be equal, and no pixel may be black or
missing.

Verified by:

- `just test`; `just unity-editor` prints `unity-editor: OK` (still at most four
  buffers, two rows, no 16-bit value);
- the GLES dump to `<out>/task3/gles`: the 14 `DOTS_INSTANCING_ON` texts are
  byte-identical to Task 2's. If one is not, the BatchRendererGroup path
  changed: stop;
- `just unity-render` passes, and `just unity-demo 6000.3.23f1 compare` passes.
  Copy both sets of pictures to `<out>/task3/`. Against the base:
  `compare.py … 200 2` exits 0 and `mac-edges-check.py` exits 0. For every
  picture that differs, record the count and the largest difference, and say
  which edge or glyph it is on. **A difference outside the limits is a defect to
  explain, not to accept.** The render gate's `control` frame draws no document
  and is identical.

Commit: `perf(unity): compute the per-corner shading values in the vertex stage`

### Task 4: One program per kind — editor

Files: `DashsceneInstance.hlsl`; `UnlitOverlay.shader`; the editor gate;
`procedural_variant.rs`; `kind_set_keywords.rs`; `fragment_reads.rs`;
`sdf_hlsl_is_generated.rs`; `<out>/scripts/DumpGles.cs`. `KindSetKeywords.cs`
gains the names (a gate compares them), and no C# enables one yet.

**The keyword group.** One line in `UnlitOverlay.shader`:
`#pragma multi_compile_local _ <solid> <gradient> <stroke>`. The names are the
builder's, with two limits: they must not equal `DS_KIND_FILL_SOLID`,
`DS_KIND_FILL_GRADIENT`, `DS_KIND_STROKE` or `DS_KIND_TEXT`, which are macros
with values, and they must not start with `DS_HAS_`, whose words `KindSets` in
the editor gate and `guarded` in `kind_set_keywords.rs` combine freely. They
start with `DS_` (`no_macro_replaces_a_name_that_is_not_the_packages`).
`Text.shader` gains none.

**Test first, without the editor:**

- `kind_set_keywords.rs`: a new test. The group is declared by
  `UnlitOverlay.shader` alone, on one line, with the empty choice first; each
  name is tested in `DashsceneInstance.hlsl` and spelled in
  `KindSetKeywords.cs`. Fails: no such line.
- `procedural_variant.rs`,
  `the_blended_shaders_declare_the_procedural_variant…`: the new pragma of
  `UnlitOverlay.shader`.
- `the_editor_gate_reads_the_compiled_gles_text` and
  `the_editor_gate_counts_the_rows_a_pixel_loads` pin `GlesTextSets`,
  `DotsTextSets`, `RowsPerPath`, the body of `KindSets` and the needles of
  `CheckGlesText` and `CheckDotsGlesText`. State the new expectations below.
- `fragment_reads.rs`, `each_kind_reads_its_own_rows` and
  `the_vertex_stage_reads_no_more_buffers_than_vulkan_guarantees`: the stroke
  arm is compiled for the stroke program too.

**Then the editor gate** (how it enumerates is the builder's choice):

- `CheckGlesText` reads every program that can be drawn and no other. For
  `UnlitOverlay.shader` that is 10: the general program with every combination
  of `DS_HAS_CLIPS` and `DS_HAS_STROKES` (4), and each kind with and without
  `DS_HAS_CLIPS`, without `DS_HAS_STROKES` (6). For `Text.shader`, 2. The count
  in `GlesTextSets` is exact.
- `KindSets(path, DotsKeyword)` and `DotsTextSets` give what they give today: 4,
  4, 2 and 4. The kind words must not multiply them.
- Per program, on the compiled text: at most four buffers in the vertex stage;
  no `_DsStrokes` and no `_DsGlyphs` in a solid or gradient program, no
  `_DsGlyphs` in a stroke program; no texture sampled in a solid or stroke
  program; `_DsClipBoxes` in the fragment stage with `DS_HAS_CLIPS` and no table
  otherwise.
- `RowsPerPath` becomes a table. Solid 1; gradient, stroke, glyph and general 2.
  The probe's compiled solid program loads one row
  (`<probe>/gles/UnlitOverlay-DE-solid.glsl`). If this one loads two, find out
  why before writing 2.
- **The gate has no parser for texture samples.** Write one over a fragment
  section, with a fixed sample that has a known list of sampled textures and is
  parsed on every run, as `BufferSample` is. Require that the gradient program
  samples `_DsGradientStrip`, so that a parser that finds nothing fails.
- `UnlitOverlay.shader` never declares `_DsGlyphs`, so those lines cannot fail
  by a change to the shading alone. Show them failing on a sample.

**RED for the shading**: add the pragma without the shading's conditionals and
run `just unity-editor`. Expected: exit 1, where the solid program with no other
keyword loads two rows, and the solid and stroke programs sample the strip. Keep
the log as `<out>/logs/task-4-red.log`.

**Then the shading.** With a kind keyword the kind is a constant, in the vertex
stage and in the fragment stage, so only that kind's code is left. The stroke
program compiles its arm and its row read whether `DS_HAS_STROKES` is set or
not. With no kind keyword nothing changes. A kind keyword has no effect where
`DASHSCENE_PROCEDURAL` is not set, but that combination is still compiled into a
player (R-E6), so it must compile. Correct the header of `UnlitOverlay.shader`
where it says what the program holds. Teach `DumpGles.cs` the 6 kind programs.

Mutations:

| mutation                                              | caught by                 |
| ----------------------------------------------------- | ------------------------- |
| drop a name from the pragma                           | the new package test      |
| the solid program calls `DsFixedRows` with a variable | `just unity-editor`, rows |
| the stroke program keeps the gradient arm             | the texture check         |
| the texture parser returns an empty list              | its sample                |
| the enumeration leaves out the stroke programs        | the exact count           |
| the kind words join the power set of `KindSets`       | the exact count of DOTS   |

Verified by: `just test`; `just unity-editor` prints `unity-editor: OK`, with 12
GLES lines for the ordered path; in the GLES dump to `<out>/task4/gles`, the 20
texts that Task 3 has are byte-identical to it, and 6 are new. No picture is
taken, because no program that is drawn changed.

Commit: `feat(unity): compile one overlay program per kind of paint`

### Task 5: Cut runs by kind, the materials and the bound — editor

Files: `DrawRouting.cs`; `BrgPainter.cs`; `KindSetKeywords.cs`;
`unity/ffi-check/Program.cs`; the render gate; `single_instance_commands.rs`;
`ordered_draw_path.rs`; `paint_heap_binding.rs`; `settle_path.rs`;
`kind_set_keywords.rs`; the comments in `FramePacker.cs`, `OrderedDrawPass.cs`
and the two shaders that describe a run as "same-material";
`docs/design/unity-csharp-host.md`; `CHANGELOG.md`.

**Test first**, in `unity/ffi-check/Program.cs`, run with `just unity-ffi`
(needs `dotnet`, not the editor):

- "the ordered runs follow instance order and are cut at every material change":
  solid, gradient and stroke nodes that alternate are cut at each change, in
  instance order; two neighbours of one kind stay one run; every instance is in
  exactly one run.
- "a lit painter's glyph runs are cut around its nodes…" and "a lit painter's
  node never takes a text material…" keep their results.
- An overlay glyph whose atlas is past the materials resolves to the class
  material today and is shaded by the solid arm. State the kind it takes. It
  must draw what it draws today.
- An unknown kind tag takes the general program.
- The bound: exactly `MostOrderedRuns` runs are kept; one more gives today's cut
  (class material and atlas only), marked as the general program. A list that
  held runs before is cleared.

Fails: `CutRuns` cuts nothing at a kind.

**Then `DrawRouting`** (design 6.4). `OrderedKeyOf` gains the kind, and
`KeyedRun` carries what the painter needs to choose a material. The choice
between the two cuts is made here and not in `BrgPainter`, so that `ffi-check`
executes it. `MostOrderedRuns` is 64. Its comment says that the value is
provisional and what it bounds. Stop the first cut as soon as it passes the
bound. The kept lists are reused, so that no frame allocates.

**Then the materials** (design 6.5):

- An overlay painter makes its class materials in the constructor: the general
  one and one per kind. `EnableProcedural` is called on each. A lit painter
  keeps one class material and has no kind materials.
- Text materials stay one per atlas in this task.
- `ApplyKindSet` keeps setting `DS_HAS_CLIPS` from the document on every
  material. It sets `DS_HAS_STROKES` on the general materials only.
- `BindHeap`, `SetAtlases`, `ReleaseAtlases`, `Dispose` and
  `ReleaseUnityObjects` cover every material, also when the constructor throws
  part of the way.

**The gates that pin today's shape:**

- `single_instance_commands.rs`,
  `the_ordered_pass_issues_one_draw_per_material_run_in_run_order`: the exact
  `DrawRouting.CutRuns(…)` call and the loop from key to material.
- `ordered_draw_path.rs`,
  `the_ordered_materials_and_only_those_take_the_procedural_variant`: the
  constructor's `EnableProcedural`. `new LocalKeyword(` still occurs once.
  `a_painter_registers_while_it_lives_and_drops_stale_runs` still holds.
- `paint_heap_binding.rs`:
  `draw_binds_the_heap_on_every_material_the_painter_registered` and
  `the_heap_buffers_are_freed_after_the_materials_that_name_them` cover the kind
  materials; `the_glyph_rows_are_bound_on_the_text_materials_alone` stays.
- `settle_path.rs`: the heap is still bound once and only when it is pending. No
  material is made after the constructor or `SetAtlases`.
- `kind_set_keywords.rs`,
  `keywords_for_is_a_pure_static_outside_the_engine_half`: `ApplyKindSet` still
  goes through `KindSetKeywords.KeywordsFor`. The mapping from a kind to its
  keyword is in a file without `UnityEngine`, and `ffi-check` runs it.
- Render gate: `BrgPainter.EnabledKindSetKeywords` reads the general class
  material. `BrgPainter.KindSetKeywordAgreement` compares each material with the
  keywords of **its own** kind and clip state instead of with the class
  material's. `JudgeKindSetKeywords` and `JudgeKindSetAcrossMaterials` follow,
  and the least number of materials compared (`_orderKindSetCompared >= 2`)
  rises to what the order phase now makes. **The readback also covers the kind
  keyword**, so that a material drawn with the general program by mistake fails:
  it changes no pixel, so no picture shows it.

Mutations:

| mutation                                 | caught by                       |
| ---------------------------------------- | ------------------------------- |
| `CutRuns` ignores the kind               | `just unity-ffi`                |
| the bound compares with `>=` for `>`     | `just unity-ffi`                |
| the fallback keeps the kind in its runs  | `just unity-ffi`                |
| swap the materials of two kinds          | `just unity-render`             |
| the stroke material without its keyword  | the agreement check             |
| one kind material left out of `BindHeap` | the package scan, and the frame |
| one kind material not destroyed          | the package scan                |

Verified by: `just test`; `just unity-ffi`; `just unity-editor`;
`just unity-render`; `just unity-demo 6000.3.23f1 compare`. Pictures to
`<out>/task5/`: `compare.py … 0 0` against `<out>/task3/` exits 0. Then the same
two recipes once with `MostOrderedRuns` at 0 in a scratch edit: also identical,
which shows that crossing the bound changes no pixel. The edit is reverted.
Record the number of runs per showcase scene from a scratch log line. The
probe's arm E, which cuts by the same key, had 18, 11 and 3.

Commit: `perf(unity): draw each ordered run with the program of its kind`

### Task 6: The clip state — editor

**Wait for the controller's ruling on the number of clip states before
starting.** It rests on the measurement of arm XC2 (`<probe>/xc2/`, design
section 5, alternative E). This task is written for **two** states: none, or the
loop.

> **RULED 2026-12-25: three states. This paragraph is binding, and where the
> rest of this task says "two states" it describes the general program only.**
> Three states (none, one box passed from the vertex stage, the loop), these
> parts change. `DS_HAS_CLIPS` becomes one choice of a group of three, which
> gives `UnlitOverlay.shader` 96 combinations and `Text.shader` more. The clip
> box crosses in 3 more locations, 9 in all, and the controller's exception to
> the limit of 8 is given for the one-box programs. The vertex stage reads
> `_DsClipBoxes` in the one-box programs. That is four tables for each kind and
> for text, **but five for the general program with `DS_HAS_STROKES`**, so the
> general program keeps two states. An overlay painter then has 11 class
> materials (2 general, 3 per kind) and 3 per atlas; the editor gate reads 13
> ordered programs of `UnlitOverlay.shader` and 3 of `Text.shader`; in a one-box
> program the fragment stage reads no table and the vertex stage may name
> `_DsClipBoxes`. An instance is "one box" when its clip count is 1 and the test
> below does not say "none". The one-box arithmetic calls the parts of Task 2.
> Interpolation changes its pixels, so its pictures are judged with 200 pixels
> and 2 levels and not as identical. `ffi-check` gains the state's cases.

Files: as Task 5, with `DashsceneInstance.hlsl` and the two shaders for their
comments on `DS_HAS_CLIPS`, which say that the keyword follows the document.

**Test first**, in `unity/ffi-check/Program.cs`. The clip test is a static
function without `UnityEngine`, beside `CutRuns`. Cases, each with its answer:

| instance                                                     | state |
| ------------------------------------------------------------ | ----- |
| clip count 0                                                 | none  |
| well inside one box; inside both of two boxes                | none  |
| inside the first of two boxes, cut by the second             | loop  |
| its grown quad exactly on the limit                          | none  |
| past the limit by the smallest step, on each of the 4 sides  | loop  |
| touches the clip edge                                        | loop  |
| inside the box, in the square of a rounded corner            | loop  |
| the same corner, with the radius taken off on one axis       | none  |
| rotated                                                      | loop  |
| an outset that takes the quad over the edge                  | loop  |
| an occlusion piece inside, whose whole box is not            | none  |
| NaN in turn: quad, outset, rotation, box, radius, edge width | loop  |
| the same frame cut again with a larger edge width            | loop  |

Fails: there is no such function. The fixture `PaintOf` puts another kind's tag
into words 1 to 3 of each instance's paint row, so its clip count is not zero.
Give the older checks a clip count of 0, and keep words that are wrong when read
as a kind.

**Then the test** (design 6.4). Inputs: the packer's `Quad`, `Shade` (outset,
rotation, piece), `Paint` (clip offset and count), `Extents`, `ClipBoxes`, and
the current `EdgeWidth`. The quad, or its piece, grown by the outset and the
edge width, lies inside each box inset by the edge width, with the box's largest
corner radius taken off on one axis.

- **Do not copy the probe's `ProbeClipsNothing`.** It returns "loop" where a
  comparison is true, so a NaN gives "none". Write each comparison as one that
  must hold for "none".
- ~~An edge width below zero counts as zero here.~~ **Amended 2026-12-26 by the
  review of this task:** a clipped instance is considered for "none" only when
  the edge width is greater than zero and greater than 2^-16 of the largest
  coordinate among the grown quad's edges, the box's edges and the pivot.
- It runs on every `BrgPainter.Draw`, inside the cut. Nothing of it is kept in
  the packed frame.

**Then the materials.** Two per class material and two per atlas: the overlay
painter has 8 class materials. The clip state sets `DS_HAS_CLIPS` when a
material is made, and `ApplyKindSet` no longer touches that keyword on the
ordered path's materials. A lit painter's one class material keeps both keywords
from the document, and its text materials take the clip state.

**The fallback** over the bound uses the general material, and each atlas's
material, whose clip state is the document's clip bit.

The render gate compares each material with its own clip state.
`EnabledKindSetKeywords` has no single class material to read on an overlay
painter now: keep it for the lit painter and for the general material that the
document's bit names, and say so in its comment. The scans of Task 5 cover the
new materials.

Mutations:

| mutation                                     | caught by           |
| -------------------------------------------- | ------------------- |
| one comparison in the form that a NaN passes | `just unity-ffi`    |
| drop the edge width from the inset           | `just unity-ffi`    |
| take the radius off on neither axis          | `just unity-ffi`    |
| ignore the rotation                          | `just unity-ffi`    |
| test the first box only                      | `just unity-ffi`    |
| the cut ignores the clip state               | `just unity-ffi`    |
| swap the two clip materials of one kind      | the agreement check |
| the text materials keep the document's bit   | the agreement check |

Verified by: as Task 5, with pictures to `<out>/task6/`, `compare.py … 0 0`
against `<out>/task3/`, and the run with `MostOrderedRuns` at 0. Also identical:
one run with a scratch edit that gives every instance the loop. If the run with
the test differs from that one, the test says "none" where a pixel is cut. **The
Mac's documents may not hold an instance that a rounded clip cuts.** Say which
pictures have a clipped instance, and if none does, say so in the report.
Expected runs per scene, from the probe's arm XC: 18, 12 and 3.

Commit: `perf(unity): draw a run that no clip cuts without the clip loop`

### Task 7: Every Mac gate and picture, on the whole branch — editor

Files: none, unless a gate finds a defect.

1. `just build`; `just sdf-hlsl` leaves `git status` clean; `just unity-ffi`.
2. Editor: `just unity-editor`, `just unity-render`, `just unity-conformance`,
   `just unity-conformance-negative`, `just unity-demo 6000.3.23f1 compare`.
   Each passes. Write command, exit code and last line to `<out>/task7/`.
3. The GLES dump: the 14 `DOTS_INSTANCING_ON` texts equal the base's, or differ
   only as Task 2 recorded.
4. Pictures: against the base, `compare.py … 200 2` and `mac-edges-check.py`
   exit 0; against `<out>/task3/`, `compare.py … 0 0` exits 0.
5. The list of mutations of Tasks 2 to 6: for each new or changed check, the
   mutation, the gate that failed and its message. Run here any that is missing.
   `git status` is clean after the last one.

A difference with no explanation, or a check that no mutation fails: stop and
report. There is no commit unless a defect was found, and then a failing test
comes first.

### Task 8: One player, one phone session — editor, then phone

Files: none in the repository, so no commit. Everything is under
`<out>/session/`. This is the only task that uses the Pixel 5. Ask the
controller that no other lane uses it.

**Build, before the phone is touched**, in a scratch worktree at the branch's
head:

1. `git apply <step1>/confirm/applied.patch`: the documents S1, RR1, G1 and A6,
   the document list in `justfile`, and strict variant matching in `DemoBuild`.
2. A second patch, `<out>/session/session.patch`, never committed:
   - the document `diag-K400.dsb`: 400 small nodes in one tree whose kinds
     repeat solid, gradient, stroke, none cut by a clip, added to the list as
     `diag K400`. The scratch generator `crates/dashc/examples/diag.rs` of
     `<lanes>/probe-1488/patches/p1488-diag-on-c66c3a2.patch` shows how such a
     file is written. Name the generator in the README;
   - a launch argument that replaces `MostOrderedRuns`: 0 gives today's cut, a
     very large number gives the new cut without a bound, and without it the
     value is the product's. An argument that is not a number stops the player;
   - a launch argument that makes the painter draw on every frame. **At rest the
     player calls `BrgPainter.Draw` once per document**, and a document has no
     pulse, so without this the cost of the cut itself is in no reading of K400;
   - a log line at each entry, read back from the painter: the number of runs,
     the number of materials drawn, whether the bound was crossed, and both
     arguments.
3. `just unity-demo-android 6000.3.23f1 install`. Record the APK's sha256. Run
   no editor after this until the session ends.

**Phone.** Start from `<step1>/confirm/scripts/` (`session.py`, `pictures.py`,
`analyse.py`, `report.py`); add K400 and the new readbacks to their lists. The
installed hash is checked before and after each launch. A reading is refused
unless the log names the renderer, the entry, both arguments and 2340x1080, and
holds three windows after the first is dropped.

1. **Pictures** at rest, painter: the three scenes, S1, RR1, G1 and A6 against
   `<step1>/confirm/shots/confirm/`. Accepted when each has at most 200
   differing pixels, none by more than 2 levels, and `<step1>/edges.py` exits 0
   on `layout`. K400 with both cuts: identical to each other.
2. **The six rows**, with
   `measure/android/unity-frame-cost.sh com.driftsys.dashscene.showcase <dir>`,
   `DS_DISPLAY=rotate`, `DS_SWEEPS=1`, `DS_DWELL=25` and `DS_UNITY_ARGS` as
   follows. One round visits all five; take at least two rounds, the second in
   reverse order.

       -renderer painter -pulse 0        -renderer painter -pulse 0.5
       -renderer canvas -pulse 0         -renderer canvas -pulse 0.5
       -renderer none -pulse 0

   Read GPU frame time and process CPU per presented frame (`unity-cpu.md`).
3. **The CPU cost per draw**, K400, painter at rest: today's cut against the new
   cut, first without and then with a draw on every frame, interleaved, at least
   two rounds. The cost is the difference in CPU per frame, divided by the
   difference in the number of draws that the log gives.
4. The first use of a program in a transition: in the first window after an
   entry starts under `-pulse 0.5`, record the longest frame and the dropped
   frames, beside the Canvas's.
5. Restore the phone: physical size, `user_rotation` 0, the player stopped.

**Analysis**, in `<out>/session/RESULTS.md`, labelled an interim reading:

- the six rows for GPU and CPU, each with its spread, beside the Canvas and the
  floor. The CPU band is the larger round-to-round spread of the two renderers;
  a difference inside it is no result;
- draws per scene beside 4, 11 and 1 before and the probe's 18, 12 and 3;
- GPU at rest beside the probe's 3.12, 1.57 and 1.50 ms and step 1's 6.92, 3.01
  and 3.73. These are expectations, not acceptance values. A difference above
  the spread is reported;
- the CPU cost per draw, and what 64 draws cost at that rate. **The controller
  revises `MostOrderedRuns` from this reading, not the implementer**;
- it does not rule on the criterion of epic #1441. That waits for step 2b.

If a picture is over its limit, or a scene's GPU time is not below step 1's by
more than the spread, stop and report.

### Task 9: Records, archive and ledger

Files: the records below, `docs/wip/README.md`, `docs/archive/README.md` if it
lists its directories, and `docs/archive/2026-12-24-painter-run-programs/`. If
the controller revised `MostOrderedRuns`, that commit lands first, with its
`ffi-check` cases.

1. Update each record in place, to describe the system as built. Tasks 2 to 6
   have corrected the sentences that they made false; this step completes them.
   - `docs/design/unity-csharp-host.md`: "Two draw paths (story #1448)" (the
     cut, the bound, the interpolants, what each program reads), "The shading
     specialises by the document's kind set (story #1449)" (the ordered path no
     longer does for clips), "The SDF math is generated, not ported", and "What
     the gates see, and what none of them does".
   - `docs/decisions/unity-painter-uses-brg.md` and
     `brg-draw-command-order-is-not-guaranteed.md`: what a run is now.
     `tables-the-vertex-stage-reads.md`: check it, and change it only if false.
   - `the-unity-painter-is-measured-against-a-faithful-canvas.md`: one paragraph
     in "Results against D1" that points to the interim reading and says that
     the criterion is not ruled on before step 2b.
   - `docs/design/android-toolchain.md`: Task 8's readings, marked interim, with
     build, procedure and dump paths.
     `docs/technotes/unity-painter-gpu-cost.md`: what the probe settled, and
     what is inference. `docs/technotes/batch-renderer-group.md`,
     `docs/features.md` section 9, `docs/roadmap.md`, the package's
     `CHANGELOG.md` and `README.md`.
   - `.claude/skills/project-gates/SKILL.md`: what `just unity-editor` checks.
2. Grep `docs/`, `unity/`, `crates/` and `.claude/skills/` for `DS_HAS_CLIPS`,
   `DS_HAS_STROKES`, `ApplyKindSet`, `CutRuns`, `class material`,
   `same-material`, `row0`, `RowsPerPath`, `2555`, `2393` and
   `seventeen functions`, and correct any other sentence that the change made
   false.
3. Archive: move the design and this plan to `docs/archive/` with the status
   line `ARCHIVED`, as step 1's pair has. Under the new directory put
   `probe2-1504/` (with `xc2/`) and `step2a-1504/`, without the APKs, the build
   logs and pictures that nothing cites. Replace local paths as
   `docs/archive/README.md` states. Add a `README.md` that says what each part
   is, on the model of
   `docs/archive/2026-12-24-painter-fragment-reads/README.md`, and point the
   records at it.
4. In the same commit, make `docs/wip/README.md` correct. It says ten files. The
   design and this plan made twelve, without a row; the move makes it ten again.

Verified by: `git ls-files docs/wip/ | grep -v README.md | wc -l` prints 10;
`git grep -n /Users/ -- docs/archive/2026-12-24-painter-run-programs` prints
nothing; `just lint` and `just build` pass. The report lists each sentence
changed and the grep behind it.

Commit: `docs(docs): record the painter's run programs and archive the probe`

## Found while planning

Pins of present behaviour that section 4 of the design does not list, with the
task that changes each:

- Task 2: `DECLARED_TODAY` (17) in `sdf_hlsl_is_generated.rs`; "2 of 2555" in
  the recipe `unity-conformance-negative`; `PinnedProbes` and `PinnedValues`;
  the counts in `unity/hlsl-conformance/README.md` and in "The SDF math is
  generated, not ported".
- Task 2: `layer2_conformance.rs` is in `crates/dashscene-gpu/tests/`, not in
  `unity/package-gate/tests/`, and its `UNPROBED_HELPERS` would accept a new
  function without a probe.
- Tasks 3 and 4: `shader_pragmas.rs`.
- Task 4: `guarded` in `kind_set_keywords.rs` sees `DS_HAS_` names only; the
  editor gate has no parser for texture samples; the names `DS_KIND_*` are
  already macros; `DumpGles.cs` knows the `DS_HAS_*` names only.
- Tasks 5 and 6: `KindSetKeywords.cs`; the fixture `PaintOf` in `ffi-check`,
  whose clip counts are not zero; `EnabledKindSetKeywords`, which reads one
  class material.
- Task 3: no gate draws the ordered path with an edge width of zero.
- Task 8: the player draws a document once and then settles, so a document at
  rest measures the draws and not the cut.
- Task 9: `docs/roadmap.md` and the project-gates skill; `docs/wip/README.md`
  counts ten files while this work's two are there.

Where the design differs from the code:

- Section 6.1 says that the gradient's `_t` functions are already separate from
  `gradient_local`. Each one calls it.
- Section 6.4 says that the clip test is the probe's, and that a NaN selects the
  loop. The probe's test returns "none" for a NaN.
- Section 5, alternative E, says that the vertex stage of the one-box state
  reads four tables. That holds for a kind program. The general program with
  `DS_HAS_STROKES` would read five.

Questions that wait for the controller:

- Ruled: three clip states in the kind programs, two in the general program
  (Task 6; arm XC2 read 0.22 ms above XC on `surfaces`).
- Ruled: the edge limit on the Mac's `layout` picture is 0.015 when the base
  picture passes it, and otherwise 2 levels of 255 from the base value, per edge
  (design 8.2; Task 1, step 8).
