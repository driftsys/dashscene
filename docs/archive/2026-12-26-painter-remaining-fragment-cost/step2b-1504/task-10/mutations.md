# Mutations of step 2b, on 15daf8ad

Part 1 was run by Task 10 in a scratch worktree of the commit. Each has a diff and a log per gate in
`task-10/mutations/<name>.diff` and `<name>-<gate>.log`. `cargo` is `cargo test -p package-gate`, `ffi`
is `just unity-ffi`, `editor` is `just unity-editor`, `render` is `just unity-render`.

## Part 1: run again or for the first time

| mutation | gate | result | first message |
| --- | --- | --- | --- |
| t2-cut-ignores-width | ffi | red | at an edge width below the least one, the frame is cut by material key alone: at an edge width of 0 a run does not name General: (-1, Solid, OneBox, 0, 1), (-1, Linear, OneBox, 1, 1), (-1, Stroke, OneBox, 2, 1), (0, General, OneBo |
| t2-cut-ignores-width | render | red | the clip-hard frame has [1, 3, 3, 1, 1, 1, 1, 1, 8, 2] ordered runs, and the fixture cut as None has [3, 0, 0, 0, 0, 0, 0, 0, 0, 3]: general, solid, square, linear, radial, angular, diamond, stroke, then with the code for one clip |
| t2-cut-tests-le-zero | ffi | red | at an edge width below the least one, the frame is cut by material key alone: at an edge width of NaN a run does not name General: (-1, Solid, OneBox, 0, 1), (-1, Linear, OneBox, 1, 1), (-1, Stroke, OneBox, 2, 1), (0, General, One |
| t2-cut-tests-not-above-zero | ffi | red | at an edge width below the least one, the frame is cut by material key alone: at an edge width of 5E-06 a run does not name General: (-1, Solid, OneBox, 0, 1), (-1, Linear, OneBox, 1, 1), (-1, Stroke, OneBox, 2, 1), (0, General, O |
| t2-test-in-every-program | cargo | red | test an_edge_width_of_zero_or_less_is_a_hard_edge_on_the_ordered_path ... FAILED |
| t2-test-in-every-program | editor | red | (FAILED with 15 problem) Text.shader pass 0 GLES3x with DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX: the fragment stage names _DsGlobals. This program needs no test of the edge width: the cut gives the nodes of a frame of zero or less to the general program, and a  |
| t2-general-loses-test | cargo | red | test an_edge_width_of_zero_or_less_is_a_hard_edge_on_the_ordered_path ... FAILED |
| t2-general-loses-test | editor | red | (FAILED with 2 problem) UnlitOverlay.shader pass 0 GLES3x with DASHSCENE_PROCEDURAL: the fragment stage does not name _DsGlobals. The general program and the clip loop answer an edge width of zero or less there. |
| t2-general-loses-test | render | red | clip-hard: a pixel 0.312 document units inside the edge of the solid reads (0.812, 0.000, 0.188), not (1.000, 0.000, 0.000). An edge width of zero is a hard edge, and this one is a ramp: the frame was not cut to the general progra |
| t2-check-reads-vertex | cargo | red | test the_editor_gate_reads_the_compiled_gles_text ... FAILED |
| t2-check-reads-vertex | editor | red | (FAILED with 18 problem) Text.shader pass 0 GLES3x with DASHSCENE_PROCEDURAL: the fragment stage names _DsGlobals. This program needs no test of the edge width: the cut gives the nodes of a frame of zero or less to the general program, and a glyph has no edge  |
| t2-no-such-pixel | cargo | red | test the_render_gate_reads_a_pixel_just_inside_three_hard_edges ... FAILED |
| t2-no-such-pixel | render | red | clip-hard: the first pixel centre inside the edge of the solid at x = 100.0 lies 0.312 document units from it, not less than 0.300, so no pixel tells a hard edge from a ramp. The fixture and the camera no longer agree. |
| t3-text-kind-with-one-box-alone | cargo | red | test a_kind_keyword_makes_the_kind_a_constant_on_the_ordered_path_alone ... FAILED |
| t3-text-kind-with-one-box-alone | editor | red | (FAILED with 4 problem) Text.shader pass 0 GLES3x with DASHSCENE_PROCEDURAL: the program reads [_DsPaints], which only another kind of paint needs. |
| t3-no-glyph-textures-row | cargo | red | test the_editor_gate_reads_the_compiled_gles_text ... FAILED |
| t3-no-glyph-foreign-row | cargo | red | test the_editor_gate_reads_the_compiled_gles_text ... FAILED |
| t4-three-radii | ffi | red | a solid whose four corner radii are zero draws with the square program: a radius of 4 in place 3 gives Square, not Solid |
| t4-no-radius-above-zero | ffi | red | a solid whose four corner radii are zero draws with the square program: a radius of -1 in place 0 gives Square, not Solid |
| t4-nan-is-square | ffi | red | a solid whose four corner radii are zero draws with the square program: a radius of NaN in place 0 gives Square, not Solid |
| t4-radii-of-a-glyph | ffi | red | a solid whose four corner radii are zero draws with the square program: a glyph with no atlas and four zero words gives Square, not Solid |
| t4-radii-of-instance-0 | ffi | red | the square program is chosen from the instance's own radii, and a run ends where it changes: rounded, two square, rounded and a glyph: got (Solid, 0, 5) |
| t4-kept-with-the-packed-row | ffi | red | a radius that leaves zero and comes back changes the program in the same cut: a radius of 0, 4 and 0 gives Square, Square, Square |
| t4-exchange-the-two-distance-calls | cargo | red | test the_ordered_fragment_stage_only_evaluates ... FAILED |
| t4-exchange-the-two-distance-calls | render | red | clip: rounded probe, outside a corner: the point reads (1.000, 1.000, 0.000), not (0.149, 0.149, 0.180). The node drew outside the arc of its rounded corner, as the square program draws it. |
| t4-pragma-without-square | cargo | red | test the_overlay_shader_alone_declares_one_program_per_kind ... FAILED |
| t4-pragma-without-square | editor | red | (FAILED with 5 problem) UnlitOverlay.shader declares DASHSCENE_PROCEDURAL and no variant compiled with DASHSCENE_PROCEDURAL + DS_ONLY_SQUARE, so that keyword set is checked by nothing here. |
| t4-solid-with-square-material | cargo | red | test the_ordered_pass_issues_one_draw_per_material_run_in_run_order ... FAILED |
| t4-solid-with-square-material | render | red | 1 ordered run(s) of the UnlitOverlay frame name a material that does not carry the keywords of the run's program and clip state. |
| t4-kind-without-square | cargo | red | test a_kind_keyword_makes_the_kind_a_constant_on_the_ordered_path_alone ... FAILED |
| t4-kind-without-square | editor | red | (FAILED with 6 problem) UnlitOverlay.shader pass 0 GLES3x with DASHSCENE_PROCEDURAL + DS_ONLY_SQUARE: one path of the vertex stage loads 2 table row(s), not 1. A row of a kind the instance does not have can be past the end of its table. |
| t4-paints-foreign-to-square | cargo | red | test the_editor_gate_reads_the_compiled_gles_text ... FAILED |
| t4-paints-foreign-to-square | editor | red | (FAILED with 3 problem) UnlitOverlay.shader pass 0 GLES3x with DASHSCENE_PROCEDURAL + DS_ONLY_SQUARE: the program reads [_DsPaints], which only another kind of paint needs. |
| t4-fixture-radius-0 | cargo | red | test the_clip_fixture_is_what_its_source_compiles_to ... FAILED |
| t5-radial-takes-diamond | ffi | red | each gradient type draws with its own program, and an unknown one with the general program: Radial gives Diamond |
| t5-radial-takes-diamond | render | red | the Radial gradient at instance 26 reads (0.553, 0.275, 0.573) on the UnlitOverlay frame, and the document's tables give (0.817, 0.294, 0.480). The material that draws this kind drew nothing here, or drew it from the wrong table o |
| t5-row-zero | ffi | red | the gradient type is read from the instance's own row, past the solid colours: gradients of rows 1, 1, 2, 0, 0 and 2: got Diamond |
| t5-ignore-the-base | ffi | red | the gradient type is read from the instance's own row, past the solid colours: gradients of rows 1, 1, 2, 0, 0 and 2: got General |
| t5-unknown-is-linear | ffi | red | each gradient type draws with its own program, and an unknown one with the general program: a type of 4 gives Linear, not General; a type of -1 gives Linear, not General; a type of 0.5 gives Linear, not General; a type of NaN give |
| t5-radial-arm-calls-diamond | cargo | red | test the_ordered_fragment_stage_only_evaluates ... FAILED |
| t5-radial-arm-calls-diamond | render | red | the Radial gradient at instance 26 reads (0.553, 0.275, 0.573) on the UnlitOverlay frame, and the document's tables give (0.817, 0.294, 0.480). The material that draws this kind drew nothing here, or drew it from the wrong table o |
| t5-angular-arm-calls-linear | cargo | red | test the_ordered_fragment_stage_only_evaluates ... FAILED |
| t5-angular-arm-calls-linear | render | red | the Angular gradient at instance 27 reads (0.949, 0.569, 0.329) on the UnlitOverlay frame, and the document's tables give (0.965, 0.656, 0.288). The material that draws this kind drew nothing here, or drew it from the wrong table  |
| t5-one-gradient-without-diamond | cargo | red | test a_kind_keyword_makes_the_kind_a_constant_on_the_ordered_path_alone ... FAILED |
| t5-one-gradient-without-diamond | editor | red | (FAILED with 4 problem) UnlitOverlay.shader pass 0 GLES3x with DASHSCENE_PROCEDURAL + DS_ONLY_DIAMOND: the fragment stage names _DsGlobals. This program needs no test of the edge width: the cut gives the nodes of a frame of zero or less to the general program, |
| t5-pragma-without-diamond | cargo | red | test the_overlay_shader_alone_declares_one_program_per_kind ... FAILED |
| t5-pragma-without-diamond | editor | red | (FAILED with 5 problem) UnlitOverlay.shader declares DASHSCENE_PROCEDURAL and no variant compiled with DASHSCENE_PROCEDURAL + DS_ONLY_DIAMOND, so that keyword set is checked by nothing here. |
| t5-wrong-ramp-position | cargo | red | test each_gradient_point_of_the_overlay_frame_tells_the_four_types_apart ... FAILED |
| t5-probe-moved | cargo | red | test each_gradient_point_of_the_overlay_frame_tells_the_four_types_apart ... FAILED |
| t5-fixture-diamond-is-radial | cargo | red | test the_clip_fixture_keeps_its_boxes_and_colours ... FAILED |
| t5-22-class-materials | cargo | green | PASSED |
| t5-22-class-materials | render | red | 0 of 23 materials do not carry the keywords of their own program and clip state for this document, and an overlay painter with no atlas has 22 materials. DS_HAS_STROKES belongs on the two general ones alone, DS_HAS_CLIPS on the ei |
| t6-drop-test-against-key-runs | ffi | red | a frame whose cut by material key has as many runs keeps its programs above the bound: 33 rows of a solid and a label: got 66 run(s) (-1, General, Loop, 0, 1), (0, General, Loop, 1, 1), (-1, General, Loop, 2, 1), (0, General, Loop |
| t6-drop-test-against-most | ffi | red | the ordered runs are cut at every change of kind, and each names its program: runs by kind: got (-1, 0, 9), (0, 9, 1), (-1, 10, 1), expected (-1, 0, 2), (-1, 2, 1), (-1, 3, 1), (-1, 4, 1), (-1, 5, 1), (-1, 6, 2), (-1, 8, 1), (0, 9 |
| t6-no-merge-at-the-rejection | ffi | red | a frame whose cut by material key has as many runs keeps its programs above the bound: the same with one clip state more: got 67 run(s) (-1, Solid, None, 0, 1), (0, General, None, 1, 1), (-1, Solid, None, 2, 1), (0, General, None, |
| t6-join-across-not-ordered | ffi | red | a glyph with no text material draws with the solid program, an unknown kind with the general one: a lit painter's glyph runs: got General |
| t6-count-key-runs-one-high | ffi | red | a frame whose cut by material key has as many runs keeps its programs above the bound: the same with one clip state more: got 67 run(s) (-1, Solid, None, 0, 1), (0, General, None, 1, 1), (-1, Solid, None, 2, 1), (0, General, None, |
| t6-new-list-in-the-merge | ffi | red | a second cut of a frame allocates nothing, whichever cut it takes: the cut with merged solids: the second cut allocated 1360 bytes |
| t6-square-not-merged | ffi | red | past the bound, square solids join the rounded ones before the kinds are given up: 65 alternating square and rounded solids: got 1 run(s) (-1, General, Loop, 0, 65), expected 1: (-1, Solid, None, 0, 65) |
| t6-general-ignored | ffi | red | a lit painter's node ends a glyph run in every cut: the same, by material key: got 2 run(s) (0, General, None, 0, 1), (0, General, None, 2, 1), expected 2: (0, General, Loop, 0, 1), (0, General, Loop, 2, 1) |
| t6-no-clear | ffi | red | the ordered runs follow instance order and are cut at every material change: overlay runs: got (99, 99, 99), (-1, 0, 2), (0, 2, 2), (1, 4, 2), (-1, 6, 2), expected (-1, 0, 2), (0, 2, 2), (1, 4, 2), (-1, 6, 2) |
| t6-clip-kept-in-the-key-cut | ffi | red | a frame whose cut by material key has as many runs keeps its programs above the bound: the same with one clip state more: got 67 run(s) (-1, General, None, 0, 1), (0, General, None, 1, 1), (-1, General, None, 2, 1), (0, General, N |
| t6-painter-starts-general | cargo | red | test the_ordered_pass_issues_one_draw_per_material_run_in_run_order ... FAILED |
| t6-painter-names-most | cargo | red | test the_ordered_pass_issues_one_draw_per_material_run_in_run_order ... FAILED |
| t6-gate-does-not-set-general | cargo | green | PASSED |
| t6-gate-does-not-set-general | render | red | the clip-general frame has [1, 3, 3, 1, 1, 1, 1, 1, 8, 2] ordered runs, and the fixture cut as General has [3, 0, 0, 0, 0, 0, 0, 0, 0, 3]: general, solid, square, linear, radial, angular, diamond, stroke, then with the code for on |
| t6-default-bound-70 | ffi | red | a frame whose cut by material key has as many runs keeps its programs above the bound: the same with one clip state more: got 67 run(s) (-1, Solid, None, 0, 1), (0, General, None, 1, 1), (-1, Solid, None, 2, 1), (0, General, None, |
| t8-full-quad-strokes-no-effect | cargo | red | test a_forced_cut_is_compiled_for_the_render_gate_alone ... FAILED |
| t8-full-quad-strokes-no-effect | render | red | the stroke-full frame has [0, 0, 2, 0, 0, 0, 0, 4, 1, 1] ordered runs, and the fixture cut as FullQuadStrokes has [4, 0, 2, 0, 0, 0, 0, 0, 0, 2]: general, solid, square, linear, radial, angular, diamond, stroke, then with the code |
| t8-full-quad-keeps-one-box | cargo | red | test a_forced_cut_is_compiled_for_the_render_gate_alone ... FAILED |
| t8-full-quad-keeps-one-box | render | red | 1 ordered run(s) of the stroke-full frame name a material that does not carry the keywords of the run's program and clip state. |
| t8-same-picture-in-the-call | cargo | red | test the_render_gate_compares_the_stroke_program_with_the_general_one ... FAILED |
| t8-same-picture-in-the-call | render | red | stroke-loop against stroke-loop: the two are the same capture, or the stroke program drew 4 run(s) of the first and 4 of the second, not some and none. So they do not compare the two programs. |
| t8-same-picture-in-the-body | cargo | red | test the_render_gate_compares_the_stroke_program_with_the_general_one ... FAILED |
| t8-same-picture-in-the-body | render | red | stroke-loop against stroke-full: the two are the same capture, or the stroke program drew 4 run(s) of the first and 0 of the second, not some and none. So they do not compare the two programs. |
| t8-ink-at-width-0 | cargo | red | test the_varyings_carry_what_the_vertex_stage_computes ... FAILED |
| t8-ink-at-width-0 | render | red | stroke: the stroke of width 0, instance 134, has ink on 499 of 2990 pixels, not on none, or the undrawn frame is black on 0 of them. |
| t9-stroke-6-vertices | cargo | green | PASSED |
| t9-stroke-6-vertices | ffi | red | a stroke is drawn with the 24 vertices of its ring, and every other program draws a quad: Stroke draws 6 vertices per instance, not 24 |
| t9-stroke-6-vertices | render | red | the stroke at instance 30 reads (0.929, 0.929, 0.929) on the UnlitOverlay frame, and the document's tables give (0.850, 0.250, 0.350). The material that draws this kind drew nothing here, or drew it from the wrong table or with th |
| t9-solid-24-vertices | cargo | green | PASSED |
| t9-solid-24-vertices | ffi | red | a stroke is drawn with the 24 vertices of its ring, and every other program draws a quad: Solid draws 24 vertices per instance, not 6 |
| t9-solid-24-vertices | render | red | the clip frame has 24 vertices per instance over its 1 stroke run(s) and 120 over its 11 other(s), not 24 and 6 for each. |
| t9-run-is-given-6 | cargo | red | test the_ordered_pass_issues_one_draw_per_material_run_in_run_order ... FAILED |
| t9-readback-states-24 | cargo | red | test the_run_readback_compares_each_run_and_no_frame_calls_it ... FAILED |
| t9-gate-wants-6 | cargo | red | test the_render_gate_compares_the_stroke_program_with_the_general_one ... FAILED |
| t9-gate-wants-6 | render | red | the clip frame has 24 vertices per instance over its 1 stroke run(s) and 66 over its 11 other(s), not 6 and 6 for each. |
| t9-band-not-divided-by-the-width | cargo | red | test an_edge_width_of_zero_or_less_is_a_hard_edge_on_the_ordered_path ... FAILED |
| t6-draw-not-ordered | ffi | red | a glyph with no text material draws with the solid program, an unknown kind with the general one: a lit painter's glyph runs: got General, General, General, General |
| t8-stroke-moved-a-quarter-pixel | render | red | stroke-loop against stroke-full: 40726 pixel(s) differ by more than 1 level of 255, the largest by 91. The stroke program misses a pixel of a stroke, draws one twice, or shades one differently. |
| t8-stroke-drawn-twice | render | red | stroke-loop against stroke-full: 52044 pixel(s) differ by more than 1 level of 255, the largest by 65. The stroke program misses a pixel of a stroke, draws one twice, or shades one differently. |
| t8-probe-points-moved | render | red | stroke: stroke instance 5 reads (0.000, 0.000, 0.000) in its band at (29.6, 61.5), not white, or the undrawn frame is white there: (0.149, 0.149, 0.180). |
| t5-recorded-bound-18 | ffi | red | the most runs of a frame cut by kind is the recorded 64: MostOrderedRuns is 18, not the recorded 64 |
| t5-probe-point-not-from-the-table | cargo | red | test the_render_gate_judges_the_kinds_the_runs_and_the_class_materials ... FAILED |
| t5-probe-at-the-origin | cargo | red | test each_gradient_point_of_the_overlay_frame_tells_the_four_types_apart ... FAILED |

66 mutations; not detected by any gate: none.

Also run: `lost-cases` of Task 8 on `render` (`lost-cases-summary.txt`), and the 24 text mutations of
Task 8 on cargo, all detected (`task8-text.log`).

## Part 2: not run again, because no later task changed their code

Evidence is in `logs/`, beside `task-10/`.

| task | mutation | gate | result | evidence |
| --- | --- | --- | --- | --- |
| 2 | an empty text, or two, in `ScalarsSamples` | `procedural_variant.rs` | "has no text in which the vertex stage alone reads the scalars" and two more messages | task-2-report.md, fix round 1; red log task-2-fix1-red.log |
| 7 | leave out the radius | `a_stroke_covers_nothing_inside_its_hole`, probe table | 4589 of 52250 samples; 32 values | task-7-mut-no-radius.log |
| 7 | leave out the band | the same two | 12685 of 43250; 20 values | task-7-mut-no-band.log |
| 7 | smallest radius | the same two | 1248 of 49925; 32 values | task-7-mut-smallest.log |
| 7 | ignore the fourth radius | the same two | 1 of 34375; 8 values | task-7-mut-omit-w.log |
| 7 | no max with 0 on the band | probe table alone | 10 values | task-7-mut-nomax-band.log |
| 7 | margin doubled | probe table alone | 40 values | task-7-mut-too-small-hole.log |
| 7 | the kernel calls `stroke_band_coverage` | `just unity-conformance` | "stroke_hole_inset probe 0: got 1, want 4.5" | task-7-mut-kernel.log |
| 7 | `Sdf.hlsl` edited by hand | `the_committed_hlsl_is_what_the_wgsl_compiles_to` | red | task-7-mut-hlsl.log |
| 9 | gap at a mitre | `unity-render`; `fragment_reads` | 23 pixels over 1 level, largest 255 | task-9-mut-gap-*.log |
| 9 | overlap at a mitre | `unity-render` | 144 over, largest 65 | task-9-mut-overlap-render.log |
| 9 | hole without the edge-width margin | `unity-render`; `fragment_reads` | 2930 over, largest 127 | task-9-mut-no-margin-*.log |
| 9 | hole not stopped at the centre | `unity-render`; `fragment_reads` | 21 over, largest 99 | task-9-mut-not-stopped-*.log |
| 9 | one trapezoid left out | `unity-render`; `fragment_reads` | 25425 over, and band probes | task-9-mut-left-out-*.log |
| 9 | hole without the radii | `unity-render` | 292 over, largest 255 | task-9-mut-no-radius-render.log |
| 9 | hole not clamped to the piece | `unity-render` | 1006 over, largest 95 | task-9-mut-not-clamped-render.log |
| 9 | hole without the band | `unity-render` | overlay stroke probe | task-9-mut-no-band-render.log |
| 9 | the pass draws a literal 6 | `single_instance_commands`; `unity-render` | overlay stroke probes | task-9-mut-literal-six-*.log |
| 9 | raw radii given to the hole | `fragment_reads` ALONE; `unity-render` is green | 3380 pixels, 1 level | task-9-mut-raw-radii-*.log |
| 9 | the hole never opens | `fragment_reads` ALONE; `unity-render` is green | 1358 pixels, 1 level | task-9-mut-never-opens-*.log |
| 9 | the stroke rows loaded a second time | `unity-editor` | "loads 3 table row(s), not 2" | task-9-mut-rows-twice-editor.log |

21 rows.

## Replaced, and not run in its old form

Task 4 wrote 11 overlay materials into the render gate ("has 11 materials", logs/task-4-mut-gate-materials-11-1.log).
Task 5 changed that constant to 23. `t5-22-class-materials` in part 1 is the same mutation on the constant of today.

## Each row of the task reports, and where it is

| report | mutations | part 1 | part 2 or elsewhere |
| --- | --- | --- | --- |
| task-2 | 7, and the sample texts of fix round 1 | 7 | the sample texts, one row in part 2 |
| task-3 | 3 | 3 | |
| task-4 | 13 | 12 | 1 replaced, above |
| task-5 | 14, and the bound of 18 of fix round 1 | 15 rows: 13 names for the 14 (`t5-radial-takes-diamond` is two of them), the bound, and `t5-probe-moved`, which is new | |
| task-6 | 14, and the default of 70 of fix round 1 | 15 | |
| task-7 | 8 | | 8 in part 2 |
| task-8 | 9 on the render gate, 24 on the text | 8 | `lost-cases` and the 24, named under part 1 |
| task-9 | 13 | 1, and 5 new ones | 12 in part 2 |

## The tree after the mutations

The mutations ran in scratch worktrees of 15daf8ad, now removed. `git status --short` was empty in them after the last
mutation, and is empty in the branch's worktree. In the branch's worktree, after the last Unity mutation:

- `just test`: exit 0, 2610 tests run: 2610 passed, 12 skipped (`logs/after-just-test.log`)
- `just unity-ffi`: exit 0, 124 checks passed, then 130 checks passed (`logs/after-unity-ffi.log`)

In the scratch worktree, without a mutation: `just unity-render` and `just unity-editor` exit 0
(`mutations/M0-after-render.log`, `mutations/M0-after-editor.log`). The exit codes and times are in `after.txt`.
Three cargo or ffi mutations ran after those runs and were reverted: `t5-recorded-bound-18`,
`t5-probe-point-not-from-the-table` and `t5-probe-at-the-origin`.
