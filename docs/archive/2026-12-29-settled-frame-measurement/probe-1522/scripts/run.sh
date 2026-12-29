#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
python3 -B scripts/check.py
python3 -B scripts/session.py 2>&1 | tee logs/console.log
python3 -B scripts/tables.py > tables.txt
python3 -B scripts/pictures.py | tee logs/picture-check.txt
