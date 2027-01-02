# The thread of Unity's culling callback on Android

Measured for issue #1346 on 2027-01-02, on a Pixel 5. See
[the technote](../../technotes/unity-toolchain.md), "On Android". `probe.patch`
was applied to `6fd7d8a2` and never merged; the player was built with
`just unity-demo-android 6000.3.23f1 build`.

## Contents

    probe.patch    the probe in `BrgPainter.cs`, and the `-cull-lit` launch option
    overlay.log    the launch with the showcase's own material, `UnlitOverlay`
    lit.log        the launch with `-cull-lit`, which selects `LitOpaque`

Each log holds the lines of one launch that the probe wrote, and the player's
own lines for its build, graphics device and drawable. The steps were sent with
`adb`, in this order: three entry changes, a rotation to landscape, a rotation
back, the home key, and a start that resumed the player. The logs do not name
them.

An earlier build of the probe is not here. It reported only from `Draw`, which a
settled scene does not call, so it had no line after the scene settled and could
not cover the rotation or the resume. Its counts also showed no other thread.
