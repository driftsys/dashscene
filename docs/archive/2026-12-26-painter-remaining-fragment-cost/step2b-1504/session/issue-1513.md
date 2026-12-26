First windows of each entry on the Pixel 5, from the phone session of step 2b of #1504 (2026-12-26, `15daf8ad` plus a session patch, release player, Vulkan, Unity 6000.3.23f1). This is evidence and not a verdict.

The first window is the first 240 frames of an entry. "Load frame" is the interval of the frame that loads the entry. "Longest after it" is the longest later interval between two updates. At 60 Hz a frame is 16.7 ms.

**With the application's data cleared before the launch, ms.** Two launches of the painter and two of the Canvas, one of the player that draws nothing. All entries run in one launch, in the order of the table. These launches ran with `-pulse 0.5`, which moves the scenes only.

| entry | painter: load | painter: longest after it | Canvas: load | Canvas: longest after it | no renderer: longest after it |
| --- | ---: | ---: | ---: | ---: | ---: |
| `surfaces` | 356 / 352 | 32.9 / 35.3 | 187 / 169 | 36.0 / 31.5 | 21.4 |
| `typography` | 61 / 58 | 31.2 / 33.4 | 64 / 63 | 18.4 / 18.6 | 18.8 |
| `layout` | 35 / 30 | 17.9 / 18.0 | 22 / 26 | 18.3 / 20.3 | 18.5 |
| S1, RR1, G1, A6 | 16 to 19 | 18.0 to 19.6 | 16 to 23 | 17.8 to 20.8 | 18.9 to 20.2 |
| K400 | 16 / 17 | 39.8 / 49.0 | 225 / 164 | 18.4 / 20.1 | 19.0 |
| 33 rows of a solid and a label | 34 / 36 | 18.5 / 18.1 | 37 / 38 | 17.6 / 17.8 | 18.6 |
| large strokes, thin and thick | 16 to 17 | 17.8 to 19.3 | 14 to 16 | 17.9 to 19.0 | 18.6 / 20.1 |
| stroke fixture | 59 / 52 | 42.8 / 42.1 | 59 / 52 | 18.5 / 17.8 | 18.7 |

- The long intervals of the painter are at frame 1 or 2 after the load.
- **Clearing the data made no visible difference.** A second painter launch without the clearing read 26.8, 37.1, 41.0 and 42.5 ms on `surfaces`, `typography`, K400 and the stroke fixture.
- **Over all launches of the session** the painter's longest interval is 26.8 to 36.2 ms on `surfaces` and 31.2 to 38.0 on `typography` (17 launches each), and 18.9 to 56.1 on K400 (9 launches). The Canvas's is 18.5 to 36.0 on `surfaces` and 17.9 to 39.3 on `typography` (12 launches each), and 18.4 to 20.1 on K400 (4 launches). So a long interval on `surfaces` is not particular to the painter.
- The compositor reported 0 dropped frames for the layer in every one of these entries, also in those with an interval above 33 ms, so its counter does not show them.
- **The position in the launch matters.** Thin strokes read 18 to 20 ms late in a launch and 48.9 ms as its first entry (55.3 ms in the arm that draws strokes with full quads). G1 read 43.3 ms as the first entry.
- In the launch that draws the strokes with full quads, K400 read 18.9 ms, and 39.8 to 56.1 in every other launch. An earlier entry of that launch had already used the general program with strokes, which is the program of K400. That is consistent with a cost at the first use of a program. It was not tested directly, and no line of the log names a pipeline that is created.

Refs #1504.
