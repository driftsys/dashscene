#!/bin/bash
d="$(dirname "$0")"
"$d/rounds.sh" clip > "$d/../logs/clip.log" 2>&1
"$d/rounds.sh" draws > "$d/../logs/draws.log" 2>&1
