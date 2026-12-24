#!/bin/bash
# The cost session: two rounds at rest (the second backwards), two in a transition.
cd "$(dirname "$0")/.." || exit 1
python3 scripts/session.py shots before-2 before
python3 scripts/session.py shots after-float-2 after-float
for a in before float after-float canvas none; do python3 scripts/session.py cost r1-$a $a 0; done
for a in none canvas after-float float before; do python3 scripts/session.py cost r2-$a $a 0; done
for a in before after-float canvas; do python3 scripts/session.py cost p1-$a $a 0.5; done
for a in canvas after-float before; do python3 scripts/session.py cost p2-$a $a 0.5; done
echo ROUNDS DONE | tee -a session/session.log
