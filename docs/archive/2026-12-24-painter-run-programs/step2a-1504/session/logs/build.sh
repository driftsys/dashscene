#!/bin/bash
cd <worktrees>/p1504-session
export ADB=<android-sdk>/platform-tools/adb ANDROID_SERIAL=11181FDD4002MY
just unity-demo-android 6000.3.23f1 build
echo "exit $?"
