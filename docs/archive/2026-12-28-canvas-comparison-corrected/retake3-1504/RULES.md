# Rules of the third retake, written before the first launch

Written 2026-12-28 07:22:03 CET. No launch of this session had been made. Not changed after this time; an addition is dated.
Brief: `wave17-surfaces-rest.md`. Where part A differs from the rules of `retake2-1504/RULES.md` (copied below as part B), part A decides.

# Part A: what differs in this session

1. **Player**: the APK of the last session, no build. sha256 `b1fe55456102dd09c425cf3ae2da5549bec9f3d8c2ae8391fea17f120346b522`. The file and the installed
   package are both checked before the first launch, and the installed package before and after every launch.
2. **Row**: `surfaces` at rest (`-pulse 0`) only. A launch is one run of `measure/android/unity-frame-cost.sh` from commit `cfff3303`, unchanged,
   with the arguments of the last session (`DS_DISPLAY=rotate`, `DS_SWEEPS=1`, `DS_DWELL=25`). The tool walks all six entries and has no option for
   one; entry 1 is `surfaces`. The other entries keep the procedure and the phone's load as they were, and their values are not read. No cadence launch
   is made (it is not in the brief's row; the compared GPU mean is `gpuFrameTime`, as both means are far below the refresh period).
3. **Rounds**: twelve. A round is three launches. Odd rounds: painter, Canvas, floor. Even rounds: Canvas, painter, floor. The floor is always last, so
   that the first of each pair follows a floor launch, for both renderers equally often.
4. **Untimed launches** before round 1, not used in any mean: `u-rest-painter`, `u-rest-canvas`, `u-rest-none`. The pictures are not taken again: the APK
   is the same file, and its pictures were checked in the last session.
5. **The 30 Hz test**, applied to every timed launch, floor included, on the window of `surfaces`: composed frames (`totalFrames` of the display in the
   compositor dump of entry 1) divided by the seconds of the window (end marker minus start marker) is **below 50.0**. A normal launch composes about 57
   to 60 a second and the known 30 Hz launches 31 to 34. A launch that meets the test is refused: kept under `logs/refused/`, listed in the results
   with its values, and taken again at once in the same position. **At most two retakes a position; if the second retake also meets the test, the
   session stops and reports.** The test does not read a GPU or a CPU value. Launches of which only other entries are at 30 Hz are kept.
6. **The other refusals** of section 4 of part B apply to the window of `surfaces` only (windows, frames, length, no frame drawn at rest), and the readback,
   thermal and touch rules to the whole launch. Four refusals in one position for those reasons stop the session, as before.
7. **Quantities**, each launch: GPU = mean of the `gpuFrameTime` windows (part B, section 2); CPU = process CPU over the window divided by composed plus
   missed frames of the same dump; SUM = GPU + CPU of the same launch.
8. **Computed**, for each of the three quantities: painter minus Canvas in each round; the mean of the 12 paired differences, their standard deviation
   (n - 1), the standard error (standard deviation / square root of 12), and the count of rounds with the painter above.
9. **Verdict** against A = 1000 / 60 / 100 = 0.1667 ms (written 0.167), unrounded means: mean difference <= A: **met**; above A by more than the band:
   **failed**; otherwise **no result**. Band = the larger of the two renderers' spreads between rounds (largest minus smallest), of the same quantity.
   For the SUM it is also stated whether the mean paired difference is above or below A by more than two standard errors.
10. **All twelve rounds are used.** No round is left out of the main reading for its value. Missed frames are reported and select nothing except by rule 5.
11. A dump with no record of the player's layer is kept (part B, second addition): neither quantity needs that record.
12. **The session stops and reports** in the cases of part B, part A rule 9, without the picture and build cases.
13. Battery temperature and thermal status are recorded at the start and end of every launch.
14. The keyguard was showing (no credential, as last session) and is dismissed with `wm dismiss-keyguard`. At the end the package found
    (`c9c187ba...`) is installed again and the settings and the keyguard are put back.

# Part B: `retake2-1504/RULES.md`, copied

## Rules of the second retake, written before the first launch

Written 2026-12-27 23:56:24 CET, while the player was being built. No launch of it had been made. Not changed after this time; an
addition is dated. The rules of the last session are copied below, unchanged. Where part A differs from them, part A decides.

## Part A: what differs in this session (brief `wave16-retake2-1504.md`)

1. **Player**: commit `cfff3303` (pull request #1521), no patch, release. Its painter and its measuring scripts are those of `main` at
   `7c3b399f`; the Canvas baseline is the corrected one. Only comments differ in `measure/android` from the last session's commit.
2. **Rows, order, windows and rounds** are the last session's: section 1 below, six rounds, the same launches in the same order.
3. **Verdict**, by the owner's rulings of 2026-12-27, for GPU and for CPU, per scene and state. A = 1 % of the refresh period =
   0.167 ms at 60 Hz (1000 / 60 / 100). Band = the larger of the two renderers' spreads between rounds (largest minus smallest).
   - painter mean <= Canvas mean + A: **met**;
   - painter mean > Canvas mean + A + band: **failed**;
   - otherwise: **no result**.
   The unrounded means are compared.
4. **GPU compared mean**: `gpuFrameTime`, where both means are below the refresh period; else the `frameReady` cadence. The share of
   intervals above 17 ms is reported from both histograms and selects nothing.
5. **CPU**: process CPU over the window divided by the display's composed plus missed frames of the same compositor dump, always. The
   other counts are reported beside it.
6. **Beside it, D1 as on `main` at `7c3b399f`**: GPU, at or below the Canvas is met, above by more than the band is failed, between is no
   result. CPU at rest: not above by more than the band is met, else failed. CPU in a transition: below by more than the band is
   met, above by more than the band is failed, between is no result.
7. **The movement between sessions**: the painter is the same code in both, so its movement is the drift. The Canvas's movement is
   given beside it, and after subtraction of it.
8. **The Canvas is checked before timing**: pictures of the three scenes of one Canvas launch and its `drew` lines. `surfaces` shows no
   stroke ink over the middle of a stroked square. The Canvas's pictures are expected to differ from the last session's; the painter's are
   not (limit: 200 pixels, 2 levels).
9. **The session stops and reports** if: the player logs an error, an exception or a shader or keyword message; the tool exits with an
   error or a readback line does not name the renderer, scene or pulse asked for; the installed hash is not the built one; the
   thermal status is above 0 (the last session paused there; its log gives no other temperature limit); the phone is locked,
   asleep or detached, or Wi-Fi is on; a painter picture differs; the build fails.
10. **Two stops of the last session are removed**, because of the new rulings: the one on the panel-rate share, which no longer selects the
    comparison, and the one on a GPU mean above the Canvas's, which is now a verdict of rule 3. Stopping on a value would also select data.
11. **The other refusals of section 4 below stay as they were**: number of frames, length of a window, a touched phone. Such a launch is kept,
    listed and taken again at once in the same position. I read "a launch refuses" in the brief's stop list as rule 9's cases, and not as these.
12. The keyguard was showing when the phone was found, with `secure=false` (no credential). It is dismissed with `wm dismiss-keyguard`.

## Part B: the rules of the last session, copied

### Rules of the retake, written before the first launch

Written 2026-12-27 07:02:31 CET. No launch of the retake player has been made. Not changed after this time; an addition is dated.

"D1" is D1 of `docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md` at `938c2275`; "the budget
record" is `docs/decisions/the-gpu-frame-on-the-target-device-is-budgeted.md`.

#### 1. The six rows and the launches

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

#### 2. GPU

- A round's mean: the `gpu mean` of the windows after the first of the entry, all of them inside the entry's markers.
- **The panel-rate test is the budget record's**: over the 10 s window of `gpu-capture.sh`, `averageFPS` at least 59, 0
  dropped frames, at most 1 % of the presented intervals of the player's layer above 17 ms (histogram buckets from 17 ms
  up), for both renderers in every round. It decides the comparison: `gpuFrameTime` if it passes, else the `frameReady`
  cadence, with takes in place of rounds.
- The brief asks for the share in the 25 s of each timed launch as well. It is computed in the same way and reported per
  round. If it fails where the 10 s window passes, the row is given with both comparisons and is put to the owner.
- Reading: painter at or below the Canvas, or above by more than the band, or above by the band or less (no result). Band:
  the larger of the two spreads (largest round minus smallest).

#### 3. CPU: the count of frames

- **Primary**: the count for the player's layer (D1's tool) if the launch's log has no line `timeRecords is at its maximum
  size`, else the compositor's composed plus missed frames. Decided per launch, by the whole log of the launch.
- Reported beside it: layer, composed, composed plus missed, the player's own count, each with D1's verdict.
- Below by more than the band, above by more than the band, or no result.

#### 4. A launch is refused if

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

#### 5. The session stops if

The installed hash is not the built one (checked before and after each launch); the phone is locked, asleep or detached;
Wi-Fi is on; a log has a shader, variant or pipeline error; a picture differs from the last session's by more than 200
pixels or 2 levels; the panel-rate test fails in the untimed launches, in the 10 s window or in the 25 s; `surfaces` or
`typography` reads above the Canvas on the GPU, in the untimed pair or in the mean of the rounds after any round.

#### 6. Untimed launches, before round 1

Pictures of the painter and of the Canvas; `u-rest-painter`, `u-rest-canvas`, `u-rest-none`; one cadence launch at rest. They
are not used in a mean.

#### Added 2026-12-27 07:14:00 CET: the session stopped here, before any timed or untimed cost launch

One launch was made (pictures of the painter). Its log has shader keyword errors, a stop case of section 5. No timing was seen.

#### Change of 2026-12-27 07:14:31 CET, ruled by the controller

**The draws readback is removed from rule 2 of section 4**, and the player is `main` at `938c2275` with no patch (section 1 named
`retake.patch`). Reason: the patch's log line made Unity log the keyword errors, and the unpatched player does not report draws.
No timing had been seen: the one launch made was for pictures. Nothing else changes.

## Added 2026-12-28 01:59:27 CET, after rounds 1 to 5 and during round 6

The first launch of round 6 (`c6-transition`, a cadence launch) gave a compositor dump with no record of the player's layer, and the reader
stopped with an assertion. No rule covered it. **A cadence launch whose dump has no record of the player's layer holds no reading. It is
refused, kept and taken again.** This is not a refusal for missed frames: a launch that has a reading is never refused for them. The
phone had already been restored (the earlier APK, one sleep and wake) before the stop was noticed, so round 6 starts after that break.
Rounds 1 to 5 stay as they are, and round 6 is taken whole.

## Second addition, 2026-12-28 02:14:09 CET, during round 6

The floor launch `r6-rest-none` also has a dump with no record of the player's layer (entry 1). **From here on no launch is refused for that.**
The GPU means come from the player's log, and the CPU quantity of rule 5 uses the display's counts and the sampler, so neither needs the
record. `read.py` now reads such a dump: the layer's count, rate and share are given as absent. This replaces the first addition, which
applied to one launch only (`c6-transition-1`). The floor launch is kept, and round 6 goes on. No value is excluded by it.
