# Mutations of the checks of step 2a (Tasks 2 to 6)

Paths are relative to `step2a-1504/`; `task-N-report.md` is in the plan directory of the worktree.
A check that several mutations fail has one row. Names of ffi-check checks are shortened, and some logs hold
the name a check had before Task 6b renamed it.

## Recorded by Tasks 2 to 6: 61 rows

| check | mutation | gate that failed | message | evidence |
| --- | --- | --- | --- | --- |
| layer 2 table: `the_shader_matches_the_committed_probe_table` | `stroke_band` limits exchanged (and 11 more in the file) | just test (layer2_conformance) | 68 of 2732 value(s) differ; stroke_band probe 3 gave 0, the table says -0.5 | task2/mutations.txt |
| layer 2 table, `gradient_angular_snapped_from_local` | no snap; wrong sign; tolerances exchanged; no tolerance test | just test (layer2_conformance) | probe 1: gave 0.99685, table 0 | task-3-report.md, Fix round 1 |
| `the_per_pixel_stroke_part_agrees_with_stroke_coverage` | the two arguments exchanged | just test (layer2_conformance) | differ at 184 of 729 input(s) | task2b/mutations.txt |
| `the_committed_hlsl_is_what_the_wgsl_compiles_to` (new functions) | hand edit of `coverage_ramp` in Sdf.hlsl | just test (package-gate) | first difference at line 77 | task2/mutations.txt |
| HLSL conformance, new kernels | `ProbeGradientRadialFromLocal` calls the diamond function | just unity-conformance | 5 of 2732 differ; probe 4 got 0.75, want 0.559 | task2/unity-conformance-mutated-kernel.log |
| `the_ordered_macro_follows_the_procedural_keyword` | `DS_ORDERED` always 0 | package-gate | does not define `DS_ORDERED` from `DASHSCENE_PROCEDURAL` alone | task3-logs/mutations.txt |
| `the_varyings_carry_what_the_vertex_stage_computes` | one `nointerpolation` dropped (and 6 more) | package-gate | does not declare exactly the two interpolated and the four flat values | task3-logs/mutations.txt |
| `the_ordered_fragment_stage_only_evaluates` | `clamp_radii` called in `DsShadeOrdered` | package-gate | calls `clamp_radii` other than 0 time(s) | task3-logs/mutations.txt |
| `an_edge_width_of_zero_or_less_is_a_hard_edge_on_the_ordered_path` | ramp guard removed | package-gate | does not give the ramps the distance whose coverage is that of a zero edge width | task3-logs/mutations.txt |
| `both_paths_map_a_glyph_with_the_same_two_functions` | the map drops the half texel | package-gate | assertion `left == right` failed | task3-logs/mutations.txt |
| `the_heap_row_widths_agree_across_the_three_places_that_state_them` | stroke width and alignment exchanged in `DsVertex` | package-gate | does not take the stroke's colour from the first row and its width and alignment from the second | task3-logs/mutations.txt |
| `the_angular_tolerance_is_a_fraction_of_a_pixel_in_the_handle_frame` | `/ 64.0` to `/ 6400.0`; `max` removed | package-gate | the scan failed (message not recorded) | task-3-report.md, Fix round 1 |
| `both_paths_read_a_gradient_with_the_same_two_functions` | `float2(t, v)` to `float2(v, t)`; primary from `frame.xy` | package-gate | the scan failed (message not recorded) | task-3-report.md, Fix round 1 |
| `the_overlay_shader_alone_declares_one_program_per_kind` | a name dropped from the pragma | package-gate | test failed by name | task4/mutations.txt |
| `the_blended_shaders_declare_the_procedural_variant_and_the_lit_shaders_do_not` | a name dropped from the pragma | package-gate | test failed by name | task4/mutations.txt |
| `a_kind_keyword_makes_the_kind_a_constant_on_the_ordered_path_alone` | the stroke arms need `DS_HAS_STROKES` | package-gate | test failed by name | task4/mutations.txt |
| `the_editor_gate_reads_the_compiled_gles_text` | the enumeration leaves out the stroke programs | package-gate | test failed by name | task4/mutations.txt |
| `the_editor_gate_counts_the_rows_a_pixel_loads` | the kind words join the power set of `KindSets` | package-gate | test failed by name | task4/mutations.txt |
| `the_editor_gate_compiles_the_procedural_variant` | `RequiredOnlySets` absent (seen before the code) | package-gate | test failed by name | task4b/swap.txt |
| editor gate: rows per program | `DsVertex` takes the variable kind | just unity-editor | one path of the vertex stage loads 2 table row(s), not 1 | task4/mutations-2.txt |
| editor gate: tables of another kind | `DsFixedRows` with a variable kind | just unity-editor | the program reads [_DsPaints], which only another kind of paint needs | task4/mutations.txt |
| editor gate: textures sampled | the gradient arm tests `input.paint.x` | just unity-editor | samples [_DsGradientStrip] and not [] | task4/mutations.txt |
| editor gate: texture sample | the texture parser returns nothing | just unity-editor | the texture check does not read its fixed sample | task4/mutations.txt |
| editor gate: `ForeignBuffers` sample | `_DsGlyphs` is not refused | just unity-editor | finds [_DsStrokes] in its fixed sample, not [_DsGlyphs, _DsStrokes] | task4/mutations.txt |
| editor gate: number of GLES keyword sets | the enumeration leaves out the stroke programs | just unity-editor | read under 8 keyword set(s), not 10 | task4/mutations.txt |
| editor gate: `RequiredOnlySets` | the loop leaves out the stroke sets | just unity-editor | no variant compiled with DASHSCENE_PROCEDURAL + DS_ONLY_STROKE | task4b/mutation-loop-omits-stroke.log |
| editor gate: kind programs compile on each API | undefined identifier outside GLES | just unity-editor | 6 problems, Metal both stages and Vulkan vertex | logs/task-4b-red.log |
| editor gate: fragment stage reads no clip box in a one-box program | its fragment stage reads `_DsClipBoxes` | just unity-editor | declares the storage buffers [_DsClipBoxes] and not [] | task6b-mutation-fragread/unity-editor.log |
| editor gate: interpolant locations | a tenth location | just unity-editor | passes values in 10 interpolant locations, more than 9 | task6b-mutation-tenth/unity-editor.log |
| ffi-check: the ordered runs are cut at every change of kind | `CutRuns` ignores the kind | just unity-ffi | 3 checks failed, this one first | task-5-report.md |
| ffi-check: past the most runs, the frame is cut by material alone | `>=` for `>`; the fallback keeps the kind | just unity-ffi | 64 runs were cut into 1 | task-5-report.md |
| ffi-check: eighteen runs of alternating kinds | `MostOrderedRuns = 10` | just unity-ffi | this check alone failed | logs/task-5b-red-bound10.log |
| ffi-check: KeywordsFor (program keywords) | values of `OnlySolid` and `OnlyGradient` exchanged | just unity-ffi | OnlySolid is not DS_ONLY_SOLID | task4b/swap.txt |
| ffi-check: an instance that a clip box may cut | edge off the inset, each side; count 2 takes one box | just unity-ffi | an instance inside the first of two boxes and cut by the second has the clip state OneBox, not Loop | logs/task-6a-mutations-ffi.log, logs/task-6b-mutations-fast.log |
| ffi-check: an instance that lies inside every clip box | radius needed on both axes | just unity-ffi | a quad at the left edge, below the rounded corner's square takes the clip loop | logs/task-6a-mutations-ffi.log |
| ffi-check: a NaN in any input of the clip test | NaN form of the right side, edge, rotation, corners, bottom | just unity-ffi | a NaN in word 2 of the clip box is drawn without the clip loop | logs/task-6a-mutations-ffi.log, -ffi-2.log |
| ffi-check: the ordered runs are cut where the clip state changes | the cut ignores one box against loop | just unity-ffi | runs by clip state: got ..., expected ... | logs/task-6b-mutations-fast.log |
| ffi-check: past the most runs, the clip state of the document | the fallback ignores the document | just unity-ffi | past the bound: got (-1, None, 0, 65) | logs/task-6a-mutations-ffi.log |
| ffi-check: the same frame cut again with a larger edge width | no edge in the growth | just unity-ffi | at a width of 1.5: (-1, None, 0, 1) | logs/task-6a-mutations-ffi.log |
| ffi-check: an overlay painter has a class material per program and clip state | clip state exchanged in each index function | just unity-ffi | class material 1 is not the one of General and None | logs/task-6a-mutations-ffi-2.log |
| ffi-check: squares of all four rounded corners | each half of the corner test removed | just unity-ffi | a quad in the top right corner square is drawn without the clip loop | logs/task-6ab-mutations.log |
| ffi-check: edge width not above zero | `edge >= 0` | just unity-ffi | with an edge width of 0 is drawn without the clip loop | logs/task-6ab-mutations.log |
| ffi-check: edge width small against its coordinates | factor 2^-24; pivot left out | just unity-ffi | an edge width exactly on the limit: None, expected Loop | logs/task-6ac-mutations.log |
| ffi-check: a glyph whose text node turns about a distant pivot | pivot left out | just unity-ffi | got (0, None, 1, 2), expected (0, Loop, 1, 1) | logs/task-6ac-mutations.log |
| ffi-check: the general program takes the loop | the general program takes one box | just unity-ffi | an unknown kind, a solid and a glyph: got (-1, OneBox, 1, 1) | logs/task-6b-mutations-fast.log |
| `no_material_is_made_after_the_constructor_or_set_atlases` | a material made in `Draw` | package-gate | test failed by name | task-5-report.md |
| `the_ordered_pass_issues_one_draw_per_material_run_in_run_order` | every run takes the general material | package-gate | test failed by name | task-5-report.md |
| `the_heap_buffers_are_freed_after_the_materials_that_name_them` | a kind material not destroyed | package-gate | test failed by name | task-5-report.md |
| `draw_binds_the_heap_on_every_material_the_painter_registered` | one one-box material left out of `BindHeap` | package-gate | test failed by name | logs/task-6b-mutations-fast.log |
| `the_blended_shaders_alone_declare_the_one_box_clip_state`, `every_class_that_reaches_an_arm_declares_the_keyword_that_removes_it` | the name dropped from each pragma | package-gate | tests failed by name | logs/task-6b-mutations-fast.log |
| render gate: stroke probes | stroke material left out of `BindHeap` | just unity-render | the stroke at instance 30 reads (0.929, 0.929, 0.929) | logs/task-5b-red-stroke.log |
| render gate: gradient probe | gradient material left out of `BindHeap` | just unity-render | the gradient at instance 25 reads (0.149, 0.149, 0.180) | logs/task-5b-red-gradient.log |
| render gate: one probe per stroke row | two stroke points dropped | just unity-render | 1 of the 3 row(s) of the document's stroke table have a probe | logs/task-6a-two-strokes-dropped.log |
| render gate: class material keywords | one-box and loop solid materials exchanged | just unity-render | 2 of 11 materials do not carry the keywords | task6b-mutation-swap/unity-render.log |
| render gate: all material keywords (order phase) | text materials always have the loop | just unity-render | 2 of 12 materials do not carry the keywords | logs/task-6a-text-document.log |
| render gate: material of each overlay run | lookup exchanged | just unity-render | 6 ordered run(s) name a material that does not carry the keywords | logs/task-6a-swap-lookup.log |
| render gate: a run of one kind exists; clip states differ | `MostOrderedRuns` = 0; every instance None | just unity-render | no ordered run has the program of one kind of paint; 0 of 9 ordered run(s) have the clip loop | task6b-bound0/, logs/task-6a-none.log |
| render gate: run counts of the clip frame | every one-box instance takes the loop | just unity-render | 6 ordered run(s), 0 with the code for one clip box and 5 with the clip loop | task6b-loop/ |
| render gate: clip probes, kept | the one-box program reads box 0 | just unity-render | gradient probe, kept: the point reads (0.149, 0.149, 0.180) | task6b-mutation-index0/unity-render.log |
| render gate: clip probes, cut | the one-box program returns coverage 1 | just unity-render | solid probe, cut: the point reads (1.000, 0.000, 0.000) | task6b-mutation-cover1/unity-render.log |
| render gate: clip loop, both boxes | only the last box; only the first box | just unity-render | nested outer box probe, cut: the point reads (0.000, 1.000, 1.000); the inner box probe likewise | logs/task-6b-fix1-mutations.log |

## Missing, run in Task 7: 39 rows

Definitions: `task7/mutate.py`. Each file was restored from its saved bytes and `git status` was empty after each one.

| check | mutation | gate that failed | message | evidence |
| --- | --- | --- | --- | --- |
| `a_branch_ends_at_its_own_directive` | the helper ignores a nested `#if` | package-gate | failed at fragment_reads.rs:180 | task7/mut/fast.log |
| `every_function_is_named_with_the_stage_that_runs_it` | a function `DsUnnamed` added to the HLSL | package-gate | failed at fragment_reads.rs:216, this test alone | task7/mut/fast.log |
| `the_vertex_stage_reads_no_more_buffers_than_vulkan_guarantees` | `DsVertex` reads `_DsClipBoxes` itself | package-gate | `DsClipBoxAt` must read `_DsClipBoxes` and no other function may | task7/mut/fast.log |
| `one_function_reads_a_clip_box_for_the_loop_and_for_the_one_box_program` | corners read from the bounds row | package-gate | failed at fragment_reads.rs:640, this test alone | task7/mut/fast.log |
| `the_fragment_stage_changes_no_value_that_crosses` | `DsShadeOrdered` writes `input.paint.y` | package-gate | failed at fragment_reads.rs:852 | task7/mut/fast.log |
| `one_function_reads_the_fixed_rows` | `DsShadeOrdered` reads `_DsPaints` | package-gate | `DsFixedRows` must read `_DsPaints` and no other function may | task7/mut/fast.log |
| `each_arm_asks_for_its_own_kinds_rows` | the stroke arm asks with a variable kind | package-gate | the rows of a kind are not read in that kind's arm | task7/mut/fast.log |
| `each_kind_reads_its_own_rows` | both stroke rows read from word 0 | package-gate | failed at fragment_reads.rs:961 | task7/mut/fast.log |
| `the_fragment_stage_reads_only_what_crosses` | `DsShadeOrdered` reads `_DsShade.x` | package-gate | failed at fragment_reads.rs:1012 | task7/mut/fast.log |
| `keywords_for_is_a_pure_static_outside_the_engine_half` | `using UnityEngine`; `ApplyKindSet` skips material 0 | package-gate | `ApplyKindSet` does not contain `for (var i = 0; ...` | task7/mut/fast.log |
| `the_keyword_readback_covers_every_material_and_the_kind_keywords` | the readback compares the wrong clip keyword | package-gate | a keyword of one of the groups is not compared | task7/mut/fast.log |
| `the_run_readback_compares_each_run_and_no_frame_calls_it` | the readback ignores the clip state; `Draw` calls it | package-gate | `OrderedRunAgreement` does not contain ...; failed at kind_set_keywords.rs:578 | task7/mut/fast.log |
| `the_render_gate_judges_the_kinds_the_runs_and_the_class_materials` | the call of `JudgeOverlayRuns` removed | package-gate | `void Judge(` does not contain `JudgeOverlayRuns();` | task7/mut/fast.log |
| `the_recipe_stages_the_fixture_and_both_faces` | the copy of clip.dsb removed from the recipe | package-gate | failed at order_gate_claims.rs:223, this test alone | task7/mut/fast.log |
| `the_ordered_materials_and_only_those_take_the_procedural_variant` | the constructor sets no clip state | package-gate | failed at ordered_draw_path.rs:692, this test alone | task7/mut/fast.log |
| `the_glyph_rows_are_bound_on_the_text_materials_alone` | the glyph rows bound on a class material | package-gate | failed at paint_heap_binding.rs:467, this test alone | task7/mut/fast.log |
| `every_function_the_wgsl_declares_survives_into_the_hlsl` | `coverage_ramp(` renamed everywhere in Sdf.hlsl | package-gate | failed at sdf_hlsl_is_generated.rs:107 | task7/mut/fast2.log |
| `the_order_fixture_is_what_its_source_compiles_to` | a width in order.json changed | package-gate | failed at order_fixture.rs:67 | task7/mut/fast.log |
| `the_clip_fixture_is_what_its_source_compiles_to`, `the_clip_fixture_keeps_its_boxes_and_colours` | the height of `nested` changed in clip.json | package-gate | failed at order_fixture.rs:67 and :244 | task7/mut/fast.log |
| `the_editor_gate_compiles_the_procedural_variant` | the one-box sets are not compiled | package-gate | does not contain `var onlys = DeclaredKeywords(...` | task7/mut/fast.log |
| nine new `the_recorded_*` tests | 0.5 added to one recorded value of each new function | layer2_conformance | all nine failed; 9 of 2750 value(s) differ | task7/mut/fast.log |
| ffi-check: a glyph with no text material, an unknown kind | stray glyph takes the general program; unknown kind takes the solid one | just unity-ffi | a stray glyph between two solids: got Solid, General, Solid; an unknown kind between two solids: got Solid | task7/mut/fast.log |
| ffi-check: an atlas exactly at the material count | `<=` for `<` | just unity-ffi | resolves to an index past the array | task7/mut/fast.log |
| ffi-check: a lit painter's node never takes a text material | the path guard removed | just unity-ffi | a lit painter's node with atlas 0 resolves to a material on the ordered path | task7/mut/fast.log |
| ffi-check: a lit painter's glyph runs are cut around its nodes | a stray lit glyph is drawn | just unity-ffi | got (0, 0, 1), (-1, 1, 1), expected (0, 0, 1) | task7/mut/fast.log |
| ffi-check: class material per program and clip state (three-state form) | the general lookup gives none for one box | just unity-ffi | the general program's material for one box is not the one with the loop | task7/mut/fast.log |
| ffi-check: KeywordsFor (one-box keyword) | the one-box keyword is not named | just unity-ffi | General with the code for one clip box takes [] from 0 | task7/mut/fast.log |
| editor gate: the vertex stage reads the clip boxes in a one-box program | the one-box vertex code reads no box | just unity-editor | the vertex stage declares [...]. It reads _DsClipBoxes with DS_ONE_CLIP_BOX (4 programs) | task7/mut/unity.log |
| editor gate: location sample | the location parser finds nothing | just unity-editor | it counts 0 location(s), not 4 | task7/mut/unity.log |
| editor gate: one-box `RequiredOnlySets` and `RequiredGlyphSets` | the one-box sets are not compiled | just unity-editor | no variant compiled with DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX (8 problems) | task7/mut/unity.log |
| render gate: number of class materials | the readback skips a class material | just unity-render | 0 of 10 materials ... has 11 materials | task7/mut/unity.log |
| render gate: number of materials in the order phase | the readback skips a text material | just unity-render | compared 16 material(s), not 17 | task7/mut/unity.log |
| render gate: material of each clip-frame run | one-box runs draw with the loop material | just unity-render | 4 ordered run(s) of the clip frame name a material that does not carry the keywords | task7/mut/unity.log |
| render gate: the clip fixture loads | clip.dsb is not staged | just unity-render | clip.dsb could not be loaded and given a painter | task7/mut/unity.log |
| render gate: every clip node is found | the search for `nested` uses another position | just unity-render | nested -1, and -1 is a node its packing does not have | task7/mut/unity.log |
| render gate: kind probe refusals | the control is read from the drawn frame; no gradient probe is made | just unity-render | the undrawn frame already has the colour of the stroke; no point of a linear gradient | task7/mut/unity.log |
| render gate: clip probe refusals | the control is read from the drawn frame; one probe states two boxes | just unity-render | the undrawn frame already has the expected colour; names 1 clip box(es), not 2 | task7/mut/unity.log |
| HLSL conformance: `stroke_band` (two values) and the snapped angular kernel | the kernel returns x for y; the snap is not called | just unity-conformance | 14 of 2750 value(s) differ; stroke_band probe 3[1]: got -0.5, want 0 | task7/mut/unity.log |
| HLSL conformance: pinned counts | a table with one `stroke_band` row less, passed as an argument | just unity-conformance | stroke_band carries 8 probe(s) and this harness pins 9 | task7/mut/C-one-row-less.out |

## Mutations that no check fails, recorded by earlier tasks

| mutation | why it is accepted | evidence |
| --- | --- | --- |
| the angular lift (`+ 1.0`) removed | the results differ only next to the seam, where Metal and wgpu differ too; ruled in the ledger | task2/mutations.txt |
| NaN form of the left and top side | another comparison selects the loop | logs/task-6a-mutations-ffi.log, -ffi-2.log |
| a NaN edge width allowed at the first test | a later comparison selects the loop | logs/task-6ab-mutations.log |
| `edge > 0` dropped; the quad left out of `largest` | the relative comparison and the inside test imply them | logs/task-6ac-mutations.log |
| `<=` for `<` in the snap at exact equality | ruled in the ledger, Task 3 re-review | progress.md |
