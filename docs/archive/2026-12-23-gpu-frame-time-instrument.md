# `gpuFrameTime` ranks the two renderers where the panel rate caps the cadence

    status    ARCHIVED 2026-12-23 — specification, implemented. Design ruled by
              the owner on 2026-10-11 (issue #1488, story #1451), except three
              rules of section 2: the panel-rate test, the interleaved rounds
              and the spread band. The agent session the owner delegated
              decisions to ruled those on 2026-12-23, and the owner has not
              reviewed them. What was
              verified on the Pixel 5 on 2026-10-12 is a scratch probe build
              (section 3), not this code: this code's Unity build and its device
              readback are pending. Its content is owned by D1, D3 and
              "Alternatives considered" of
              docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md.
    scope     `unity/com.driftsys.dashscene/Runtime/` (one Unity-free
              accumulator, one engine wrapper), the baseline sample
              `Samples~/Showcase/DashsceneCanvasBaseline.cs`,
              `unity/demo/DemoBuild.cs`, `measure/android/frame-table.py` and
              `measure/android/unity-frame-cost.sh`, and D1 and D3 of
              `docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`.
    satisfies story #1451 (the comparison table), epic #1441. Refs #1488.

## 1. The problem

D1 of the criterion record compares the two renderers' GPU cost by the
`frameReady` cadence mean. The painter presents every showcase scene at the
panel rate (27 readings over three builds, between 16.63 and 16.84 ms,
2026-10-11). The pacer caps the cadence at the refresh period, so the cadence
cannot rank two renderers that both fit inside one frame. Under D1 as written,
an equal reading is "not a result either way", and the table cannot be taken.

## 2. The decision

Add one instrument that the pacer does not cap: Unity's `FrameTimingManager`
`gpuFrameTime`, read in the same installed player on the painter, the Canvas and
the empty floor.

- The player build enables Frame Timing Stats.
- The baseline sample publishes one `[showcase] gpu time — …` line per window
  per entry, in the shape of the existing thread-cost line: mean, p50, p95 and
  max in milliseconds, the frame count, and the count of frames whose reading
  was zero or absent. A zero or absent reading is counted and excluded from the
  four statistics; it is never averaged in.
- The window counts **presented frames for which a timing was captured**, not
  drawn frames. At rest the painter draws nothing, and the at-rest reading is
  one of the two states D1 requires.
- `-no-gpu-time` disarms the reporter. A player whose
  `FrameTimingManager.IsFeatureEnabled()` is false logs that the instrument is
  disarmed, with the reason, and publishes no line.
- `measure/android/frame-table.py` reads the line and writes a fifth table,
  `unity-gpu`; `measure/android/unity-frame-cost.sh` writes it as `unity-gpu.md`
  beside the tables it already writes.
- D1's GPU clause is amended: where both renderers present at the panel rate for
  a scene and state, the comparison is the `gpuFrameTime` mean, painter at or
  below the Canvas. "At the panel rate" is the "Met when" test of D1 in
  `docs/decisions/the-gpu-frame-on-the-target-device-is-budgeted.md`. The
  painter, the Canvas and the floor are read from one installed player, in
  launches interleaved over at least two rounds. A painter mean above the
  Canvas's by no more than the larger of the two renderers' round-to-round
  spreads is not a result either way. The `frameReady` cadence is recorded in
  both cases and is the comparison where at least one renderer misses the panel
  rate. D3's GPU bullet names the new instrument.

## 3. What was verified before this was written

`driftsys/dashscene-v021-lanes/probe-1488/RESULTS.md` section 6, Pixel 5,
Vulkan, 2026-10-12, a scratch build of PR #1499's head: `gpuFrameTime` is
non-zero on every frame (at most 1 zero in 61), stable to ±0.1 ms within an arm,
and moves with load. `cpuFrameTime` reads the paced frame (16.67 ms) on every
arm, so it is not published.

## 4. Out of scope

- The comparison table itself and its verdicts (story #1451's later step).
- Any change to the painter's GPU cost.
- A reporter in `Samples~/Showcase/DashsceneShowcase.cs`: the comparison runs in
  the baseline sample, which is the one player that carries both renderers.
- The lean host: it has no `FrameTimingManager`.

## 5. Alternatives considered

- **Raise the URP render scale until the renderers leave the panel rate.**
  Refused by the owner: a screen-space-overlay Canvas ignores render scale,
  which breaks fairness rule 1 of D2.
- **Heavier variants of the scenes.** Refused: D1 makes a different scene a new
  row, not a reading of the existing one.
- **"Met at the panel rate, unranked".** Kept only as the fallback if the
  instrument had failed its device check. It did not fail.
- **Publish `cpuFrameTime` too.** Refused: it reads the paced frame, not work.
- **Count drawn frames, as the thread-cost line does.** Refused: the at-rest
  state draws no frames, so the line would never appear in the state it exists
  to read.
