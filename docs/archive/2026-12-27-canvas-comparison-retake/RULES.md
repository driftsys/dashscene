# Rules of the retake, written before the first launch

Written 2026-12-27 07:02:31 CET. No launch of the retake player has been made. Not changed after this time; an addition is dated.

"D1" is D1 of `docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md` at `938c2275`; "the budget
record" is `docs/decisions/the-gpu-frame-on-the-target-device-is-budgeted.md`.

## 1. The six rows and the launches

- Rows: `surfaces`, `typography`, `layout`, each at rest (`-pulse 0`) and in a transition (`-pulse 0.5`).
- **Six rounds** for every row (D1's least number is two; the table of 2026-12-23 had three; the last session had six at
  rest and two in a transition).
- A round is five launches of `measure/android/unity-frame-cost.sh`, unchanged (`DS_DISPLAY=rotate`, `DS_SWEEPS=1`,
  `DS_DWELL=25`): painter, Canvas and floor at rest, painter and Canvas in a transition; and two launches of the cadence
  procedure, one a state, with `measure/android/gpu-capture.sh`, unchanged (`DS_GPU_WINDOW=10`): one player holds the
  painter, the Canvas and the floor, and the C key changes the renderer. Even rounds run in the reverse order, and their
  cadence launches start with the Canvas.
- The player is `main` at `938c2275` plus `retake.patch`: one log line for each entry shown, which gives the number of
  draws. The unpatched player does not report it. The player walks its six entries in a fixed order, so the entries are
  not reversed. D1 does not ask for a reversal of the order; the brief asks for that of the renderers.

## 2. GPU

- A round's mean: the `gpu mean` of the windows after the first of the entry, all of them inside the entry's markers.
- **The panel-rate test is the budget record's**: over the 10 s window of `gpu-capture.sh`, `averageFPS` at least 59, 0
  dropped frames, at most 1 % of the presented intervals of the player's layer above 17 ms (histogram buckets from 17 ms
  up), for both renderers in every round. It decides the comparison: `gpuFrameTime` if it passes, else the `frameReady`
  cadence, with takes in place of rounds.
- The brief asks for the share in the 25 s of each timed launch as well. It is computed in the same way and reported per
  round. If it fails where the 10 s window passes, the row is given with both comparisons and is put to the owner.
- Reading: painter at or below the Canvas, or above by more than the band, or above by the band or less (no result). Band:
  the larger of the two spreads (largest round minus smallest).

## 3. CPU: the count of frames

- **Primary**: the count for the player's layer (D1's tool) if the launch's log has no line `timeRecords is at its maximum
  size`, else the compositor's composed plus missed frames. Decided per launch, by the whole log of the launch.
- Reported beside it: layer, composed, composed plus missed, the player's own count, each with D1's verdict.
- Below by more than the band, above by more than the band, or no result.

## 4. A launch is refused if

For `unity-frame-cost.sh`, on the three scenes (the three documents after them are not read):

1. the tool exits with an error (it checks the renderer, the pulse, the extent and the API);
2. the player's lines do not name the renderer asked for, the pulse asked for, Vulkan, and the scenes in order, or for a
   painter the draws of each scene at 2340x1080, or the player reports an error;
3. a scene has fewer than four consecutive counted windows. A window is not counted if it is not 240 frames at 2340x1080
   or if its mean or its largest frame is outside 0.1 to 100 ms;
4. composed plus missed frames of a scene are outside 1450 to 1560, or its window is outside 24.5 to 26.5 s;
5. the player drew a frame inside a window at rest, or fewer than 1200 in a transition (its 240-frame report lines);
6. the thermal status is above 0 at the end, or the phone was touched or another application started.

For a cadence launch: a wrong renderer, scene or pulse readback before or after a dump; fewer than 100 frame rows (D1); a
window outside 10 to 12 s; 6 above.

**Never a ground for refusal**: missed frames, a panel-rate share, unread GPU frames, a GPU or a CPU value.
A refused launch is kept in `logs/refused/`, listed, and taken again at once in the same position. After four refusals in one
position the session stops.

## 5. The session stops if

The installed hash is not the built one (checked before and after each launch); the phone is locked, asleep or detached;
Wi-Fi is on; a log has a shader, variant or pipeline error; a picture differs from the last session's by more than 200
pixels or 2 levels; the panel-rate test fails in the untimed launches, in the 10 s window or in the 25 s; `surfaces` or
`typography` reads above the Canvas on the GPU, in the untimed pair or in the mean of the rounds after any round.

## 6. Untimed launches, before round 1

Pictures of the painter and of the Canvas; `u-rest-painter`, `u-rest-canvas`, `u-rest-none`; one cadence launch at rest. They
are not used in a mean.

## Added 2026-12-27 07:14:00 CET: the session stopped here, before any timed or untimed cost launch

One launch was made (pictures of the painter). Its log has shader keyword errors, a stop case of section 5. No timing was seen.

## Change of 2026-12-27 07:14:31 CET, ruled by the controller

**The draws readback is removed from rule 2 of section 4**, and the player is `main` at `938c2275` with no patch (section 1 named
`retake.patch`). Reason: the patch's log line made Unity log the keyword errors, and the unpatched player does not report draws.
No timing had been seen: the one launch made was for pictures. Nothing else changes.
