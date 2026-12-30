# Memory and load time of the painter and the Canvas: the session

Taken on 2026-12-30 for story #1525 on a Google Pixel 5, Android 14, Adreno 620,
Vulkan, from one player of `22608be2`, with the scripts of `417f5803`. Both are
commits of the branch `story/v021-memory-load-time` before it was squashed. The C#
of the two is the same. The branch later added one refusal, of `-load-entry`
without `-renderer`, that no launch of the session reaches. The results are in `docs/design/android-toolchain.md`,
"Memory and load time beside the Canvas (2026-12-30)", and the design is
`../2026-12-30-painter-memory-and-load-time.md`.

    session/session.txt      the rules, written before the first launch
    session/round-<n>-*/     the launches; round 0 is the first of each
    session/*-refused-*/     one launch refused for its extent, and taken again
    session/tables.md        renderer minus `none`, by unity-load-memory-table.py,
                             made again after the review from the same launches
    direct.txt               each renderer's own values, by `direct.py`
    trial-22608be2/          three launches before the session; no table uses them
    conditions.txt           time, battery and thermal status at each start and
                             end; the last block has no thermal status
    phone-as-*.txt           the state of the phone before and after
    apk.sha256               the hash of the player
    *.console.txt            what the script printed

`<lanes>/` is the directory outside the repository that held the session. The
full list of the phone's windows, `layers.txt`, is left out of every launch
because it names other apps; `layer.txt` holds the player's own.
