#!/bin/bash
# Controls: each check must fail on a picture that is wrong by a known amount.
# usage: controls.sh <directory of pictures> <layout picture> <empty work directory>
S=$(cd "$(dirname "$0")" && pwd); D=${1:?}; L=${2:?}; T=${3:?}; bad=0
want() { w=$1; shift; "$@" > "$T/out" 2>&1; r=$?; grep -E 'FAIL|failed|only in' "$T/out" | head -4; echo "rc=$r wanted $w: ${*##*/}"; [ $r -eq $w ] || { echo WRONG; bad=1; }; }
edit() { uv run -q --with pillow,numpy python - "$@"; }
one=$(ls "$D" | head -1)
cp -R "$D" "$T/same"; cp -R "$D" "$T/pixel"; cp -R "$D" "$T/shape"
mkdir "$T/missing"; for p in "$D"/*.png; do [ "$(basename "$p")" = "$one" ] || cp "$p" "$T/missing/"; done
edit "$T/pixel/$one" "$T/shape/$one" <<'PY'
import sys
from PIL import Image
im = Image.open(sys.argv[1]); p = list(im.getpixel((5, 7))); p[0] += 3 if p[0] < 128 else -3
im.putpixel((5, 7), tuple(p)); im.save(sys.argv[1])
im = Image.open(sys.argv[2]); im.crop((0, 0, im.width - 1, im.height)).save(sys.argv[2])
PY
want 0 uv run -q "$S/compare.py" "$D" "$T/same" 0 0
want 1 uv run -q "$S/compare.py" "$D" "$T/pixel" 0 0
want 1 uv run -q "$S/compare.py" "$D" "$T/pixel" 200 2
want 0 uv run -q "$S/compare.py" "$D" "$T/pixel" 200 3
want 1 uv run -q "$S/compare.py" "$D" "$T/pixel" 0 3
want 1 uv run -q "$S/compare.py" "$D" "$T/missing" 200 255
want 1 uv run -q "$S/compare.py" "$D" "$T/shape" 200 255
# Row 179 is the top edge of `wide` and of `tall`. Moved by 6 and by 7 levels.
edit "$L" "$T/moved6.png" "$T/moved7.png" <<'PY'
import sys
import numpy as np
from PIL import Image
a = np.asarray(Image.open(sys.argv[1])).astype(int)
for path, by in ((sys.argv[2], 6), (sys.argv[3], 7)):
    b = a.copy(); b[179, :, :3] = np.clip(b[179, :, :3] + by, 0, 255); Image.fromarray(b.astype('uint8')).save(path)
PY
want 0 uv run -q "$S/mac-edges-check.py" "$L" --record "$T/base.json"
want 1 uv run -q "$S/mac-edges-check.py" "$T/moved6.png" --record "$T/moved6.json"
want 1 uv run -q "$S/mac-edges-check.py" "$T/moved6.png" --base "$T/base.json"
# A base over the limit on these edges: the picture itself passes, and a move from it does not.
want 0 uv run -q "$S/mac-edges-check.py" "$T/moved6.png" --base "$T/moved6.json"
want 0 uv run -q "$S/mac-edges-check.py" "$T/moved7.png" --base "$T/moved6.json"
want 1 uv run -q "$S/mac-edges-check.py" "$L" --base "$T/moved6.json"
[ $bad -eq 0 ] && echo "every control gave the exit code wanted"; exit $bad
