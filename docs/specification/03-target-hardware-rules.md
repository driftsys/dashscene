# Target-hardware rules

    status  as-built, gardened from the seed document 2026-07-14
    source  docs/archive/2026-07-14-design-1-seed.md §9

Tiling GPUs, GLES 3.2.

    R-T1  One render pass per frame; every mid-frame RT switch is a
          tile-memory flush + resolve. Blurs are the only exception
          and are count-budgeted paint kinds.
    R-T2  Split SDF quads into an opaque core (front-to-back,
          z-tested — hidden-surface rejection kills covered pixels)
          and a thin blended AA fringe. Converts mostly-opaque UI
          from blended overdraw to rejected pixels.
    R-T3  Framebuffer/texture compression on everything the driver
          offers (e.g. UBWC-class).
    R-T4  CPU frame cost = dirty-range instance-buffer upload from
          the rect table + submission. Nothing else.
    R-T5  SDF shader math single-sourced (common include) into both
          painters' shading languages. If engine and native painter
          share the same GLES driver, parity upgrades to "same
          math, one compiler."

**R-T2's intent, and the second mechanism that meets it (story #1450).** R-T2's
intent is that a pixel covered by a later opaque rect is never shaded. Two
mechanisms satisfy it, and a painter may take either or both: the depth-tested
opaque core the rule names, and an occlusion pass over the resolved rect table
before packing, which emits only the visible pieces of each rect and needs no
depth buffer
(`docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`
D4). The depth-tested form was measured on the Pixel 5 on 2026-09-05 and did not
shorten the frame (story #1412). Story #1450 built the pass form on the shared
side: it made each commit cut every rect into the pieces no later opaque core
covers (`crates/dashscene-core/src/occlusion.rs`), and it added
`DsFrame::pieces` to carry them to a host painter. The lean painter and the
Unity painter shade only those pieces, with one exception: on the Unity
painter's `LitOpaque` material class, a frame with a node that class refuses for
its coverage (a corner radius, a clip, a stroke or an opacity below 1) is packed
with every rect whole.

The reading without a device is `crates/dashscene-gpu/tests/shaded_area.rs`: the
area the lean painter's packed quads shade at 2340x1080, with every rect drawn
whole (before) and with the pieces (after), in megapixels:

    scene        before   after    removed   derivation's bound
    surfaces     6.1083   5.3653   0.7430    1.364
    typography   3.2100   2.9323   0.2777    0.450
    layout       5.4616   2.9980   2.4636    2.841

The bound is a derivation made with no device before the pass existed
(`dashscene-v021-lanes/probe-1412/`, outside this repository). The measured
reduction is below it on every scene because the derivation inset each opaque
core by one pixel and applied no corner radius and no clip, while the pass
insets each core by its largest corner radius, at least zero, plus the host's
anti-aliasing band and intersects the result with the core's clip boxes inset
the same way. The Unity painter was read on the Pixel 5 without and with the
pass on 2026-10-11, and presented all three scenes at the panel rate in both
builds, so that reading shows no regression and does not measure what the pass
saves; the lean painter was not read without and with it
(`docs/design/android-toolchain.md`, "The panel rate is reached, and what
stories #1448 and #1450 cost").

Texture policy: GPU-native compressed formats for product assets (ASTC/ETC2
family; single-channel SDF atlases in EAC-R11 — BC formats are desktop-only,
absent on mobile GPUs). KTX2/Basis as the distribution format: UASTC for
quality-critical (transcode to ASTC at install time — no transcoder in the
trusted load path), ETC1S for bulk/disposable content (transcode at prefetch).
Never lossy-compress distance fields (block quantization mangles the field
gradient exactly on glyph and icon edges) — validator error. Memory bandwidth is
typically shared with everything else on the SoC — frugality is systemic, not a
local KPI.

Fixed-target refinement (v0.12): the rule above is written for an unknown-GPU or
genuinely mixed fleet, and stays in force for that case. On a launch fleet whose
GPUs are known at pack time — Qualcomm Adreno (SA8255 HiFi default, SA7255 Lite
default) and Renesas R-Car (PowerVR/IMG cores) — assets ship as native ASTC
directly, with no Basis and no transcode step of any kind. ASTC is a
vendor-neutral bitstream, so Adreno and PowerVR/IMG share one byte-identical
bank per profile. "No transcoder in the trusted load path" is satisfied by
having no transcoder anywhere in the pipeline, not only by moving one outside
the load path. The Basis/KTX2 path above is not replaced: it is the answer for a
target whose GPU is not known at pack time, or for a fleet that must share one
OTA image across GPU architectures with no common native format. Full per-target
codec table and rationale: docs/decisions/native-astc-codec-table.md.

## CPU and GPU presentation (2026-08-29)

The rules above constrain the GPU and say nothing about CPU parallelism. Issue
#1270 was filed because nothing recorded it and several accepted decisions
assume an answer — `docs/decisions/unity-painter-uses-brg.md` argues partly from
the Burst-job path, and the frame lease in
`docs/decisions/the-frame-crosses-under-a-lease.md` exists so several workers
can read the committed tables without a copy. Both arguments need more than one
core to be reasons rather than merely true statements.

**The deployment is two tiers of real Qualcomm silicon, ruled by the owner on
2026-08-29.** The two tiers are:

1. **An SA7255P-class tier.** The owner states that the device attached on
   2026-08-29 — a Pixel 5 (`redfin`, Snapdragon 765G, Adreno 620, 8 cores) — is
   power-equivalent to an SA7255P, and that devices of that class are a
   deployment target. The equivalence is the owner's ruling, not a measurement:
   a Pixel 5 is a phone, and no SA7255P has been attached.
2. **SA8255P.**

That matches the fleet `docs/decisions/native-astc-codec-table.md` already names
— SA8255 the HiFi default, SA7255 the LoFi default.

**It is not a single-core VM, and it is not virtualized.** Those were the two
possibilities #1270 was filed against, and the ruling excludes both. So the
Burst-job rationale and the frame lease keep the reasons they were ratified on,
and the third unknown that issue raised — what GPU a virtualized target would
present — does not arise: these are Adreno parts, and `measure/android/run.sh`
reads the adapter on every bundle.

**No core count has been read on either board.** What exists is a stand-in: a
Pixel 5 (`redfin`, Adreno 620) reported **8 cores present and 8 online** on
2026-08-29, from `/sys/devices/system/cpu/present` = `0-7` and `.../online` =
`0-7`. The capture is
`docs/archive/2026-08-29-v021-device-phase2/environment-with-cpu.md`. That is a
phone, and the equivalence to the SA7255P tier is the owner's ruling rather than
a measurement, so it bounds nothing on its own. A board reading needs no new
apparatus: `ds_environment` in `measure/android/lib.sh` records `cores present`
and `cores online` in every bundle's `environment.md`, so one
`measure/android/run.sh` on an attached board records it.

Both numbers are kept because they answer different questions. `present` is what
the board has; `online` is what it was willing to run when the bundle was taken.
`nproc` and `/proc/cpuinfo` report only the online set, and Android parks cores
for power at any moment, so either alone understates the hardware.
