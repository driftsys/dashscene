# `typography` in a transition, with the changed string set

Taken on 2026-12-29 for issue #1524 on a Google Pixel 5 (`redfin`), Adreno 620,
Vulkan, from one player of `b434a096`, a commit of the branch
`debt/v021-canvas-text-change` before it was squashed.

The verdicts are in
`docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`,
"`typography` in a transition, with the changed string set (2026-12-29)".

    RULES.md               the rules, written before the first launch
    tables.txt             each round, the means and the verdicts
    session.log            each launch: start, end, battery, thermal status
    phone-as-*.txt         the state of the phone before and after
    apk.sha256             the hash of the player
    scripts/               the drivers; `table.py` derives `tables.txt`
    logs/r<n>-transition-<renderer>/   the timed launches
    logs/u-transition-*/   the untimed launches; no mean uses them
    logs/refused/          three launches that composed about 33 frames a second
    logs/build.log         the build of the player, with the commit

Only the compositor dump of `typography` (entry 2) is kept of each launch. A
repository gate ran on the Mac during the first rounds; the phone's figures come
from the phone alone.

`RULES.md` names `retake2-1504` and `retake3-1504`, which are in
`../2026-12-28-canvas-comparison-corrected/`. `<lanes>/` is the
directory that held the session. `scripts/frame-table.py` is the copy
that the session used of `measure/android/frame-table.py`. In this directory:

    python3 -B scripts/table.py                      tables.txt
