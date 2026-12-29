# Settled rendering in the Unity showcase

Measured for story #1522 on 2026-12-29 on a Pixel 5, Vulkan, scene `surfaces`.
See [the technote](../../technotes/unity-on-demand-rendering.md). Each probe
applied its own temporary patch to `0525198aeb789995dfe4865dbb52783e69a7c104`.

`probe-1522/` compared the painter with a player drawing no document.
`probe-1522b/` measured more intervals, used real-time deadlines, and compared
optimized frame pacing on (A) and off (B). Player SHA-256 values in launch order
follow.

    first   8a6929137ff804b8c1fe4774e6afeeb11ac2bbdd040c307328c5205b6e9f7567
    A       282bb321048e81ba7b2b10f342fc2d49c39ee2bf5e0b5a80a15a56e1062989fd
    B       25c621e697b557340eb771b172e3e84c21d88d4e6ba7a7f5ca08696cc0446039

## Contents

    wave19-probe-1522.md         first brief, in probe-1522/
    wave20-probe-1522-delay.md   second brief, in probe-1522b/
    RULES.md                     protocol and retake criteria
    RESULTS.md                   implementer's account
    tables.txt                   implementer's measurements and summaries
    session.log                  launch order, checks, interruptions and retakes
    phone-as-found.txt           initial phone state
    phone-as-left.txt            final phone state
    patches/                     probe-1522.patch or probe-1522b.patch
    scripts/                     build, capture, analysis and checking scripts
    votes.csv                    second probe's layer vote polls for A
    b-votes.csv                  corresponding polls for B
    b-phone-as-*.txt             phone state before and after B
    review/REVIEW.md            independent analysis and corrections
    review/*.py                 independent calculations
    review/*.out                their output, including boost.out from delay.py boost

Each review names the scripts for each table. The first probe's copy of
`frame-table.py` was byte-identical to `measure/android/frame-table.py`. Local
paths and the phone serial follow the [archive conventions](../README.md). The
primary checkout and the lanes folder share the `<worktrees>/` prefix. Their
distinct suffixes identify them as `<worktrees>/dashscene-staging` and
`<worktrees>/dashscene-v021-lanes`, respectively. The only change to `votes.csv`
and `b-votes.csv` was conversion from CRLF to LF line endings. The recorded
hashes refer to the original files before substitution.

**The raw per-launch logs are outside the repository. The tables cannot be
recomputed from this archive.** References in the original records to those
logs, APKs, build logs, saved documentation pages and pictures point to material
omitted here. Both probes also omit `accepted` and `codex-last-message*.md`. The
first omits `apk.sha256` and `phone-as-resume.txt`, and the second omits
`b-accepted`.

## Corrections to the implementer's accounts

Both reviews reproduced the cost tables. Where accounts differ, use the
independent reviews. The second probe tested the mechanism proposed in the first
review and left the location of the wait undecided.

### [First review](probe-1522/review/REVIEW.md)

- The mean of 60.006 Updates/s hides a burst and a gap of at least 0.5 s.
  Reading `willCurrentFrameRender` after restoring interval 1 always gave true
  and could not predict the response.
- The counts 9, 9 and 11 include two continuations of stalled animations. There
  were 8, 9 and 10 distinct advances at interval 60, all at the same phase. The
  scaled pulse took 9 to 18 real seconds, making 20 pairs in 110 s impossible.
  The first review reports 9 to 15 s, but `probe-1522/review/delay.out` shows
  17.64 s between advances 600 and 1020 in `delay-60-0`.
- A single main-thread frame could take seconds. The layer voted for 1 Hz at
  rest and the display render rate returned to 60 only after camera start. The
  next present could contain an older buffer. Sustained presentation began 1.04
  to 2.65 s after distinct advances, clustered near 1.05 s and 2.0 s. The equal
  settled pictures do not establish that the panel keeps the picture without
  rendering, because the camera still rendered once per second.
- Two complete portrait windows were removed after acceptance. Orientation was a
  setup condition. The clock clarification postdates five cost windows.

### [Second review](probe-1522b/review/REVIEW.md)

- The missing boost log lines were remote from every stimulus. All responses are
  measurable. Rendering stayed near full rate and eight responses had a
  subsequent stall. The boost cost window never ran. B did run, contrary to the
  earlier paragraph in `RESULTS.md`.
- At 4, 6 and 12 the means mix nominal and slowing rounds. At 60 the span rule
  excluded both slow cost attempts.
- The rejected A 60 delay launch had gaps of 4846 and 4884 ms. Its exclusion
  selected on stall length despite the rule against that selection.
- Firing on multiples of 60 follows from the long gaps between bursts. Camera
  delay measured from the firing Update omits the wait for that Update. Median
  deadline to camera was 1278.4 ms on accepted A 60 and 265.7 ms on B 60. A's
  first settled gap had a median of 2.87 s.
- Disabling optimized pacing removed both the library and the explicit vote. The
  remaining settled stalls need neither. The comparison cannot distinguish the
  two explanations for A's wait after the stimulus.
