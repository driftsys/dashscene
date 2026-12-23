#!/bin/bash
# Wave 11: build unity-diag.apk, then the constant-fragment unity-diag-const.apk.
set -euo pipefail
L=docs/archive/2026-12-23-v021-canvas-comparison/probe-1488
W=<worktrees>/p1488-diag
cd $W
git add -N crates/dashc/examples/diag.rs crates/dashscene-gpu/tests/diag_area.rs goldens/dsb unity/com.driftsys.dashscene/Samples~/Showcase/GpuTimeProbe.cs
git diff --binary > $L/patches/p1488-diag-on-c66c3a2.patch
just unity-demo-android 6000.3.23f1 build > $L/apks/build-diag.log 2>&1
cp target/unity-demo-android/Build/DashsceneShowcase.apk $L/apks/unity-diag.apk
cp target/unity-demo-android/editor.log $L/diag/editor-diag.log
python3 - <<'P'
R='unity/com.driftsys.dashscene/Runtime/Resources/Dashscene/'
for f in ('UnlitOverlay','Text'):
    p=R+f+'.shader'; s=open(p).read()
    old='''            float4 DsFragmentStage(DsVaryings input) : SV_Target
            {
'''
    assert s.count(old)==1
    open(p,'w').write(s.replace(old,old+'                return float4(1.0, 0.0, 1.0, 1.0); // probe-1488 diag: constant fragment\n'))
P
git diff --binary -- unity/com.driftsys.dashscene/Runtime/Resources > $L/patches/p1488-diag-const-on-c66c3a2.patch
just unity-demo-android 6000.3.23f1 build > $L/apks/build-diag-const.log 2>&1
cp target/unity-demo-android/Build/DashsceneShowcase.apk $L/apks/unity-diag-const.apk
cp target/unity-demo-android/editor.log $L/diag/editor-diag-const.log
shasum -a 256 $L/apks/unity-diag.apk $L/apks/unity-diag-const.apk
