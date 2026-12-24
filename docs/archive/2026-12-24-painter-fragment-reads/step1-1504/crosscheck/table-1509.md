# Cross-check, 2026-12-24: a numeric model for issue #1509

Model: `local - centre` held at 16 bits (fp16) and truncated toward zero, with
everything else at 32 bits. Coverage, from `probe-1504/shots/layout-a.png` (A,
shipped) and `layout-b.png` (B). Script: `q.py` (needs `p.py` beside it).

| edge | exact | model | A (shipped) | B |
|---|---|---|---|---|
| wide top | 0.304 | 0.362 | 0.349 | 0.296 |
| wide bottom | 0.296 | 0.300 | 0.290 | 0.284 |
| wide right | 0 | 0, or 0.5 when `local.x` is just under | 0 and 0.491 | 0 |
| one top | 0.704 | 0.737 | 0.736 | 0.705 |
| one bottom | 0.896 | 0.925 | 0.930 | 0.899 |
| two top | 0.704 | 0.719 | 0.721 | 0.705 |
| two bottom | 0.296 | 0.312 | 0.310 | 0.295 |
| tall top | 0.304 | 0.350 | 0.346 | 0.307 |
| tall bottom | 0.896 | 0.975 | 0.974 | 0.889 |
| tall left | 0 | 0, or 0.062 when just under | 0 and 0.065 | 0 |

"`Quad` held at 16 bits" cannot fit: on the red rect x = 342 and w = 1926 are
exact in fp16, and a per-instance constant cannot make column 2268 alternate
between 0 and 0.49 from row to row. 963.5 is representable in fp16, and a value
just under it truncates to 963.0, which explains the alternation.

Also: on `surfaces`, B equals A in every pixel; C differs from B on 11,775 px,
11,731 of them exactly +1 in blue. So that difference enters with the
`_DsPaints`/`_DsStrokes` rows, not with the instance row.
