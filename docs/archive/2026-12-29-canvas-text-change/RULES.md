# Rules of the `typography` transition reading for issue #1524, written before the first launch

Written 2026-12-29 19:34:10. An addition is dated.

1. Player: one APK of branch `debt/v021-canvas-text-change`, release, no patch. Its hash is checked before and after each launch.
2. Row: `typography` in a transition (`-pulse 0.5`). The tool and its arguments are those of `retake2-1504` and `retake3-1504`
   (`DS_DISPLAY=rotate`, one sweep, 25 s an entry). The other entries run and are not read.
3. One untimed launch for each renderer, then six rounds: odd rounds painter first, even rounds Canvas first.
4. Refusals, retakes, the 30 Hz test (below 50 composed frames a second) and the stops: `retake3-1504/RULES.md` part A, 5 and 6.
   All six rounds are used. No launch is refused for its GPU or CPU value.
5. Quantities: GPU = mean of the `gpuFrameTime` windows; CPU = process CPU over composed plus missed frames; SUM = GPU + CPU.
6. Verdict per quantity: painter mean <= Canvas mean + 0.167 ms is met; above that by more than the band (the larger spread
   between rounds) is failed; otherwise no result.
7. Expected before the reading: the Canvas costs more CPU than in `retake2-1504` (8.042 ms), because it now sets the readout's string.
   Two sessions differ in the phone's state too, so the movement of the painter (7.666 ms then) is given beside it.
