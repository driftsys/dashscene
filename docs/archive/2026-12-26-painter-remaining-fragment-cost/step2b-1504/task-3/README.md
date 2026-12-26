# The take of Task 3

**`compare/` here is the demo base for Tasks 4 to 6**, in place of
`../base/compare/`. `../base/render/` and the `DOTS_INSTANCING_ON` texts of
`../base/gles/` stay the base for the other two checks.

Three pixels differ from `../base/compare/`, each by 1 level of 255 in one
channel. All are on the edge of a glyph. The controller accepted them.

| picture | pixel (x, y) | base | task 3 |
| --- | --- | --- | --- |
| 00.png | (265, 43) | 148 112 223 | 148 112 224 |
| 00.png | (285, 45) | 184 161 234 | 185 161 234 |
| 01.png | (409, 138) | 108 96 57 | 108 96 58 |

Controls, in `../task-3-controls/`:

- `old-condition/`: the tree of Task 3 with `DsKind` testing
  `DS_ORDERED && DS_ONE_CLIP_BOX && defined(DASHSCENE_CLASS_TEXT)`. 0 pixels
  differ from the base.
- `new-condition/`: the tree of Task 3 again. The same 3 pixels differ, and all 7
  pictures equal `compare/`.

So the change causes the difference. That the Metal compiler rounds the shorter
program differently is an inference.

To reproduce, from the root of the worktree, for each condition:

    just unity-demo 6000.3.23f1 compare
    mkdir -p <out>/task-3-controls/<name>
    cp target/unity-demo/compare/painter/*.png <out>/task-3-controls/<name>/

Then, from `<out>`:

    uv run scripts/compare.py base/compare task-3/compare 0 0
    uv run scripts/compare.py base/compare task-3-controls/old-condition 0 0
    uv run scripts/compare.py base/compare task-3-controls/new-condition 0 0
    uv run scripts/compare.py task-3/compare task-3-controls/new-condition 0 0

The take itself: `bash scripts/take.sh <worktree> <out>/task-3`, into a new
directory.
