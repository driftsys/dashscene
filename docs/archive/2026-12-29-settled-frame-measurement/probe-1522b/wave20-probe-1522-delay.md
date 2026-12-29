# Wave 20: story #1522, the wake delay (second throwaway probe)

Follow-up to `wave19-probe-1522.md` and its session in `probe-1522/`. Read, in this order, all under
`<worktrees>/dashscene-v021-lanes/`: `wave19-probe-1522.md` (its phone rules, stop
conditions and "not allowed" list apply here unchanged), `probe-1522/RULES.md`, `probe-1522/RESULTS.md`, and the
independent review `probe-1522/review/REVIEW.md` with its scripts. The review is the reference where it and
RESULTS.md differ.

## What the first session established

- The cost table stands (recomputed, no difference): the painter at interval 60 against interval 1 saves
  388 ms/s of CPU and 119 ms/s of GPU on a settled `surfaces`.
- At interval 60 the main loop does not run evenly: 59 `Update`s run within less than 0.5 s, then none for at
  least 0.5 s, every second. The compositor's dump shows the layer's frame-rate vote at 1.00 (60.00 at
  interval 1). After an advance one `Update` passes and the main thread is then blocked for up to 2 s
  (`main max` equals the delay). Sustained 60 Hz presentation starts 1 to 2 s after an advance.
- The delay figures of that session are not usable: every advance landed on `frameCount % 60 == 0` because the
  pulse runs on scaled `deltaTime`, so no advance sampled the blocked part of the second.

## What this session must answer

1. **Which wait blocks the main thread**: Unity's optimized frame pacing, or the compositor throttling a layer
   that voted 1 Hz. One launch arm with `optimizedFramePacing` off decides it.
2. **How the block and the wake delay scale with the interval.** Intervals 1, 2, 4, 6, 12, 60. If the block is
   about one rendered-frame period, a small interval may keep most of the saving with a short delay.
3. **Whether a host can avoid the block** without the package's help. Test one candidate if, and only if, Unity's
   documentation or the logs of the first session point at it (for example `Application.targetFrameRate` or the
   surface frame-rate vote; name the source). Otherwise say none was tested.

## The probe patch, version 2 (uncommitted; keep as `probe-1522b/patches/probe-1522b.patch`)

Same scratch worktree `<worktrees>/p1522-probe` (it still
holds version 1 uncommitted; build on it, and save the full diff against `0525198a`). Changes:

- The probe's stimulus for the delay launches runs on UNSCALED real time
  (`Time.realtimeSinceStartupAsDouble`), at a period that is not a multiple of one second and with a random
  phase per advance (log the seed), so advances sample the whole second. If `-pulse` cannot give that, add one
  probe-only argument; do not change what `-pulse` does for other launches.
- One log line per `Update` during the delay launches: frame count, real time, `advanced`, `needsFrame`, the
  interval set, `willCurrentFrameRender` read BEFORE and after the interval is set. Keep the camera-begin line.
- Two APKs from the same source, both built BEFORE any measurement: A as today, B with optimized frame pacing
  off (find where the demo build sets it: `PlayerSettings.Android.optimizedFramePacing` or the project
  settings). If one source cannot produce both, use a build-time switch and record both hashes.

You cannot run Unity in your sandbox (the first session showed it). So this brief runs in two parts:

- **Part 1 (now):** write the patch, `scripts/build-a.sh` and `scripts/build-b.sh` (each builds one APK the way
  `probe-1522/scripts/build.sh` did, copies it to `probe-1522b/apks/` and writes its sha256), `RULES.md`, and
  the session scripts; check the scripts offline against the first session's raw logs where they share a
  format. Then write `probe-1522b/BLOCKED.md` naming the two build commands, and stop. Do not touch the phone.
- **Part 2 (after the driving session has built both APKs and restarted you):** the phone session.

## The session

Scene `surfaces`, painter only, Vulkan. Output under
`<worktrees>/dashscene-v021-lanes/probe-1522b/`.

- **Delay launches**, APK A: intervals 1, 2, 4, 6, 12, 60; APK B: intervals 1 and 60. At least 20 advances each,
  each after at least 2 s settled. Per advance: time from the `Update` that sees it to the first camera render;
  the longest gap between two consecutive `Update`s in the 3 s before and after; time to the first of ten
  consecutive rendered frames at 60 Hz. Poll `dumpsys SurfaceFlinger` for the layer's frame-rate vote at least
  once per second. Report min, median, 90th percentile and max, in ms and in refresh periods.
- **The gap while settled**, same launches: the distribution of the time between consecutive `Update`s, per
  interval. This is the delay before a host even sees an input, so report it beside the wake delay.
- **Cost**, APK A, three rounds interleaved, 25 s windows as in the first session: intervals 1, 2, 4, 6, 12, 60.
  Interval 1 and 60 must reproduce the first session within its spread; say whether they do.
- If point 3 has a candidate, one delay launch and one cost window with it at interval 60.

Write RULES.md before the first launch: invalid-launch tests (take them from `probe-1522/RULES.md`; state the
orientation check as a rule this time), the retake limit, how every number is computed. Do not edit RULES.md
after the first launch; put later notes in `session.log`.

## Final message, at most 450 words

Both APK hashes; the table per interval (CPU ms/s, GPU ms/s, rendered frames/s; wake delay median, 90th
percentile, max; settled `Update` gap max); A against B at interval 60 and what it says about which wait blocks;
the candidate of point 3 and its result, or that none was tested; whether intervals 1 and 60 reproduce the first
session; every retaken launch; the phone as left; paths. Do not round a difference to hide its sign. Mark
inference as inference.
