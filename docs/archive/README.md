# archive

Raw specs and plans from `docs/wip/`, kept verbatim once their content has
been gardened into `docs/specification/`, `docs/design/`, `docs/decisions/`,
or `docs/technotes/`. Never deleted — this is the historical record of what
was actually planned, for comparison against what was actually built.

See the `sdd-working-memory-lifecycle` rule and the `sdd-gardening` skill.

## Local paths are replaced by `<worktrees>/` everywhere here

This is the one systematic edit made to the files in this directory. Every
absolute path into a developer's home directory has been replaced by
`<worktrees>/`, so a `git worktree add` line reads `<worktrees>/wt-lane-h-gpu`
rather than naming one machine. Nineteen files were affected when the edit was
made, on 2026-08-17, three of them predating v0.20. Files archived later follow
the same rule, except in the eight directories named further down.

It is a departure from verbatim, recorded here because that is the contract.
The substitution is mechanical.

Other placeholders exist, each where one name would have hidden a difference.
`2026-09-05-unity-painter-beside-a-faithful-canvas-plan.md` names
two directories in one command, so its primary checkout reads
`<primary-checkout>` and only its worktree directory reads `<worktrees>/`. In
`2026-12-23-v021-canvas-comparison/`, `2026-12-24-painter-fragment-reads/`,
`2026-12-24-painter-run-programs/`,
`2026-12-26-painter-remaining-fragment-cost/`,
`2026-12-27-canvas-comparison-retake/`,
`2026-12-28-canvas-comparison-corrected/`,
`2026-12-29-settled-frame-measurement/` and `2026-12-29-canvas-text-change/`, a
path into the Android SDK reads
`<android-sdk>/`, and in the second, third and fourth a path into a session's
temporary directory reads `<scratch>/`. In the last five the phone's serial
number reads `<device-serial>`. In
`2026-12-29-canvas-text-change/`, `<lanes>/` is the directory outside the
repository that held the session, and so in
`2026-12-30-painter-memory-and-load-time-session/`.

**A second departure, 2026-08-18.** One sentence in
`2026-08-15-v020-wave2-lane-G-android-ffi.md` read `does not obviously fix #960`,
where a closing keyword directly governs an issue number that is still **open**.
A pull-request body quoting that sentence closes #960 — which is not
hypothetical: #885 was closed exactly that way, from a body quoting a record. The
sentence now reads `is not obviously the answer to #960`; its meaning is
unchanged and nothing else in the file was touched. The v0.20 phase-end revision
made the change and `docs/decisions/slices-are-planned-against-their-inflow.md`
records the sweep that found it.

**No file tracked in this repository should name a developer's home directory.
Some do.** None did when this section was written, on 2026-08-17. Since then,
build and attach logs archived as captured carry such paths, in
`2026-08-17-v021-android-device-measurements/` and
`2026-08-29-v021-device-phase2/`, and so does `.bootstrap.log` at the root of the
repository. They are left as they are. The check is one command:

```sh
git grep -nE '/Users/|/home/[a-z]' -- . ':!.github/workflows/ci.yml'
```

Outside those, what it should find is the CI runner's own path and nothing else:
`/home/runner/` quoted inside `2026-07-12-atlas-pipeline-plan.md`, matching the
copy in `ci.yml` that the exclusion skips — plus the pattern itself, in this
section and in the checks that `2026-12-24-painter-fragment-reads-plan.md`,
`2026-12-24-painter-run-programs-plan.md` and
`2026-12-26-painter-remaining-fragment-cost-plan.md` state. Anything beyond those is a
developer's machine leaking into a public repository, where it is noise to every
other reader.

**Nothing enforces this**; it is prose. The three pre-v0.20 files that carried
such a path got there because nobody was checking, and prose will not stop the
fourth.

## The v0.20 lane prompts did not come from `docs/wip/`

Most of this directory came from `docs/wip/`, as the opening paragraph says —
though not all of it: a handful were written straight into `docs/archive/`,
among them `2026-07-14-scope-decisions.md` and
`2026-08-13-text-across-the-c-abi.md`. The `2026-08-15-v020-wave2-*` and
`2026-08-16-v020-wave3-*` files are a third case again. v0.20 ran as parallel lanes rather than under one driver prompt,
and those lane prompts were written and kept **outside this repository** while
the slice ran — so nothing was ever held in `docs/wip/` to archive, and epic
#951's "this slice's driver prompt archived" had no in-tree artifact to name.

They are archived here anyway, for the reason this directory exists: they are
what was actually planned, against which what was actually built can be
compared. They are also the only record of how the slice was organised — the
territory rules that kept concurrent lanes out of each other's files, the
ordering constraints between them, and the post-merge check that most of them
carry, added after a merge silently reverted another lane's files twice.

**The set is partial and its shape is uneven.** Wave 2 archives four lanes
(D, E, F, G; lane G has three successive prompts). Lanes A to C ran earlier in
the slice and no prompt for them was kept. Wave 3's `phase-0-doc-link-gate` is
not a lane at all — it is the serialised gate that had to land before the wave
started, and it says so.

Read them as working memory, not as records. Several state facts that were true
when written and were corrected within the day. **Where one disagrees with
`AGENTS.md` or with a record under `docs/decisions/`, those are right** — that
matters most for the merge procedure, which every prompt here states in the
order that was current when it was written and which `AGENTS.md` has since
reversed. Prompts predating v0.20 carry the same instruction — how many depends
on how loosely you read "rebase then squash", which is why no count is given
here.

## A reference here may name a file that has since been renamed

These documents are verbatim, so a path they name is the path that existed when
they were written. `docs/technotes/` was renamed in 2026-08 — six notes lost a
date prefix from their filenames and three lost a process word — and the
references in this directory were deliberately **not** rewritten to match.

Rewriting them would make the archive read as though it had always named the
current file, which is the one thing this directory exists not to do. If a
reference does not resolve, the file was renamed; `git log --follow` on the
current name finds it.
