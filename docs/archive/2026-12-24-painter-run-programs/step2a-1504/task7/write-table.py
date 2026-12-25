import pathlib, recorded
T = pathlib.Path(__file__).parent; O = T.parent
P = pathlib.Path('<worktrees>/v021-fragment-cost-2/.superpowers/sdd/2026-12-24-painter-run-programs-plan')
F, U = 'task7/mut/fast.log', 'task7/mut/unity.log'
pg, ff, ed, re_, co = 'package-gate', 'just unity-ffi', 'just unity-editor', 'just unity-render', 'just unity-conformance'
new = [
('`a_branch_ends_at_its_own_directive`','the helper ignores a nested `#if`',pg,'failed at fragment_reads.rs:180',F),
('`every_function_is_named_with_the_stage_that_runs_it`','a function `DsUnnamed` added to the HLSL',pg,'failed at fragment_reads.rs:216, this test alone',F),
('`the_vertex_stage_reads_no_more_buffers_than_vulkan_guarantees`','`DsVertex` reads `_DsClipBoxes` itself',pg,'`DsClipBoxAt` must read `_DsClipBoxes` and no other function may',F),
('`one_function_reads_a_clip_box_for_the_loop_and_for_the_one_box_program`','corners read from the bounds row',pg,'failed at fragment_reads.rs:640, this test alone',F),
('`the_fragment_stage_changes_no_value_that_crosses`','`DsShadeOrdered` writes `input.paint.y`',pg,'failed at fragment_reads.rs:852',F),
('`one_function_reads_the_fixed_rows`','`DsShadeOrdered` reads `_DsPaints`',pg,'`DsFixedRows` must read `_DsPaints` and no other function may',F),
('`each_arm_asks_for_its_own_kinds_rows`','the stroke arm asks with a variable kind',pg,'the rows of a kind are not read in that kind\'s arm',F),
('`each_kind_reads_its_own_rows`','both stroke rows read from word 0',pg,'failed at fragment_reads.rs:961',F),
('`the_fragment_stage_reads_only_what_crosses`','`DsShadeOrdered` reads `_DsShade.x`',pg,'failed at fragment_reads.rs:1012',F),
('`keywords_for_is_a_pure_static_outside_the_engine_half`','`using UnityEngine`; `ApplyKindSet` skips material 0',pg,'`ApplyKindSet` does not contain `for (var i = 0; ...`',F),
('`the_keyword_readback_covers_every_material_and_the_kind_keywords`','the readback compares the wrong clip keyword',pg,'a keyword of one of the groups is not compared',F),
('`the_run_readback_compares_each_run_and_no_frame_calls_it`','the readback ignores the clip state; `Draw` calls it',pg,'`OrderedRunAgreement` does not contain ...; failed at kind_set_keywords.rs:578',F),
('`the_render_gate_judges_the_kinds_the_runs_and_the_class_materials`','the call of `JudgeOverlayRuns` removed',pg,'`void Judge(` does not contain `JudgeOverlayRuns();`',F),
('`the_recipe_stages_the_fixture_and_both_faces`','the copy of clip.dsb removed from the recipe',pg,'failed at order_gate_claims.rs:223, this test alone',F),
('`the_ordered_materials_and_only_those_take_the_procedural_variant`','the constructor sets no clip state',pg,'failed at ordered_draw_path.rs:692, this test alone',F),
('`the_glyph_rows_are_bound_on_the_text_materials_alone`','the glyph rows bound on a class material',pg,'failed at paint_heap_binding.rs:467, this test alone',F),
('`every_function_the_wgsl_declares_survives_into_the_hlsl`','`coverage_ramp(` renamed everywhere in Sdf.hlsl',pg,'failed at sdf_hlsl_is_generated.rs:107','task7/mut/fast2.log'),
('`the_order_fixture_is_what_its_source_compiles_to`','a width in order.json changed',pg,'failed at order_fixture.rs:67',F),
('`the_clip_fixture_is_what_its_source_compiles_to`, `the_clip_fixture_keeps_its_boxes_and_colours`','the height of `nested` changed in clip.json',pg,'failed at order_fixture.rs:67 and :244',F),
('`the_editor_gate_compiles_the_procedural_variant`','the one-box sets are not compiled',pg,'does not contain `var onlys = DeclaredKeywords(...`',F),
('nine new `the_recorded_*` tests','0.5 added to one recorded value of each new function','layer2_conformance','all nine failed; 9 of 2750 value(s) differ',F),
('ffi-check: a glyph with no text material, an unknown kind','stray glyph takes the general program; unknown kind takes the solid one',ff,'a stray glyph between two solids: got Solid, General, Solid; an unknown kind between two solids: got Solid',F),
('ffi-check: an atlas exactly at the material count','`<=` for `<`',ff,'resolves to an index past the array',F),
('ffi-check: a lit painter\'s node never takes a text material','the path guard removed',ff,'a lit painter\'s node with atlas 0 resolves to a material on the ordered path',F),
('ffi-check: a lit painter\'s glyph runs are cut around its nodes','a stray lit glyph is drawn',ff,'got (0, 0, 1), (-1, 1, 1), expected (0, 0, 1)',F),
('ffi-check: class material per program and clip state (three-state form)','the general lookup gives none for one box',ff,'the general program\'s material for one box is not the one with the loop',F),
('ffi-check: KeywordsFor (one-box keyword)','the one-box keyword is not named',ff,'General with the code for one clip box takes [] from 0',F),
('editor gate: the vertex stage reads the clip boxes in a one-box program','the one-box vertex code reads no box',ed,'the vertex stage declares [...]. It reads _DsClipBoxes with DS_ONE_CLIP_BOX (4 programs)',U),
('editor gate: location sample','the location parser finds nothing',ed,'it counts 0 location(s), not 4',U),
('editor gate: one-box `RequiredOnlySets` and `RequiredGlyphSets`','the one-box sets are not compiled',ed,'no variant compiled with DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX (8 problems)',U),
('render gate: number of class materials','the readback skips a class material',re_,'0 of 10 materials ... has 11 materials',U),
('render gate: number of materials in the order phase','the readback skips a text material',re_,'compared 16 material(s), not 17',U),
('render gate: material of each clip-frame run','one-box runs draw with the loop material',re_,'4 ordered run(s) of the clip frame name a material that does not carry the keywords',U),
('render gate: the clip fixture loads','clip.dsb is not staged',re_,'clip.dsb could not be loaded and given a painter',U),
('render gate: every clip node is found','the search for `nested` uses another position',re_,'nested -1, and -1 is a node its packing does not have',U),
('render gate: kind probe refusals','the control is read from the drawn frame; no gradient probe is made',re_,'the undrawn frame already has the colour of the stroke; no point of a linear gradient',U),
('render gate: clip probe refusals','the control is read from the drawn frame; one probe states two boxes',re_,'the undrawn frame already has the expected colour; names 1 clip box(es), not 2',U),
('HLSL conformance: `stroke_band` (two values) and the snapped angular kernel','the kernel returns x for y; the snap is not called',co,'14 of 2750 value(s) differ; stroke_band probe 3[1]: got -0.5, want 0',U),
('HLSL conformance: pinned counts','a table with one `stroke_band` row less, passed as an argument',co,'stroke_band carries 8 probe(s) and this harness pins 9','task7/mut/C-one-row-less.out'),
]
for *_, e in recorded.rows + new:
    for x in e.split(', '):
        if x.startswith(('task-', )):
            assert (P/x.split(',')[0]).exists(), x
        elif x.startswith(('task', 'logs/')): assert (O/x).exists(), x
esc = lambda s: s.replace('|', '\\|')
def tab(rows): return '| check | mutation | gate that failed | message | evidence |\n| --- | --- | --- | --- | --- |\n' + ''.join('| ' + ' | '.join(map(esc, r)) + ' |\n' for r in rows)
(T/'mutations.md').write_text(f'''# Mutations of the checks of step 2a (Tasks 2 to 6)

Paths are relative to `step2a-1504/`; `task-N-report.md` is in the plan directory of the worktree.
A check that several mutations fail has one row. Names of ffi-check checks are shortened, and some logs hold
the name a check had before Task 6b renamed it.

## Recorded by Tasks 2 to 6: {len(recorded.rows)} rows

{tab(recorded.rows)}
## Missing, run in Task 7: {len(new)} rows

Definitions: `task7/mutate.py`. Each file was restored from its saved bytes and `git status` was empty after each one.

{tab(new)}
## Mutations that no check fails, recorded by earlier tasks

| mutation | why it is accepted | evidence |
| --- | --- | --- |
| the angular lift (`+ 1.0`) removed | the results differ only next to the seam, where Metal and wgpu differ too; ruled in the ledger | task2/mutations.txt |
| NaN form of the left and top side | another comparison selects the loop | logs/task-6a-mutations-ffi.log, -ffi-2.log |
| a NaN edge width allowed at the first test | a later comparison selects the loop | logs/task-6ab-mutations.log |
| `edge > 0` dropped; the quad left out of `largest` | the relative comparison and the inside test imply them | logs/task-6ac-mutations.log |
| `<=` for `<` in the snap at exact equality | ruled in the ledger, Task 3 re-review | progress.md |
''')
print(len(recorded.rows), len(new))
