# Plan — the Unity painter's remaining fragment cost

> **For agentic workers:** REQUIRED SUB-SKILL: use
> `superpowers:subagent-driven-development` to run this plan task by task, with
> one Opus implementer and one reviewer per task. Steps use checkbox (`- [ ]`)
> syntax for tracking.

    status    READY 2026-12-26 — plan of step 2b of story #1504. Nothing here
              is built.
    spec      docs/wip/2026-12-26-painter-remaining-fragment-cost.md ("the
              design"). Every ruling in it binds, and it decides where this
              plan is silent. Read the sections that a task names.

**Goal:** remove the five costs that probe 3 found in the ordered draw path, and
read the result as a whole on the Pixel 5.

**Architecture:** `DrawRouting.CutRuns` gives each run a program that holds only
the code it needs. It keeps frames with an edge width of zero or less away from
those programs, and falls back in steps at the bound. The stroke program draws a
ring of four trapezoids in place of a quad.

**Tech stack:** HLSL and C# in the UPM package, WGSL compiled by naga, Rust
gates, a Unity 6000.3.23f1 editor, one Pixel 5.

| task | what                                                         | pixels change   | editor | phone |
| ---- | ------------------------------------------------------------ | --------------- | ------ | ----- |
| 1    | Base pictures, base compiled text, base build                | -               | yes    | no    |
| 2    | An edge width of zero or less is decided by the cut          | no              | yes    | no    |
| 3    | The text program holds glyph code only                       | no              | yes    | no    |
| 4    | A program for square solids, and `CutInputs`                 | no              | yes    | no    |
| 5    | One program per gradient type                                | no              | yes    | no    |
| 6    | Three cuts and one bound, in one walk                        | no              | yes    | no    |
| 7    | `stroke_hole_inset` in `sdf.wgsl`, with its probes           | no              | yes    | no    |
| 8    | The stroke fixture and the cut that forces full-quad strokes | no              | yes    | no    |
| 9    | Strokes without their empty middle                           | at most 1 level | yes    | no    |
| 10   | Every Mac gate, picture and mutation on the whole branch     | -               | yes    | no    |
| 11   | One player, one phone session                                | -               | yes    | yes   |
| 12   | Records and the archive of the evidence                      | -               | no     | no    |

**Not tasks of this plan:** gardening `docs/wip/` (moving the design and this
plan to `docs/archive/`, and the ledger in `docs/wip/README.md`), pushing, and
opening the pull request. The controller does these after Task 12.

## Global constraints

- **P2, R-T5, R-E22, R-E6** and "draw order is the picture", as section 3 of the
  design states them. No second copy of a shading formula in HLSL or C#. No
  allocation on a steady document. No golden image of `dashscene-gpu` changes.
- **At most four storage buffers in the vertex stage** (`MostVertexBuffers`),
  and no interpolant location more than today: 5, 6 with the loop, 8 for one
  box.
- **No conditional inside an `#ifdef DASHSCENE_PROCEDURAL` block.** The gates
  read such a block up to its first `#else` or `#endif`. Use `#if DS_ORDERED`.
- The BatchRendererGroup path does not change: the 14 `DOTS_INSTANCING_ON` texts
  of the GLES dump stay byte-identical to the base in every task.
- Branch `story/v021-fragment-cost-3`, worktree `<tree>`. Absolute paths and
  `git -C`; run each `just` recipe from the root of `<tree>`. Never edit the
  primary checkout or another worktree.
- Test first. Run each failing test, and record its message in the task's report
  before the code that makes it pass. A missing file, a name that does not
  compile and a filter that matches nothing are not a RED. Where a C# or Rust
  test names a new member, add the member with today's behaviour first.
- Each new or changed check is mutated once. The report gives the mutation, the
  gate and its message. Revert each mutation, and run the gate again after it.
- **A sentence or comment that a task makes false is corrected in that task**,
  also in `docs/`, `unity/README.md`, `CHANGELOG.md` and
  `.claude/skills/project-gates/SKILL.md`. Grep the old name and the old number
  in all of `docs/` (not `docs/archive/`), `unity/`, `crates/` and
  `.claude/skills/`.
- **Local gates.** `just build` stops in `secrets` on macOS (issue #1501), so it
  is not used here. Before each commit: `just test`, `just lint`,
  `just harness-tests`. After it: `just verify`. Then the Unity recipes that the
  task names. Quote the summary line of each in the report.
- One Unity process at a time: `pgrep -fl Unity` and `pgrep -fl cargo` before
  each editor run. **A Unity build stops the adb server**, so ask the controller
  first whether another lane is in a phone session. After an editor run,
  `git -C <tree> status --short` shows no stray `.meta` file. If Unity exits 198
  ("No valid Unity Editor license"), stop and report; do not retry.
- An implementer starts no subagent, pushes nothing, and posts nothing. Only
  Task 11 uses the phone.
- One commit per task that changes the repository. The subject is under 100
  characters. Issues are named as `Refs #N` only. Every message ends with:

      Refs #1504

      Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
      Claude-Session: https://claude.ai/code/session_01Fi6Xaj1iSCYkq2eqJW3YNu

- Comments, commits and docs are in plain, literal English. Cite symbols, not
  line numbers.

**Placeholders.** `<tree>` is the worktree
`driftsys/dashscene-worktrees/v021-fragment-cost-3`; `<lanes>` is
`driftsys/dashscene-v021-lanes`; `<2a>` is `<lanes>/step2a-1504`; `<probe3>` is
`<lanes>/probe3-1504`; `<out>` is `<lanes>/step2b-1504`. The dispatch gives the
absolute paths.

**Shortened file names.**

- `DashsceneInstance.hlsl` and `Sdf.hlsl` are in
  `unity/com.driftsys.dashscene/Runtime/Shaders/`; `UnlitOverlay.shader` and
  `Text.shader` in `Runtime/Resources/Dashscene/` of that package;
- `DrawRouting.cs` and `KindSetKeywords.cs` are in its `Runtime/`;
  `BrgPainter.cs` and `OrderedDrawPass.cs` in its `Runtime/Engine/`;
- a `*.rs` gate is in `unity/package-gate/tests/`, except
  `layer2_conformance.rs`, in `crates/dashscene-gpu/tests/`;
- "ffi-check" is `unity/ffi-check/Program.cs`, run by `just unity-ffi`; "the
  editor gate" is `unity/editor-compat/DashsceneEditorCompat.cs`, run by
  `just unity-editor`; "the render gate" is
  `unity/render-gate/DashsceneRenderGate.cs`, run by `just unity-render`;
- "the host record" is `docs/design/unity-csharp-host.md`.

**The picture check**, named in several tasks. Take the GLES text and both sets
of pictures with `<out>/scripts/take.sh <tree> <out>/task-N`. Then compare with
`<out>/base/`:

- `compare/` (the showcase entries): `compare.py … 0 0` exits 0;
- `render/`: the same, for every frame whose fixture the branch has not changed;
- the 14 `DOTS_INSTANCING_ON` texts: `cmp` finds each equal.

A difference is a defect to explain. It is not accepted by the implementer.

**New names.** These do not exist in the tree yet; every other name does.
`LeastEdgeWidth`, `DS_GENERAL`, the take `clip-hard` (Task 2); `CutInputs`,
`Square`, `OnlySquare`, `DS_ONLY_SQUARE` (Task 4); `Linear`, `Radial`,
`Angular`, `Diamond`, their `Only*` constants and `DS_ONLY_*` keywords,
`DS_ONE_GRADIENT` (Task 5); `stroke_hole_inset`,
`a_stroke_covers_nothing_inside_its_hole` (Task 7); `FullQuadStrokes`,
`stroke.json`, `stroke.dsb`, `the_stroke_fixture_holds_its_cases`,
`the_stroke_fixture_is_what_its_source_compiles_to`, the takes `stroke`,
`stroke-loop` and `stroke-full` (Task 8); `VerticesOf`, `OrderedRun.Vertices`,
`DsRingCorner`, `the_stroke_program_draws_a_ring_round_its_hole` (Task 9).

## Review Focus

Inputs that the design implies and that are most likely to go wrong in use. Each
has its test in the task named.

1. An edge width that a host sets to 0 for one frame and back to 1: the frame
   after it must have its kind programs again. ffi-check, Task 2.
2. A lit painter's glyphs at an edge width of zero or less: their runs take the
   document's clip state, never the one-box program. ffi-check, Task 2.
3. A negative radius or a NaN radius on a solid: it is not square. ffi-check,
   Task 4.
4. An empty frame, and a frame of `NotOrdered` instances alone, in each of the
   three cuts: no run and no exception. ffi-check, Task 6.
5. A stroke of width 0, and a stroke on a box of zero size: the ring must not
   turn inside out. The conformance samples of Task 7 and the fixture of Task 8.

---

### Task 1: Base pictures, base compiled text and base build — editor

**Files:** none in the repository, so no commit. Everything goes to
`<out>/base/`, `<out>/base-2/` and `<out>/scripts/`.

**Produces:** `<out>/base/{gles,render,compare}`, `<out>/scripts/`, and the
build time and APK size of the unchanged tree.

- [ ] **Step 1.** `git -C <tree> diff --stat 67fbd84f -- . ':!docs/wip'` prints
      nothing. Record it, and the head.
- [ ] **Step 2.** Run `just unity-editor`. It proves the licence, prints
      `unity-editor: OK`, and leaves `target/unity-editor-compat`.
- [ ] **Step 3.** Copy `take.sh`, `compare.py`, `controls.sh`,
      `mac-edges-check.py` and `DumpGles.cs` from `<2a>/scripts/`. Add an option
      `--names a.png,b.png` to `compare.py`, which compares those pictures only
      and exits 2 when one is absent from either directory. Without it the
      behaviour stays as it is: different names fail.
- [ ] **Step 4.** `bash <out>/scripts/take.sh <tree> <out>/base`. Pass: 30 GLES
      files, none empty, 30 `[dump]` lines with `True`, of which 16 files are
      `*-DASHSCENE_PROCEDURAL*` and 14 `*-DOTS_INSTANCING_ON*`; the lines
      `unity-render: OK` and `PASS — every entry within the 0.28 band`.
- [ ] **Step 5.** `just unity-editor` again, then the same take into
      `<out>/base-2`. Pictures: `compare.py … 0 0` exits 0 for both directories.
      Text: `cmp` finds 30 of 30 equal. If not, stop and report: no later
      "identical" would mean anything.
- [ ] **Step 6.** Run `controls.sh`, and one control for `--names`: a changed
      pixel in a named picture gives exit 1. Run `mac-edges-check.py` on
      `base/compare/02.png` with `--record <out>/base/mac-edges.json`: 17 edge
      pixels, 0 failed.
- [ ] **Step 7.** Compare `base/compare/` and `base/gles/` with
      `<2a>/task7/compare/` and `<2a>/task7/gles/`, and record the result. A
      difference is recorded and does not stop the task.
- [ ] **Step 8.** The base build, for design section 6.7. Remove the recipe's
      project directory under `target/`, then time
      `just unity-demo-android 6000.3.23f1 build`. Record the wall time, the
      size of the APK in bytes and its sha256. It needs no phone.
- [ ] **Step 9.** Write each command, its exit code and its result line to
      `<out>/base/README.md`.

**Verified by:** the reviewer runs `compare.py` and `cmp` again on the two
takes.

---

### Task 2: An edge width of zero or less is decided by the cut — editor

Design 6.1, 8.1 (rows 6.1) and 8.2 (the hard-edge frame).

**Files:**

- Modify: `DrawRouting.cs`, `DashsceneInstance.hlsl`, the render gate, the
  editor gate.
- Test: ffi-check, `fragment_reads.rs`, `procedural_variant.rs`,
  `kind_set_keywords.rs`.
- Prose: the host record, `docs/specification/07-embedding-and-distribution.md`
  (R-E22), the comments of `BrgPainter.EdgeWidth`, the project-gates skill, the
  package's `CHANGELOG.md`.

**Produces:** `internal const float LeastEdgeWidth = 1e-4f;` in `DrawRouting`;
the macro `DS_GENERAL`; a render-gate take `clip-hard`; `ClipTake` with an edge
width.

- [ ] **Step 1: the failing check in ffi-check**, "at an edge width below the
      least one, the frame is cut by material key alone". The frame holds a
      solid, a gradient, a stroke, a glyph with an atlas, and a solid that one
      box cuts. For `0f`, `-1f`, `float.NaN`, `5e-6f` and
      `MathF.BitDecrement(DrawRouting.LeastEdgeWidth)`, and for `documentClip`
      of `None` and of `Loop`:

  ```csharp
  Expect(runs.All(r => r.Program == OrderedProgram.General), …);
  Expect(runs.All(r => r.Clip == documentClip), …);
  ```

  At `LeastEdgeWidth` the node runs name no `General`. Then two more checks:
  widths 1, 0, 1 into one list give the first result again; and a lit painter's
  glyph that one box cuts gets the document's clip state at 0, not `OneBox`.
- [ ] **Step 2.** `just unity-ffi`. Expected: these checks fail, because the
      runs name `Solid`, `Gradient` and `Stroke`.
- [ ] **Step 3: the cut.** `CutRuns` tests
      `!(inputs.EdgeWidth >= LeastEdgeWidth)` once per frame, and then cuts by
      the material key alone. The comment of the constant gives both reasons of
      design 6.1: the tolerance of `scalars != _boundScalars`, and the division
      in `DsVertex`. `just unity-ffi` passes.
- [ ] **Step 4: the failing scans** in `fragment_reads.rs`. Rewrite
      `an_edge_width_of_zero_or_less_is_a_hard_edge_on_the_ordered_path` to pin:

  ```text
  #if DS_ORDERED && defined(DASHSCENE_CLASS_UNLIT_OVERLAY)
      && !(DS_ONLY_SOLID || DS_ONLY_GRADIENT || DS_ONLY_STROKE)   -> DS_GENERAL 1, else 0
  float DsScaledDistance(float d) {
      #if DS_GENERAL return _DsGlobals.x > 0.0 ? d : 0.5 - coverage(d, 0.0);
      #else return d; #endif
  #if DS_ORDERED && DS_ONE_CLIP_BOX && !DS_GENERAL                 -> DS_CLIP_BOX 1, else 0
  ```

  The guard of `width` in `DsVertex` and the four calls of `DsScaledDistance`
  stay pinned. `a_kind_keyword_makes_…` and `one_function_reads_a_clip_box_…`
  follow with the text and the counts. They fail: the shading has none of it.
- [ ] **Step 5: the failing editor check.** In `CheckGlesText`: the fragment
      section of every ordered program with a `DS_ONLY_*` keyword and of every
      glyph program, without the clip loop, does not name `_DsGlobals`; the
      fragment section of each general program does. Pin the check in
      `procedural_variant.rs`, and give it a fixed sample that is read on every
      run, as the other text checks have. `just unity-editor` exits 1 on the
      solid program. Keep the log as `<out>/logs/task-2-red.log`.
- [ ] **Step 6: the shading.** Write the macros and the function as pinned.
      `DsClipCoverage` keeps `coverage(d, _DsGlobals.x)`. `just test` and
      `just unity-editor` pass.
- [ ] **Step 7: the hard-edge frame.** `ClipTake` gains the edge width of its
      frame. Add `new ClipTake("clip-hard", "None", …)` with an edge width of 0
      and the runs `3, 0, 0, 0, 0, 3`, those of `clip-general`. `BeginClipTake`
      sets `_painter.EdgeWidth`, and each other take keeps
      `OrthographicSize * 2.0f / Height`. The gate looks for a pixel whose
      centre is inside an edge by more than 0 and less than 0.4 of a document
      unit, for an edge of a solid, an edge of a stroke and an edge of a clip
      box. It requires the node's own colour there within `ColourEpsilon`, and
      fails when it finds no such pixel. By calculation there is one 0.3125
      inside the left edge of `solid`, of `stroke`, and inside the right edge of
      `solid-clip`. Pin the take and the three edges in `kind_set_keywords.rs`.
- [ ] **Step 8.** `just unity-render` passes. Then the picture check, to
      `<out>/task-2/`. The frame `clip-hard` is new; every other frame is
      compared.
- [ ] **Step 9: prose.** The host record: "An edge width of zero or less is a
      hard edge on both paths" says who decides it now, and "no gate draws a
      picture with such a width" goes. The table of the clip frames gains a row.
      The same in the comments of `DsScaledDistance`, `DS_CLIP_BOX`,
      `DsVaryings` and `ClipStateOf`. R-E22: "No document of the gate has a run
      of the general program" becomes false with this frame.
- [ ] **Step 10.** Commit:
      `perf(unity): let the cut decide an edge width of zero or less`

| mutation                                           | caught by                                      |
| -------------------------------------------------- | ---------------------------------------------- |
| the cut does not test the width                    | `just unity-ffi`; alone, the frame `clip-hard` |
| the test is written `EdgeWidth <= 0`               | `just unity-ffi` (NaN, 5e-6)                   |
| `DsScaledDistance` keeps the test in every program | `just unity-editor`; `fragment_reads.rs`       |
| the general program loses the test                 | the same two; alone, the frame `clip-hard`     |
| the GLES check reads the vertex section            | its fixed sample                               |

**Must not change:** any picture of the base; the clip state of a frame with a
usual edge width.

---

### Task 3: The text program holds glyph code only — editor

Design 6.2.

**Files:** `DashsceneInstance.hlsl`; the editor gate; `fragment_reads.rs`;
`procedural_variant.rs`; the host record; the project-gates skill;
`CHANGELOG.md`. No C# of the package and no keyword changes.

- [ ] **Step 1: the failing scan.**
      `a_kind_keyword_makes_the_kind_a_constant_on_the_ordered_path_alone` pins
      `#elif DS_ORDERED && defined(DASHSCENE_CLASS_TEXT) return DS_KIND_TEXT;`.
      The count of `DS_ONE_CLIP_BOX` in `one_function_reads_a_clip_box_…` goes
      from 3 to 2. Both fail on the present condition.
- [ ] **Step 2: the failing editor check.** `ForeignBuffers` gains
      `("glyph", new[] { "_DsPaints", "_DsStrokes" })` and `ProgramTextures`
      gains `("glyph", new[] { "_DsAtlas" })`, with their copies in
      `procedural_variant.rs`. `just unity-editor` exits 1 on the glyph program
      without clip code and on the one with the loop. Keep the log.
- [ ] **Step 3.** Change `DsKind`. Correct its comment, which gives the four
      buffers as the reason; the reason now is that this path draws glyph runs
      alone with a text material (`DrawRouting.OrderedKeyOf`).
- [ ] **Step 4.** `just test`, `just unity-editor`, then the picture check to
      `<out>/task-3/`. In the dump, only the three `Text-DASHSCENE_PROCEDURAL*`
      texts differ from Task 2's.
- [ ] **Step 5: prose.** The host record gives the glyph constant as a property
      of "the one-box program of `Text.shader`". It is now one of three such
      programs.
- [ ] **Step 6.** Commit:
      `perf(unity): compile glyph code alone into the text program`

| mutation                                       | caught by                                |
| ---------------------------------------------- | ---------------------------------------- |
| restore the condition on `DS_ONE_CLIP_BOX`     | `just unity-editor`; `fragment_reads.rs` |
| leave the `glyph` row out of `ProgramTextures` | `procedural_variant.rs`                  |

**Must not change:** any picture; the text of `DOTS_INSTANCING_ON`.

---

### Task 4: A program for square solids, and `CutInputs` — editor

Design 6.4, 6.7, and "Square and rounded solids" of 8.2.

**Files:**

- Modify: `DrawRouting.cs`, `KindSetKeywords.cs`, `BrgPainter.cs`,
  `DashsceneInstance.hlsl`, `UnlitOverlay.shader`, the editor gate, the render
  gate, `unity/render-gate/clip.json` and `clip.dsb`,
  `<out>/scripts/DumpGles.cs`.
- Test: ffi-check, `fragment_reads.rs`, `kind_set_keywords.rs`,
  `procedural_variant.rs`, `single_instance_commands.rs`, `order_fixture.rs`.
- Prose: the host record, R-E22, the project-gates skill, `CHANGELOG.md`, the
  header of `UnlitOverlay.shader`.

**Produces**, for Tasks 5 and 6:

```csharp
internal enum OrderedProgram { General = 0, Solid = 1, Square = 2, Gradient = 3, Stroke = 4 }
internal readonly struct CutInputs   // ClipInputs, renamed, with the packer's corners
internal static OrderedProgram ProgramFor(uint[] paint, in CutInputs inputs, int at)
internal static (int Key, OrderedProgram Program) OrderedKeyOf(
    uint[] paint, int[] atlas, in CutInputs inputs, int at, int atlases, MaterialClass c)
public const string OnlySquare = "DS_ONLY_SQUARE";
```

- [ ] **Step 1.** Rename `ClipInputs` to `CutInputs` with a new array `Corners`,
      and give `ProgramFor` and `OrderedKeyOf` the new signatures, with today's
      results. Add `Square` to the enum. Update the calls and the pins, and see
      `just test` and `just unity-ffi` pass. This is the state in which the next
      step can fail for its reason.
- [ ] **Step 2: the failing checks in ffi-check.** The corners in the fixtures
      are explicit from here on.
  - four zero radii give `Square`; `-0f` counts as 0;
  - a radius of 4, of -1 and of NaN, in each of the four places alone, gives
    `Solid`;
  - a glyph without an atlas gives `Solid`, also with four zero words;
  - instance 1 is read from its own four words, not from those of instance 0;
  - a radius that goes 0, 4, 0 between three cuts, with nothing else changed,
    gives `Square`, `Solid`, `Square`;
  - `ClassMaterials(UnlitOverlay)` is 14, each index maps back to its program
    and clip state, and `ProgramKeyword(Square)` is `OnlySquare`.

  `just unity-ffi` fails: every solid is `Solid`.
- [ ] **Step 3: the failing scans.** The keyword group of `UnlitOverlay.shader`
      is one line with the empty choice first and `DS_ONLY_SQUARE` in it
      (`kind_set_keywords.rs`, `procedural_variant.rs`). `DsKind` returns
      `DS_KIND_FILL_SOLID` under it, and `DS_GENERAL` is 0 under it. In
      `DsShadeOrdered`, under `DS_ONLY_SQUARE` alone:

  ```text
  float d = rounded_box_sdf_clamped(input.position.xy, input.box.xy, float4(0.0, 0.0, 0.0, 0.0));
  ```

  and otherwise the present call with `input.radii`. The count of
  `rounded_box_sdf_clamped` in the ordered fragment stage goes from 2 to 3.
- [ ] **Step 4: the editor gate.** `RequiredOnlySets` gains the sets of the new
      name; `GlesTextSets` for `UnlitOverlay.shader` is 18; `RowsPerPath` 1,
      `ProgramTextures` none, `ForeignBuffers` as for the solid. Add the pragma
      without the shading and run it: it fails, because the program loads two
      rows and samples the strip. Keep the log.
- [ ] **Step 5.** Write the shading, `ProgramFor` and the keyword. The painter's
      materials follow from `ClassMaterials`. `BrgPainter.OrderedRunAgreement`
      gets a count for `Square`.
- [ ] **Step 6: the fixture and its probes.** Add three rounded solids to
      `clip.json`, after `nested` and in free space (the band from y = 520 to
      660 is free): one that no clip cuts, one in one clip box that cuts it, one
      in two boxes that each cut it. Colours are 0 or 1 per channel. Extend
      `the_clip_fixture_keeps_its_boxes_and_colours` first and see it fail; it
      pins the radii too. Regenerate with
      `UPDATE_GOLDENS=1 cargo test -p package-gate --test order_fixture`.
  - Probes: a square and a rounded solid in each of the three clip states. The
    backdrop is the square one that nothing cuts. Each clipped one has a kept
    and a cut point.
  - Each rounded one has a second point outside its corner's arc and inside its
    box and its clip boxes, which must keep the colour behind it.
  - Expected runs, as (general, solid, square, gradient, stroke; one box, loop):
    `clip` (1, 3, 3, 1, 1; 5, 2), `clip-general` and `clip-hard` (3, 0, 0, 0, 0;
    0, 3), `clip-general-unclipped` (3, 0, 0, 0, 0; 0, 0), `clip-loop` (1, 3, 3,
    1, 1; 0, 7).
  - `OverlayClassMaterials` is 14 and `OrderMaterials` 20.
- [ ] **Step 7.** Add the square programs to `DumpGles.cs`. Run
      `just unity-editor`, `just unity-render`, and the picture check to
      `<out>/task-4/`, without the clip frames, whose fixture changed. Record
      the draws of each showcase entry from a scratch log line. Every text of
      Task 3's dump is unchanged.
- [ ] **Step 8: prose.** Correct the counts: 120 keyword combinations, 14
      materials, "each of the four", "eleven", "three for each kind", and the
      skill's "of one for the solid program".
- [ ] **Step 9.** Commit:
      `perf(unity): draw a solid without a rounded corner with its own program`

| mutation                                            | caught by                               |
| --------------------------------------------------- | --------------------------------------- |
| test three radii                                    | `just unity-ffi`                        |
| write the test as "no radius is above 0"            | `just unity-ffi` (NaN, -1)              |
| test the radii of a glyph without an atlas          | `just unity-ffi`                        |
| read the radii of instance 0                        | `just unity-ffi`                        |
| exchange the two calls of `rounded_box_sdf_clamped` | `fragment_reads.rs`; the corner probes  |
| drop the name from the pragma                       | `kind_set_keywords.rs`                  |
| draw `Solid` runs with the square material          | the run readback of `just unity-render` |

**Must not change:** any picture of the showcase entries, the order fixture or
the overlay frame.

**A state that lasts until Task 6:** a frame of more than 64 alternating square
and rounded solids falls to the general program. The changelog does not describe
it, because no released tree has it.

---

### Task 5: One program per gradient type — editor

Design 6.3, 6.7, and "A probe per gradient type" and "The clip fixture" of 8.2.

**Files:** those of Task 4.

**Produces:**

```csharp
internal enum OrderedProgram
{ General = 0, Solid = 1, Square = 2, Linear = 3, Radial = 4, Angular = 5, Diamond = 6, Stroke = 7 }
// CutInputs gains: float[] Paints, int GradientBase
public const string OnlyLinear = "DS_ONLY_LINEAR";     // and OnlyRadial, OnlyAngular, OnlyDiamond
```

`OnlyGradient` and `DS_ONLY_GRADIENT` go away. Nothing replaces them.

- [ ] **Step 1.** Add `Paints` and `GradientBase` to `CutInputs`, filled from
      `_packer.Paints` and `_packer.GradientBase`, and move the enum, with every
      gradient still in one program, `Linear`. The gates that state no new
      behaviour pass.
- [ ] **Step 2: the failing checks in ffi-check.** The type is the value at
      `Paints[(GradientBase + row * PaintHeap.GradientWords + 1) * 4 + 2]`, with
      `row` the second word of the instance's Paint row.
  - each value of `GradientKind` gives its program;
  - 4, -1, 0.5 and NaN give `General`;
  - the row is the instance's own, with a `GradientBase` above 0 and two rows of
    different types;
  - a type that changes in `Paints` between two cuts, with nothing else changed,
    changes the program;
  - `ClassMaterials(UnlitOverlay)` is 23, and the keyword of each program is its
    own.
- [ ] **Step 3: the failing scans.** `DS_ONE_GRADIENT` is 1 when any of the four
      names is set; `DsKind` returns `DS_KIND_FILL_GRADIENT` under it;
      `DS_GENERAL` is 0 under it. `DsGradientT` returns, chosen by the
      preprocessor:

  ```text
  #if DS_ONLY_LINEAR     return gradient_linear_from_local(at);
  #elif DS_ONLY_RADIAL   return gradient_radial_from_local(at);
  #elif DS_ONLY_ANGULAR  return gradient_angular_snapped_from_local(at, tolerance);
  #elif DS_ONLY_DIAMOND  return gradient_diamond_from_local(at);
  #else                  the present body, unchanged
  ```

  Each name has an effect behind `DS_ORDERED` only. The counts of the
  `*_from_local` calls in the ordered fragment stage go from 1 to 2.
- [ ] **Step 4: the editor gate.** `GlesTextSets` for `UnlitOverlay.shader` is
      27, and `Text.shader` stays 3. Each gradient program loads two rows,
      samples exactly `_DsGradientStrip`, and reads neither `_DsGlyphs` nor
      `_DsStrokes`. See it fail with the pragma alone.
- [ ] **Step 5.** Write the shading, the cut and the keywords.
- [ ] **Step 6: the probes on the overlay frame.** `BuildKindProbes` skips every
      type but linear today. Each of the four gradients of `v03-paint.dsb` gets
      one point, where each of the other three parameterizations gives a colour
      that differs by more than `ColourEpsilon` in a channel. The points and
      their ramp positions are constants in the gate, and the expected colour is
      interpolated from the packed stops. A test in `order_fixture.rs` computes
      the four ramp positions at each point from
      `corpus/figma-fixtures/v03-paint.json`, and fails when a constant is wrong
      or a point does not tell the four types apart. The gate then holds no
      gradient formula in C#.
- [ ] **Step 7: the clip fixture.** Add a radial, an angular and a diamond
      gradient, each cut by one box, after Task 4's nodes. Each has one colour
      on every stop, as the linear one has. Each has a kept and a cut point.
      Expected runs, as (general, solid, square, linear, radial, angular,
      diamond, stroke; one box, loop): `clip` (1, 3, 3, 1, 1, 1, 1, 1; 8, 2),
      `clip-loop` the same with (0, 10); the other three takes keep their 3
      runs. `OverlayClassMaterials` is 23 and `OrderMaterials` 29.
- [ ] **Step 8.** Teach `DumpGles.cs` the four names. `just unity-ffi`,
      `just unity-editor`, `just unity-render`, and the picture check to
      `<out>/task-5/`, without the clip frames. The angular seam of `surfaces`
      is part of it.
- [ ] **Step 9: prose.** 192 combinations, 23 materials, seven programs for one
      kind of paint; the skill's "only the gradient one may sample a texture";
      the table of the clip frames; R-E22's "The gradient shapes other than
      linear have no such point". Grep `DS_ONLY_GRADIENT` and `OnlyGradient`: no
      hit remains outside `docs/archive/` and `docs/wip/`.
- [ ] **Step 10.** Commit:
      `perf(unity): draw each gradient type with its own program`

| mutation                                | caught by                               |
| --------------------------------------- | --------------------------------------- |
| exchange two types in `ProgramFor`      | `just unity-ffi`; the overlay probes    |
| read gradient row 0                     | `just unity-ffi`                        |
| ignore `GradientBase`                   | `just unity-ffi`                        |
| an unknown value gives `Linear`         | `just unity-ffi`                        |
| exchange two arms of `DsGradientT`      | `fragment_reads.rs`; the overlay probes |
| drop one name from the pragma           | `kind_set_keywords.rs`                  |
| move one probe to the gradient's origin | `order_fixture.rs`                      |

**Must not change:** as Task 4.

---

### Task 6: Three cuts and one bound, in one walk — editor

Design 6.6, which has the rule and the walk. Read all of it.

**Files:** `DrawRouting.cs`; `BrgPainter.cs`; ffi-check;
`single_instance_commands.rs`; `ordered_draw_path.rs` (its comment only); the
render gate (comments on the bound); the host record; "D1's amendment" of
`docs/decisions/unity-painter-uses-brg.md`;
`docs/decisions/brg-draw-command-order-is-not-guaranteed.md`; the header of
`UnlitOverlay.shader`; `CHANGELOG.md`.

**Produces:**

```csharp
internal static void CutRuns(
    uint[] paint, int[] atlas, in CutInputs inputs, OrderedClip documentClip,
    int count, int atlases, MaterialClass c, List<KeyedRun> into,
    bool general = false, int most = MostOrderedRuns)
```

`general` starts the walk in cut (c), as a width below `LeastEdgeWidth` does.
The painter does not pass `most`. It stays for ffi-check, whose random frames
need a small bound. `GateCut.General` and `GateCut.GeneralWithoutClips` set
`general` and no longer set a bound of 0.

- [ ] **Step 1: the failing checks in ffi-check.** Let M be the runs of the cut
      by key.

  | frame                                                              | result                |
  | ------------------------------------------------------------------ | --------------------- |
  | 33 rows of a solid and a label: 66 runs against M = 66             | (a), 66 runs          |
  | the same with one clip state more: 67 against 66                   | (c), 66 runs          |
  | 64 alternating solids and strokes, M = 1                           | (a), 64 runs          |
  | 65 alternating square and rounded solids, M = 1                    | (b), 1 run, `Solid`   |
  | 65 alternating linear and radial gradients, M = 1                  | (c), 1 run, `General` |
  | squares and rounded first, then enough types to reject (b) as well | (c)                   |
  | the run that rejects lies in the last instance                     | (b), and (c)          |
  | a lit painter with a node between glyph runs, in each cut          | a run ends there      |
  | no instance, and `NotOrdered` instances alone, in each cut         | no run                |
  | `general: true` on one solid                                       | (c)                   |

- [ ] **Step 2: the property check**, "the walk equals three separate cuts and
      the rule". It writes the rule plainly in the check: three independent cuts
      of the whole frame, B = max(most, M), and the finest one with at most B
      runs. At least 20000 frames from a fixed seed, up to 40 instances, every
      kind, type, radius state, clip count, atlas and an unresolved atlas, a lit
      and an overlay painter, and bounds of 1 to 8. It requires equal lists, and
      that each of (a), (b) and (c) was the result at least 100 times.
- [ ] **Step 3: the allocation check.** After a first cut, a second cut of the
      same frame into the same list allocates 0 bytes by
      `GC.GetAllocatedBytesForCurrentThread`, for a frame of each result.
- [ ] **Step 4.** `just unity-ffi` fails on the first row: the frame loses its
      programs today. Three present checks state the old policy and are
      rewritten: "past the most runs, the frame is cut by material alone and its
      nodes drawn with the general program", "the bound that a caller gives
      replaces the recorded one" and "past the most runs, every run takes the
      clip state of the document".
- [ ] **Step 5: the walk**, as design 6.6 states it. One pass over the
      instances; the merges write into the list they read; cut (c) does no clip
      test. A run joins the one before it only when no instance lies between
      them.
- [ ] **Step 6: the painter and its scan.** `single_instance_commands.rs` pins
      the call, the start of `BrgPainter.CutRuns`, and that no `most` is named
      there. It still pins 64. `just test` passes.
- [ ] **Step 7.** `just unity-editor`, `just unity-render` (every run count of
      the clip frames is unchanged), and the picture check to `<out>/task-6/`.
      The clip frames are now compared with Task 5's.
- [ ] **Step 8: prose.** The host record: "The number of runs of the cut … is
      bounded" and "The policy at the bound has a known fault"; the second goes,
      and the cliff that remains is stated in its place, with the frame of
      alternating gradient types that is worse than before this step. The two
      decision records: the sentences on "more than 64 runs". The comments of
      `MostOrderedRuns` and `CutRuns`.
- [ ] **Step 9.** Commit:
      `perf(unity): keep the kind programs when the fallback saves no draw`

| mutation                                     | caught by                             |
| -------------------------------------------- | ------------------------------------- |
| drop the test against the count of (c)       | the first row                         |
| drop the test against `most`                 | the rows of 64                        |
| do not merge at the rejection                | the rows of (b), (c)                  |
| join two runs across a `NotOrdered` instance | the lit row                           |
| count (c) wrongly by one                     | the property check                    |
| make a new list in the cut                   | the allocation check                  |
| `GateCut.General` does not set `general`     | the run counts of `just unity-render` |

**Must not change:** any picture; the runs of a frame with at most 64 runs.

---

### Task 7: `stroke_hole_inset` in `sdf.wgsl` — editor

Design 6.5, "The hole". Nothing calls the function yet.

**Files:** `crates/dashscene-gpu/src/shaders/sdf.wgsl`; `Sdf.hlsl` (generated);
`layer2_conformance.rs`; `crates/dashscene-gpu/tests/shaders/conformance.wgsl`;
`conformance/layer2-probes.json`; `unity/hlsl-conformance/` (all three files
that state counts, and the README); `sdf_hlsl_is_generated.rs`; the recipe
`unity-conformance-negative` in `justfile`; the host record, "The SDF math is
generated, not ported".

**Produces:**

```wgsl
fn stroke_hole_inset(band_lo: f32, radii: vec4f, margin: f32) -> f32
// max(-band_lo, 0) + the largest of the four radii + margin
```

`band_lo` is `stroke_band(...).x`, `radii` is the result of `clamp_radii`, and
`margin` is the edge width.

- [ ] **Step 1: the failing test** in `layer2_conformance.rs`,
      `a_stroke_covers_nothing_inside_its_hole`. Add the function first with a
      wrong body that returns `margin`, and its probe entry point. The test runs
      the shader's own `clamp_radii`, `stroke_band`, `stroke_hole_inset`,
      `rounded_box_sdf` and `stroke_coverage`, over at least 2000 boxes from a
      fixed seed: sizes from 0 to 400, radii that include 0 and more than the
      box allows, the three alignments, stroke widths from 0 to more than the
      box, edge widths 0.5, 1 and 2. For each box with a hole it samples the
      hole's four corners, its four edge middles and points inside. **Each
      coverage is exactly 0.** It requires that at least a quarter of the boxes
      have a hole and at least one in ten has none. Expected failure: coverage
      above 0 near a corner or in the band.
- [ ] **Step 2.** Write the body. The test passes.
- [ ] **Step 3: the probe table.** The test
      `every_function_in_the_shader_library_is_probed_or_named_as_a_helper`
      names the function until it is probed. Probe it; do not add it to
      `UNPROBED_HELPERS`. Rows: each alignment, a negative and a positive
      `band_lo`, the largest radius in each of the four places. Record with
      `cargo test -p dashscene-gpu --test layer2_conformance -- --ignored record_the_probe_table`,
      then `prim fmt --no-primignore conformance/layer2-probes.json`. No row of
      another function changes.
- [ ] **Step 4.** `just sdf-hlsl`; `DECLARED_TODAY` goes from 26 to 27. The
      kernel and its case in `SdfConformance.compute` and
      `DashsceneHlslConformance.cs`: `Pinned`, `PinnedProbes` (2579 today),
      `PinnedValues` (2750 today), `Pack`.
- [ ] **Step 5.** Correct the counts: 2750 in the recipe and in
      `unity/hlsl-conformance/README.md`, "22 functions" there, "26 today" in
      the host record.
- [ ] **Step 6.** `just test`, `just test-regression` (no file under `goldens/`
      changes), `just unity-conformance`, `just unity-conformance-negative`,
      `just unity-editor`. A GLES dump equals Task 6's, byte for byte.
- [ ] **Step 7.** Commit:
      `feat(gpu): state how deep a stroke's empty middle begins`

| mutation                                | caught by                                         |
| --------------------------------------- | ------------------------------------------------- |
| leave out the radius                    | the new test                                      |
| leave out the band                      | the new test                                      |
| take the smallest radius                | the new test, and the table                       |
| the kernel calls another function       | `just unity-conformance`                          |
| edit the function in `Sdf.hlsl` by hand | `the_committed_hlsl_is_what_the_wgsl_compiles_to` |

**Must not change:** any golden image, any compiled Unity program, any picture.

---

### Task 8: The stroke fixture and the full-quad cut — editor

Design 8.2, "Two more gate cuts", "A stroke fixture" and "The rule". The
geometry is still a quad, so both sides of the comparison draw six vertices.
This task builds the check that Task 9 needs, and shows that it can fail.

**Files:**

- Create: `unity/render-gate/stroke.json`, `unity/render-gate/stroke.dsb`.
- Modify: `BrgPainter.cs` (`GateCut.FullQuadStrokes`), the render gate, the
  recipe `unity-render` in `justfile`, which stages the fixture.
- Test: `order_fixture.rs`, `order_gate_claims.rs` (`STAGED`),
  `kind_set_keywords.rs`, `single_instance_commands.rs`
  (`a_forced_cut_is_compiled_for_the_render_gate_alone`).
- Prose: `unity/README.md`, the project-gates skill, the header of the render
  gate, the host record ("What the gates see"), R-E22.
- Outside the repository: `<out>/scripts/gate-cut.patch`.

**Produces:** `GateCut.FullQuadStrokes`: after the cut, each stroke run becomes
`General`, with `OrderedClip.Loop` where it had `OneBox`. No other run changes.

- [ ] **Step 1: the failing fixture test.** `the_stroke_fixture_holds_its_cases`
      reads `stroke.json`, which starts as a valid document with one stroke. It
      requires:
  - at least 64 different rotations, none a multiple of 45 degrees, each with an
    opaque white stroke and one whose paint is at 50 % opacity;
  - the three alignments; square, round and mixed corners; a pill with radii
    above its size; a stroke thicker than half its box; a stroke of width 0 if
    the compiler accepts one without a diagnostic, and otherwise a sentence in
    the test that it does not;
  - one stroke with one clip box that cuts it, and one with two;
  - one unrotated `INSIDE` stroke under a later opaque black solid that covers a
    part of it, so that the occlusion pass cuts it;
  - a black backdrop, and no overlap between any two other cases.

  It fails on the number of rotations.
- [ ] **Step 2: the document.** 960 x 680 like the others. A grid of 16 by 8
      cells of 60 units holds the 128 rotated strokes; the other cases use the
      200 units below. A rotated node needs `size`, may have no children, and
      the importer reads `rotation` in radians. A scratch script may write the
      JSON; keep it in `<out>/scripts/`. Compile with `UPDATE_GOLDENS=1`.
      `the_stroke_fixture_is_what_its_source_compiles_to` holds the pair.
- [ ] **Step 3: the phase in the render gate**, after the clip phase. Three
      takes: `stroke` (`None`), `stroke-loop` (`LoopForOneBox`) and
      `stroke-full` (`FullQuadStrokes`). It requires:
  - exact run counts for each take, with stroke runs in the first two and none
    in the third;
  - at least two stroke instances with a piece word in `Shade`, one rotated
    stroke, and one whose packed radii are larger than half its box, so that no
    case was lost on the way from the JSON;
  - ink in the band of each opaque stroke, and R-E22's kept and cut points of
    the one-box stroke in `stroke`;
  - `stroke-loop` against `stroke-full`: at most 1 level of 255 on any pixel. It
    prints the number of pixels that differ and the largest difference.

  Pin the takes, the limit and the call in `kind_set_keywords.rs`.
- [ ] **Step 4.** `just unity-render` passes. Keep the three pictures in
      `<out>/task-8/`. **They are the pictures before the geometry changes.**
- [ ] **Step 5: the scratch patch** for the demo player, for Tasks 9 to 11. It
      is never committed. It adds `DASHSCENE_RENDER_GATE` to the player defines
      in `unity/demo/DemoBuild.cs`, a launch argument `-gate-cut <name>` that
      sets `BrgPainter.CutForGate`, refuses an unknown name, and logs one line
      per entry read back from the painter: the cut, the runs per program and
      clip state, and whether a stroke run has one box. Try it in a detached
      scratch worktree: with `-gate-cut None` the showcase pictures equal Task
      6's.
- [ ] **Step 6.** Commit:
      `test(unity): draw rotated, clipped and cut strokes in the render gate`

| mutation                                                  | caught by                              |
| --------------------------------------------------------- | -------------------------------------- |
| the stroke program moves its quad by a quarter of a pixel | the 1-level rule                       |
| the stroke program draws each quad twice                  | the 1-level rule, translucent          |
| `FullQuadStrokes` leaves the stroke runs as they are      | the run counts                         |
| `FullQuadStrokes` keeps `OneBox` on the general program   | the run readback                       |
| compare a picture with itself                             | the run counts, or a pin: record which |
| take the black solid out of the JSON                      | `order_fixture.rs`                     |

**Must not change:** the package outside `#if DASHSCENE_RENDER_GATE`; any other
picture.

---

### Task 9: Strokes without their empty middle — editor

Design 6.5, "The geometry" and "The vertex count".

**Files:** `DashsceneInstance.hlsl`; `DrawRouting.cs`; `BrgPainter.cs`;
`OrderedDrawPass.cs`; ffi-check; `single_instance_commands.rs`;
`fragment_reads.rs`; `procedural_variant.rs`; `sdf_hlsl_is_generated.rs`; the
render gate; the host record; `docs/technotes/batch-renderer-group.md` if a
sentence there gives six vertices; `CHANGELOG.md`.

**Consumes:** `stroke_hole_inset` (Task 7); the stroke phase and
`<out>/scripts/gate-cut.patch` (Task 8).

**Produces:**

```csharp
internal static int VerticesOf(OrderedProgram program)          // 24 for Stroke, 6 otherwise
internal OrderedRun(Material material, int offset, int count, int vertices)   // and Vertices
```

- [ ] **Step 1: the failing checks without a picture.**
  - ffi-check: `VerticesOf` over every value of `OrderedProgram`. Give it a body
    that returns 6 first. It fails on `Stroke`.
  - `single_instance_commands.rs`: the pass draws
    `DrawProcedural(d.Sheet, run.Material, 0, MeshTopology.Triangles, run.Vertices, run.Count, d.Block)`,
    and `BrgPainter.CutRuns` adds
    `new OrderedRun(material, run.Offset, run.Count, DrawRouting.VerticesOf(run.Program))`.
  - The render gate: the runs of `stroke` and `stroke-loop` have 24 vertices for
    each stroke run and 6 for the others, and those of `stroke-full` 6 for all,
    read back from the painter's runs. `OrderedRunAgreement` gives the count.
- [ ] **Step 2: the failing scan** in `fragment_reads.rs`,
      `the_stroke_program_draws_a_ring_round_its_hole`. It pins, under
      `DS_ORDERED && DS_ONLY_STROKE`:
  - `DsRingCorner(uint vertexId)`: the trapezoid is `vertexId / 6u`, its corner
    comes from `DsProceduralCorner(vertexId % 6u)`, and the result is one of the
    four corners and whether it is of the hole. Mirror it in Rust for all 24
    ids, as `the_unit_quad_and_the_procedural_corner_agree_on_exact_corners`
    does, and check there that the eight triangles have the same winding, that
    each of the four shared edges has the same two end points in both
    trapezoids, and that they cover the ring once;
  - the depth is `stroke_hole_inset` of `stroke_band(...).x`, of the result of
    `clamp_radii`, and of `_DsGlobals.x`;
  - each edge of the hole stops at the box's centre, and is then clamped to
    `[lo, hi]`.

  Extend the lists that name every function per stage and every caller of
  `clamp_radii` and `stroke_band`: one call of each stays on the ordered path of
  a node, because the ring and the shading use one result.
- [ ] **Step 3: the shading.** `DsFixedRows` moves above the choice of the
      corner on the ordered path and is still called once. The quad path keeps
      its text:
      `ds_vertex_decodes_a_piece_and_selects_its_corners_on_both_paths` pins it.
      Rotation, `local` and every interpolant are computed as before from the
      selected corner. No conditional goes inside the
      `#ifdef DASHSCENE_PROCEDURAL` block of the corner.
- [ ] **Step 4: the C#.** `VerticesOf`, `OrderedRun.Vertices`, the pass.
- [ ] **Step 5.** `just test`, `just unity-ffi`, `just unity-editor`: the stroke
      program loads two rows and at most four buffers. In the dump only the
      three `DS_ONLY_STROKE` texts differ from Task 7's.
- [ ] **Step 6.** `just unity-render`: the stroke phase passes, at most 1 level.
      Also `stroke-full` against Task 8's picture of the same name: `0 0`.
- [ ] **Step 7: the showcase scenes**, with the scratch patch in the scratch
      worktree, to `<out>/task-9/`. With `-gate-cut FullQuadStrokes` against
      `<out>/base/compare/`: `compare.py … 200 2` exits 0 for each scene. The
      hollow picture against the full-quad one: `compare.py … 1000000 1` exits 0
      for each entry; record the number of pixels. Use `LoopForOneBox` for the
      hollow side of an entry only where the log line says that a stroke run has
      one box. `mac-edges-check.py` exits 0 on `layout`.
- [ ] **Step 8: prose.** The host record: "of six vertices", the vertex count
      per run, the ring, and its limit between two occlusion pieces under a
      rotated `DocumentToWorld`. The comments of `DS_DRAWS_STROKES`,
      `DsProceduralCorner`, `DsAttributes` and `OrderedRun` that give six
      vertices. The changelog names the 1-level change.
- [ ] **Step 9.** Commit:
      `perf(unity): draw a stroke as a ring round its empty middle`

| mutation                                               | caught by                          |
| ------------------------------------------------------ | ---------------------------------- |
| the trapezoids overlap by a quarter of a pixel         | the stroke phase, translucent      |
| a hole without the radius                              | the stroke phase                   |
| one trapezoid left out                                 | the stroke phase                   |
| `VerticesOf` returns 6                                 | `just unity-ffi`; the stroke phase |
| the pass draws a literal 6                             | `single_instance_commands.rs`      |
| the raw radii go to the hole                           | `fragment_reads.rs`                |
| the box's size is added to the depth, so no hole opens | `fragment_reads.rs` alone          |
| the stroke rows are loaded a second time               | `just unity-editor`                |

**Must not change:** a run of any other program; the BatchRendererGroup path.
**No gate shows that the hole opens on a device**: Task 11 reads it.

---

### Task 10: Every Mac gate, picture and mutation on the whole branch — editor

**Files:** none, unless a gate finds a defect. A defect gets a failing test
first, then its own commit.

- [ ] **Step 1.** At the branch's head, from a clean `git status`: `just test`,
      `just test-regression`, `just lint`, `just harness-tests`, `just verify`;
      `just sdf-hlsl` leaves no difference; `just unity-ffi`,
      `just unity-editor`, `just unity-conformance`,
      `just unity-conformance-negative`, `just unity-render`,
      `just unity-demo 6000.3.23f1 compare`. Write the command, exit code and
      summary line of each to `<out>/task-10/results.txt`, on the model of
      `<2a>/task7/run-gates.sh`.
- [ ] **Step 2.** The final dump: 42 files, 28 of them `DASHSCENE_PROCEDURAL` (3
      text; 4 general and 21 for one kind), 14 `DOTS_INSTANCING_ON` that equal
      the base's.
- [ ] **Step 3.** The picture rules of design 8.3 on the committed tree, with
      the scratch patch, as in Task 9, step 7. Also product pictures against the
      base, recorded for information.
- [ ] **Step 4.** `<out>/task-10/mutations.md`: each new or changed check of
      Tasks 2 to 9, its mutation, the gate that failed and its message, with the
      evidence file. Run here every one that is missing, and **every one whose
      code a later task changed**. `git status` is clean after the last one, and
      `just test` and `just unity-ffi` pass again.
- [ ] **Step 5.** The build after the change, as Task 1, step 8, without a
      patch. Record the wall time and the APK size beside the base's, 96 against
      192 combinations.

A difference without an explanation, or a check that no mutation fails: stop and
report. Take no picture from `target/` after a mutation without a new run.

---

### Task 11: One player, one phone session — editor, then phone

Design 8.4 and 8.5. This is the only task that uses the Pixel 5, serial
`11181FDD4002MY`. It starts after Task 10 is reviewed. **One device is one
lane**: the controller confirms that no other session uses it.

**Files:** none in the repository, so no commit. Everything goes to
`<out>/session/`.

**Build, before the phone is touched**, in a detached scratch worktree at the
branch's head, with `./bootstrap`:

- [ ] **Step 1.** Check the licence with one editor run. Exit 198: stop.
- [ ] **Step 2.** `git apply <2a>/session/applied.patch` (the documents S1, RR1,
      G1 and A6, and strict variant matching). Adapt
      `<2a>/session/session.patch`, which was made on `e4281870`, and
      `<out>/scripts/gate-cut.patch`, into one `<out>/session/session.patch`.
      The untracked `goldens/dsb/diag-*.dsb` are in the worktree
      `p1504-session`: copy them, and do not change that worktree. The patch
      has:
  - `diag-K400.dsb` of step 2a, its generator `crates/dashc/examples/k400.rs`
    and `-draw-every-frame`; `-most-runs` and `-clip-state` are dropped;
  - new documents, each with its generator: 33 rows of a solid and a label;
    large thin strokes; the same boxes with strokes thicker than half the box;
    and `unity/render-gate/stroke.dsb`;
  - `-gate-cut <name>` with `None`, `General`, `LoopForOneBox` and
    `FullQuadStrokes`;
  - a timer around `BrgPainter.CutRuns`, logged as mean and maximum per call
    over each window;
  - one log line per entry, read back from the painter: the cut, the runs per
    program and clip state, the vertex counts, the number of draws, the keywords
    of the drawn materials.
- [ ] **Step 3.** `just unity-demo-android 6000.3.23f1 build`. Record the APK's
      sha256. It is a release, non-development player. `DASHSCENE_RENDER_GATE`
      is on in it for every arm, which the report says. Run no editor after this
      until the session ends.

**Method** (that of probes 2 and 3):

- Vulkan, 2340x1080, the rotated display at physical size (`DS_DISPLAY=rotate`).
  Record the phone's initial state, and restore it at the end.
- Start from `<2a>/session/scripts/` and `<probe3>/scripts/`. A reading is the
  mean of the 240-frame windows after the first is dropped: at least four
  counted windows (the design asks for three). Refuse a line that does not name
  the renderer, the entry, the extent, the arguments and the keywords read back.
  Refuse a window whose mean or largest frame is outside 0.1 to 100 ms.
- Interleave the launches. Every second round is in reverse order of entries and
  arms. Report each round and the spread. Record the battery temperature, the
  thermal status and the number of draws per launch.
- The installed hash is checked straight after the install, and before and after
  every launch.

**Traps:**

- A Unity build stops the adb server. Build every APK before any timed launch.
- The phone is shared between sessions. Another session can overwrite the APK:
  install, then check the hash, then launch, with nothing between.
- After a reboot or a force-stop Android can write `user_rotation` back. Wait
  between turning auto-rotate off and setting the rotation, and read both back.
- `adb shell` loses a space inside one argument when several are passed. Verify
  the arguments from the player's own readback line.
- Do not run `adb kill-server`. Stop only the processes you started, by their
  id.
- `just android` builds debug. Every reading here is a release player.
- No Unity build while another cargo build runs in a shared target directory.

- [ ] **Step 4: the first windows.** Install, `pm clear` the application, and
      launch each renderer. Record the first window of each entry: its longest
      frame and its dropped frames. Clear again before each of these launches.
- [ ] **Step 5: pictures.** On each scene and on the stroke fixture: product,
      `LoopForOneBox`, `FullQuadStrokes`.
  - Hollow against full-quad strokes of this build: at most 1 level on any
    pixel, any number of pixels. On the stroke fixture the hollow side is
    `LoopForOneBox`. On a scene it is that too if the readback names a stroke
    run with one box, and otherwise the product.
  - Full-quad strokes against step 2a's pictures in `<2a>/session/shots/`: at
    most 200 pixels per scene and at most 2 levels.
  - `<lanes>/step1-1504/edges.py` exits 0 on `layout`. The seam row of
    `surfaces` is right (`<2a>/session/scripts/seams.py`).
- [ ] **Step 6: the readings.**

  | reading                                   | entries                             | launches of each renderer or arm                           |
  | ----------------------------------------- | ----------------------------------- | ---------------------------------------------------------- |
  | GPU, and CPU per presented frame, at rest | the three scenes                    | painter and Canvas 6; floor 2                              |
  | GPU at rest                               | G1, A6                              | painter and Canvas 2                                       |
  | GPU and CPU, `-pulse 0.5`                 | the three scenes                    | painter and Canvas 2                                       |
  | GPU, hollow and full-quad                 | the two documents of large strokes  | 2                                                          |
  | GPU and CPU, product and `General`        | the 33 rows                         | 2                                                          |
  | time of `CutRuns` per call                | the three scenes, the 33 rows, K400 | 2, at rest with `-draw-every-frame`, and with `-pulse 0.5` |

- [ ] **Step 7.** Search every device log for shader, variant and pipeline
      errors, as `<2a>/session/scripts/logsearch.sh` does. A compile error in a
      Vulkan fragment stage alone shows here or in the player's build and in no
      Mac gate.
- [ ] **Step 8.** Restore the phone: physical size, `user_rotation` 0, the
      player stopped. Record the state.
- [ ] **Step 9: `<out>/session/RESULTS.md`**, labelled an interim reading:
  - GPU and CPU for each scene, each round, the spread, beside the Canvas, the
    floor and design 8.5's expectations, which are not acceptance values;
  - `typography` on the GPU also as the paired difference of each launch,
    painter minus the Canvas of the same round. D1 decides on the means;
  - CPU by D1's rule, quoted in design 8.4: a difference of the band or less, in
    either direction, is no result;
  - **whether the hole opens**: hollow is clearly below full-quad on the thin
    strokes, and the thin strokes are clearly below the thick ones, both hollow.
    "Clearly" is more than the larger spread of the two;
  - draws per entry beside 19, 12 and 4, and step 2a's 18, 12 and 3;
  - the time of the cut beside step 2a's; the 33 rows with both cuts;
  - three lists: measured, inferred, not verified. No result inside the spread
    is rounded into a pass, and the criterion of epic #1441 is not ruled on.
- [ ] **Step 10.** Write the first windows as a draft comment for issue #1513,
      as evidence without a verdict, in `<out>/session/issue-1513.md`. The
      controller posts it.

**Stop and report** if a picture is over its limit, if the hole does not open,
if a log has a shader error, or if `surfaces` is above the Canvas. In that last
case the step has missed its purpose, and the cause is looked for before the
pull request merges.

**Verified by:** the reviewer computes every headline number again from the raw
logs.

---

### Task 12: Records and the archive of the evidence

Design section 9. This is the last task. The design and this plan stay in
`docs/wip/`: moving them is the controller's gardening.

**Files:** the records below; `docs/archive/README.md`; the new directory
`docs/archive/2026-12-26-painter-remaining-fragment-cost/`.

- [ ] **Step 1: the records that Tasks 2 to 9 changed.** Read each in full
      against the code: the host record's four sections, the two decision
      records, R-E22, the project-gates skill, `unity/README.md`, the changelog,
      and the comments of the files in the scope of the design. Correct what is
      left.
- [ ] **Step 2: the reading.**
  - `docs/design/android-toolchain.md`: a new section on the model of "The run
    programs, an interim reading (2026-12-25)", with build, procedure, tables
    and limits; and its sentence that the verdict stands until step 2b.
  - `docs/technotes/unity-painter-gpu-cost.md`: what probe 3 settled and what
    stays inference. "The last painter arm is not shipped" goes.
  - `docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`:
    one paragraph in its list of interim readings. It does not rule on the
    criterion.
  - `docs/roadmap.md`: the state of step 2b, and what now waits: the retake of
    the six rows. `docs/features.md`: the paragraph on the interim readings, and
    the checks of the editor gate if they changed.
  - The host record: the build time and the APK size at 96 and 192 combinations,
    from Tasks 1 and 10.
- [ ] **Step 3: the limits of design section 10.** Each is stated in a record as
      open, or with the result that Task 11 gave.
- [ ] **Step 4: the archive.** Copy `<probe3>` and `<out>` into the new
      directory as `probe3-1504/` and `step2b-1504/`, without the APKs, without
      build logs and pictures that nothing cites, and without a second copy of a
      picture that is equal to one kept. Replace local paths as
      `docs/archive/README.md` states, and add the directory to the sentence
      there that names the ones with `<android-sdk>/` and `<scratch>/`. Write a
      `README.md` on the model of
      `docs/archive/2026-12-24-painter-run-programs/README.md`. The records cite
      these paths and not `<lanes>`.
- [ ] **Step 5: the grep.** `DS_ONLY_GRADIENT`, `OnlyGradient`, `ClipInputs`,
      `eleven`, `96 keyword`, `six vertices`, `no gate draws`, `known fault`,
      `more than 64 runs`, `step 2b`, `2750`, `26 today`, over `docs/` without
      `docs/archive/` and `docs/wip/`, `unity/`, `crates/` and
      `.claude/skills/`. Each hit is read, and the report says why it stays or
      what replaced it.
- [ ] **Step 6: verify.**
      `git -C <tree> grep -nE '/Users/|/home/[a-z]' -- docs/archive/2026-12-26-painter-remaining-fragment-cost`
      prints nothing. Every number of the reading equals `RESULTS.md`.
      `just test`, `just lint`, `just harness-tests` and `just verify` pass.
- [ ] **Step 7.** Commit:
      `docs(docs): record the painter's remaining fragment cost and archive its evidence`

---

## Found while planning

Pins and files that the design does not list, with the task that changes each:

- `kind_set_keywords.rs` also pins the literal `ClipTakes`, the points of
  `JudgeClip`, and the tuple of `OrderedRunAgreement` (Tasks 2, 4, 5, 8).
- `order_fixture.rs` pins every node of `clip.json` (Tasks 4 and 5), and
  `order_gate_claims.rs` pins the files that `unity-render` stages (Task 8).
- `procedural_variant.rs` pins the choice of the corner in `DsVertex` and
  `DsProceduralCorner` (Task 9), beside the tables that the design names.
- `fragment_reads.rs` counts the calls of each per-pixel part (Tasks 4 and 5)
  and of each per-corner part (Task 9).
- The totals 2579 and 2750 of the probe table are also in the recipe
  `unity-conformance-negative` and in `unity/hlsl-conformance/README.md` (Task
  7).

Where the design does not hold as written:

- Section 8.1 names `just build`. It stops locally in `secrets` (issue #1501).
  The global constraints list the recipes that stand in for it, with
  `just test-regression` in Tasks 7 and 10.
- Section 8.2 says that with `LoopForOneBox` against `FullQuadStrokes` both
  sides use the loop, so a clip edge adds no difference. That holds for strokes.
  `FullQuadStrokes` leaves a one-box run of another kind in its one-box program,
  while `LoopForOneBox` gives it the loop. The stroke fixture has no such run.
  On a scene, section 8.4's "both sides with the loop for one box" would compare
  the clip edges of gradients and glyphs as well. So Tasks 9 and 11 use
  `LoopForOneBox` on a scene only where a stroke run has one box, which is
  section 8.3's own rule.
- Section 8.3 compares showcase scenes with forced cuts, but `GateCut` is
  compiled in the render gate's player alone. Task 8 makes a scratch patch for
  the demo player, which is not committed.
