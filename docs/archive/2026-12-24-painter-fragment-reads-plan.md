# Plan — the painter's table reads move to the vertex stage

    status    ARCHIVED 2026-12-24 — plan, executed, for
              docs/archive/2026-12-24-painter-fragment-reads.md. Its content is
              owned by "Two draw paths" of docs/design/unity-csharp-host.md.
    spec      docs/archive/2026-12-24-painter-fragment-reads.md

| task | what                                                        | editor | phone |
| ---- | ----------------------------------------------------------- | ------ | ----- |
| 1    | Find the cause of issue #1509; take the base pictures: done | yes    | no    |
| 2    | No value at 16 bits in the fragment stage                   | yes    | no    |
| 3    | The instance row crosses as flat interpolants               | yes    | no    |
| 4    | The fixed table rows cross as flat interpolants             | yes    | no    |
| 5    | Every editor gate, and the pictures on the Mac              | yes    | no    |
| 6    | One measurement player, one phone session                   | yes    | yes   |
| 7    | File the camera-size defect                                 | no     | no    |
| 8    | Records, archive, ledger                                    | no     | no    |

## Global constraints

- Branch `story/v021-fragment-cost`, worktree `<worktrees>/v021-fragment-cost`.
  Absolute paths and `git -C`; never the primary checkout.
- Test first. Each failing test is run, and its message recorded, before the
  code that makes it pass. Each new scan is then mutated as its task states, and
  the failure recorded.
- `DashsceneInstance.hlsl` changes values' sources and the two texture
  declarations only. `Sdf.hlsl`, `sdf.wgsl`, the goldens, the conformance table
  and every threshold stay untouched.
- A new conditional is never nested inside an `#ifdef DASHSCENE_PROCEDURAL`
  block: `procedural_blocks` in `unity/package-gate/tests/shader_pragmas.rs` and
  the span scan in `ordered_draw_path.rs` take the first `#endif` as the block's
  end.
- A comment that a change makes false is corrected in the same commit.
- Comments, commits and records are in plain, literal English, and cite symbols,
  not line numbers. Issues are named as `Refs #N` only.
- `just test` and `just lint` pass before each commit. After any editor run,
  `git status` shows no stray `.meta` file.
- **A Unity build stops the adb server.** Finish every build before the phone
  session starts, and run no editor during it.
- Every commit message ends with:

      Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
      Claude-Session: https://claude.ai/code/session_01Fi6Xaj1iSCYkq2eqJW3YNu

Below, `<lanes>` is `driftsys/dashscene-v021-lanes`, `<probe>` is
`<lanes>/probe-1504`, and `<step1>` is `<lanes>/step1-1504`.

### Task 1: The cause of issue #1509 — editor — done, `ca823211`

Stopped at **A, supported, with the operand corrected**: the strokes-only
overlay variant holds `local - centre`, not `Quad`, in the `mediump` temporary
it shares with the strip sample. The spec's section 6 states the cause, and
`<step1>/issue-1509.md` the evidence. The phone's `float` arm (Task 6) confirms
or refutes it for the Vulkan binary.

- The gate logs each stage's `_Ds*` buffers and the fragment stage's `mediump`
  assignments, for six keyword sets. It does not check the precision.
- Metal does not show the defect.
- The base pictures are in `<step1>/base/`. A second run, `<step1>/base-2/`, is
  byte-identical in all 16.
- No `DOTS_INSTANCING_ON` fragment text holds an instance value or a coordinate
  in a `mediump` temporary.

### Task 2: No value at 16 bits in the fragment stage — editor

Files: `unity/com.driftsys.dashscene/Runtime/Shaders/DashsceneInstance.hlsl`;
`unity/com.driftsys.dashscene/Runtime/PaintBindings.cs` (the comment on
`Atlas`); `unity/editor-compat/DashsceneEditorCompat.cs`;
`unity/package-gate/tests/procedural_variant.rs`;
`unity/package-gate/tests/shader_pragmas.rs`.

**Test first, without the editor:**

- `every_name_the_painter_binds_is_declared_by_the_shading` accepts a texture as
  `TEXTURE2D({name});`. Require `TEXTURE2D_FLOAT({name});` instead. Fails for
  the first of `_DsGradientStrip` and `_DsAtlas` it reaches.
- `the_editor_gate_reads_the_compiled_gles_text` leaves parts of `CheckGlesText`
  unpinned. Add needles for the `expected` expression over `GlesTextSets`, for
  `DsBuffers(fragment)`, and for the `void main()` refusal in `GlesSection`.
  Look for the `GlesSection(...)` calls in the body of `CheckGlesText`, not in
  the whole file: take the range from `member_body` over
  `blank_comments_and_strings`, and slice `blank_comments_only` with it, since
  both keep byte positions. These needles pin code that exists, so each one's
  failure is its mutation below.
- A new scan, `the_editor_gate_refuses_a_16_bit_value`: `CheckGlesText` adds a
  failure for each fault that the precision check below reports, and the check
  runs on both fixed samples and fails the gate where the report is not exactly
  the expected one. Fails: there is no check.

**Then the gate's check**, one function over a fragment section. It reports:

- an absent `precision highp float;` or `precision highp int;`. With another
  default, an unqualified value would be `mediump` with no word to find;
- each declaration that has the word `mediump` or `lowp`, with the assignments
  `MediumpAssignments` finds for it. This covers temporaries, samplers and
  inputs, so also `vs_TEXCOORD0`, `vs_TEXCOORD1` and the flat interpolants of
  Tasks 3 and 4. The spec's section 6 says why it covers every value.

**Its control is two fixed samples of GLES text**, parsed on every run. An empty
report is the correct result for the shader, so it cannot show that the parser
works. One sample has `precision mediump float;`, a `mediump` input, a `mediump`
sampler, a `mediump` temporary assigned twice, once through a swizzle, and a
`highp` temporary: the report is stated exactly. The other is clean and reports
nothing.

**RED, before the shader changes**: run `just unity-editor`, and keep its output
as `<step1>/logs/task-2-red.log` and its exit code in the task's report.
Expected: exit 1, a fault in each of the six keyword sets, and for the overlay
with `DS_HAS_STROKES` alone a line that quotes
`u_xlat16_3.xy = (-u_xlat3.xy) + vs_TEXCOORD0.yx`.

**Then** declare `_DsGradientStrip` and `_DsAtlas` with `TEXTURE2D_FLOAT`, and
correct the comment in `PaintBindings.cs`. First confirm that the macro expands
to `Texture2D<float4>` in `Vulkan.hlsl`, `GLES3.hlsl` and `Metal.hlsl` under
`target/unity-editor-compat/Library/PackageCache/com.unity.render-pipelines.core@*/ShaderLibrary/API/`.
The experiment of Task 1 changed the strip alone. If text still has a `mediump`
value with both changed, stop and report.

Mutations, each run and recorded:

| mutation                                           | caught by           |
| -------------------------------------------------- | ------------------- |
| `var expected = read;`                             | the scan            |
| drop `DsBuffers(fragment)` from the log            | the scan            |
| drop the `void main()` refusal                     | the scan            |
| move a `GlesSection` call out of `CheckGlesText`   | the scan            |
| do not add the precision faults to `failures`      | the scan            |
| `MediumpAssignments` returns an empty list         | `just unity-editor` |
| the check ignores inputs, or the `precision` lines | `just unity-editor` |
| `_DsAtlas` back to `TEXTURE2D`                     | both                |

Verified by: `just test`; `just unity-editor` exits 1 at RED as stated, and
after the declarations prints `unity-editor: OK` with six GLES lines whose
`mediump` list is empty; both samples report exactly what is stated.

Commit: `fix(unity): sample the strip and the atlas at full precision`

### Task 3: The instance row crosses as flat interpolants — editor

Files: `unity/com.driftsys.dashscene/Runtime/Shaders/DashsceneInstance.hlsl`;
new `unity/package-gate/tests/fragment_reads.rs`;
`unity/package-gate/tests/ordered_draw_path.rs`;
`unity/editor-compat/DashsceneEditorCompat.cs`.

**Test first:**

- `fragment_reads.rs`, `the_fragment_stage_loads_no_instance_row`: the bodies of
  `DsShade`, `DsGradientColour`, `DsMsdfSample` and `DsClipCoverage`, comments
  dropped, contain neither `DsLoad(` nor `_DsInstances`. Fails on
  `DsLoad(input.instance)`.
- `the_varyings_carry_the_instance_row_flat`: the procedural block of
  `DsVaryings` declares exactly `quad`, `corners`, `opacity` and `paint`, or the
  builder's names for them, each `nointerpolation`; `DsVertex` writes each from
  its own `_Ds*` name; and `DsShade` restores each. Fails: the block declares
  `instance` alone.
- In `the_ordered_row_is_ds_instance_in_field_order`, the needle
  `DsLoad(input.instance)` states the behaviour this task removes. Keep the
  vertex needle and drop the fragment one, which `fragment_reads.rs` replaces.
- In `DashsceneEditorCompat.cs`: fail where the fragment section of a procedural
  variant declares `_DsInstances`. `just unity-editor` fails, naming both
  shaders.

Then pass the four values, remove `instance`, and restore them in `DsShade`
before anything reads them.

Task 2's precision check stays as it is and passes in all six keyword sets. That
the fragment stage declares no `_DsInstances` does not test issue #1509; the
precision check does.

Mutations, each of which a scan must catch: write `corners` from `_DsQuad`; drop
one `nointerpolation`; restore `paint` from another interpolant.

Verified by: `just test`; `just unity-editor` prints `unity-editor: OK`.

Commit:
`perf(unity): pass the instance row to the fragment stage as flat values`

### Task 4: The fixed table rows cross as flat interpolants — editor

Files: as Task 3, without `ordered_draw_path.rs`, and with
`unity/package-gate/tests/sdf_hlsl_is_generated.rs`.

**Test first:**

- `one_function_reads_the_fixed_rows`: `_DsPaints[`, `_DsStrokes[` and
  `_DsGlyphs[` occur in one function only. It is called from `DsVertex`'s
  procedural branch and from `DsShade`'s BatchRendererGroup branch, and from
  nowhere else. Fails: `DsShade` and `DsGradientColour` index the tables.
- `each_kind_reads_its_own_rows`: in that function, the text, stroke and
  gradient arms each index their own table at the row and the row after, with
  their own stride constant and base, and the solid arm names one row in the
  source and returns zero for the second. The compiled code may still load the
  gradient rows for a solid (the spec's section 4), which no scan sees. The
  stroke arm sits under `DS_HAS_STROKES`, and the text arm under
  `DASHSCENE_CLASS_TEXT`. Fails: there is no such function.
- Extend `the_varyings_carry_the_instance_row_flat` with `row0` and `row1`.
- `sdf_hlsl_is_generated.rs` requires
  `colour = _DsStrokes[row * DS_STROKE_WORDS];` and
  `float4 params = _DsStrokes[row * DS_STROKE_WORDS + 1u];`, which this task
  removes. Replace them with the same order in two steps: the new function
  writes the first row from stroke word 0 and the second from word 1, and
  `DsShade`'s stroke arm takes its colour from the first and passes `.x` and
  `.y` of the second to `stroke_coverage`. Fails: neither step exists. Its
  mutations: swap the two words in the function; swap the two rows in the arm.
- `paint_heap_binding.rs` requires `_DsPaints[(uint)_DsGlobals.y + row]` and
  `(uint)_DsGlobals.z + row * DS_GRADIENT_WORDS`. It is not edited: the new
  function names its parameter `row`, so both expressions move unchanged. The
  stroke needles cannot be kept that way, because they name the variables that
  receive the rows.
- In `DashsceneEditorCompat.cs`, replace Task 3's `_DsInstances` check: the
  fragment section's `_Ds*` storage buffers are exactly `_DsClipBoxes` with
  `DS_HAS_CLIPS`, and none without. Fails, naming the tables that are still
  read. Task 2's precision check stays.

Then add the function, outside any procedural block, and change the operands in
`DsShade` and `DsGradientColour`. Change no expression.

Mutations: swap the two gradient rows; use the solid base for the gradient; name
a second row for a solid in the source; call the function from `DsShade`'s
procedural branch.

Verified by: `just test`; `just unity-editor` prints `unity-editor: OK`. Compare
the fragment text with the previous commit's, and record every difference that
is not an operand's name. For the overlay with both `DS_HAS_*` keywords, which
`surfaces` draws with, write to `<step1>/surfaces-text.md` how the solid, stroke
and gradient colours reach the output before and after, and at which precision,
in the shipped text too. This is done before Task 6: the probe's difference on
`surfaces` enters with these rows.

Commit: `perf(unity): read the paint, stroke and glyph rows in the vertex stage`

### Task 5: The editor gates and the Mac's pictures — editor

Files: none, unless a gate finds a defect.

1. Run `just unity-render`, `just unity-conformance`, then
   `just unity-demo 6000.3.23f1 compare`. Each passes, or fails exactly as it
   did at the base.
2. Compare each painter picture and render-gate frame with `<step1>/base/`,
   exactly, per channel. Expected: equal. For any difference, name the node and
   the expression, and show the cause. The control is that two base runs were
   byte-identical. Metal does not show issue #1509, so this shows only that
   nothing else moved, not the defect or its removal.
3. Run `just build`.

If a difference has no explanation, stop and report. There is no commit unless a
defect was found, and then a failing test comes first.

### Task 6: The measurement player and the phone session — editor, then phone

Files: none in the product. Everything is under `<step1>/`.

**Build, before the phone is touched.** In a scratch worktree at the branch's
head:

- Apply the documents only:
  `git apply --include='goldens/dsb/*' --include=justfile <probe>/patches/p1504-probe-on-7bdb1bfd.patch`.
  This stages S1, RR1, G1 and A6. Do not apply its shader or C# parts.
- Write a second patch, `<step1>/patches/arms.patch`. It adds the base's
  `DashsceneInstance.hlsl` under another file name, a `multi_compile_local`
  keyword per arm, `-arm <name>` read at launch, and a log line with the arm and
  the keywords read back from the drawn materials. It sets
  `PlayerSettings.strictShaderVariantMatching`. An unknown arm stops the player.

| arm           | shader                                     | read for       |
| ------------- | ------------------------------------------ | -------------- |
| `before`      | the base's, as shipped                     | cost, pictures |
| `float`       | the base's, with Task 2's two declarations | cost, pictures |
| `after-float` | the branch's: this change complete         | cost, pictures |

Compile the arms' GLES text and check that `before` declares `_DsInstances` in
the fragment stage and `after-float` does not, and that only `before` has a
`mediump` value. Record the APK's sha256.

Write `<step1>/edges.py` from `<step1>/crosscheck/q.py` and `p.py`. It takes a
picture, reads the ten edges that the spec's section 8 lists, compares every
sample along each edge with the geometry, prints the largest difference per
edge, and exits 1 where one is above 0.015. Its control, before the phone
session: it exits 1 on `<probe>/shots/layout-a.png`, with eight edges above the
limit, and 0 on `layout-b.png`.

Compute the limit for `typography` that the spec's section 8 gives: `P` is the
largest `TextAtlas.PixelRange` the player logs for the scene, so `arms.patch`
adds that log line. Write `P` and the limit down before the pictures are
compared.

**Phone, one session.** Install once with
`just unity-demo-android 6000.3.23f1 install`. Check the installed APK's hash
before each launch.

1. **Pictures**, at rest and rotated: every document and scene, under the three
   arms and the Canvas. Search the player's log for `robustBufferAccess` and
   record what it says. If it says nothing, the spec's "unverified" stays.
2. **Cost**: run
   `measure/android/unity-frame-cost.sh com.driftsys.dashscene.showcase <dir>`
   with `DS_DISPLAY=rotate`, `DS_SWEEPS=1`, `DS_DWELL=25` and
   `DS_UNITY_ARGS="-renderer painter -arm before -pulse 0"`; then the same with
   `-arm float`, with `-arm after-float`, with `-renderer canvas` and with
   `-renderer none`. One round visits all five. Take two rounds, the second in
   reverse order. Then take two rounds of `before`, `after-float` and the Canvas
   with `-pulse 0.5`.
3. Refuse a reading unless its log names the arm, the renderer, the document and
   2340x1080, and holds three windows after the first.
4. Restore the phone: physical size, `user_rotation` 0, the player stopped.

**Analysis**, in `<step1>/RESULTS.md`, with means and bands as D1 defines them:

- Cost, `before` against `after-float`: lower by more than the band on S1 and on
  G1. Give the probe's variant C beside each: 0.74 and 1.75 ms above the floor.
  A difference from it above the band is reported.
- Cost, `before` against `float`: if `float` is higher by more than the band on
  any document or scene, the first line of `RESULTS.md` and of the report says
  so.
- Expected on the scenes at rest: near 6.18, 2.86 and 3.63 ms, above the Canvas.
  Label every scene row interim.
- Pictures: judged by the spec's section 8, pair by pair. `edges.py` exits 1 on
  `before` and 0 on `float` and `after-float`.
- Issue #1509: if `float` passes `edges.py`, the cause is confirmed on the
  phone. If its `layout` edges equal those of `before`, the cause is refuted for
  the Vulkan binary.
- `surfaces`: the probe's difference lies almost all in x 1620 to 1980, y 480 to
  720. Name the node, and explain or bound every differing pixel with
  `surfaces-text.md`, the 44 that were not +1 in blue included.
- `typography`: the largest difference per channel inside the glyph quads,
  beside the limit computed before the session.

If S1 or G1 is not lower by more than the band, an edge is above 0.015, or a
picture difference stays unexplained or above its limit, stop and report.

### Task 7: File the camera-size defect

Files: none. **The three showcase scenes are not affected**: `FrameCamera` sizes
the camera from `_builtHeight` for a scene, and uses `_documentSize` for a
document only.

Search for a duplicate, then run `gh issue create` with the label `debt`, the
milestone of story #1504, and this text:

    debt: under -renderer, the Canvas baseline draws documents at scene 0's camera size

    `DashsceneShowcase.Awake` runs first and shows entry 0, a showcase scene,
    which sets the camera's orthographic size for that scene.
    `DashsceneCanvasBaseline.Awake` then saves the camera's size and position as
    the ones for documents (`_documentSize`, `_documentCameraPosition`). So a
    player launched with `-renderer` draws every document at scene 0's framing.
    On a Pixel 5 at 2340x1080 that is a size of 540, one pixel per document
    unit from the top left; the player logged
    `document camera size 540 at (1170, -540)`.

    Effect: documents authored to fill the drawable covered 49 % of it in the
    GPU diagnosis of 2026-12-23 and in the probe for story #1504. Their rates
    use the area measured on the screenshots, so they stand. The three showcase
    scenes are not affected: `FrameCamera` sizes the camera from the scene.

    Done when: a document has the same framing with and without `-renderer`,
    and a check fails if the baseline saves the size after a scene has set it.

    Refs #1504, #1444.

Verified by: `gh issue view` on the new number shows the title, the label and
the milestone.

### Task 8: Records, archive and ledger

Files: those the spec lists under "Records this change makes false or
incomplete" that are not yet correct, `docs/wip/README.md`, and
`docs/archive/2026-12-24-painter-fragment-reads/`.

1. Update each listed record in place.
   - `unity-csharp-host.md`: the tables the vertex stage reads, up to four on
     the ordered path; the wider GLES limit; the interpolants and the limit they
     were checked against; the cause of issue #1509 and the two declarations;
     the new gate and what it cannot see. The project-gates skill gets the same
     step.
   - `unity-painter-gpu-cost.md`: what the probe settled, and what is still
     inference. Name the cause of the 49 % coverage and the issue of Task 7.
   - `android-toolchain.md`: Task 6's readings, marked interim, with the build,
     the procedure and the dump paths.
   - The criterion record: one paragraph in "Results against D1" that points to
     the interim reading and says that the GPU clause is still not met.
   - `docs/roadmap.md` and the package's `CHANGELOG.md`: one entry each.
2. Grep `docs/` and `unity/` for `_DsInstances`, `DsLoad`, `TEXTURE2D`,
   `per fragment` and `fragment stage`, and correct any other sentence the
   change made false.
3. Archive the spec and this plan; the probe's `RESULTS.md`, `patches/`,
   `shader/`, `shader-b/`, `raw/`, tables, scripts and cited screenshots; and
   `<step1>`'s `RESULTS.md`, `issue-1509.md`, `surfaces-text.md`, `edges.py`,
   `mac-edges.py`, `precision-search.py`, `crosscheck/`, `gles/`, `patches/`,
   raw logs, `logs/task-2-red.log` and cited pictures. Leave out the APKs and
   the other build logs. Replace local paths as `docs/archive/README.md` states.
   Add a `README.md` that says what each part is, and point the records at the
   archive.
4. In the same commit as the two moves, return `docs/wip/README.md` to ten files
   and remove their two rows.
5. After the pull request is open, comment on issues #1504, #1509 and #1492 with
   what was read, found and widened.

Verified by: `git ls-files docs/wip/ | grep -v README.md | wc -l` prints 10;
`git grep -n /Users/ -- docs/archive/2026-12-24-painter-fragment-reads` prints
nothing; `just lint` and `just build` pass. The report lists each sentence
changed and the grep behind it.

Commit:
`docs(docs): record the painter's vertex-stage reads and archive the probe`
