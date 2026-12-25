#!/bin/bash
# usage: run.sh <mode> <name> <player arguments>; the environment session.py needs
export ADB=<android-sdk>/platform-tools/adb ANDROID_SERIAL=11181FDD4002MY DS_TREE=<worktrees>/p1504-session
exec python3 docs/archive/2026-12-24-painter-run-programs/step2a-1504/session/scripts/session.py "$@"
