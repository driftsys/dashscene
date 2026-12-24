#!/bin/bash
# run.sh <before file> <after file> <kinds> [samples]
S=<scratch>/eq
rm -f $S/x
python3 $S/gen.py "$1" "$2" $S/x.cpp || exit 1
clang++ -std=c++17 -O1 -ffp-contract=off -fwrapv -w -I$S -o $S/x $S/x.cpp > $S/err 2>&1 || { grep error $S/err | head -8; exit 1; }
$S/x "$3" "${4:-1000000}"
