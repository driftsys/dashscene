Written 2026-12-24 13:56:07, after the first launch (`shots before`) and before any
other arm was drawn or any two pictures were compared.

P for `scene typography`, from the player's log: pixel range 9.
Limit inside a glyph's quad: floor(255 / 2048 * (9 + 2)) + 1 = floor(1.3696) + 1 = 2 levels.

The same formula on `scene surfaces` (P 7.65, its header's glyphs) gives
floor(255 / 2048 * 9.65) + 1 = floor(1.2015) + 1 = 2 levels.
Everywhere else: 1 level, before against float; 0, float against after-float.
