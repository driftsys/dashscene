#!/usr/bin/env python3
"""Writes task-10/mutations.md from summary.txt. usage: task10-mutations-md.py <out directory>"""
import re, sys
O = sys.argv[1]; T = f'{O}/task-10'
ALREADY = [
 ('2', 'an empty text, or two, in `ScalarsSamples`', '`procedural_variant.rs`', '"has no text in which the vertex stage alone reads the scalars" and two more messages', 'task-2-report.md, fix round 1; red log task-2-fix1-red.log'),
 ('7', 'leave out the radius', '`a_stroke_covers_nothing_inside_its_hole`, probe table', '4589 of 52250 samples; 32 values', 'task-7-mut-no-radius.log'),
 ('7', 'leave out the band', 'the same two', '12685 of 43250; 20 values', 'task-7-mut-no-band.log'),
 ('7', 'smallest radius', 'the same two', '1248 of 49925; 32 values', 'task-7-mut-smallest.log'),
 ('7', 'ignore the fourth radius', 'the same two', '1 of 34375; 8 values', 'task-7-mut-omit-w.log'),
 ('7', 'no max with 0 on the band', 'probe table alone', '10 values', 'task-7-mut-nomax-band.log'),
 ('7', 'margin doubled', 'probe table alone', '40 values', 'task-7-mut-too-small-hole.log'),
 ('7', 'the kernel calls `stroke_band_coverage`', '`just unity-conformance`', '"stroke_hole_inset probe 0: got 1, want 4.5"', 'task-7-mut-kernel.log'),
 ('7', '`Sdf.hlsl` edited by hand', '`the_committed_hlsl_is_what_the_wgsl_compiles_to`', 'red', 'task-7-mut-hlsl.log'),
 ('9', 'gap at a mitre', '`unity-render`; `fragment_reads`', '23 pixels over 1 level, largest 255', 'task-9-mut-gap-*.log'),
 ('9', 'overlap at a mitre', '`unity-render`', '144 over, largest 65', 'task-9-mut-overlap-render.log'),
 ('9', 'hole without the edge-width margin', '`unity-render`; `fragment_reads`', '2930 over, largest 127', 'task-9-mut-no-margin-*.log'),
 ('9', 'hole not stopped at the centre', '`unity-render`; `fragment_reads`', '21 over, largest 99', 'task-9-mut-not-stopped-*.log'),
 ('9', 'one trapezoid left out', '`unity-render`; `fragment_reads`', '25425 over, and band probes', 'task-9-mut-left-out-*.log'),
 ('9', 'hole without the radii', '`unity-render`', '292 over, largest 255', 'task-9-mut-no-radius-render.log'),
 ('9', 'hole not clamped to the piece', '`unity-render`', '1006 over, largest 95', 'task-9-mut-not-clamped-render.log'),
 ('9', 'hole without the band', '`unity-render`', 'overlay stroke probe', 'task-9-mut-no-band-render.log'),
 ('9', 'the pass draws a literal 6', '`single_instance_commands`; `unity-render`', 'overlay stroke probes', 'task-9-mut-literal-six-*.log'),
 ('9', 'raw radii given to the hole', '`fragment_reads` ALONE; `unity-render` is green', '3380 pixels, 1 level', 'task-9-mut-raw-radii-*.log'),
 ('9', 'the hole never opens', '`fragment_reads` ALONE; `unity-render` is green', '1358 pixels, 1 level', 'task-9-mut-never-opens-*.log'),
 ('9', 'the stroke rows loaded a second time', '`unity-editor`', '"loads 3 table row(s), not 2"', 'task-9-mut-rows-twice-editor.log'),
]
esc = lambda s: s.replace('|', '\\|').replace('`', "'")
blocks = re.split(r'^== ', open(f'{T}/mutations/summary.txt').read(), flags=re.M)[1:]
rows, survived = {}, []
for b in blocks:
    head, *lines = b.splitlines(); name, gate, rc, secs, _ = [x.strip() for x in head.split(' | ')]
    lines = [x.strip() for x in lines]
    if gate == 'editor':
        log = open(f'{T}/mutations/{name}-editor.log', errors='replace').read()
        after = log[log.rfind('[DllImport]'):].splitlines()[1:]
        count = re.search(r'FAILED with \d+ problem', log)
        lines = [f'({count.group(0)}) ' + re.sub(r'.*Resources/Dashscene/', '', x) for x in after if x.startswith('[unity-editor]') and 'FAILED with' not in x] if count else lines
        rows.setdefault(name, []).append((gate, rc, lines[0][:260] if lines else '?')); continue
    pick = [x for x in lines if re.search(r'FAILURE|FAIL  |^\[unity-editor\] Packages|\.\.\. FAILED', x)] or lines[:1]
    rows.setdefault(name, []).append((gate, rc, re.sub(r'^(unity-render: FAILURE: |FAIL  |\[unity-editor\] Packages/com.driftsys.dashscene/Runtime/Resources/Dashscene/)', '', pick[0])[:230] if rc != 'rc=0' and pick else 'PASSED'))
out = ['# Mutations of step 2b, on 15daf8ad', '', 'Part 1 was run by Task 10 in a scratch worktree of the commit. Each has a diff and a log per gate in',
 '`task-10/mutations/<name>.diff` and `<name>-<gate>.log`. `cargo` is `cargo test -p package-gate`, `ffi`', 'is `just unity-ffi`, `editor` is `just unity-editor`, `render` is `just unity-render`.', '',
 '## Part 1: run again or for the first time', '', '| mutation | gate | result | first message |', '| --- | --- | --- | --- |']
for name, rs in rows.items():
    for g, rc, msg in rs: out.append(f'| {name} | {g} | {"red" if rc != "rc=0" else "green"} | {esc(msg)} |')
    if all(rc == 'rc=0' for _, rc, _ in rs): survived.append(name)
out += ['', f'{len(rows)} mutations; not detected by any gate: {", ".join(survived) or "none"}.', '',
 'Also run: `lost-cases` of Task 8 on `render` (`lost-cases-summary.txt`), and the 24 text mutations of', 'Task 8 on cargo, all detected (`task8-text.log`).', '',
 '## Part 2: not run again, because no later task changed their code', '', 'Evidence is in `logs/`, beside `task-10/`.', '', '| task | mutation | gate | result | evidence |', '| --- | --- | --- | --- | --- |']
out += [f'| {" | ".join(r)} |' for r in ALREADY]
out += ['', f'{len(ALREADY)} rows.', '',
 '## Replaced, and not run in its old form', '',
 'Task 4 wrote 11 overlay materials into the render gate ("has 11 materials", logs/task-4-mut-gate-materials-11-1.log).',
 'Task 5 changed that constant to 23. `t5-22-class-materials` in part 1 is the same mutation on the constant of today.', '',
 '## Each row of the task reports, and where it is', '',
 '| report | mutations | part 1 | part 2 or elsewhere |', '| --- | --- | --- | --- |',
 '| task-2 | 7, and the sample texts of fix round 1 | 7 | the sample texts, one row in part 2 |',
 '| task-3 | 3 | 3 | |',
 '| task-4 | 13 | 12 | 1 replaced, above |',
 '| task-5 | 14, and the bound of 18 of fix round 1 | 15 rows: 13 names for the 14 (`t5-radial-takes-diamond` is two of them), the bound, and `t5-probe-moved`, which is new | |',
 '| task-6 | 14, and the default of 70 of fix round 1 | 15 | |',
 '| task-7 | 8 | | 8 in part 2 |',
 '| task-8 | 9 on the render gate, 24 on the text | 8 | `lost-cases` and the 24, named under part 1 |',
 '| task-9 | 13 | 1, and 5 new ones | 12 in part 2 |', '',
 '## The tree after the mutations', '',
 'The mutations ran in scratch worktrees of 15daf8ad, now removed. `git status --short` was empty in them after the last',
 'mutation, and is empty in the branch\'s worktree. In the branch\'s worktree, after the last Unity mutation:', '',
 '- `just test`: exit 0, 2610 tests run: 2610 passed, 12 skipped (`logs/after-just-test.log`)',
 '- `just unity-ffi`: exit 0, 124 checks passed, then 130 checks passed (`logs/after-unity-ffi.log`)', '',
 'In the scratch worktree, without a mutation: `just unity-render` and `just unity-editor` exit 0',
 '(`mutations/M0-after-render.log`, `mutations/M0-after-editor.log`). The exit codes and times are in `after.txt`.',
 'Three cargo or ffi mutations ran after those runs and were reverted: `t5-recorded-bound-18`,',
 '`t5-probe-point-not-from-the-table` and `t5-probe-at-the-origin`.']
open(f'{T}/mutations.md', 'w').write('\n'.join(out)+'\n'); print(len(rows), 'survived', survived)
