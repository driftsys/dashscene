# Plan — the `gpuFrameTime` instrument

    status    ARCHIVED 2026-12-23 — plan, executed, for
              docs/archive/2026-12-23-gpu-frame-time-instrument.md. Its content
              is owned by D1, D3 and "Alternatives considered" of
              docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md.
    spec      docs/archive/2026-12-23-gpu-frame-time-instrument.md

## Global constraints

- Branch `story/v021-gpu-frame-time`, worktree
  `<worktrees>/v021-gpu-frame-time`.
  Use absolute paths and `git -C`; never work in the primary checkout.
- Test first. Each task writes its failing test, runs it, and records the
  failure message before writing the code that makes it pass. A test that has
  never failed pins nothing.
- Each new instrument mirrors the existing thread-cost instrument's structure
  and placement: read `Runtime/ThreadCostAccumulator.cs`,
  `Runtime/ThreadCostMath.cs`, `Runtime/Engine/DashsceneThreadCost.cs`, the
  `ThreadCostMath` checks in `unity/ffi-check/Program.cs`, and
  `unity/package-gate/tests/thread_cost_instrument.rs` before writing its
  counterpart. Reuse `ThreadCostMath` for mean, p50, p95 and max; do not write a
  second copy of that arithmetic.
- The published line is exactly:
  `[showcase] gpu time — <entry> at <W>x<H> over <n> frames — gpu mean <a> p50 <b> p95 <c> max <d> ms, unread <k>`
  where `<n>` counts frames with a non-zero reading, `<k>` counts frames whose
  reading was zero or absent, and the four statistics use the invariant culture
  with two decimals. When `<n>` is 0 the four statistics are each an em dash.
- The window closes when `<n> + <k>` reaches 240, and at every entry or renderer
  change the open window is discarded, as the thread-cost accumulator discards
  its warm-up.
- Comments, commit messages and documentation are in plain, literal English.
  Cite symbols, never line numbers. A comment states what the code does and why
  in at most three sentences.
- Commit messages are conventional commits. Refer to issues only as
  `Refs #1451.` on its own line. Never write close, fix or resolve, in any
  inflection, near an issue number. End every commit message with:

      Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
      Claude-Session: https://claude.ai/code/session_01Fi6Xaj1iSCYkq2eqJW3YNu

- Do not edit any file under `docs/` except where a task names it.
- Run `just test` and `just lint` before each commit and quote their summary
  lines in the report.

### Task 1: The accumulator and its line

Files: new `unity/com.driftsys.dashscene/Runtime/GpuTimeAccumulator.cs` (and its
`.meta`, in the form the neighbouring files' `.meta` have, with a GUID generated
by `uuidgen`, lower-cased, without dashes); `unity/ffi-check/Program.cs`.

Behaviour:
`GpuTimeAccumulator.Push(string entry, int width, int height,
double gpuMs, bool read)`
returns a `GpuTimeSample` when the window closes and null otherwise.
`read == false` or `gpuMs <= 0` counts as unread. `GpuTimeAccumulator.Reset()`
discards the open window. `GpuTimeSample.Line()` returns the text after
`[showcase] gpu time —` in the global constraints. Unity-free: no `UnityEngine`
reference, so `unity/ffi-check` compiles and executes it and
`unity/package-compat` compiles it against netstandard2.1.

Test first, as checks in `unity/ffi-check/Program.cs` beside the
`ThreadCostMath` checks: (a) 240 pushes of known values return one sample whose
line equals an expected literal string; (b) 239 pushes return null; (c) a window
with 10 unread frames reports `over 230 frames` and `unread 10`, and its mean
excludes them; (d) a window of 240 unread frames reports four em dashes; (e)
`Reset()` after 100 pushes makes the next sample need 240 more.

Verified by: `just unity-ffi` fails on the new checks before the class exists
(record the message) and passes after; `just unity-abi` passes (it builds
`unity/package-compat`).

### Task 2: The engine wrapper, the reporter line, and the build setting

Files: new `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs`
(and `.meta`);
`unity/com.driftsys.dashscene/Samples~/Showcase/DashsceneCanvasBaseline.cs`;
`unity/demo/DemoBuild.cs`; `unity/com.driftsys.dashscene/CHANGELOG.md`;
`unity/com.driftsys.dashscene/README.md`; a new test file under
`unity/package-gate/tests/`.

Behaviour:

- `DashsceneGpuTime` takes the command-line arguments, is disarmed by
  `-no-gpu-time` or when `FrameTimingManager.IsFeatureEnabled()` is false, and
  exposes `Armed` and `Reason` as `DashsceneThreadCost` does.
  `Push(entry,
  width, height)` calls
  `FrameTimingManager.CaptureFrameTimings()`, reads one timing with
  `GetLatestTimings`, and forwards to the accumulator. `Reset()` forwards.
- The baseline sample calls `Push` once per `Update` for **every** frame,
  whether or not the renderer drew, on all three renderers (`painter`, `canvas`,
  `none`); logs `[showcase] gpu time — {sample.Line()}` when a sample returns;
  calls `Reset()` wherever the entry or the renderer changes; and at start-up
  logs `[showcase] gpu time disarmed: {Reason}` when it is not armed.
- `DemoBuild` sets `PlayerSettings.enableFrameTimingStats = true` for the
  Android player and reads the field back, in the shape the neighbouring
  `optimizedFramePacing` assignment uses.
- CHANGELOG and README each gain one entry in the form their thread-cost entries
  have.

Test first, in `unity/package-gate/tests/`, scoped scans in the style of
`thread_cost_instrument.rs` and `canvas_baseline.rs` (scope each needle to the
function or block it must appear in; a whole-file needle pins nothing): the
sample's `Update` path pushes outside the drew-only branch; the reset is called
on the entry change and on the renderer change; `DemoBuild` assigns and reads
back the setting. For each scan, apply the mutation that it exists to catch
(move the push inside the drew-only branch; delete a reset; delete the
assignment), confirm the scan fails, and revert. Record each mutation and the
failure in the report.

Verified by: `just test` (it runs `package-gate`), `just unity-ffi`,
`just unity-abi`. **The Unity editor build and the device readback are not part
of this task**: the controller runs them once after Task 3, because a Unity
build stops the adb server that another lane is using.

### Task 3: The table

Files: `measure/android/frame-table.py`; `measure/android/unity-frame-cost.sh`;
`measure/android/unity-frame-table-test.sh`;
`measure/android/unity-frame-cost-test.sh`; new fixtures under
`measure/android/fixtures/` and their entry in
`measure/android/fixtures/README.md`.

Behaviour: `frame-table.py` reads the `[showcase] gpu time — …` line as a
seventh line kind and `--table unity-gpu` writes one row per sample: sweep,
entry, extent, frames, mean, p50, p95, max, unread. It copies the reported
numbers; it recomputes none. A line that does not parse is reported under
Unreadable, as the other kinds are. `unity-frame-cost.sh` writes `unity-gpu.md`
in every mode in which it writes `unity-cpu.md`.

Test first: a fixture logcat with two gpu-time lines (one with em-dash
statistics) and one corrupted gpu-time line, an expected `unity-gpu` table file,
and cases in `unity-frame-table-test.sh` that compare the output to the expected
file and assert the corrupted line is under Unreadable; a stub-adb case in
`unity-frame-cost-test.sh` asserting `unity-gpu.md` is written. Update the
module docstring's count of line kinds and tables.

Verified by: `just harness-tests` fails on the new cases first (record the
message) and passes after.

### Task 4: The record

Files:
`docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`;
`docs/design/android-toolchain.md` only if it enumerates the instruments or the
tables `unity-frame-cost.sh` writes (grep first; change only an enumeration this
branch made incomplete).

Behaviour: amend D1's GPU clause and D3's GPU bullet as section 2 of the spec
states, in place, each amendment dated 2026-12-23 and naming the owner's ruling
of 2026-10-11. State the reading that made the amendment necessary in one
sentence with its source (`driftsys/dashscene-v021-lanes/probe-1488/RESULTS.md`
sections 2 and 6). Keep the amendment under 25 lines in total. Before writing
any present-tense claim about a file, symbol, flag or recipe, grep for it on
this branch. Then grep the whole of `docs/` and both package documents for
sentences this branch made false (for example "GPU … gains nothing", a count of
tables, a count of line kinds, a list of disarm flags) and correct each in
place.

Verified by: `just lint` (it runs the doc-link check and `prim`); the report
lists every sentence changed with the grep that found it and the symbol grep
that backs each new claim.
