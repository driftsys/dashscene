# The Android toolchain, and the D3a probe

    status  as-built at story #839 (v0.19, epic #833), and **the D3a
            measurement is taken**: 2026-08-17, on a Pixel 5, under "What the
            device measured" below. That section is the evidence #885, #842 and
            #1128 close against; whether they are closed is the tracker's to
            say, and this record does not assert it. The emulator figures
            elsewhere in this file are kept as emulator figures and are
            labelled as such.
    source  story #839, and story #1229 for the apparatus that took the
            measurement
    why     [`../decisions/host-integration-in-three-layers.md`](../decisions/host-integration-in-three-layers.md)
            carries the decisions; D3a is the one this record exists to serve.

Android was at zero before this: no target triple, no toolchain, no CI job, and
no FFI beyond `dashpaint-abi`'s boundary-B gate.

## The toolchain

One target, `aarch64-linux-android`. Nothing else, because nothing needs it: an
Apple-silicon emulator is arm64 too, so one triple serves both a device and the
emulator, and a second is added when something asks for one.

**Plain `cargo build --target`, with the NDK's clang wired from the
environment.** Not `cargo-ndk`. Every other target in this repository is built
with plain cargo — `just wasm`, `wasm-painter`, `wasm-host` are all one cargo
line — and a wrapper would be the only one of its kind, to save three exported
variables.

**The NDK is a documented prerequisite, not something `bootstrap` installs.**
The same trade `web-build` makes for `wasm-bindgen-cli`: it is large, one target
needs it, and every clone paying for it would be the wrong cost. `just android`
discovers it and prints the `sdkmanager` line when it is missing.

Discovery order is `ANDROID_NDK_HOME`, then `ANDROID_NDK_ROOT` — the name
GitHub's runner images set, which is what lets one recipe serve CI and a
workstation — then the highest-versioned directory under the SDK's `ndk/`.
Highest rather than first, so a machine holding several does not silently pin
the oldest by sort order. The `llvm/prebuilt/*/bin` glob absorbs the host tag,
which is `darwin-x86_64` on Apple silicon and `linux-x86_64` on a runner.

**The three exported variables are written once**, in a `_android-env` recipe
that prints them for `android`, `android-lint` and `android-probe` to `eval`.
They were inlined in each of those three until issue #1101, so adding a fourth —
`RANLIB_aarch64_linux_android`, say — was three edits, and a partial one failed
only on `android-probe`, the recipe that needs a device and therefore runs least
often. `_android-env` also checks that the NDK actually ships a clang wrapper
for the API floor below, which `_android-ndk-bin` does not: it guarantees the
directory, not the per-level wrapper inside it.

### The API floor

`ANDROID_API` in the `justfile`, currently **33**. A floor rather than a target
— the oldest device the artifacts will load on.

It was **26** when this record was written, and this paragraph said so for two
stories after it stopped being true: story #862 raised it to 33 and changed only
the `justfile`, so the number here was stale from the moment it landed. Nothing
failed, because no test reads a sentence.

**The floor is 33 because of one function.** `AChoreographer_getInstance` is API
24, but `AChoreographer_postVsyncCallback` — the one carrying a frame timeline —
is `__INTRODUCED_IN(33)`, and D6 puts vsync on the native side. At this floor it
is reachable **unconditionally**: no runtime API guard, and no
`postFrameCallback64` fallback branch. That is the whole consequence of the
choice, and `crates/dashscene-android/src/host.rs` depends on it.

The floor was set against the **target fleet** rather than against Play, which
gates `targetSdk` and sets no minimum.

## What builds

`just android` cross-compiles `dashscene-gpu` — the painter, the whole of what a
host draws through. It compiled without a source change, pulling in `ndk-sys`,
`jni-sys`, `gpu-allocator` and `wgpu-core-deps-windows-linux-android`, so wgpu's
Android backend support needed nothing from this repository.

The CI job `android-build` runs that, the C ABI's conformance check,
`just android-apk`, and `just android-lint`, in that order, after
`just harness-tests`.

`android-lint` is clippy on the same triple — and, since issue #1109, the
intra-doc-link pass for it as well, because a `cfg(target_os = "android")` item
does not exist in the host build that `just doc-links` documents. It was added
at issue #1086 because `just android` is `cargo build`: the platform half of
`dashscene-android` and `demo-android`'s JNI half compiled in this job without
ever being linted, the gap `just wasm-lint` closed for wasm32 at PR #907. It
runs **last** because it is `-D warnings`, and a lint that goes red must not
take the header-conformance check down with it. That used to mean a lint
arriving unannounced from a stable release; since `rust-toolchain.toml` pinned
the compiler it means one arriving at a deliberate bump, which is when the
ordering earns its keep.

`just android-apk` packages both hosts' APKs and is the only **gate** that
compiles this repository's Java against the Android SDK. Before that recipe,
nothing scheduled a Java compile: the harness `build.sh` was reachable only
through `android-splitscreen`, which runs it before its device check but which
nothing runs automatically, and `demo-android`'s script had no caller at all, so
its two files had been compiled by no one (issue #1030). CodeQL's `java-kotlin`
analysis does run on every pull request, but it analyses without a full compile
and does not fail on an unresolved symbol.

It also runs `just android-activity-tests`, which compiles both activities
against stub Android classes and drives their surface callbacks on a JVM (issue
#1215). That pins which exit marker each sequence of callbacks logs, including a
start that fails, which no device run produces on demand. It does not say which
sequences Android sends.

It still measures nothing about a device. A runner has no device and no GPU, so
nothing there can measure D3a; a job that appeared to would be the
`t2-check-has-no-teeth` failure the v0.13 tiering exists to remove. Packaging an
APK is a compile check and is not a claim that it runs.

## The host, added at story #841

`crates/dashscene-android` is the Android integration surface, and the first
host to sit **on** `dashscene-ffi` rather than beside it: it drives the C ABI
through its own entry points as a C caller would, which is what D2 says every
platform host does. Driving it that way is also what established the ABI was
sufficient for layer 0 **in its runtime-draws form** — the form D1 states this
host in, and since 2026-08-18 not the only one — and that it was not quite.
`ds_runtime_detach_surface` was added there, because D4 needs a call that drops
the surface and keeps the document, and freeing the whole runtime would drop the
document with it.

Two threads, and the split is D4's and D6's between them. The **UI thread**
receives the lifecycle callbacks and is the only one that may call
`ANativeWindow_fromSurface`, which needs a `JNIEnv` and a live `jobject`. The
**render thread** prepares a looper, takes vsync from
`AChoreographer_postVsyncCallback`, and owns the runtime — so the thread that
draws is the thread that built the device.

**The destroy handshake is a type on no Android API**, deliberately. `Handshake`
uses two threads and a flag, and is compiled on every target, so `cargo test`
can assert the ordering `surfaceDestroyed` depends on. Everything else in the
crate is behind `cfg(target_os = "android")` and no test can reach it — the same
reason `dashscene-web` keeps its `fetch` and `shown` modules outside the
`wasm32` half.

### What ran, and on what

**On the automotive emulator, 2026-08-09. This is interim evidence and is not
the D3a measurement**, for the reason the section below gives: the only
painter-capable adapter there is a CPU rasteriser.

- A compiled `.dsb` drew, at `1408x483` and again at `792x1099` after a
  rotation. The vsync loop reported its first callback and its first frame.
- **Backgrounding** and **rotation** each ran the destroy handshake, and the
  thread ids in logcat show the ordering: the UI thread entered, the render
  thread detached and freed, and only then did the UI thread return. The UI
  thread was blocked for **80 ms** on a release build — 27 ms on the
  split-screen transition — and the first teardown of a debug build took 1.15 s.
  `crates/dashscene-android/src/handshake.rs` carries the same three figures
  beside the reporting interval they set. Neither crashed, and re-attach built a
  fresh render thread each time. That block is a whole runtime teardown rather
  than just a surface drop, which is issue #872.
- **Split-screen was not exercised on this image.** It declares no multi-window,
  freeform or split-screen feature at all — `pm list features` returns none and
  `ro.build.characteristics` is `automotive` — so the third of D4's three cases
  needs a different emulator image. It does not need different hardware, which
  this record claimed until 2026-08-15: the case was run on 2026-08-14 against a
  handheld image, and the harness entered the destroy handshake and never
  returned — the observation issue #960 was filed on, and **not what that issue
  is**: its own 2026-08-14 correction re-scoped it and the owner's ruling of
  2026-08-23 settled the scope as the debug attach, leaving the handshake case
  to #874. The recipe that runs it is `android-splitscreen`, and it asserts on
  the markers `HarnessActivity` logs. Since 2026-08-15 the completion marker is
  logged only inside the `handle != 0` guard, and a third marker names the case
  where no runtime handle was obtained; a device that could not be obtained is
  not that case, because it returns a non-zero handle. **`nativeIsRunning` does
  not answer it either**, which this record said until 2026-08-15: it reports
  `Handshake::is_running`, true for `Starting` as well as `Running`, and the
  render thread reports `started()` only once its attach has returned — so a
  thread wedged inside an attach answers `true`, the same answer a drawing loop
  gives. What does answer it is the pair of markers around the attach **read
  together with the failure line**, which is a three-way reading rather than the
  two-way one this record carried until issue #1080: `attaching a WxH surface`
  is written before every acquisition, `attached` after every one that
  succeeded, and `attach failed:` or `could not rebuild the surface:` after one
  that finished and failed. Only `attaching` followed by none of the three is
  the wedge. Reading "no `attached`" on its own as a wedge calls every failed
  attach one, which is the same shape of wrong advice #1080 was filed to remove.
  The `android-splitscreen` recipe named `nativeIsRunning` in two comments until
  PR #1098 corrected them under #1080. The v0.19 driver prompt asserted the
  emulator could exercise all three cases; for this AVD that is false.

  **The measurement that explains it, taken 2026-08-15 (issue #960).** The
  attach never returned because the build was unoptimized, not because the
  emulator cannot run this path. Cold launch to first frame, same emulator:
  **0.74 s for a release build**, and **over 218 s for a debug one**, abandoned
  before it completed. `just android` builds debug and `android-splitscreen`
  packages what it built, so a run that names no profile uses the slow build.
  **Not "every run", which this sentence said until 2026-08-23**: `_apk-harness`
  honours `DASHSCENE_ANDROID_PROFILE`, and the passing split-screen run is the
  one that sets it to `release`. It is the same claim issue #1187 corrected in
  `handshake.rs`, in a third copy that correction did not reach. With a release
  library the split-screen case passes end to end and the handshake completes in
  **27 ms**. That 218 s was abandoned rather than bounded; "The debug attach on
  the automotive image, bounded" below re-derives it on the same image and the
  same GPU mode with the wait instrumented.

  **That run also needs the emulator started with `-gpu host`** (issue #1158,
  measured 2026-08-16, **on the API 35 `medium_tablet` image and the harness
  run** — see "The debug attach on the automotive image, bounded" below, where
  the automotive image in default mode gives the painter a SwiftShader device
  and draws). Under the default GPU mode there the painter cannot obtain a
  device — `Failed to open rendernode` — the harness draws a black frame, and
  the same release library fails at `assert-drew` instead. So the release build
  is necessary and not sufficient, and the sentence above holds only with the
  flag. `just android-probe` reports what the painter's own `request_device`
  gets on the attached adapter, which is the cheap way to check the mode before
  a ten-minute run.

A static document draws once and then stops, which is the idle skip working: the
generation does not advance, so no frame is worth drawing. Nothing about frame
_rate_ can be read from this, and nothing here says Android works.

### The harness that ran it

`crates/dashscene-android/harness/` — a manifest, three Java files under
`java/`, a `build.sh`, and the device-free tests over them. **Not Gradle**, and
the same trade this record already makes for plain `cargo build --target` over
`cargo-ndk`: Gradle would be a second build system plus a Kotlin toolchain, to
produce an APK whose whole content is one manifest, three Java files and a
shared library. `aapt2`, `javac`, `d8` and `apksigner` do it directly.

**What that chain is pinned to, and what it is not** (issue #1058). The SDK's
build-tools are discovered rather than pinned — highest installed, filtered to
release versions, because `sort -V` puts `36.0.0-rc3` after `36.0.0` and a
release candidate was therefore preferred to every release. The **JDK is
pinned**, at temurin 21 in `android-build`: both scripts hard-code
`javac --release 17`, which is the class-file level `android.jar` and `d8`
accept, and that is a separate question from which JDK compiles them. The
image's default `JAVA_HOME` has moved repeatedly, and a gate that takes it from
the image is a gate whose toolchain changes without a commit.

**The library it packages is named, not searched for** (issue #1057).
`DASHSCENE_ANDROID_PROFILE`, defaulted to `debug` because that is what
`just android` builds. Both scripts used to prefer a `release` library when both
existed, so a machine that had ever built `--release` for this triple packaged
the older artifact — an APK shipping a library that predated the change under
test, reported as a successful build.

`javac` and `d8` are each given the file list through an `@argfile` rather than
through `find -exec ... +`, which batches by `ARG_MAX`: a second `d8` batch
re-invokes it with the same `--output` and only the last batch survives. Every
`classes*.dex` is staged, not the first, so a multidex build cannot lose one.
The APK is then checked to carry the dex and the shared library, and verified
with `apksigner`, before the intermediates are removed — packaging that dropped
an entry otherwise yields an APK that installs and throws
`ClassNotFoundException` at launch.

It is a **lifecycle harness and not the demonstration**. Story #842's
`demo-android` is that, and it cannot be reached by shipping the showcase as a
`.dsb`: the showcase animates by writing a named signal and, in one scene, by
switching a variant, and no committed `.dsb` carries a signal, a binding row or
a variant table (issue #617). The C ABI has no builder entry point either — that
is layer 2, D8 — so a host that wants a scene built in code links the crates
directly, as `demo` and `demo-web` do.

One trap the harness hit, recorded because the failure is silent: a debug
keystore regenerated on each build signs each build differently, and Android
then refuses the update with `INSTALL_FAILED_UPDATE_INCOMPATIBLE` while the
device goes on running the **previous** build. A test then reads as a working
build that ignores its own changes. The keystore lives outside the directory the
script wipes.

## What the device measured

    status  taken 2026-08-17 with `just android-measure` (story #1229's
            apparatus). **This is a device measurement**, and it is the first
            in this project. It is the evidence #885, #842 and #1128 asked
            for; a record does not close a ticket.

**The device.** Google Pixel 5 (`redfin`), Android 14 / API 34, `arm64-v8a`,
over USB. Adreno 620 — a **tiling** GPU, which is the class R-T1's tile-memory
argument is about, and the reason the render-target figure below could not have
come from a desktop.

It is one mid-range 2020 handset and not the target fleet. Every number here is
a number about **this** device: the shape of the answers is what generalises,
not the values.

### D3a — the Vulkan measurement (#885)

`just android-probe`, which is the painter's own `request_device` replicated:

    adapter 0  Vulkan, Adreno (TM) 620, IntegratedGpu
               driver Qualcomm Technologies Inc. Adreno Vulkan Driver
                      (build 4783c89, 2020-11-30, EV031.31.04.01, QPR2)
               max_storage_buffers_per_shader_stage 32
               device request OK

    adapter 1  Gl, Adreno (TM) 620, IntegratedGpu
               driver OpenGL ES 3.2 V@0490.0 (GIT@4783c89)
               max_storage_buffers_per_shader_stage 4
               device request OK

**D3a's risk does not materialise on this device, and the GLES row is the more
interesting half.** The painter asks for `downlevel_defaults`, which allows four
storage buffers per stage, and it binds four in the fragment stage — so it has
no headroom there by construction. Vulkan offers **32**, eight times what is
asked. The GLES 3.2 adapter offers **exactly 4** and therefore also passes: the
painter fits it with nothing to spare, and one more fragment-stage storage
buffer would put this device's GLES path outside the contract.

That is the opposite of the emulator, where the GLES translator was 3.0 and
reported **0**. Both are correct: shader storage buffers arrived in GLES 3.1.

**What this still does not cover** is unchanged and is the list under "What is
not measured": which adapter a host picks, whether a surface offers a format the
painter can blend in, and everything after the device request. What the frame
measurements below add is that on this device a real host got past all three —
they were taken through `SurfaceRenderer::for_android_ndk` on a live surface.

### Frame costs (#842)

`demo-android` running each showcase scene under its own `pulse`, **release**
build, three reported samples of 240 drawn frames per scene, at **2340x805**:

    scene       tick   draw mean   p50    p95    max    fps if unpaced   cpu
    surfaces    1.05   26.4-27.6   24.5-26.4   47-60   75    ~35         37%
    typography  1.50   14.6-15.1   11.6        ~19.6   54    ~62         35%
    layout      1.08    5.4- 8.4    4.6- 5.9   11.5-14 31    105-155     15%

`max` excludes each scene's first sample, whose maximum is pipeline warm-up —
227 ms for `surfaces` and 160 ms for `typography`, against p50s of 25 and 12.
The instrument reports per sample and the table is not averaged precisely so
that warm-up is visible rather than folded in.

**Read against a 16.67 ms budget** — a 60 Hz budget. Since 2026-09-04 there is
one for this device at its native drawable
(`docs/decisions/the-gpu-frame-on-the-target-device-is-budgeted.md`), read from
the compositor; this table, at 2340x805 and a per-frame report, is not what it
is read against, and no budget exists for a display class — nothing in the
specification pins display geometry, and #549 is open against exactly that:

- `surfaces` spends about 25 ms at p50 and reaches 60 at p95.
- `typography` spends 11.6 at p50 and 19.6 at p95.
- `layout` spends 4.6.

**None of those is a statement about whether the device can hold 60 Hz, and an
earlier revision of this section said they were.** It argued that `surfaces`
"does not hold it" because `fps_if_unpaced` of ~35 showed "real work rather than
the idle skip". That argument does not survive the split below: `fps_if_unpaced`
sums tick, paint and present, and present is mostly **waiting** on the swapchain
— so the figure counts blocking as work, and a scene that presents in 2.5 ms
when unblocked can report 35. The compositor's own count over the same host is 5
missed frames in 532.

What the figures above are is **wall-clock per drawn frame from the combined
instrument**, useful for ranking the three scenes against each other and not for
judging a budget.

**The solve is not where the time goes**, which does survive: `tick` is 1.0-1.7
ms against 5-27 ms of everything else. Where the rest goes needed the split to
answer, and the answer is not the paint path — an earlier revision said "the
paint path is the whole question" and the split measured paint at 0.01-0.10 ms.

**Orientation changes the workload materially**, which is worth recording
because it is not a fill-rate story. The same three scenes in portrait at
1080x~2000 — _more_ pixels than 2340x805 — measured `typography` at 3.8-4.3 ms
against 14.6-15.1 in landscape, a 3.5x difference on fewer pixels. A wider box
lays out more text. Any frame figure from this host has to name its extent, and
a set taken across mixed orientations cannot be compared.

### Where a frame's time actually goes (2026-08-17, later the same day)

**The figures above come from an instrument that timed `paint` and `present`
together, and that turned out to hide the answer.** `demo-android`'s instrument
now times them apart, and the numbers below are from the split one — at
1280x445, release, on the same Pixel 5. Both sets are real; they are reported
separately because the line format differs and mixing them would be comparing
two instruments.

    scene       tick   paint mean/p50   present mean/p50/p95/max   glyphs   cpu
    surfaces    0.25   0.03  0.03       11.7  11.9  12.8  21.7     32       18%
    typography  0.36   0.09  0.09        7.2   9.4  10.7  14.0     446      14%
    layout      0.18   0.01  0.01        7.1   9.6  10.9  17.5     0         8%

**Three findings, and two of them retract an earlier reading in this record.**

**Text is not expensive.** `typography` draws **446 glyphs** and `layout` draws
none, at the same extent in the same run: 0.09 ms of paint against 0.01, and no
measurable difference in present. An earlier reading here — that `typography`
cost 7 ms more than `layout` and that text was therefore the dominant
per-element cost — was an artifact of one combined timer, and it is withdrawn.

**This project's own instance packing is not expensive either.** `paint` is
**0.01 to 0.10 ms** across all three scenes. Whatever a frame costs, it is not
the packing.

**`present` is mostly pacing, and a second run proved it.** Across scenes it
looked like a flat floor — 9.6 ms for thirty rects and no text, 9.4 ms for 446
glyphs, 11.9 ms for the stress scene — and a cost that barely moves across
frames that different is not content cost. Its **mean sits below its median**,
which is a bimodal distribution rather than a floor.

The confirmation came from repeating the run: `layout` reported **present p50 of
2.86 and 2.52 ms** in two of three samples and 10.08 in the third, in one
capture, at one extent, on one process. **The same scene presents in 2.5 ms when
it does not block and 10 ms when it does**, so the 9-10 ms is not work — it is
waiting, and `layout`'s real cost is at most 2.5 ms.

The compositor agrees from the other side: over a 15 s window it counted **532
frames and 5 missed — 0.94%**. A frame path that misses one deadline in a
hundred is not one that is short of GPU time.

**The split between GPU work and waiting was open when this section was written,
and it is still open for the frames in the table above.** Wall-clock around
`present` cannot separate them. The section below prices GPU work on this
adapter, but it does not decompose these rows: it runs at a different extent
(1280x720 against 2340x805, on a record whose own finding is that cost is
fill-rate-bound), on a different scene (solid quads rather than the showcase's
text, which that section says it does not price), and offscreen rather than to a
live surface. What it lifts is the earlier bar on saying anything at all about
GPU cost on this device; what it does not do is subtract a term from these
measurements. The route this paragraph named at the time — the vendor-neutral
Perfetto configuration plus Adreno counters — **was tried and does not work on
this device**; what replaced it is timestamp queries inside the painter. "What
the GPU costs" below carries both the result and why the prescribed route was
abandoned.

**Read against a CPU budget**, which is the one thing these numbers do support:
the app's own per-frame CPU is `tick + paint`, so **0.19 ms for `layout`, 0.45
ms for `typography` and 0.28 ms for `surfaces`** — the sums of the table's own
two columns, which an earlier revision got wrong for `typography` by carrying
run 1's terms against run 2's table.

### What the GPU costs (2026-08-18)

`crates/dashscene-gpu/examples/gpu_time.rs`, built with the `gpu-timing` feature
and run by `just android-gpu-time`, brackets the frame's command encoder with a
wgpu `QuerySet` and converts the two timestamps with `get_timestamp_period()`.
The Adreno 620 offers `TIMESTAMP_QUERY`, `TIMESTAMP_QUERY_INSIDE_ENCODERS`,
`TIMESTAMP_QUERY_INSIDE_PASSES` and `PIPELINE_STATISTICS_QUERY` —
`just android-probe` prints all four — so the figures below are the device's own
GPU clock rather than wall-clock around a submit.

Offscreen at 1280x720, release, 60 frames per row after 10 discarded:

    rects  layers    gpu min ms   gpu p50 ms   gpu max ms
        0       0         1.805        4.083       19.906
        8       0         3.144        6.714       43.168
       32       0         7.105        7.480       25.525
       32       1         7.983       10.086       38.359
       32       4        10.632       10.879       74.527
       32       8        14.172       17.816      106.760

**Only the minimum reproduces, which is why every reading below uses it.** The
sweep has been taken three times, from three builds of the probe. They are
lettered **A**, **B** and **C** here, because this record already uses "run 1"
and "run 2" further down for the two archived capture bundles — neither of which
holds any GPU output.

- **Sweep A** produced the table above, from the first build that measured.
- **Sweep B** followed a refactor later in the same session.
- **Sweep C** was built from the tree at `747e1093`, the commit that introduced
  this section.

Their minima, in milliseconds, and the worst spread on each row:

    row     sweep A   sweep B   sweep C   worst spread
    0/0       1.805     1.804     1.805          0.001
    8/0       3.144     3.144     3.145          0.001
    32/0      7.105     7.104     7.105          0.001
    32/1      7.983     7.980     7.983          0.003
    32/4     10.632    10.641    10.629          0.012
    32/8     14.172    14.156    14.162          0.016

**Within 0.016 ms on every row.** Sweep C, the one from the tree named above,
sits closer still: its largest deviation from the table is 0.010 ms, on the last
row, and three of its six rows are identical.

**Neither the p50 nor the max column reproduces, and nothing here is drawn from
either.** Row one's p50 reads 4.083, 2.814 and 2.254 ms across A, B and C, and
row five's 10.879, 23.759 and 16.960 — a factor of 2.2. The max column moves
further: row one is 19.906, 4.086 and 4.086. Both record what else the device
was doing. They are printed because a row whose minimum and maximum differ by a
factor of 11, as row one's do in sweep A, is a row worth distrusting.

**Provenance, stated exactly.** The table is sweep A's, and sweep A predates the
revision that added the `DS_GPU_FRAMES` and `DS_GPU_WARMUP` overrides and made a
failed map retire the instrument rather than abort the process. Neither change
touches the path a successful frame takes — the same encode, the same wait, the
same strict `>` on the pair — and the defaults are unchanged at 60 and 10.
**Sweep C reproduces the table from the tree named above; it did not produce
it**, and this record claims only the former.

Sweeps A and B were built from revisions that exist in no pushed ref, because
the pull request carrying them landed squashed. Sweep C is the only one
reproducible from history.

**No raw output is committed for any of the three**, which every other device
measurement in this record has — issue #1254. The figures above are hand
transcriptions until that is fixed, and `measure/android/run.sh` already writes
`gpu-time.txt` into the evidence bundle, so the next device contact can capture
one with no code change.

**The recipe's forwarding is verified.** A separate invocation with
`DS_GPU_FRAMES=5 DS_GPU_WARMUP=2` printed "5 frames per row after 2 discarded",
so both variables reach the device through `adb shell` — a path that had landed
on `main` verified only by `bash -n`. With neither set the recipe passes empty
strings, and `read_usize` in `gpu_time.rs` returns the defaults; the shell does
not do that, and the same guard is what makes an explicit `0` fall back rather
than measure nothing.

**One path is still unexercised on hardware** — issue #1255. The marker on a
partial row, printed as `(N of M frames read back)`, has never fired, because no
sweep has read back fewer frames than it asked for.

**The `0 rects` row is not an empty frame.** The probe's scene always lays a
full-screen background quad, so row one is one 1280x720 quad and the `rects`
column counts what is drawn on top of it.

**The cost is fill rate.** Reading the minima against the area each row shades —
the background quad is 0.9216 Mpx, each content rect is 300x300 px, and every
rect is fully inside the target at both counts:

    row                     shaded area    gpu min    ms per Mpx
    one full-screen quad     0.9216 Mpx    1.805 ms          1.96
    plus 8 rects             1.6416 Mpx    3.144 ms          1.92
    plus 32 rects            3.8016 Mpx    7.105 ms          1.87

**1.87 to 1.96 ms per megapixel over a four-fold range of shaded area**, and
that is the rate of **one pipeline**, not of the GPU — see the layers below,
which shade through a cheaper one.

The instance count moves 1 to 9 to 33 across those rows while the per-megapixel
figure does not, so what a frame pays for is fragments shaded rather than
instances packed. **The draw-call count does not move at all**: with solid paint
and no groups, `draw_runs` takes its early return and each of these three rows
encodes exactly one `pass.draw`, as `Renderer::last_draw_runs` documents ("One
for an ordinary frame"). An earlier revision of this paragraph claimed draw
calls moved with the rest, which was wrong and, if it had been true, would have
left the reading ambiguous between per-call and per-fragment cost. One draw call
throughout is what removes that ambiguity.

**A render-target layer costs 0.88 ms, and that figure does not vary with the
layer count**: 0.878 ms for one layer, 0.882 for each of four, 0.883 for each of
eight. Two 320x320 quads account for 0.2048 Mpx of it, about 0.39 ms at the rate
above; **the remaining 0.49 ms is a residual over three terms, not a blit rate**
— and it is the reason the fill rate above is a property of one pipeline rather
than of the device. A full-target composite shaded at the SDF pipeline's 1.9 ms
per megapixel would cost about 1.75 ms on its own, which is twice the whole
per-layer figure. It does not, because the composite is a different and much
cheaper pipeline: `self.composite_pipeline`, one textured quad, against
`self.pipeline`'s analytic SDF evaluation. Each layer pass is a `LoadOp::Clear`
and a `StoreOp::Store` over a full-extent target, so that 0.49 ms covers a
full-target clear, a full-target store — the tile-memory traffic R-T1 and Q-6
exist to price — and the composite draw. Divided by the target's 0.9216 Mpx it
is 0.53 ms per megapixel for the three together, which is usable for planning
and is **not** a measurement of the composite alone. Separating them needs a
sweep that varies one at a time.

What is established rather than inferred is that the pass is full-extent:
`crates/dashscene-gpu/src/render.rs` draws one quad over the whole target per
layer, and its own "Why full extent, and one per layer" records the choice.

**Why not Adreno counters, which this record previously prescribed.** Three
routes were tried on this device and all three are closed to a retail build with
no `su`:

- `adb shell perfetto --query` lists the registered data sources, and
  **`gpu.counters` is not among them**. This device's `traced_probes` exposes no
  GPU counter producer.
- The `kgsl` and `dma_fence` ftrace tracepoints **exist and do not enable**.
  `measure/android/perfetto-attribution.pbtx` requests them by name, and a 20 s
  trace taken while the painter drew recorded **zero** events from either group
  against about 75 000 `sched_switch`.
- `/sys/class/kgsl` is **refused to the `shell` user**.

Timestamp queries are what remains for the lean painter, and they sit inside the
painter rather than beside it — which is why the `gpu-timing` feature exists
rather than a second Perfetto configuration.

**What this excludes: the swapchain.** The probe is offscreen and windowless, so
no image acquire and no present fall inside the timestamps. That is the point of
it. Those terms are what the windowed measurements earlier in this section
already contained, and this is the term they did not.

**What it still does not settle.** The 1.9 ms per megapixel is measured on rows
that shade through the SDF fragment path with solid paint and no texture
sampling, so that rate prices neither the glyph atlas path nor a gradient. The
three layer rows are not among them: each adds one composite pass per layer that
binds the layer texture and samples it, through a different pipeline — which is
why the per-layer figure is quoted separately and never at the SDF rate. It is
one adapter. And because it is offscreen, it cannot be added to the windowed
figures above to produce a frame total — the two share no common frame.

### Q-6 — the render-target budget (#1128)

`just android-layer-cost`, sweeping 0 to 12 mid-frame render-target switches at
1920x1080 offscreen, 120 frames per point after 5 discarded:

    run 1   +1.9526 ms ± 0.2919 ms (1 s.e.), 13 points, residual 3.6228 ms
    run 2   +1.7676 ms ± 0.3801 ms (1 s.e.), 13 points

**Two independent runs, agreeing inside their own error bars**, which is what
makes this figure worth quoting at all — the probe reports an uncertainty
precisely so a second run can be checked against the first rather than replacing
it.

The slope is **6.7 standard errors** in run 1 and **4.7** in run 2, against a
threshold of three, so both are measurements rather than noise. An earlier
revision said "a factor of about seven", which conflated the slope's size in
standard errors with its ratio to the threshold — that ratio is 2.2 and 1.6 —
and quoted only the better of the two runs. The same probe on an Apple M3
reports **0.20-0.43 ms**, so a tile-based deferred renderer pays roughly five to
ten times what an immediate-mode desktop GPU does for the same switch — which is
the R-T1 argument, measured for the first time.

**The constant does not change, and this is why.**
`dashscene_validator::RENDER_TARGET_BUDGET_PLACEHOLDER` is a **count**, and what
was measured is a **cost**. Turning one into the other needs a frame budget for
a display class, and this project deliberately has none: no display geometry is
pinned (#549), so any count written here would be derived from an invented
budget. The one-device budget of 2026-09-04
(`docs/decisions/the-gpu-frame-on-the-target-device-is-budgeted.md`) is a budget
for the Pixel 5 at one extent and derives no count for the class. What the
measurement does settle is the shape of the answer:

- **A fixed count cannot be right at any value.** 1.95 ms is a cost per switch
  at one resolution on one GPU; the affordable number of switches is
  `budget / cost`, and both terms are properties of the target rather than of
  the document.
- **Eight is not conservative.** At this cost eight switches is about **15.6
  ms** — a whole 60 Hz frame before anything else is drawn. If the placeholder
  was ever read as "eight is fine", that reading is now measured to be wrong.
- **`paint.render-target-budget` stays a warning**, for the same reason: an
  error would enforce a threshold nobody has derived. It becomes an error when a
  display-class frame budget exists to derive one from; the one-device budget of
  2026-09-04 is not that.

### The per-kind sweep (#1413, story #1449)

What one **shaded** pixel costs, kind by kind, on the Pixel 5 over Vulkan. The
instrument is `gpu_time.rs`'s shape with a per-kind scene, kept off the branch
under `driftsys/dashscene-v021-lanes/probe-1449/` as `overdraw.rs` was under
`probe-1403/`. Every row draws **32 tiles of 250x250 = 2,000,000 shaded pixels**
at 1280x720, so the fragment stage is entered the same number of times for every
kind and the difference between rows is what one entry costs. The tiles overlap
— 2 Mpx does not fit in a 0.92 Mpx target — and overdraw is identical for every
row, so it cancels. Each row reads one frame back and asserts a floor of inked
pixels **before** timing anything, so a kind that draws nothing cannot be
recorded as a fast one.

`Adreno (TM) 620 | backend Vulkan`, 60 frames per row after 10 discarded, `p50`
in milliseconds and `ns/px` over the 2,000,000 shaded pixels. **Two independent
runs of each build**, which is what makes these worth quoting at all — the rule
Q-6 above states. They agree to within 0.3 % on every row, so one run is shown
and the second is reported as its own line below.

    kind      before p50   before ns/px   after p50   after ns/px   change
    solid          5.612         2.8059       3.753        1.8763   -33.1 %
    linear        13.178         6.5891       4.874        2.4371   -63.0 %
    radial        13.497         6.7484       4.903        2.4514   -63.7 %
    stroke         5.075         2.5376       5.054        2.5272    -0.4 %
    glyphs         5.749         2.8746       5.615        2.8074    -2.3 %

    run 2, before   solid 5.606  linear 13.182  radial 13.498  stroke 5.062  glyphs 5.745
    run 2, after    solid 3.764  linear  4.877  radial  4.903  stroke 5.067  glyphs 5.621

`before` is a build of **a9adba8**, the commit story #1449 branched from;
`after` is its head. Both were built and pushed before either was run, so no
device state moved between the two readings.

**The sweep required the gradient fast path, and only it.** The rule, from the
"Done when" list of issue #1413, is that a kind above **twice** the solid rate
gets a fast path. Before: linear **2.35x** solid and radial **2.41x** — both
above it. Stroke at **0.90x** and glyphs at **1.02x** were not, and neither was
given a fast path. After, the two gradient kinds sit at **1.30x** and **1.31x**.

**The `x solid` ratios of the untouched kinds RISE, and that is the denominator
moving.** Stroke goes 0.90x to 1.35x and glyphs 1.02x to 1.50x while their
absolute cost is flat to within 2.3 %. Read the `ns/px` columns, not the ratios,
for whether a kind got faster; the ratio column answers a different question,
which is the one that rule is phrased in.

**What the solid row's 33 % is, and what this sweep cannot separate.** The solid
scene reaches two of this story's three mechanisms at once: the plain-fill early
out, and a kind set of neither-clips-nor-strokes that compiles the clip loop and
the stroke arm out of its pipeline. The sweep measures them together. The glyph
row bounds the second: that scene has the same empty kind set and takes no
plain-fill path, and it moved **2.3 %** — so the specialisation is worth a few
per cent and the early-out is the rest. That is an inference from two scenes
with different fragment mixes, not a measurement of either mechanism alone.

**A stroke costs less than a solid fill on this device**, before and after
(0.90x, then 2.5272 ns/px against the solid's 1.8763 — the ordering inverts only
because the solid got faster). The band discards most of its quad's fragments
before the blend, so a stroke enters the fragment stage 2,000,000 times and
finishes far fewer. That is why the sweep holds the **shaded quad area**
constant rather than the inked area: quad area is what the fragment stage is
entered for, and it is the term a fill-rate model is written over.

#### The Unity painter's own sweep (2026-10-11)

The sweep above is the lean painter's. This one is the Unity painter's, on the
same device over Vulkan, from a scratch player at `f20339b` with five probe
documents added as showcase entries; the patch is archived and was not
committed. Each document draws 32 overlapping tiles of one kind, 16.0 Mpx of
shaded quad area, at alpha 0.9 so that the occlusion pass cuts nothing. The
glyph document's quads total 15.03 Mpx. A first build at 2 Mpx presented every
kind at the panel rate and so ranked nothing. Two launches, A and B, read by
`gpu-capture.sh` with `DS_GPU_WINDOW=10`:

| kind   | `frameReady` mean ms, A / B | averageFPS, A / B |   Mpx | ms per Mpx | x solid |
| ------ | --------------------------- | ----------------- | ----: | ---------: | ------: |
| solid  | 28.7 / 28.7                 | 35.43 / 35.43     |  16.0 |       1.79 |    1.00 |
| linear | 43.9 / 43.9                 | 22.85 / 22.89     |  16.0 |       2.74 |    1.53 |
| radial | 44.2 / 44.2                 | 22.69 / 22.70     |  16.0 |       2.76 |    1.54 |
| stroke | 38.2 / 38.2                 | 26.40 / 26.31     |  16.0 |       2.39 |    1.33 |
| glyph  | 32.5 / 32.5                 | 31.14 / 31.14     | 15.03 |       2.16 |    1.21 |

`ms per Mpx` is the whole frame over the shaded area, so it includes the clear
and the readout text, which are the same on every row. **No kind is above twice
the solid rate**, so the rule the lean sweep was read against requires no
further fast path here. That rule compares kinds with each other: it does not
say that the solid rate itself is low, and "The Unity painter beside a faithful
Canvas" below shows that it is not. No ratio is taken between the two sweeps,
because they are different harnesses. Raw:
`docs/archive/2026-12-23-v021-canvas-comparison/probe-1488/perkind16-A/`,
`perkind16-B/` and `perkind/`.

### The attach, and what it does and does not say

Recorded because the apparatus takes it and it is the first such figure from
hardware. **This table is issue #960's hardware half** — the acquisition, in
both profiles, on a target device. The owner ruled that issue's scope on
2026-08-23: #960 is the debug attach, and the silent-failure half its title
still describes is split off and done, in PR #1077.

**This file said the opposite until 2026-08-23**, and the sentence is worth
keeping visible: "It is not the answer to #960, whose subject is a different
thing." That was written under #960's 2026-08-14 comment, which two comments of
2026-08-16 superseded, and the records then stated both readings at once —
`docs/roadmap.md`'s 2026-08-18 revision block restated the 2026-08-14 one while
that same file's Track A bullet carried the later one. Issue #1291 is the record
of that disagreement and of the ruling that ended it, and the roadmap block was
corrected in the same pass as this paragraph. What this table is under the
governing reading is evidence and not a close, for the reason "What this run
does not settle" gives below. (Phrased without the keyword deliberately: #960 is
open, and a sentence saying an issue was _not_ closed fires exactly as well as
one saying it was, in any pull-request body that quotes it.)

    run   date        profile   acquire   to first frame   am start -W TotalTime
    1     2026-08-17  release   0.27 s    0.31 s           188 ms
    1     2026-08-17  debug     1.85 s    14.57 s          227 ms
    2     2026-08-17  release   0.31 s    0.34 s           222 ms
    2     2026-08-17  debug     0.69 s     0.93 s          183 ms
    3     2026-08-29  release   0.33 s    0.35 s           202 ms
    3     2026-08-29  debug     0.71 s     0.95 s          148 ms

`acquire` is `attaching a WxH surface` to `attached a WxH surface` — the
adapter, the device and the pipeline set. **A debug build completes**, which is
the part all three runs agree on.

**They disagree about how much it costs, by a factor of fifteen, so the figure
is not stable.** Run 1's debug launch took 14.57 s to a first frame; runs 2 and
3 took 0.93 s and 0.95 s.

**The explanation this record gave until 2026-08-29 was wrong, and run 3 is what
refuted it.** It read: "Run 1 was the first launch after installing that build
and run 2 a later one, which makes one-time cost the likeliest reading — ART
optimising a freshly installed package." **Every row in this table is a first
launch after install.** `attach-timing.sh` runs `adb uninstall` then
`adb install` inside its per-profile loop, unconditionally, and has since
`8460a21` on 2026-08-17 — before any of these figures was taken. So the
condition the explanation turned on does not vary across the table, and cannot
account for a difference within it. Run 3 makes that a measurement rather than
an argument: a third first-launch-after-install, on the same device and the same
apparatus, cost 0.95 s.

**The two conditions have since been measured against each other**, which is
what the withdrawn reading needed and could not have. `attach-timing.sh` takes
both since 2026-08-29: it installs once per profile and launches twice, so a
`later` row is the same build with no reinstall between. Taken on the same Pixel
5, 2026-08-29:

    profile   launch                acquire   to first frame   am start -W TotalTime
    release   first-after-install   0.31 s    0.34 s           205 ms
    release   later                 0.26 s    0.28 s           179 ms
    debug     first-after-install   0.73 s    0.97 s           203 ms
    debug     later                 0.68 s    0.91 s           182 ms

**A first launch after install costs about 60 ms, in both profiles.** 0.97 s
against 0.91 s for debug, 0.34 s against 0.28 s for release. That is the whole
size of the effect the withdrawn reading offered as the cause of a **13.64 s**
difference, and it is smaller than that difference by a factor of about 230. The
one-time-cost reading is not merely unsupported by the table it was written over
— it is refuted by a direct measurement of the quantity it named.

**So run 1's 14.57 s is an outlier with no recorded cause.** It is not
steady-state debug slowness, which is 0.91 s. Nor is it the _typical_ cost of a
first launch after install, which is now measured at about 60 ms — so a first
launch does not routinely cost seconds. **An intermittent install-time cost is
neither shown nor excluded**, and the labelled run cannot exclude one: it is a
single reading per cell, and the four first-after-install debug figures on this
device are 14.57, 0.93, 0.95 and 0.97 s — a 13.6 s spread inside the very
condition whose premium is being reported. Background dexopt completing at
variable times after `adb install` is one mechanism consistent with every row in
both tables. What the labelled run does settle is the argument the withdrawn
reading rested on: it attributed a difference between two rows to a condition
that was identical in both.

**Where the 13.6 s sat is a hint the record can keep.** In run 1 it fell between
`attached` at 1.85 s and the first frame at 14.57 s, not in acquire, whereas the
labelled rows put acquire-to-frame at about 0.23 s. That points at the first
tick and draw rather than at installation. Nothing else about that run was
recorded, so what made it fifteen times slower cannot be recovered from this
record. A reader meeting a slow debug attach on this hardware should treat 14.57
s as a thing that has happened once in five measured debug attempts on this
device — 14.57, 0.93, 0.95, 0.97 and 0.91 s — rather than as a figure to plan
against.

**The debug penalty is 3.3x, like for like.** 0.91 s against 0.28 s, both later
launches, same device, same day, same apparatus. Read against the first-launch
rows it is 2.9x. The withdrawn reading reached "about 2.7x" by a route that did
not hold; the number it guessed is close, and that is a coincidence rather than
a partial vindication.

**`just android` builds debug**, so this is the path a developer meets first,
and a debug launch has once cost 14.6 s on this device.

### The text path (#969), and D4's two remaining cases

Taken on the same device later the same day, with the harness host — the one
that drives the C ABI and calls `nativeSurfaceCreatedWithText`.
`just android-measure` does not cover these: it exercises the showcase host,
which builds scenes in code and never takes the text path.

**The text drew.** The harness staged its cascade (`Inter 400`, font 258 992 B,
sheet 63 940 B, metrics 4 448 B), took the `1 face(s)` entry point, attached a
2340x805 surface in 0.32 s and reached its first frame 20 ms later. The
screenshot shows `hug inside fill` rendered as dark glyphs on the orange chip
inside the lavender panel — correct shaping, correct colour, legible. **That is
the JNI text entry point, the face cascade and the committed MSDF sheet working
on hardware**, which is the half of #969 that only a device could give.

**Its automated witness said the opposite, and was wrong** — the false FAIL
#1232 predicted, now confirmed on hardware:

    assert-drew: FAIL — 83 distinct colour(s) in the whole of the painter's
    window at 0,209 2340x805 … but 97.8% of it is dark, above the 10% ceiling

Both halves of that sentence are true and the verdict does not follow from them.
The document is a fixed-size `.dsb` drawn at its own size, so on a 2340x805
surface it occupies about 2%; the ceiling was calibrated against a host render
where the fixture fills the frame. **#969 is measured by looking at the frame,
not by the gate**, and the gate stays wrong until #1232 is settled.

**D4's backgrounding case, on hardware.** Home, then relaunch:
`surfaceDestroyed — entering the handshake` to `handshake complete, returning`
took **27 ms**, and the re-attach reached a new frame 0.27 s later. Against 80
ms on the emulator for a release build and 1.15 s for a debug one, the UI-thread
block D4 bounds is smaller on the device than anywhere it had been measured.

**D4's split-screen case, on hardware, and it passes.** A cold
`--windowingMode 6` launch landed in `mWindowingMode=multi-window`; putting
Settings in the other half destroyed one surface and every entry returned —
`entering=1, complete=1`, no wedge. **That is the transition #960 was originally
filed against**, as what that issue called a 150 s deadlock on an emulator. It
corroborates that issue's own 2026-08-14 correction: the emulator's painter had
no GPU device, and `surfaceDestroyed` blocks for a frame loop that had not got
past its attach. **"Deadlock" is that issue's word and it is wrong** — see "The
debug attach on the automotive image, bounded" below, where a render thread
inside the same acquisition is measured runnable and accumulating CPU rather
than blocked. Not the same wait — that one is a cold launch with no destroy in
it — and not a whole core throughout, which is why the figure there is split at
+467 s. With a device that draws, the handshake returns.

### What this run does not settle

- **#874's third case is exercised but not closed here**: one clean split
  transition is evidence, not the repeated run that recipe performs, and
  `android-splitscreen` itself cannot pass while #1232 stands.
- **#960 was not settled by this run**, and is answered by the labelled run of
  2026-08-29 recorded above rather than by anything in this section. This bullet
  asserted a superseded reading of that issue until 2026-08-23 — that it is "a
  painter that cannot obtain a device must say so", a silent-failure defect
  rather than a measurement, and that "the epic's one-line summary of #960 as
  'whether a debug attach ever completes' does not match the issue". **The
  epic's summary is the governing reading**, ruled by the owner on 2026-08-23
  and recorded on issue #1291; the silent-failure half is split off and done, in
  PR #1077. Under the governing reading, the question it asks is now answered:
  **a debug attach completes**, in 0.91-0.97 s in four of the five debug
  attempts measured on a Pixel 5, and the two launch conditions have been
  measured against each other rather than argued about. What is not answered is
  why one of the five debug attempts took 14.57 s; that is an unexplained
  outlier, and the typical first-launch premium is far too small to be it.
- **No frame budget for a display class is established.** Since 2026-09-04 one
  exists for this device at one extent
  (`docs/decisions/the-gpu-frame-on-the-target-device-is-budgeted.md`). The
  16.67 ms above is a reference point for reading the table, not a requirement.
- **One device.** Nothing here says what a different Adreno, a Mali or a PowerVR
  does, and the GLES row's zero headroom is the figure most likely to differ.

### What the first device contact cost, recorded so it is not re-paid

**Rotation does not stay where it is put.**
`settings put system user_rotation 1` applies only while an app that permits
rotation is in front, and the capture force-stops between scenes — which returns
to the portrait-locked launcher and **resets the setting to 0**. The first
bundle therefore measured two scenes in landscape and one in portrait, with that
scene rotating part-way through its own capture. `adb shell wm size 2340x1080`
is the lever that survives, because it overrides the logical display rather than
asking the window manager for a rotation; `adb shell wm size reset` restores the
device afterwards.

**`frames.md` did not record the extent**, which is how the above went unnoticed
until the raw captures were grepped: the table named the device, the build
profile and whether the source is an emulator, and a reader comparing rows could
not see that they described different geometries. That was a gap in story
#1229's apparatus rather than in this measurement, and it was issue **#1236**.

**It is closed.** `frame-table.py` reads the `attached a WxH surface` line out
of the same capture the samples come from and attributes it per row by the join
it already does for CPU, so every row carries an `extent` column. A row the
surface changed under reads `1080x2050 → 1080x1984 (changed)` rather than one
geometry, and the table says above itself either that every row was drawn at one
extent or which extents it mixed. **Marked and not refused**, deliberately: the
landscape re-measure under "Frame costs (#842)" ABOVE is a run whose whole
purpose was a second geometry, and a table that refused it would discard
evidence rather than label it. Both archived bundles re-derive: `run-2-complete`
reports every row at `1280x445`, and `run-1-partial` reports `layout`'s first
sample spanning `1080x2050 → 1080x1984` and its other two at `1080x1984` — which
is the defect above, read off the table instead of grepped out of the captures.

**The device clock read 2023-12-29** — 2.6 years behind — so the bundle
directory is stamped `20231229T060616Z`. Every interval in it is device-clock to
device-clock and is therefore correct; only the provenance line was misleading.
`environment.md` now records the host's clock beside the device's and says which
of the two everything in the bundle is timed by, which is the other half of
#1236.

## The two hosts share one surface

Both Android hosts draw the same scenes, take the same input vocabulary and run
at the same extent. **The frame-cost tables of this record that predate that
surface are not comparable with each other**, except on `tick`, with the limits
stated where this record does that. Two examples: "Frame costs (#842)", further
up, is a `release` build in landscape at 2340x805, and "The Unity painter, on
the same device", below, is a `demo-release` build in portrait at 1080x2340.
Extent, orientation and build profile all differ, and this record's own note
under the first table says a set taken across mixed orientations cannot be
compared. Both hosts were taken at one extent and one orientation, 2340x1080 in
landscape, on 2026-12-23: "The Unity painter beside a faithful Canvas
(2026-12-23)" and "The lean painter's row", below. The lean host was a `release`
build and the player a `demo-release` one, and the two tables hold different
quantities, so no column of one is compared with a column of the other.

The rules, the key events an `adb`-driven run sends, and the three changes that
took `demo-android` from 1080x1984 to the full display extent are
[`decisions/the-showcase-hosts-share-one-surface.md`](../decisions/the-showcase-hosts-share-one-surface.md).
They are not restated here.

## What the two hosts drew, compared (2026-08-29)

The pixel half of the comparison, taken once. Six captures, one per host per
scene, on the same Pixel 5, both hosts in capture mode at `phase 0` and
`signal 0.5` and both at **2340x1080** — one extent, which is what makes the
pair comparable. The captures and the full threshold sweep are archived under
[`archive/2026-08-29-showcase-host-parity/`](../archive/2026-08-29-showcase-host-parity/README.md);
they were compared with `goldens`' `compare-images` binary by hand, because
`measure/android/host-parity.sh` does not exist. Issue #1541 is to repeat the
comparison, because the Unity host drew no text in this one (issue #1389).

**A differing-pixel count at threshold 0 says nothing about two painters.** The
`layout` pair differs in 99.98 % of its pixels at threshold 0 while looking
identical: sampled at three coordinates spread across the frame, the two hosts
differ by one to three levels per channel at every one of them. That is the
right measure for a golden, where the reviewed image comes from the same
painter, and the wrong one here. The count stops moving above threshold 3 and
the bounding box collapses onto one band, so threshold 8 is where the three
scenes are read:

    scene        differing   bounds                  max delta
    surfaces      31.10%     [50,50 - 2289,808]        240
    typography     2.36%     [62,78 - 2106,794]        222
    layout         1.67%     [586,916 - 1753,989]      210

**No tolerance is set from these.** They are one run of one pair of builds on
one device, and the threshold-8 reading is what issue #1541's repeat is read
beside, not a threshold this record adopts.

**`surfaces` is explained and is not a defect.** The Unity painter reports five
kinds refused on it over 9 rects — shadows, backdrop blurs, image fills, baked
vector nodes and render-target groups — so the two hosts draw different pictures
on purpose. That is P4 working, and issue #1344 carries it.

**The design session's prediction failed, and the half that mattered held.** It
predicted `typography` would be the closest match of the three because Unity's
HLSL is generated from the same `sdf.wgsl`; `layout` is closer. Its actionable
half was that `typography` diverging _more than_ `surfaces` would mean a defect
in the text seam rather than a tolerance to widen, and `typography` is nowhere
near `surfaces`.

**The finding this comparison exists to have found: the Unity host draws no text
on this device.** `unity-typography.png` carries the scene's panels and its bar
and no glyphs at all, while `lean-typography.png` carries every run. It is not a
capture-mode artifact — the player walked to the entry by hand renders no glyphs
either, while its own IMGUI readout does. The host reports success throughout:
`[showcase] drew scene typography: 381 instance(s), rung RawBuffer`, no refusal
and no diagnostic. **This is what issue #1389 was opened on, and the painter
draws its text now** — the sorting-key repair landed on this branch and
`unity-csharp-host.md` and `docs/technotes/batch-renderer-group.md` carry it.
The capture is kept because it is the reading that found the defect. No gate saw
it because `just unity-demo-android` asserts that every entry drew and never
compares a frame against anything, and 381 submitted instances satisfy every
check it makes; the text seam was verified on macOS/Metal, where it does draw
(`unity-csharp-host.md`).

## The Unity painter, on the same device (2026-08-29)

    status  taken 2026-08-29 on the same Pixel 5, from a Unity player built by
            `just unity-demo-android` at commit 0cf9024b. **This is a device
            measurement**, and it is issue #1347's half of epic #1107's Track B.
            The branch is based on `origin/main` at `0e818315` and predates
            PR #1372's change to the painter's buffer binding (`26c3955f`), so
            every figure here sits on one side of it. **That change is now
            merged into this branch, so the painter these numbers describe is
            not the painter shipping beside them**: `BrgPainter` bound the paint
            heap process-wide with `Shader.SetGlobalBuffer` when they were taken
            and binds per material now. The figures are not withdrawn — the
            binding call is not the per-frame cost the table reports, whose
            paint term is 0.01 to 0.10 ms — but nothing here has re-measured
            them against it. Issue #1384 carries the re-run.

**The player.** `Samples~/Showcase`, the same sample `just unity-demo` runs on
macOS, built for Android through IL2CPP with ARM64 exactly and minimum SDK 33.
It draws the showcase scenes through `unity/demo-producer` — `dashscene-ffi`
plus `ds_demo_*` — which is what makes the content the same content
`demo-android` draws. The native library is that producer built at the
`demo-release` profile, which is `release` with thin LTO;
`[profile.demo-release]` in `Cargo.toml` records why plain release cannot build
that crate at all, and this is the one measurement taken over it.

**The graphics API is chosen, and the default is not it.** `DemoBuild` sets
Vulkan explicitly, and the player reports
`Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0]` with the painter on the
`RawBuffer` rung — which is the read `docs/decisions/unity-painter-uses-brg.md`
D4 already carries for this device.

**A build that leaves the selection to Unity does not get that.** Measured the
same day on the same device: with the default API list the player ran **OpenGL
ES** on the Adreno 620 and the painter selected the **`ConstantBuffer`** rung.
Both are real answers about this device, and a per-frame figure that does not
name which one it was taken under is not comparable with anything.

### What the two figures are, and which one may be compared

Three sweeps, lettered, every raw capture kept beside the table under
`measure/android/`'s output. `measure/android/unity-frame-cost.sh` writes that
table; nothing in it is transcribed by hand.

**The summary below IS transcribed, and was wrong.** Six of its fifteen cells
disagreed with the captures when the review re-derived them, `typography`'s
`max` published as `0.47-0.50` against an observed `0.76` — a worse case 52%
above the bound the record gave. `measure/android/record-check.py` now
re-derives every cell here from the archived sweeps and `harness-tests` runs it,
because a number nobody re-derives is the thing this branch put PR #1299 on hold
for.

Unity, Vulkan, `RawBuffer`, 1080x2340, three sweeps over the three scenes:

    scene       tick   draw mean   p50         p95         max
    surfaces    0.12   0.19        0.19        0.25-0.26   0.31-0.32
    typography  0.15   0.32-0.33   0.33-0.34   0.39-0.41   0.45-0.76
    layout      0.05   0.19        0.18-0.19   0.24-0.25   0.31-0.37

**Each row is one sample per sweep, and every one of them is a first sample.** A
report covers 240 drawn frames and the loop was paced well under the display
rate, at 30 fps — Unity's default, lifted since by issue #1408; "The Unity
host's presented rate" below says why — so the fourteen seconds each entry was
left drawing yielded one sample, not the three the dwell was chosen for. At the
rates the committed tree presented on 2026-09-05 the same dwell would yield 3.6
reports on `layout`, 1.9 on `surfaces`, and on `typography` between 2.2 by its
frames per second of window and 2.9 by the tool's rate (14 s over 240 frames at
62.5, 32.4, and 37.4 or 49.9 fps) — a projection made while no frame-cost sweep
had been taken on the committed tree. **One has since**, at the 20 s dwell story
#1443 raised the sweep to, per sweep: 2 **frame-cost** reports on `surfaces`
(2/2/2 across A, B and C), 5 on `typography` (5/5/4) and 5 on `layout` (5/5/5).
"The thread-time line, and the URP floor" below carries that run, and its table
counts **thread-time** windows rather than these. The two lines close windows of
the same 240 frames, offset by the 60 the thread-time line discards at each
entry change — so a dwell yields one fewer thread window than frame-cost window
per entry, except where the entry is slow enough that only one of each fits. So
a re-run of this sweep is not one sample per entry. The lean painter's table
below discounts its own first sample as pipeline warm-up; nothing here can, so
`max` in particular carries warm-up. That is what the `typography` spread of
0.45 to 0.76 is.

The lean painter over the same three scenes, on the same device the same day,
release, 1080x1984, three samples per scene:

    scene       tick        paint  submit mean   p50          p95
    surfaces    0.23-0.24   0.03   21.64-21.90   20.73-21.27  28.35-29.51
    typography  0.36-0.39   0.10   7.67-10.36    9.83-10.29   10.90-10.98
    layout      0.18-0.19   0.01   7.48-10.24    9.94-10.23   10.84-11.17

**`tick` is the only term that may be subtracted from the other.** Both bracket
the same `ds_runtime_tick` onto the same solver over the same scenes, and
`unity/package-gate`'s `frame_cost_instrument` holds the two sample sizes to
each other. The Unity host's is lower on every scene — 0.51, 0.40 and 0.27 of
the Rust host's for `surfaces`, `typography` and `layout` — and **this record
does not explain that**: the build profiles differ in the direction that would
make the Unity figure slower, not faster, and the extents differ by 18% of the
pixels. What would settle it is one run of each host at one extent with the same
producer profile, and nothing here has taken it.

**`draw` and `submit` are different quantities and are not subtracted here.**
`DashsceneFrameCost.cs` states the Unity definition term by term: `draw` is the
lease, `BrgPainter.Draw` and the release — every part of the frame this project
executes — and it **excludes** the GPU's execution of the batches, URP's passes,
culling and the swapchain present, because Unity runs all of them after `Update`
returns. `submit` is "the upload, the encode, the submit and the swapchain".
Setting 0.19 beside 21.9 as though one were the other would be the same defect
one word over that `demo-android` renamed its own figure to avoid.

**The lean painter's `paint` is the closest analogue and is still not the
same.** Both are CPU-side and both exclude the GPU, but `paint` is the instance
packing alone where `draw` also carries the lease and the buffer upload. Read as
an order of magnitude, the Unity painter's CPU-side per-frame cost on this
device is a few tenths of a millisecond against the lean painter's few
hundredths.

**The Unity figure appears not to move with the extent, and the lean painter's
does.** `surfaces` reported `draw mean` 0.20 at 2340x1080 and 0.22-0.23 at
1080x2340, while issue #1236 records the lean painter's `typography` moving from
3.8-4.3 ms to 14.6-15.1 ms between orientations. That is what a figure excluding
the GPU predicts, and it is the reason the two columns are not added together.

**It is weaker evidence than it reads as, and the weakness is stated rather than
left for a reader to find.** The two Unity figures come from
`unity-frame-cost-default-api/` in the archive — the OpenGL ES run on the
`ConstantBuffer` rung, which this section has just said is not comparable with
the Vulkan table above it. They are also three separate cold launches rather
than one process rotated, so the relaunch is confounded with the extent. The
Vulkan sweeps hold one extent throughout and so say nothing about this at all.
What would settle it is one Vulkan process rotated part-way, which the
instrument would report as two samples because it discards across that boundary.

**No budget is set here.** One was set after these figures, for this device at
one extent, on 2026-09-04
(`docs/decisions/the-gpu-frame-on-the-target-device-is-budgeted.md`); #1107 says
none is set for the class and #549 is open against the missing display geometry;
these are figures and the record that holds them.

### The Unity host's presented rate, and what bounds it (2026-09-03 to 05)

    status  taken 2026-09-03, the per-scene sweep after midnight on
            2026-09-04, and the committed tree on 2026-09-05, on the same
            Pixel 5, from players built by `just unity-demo-android` at
            `5b279f6` on the story branch and at `19de616` on issue #1408's. Read
            from the compositor — `dumpsys SurfaceFlinger --timestats` and
            `--latency` on the player's `SurfaceView` layer — not from the
            player. This is issue #1347's Unity half, read whole-frame.
            The pacing edits — the explicit target and optimized frame
            pacing, the two of the shelf's three scripts that stand — are
            committed since issue #1408:
            `Samples~/Showcase/DashsceneFramePacing.cs` and
            `unity/demo/DemoBuild.cs`, each pinned by
            `unity/package-gate/tests/frame_pacing.rs`. The HDR-off toggle
            stays a shelf patch. The three pacing steps in the second
            paragraph were read from shelf builds of `5b279f6` carrying the
            script each step names; every later figure from builds carrying those same two edits as patches, the HDR-off trio a third; and the committed tree was read on 2026-09-05 for the three HDR-on scenes — the last paragraphs of this section. The HDR-off trio and the 540x1170 diagnostic were not re-read from the committed tree. The shaded areas
            are derived from committed scene data.

[Rendering on demand](../technotes/unity-on-demand-rendering.md) measures how
the settled render interval and optimized frame pacing affect player cost and
the delay before the camera starts rendering a change.

**The panel is 1080x2340 at 60 Hz** — `dumpsys display` lists a 90 Hz mode as
well, unused throughout. **The table above was taken at 30 fps, and now says
why.** "Paced well under the display rate" was an observation; the cause was
that nothing in the shipped package or the demo player set
`Application.targetFrameRate`, and Unity's Android default for -1 is 30 whatever
the panel does (`unity/render-gate/DashsceneRenderGate.cs` sets it, to 60, but
the `unity-render` recipe runs that player in batch mode and it renders on
demand through `SubmitRenderRequest`, so nothing presents and the setting has no
effect). Under that cap the compositor's `--timestats` counted 30.3 fps with no
dropped frame, and the sample's own reports came every 8.0 s for 240 frames.
Issue #1408 closed the cap: the Showcase sample sets an explicit 60 at
`RuntimeInitializeLoadType.SubsystemRegistration`, and `DemoBuild` turns
`PlayerSettings.Android.optimizedFramePacing` on for the Android player. **The
`fps if unpaced` figure in those reports is the inverse of the measured `tick`
plus `draw` sum, not a presented rate** — the apparatus section below says the
same of the lean painter's `Sample::fps_if_unpaced` — and this section is the
first place the Unity host's presented rate has been read at all.

**Lifting the cap took two changes, and a reading that looked like a third was
misleading.** Issue #1408 landed the changes and carries the same account; this
is the measurement, taken with them applied to `5b279f6` as shelf patches.
Setting the target in `Awake()` from `Screen.currentResolution.refreshRateRatio`
— which read 60 on that first build, with no frame-rate override yet in force —
gave ~32 fps with a bimodal interval — 87 of 125 presented intervals at 33.4 ms,
16 between 16.6 and 16.9 — frames ready about 21 ms before they were shown:
Unity's default pacing sleeps to the target and presents on every other vsync.
Enabling `PlayerSettings.Android.optimizedFramePacing` (Swappy) returned 30.3
fps, and the player logged `targetFrameRate 30`: the init had already asked
SurfaceFlinger for 30 Hz (read off `dumpsys SurfaceFlinger` on 2026-09-03 and
transcribed as `setFrameRate=(uid 10273, 30.00 Hz)`; the dump's literal form,
kept for the 60 Hz case on 2026-09-05, lists the request under
`FrameRateOverrides`), and under Android's per-app frame-rate override the app's
reported refresh rate is the rate it was granted, so "the display's rate" read
back 30 and set 30 again. An explicit 60 set at
`RuntimeInitializeLoadType.SubsystemRegistration`, before the first frame, is
what made the compositor show `60.00 Hz` asked. The player logs of the three
steps were not kept; their compositor dumps are.

**With every cap lifted, the panel resolution is the limit.** At 1080x2340, on
entry 0 — `surfaces`, which a plain launch opens; inferred from the launch,
since no `drew` line was kept for these steps — the player presented 32.5 fps by
`--timestats` and 31.8 by the latency dump's own timestamps: a frame produced
every 31 ms (89 of 126 `frameReady` deltas at 31 ms, 34 at 32), with `UnityMain`
at 14 % of a core and the render thread at 7 % in one `top` sample. The same
build with the display forced to 540x1170 counted 899 frames in about 15 s —
62.5 fps by `--timestats`' own window, 59.9 by the wall clock; restored, 481
frames, 32.5 and 32.1 the same two ways. **The Unity host is GPU fill-bound at
native resolution on the Adreno 620, at about 31 ms of GPU per frame on
`surfaces` — and shaded area alone does not order the three scenes.** Per scene,
same source at `5b279f6`, explicit 60 asked, `--timestats` over 10 s each — the
2026-09-04 re-read kept the `drew` lines, and it corroborates the entry order
the 2026-09-03 readings assumed: `surfaces` (56 instances, large overlapping
panels and gradient tiles) 32.0 to 32.6 fps; `typography` (381 instances, mostly
small glyph quads) 50.2 fps on 2026-09-03 and 42.4 on the 2026-09-04 re-read,
its intervals a 17 ms and 33 ms mix; `layout` (29 instances) 60 to 62.5 fps —
the panel's rate, so its cost is bounded above by a frame and not measured.
**HDR is not the cause**: the same source, rebuilt with `supportsHDR` off in the
URP asset `DemoBuild` creates, gave 33.2, 51.4 and 62.5 — about one frame per
second for the intermediate and its blit — and the HDR-off typography dump shows
97 of 126 presented intervals at 17 ms, 26 at 33, 2 at 34 and 1 at 16. The
shaded area itself was derived with no device, by packing each scene's committed
tables through the lean painter's CPU-only packer and summing every instance
quad clipped to the extent: `surfaces` 6.06 Mpx (2.40 panels), `typography` 3.17
Mpx (1.25), `layout` 5.43 Mpx (2.15); the Unity host draws less of `surfaces`
than its 6.06 Mpx — nearer 5.2 — since it refuses the shadow, the backdrop blur,
the image fill, the baked vector nodes and the render-target groups — 9 rects,
by its own line. `layout` shades more than `typography` and presents faster, so
per-pixel cost differs by what is drawn — solid fills are the cheap case,
gradients and strokes on `surfaces` and glyph sampling through 375 separate
commands on `typography` cost more per pixel or per command — and the lean
painter's 1.9 ms per megapixel measured on solid rects above is a floor, not the
rate. Divided by the derived areas, the presented frames give about 5 to 6 ms
per megapixel on `surfaces` over the Unity host's nearer 5.2 Mpx, about 5.4 on
`typography` — or a per-command term, unseparated — and at most 3.1 on `layout`.
Part of the remainder is overdraw through the overlay class's per-pixel SDF
shader: every node is a blended quad — rects through the overlay class, glyph
runs through the separate `Dashscene/Text` shader — on paths with no depth test
(`docs/technotes/batch-renderer-group.md` §4), so the pixels under a panel, its
glyph runs and the tile behind them are shaded once per layer. Where inside that
shader the time goes, and how much of `typography`'s frame is the command count
rather than its pixels (issue #1406), is not separated here, and
`/sys/class/kgsl` is refused to shell on this device, so no clock or busy figure
accompanies it.

**This is the first whole-frame figure the Unity host has on this device, and it
is a bound rather than a bracket.** The `draw` column above excludes the GPU by
construction; the presented interval includes everything after `Update` returns.
It says the Unity host's frame at native resolution is about 31 ms on `surfaces`
and about 20 on `typography`, which sit beside the lean painter's `submit` of
21.9 and about 10 ms on the same scenes above only as an order of magnitude —
the two hosts were not run at one extent with one producer profile, which the
previous section already names as what would settle the comparison. **Where each
figure comes from.** The interval histograms and the 31 ms production cadence
are re-derivable from the latency dumps under
`driftsys/dashscene-v021-lanes/probe-1403/logs/sf-latency-*.txt`, and
`--latency` returned 127 frame rows in each of the four dumps on this Android 14
device, 126 or 127 of them with a completed present, which is the older-release
case the note in "The measurement apparatus, and the procedure at the device"
below already states: it returns nothing on Android 15 and works on older
releases, and this Pixel 5 runs Android 14. The `--timestats` rates, the `top`
sample and the two frame-rate requests (30.00 and 60.00 Hz) were read off the
tool and transcribed into `driftsys/dashscene-v021-lanes/probe-1403/RESULTS.md`
— whose HDR table printed the `layout` row under the variant-shelf document's 3
instances until its "Corrections" section and the re-read put the scene's 29
beside it — except the per-scene re-read of 2026-09-04, whose dumps are kept
beside it as `logs/timestats-hdr-on-per-scene.txt` with the `drew` lines in
`logs/showcase-hdr-on-per-scene.log`. All of it is outside this repository.

**The committed tree, read (2026-09-05).** The same two instruments on a player
built by `just unity-demo-android 6000.3.23f1 build` at `19de616` — the
`debt/v021-frame-pacing` branch, profile `demo-release`, Vulkan, with issue
#1408's two edits as committed code and nothing applied as a patch — on the same
Pixel 5 at 1080x2340 in the 60 Hz mode, installed from the recipe's APK and
launched on entry 0. The compositor shows #1408's claim first:
`dumpsys SurfaceFlinger` lists the player under `FrameRateOverrides` as
`(uid, frameRate)={10273, 60.00 Hz}`, and the `--timestats` layer payload
carries the layer's own vote, `frameRate = 60.00`. Then, per scene,
`--timestats` over a 10 s window (`statsStart` and `statsEnd` 10 s apart in
every dump) and one `--latency` dump of 127 rows, so 126 intervals, with the
`drew` line kept beside each:

| scene, by its `drew` line             |       `averageFPS` (layer frames in the window) | `droppedFrames` | `frameReady` cadence, 126 intervals                                                           | presented intervals                     |
| ------------------------------------- | ----------------------------------------------: | --------------: | --------------------------------------------------------------------------------------------- | --------------------------------------- |
| `surfaces`, 56 instances, as launched |                                     32.44 (320) |               0 | 74 at 31 ms, 52 at 32; mean 31.2 ms                                                           | 17 at 17 ms, 103 at 33, 6 at 34         |
| `typography`, 381 instances           | 49.89 (374, which is 37.4 per second of window) |               0 | 14 at 17 ms, 38 at 18, 28 at 19, the rest spread from 3 to 38; mean 20.7 ms, median 18.5      | 3 at 16 ms, 93 at 17, 28 at 33, 2 at 34 |
| `layout`, 29 instances                |                                     62.50 (601) |               0 | 1 at 15 ms, 46 at 16, 77 at 17, 2 at 18; mean 16.7 ms — the pace, an upper bound on the frame | 2 at 16 ms, 124 at 17                   |

`averageFPS` is the tool's own figure — 1000 over the mean of its
present-to-present histogram's bucket labels, so `layout`'s 62.50 is 1000/16 on
a 60 Hz panel — and the frame count is the layer's frames in the 10 s window.
`typography`'s 374 frames are 37.4 per second of window against the tool's 49.89
because its intervals do not fill the window: its histogram holds 285 in the 16
ms bucket and 89 in the 33 ms bucket, 7.7 s at the panel's 16.67 and 33.33 ms
(7.5 s by the tool's floored labels), so for 2.3 to 2.5 s of the window the
layer presented nothing, which the dump does not explain (the compositor's own
count exceeded the layer's by 112 frames); that row's window is not the other
two's, and its rate is the rate while it presented. The committed tree
reproduces the shelf-patch readings: `surfaces` at 32.4 fps and a frame every 31
ms; `typography` at 49.9 by the tool, between the two shelf readings — 50.2 by
the tool on 2026-09-03 and 42.4 by frames per window on 2026-09-04 — with the 17
and 33 ms mix; `layout` at the panel's rate, where the `frameReady` cadence is
the pace and says only that the frame fits in it. The `surfaces` row was taken
as the before-number for story #1412, which was later dropped as not planned;
the reading of 2026-10-11 below is the one it is compared with. Two further
`surfaces` windows, taken after one and two `DPAD_RIGHT` presses, read 32.45
each with the same cadence (2 at 30 ms, 91 at 31 and 33 at 32; 88 at 31 and 38
at 32): on this sample `DPAD_RIGHT` is `KeyCode.RightArrow`, which drives the
showing scene's signal, and `KeyCode.PageDown` — `adb shell input keyevent 93` —
is what walks the entries and reached the other two rows. Against D1's "met
when": `surfaces` and `typography` are not met, `layout` is. The dumps and the
player log with its `drew` lines are under
`driftsys/dashscene-v021-lanes/probe-1412/2026-09-05-pacing-19de616/`, and the
script that derives both cadence histograms from a latency dump,
`latency-cadence.py`, one directory above.

#### The panel rate is reached, and what stories #1448 and #1450 cost (2026-10-11)

**All three scenes present at the panel rate at 2340x1080.** Three builds were
read in three interleaved rounds, with the scripted pulse of 2.5 s running:
before story #1448 (`db70ad2`), before story #1450 (`d6d6d15`), and `main` after
both (`cecd608`). All 27 readings give `averageFPS` 62.500 (one gives 62.493)
and a `frameReady` mean of 16.63 to 16.84 ms. `surfaces` was at 32.4 fps and
31.2 ms on 2026-09-05, at `19de616`. It was already at the panel rate before
either of these two stories, so what moved it landed between `19de616` and
`db70ad2`: stories #1445, #1446 and #1449 did, and their shares were not
separated.

**This reading cannot say what the two stories saved.** At the panel rate the
pacer bounds the cadence. It would have shown a regression past one frame, and
there was none. The saving of story #1450 is therefore known only as the area
counted without a device, 0.743 Mpx on `surfaces`.

**What story #1450 costs on the CPU** is the difference in `tick` plus `draw`
per drawn frame between the last two builds: +0.09 ms on `surfaces`, +0.05 on
`typography` and +0.13 on `layout`. An idle frame does not run the pass.

**The depth-tested core does reject covered pixels on this device, and costs
more than it saves.** A build of PR #1466's head whose core pass returned
constant magenta showed every core interior magenta on all three scenes, so the
blended pass behind it was rejected. The time that the cores added on
2026-09-05, `surfaces` from 31.2 to 56.9 ms, is therefore the core pass itself.
Whether that is its own shading or a depth test applied after shading was not
separated. The owner ruled on 2026-10-11 that story #1450's pass stays and the
cores do not go in. Raw:
`docs/archive/2026-12-23-v021-canvas-comparison/probe-1488/before-after/` and
`magenta/`, read in `RESULTS.md` sections 1 and 2.

#### The per-command term (2026-09-06)

    status  taken 2026-09-06 on the same Pixel 5, from two APKs built by
            `just unity-demo-android 6000.3.23f1 build` at `a9adba8` plus
            story #1447's one edit, profile `demo-release`, Vulkan, rung
            `RawBuffer`. Story #1447, issue #1406. The dumps, the APKs, the
            patch and the derivation are under
            `driftsys/dashscene-v021-lanes/probe-1406/`, outside this
            repository.

**These are development players, and so are their own series.** Both APKs are
`BuildOptions.Development` — story #1447's `DASHSCENE_DEV_PLAYER` knob in
`unity/demo/DemoBuild.cs` — because the term this story reads was expected on
the render thread. No row here may be set beside this record's
`BuildOptions.None` rows; "The Android reading above was deliberately NOT taken
on a development player", in the thread-time section below, measures what that
costs.

The two builds differ in `OnPerformCulling`'s emission and nothing else: **one
draw command per visible instance, as shipped, against one per contiguous
`_instanceAtlas` run**, the pre-#1401 shape, applied as an uncommitted patch and
reverted after the build. On `typography` the shipped shape emits 381 commands;
`unity-csharp-host.md` records the run shape as 11 on this scene, and **nothing
on the device reports a command count**, so this reading did not re-derive it —
the player's `drew` line carries instances. That the patch reached the APK was
checked in the artifact instead: `CommandsInBatch` and `RunEnd` appear in build
B's IL2CPP `global-metadata.dat` and in neither of build A's.

Thread time, `unity-frame-cost.sh`, three sweeps of 20 s per entry at 1080x2340,
one row per reported sample of 240 drawn frames:

| entry      | build           | n  | main mean   | mean of means | main p95    | gc B/frame  | cpu % of one core |
| ---------- | --------------- | -- | ----------- | ------------- | ----------- | ----------- | ----------------- |
| typography | A, 381 commands | 13 | 16.64-16.67 | 16.659        | 17.67-17.84 | 8470-8599   | 48-61 (57.5)      |
| typography | B, one per run  | 12 | 16.66-16.67 | 16.664        | 17.70-17.86 | 8470-8599   | 48-63 (58.2)      |
| surfaces   | A, 381 commands | 6  | 33.06-33.20 | 33.118        | 34.75-35.87 | 21708-21743 | 31-33 (31.7)      |
| surfaces   | B, one per run  | 6  | 33.14-33.21 | 33.155        | 34.27-35.08 | 21708-21743 | 31-33 (32.0)      |

**The `gc` column is identical between the two builds, and that is the expected
answer rather than a copied cell.** Managed allocation per frame is a property
of the managed path, which these builds share exactly: they differ only inside
`OnPerformCulling`, which allocates nothing managed. The two sets are
independently measured and not equal element by element — build A's sweeps
report a distinct 8474 B/frame that build B's do not — they only span the same
range.

**The render-thread term is an em dash on both**, so the threshold below is
judged on the main-thread term and the CPU column. `typography`'s main-thread
mean is one 60 Hz frame, which this record already establishes is the pace
rather than the work — so the CPU column is what carries the answer there,
because process CPU is not clamped by the pacer.

Compositor, `gpu-capture.sh` with `DS_GPU_WINDOW=10`, held on `typography`,
landscape 2340x1080. Read sequentially — three windows of A then three of B —
build B was **slower** with 370 fewer commands, 21.37 ms against 21.00, the two
sets not overlapping. **Interleaving removed it**, which is what separates a
build effect from a session one:

| arms, interleaved A-B-A-B | n | `frameReady` mean | `averageFPS`        |
| ------------------------- | - | ----------------- | ------------------- |
| A, 381 commands           | 5 | 20.6-21.3 (20.96) | 48.96-49.48 (49.31) |
| B, one per run            | 4 | 20.9-21.1 (20.98) | 48.79-49.46 (49.19) |

Build B's whole range lies inside build A's. Three portrait arms each, at
1080x2340, put both builds at a `frameReady` mean of 16.70 ms and `averageFPS`
of 62.45 for build A against 62.46 for build B — the panel's rate, so there the
cadence bounds the frame rather than measuring it.

**The per-command term is below 1 ms on either thread, and is not resolved by
any instrument here** — 0.005 ms on the main-thread mean, 0.030 ms on its p95,
0.02 ms on the interleaved `frameReady` mean, none of them with the sign a
per-command cost predicts. So the command count is not a term the parity
criterion must remove, and story #1448 is on R-T4's path rather than on the
parity path.

Two limits of this reading, stated rather than left to be found. **No band-drop
count was taken**: `[probe1401] DROP` came from an uncommitted per-frame
readback of the camera's render target, which is in no build here, and adding it
would put a GPU readback inside the cost being measured — `droppedFrames` and
`missedFrames` were 0 in every window of both builds. And **`typography`
presents at the panel's rate in portrait while it is work-bound at about 21 ms
in landscape** on this build, which the shaded areas above do not account for
that way round; the two pictures are kept under `probe-1406/`, and it does not
bear on the A/B, which is null in both geometries.

#### The dirty-range instance upload, and where it starts paying (2026-09-06)

    status  taken 2026-09-06 on the same Pixel 5, from two APKs built by
            `just unity-demo-android 6000.3.23f1 build` at `b78e679`, profile
            `demo-release`, Vulkan, rung `RawBuffer`, `BuildOptions.None`.
            Story #1446, issue #1306. Three interleaved rounds, each one sweep
            run of the BEFORE APK followed by one of the AFTER APK, two sweeps
            of 20 s per entry per run.

The two builds differ in the packer and the painter and in nothing else. **A**
is `origin/main`'s `FramePacker.cs` and `Runtime/Engine/BrgPainter.cs`, which
repack every rect and send the whole staging array on every commit. **B** is
`b78e679`, which rewrites a dirty commit's rows in place and uploads them as
coalesced ranges. Both were built from this worktree, A by writing
`git show origin/main:<path>` over those two files and removing
`Runtime/InstanceSpans.cs` and `Runtime/StreamLayout.cs` before the build, and
restoring afterwards.

**The `commit` line inside each `unity-frames.md` says `b78e679` for BOTH builds
and is not the APK's provenance.** `unity-frame-cost.sh` records the harness's
own `git rev-parse`, which was this branch's HEAD for every run; which APK a
table describes is the directory it sits in. Nothing on the device reports a
build identity, so this is stated rather than derived.

`draw` is the frame lease, `BrgPainter.Draw`, the mark and the release. **Both
halves of this story are inside it** — the pack and the upload — and this
instrument cannot separate them, which matters for reading the typography row
below. It EXCLUDES the GPU's execution of the batches.

One row per round and build, giving the range across that round's reported
samples of 240 drawn frames. The instance count is the player's own, read from
the sweep logs; the batch is what `InstancesPerBatch` doubles to on the
`RawBuffer` rung, and the bytes are `112 + slots x 80`:

| entry      | instances | batch | whole upload | build | draw mean, r1 / r2 / r3           |
| ---------- | --------- | ----- | ------------ | ----- | --------------------------------- |
| layout     | 16-29     | 64    | 5232 B       | A     | 0.14-0.15 / 0.14-0.15 / 0.14-0.16 |
| layout     | 16-29     | 64    | 5232 B       | B     | 0.15-0.16 / 0.15 / 0.17-0.18      |
| surfaces   | 56        | 64    | 5232 B       | A     | 0.16-0.17 / 0.16-0.17 / 0.17-0.18 |
| surfaces   | 56        | 64    | 5232 B       | B     | 0.17-0.18 / 0.17-0.18 / 0.17-0.19 |
| typography | 381       | 512   | 41072 B      | A     | 0.26-0.28 / 0.28-0.29 / 0.28-0.29 |
| typography | 381       | 512   | 41072 B      | B     | 0.14-0.15 / 0.14-0.15 / 0.14-0.15 |

`surfaces` p95, the same rounds: A 0.18-0.19 / 0.18-0.21 / 0.19-0.22, B
0.20-0.23 / 0.19-0.24 / 0.19-0.25. `typography` p95: A 0.33-0.37 / 0.34-0.37 /
0.35-0.38, B 0.17-0.19 / 0.16-0.20 / 0.17-0.19. `cpu % of one core` is
indistinguishable between the builds on the two small entries — 42-48 on both —
and on `typography` it is 50-54 for A against 50-53 for B, which is the same
band and not a reading of the halved `draw`.

**The change pays on the big document and costs slightly on the small ones, and
the crossing point is between 56 and 381 instances on this device.** On
`typography` build B's `draw` is about **half** build A's — 0.14-0.15 ms against
0.26-0.29 — replicating in all three rounds and far outside the drift. On
`surfaces` and `layout` B is at or about 0.01 ms above A, also replicating.

The mechanism is the same in both directions. A ranged upload makes at least
five `GraphicsBuffer.SetData` calls per dirty range, because the buffer is laid
out stream-major and one contiguous run of rows is five disjoint word ranges,
plus five more for every batch boundary a range crosses. A whole upload is one
call whatever its size. So the ranged path trades call count for bytes: at 5232
bytes the calls cost more than the bytes saved, and at 41072 they cost far less.
**The partial pack's own saving is in the same term and is not separated here**
— B also skips the rect walk for every clean rect, which on a 381-instance
document with many glyph runs is real work, so the typography row is the two
savings together. Issue #1483 carries narrowing the crossing point and deciding
whether the painter should take the whole path below it.

**The rounds are interleaved because the absolute values drift.** Build A's own
`surfaces` `draw mean` moves from 0.16-0.17 in round 1 to 0.17-0.18 in round 3
across about forty minutes of continuous drawing, which is as large as the
A-to-B difference on that entry. Read sequentially — three A runs then three B
runs — that drift would have been read as the build's effect. Within every round
B is at or above A on `surfaces` and far below it on `typography`, which is the
comparison that survives. On `surfaces` in round 3 the two ranges overlap (A
reaches 0.18, B reaches down to 0.17); the sample means still separate the same
way, and the difference there is at the instrument's 0.01 ms resolution rather
than clear of it.

**What this does not say.** It does not measure the transfer, which is what R-T4
bounds and which fell on every entry. It does not measure the GPU, since `draw`
ends before Unity submits. And it does not separate the pack from the upload.

#### The Canvas beside the painter, not taken (2026-09-06)

Story #1447 was to take the epic's first CPU number for the Canvas beside the
painter — one entry held under `-renderer painter` and again under
`-renderer canvas`, the process sampler read against the compositor's frame
count. **It could not be taken, and the reason is issue #1469.**

At the time, `DashsceneCanvasBaseline.LoadManifest` read `showcase.json` through
`File.ReadAllText(Path.Combine(Application.streamingAssetsPath, ...))`, and on
Android that path is `jar:file:///data/app/<pkg>/base.apk!/assets`, which `File`
cannot open — the hazard `DashsceneShowcase.ReadStreamingAssetText`'s own
docstring recorded, measured on this device on 2026-08-29. Because `Attach` had
already destroyed `DashsceneShowcase`, a `-renderer` launch drew nothing at all:
**zero `[showcase] drew` lines in a 20 s launch, for `painter` and `canvas`
alike**, where the same APK with no `-renderer` drew normally.

The argument itself was delivered: Unity logged
`CommandLine:  -renderer painter`, and the single-token control
`-e unity '-no-frame-cost'` suppressed the frame-cost line on the same build. So
D1's CPU criterion had no Canvas reading on the target device until #1469 was
fixed, and issue #1457 — the sampler and the compositor over one window — was
untouched by this and stayed open. The apparatus written for the reading is kept
under `probe-1406/`.

**Fixed by PR #1484.** Both readers are now defined in the shared
`Samples~/Showcase/StreamingAssetText.cs` and resolve through
`StreamingAssetDocument.Resolve`; the hazard docstring is now on that class, not
on the `DashsceneShowcase` member named above.

**This reading is not among story #1447's own "Done when" bullets.** It was
attempted here because this session held the device and D1's CPU criterion had
no Canvas reading at all; what it produced instead is the defect above. The
reading was taken on 2026-12-23: "The Unity painter beside a faithful Canvas"
below.

### The Unity painter beside a faithful Canvas (2026-12-23)

    status  taken 2026-12-23 on the same Pixel 5 (Android 14, Adreno 620,
            Vulkan, rung `RawBuffer`), from one APK built by
            `just unity-demo-android 6000.3.23f1 build` at `e64fdd0`,
            `BuildOptions.None`, its hash equal to the installed file before
            and after every round. Story #1451. Every reading at 2340x1080,
            reached by `DS_DISPLAY=rotate`, in the 60 Hz mode. Three
            interleaved rounds, a dwell of 25 s per entry instead of the
            script's 20, thermal status 0 at every launch. The archive is
            `docs/archive/2026-12-23-v021-canvas-comparison/table-1451/`, and
            each dump path below is relative to it; `README.md` there holds the
            commands.

This is the comparison that D1 of
[`../decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`](../decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md)
asks for. That record holds the verdicts and the rulings; this section holds the
readings. In short: **the painter's GPU time is 3.1 to 5.1 times the Canvas's on
every row, and its process CPU per presented frame is lower on five rows of
six.**

`rest` is `-pulse 0`. `transition` is `-pulse 0.5`: a period shorter than the
spring's settle of about 1.5 s, so a spring stays in flight. In every transition
launch the painter and the Canvas drew 240 frames in each counted window. The
floor is `-renderer none`, which draws no frame, so
`measure/android/unity-frame-cost.sh` takes it with `-pulse 0` only: the floor
rows marked `transition` are a second floor reading at rest, launched beside the
transition runs.

**What `surfaces` leaves out**, which D2 rule 6 asks each reading to name. In
every painter and Canvas launch of `r1` to `r3` the `drew` line of the painter
and of the Canvas gives the same refusal, **9 rects affected**: shadows,
backdrop blurs, image fills and baked vector nodes are not drawn, and
render-target groups are not composited. The painter draws 88 instances of that
scene and the Canvas 33 elements. The `drew` lines of `typography` and `layout`
name no refusal.

**GPU time**, `gpuFrameTime` in milliseconds. A round's mean leaves out the
first window of the entry and averages the five after it. `unread` is the share
of frames in those windows with no reading, per round:

| scene        | state      | renderer | GPU mean | r1 / r2 / r3             | unread %          | `frameReady` mean per take | dumps                                                                     |
| ------------ | ---------- | -------- | -------: | ------------------------ | ----------------- | -------------------------- | ------------------------------------------------------------------------- |
| `surfaces`   | rest       | painter  |   11.093 | 11.100 / 11.074 / 11.104 | 0.0 / 0.0 / 0.0   | 16.80 / 16.64 / 16.68      | `r{1,2,3}/rest-painter/`, `c{1,2,3}/rest/surfaces-painter/`               |
| `surfaces`   | rest       | Canvas   |    2.183 | 2.176 / 2.190 / 2.182    | 0.0 / 0.0 / 0.0   | 16.67 / 16.66 / 16.67      | `r{1,2,3}/rest-canvas/`, `c{1,2,3}/rest/surfaces-canvas/`                 |
| `surfaces`   | rest       | floor    |    0.689 | 0.688 / 0.690 / 0.688    | 0.6 / 0.3 / 0.3   | 16.66 / 16.66 / 16.67      | `r{1,2,3}/rest-none/`, `c{1,2,3}/rest/surfaces-none/`                     |
| `surfaces`   | transition | painter  |   10.917 | 10.922 / 10.916 / 10.912 | 0.0 / 0.0 / 0.0   | 16.80 / 16.64 / 16.68      | `r{1,2,3}/transition-painter/`, `c{1,2,3}/transition/surfaces-painter/`   |
| `surfaces`   | transition | Canvas   |    2.163 | 2.168 / 2.164 / 2.158    | 0.0 / 0.0 / 0.0   | 16.66 / 16.67 / 16.67      | `r{1,2,3}/transition-canvas/`, `c{1,2,3}/transition/surfaces-canvas/`     |
| `surfaces`   | transition | floor    |    0.690 | 0.688 / 0.692 / 0.690    | 0.8 / 0.4 / 0.9   | 16.67 / 16.67 / 16.67      | `r{1,2,3}/transition-none/`, `c{1,2,3}/transition/surfaces-none/`         |
| `typography` | rest       | painter  |    7.472 | 7.480 / 7.482 / 7.454    | 0.0 / 0.0 / 0.0   | 16.65 / 16.67 / 16.67      | `r{1,2,3}/rest-painter/`, `c{1,2,3}/rest/typography-painter/`             |
| `typography` | rest       | Canvas   |    1.623 | 1.630 / 1.630 / 1.610    | 3.3 / 5.5 / 3.5   | 16.66 / 16.67 / 16.67      | `r{1,2,3}/rest-canvas/`, `c{1,2,3}/rest/typography-canvas/`               |
| `typography` | rest       | floor    |    0.690 | 0.690 / 0.690 / 0.690    | 1.2 / 0.8 / 0.7   | 16.67 / 16.67 / 16.67      | `r{1,2,3}/rest-none/`, `c{1,2,3}/rest/typography-none/`                   |
| `typography` | transition | painter  |    7.512 | 7.522 / 7.520 / 7.494    | 0.0 / 0.0 / 0.0   | 16.65 / 16.64 / 16.80      | `r{1,2,3}/transition-painter/`, `c{1,2,3}/transition/typography-painter/` |
| `typography` | transition | Canvas   |    1.651 | 1.660 / 1.662 / 1.632    | 8.9 / 13.3 / 15.9 | 16.67 / 16.67 / 16.67      | `r{1,2,3}/transition-canvas/`, `c{1,2,3}/transition/typography-canvas/`   |
| `typography` | transition | floor    |    0.691 | 0.690 / 0.692 / 0.690    | 0.5 / 0.2 / 0.4   | 16.67 / 16.67 / 16.64      | `r{1,2,3}/transition-none/`, `c{1,2,3}/transition/typography-none/`       |
| `layout`     | rest       | painter  |    6.900 | 6.900 / 6.900 / 6.900    | 0.0 / 0.0 / 0.0   | 16.67 / 16.83 / 16.82      | `r{1,2,3}/rest-painter/`, `c{1,2,3}/rest/layout-painter/`                 |
| `layout`     | rest       | Canvas   |    2.177 | 2.174 / 2.176 / 2.182    | 2.1 / 2.9 / 2.1   | 16.66 / 16.67 / 16.67      | `r{1,2,3}/rest-canvas/`, `c{1,2,3}/rest/layout-canvas/`                   |
| `layout`     | rest       | floor    |    0.689 | 0.688 / 0.690 / 0.690    | 0.8 / 0.6 / 0.5   | 16.67 / 16.67 / 16.67      | `r{1,2,3}/rest-none/`, `c{1,2,3}/rest/layout-none/`                       |
| `layout`     | transition | painter  |    6.852 | 6.852 / 6.854 / 6.850    | 0.0 / 0.0 / 0.0   | 16.82 / 16.81 / 16.81      | `r{1,2,3}/transition-painter/`, `c{1,2,3}/transition/layout-painter/`     |
| `layout`     | transition | Canvas   |    2.186 | 2.186 / 2.184 / 2.188    | 5.5 / 5.2 / 11.3  | 16.67 / 16.67 / 16.67      | `r{1,2,3}/transition-canvas/`, `c{1,2,3}/transition/layout-canvas/`       |
| `layout`     | transition | floor    |    0.691 | 0.690 / 0.690 / 0.692    | 0.8 / 0.4 / 0.8   | 16.67 / 16.67 / 16.81      | `r{1,2,3}/transition-none/`, `c{1,2,3}/transition/layout-none/`           |

**Every row is at the panel rate**, by the "Met when" test of D1 in
[`../decisions/the-gpu-frame-on-the-target-device-is-budgeted.md`](../decisions/the-gpu-frame-on-the-target-device-is-budgeted.md),
in all three takes: `averageFPS` 62.49 or 62.50, no dropped frame, and no
presented interval of 18 ms or more among the 601 to 607 of each 10 s window.
The histogram's buckets are whole milliseconds. Over the 54 captures, 12 have
intervals in the 17 ms bucket: 14 in all, and at most 2 in one capture, where
the test allows one in a hundred above 17 ms. So `gpuFrameTime` is the
comparison on every row, and the `frameReady` cadence, between 16.64 and 16.83
ms, is the pace and ranks nothing. The Unity painter meets that budget on
`surfaces` with these readings.

Where the painter's GPU time goes is a separate diagnosis of the same day:
[`../technotes/unity-painter-gpu-cost.md`](../technotes/unity-painter-gpu-cost.md).
It is the fragment shader's own work, at about 1.96 ms per shaded megapixel of
solid fill against 0.26 for the Canvas.

Unread frames are mostly the Canvas's, up to 15.9 % on `typography` in a
transition. The painter's rows have none. The cause is not known.

**Process CPU per presented frame**, in milliseconds, from `unity-cpu.md` of the
same `r1` to `r3` launches. No window dropped a frame:

| scene        | state      | renderer | CPU per frame | r1 / r2 / r3       | % of one core | presented          |
| ------------ | ---------- | -------- | ------------: | ------------------ | ------------- | ------------------ |
| `surfaces`   | rest       | painter  |          6.21 | 6.28 / 6.16 / 6.18 | 38 / 37 / 37  | 1505 / 1505 / 1507 |
| `surfaces`   | rest       | Canvas   |          7.16 | 7.08 / 7.19 / 7.21 | 43 / 43 / 43  | 1505 / 1506 / 1512 |
| `surfaces`   | rest       | floor    |          6.47 | 6.51 / 6.46 / 6.44 | 39 / 39 / 39  | 1507 / 1508 / 1506 |
| `surfaces`   | transition | painter  |          6.76 | 6.71 / 6.80 / 6.78 | 40 / 41 / 41  | 1506 / 1507 / 1506 |
| `surfaces`   | transition | Canvas   |          8.50 | 8.52 / 8.46 / 8.53 | 51 / 51 / 51  | 1507 / 1507 / 1508 |
| `surfaces`   | transition | floor    |          6.47 | 6.46 / 6.50 / 6.44 | 39 / 39 / 39  | 1508 / 1506 / 1504 |
| `typography` | rest       | painter  |          7.02 | 6.99 / 7.08 / 6.98 | 42 / 43 / 42  | 1507 / 1510 / 1509 |
| `typography` | rest       | Canvas   |          7.07 | 7.12 / 7.01 / 7.07 | 43 / 42 / 43  | 1508 / 1508 / 1510 |
| `typography` | rest       | floor    |          6.44 | 6.30 / 6.67 / 6.34 | 38 / 38 / 38  | 1510 / 1443 / 1509 |
| `typography` | transition | painter  |          7.71 | 7.72 / 7.75 / 7.66 | 46 / 47 / 46  | 1507 / 1507 / 1513 |
| `typography` | transition | Canvas   |          8.17 | 8.32 / 8.22 / 7.98 | 50 / 50 / 48  | 1508 / 1509 / 1506 |
| `typography` | transition | floor    |          6.37 | 6.33 / 6.41 / 6.37 | 38 / 39 / 38  | 1511 / 1510 / 1509 |
| `layout`     | rest       | painter  |          6.83 | 6.82 / 6.84 / 6.82 | 41 / 41 / 41  | 1507 / 1508 / 1507 |
| `layout`     | rest       | Canvas   |          6.74 | 6.68 / 6.75 / 6.79 | 40 / 41 / 41  | 1510 / 1508 / 1510 |
| `layout`     | rest       | floor    |          6.36 | 6.36 / 6.39 / 6.32 | 38 / 38 / 38  | 1511 / 1511 / 1511 |
| `layout`     | transition | painter  |          7.33 | 7.32 / 7.37 / 7.29 | 44 / 44 / 44  | 1508 / 1508 / 1509 |
| `layout`     | transition | Canvas   |          7.86 | 7.92 / 7.88 / 7.78 | 48 / 48 / 47  | 1510 / 1511 / 1509 |
| `layout`     | transition | floor    |          6.36 | 6.38 / 6.37 / 6.34 | 38 / 38 / 38  | 1510 / 1508 / 1510 |

On `surfaces` at rest the painter is below the floor in every round, so the
floor is not a lower bound for this quantity. One floor window, `typography` at
rest in round 2, presented 1443 frames where the others presented about 1508; it
raises that cell to 6.67. Neither is explained. No thread was pinned: in all 54
captures under `c1/` to `c3/`, `UnityMain` and the render thread were on core 6
or 7, but those are other launches than the ones the CPU figures come from, and
no core frequency was read.

**The main-thread time ranks nothing.** `unity-threads.md` counts drawn frames
only, so no renderer has a line at rest and the floor has none at all. In a
transition both renderers read a mean of 16.65 to 16.66 ms on every scene and
round, because the counter is wall time and includes the wait for the pacer. The
owner withdrew D1's main-thread clause on 2026-12-24, so D1 no longer reads this
line.

**The painter's launches logged an engine error that the Canvas's did not**:
`Local keyword DS_HAS_STROKES doesn't exist in the shader`, three times for each
load of a showcase scene, outside the counted windows. `Text.shader` does not
declare that keyword, and `BrgPainter.Declares` constructs a `LocalKeyword` to
ask whether a shader does. The player of `938c2275` does not log it
(2026-12-27).

#### The lean painter's row (issue #1347)

Taken the same evening after the Unity rounds, from `demo-android` built in
release at the same commit, at 2340x1080, by `measure/android/frame-capture.sh`:
three samples of 240 drawn frames per scene, two passes. Milliseconds:

| scene        | tick      | paint | submit mean, pass 1   | submit mean, pass 2   | % of one core | `averageFPS`  | dumps                   |
| ------------ | --------- | ----- | --------------------- | --------------------- | ------------- | ------------- | ----------------------- |
| `surfaces`   | 0.29-0.30 | 0.04  | 35.97 / 36.23 / 36.03 | 35.97 / 36.13 / 36.03 | 9-11          | 13.97 / 13.92 | `lean{1,2}/surfaces/`   |
| `typography` | 0.41-0.44 | 0.10  | 3.85 / 3.39 / 3.45    | 3.76 / 3.20 / 3.37    | 14-18         | 35.13 / 35.13 | `lean{1,2}/typography/` |
| `layout`     | 0.26-0.28 | 0.02  | 3.57 / 2.89 / 3.25    | 3.75 / 3.10 / 3.18    | 9-12          | 36.66 / 36.88 | `lean{1,2}/layout/`     |

**No column here is comparable with a column of the Unity tables.** `submit` is
defined in `demo-android/src/timing.rs`: the upload, the encode, the submit and
the swapchain, including the wait for it. Added to `paint` it is what
`demo/src/shell.rs` reports as `present`. It is neither `gpuFrameTime` nor
process CPU per presented frame. The lean host pulses its scene every 2.5 s and
skips the frames that change nothing, so its `averageFPS` includes idle gaps.
And on `surfaces` it draws the shadows, the backdrop blur, the image fills and
the baked vector nodes that the Unity painter refuses, 9 rects by that painter's
own `drew` line. The first sample of each pass includes pipeline warm-up, with
maxima of 89 to 138 ms.

### The vertex-stage reads, an interim reading (2026-12-24)

    status  **interim**: two rounds of the first step of story #1504, and not a
            take of D1's six rows. Taken 2026-12-24 on the same Pixel 5
            (Android 14, Adreno 620, Vulkan) from one APK, its hash equal to the
            installed file before and after every launch. Unity 6000.3.23f1, at
            `85c93064`, plus the probe's documents and its `justfile` part (from
            `../probe-1504/patches/p1504-probe-on-7bdb1bfd.patch`), plus
            `patches/arms.patch`. Every reading at 2340x1080 by
            `DS_DISPLAY=rotate`, thermal status 0. The archive is
            `docs/archive/2026-12-24-painter-fragment-reads/step1-1504/`, and
            each path below is relative to it; `RESULTS.md` there holds the
            whole analysis.

The step moves the ordered path's per-pixel table reads to the vertex stage and
declares the gradient strip and the glyph atlas at full precision
([`unity-csharp-host.md`](unity-csharp-host.md), "Two draw paths"). Three arms
were keywords of one player: `before` is the shader as it was, `float` is that
with the two texture declarations alone, and `after-float` is the whole step, as
it was at `85c93064`. The Canvas and the empty floor ran in the same player.

**`85c93064` is on no branch.** It is a commit of the story's branch from before
its commits were squashed. The merged code differs from it in two ways. The
commits after it changed tests and records, and no file under the package's
`Runtime/`. The corrections after the first review then changed the row loads of
`DsFixedRows`, so the ordered path's compiled vertex stage differs. The compiled
GLES fragment text does not: `gles/fix1/` holds the text of all 20 keyword sets
with those corrections and `gles/task4b/` the text of `85c93064`, and in each
pair `cmp` finds the part from `#ifdef FRAGMENT` to the end byte-identical. The
archive's `README.md` has the command. The corrections after the second review
changed tests, records and comments, and the compiled text of all 20 keyword
sets stayed byte-identical.

**A second session on the same phone read the code with the corrections of both
reviews, at `f8e604bf`.** That commit is on no branch either: the merged commit
differs from it in records alone. One player was built from it, with the
session's four documents and without the arm keywords. All seven pictures are
equal to the `after-float` pictures in every pixel, and `edges.py` gives the
same result on `layout`: 0 of 10 edges above 0.015, the worst 0.012. The GPU
frame time at rest, two interleaved rounds, mean in ms, against the first
session's reading:

| scene        | painter | `after-float` | Canvas | Canvas, first session |
| ------------ | ------: | ------------: | -----: | --------------------: |
| `surfaces`   |   6.923 |         6.933 |  2.173 |                 2.184 |
| `typography` |   2.988 |         3.007 |  1.631 |                 1.630 |
| `layout`     |   3.734 |         3.732 |  2.170 |                 2.163 |

No scene costs more than 0.002 ms above its first reading. `typography` reads
0.019 ms lower, where the Canvas and the empty floor moved by at most 0.011 ms
on the scenes, so by the rule written before the session it is a difference. Its
cause was **not identified**: in the first session the unchanged `after-float`
arm moved by 0.018 and 0.019 ms on the documents RR1 and G1 between two pairs of
rounds, and the two sessions also differ in the player and in the phone's
temperature. Not read in this session: a transition, and whether
`robustBufferAccess` is on. Raw:
`docs/archive/2026-12-24-painter-fragment-reads/step1-1504/confirm/`.

**Procedure.** `measure/android/unity-frame-cost.sh`, one launch per arm and
round, a dwell of 25 s per entry, two interleaved rounds, the second in reverse
order. A reading is the mean of five 240-frame windows after the first. All 112
readings were accepted, and all 112 compositor windows pass the panel-rate test
that D1 had then. `S1`, `RR1`, `G1` and `A6` are the documents of
[`../technotes/unity-painter-gpu-cost.md`](../technotes/unity-painter-gpu-cost.md):
a solid, a rounded solid, a gradient, and six translucent layers. They cover 49
% of the drawable (issue #1510), so their times are not those of a full screen.

**GPU time at rest**, `gpuFrameTime` in milliseconds, round 1 / round 2 and the
mean. Dumps: `session/r{1,2}-<arm>/`. The three scene rows are interim:

| entry                  | `before`                | `float`                 | `after-float`        | Canvas               | floor                |
| ---------------------- | ----------------------- | ----------------------- | -------------------- | -------------------- | -------------------- |
| `surfaces` (interim)   | 11.102 / 11.110, 11.106 | 11.164 / 11.164, 11.164 | 6.938 / 6.928, 6.933 | 2.184 / 2.184, 2.184 | 0.700 / 0.690, 0.695 |
| `typography` (interim) | 7.482 / 7.454, 7.468    | 7.720 / 7.722, 7.721    | 3.012 / 3.002, 3.007 | 1.630 / 1.630, 1.630 | 0.698 / 0.690, 0.694 |
| `layout` (interim)     | 6.900 / 6.906, 6.903    | 7.196 / 7.194, 7.195    | 3.730 / 3.734, 3.732 | 2.154 / 2.172, 2.163 | 0.686 / 0.690, 0.688 |
| `S1`                   | 3.102 / 3.102, 3.102    | 3.098 / 3.088, 3.093    | 1.438 / 1.452, 1.445 | 1.040 / 1.040, 1.040 | 0.690 / 0.690, 0.690 |
| `RR1`                  | 3.230 / 3.230, 3.230    | 3.086 / 3.096, 3.091    | 1.988 / 1.968, 1.978 | 1.040 / 1.040, 1.040 | 0.690 / 0.690, 0.690 |
| `G1`                   | 4.586 / 4.610, 4.598    | 4.388 / 4.384, 4.386    | 2.656 / 2.640, 2.648 | 1.110 / 1.082, 1.096 | 0.688 / 0.690, 0.689 |
| `A6`                   | 13.762 / 13.746, 13.754 | 13.510 / 13.566, 13.538 | 5.602 / 5.594, 5.598 | 2.572 / 2.578, 2.575 | 0.688 / 0.690, 0.689 |

**GPU time of the scenes in a transition** (`-pulse 0.5`), all interim. Dumps:
`session/p{1,2}-<arm>/`. `float` was read at rest only:

| scene        | `before`                | `after-float`        | Canvas               |
| ------------ | ----------------------- | -------------------- | -------------------- |
| `surfaces`   | 10.946 / 10.940, 10.943 | 6.838 / 6.830, 6.834 | 2.166 / 2.160, 2.163 |
| `typography` | 7.526 / 7.502, 7.514    | 3.006 / 3.006, 3.006 | 1.664 / 1.666, 1.665 |
| `layout`     | 6.860 / 6.860, 6.860    | 3.700 / 3.682, 3.691 | 2.180 / 2.184, 2.182 |

- **The step lowers every entry, and none reaches the Canvas.** At rest the
  scenes take 1.7 to 3.2 times the Canvas's time (interim). The verdict of
  2026-12-23 on the GPU clause of D1 stood.
- **The two declarations alone cost time on the scenes**: `float` is above
  `before` by 0.058, 0.253 and 0.292 ms on `surfaces`, `typography` and `layout`
  (interim), each more than its band. It is below on `RR1`, `G1` and `A6`, and
  the same on `S1`. The cause is inference, in the technote named above.
- **`after-float` reads above the probe's variant C**, which passes the same
  rows without the declarations: by 0.75 ms on `surfaces`, 0.15 on `typography`
  and 0.10 on `layout` (interim), and by 0.21 on `G1`, which is above the band.
  That was another player. Drift does not explain those four; part of the excess
  on `A6`, 0.22 ms, may be drift. Precision was the supposed reason. The second
  probe does not support it, and the excess has no explanation: the technote
  named above, "What is inference".

**The pictures.** `float` and `after-float` are equal in every pixel on all
seven entries, so the move of the reads changes no pixel. Between `before` and
`float` the rule set in advance was at most one level of 255 outside edges and
glyphs:

- **It is exceeded as written on 108 pixels of `surfaces`**, in `tile-diamond`,
  by two levels of green in the screenshot. The limit was not changed. The
  screenshot is converted to Display P3, and the calibration of that conversion
  allows 1 to 3 levels in the drawn frame; one level is the most likely reading,
  which is inference. Computed from the gradient, the green there is 104.15:
  `float` has 105 and `before` 103, so `float` is the closer arm on those 108
  pixels.
- The other differing pixels of `surfaces`, `typography`, `RR1` and `G1` are
  consistent with one drawn level at the conversion tolerance used, 0.55 of a
  level; larger differences are not excluded.
- **`layout` differs on 562,069 pixels, by up to 83 levels at the edges of its
  nodes** and by 1 level elsewhere, in values of the screenshot. The rule
  excludes edges. Ten edges were compared with the geometry, at a limit of 0.015
  of coverage: 8 were above it on `before` and none is on `float`, which is the
  defect of issue #1509 being removed. One of the ten, `wide bottom`, moved away
  from the geometry, from 0.006 to 0.012, inside the limit. That the other edge
  differences are the same defect is inference.
- On `RR1` 1,231,195 pixels differ by one level, which is within the rule and
  **not explained**.

**Issue #1509's cause is confirmed on the phone.** `edges.py` compares ten edges
of `layout` with the scene's geometry, at a limit of 0.015 of coverage: 8 of 10
are above it on `before`, the largest by 0.491, and 0 of 10 on `float` and on
`after-float`. The Canvas picture also reads 8 of 10 above the limit by that
script.

**The controller of the session ruled, under delegation from the owner, that the
step ships with the two declarations.** On the 108 pixels of `surfaces` that
were compared, `float` is closer to the analytic colour; with the declarations
the edges do not depend on how the compiler allocates temporaries; and the
editor gate's precision check depends on them. If the ruling is wrong its cost
is up to about 0.75 ms on `surfaces` (interim), which is inference. An arm that
differs in the declarations alone was read later the same day, and the shader
without them was slower on every entry
([`../technotes/unity-painter-gpu-cost.md`](../technotes/unity-painter-gpu-cost.md),
"What the second probe of 2026-12-24 settled"), so that cost is refuted.

Not read: the lit classes, GLES, the GPU clock, the Vulkan binary, and whether
`robustBufferAccess` is on.

### The run programs, an interim reading (2026-12-25)

    status  **interim**: two rounds of step 2a of story #1504, and not a take
            of D1's six rows, so it does not rule on the criterion of epic
            #1441. Taken 2026-12-25 on the same Pixel 5 (Android 14, Adreno
            620, Vulkan) from one APK, its hash equal to the installed file
            before and after every launch. Unity 6000.3.23f1, at `e4281870`,
            plus `applied.patch` and `session.patch`, which add documents, launch
            arguments and log lines, set
            `PlayerSettings.strictShaderVariantMatching` and change no shader.
            Every reading at 2340x1080 with the display rotated. The archive is
            `docs/archive/2026-12-24-painter-run-programs/step2a-1504/session/`,
            and each path below is relative to it; `RESULTS.md` there holds the
            whole analysis, with what it could not explain.

Step 2a computes the per-corner arithmetic in the vertex stage and draws each
run with a program for its kind of paint and its clip state
([`unity-csharp-host.md`](unity-csharp-host.md), "Two draw paths"). `e4281870`
is a commit of the story's branch from before its commits are squashed.

**Procedure.** `measure/android/unity-frame-cost.sh`, one launch per arm and
round, a dwell of 25 s per entry, two interleaved rounds, the second in reverse
order. A GPU reading is the mean of five 240-frame windows after the first. The
spread is the difference between the rounds.

**GPU frame time**, `gpuFrameTime` in milliseconds, mean of the rounds, with the
spread. Dumps: `r{1,2}-<renderer>-<state>/`; table: `six.txt`. Step 1 is the
second session of the section above:

| scene        | state | painter       | Canvas        | painter minus Canvas | ratio | step 1 |
| ------------ | ----- | ------------- | ------------- | -------------------: | ----: | -----: |
| `surfaces`   | rest  | 2.698 (0.020) | 2.178 (0.004) |               +0.520 |  1.24 |  6.923 |
| `surfaces`   | pulse | 2.654 (0.000) | 2.164 (0.004) |               +0.490 |  1.23 |        |
| `typography` | rest  | 1.728 (0.024) | 1.622 (0.000) |               +0.106 |  1.07 |  2.988 |
| `typography` | pulse | 1.752 (0.036) | 1.647 (0.034) |               +0.105 |  1.06 |        |
| `layout`     | rest  | 1.648 (0.004) | 2.170 (0.000) |               -0.522 |  0.76 |  3.734 |
| `layout`     | pulse | 1.628 (0.024) | 2.186 (0.004) |               -0.558 |  0.74 |        |

- **`layout` is below the Canvas; `surfaces` and `typography` are above it.**
  This reading does not rule on the GPU clause of D1: the verdict of 2026-12-23
  stood until the six rows were taken again on 2026-12-27.
- **More than half of the gain since step 1 does not come from the runs.** With
  a bound of 0 every run of nodes draws with the general program, and the scenes
  already read 3.942, 2.292 and 2.337 ms. The cut by kind and clip state adds
  1.244, 0.564 and 0.689 ms, which is 29 %, 45 % and 33 % of the gain. Step 1 is
  from another session, and the readings with a bound of 0 are from later
  rounds, on a warmer phone.
- **`typography` and `layout` read 0.16 and 0.14 ms above the probe's arm** with
  the same parts. A later probe found the cause of most of it: the test for an
  edge width of zero
  ([`../technotes/unity-painter-gpu-cost.md`](../technotes/unity-painter-gpu-cost.md),
  "What the third probe settled"). `surfaces` reads 0.425 ms below the probe's
  arm, and the cause of that was not looked for.

**One kind of paint alone**, GPU time at rest in milliseconds, mean of the
rounds with the spread, on the documents of the section above, which cover 49 %
of the drawable. The first three columns are of this session (`six.txt`). Step 1
is `after-float` in the first session of that section, and the probe is its arm
XC (`docs/archive/2026-12-24-painter-run-programs/probe2-1504/RESULTS.md`):

| document                     | painter       | Canvas        | floor         | step 1 | probe |
| ---------------------------- | ------------- | ------------- | ------------- | -----: | ----: |
| `S1`, one solid              | 1.047 (0.006) | 1.027 (0.018) | 0.699 (0.002) |  1.445 | 1.011 |
| `G1`, one linear gradient    | 1.240 (0.000) | 1.104 (0.004) | 0.703 (0.002) |  2.648 | 1.508 |
| `A6`, six translucent solids | 2.996 (0.012) | 2.575 (0.002) | 0.700 (0.000) |  5.598 | 2.582 |

- **A solid pixel costs more than in the probe.** `A6` reads 2.996 ms, against
  2.582 for the probe and 2.575 for the Canvas. A later probe found the cause
  ([`../technotes/unity-painter-gpu-cost.md`](../technotes/unity-painter-gpu-cost.md)).
- **A gradient pixel costs less than in the probe**, and the cause of that was
  not looked for. It costs more than in the Canvas, and the same technote says
  what removed that.
- **The step 1 and probe values come from other players**, each installed in its
  own session. The probe also switched its arms inside one launch. Between the
  probe's session and this one the Canvas and the floor moved by at most 0.018
  ms, and that is the only control on the comparison.

**Process CPU per presented frame.** In a transition the painter is below the
Canvas by 0.76 ms on `surfaces`, 0.50 on `typography` and 0.65 on `layout`. At
rest there is no firm result on any scene: the difference is inside the band on
`surfaces` and `layout`, and on `typography` the 0.12 ms by which the painter is
lower is as large as the range of the painter's own launches.

**Draws and clip states.** `surfaces` takes 18 draws, `typography` 12 and
`layout` 3, against 4, 11 and 1 before. On `surfaces` 84 instances are in the
"none" state and 4 in the one-box state, on `typography` 392 and 1, and on
`layout` 91 and 0. No instance of the three takes the loop, and no scene comes
near the bound of 64.

**The clip states' GPU cost**, at rest, two later interleaved rounds. The
instances of one state were drawn with the loop, and the time compared with the
shipped choice (`clip.txt`):

| scene        | one box drawn with the loop | "none" drawn with the loop |
| ------------ | --------------------------: | -------------------------: |
| `surfaces`   |                      +0.159 |                     +0.496 |
| `typography` |           -0.015, no result |                     +0.320 |
| `layout`     |            no such instance |                     +0.235 |

`layout` has no clip in its document, so its value is the cost of an empty loop.

**The cost of a draw** was read on K400, a synthetic document of 400 instances
whose kinds alternate, with 1 draw and with 400: 10.83 µs of CPU and 8.2 µs of
GPU time per draw. On `surfaces` 14 more draws cost 22.1 µs of CPU each; that
this time belongs to the draws is an inference. `draws.txt` has the readings,
and `unity-csharp-host.md` says what was decided from them. The new cut itself
adds at most 0.023 ms of CPU per drawn frame on the scenes.

**The pictures are inside their limits**, 200 pixels per picture and 2 levels.
Against step 1, `surfaces` differs on 23 pixels by 1 level, `typography` on 60
by at most 2 and `layout` on 3 by 1, and 0 of 10 edges of `layout` are above
0.015. Drawing the "none" instances with the loop gives identical pictures.
Drawing the one-box instances with the loop, or every run of nodes with the
general program, changes 4 pixels of `surfaces` by 1 level and nothing else
(`pictures.txt`).

**The log holds no shader compile or link error, no missing variant and no
pipeline error** (`shader-log-search.txt`). No validation layer was on, so the
absence of a validation message proves nothing.

**The first frame after an entry loads was long in part of the session.** With
the shipped arguments it was 35 to 44 ms on `surfaces` and `typography` in each
launch up to 13:31 and absent in every later one, and 38 to 50 ms on K400 in
every launch. The session does not explain it. Issue #1513 holds the question.

Not covered: the one-box programs of a solid and of a stroke, which no entry
draws, the lit classes, OpenGL ES, the GPU clock, and any other phone.

### The remaining fragment cost, an interim reading (2026-12-26)

    status  **interim**: step 2b of story #1504, and not a take of D1's six
            rows, so it does not rule on the criterion of epic #1441. **Its GPU
            values are `gpuFrameTime` readings and not D1 verdicts**, because
            the test of the panel rate that D1 had then fails on five rows of
            six and no `frameReady` cadence was taken. Taken on the same Pixel 5
            (Adreno 620, Vulkan) from one APK, its hash equal to the installed
            file before and after every launch. Unity 6000.3.23f1, at
            `15daf8ad`, plus `applied.patch` and `session.patch`, which add
            documents, launch arguments, forced cuts and log lines and change no
            shader. 2340x1080, rotated display. The archive is
            `docs/archive/2026-12-26-painter-remaining-fragment-cost/step2b-1504/session/`,
            and each path below is relative to it; `RESULTS.md` there holds the
            whole analysis.

Step 2b adds a program for square solids and one for each gradient type, draws a
stroke as a ring round its empty middle, and takes the test for an edge width of
zero out of the programs for one kind of paint
([`unity-csharp-host.md`](unity-csharp-host.md), "Two draw paths"). `15daf8ad`
is a commit of the story's branch from before its commits are squashed.

**Procedure.** That of the section above, with six interleaved rounds for the
painter and the Canvas at rest and two for every other arm. The band is the
larger of the two renderers' spreads between rounds.

**GPU frame time**, `gpuFrameTime` in milliseconds, mean of the rounds, with the
spread (`tables.txt`):

| scene        | state | painter       | Canvas        | painter minus Canvas |  band | panel rate |
| ------------ | ----- | ------------- | ------------- | -------------------: | ----: | ---------- |
| `surfaces`   | rest  | 2.038 (0.018) | 2.136 (0.044) |               -0.098 | 0.044 | fails      |
| `typography` | rest  | 1.506 (0.036) | 1.562 (0.022) |               -0.056 | 0.036 | fails      |
| `layout`     | rest  | 1.457 (0.016) | 2.123 (0.016) |               -0.666 | 0.016 | fails      |
| `surfaces`   | pulse | 1.984 (0.012) | 2.131 (0.090) |               -0.147 | 0.090 | fails      |
| `typography` | pulse | 1.500 (0.040) | 1.570 (0.076) |               -0.070 | 0.076 | fails      |
| `layout`     | pulse | 1.433 (0.038) | 2.122 (0.036) |               -0.689 | 0.038 | passes     |

- **The painter's mean is below the Canvas's on all six rows**, on `typography`
  in a transition by less than the band. At rest it is below in each of the six
  rounds.
- **On the one-layer gradient the painter's mean is not below the Canvas's.**
  `G1` reads 1.020 ms against 1.012, inside the band of 0.036, so no result.
  `A6` reads 2.508 against 2.539, below by more than the band of 0.018. In step
  2a the painter read 1.240 and 2.996.
- **The panel-rate test** allows at most 1 % of the presented intervals above 17
  ms in every round. The largest share is 1.83 % (`panel-rate.txt`). D1, as it
  was then, compared the cadence in that case, so five rows have no verdict
  here.
- **8391 of 100800 GPU frames could not be read**, with both renderers and the
  floor, and the rounds that hold them read higher. Between rounds of the same
  kind the signs hold: `surfaces` is then at -0.082 (`unread.txt`).

**Process CPU per frame**, in milliseconds:

| scene        | state | painter     | Canvas      | painter minus Canvas | band | by D1's band, as it was then |
| ------------ | ----- | ----------- | ----------- | -------------------: | ---: | ---------------------------- |
| `surfaces`   | rest  | 7.29 (0.18) | 7.15 (0.25) |                +0.14 | 0.25 | no result                    |
| `typography` | rest  | 6.89 (0.28) | 6.97 (0.27) |                -0.08 | 0.28 | no result                    |
| `layout`     | rest  | 6.77 (0.37) | 6.84 (0.28) |                -0.07 | 0.37 | no result                    |
| `surfaces`   | pulse | 7.93 (0.03) | 8.41 (0.04) |                -0.48 | 0.04 | below                        |
| `typography` | pulse | 7.65 (0.19) | 7.98 (0.19) |                -0.33 | 0.19 | below                        |
| `layout`     | pulse | 7.30 (0.06) | 7.79 (0.36) |                -0.49 | 0.36 | below                        |

- **On `surfaces` at rest the painter is above the Canvas in six rounds of six
  under the count used**, although the difference is inside the band. With the
  composed frames alone it is below in two of the six. The cause is not known.
- **The count of frames is not the one of the committed tool.** That tool
  divides by the compositor's count for the player's layer, which was broken in
  this session: the compositor logged `timeRecords is at its maximum size[64]`
  and lost about 65 frames with each such line. The table divides by the
  composed plus the missed frames, a rule that was set during the session and
  that has been D1's since 2026-12-27. The composed frames alone and the
  player's own count give the same verdicts. With the layer's count `surfaces`
  and `typography` in a transition become "no result" (`cpu-counts.txt`).

**The compositor missed frames, and the cause is not verified.** It missed up to
56 in an entry's 25 s in the accepted launches, and 578 to 710 in three refused
ones. It missed none in the scene launches of the section above. The floor,
which draws nothing, missed them too. The logs rule out as the difference the 25
s windows, a restart of the phone, heat, an application opened by a person and,
for these arms, `-draw-every-frame`. These stay open: the overlay session that
Google Play's game service starts at each launch, the phone's Wi-Fi activity,
the session's own build and patch, and three entries a launch in place of eight.
Later readings answer two of these: frames are missed with Wi-Fi off, and with
an unpatched player, so neither Wi-Fi activity nor the patch is needed for it
("The six rows after step 2b (2026-12-27)" below).

**The hole of a stroke opens.** Two documents hold the same 16 boxes of 620x380:
strokes of 8 px read 0.891 ms, and strokes of 200 px, which leave no hole, read
1.962 with the same program. With the general program, which draws full quads,
the thin ones read 2.774.

**Draws**: `surfaces` 19, `typography` 12, `layout` 4. A document of 33 rows of
a solid and a label keeps its programs at 66 draws, and reads 0.114 ms of GPU
time less than with the general program.

**The cut costs 3 to 19 µs a call more than in step 2a** at rest: 20.5 µs on
`surfaces`, 62.4 on `typography` and 18.8 on `layout`. The largest increase, 19
µs, is on K400, which takes 59.4. The likely cause, not tested, is
`DrawRouting.CutRuns` itself, which now reads each solid's radii and each
gradient's type. A settled document is cut once and not on each frame.

**The pictures are inside their limits** (`pictures.txt`). With full-quad
strokes the three scenes equal step 2a's, `typography` included. The ring
changes 27 pixels of `surfaces` and 208 of `layout`, and 2188 of the render
gate's stroke fixture with the loop for one box, each by 1 level. **The logs
hold no shader compile or link error, no missing variant and no pipeline
error**; no validation layer was on.

**First windows.** The table has the longest interval after the frame that loads
an entry, in milliseconds (`first.txt`, `issue-1513.md`). The application's data
was cleared before two launches of each renderer:

| entry        | painter, cleared | Canvas, cleared | painter, all launches | Canvas, all launches |
| ------------ | ---------------: | --------------: | --------------------: | -------------------: |
| `surfaces`   |       32.9, 35.3 |      36.0, 31.5 |          26.8 to 36.2 |         18.5 to 36.0 |
| `typography` |       31.2, 33.4 |      18.4, 18.6 |          31.2 to 38.0 |         17.9 to 39.3 |
| K400         |       39.8, 49.0 |      18.4, 20.1 |          18.9 to 56.1 |         18.4 to 20.1 |

So a long interval on `surfaces` is not particular to the painter. The 18.9 ms
on K400 is from the launch that drew the strokes with full quads, and every
other launch read 39.8 or more. Which program a long frame belongs to is not
known, and issue #1513 stays open.

Not covered: the programs of a solid with either kind of corner, of a linear and
of a diamond gradient, each with one clip box or with the loop, which no entry
drew with any cut. Those of an angular and of a radial gradient and of text drew
with the loop only under a forced cut. Also not covered: the lit classes, OpenGL
ES (issue #1492), the clocks of the GPU and the CPU, the published player, which
has no `DASHSCENE_RENDER_GATE`, and any other phone.

### The six rows after step 2b (2026-12-27)

    status  taken 2026-12-27, from 07:44 to 09:56, on the same Pixel 5 (Android
            14, Adreno 620, Vulkan), from one APK built by
            `just unity-demo-android 6000.3.23f1 build` at `938c2275` with no
            patch, `BuildOptions.None`, sha256
            `744d1fda651200924babfa1fa519ce608bbec010ffd322cce86ba95182e59c8b`,
            its hash equal to the installed file before and after every launch.
            Story #1504. 2340x1080, rotated display, thermal status 0 and Wi-Fi
            off at every check. The archive is
            `docs/archive/2026-12-27-canvas-comparison-retake/`, and each path
            below is relative to it. `RESULTS.md` there reads the rows by the
            rules D1 had before the owner's rulings of the same day. The Canvas
            is the one before pull request #1521; the next section has the
            corrected one.

The verdicts, the draws, the shares above 17 ms and the rules are in
[`../decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`](../decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md),
"The retake of 2026-12-27"; this section holds the readings. `scripts/report.py`
derives `tables.txt` from the logs, and `scripts/amended.py` derives
`amended.txt`.

**Procedure.** Six interleaved rounds, even rounds in reverse order. A round is
five launches of `measure/android/unity-frame-cost.sh` with a dwell of 25 s per
entry (painter, Canvas and floor at rest, painter and Canvas in a transition),
and two launches for the cadence, one a state, with
`measure/android/gpu-capture.sh` and its window of 10 s. A GPU reading is the
mean of five windows of 240 frames after the first of the entry. The rules were
written before the first launch, and changed once before any timing
(`RULES.md`).

**GPU time**, `gpuFrameTime` in milliseconds:

| scene        | state      | renderer |    r1 |    r2 |    r3 |    r4 |    r5 |    r6 |  mean | spread |
| ------------ | ---------- | -------- | ----: | ----: | ----: | ----: | ----: | ----: | ----: | -----: |
| `surfaces`   | rest       | painter  | 2.030 | 2.030 | 2.030 | 2.032 | 2.030 | 2.040 | 2.032 |  0.010 |
| `surfaces`   | rest       | Canvas   | 2.104 | 2.118 | 2.108 | 2.114 | 2.126 | 2.120 | 2.115 |  0.022 |
| `surfaces`   | rest       | floor    | 0.690 | 0.690 | 0.690 | 0.690 | 0.690 | 0.680 | 0.688 |  0.010 |
| `surfaces`   | transition | painter  | 1.982 | 1.980 | 1.986 | 1.984 | 1.986 | 1.986 | 1.984 |  0.006 |
| `surfaces`   | transition | Canvas   | 2.080 | 2.082 | 2.082 | 2.086 | 2.084 | 2.092 | 2.084 |  0.012 |
| `typography` | rest       | painter  | 1.512 | 1.500 | 1.502 | 1.500 | 1.512 | 1.506 | 1.505 |  0.012 |
| `typography` | rest       | Canvas   | 1.560 | 1.560 | 1.560 | 1.564 | 1.566 | 1.558 | 1.561 |  0.008 |
| `typography` | rest       | floor    | 0.690 | 0.690 | 0.690 | 0.690 | 0.690 | 0.680 | 0.688 |  0.010 |
| `typography` | transition | painter  | 1.478 | 1.478 | 1.522 | 1.516 | 1.518 | 1.478 | 1.498 |  0.044 |
| `typography` | transition | Canvas   | 1.596 | 1.604 | 1.598 | 1.606 | 1.604 | 1.600 | 1.601 |  0.010 |
| `layout`     | rest       | painter  | 1.460 | 1.462 | 1.456 | 1.464 | 1.454 | 1.460 | 1.459 |  0.010 |
| `layout`     | rest       | Canvas   | 2.120 | 2.126 | 2.124 | 2.122 | 2.128 | 2.126 | 2.124 |  0.008 |
| `layout`     | rest       | floor    | 0.690 | 0.690 | 0.690 | 0.690 | 0.690 | 0.680 | 0.688 |  0.010 |
| `layout`     | transition | painter  | 1.448 | 1.450 | 1.446 | 1.448 | 1.446 | 1.450 | 1.448 |  0.004 |
| `layout`     | transition | Canvas   | 2.130 | 2.138 | 2.130 | 2.140 | 2.140 | 2.138 | 2.136 |  0.010 |

**Process CPU per refresh period**, in milliseconds. The committed tool divides
by the layer's count, so `scripts/read.py` computes this (issue #1519):

| scene        | state      | renderer |    r1 |    r2 |    r3 |    r4 |    r5 |    r6 |  mean | spread |
| ------------ | ---------- | -------- | ----: | ----: | ----: | ----: | ----: | ----: | ----: | -----: |
| `surfaces`   | rest       | painter  | 7.250 | 7.178 | 7.160 | 7.232 | 7.241 | 7.242 | 7.217 |  0.090 |
| `surfaces`   | rest       | Canvas   | 7.270 | 7.250 | 7.238 | 7.076 | 7.106 | 7.199 | 7.190 |  0.194 |
| `surfaces`   | rest       | floor    | 6.240 | 6.266 | 6.241 | 6.188 | 6.258 | 6.359 | 6.259 |  0.172 |
| `surfaces`   | transition | painter  | 7.849 | 7.757 | 7.880 | 7.868 | 7.938 | 7.925 | 7.870 |  0.181 |
| `surfaces`   | transition | Canvas   | 8.587 | 8.544 | 8.639 | 8.489 | 8.501 | 8.527 | 8.548 |  0.151 |
| `typography` | rest       | painter  | 6.969 | 6.885 | 6.815 | 6.988 | 6.948 | 6.795 | 6.900 |  0.193 |
| `typography` | rest       | Canvas   | 6.910 | 6.914 | 7.090 | 6.942 | 6.803 | 6.910 | 6.928 |  0.288 |
| `typography` | rest       | floor    | 6.203 | 6.136 | 6.058 | 6.155 | 6.085 | 6.153 | 6.132 |  0.145 |
| `typography` | transition | painter  | 7.655 | 7.572 | 7.527 | 7.642 | 7.545 | 7.496 | 7.573 |  0.160 |
| `typography` | transition | Canvas   | 7.955 | 7.832 | 7.994 | 7.923 | 7.944 | 7.959 | 7.935 |  0.163 |
| `layout`     | rest       | painter  | 6.715 | 6.612 | 6.743 | 6.601 | 6.714 | 6.458 | 6.640 |  0.285 |
| `layout`     | rest       | Canvas   | 6.762 | 6.734 | 6.867 | 6.786 | 6.768 | 6.778 | 6.782 |  0.133 |
| `layout`     | rest       | floor    | 6.226 | 6.169 | 6.180 | 6.157 | 6.134 | 6.263 | 6.188 |  0.128 |
| `layout`     | transition | painter  | 7.221 | 7.048 | 7.171 | 7.131 | 7.214 | 7.055 | 7.140 |  0.173 |
| `layout`     | transition | Canvas   | 7.731 | 7.589 | 7.705 | 7.634 | 7.676 | 7.643 | 7.663 |  0.142 |

- **The compositor lost records of the layer in all 30 timed launches.** The
  layer's count is 2 to 991 below composed plus missed on the painter's and the
  Canvas's entries. Composed plus missed is 60.16 to 61.69 for each second of
  the marker window, because the dump is longer than that window ("CPU per
  presented frame (2026-09-06)" below).
- **The `frameReady` cadence** was taken in every round, on at least 126 rows a
  dump. The means of the six rows are 16.74 to 16.82 ms for the painter and
  16.70 to 16.89 for the Canvas.
- **Unread GPU frames**: 4324 of the painter's 43200 counted frames and 6248 of
  the Canvas's. `surfaces` has none with either renderer. On `typography` every
  Canvas round has some, and on `layout` every round of both, so a comparison
  without them exists for `surfaces` alone, where nothing changes. The cause is
  not known.
- **Three launches were refused**, all for the frames or the seconds of an
  entry, and taken again at once: one untimed launch and two of the painter at
  rest in round 2 (`logs/refused/`). With either of those two in its place
  `typography` at rest keeps its CPU verdict.
- **An earlier player was stopped before any timing.** Its patch, one log line
  that reports the draws, made Unity log keyword errors. The logs of the
  unpatched player have no shader, variant, keyword or pipeline error. No
  validation layer was on.
- **The pictures** of the three scenes equal those of the section above in every
  pixel, with both renderers.

**The budget record's test on `surfaces`** passes for the painter in all twelve
windows of 10 s by the layer's histogram, which is the one it names. In one of
them, round 6 in a transition, that histogram had lost records and the display's
reads 1.17 %, so the pass is not established there.

**The compositor missed frames with every renderer.** In the timed launches it
missed more in the later rounds: 34, 60, 35, 52, 78 and 223 by round for the
painter, 17, 56, 19, 77, 141 and 161 for the Canvas, and 25, 15, 13, 51, 42 and
2064 for the floor, which draws nothing and has one launch a round. The windows
of 10 s show no steady growth. The cause is not known.

**A re-check with Wi-Fi off, on 2026-12-26 at 23:05**, used the player of the
section above, at rest, in five launches. One, of the painter, was refused for
its number of frames; the four others are two of the painter and two of the
Canvas. The compositor missed 3 to 8 frames in an entry's 25 s in the four, and
the largest share above 17 ms is 0.60 % in either histogram
(`recheck/panel-rate.txt`). So Wi-Fi activity is not needed for missed frames;
whether it adds to them was not tested.

Not verified: the clocks of the GPU and the CPU, why the missed frames grow, the
share the windows of 10 s would have with a complete layer histogram, Vulkan
validation, and any other phone.

### The six rows against the corrected Canvas (2026-12-28)

    status  taken 2026-12-28 in two sessions, on the same Pixel 5 (Android 14,
            Adreno 620, Vulkan), from one APK built by
            `just unity-demo-android 6000.3.23f1 build` at `cfff3303`, the
            commit of pull request #1521, with no patch; sha256
            `b1fe55456102dd09c425cf3ae2da5549bec9f3d8c2ae8391fea17f120346b522`,
            its hash equal to the installed file before and after the launches.
            Story #1504. 2340x1080, rotated display, thermal status 0 and Wi-Fi
            off at every check. The archive is
            `docs/archive/2026-12-28-canvas-comparison-corrected/`, and each
            path below is relative to it.

The rule, the verdicts and the owner's rulings are in
[`../decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`](../decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md),
"Against the corrected Canvas (2026-12-28)"; this section holds the readings.
`recompute.py` derives the times of the painter and the Canvas from the logs, as
`recompute.txt`; the floor rows are in each session's tables.

`typography` in a transition was read again on 2026-12-29. That reading is in
the same record, in the section after it, and has an archive of its own.

**Six rounds of the six rows** (`retake2-1504/`), timed from 00:17 to 02:19, by
the procedure of the section above: five launches of 25 s per entry and two for
the cadence in a round, even rounds in reverse order. The battery read 24.5 to
25.8 C.

**GPU time**, `gpuFrameTime` in milliseconds:

| scene        | state      | renderer |    r1 |    r2 |    r3 |    r4 |    r5 |    r6 |  mean | spread |
| ------------ | ---------- | -------- | ----: | ----: | ----: | ----: | ----: | ----: | ----: | -----: |
| `surfaces`   | rest       | painter  | 2.024 | 2.038 | 2.034 | 2.110 | 2.030 | 2.034 | 2.045 |  0.086 |
| `surfaces`   | rest       | Canvas   | 1.920 | 1.924 | 1.918 | 1.934 | 1.930 | 1.926 | 1.925 |  0.016 |
| `surfaces`   | rest       | floor    | 0.696 | 0.698 | 0.698 | 0.698 | 0.690 | 0.680 | 0.693 |  0.018 |
| `surfaces`   | transition | painter  | 1.984 | 1.984 | 1.988 | 1.992 | 1.984 | 1.978 | 1.985 |  0.014 |
| `surfaces`   | transition | Canvas   | 1.910 | 1.904 | 1.898 | 2.048 | 1.902 | 1.894 | 1.926 |  0.154 |
| `typography` | rest       | painter  | 1.490 | 1.506 | 1.500 | 1.572 | 1.494 | 1.502 | 1.511 |  0.082 |
| `typography` | rest       | Canvas   | 1.558 | 1.562 | 1.566 | 1.564 | 1.556 | 1.566 | 1.562 |  0.010 |
| `typography` | rest       | floor    | 0.700 | 0.694 | 0.696 | 0.696 | 0.690 | 0.686 | 0.694 |  0.014 |
| `typography` | transition | painter  | 1.520 | 1.514 | 1.478 | 1.518 | 1.514 | 1.514 | 1.510 |  0.042 |
| `typography` | transition | Canvas   | 1.610 | 1.604 | 1.602 | 1.634 | 1.604 | 1.604 | 1.610 |  0.032 |
| `layout`     | rest       | painter  | 1.450 | 1.460 | 1.460 | 1.514 | 1.448 | 1.460 | 1.465 |  0.066 |
| `layout`     | rest       | Canvas   | 2.116 | 2.110 | 2.118 | 2.122 | 2.122 | 2.120 | 2.118 |  0.012 |
| `layout`     | rest       | floor    | 0.690 | 0.692 | 0.698 | 0.696 | 0.690 | 0.682 | 0.691 |  0.016 |
| `layout`     | transition | painter  | 1.440 | 1.440 | 1.448 | 1.448 | 1.438 | 1.442 | 1.443 |  0.010 |
| `layout`     | transition | Canvas   | 2.140 | 2.142 | 2.132 | 2.182 | 2.138 | 2.136 | 2.145 |  0.050 |

**Process CPU per refresh period**, in milliseconds:

| scene        | state      | renderer |    r1 |    r2 |    r3 |    r4 |    r5 |    r6 |  mean | spread |
| ------------ | ---------- | -------- | ----: | ----: | ----: | ----: | ----: | ----: | ----: | -----: |
| `surfaces`   | rest       | painter  | 7.378 | 7.308 | 7.338 | 7.374 | 7.448 | 7.317 | 7.361 |  0.140 |
| `surfaces`   | rest       | Canvas   | 7.261 | 7.184 | 7.223 | 7.224 | 7.175 | 7.188 | 7.209 |  0.086 |
| `surfaces`   | rest       | floor    | 6.290 | 6.339 | 6.207 | 6.220 | 6.332 | 6.430 | 6.303 |  0.223 |
| `surfaces`   | transition | painter  | 7.898 | 7.963 | 7.953 | 7.950 | 7.975 | 8.039 | 7.963 |  0.141 |
| `surfaces`   | transition | Canvas   | 8.492 | 8.519 | 8.562 | 8.602 | 8.508 | 8.448 | 8.522 |  0.153 |
| `typography` | rest       | painter  | 7.030 | 6.841 | 7.006 | 7.336 | 7.023 | 6.955 | 7.031 |  0.495 |
| `typography` | rest       | Canvas   | 7.044 | 6.955 | 7.049 | 6.963 | 6.954 | 6.923 | 6.981 |  0.126 |
| `typography` | rest       | floor    | 6.224 | 6.231 | 6.150 | 6.087 | 6.228 | 6.275 | 6.199 |  0.188 |
| `typography` | transition | painter  | 7.557 | 7.703 | 7.586 | 7.613 | 7.744 | 7.791 | 7.666 |  0.234 |
| `typography` | transition | Canvas   | 7.964 | 8.031 | 8.054 | 8.183 | 8.040 | 7.978 | 8.042 |  0.219 |
| `layout`     | rest       | painter  | 6.845 | 6.706 | 6.814 | 7.079 | 6.792 | 6.756 | 6.832 |  0.372 |
| `layout`     | rest       | Canvas   | 6.904 | 6.814 | 6.893 | 6.855 | 6.833 | 6.777 | 6.846 |  0.127 |
| `layout`     | rest       | floor    | 6.197 | 6.203 | 6.174 | 6.140 | 6.196 | 6.273 | 6.197 |  0.132 |
| `layout`     | transition | painter  | 7.131 | 7.191 | 7.168 | 7.124 | 7.302 | 7.367 | 7.214 |  0.242 |
| `layout`     | transition | Canvas   | 7.748 | 7.681 | 7.789 | 7.896 | 7.751 | 7.692 | 7.759 |  0.215 |

- **Four launches ran while the compositor composed about half of the frames.**
  Three are timed and were kept: `r4-rest-painter`, `r4-transition-canvas` and
  the floor `r6-rest-none`, at 31 to 34 composed frames per second. The fourth,
  the cadence launch `c6-transition-1`, was refused, because one of its dumps
  had no record of the player's layer. The cause of this state is not known.
- **Round 6 was interrupted** by that refusal. The phone had already been
  restored, with the earlier APK installed and one sleep and wake; the measured
  APK was installed again, its hash checked, and the round taken whole about a
  minute and a half later.
- **The painter's CPU mean is higher than on 2026-12-27 on every row**, by 0.074
  to 0.192 ms, with the same painter code. The cause is not known.
- **The shares above 17 ms and the cadence** of each round are in
  `retake2-1504/tables.txt`.

**Twelve rounds of `surfaces` at rest** (`retake3-1504/`), timed from 07:30 to
09:12, with the same APK. A round is three launches: painter and Canvas, the
first of the two alternating, then the floor. No cadence was taken. A launch
composing fewer than 50 frames per second was to be refused; none did, at 58.3
to 60.2 in the 36 launches. The battery read 22.5 to 25.3 C. Milliseconds:

| round | GPU painter | GPU Canvas | CPU painter | CPU Canvas | total painter | total Canvas | total difference |
| ----: | ----------: | ---------: | ----------: | ---------: | ------------: | -----------: | ---------------: |
|     1 |       2.030 |      1.924 |       7.277 |      7.210 |         9.307 |        9.134 |           +0.173 |
|     2 |       2.030 |      1.922 |       7.331 |      7.213 |         9.361 |        9.135 |           +0.226 |
|     3 |       2.022 |      1.920 |       7.380 |      7.135 |         9.402 |        9.055 |           +0.347 |
|     4 |       2.032 |      1.926 |       7.165 |      7.166 |         9.197 |        9.092 |           +0.105 |
|     5 |       2.032 |      1.922 |       7.197 |      7.182 |         9.229 |        9.104 |           +0.125 |
|     6 |       2.032 |      1.924 |       7.272 |      7.219 |         9.304 |        9.143 |           +0.161 |
|     7 |       2.030 |      1.922 |       7.233 |      7.138 |         9.263 |        9.060 |           +0.202 |
|     8 |       2.024 |      1.920 |       7.360 |      7.209 |         9.384 |        9.129 |           +0.255 |
|     9 |       2.034 |      1.924 |       7.253 |      7.135 |         9.287 |        9.059 |           +0.228 |
|    10 |       2.026 |      1.926 |       7.315 |      7.224 |         9.341 |        9.150 |           +0.191 |
|    11 |       2.034 |      1.922 |       7.260 |      7.132 |         9.294 |        9.054 |           +0.240 |
|    12 |       2.030 |      1.916 |       7.271 |      7.212 |         9.301 |        9.128 |           +0.173 |

The floor, which draws nothing, reads 0.690 ms of GPU, 6.285 of CPU and 6.975 in
total, as means of the twelve rounds.

Not verified: the clocks of the GPU and the CPU, and any other phone.

### Memory and load time beside the Canvas (2026-12-30)

    status  taken 2026-12-30 for story #1525 on the same Pixel 5, from one
            release player of `22608be2`, a commit of the story's branch before
            it was squashed; sha256
            `d429743add7d3f86636ae6dd0bdecffd1b249ce44624ee8d958986e45e486f41`,
            its hash equal to the installed file. 2340x1080, rotated display,
            pulse off, Wi-Fi off, thermal status 0 at both starts. The archive is
            `docs/archive/2026-12-30-painter-memory-and-load-time-session/`.

`measure/android/unity-load-memory.sh` starts the player once for each scene and
renderer in a round, with `-load-entry`, and rotates the order of the renderers.
Five rounds are measured; the first launch of each is reported apart in
`session/tables.md`. Cells are the mean of five launches and, in brackets, the
smallest and the largest.

**Time to load a scene**, in milliseconds from the request to the present call
of the loaded frame:

| Scene        | `none`            | Painter              | Canvas               | Painter minus Canvas               |
| ------------ | ----------------- | -------------------- | -------------------- | ---------------------------------- |
| `surfaces`   | 17.6 [11.4, 29.1] | 368.1 [355.1, 375.9] | 415.6 [373.7, 443.7] | -47.5 [-73.1, -7.1], not separable |
| `typography` | 20.2 [10.8, 23.4] | 216.3 [177.1, 233.4] | 325.9 [295.9, 342.9] | -109.6 [-143.2, -66.9]             |
| `layout`     | 21.7 [11.0, 27.1] | 203.2 [199.5, 206.5] | 159.8 [150.5, 171.3] | +43.4 [+33.8, +55.0]               |

**Memory of the process** (`TOTAL PSS`), in MiB, ten seconds after the load:

| Scene        | `none`               | Painter              | Canvas               | Painter minus Canvas |
| ------------ | -------------------- | -------------------- | -------------------- | -------------------- |
| `surfaces`   | 180.1 [179.6, 180.4] | 213.7 [213.3, 214.0] | 230.2 [229.6, 230.9] | -16.5 [-17.6, -15.7] |
| `typography` | 180.2 [179.8, 180.6] | 208.9 [208.5, 209.2] | 217.6 [216.9, 218.7] | -8.8 [-9.8, -7.9]    |
| `layout`     | 180.2 [179.9, 180.7] | 202.4 [202.2, 202.7] | 196.9 [196.1, 197.1] | +5.5 [+5.1, +6.2]    |

**Bytes that each renderer made**, computed from extents, formats and strides,
the same in every launch:

| Scene        | Painter textures | Painter buffers | Canvas textures | Canvas font atlases |
| ------------ | ---------------: | --------------: | --------------: | ------------------: |
| `surfaces`   |        1,582,080 |          14,720 |      13,398,208 |           2,097,152 |
| `typography` |        1,573,888 |          41,840 |          10,476 |           3,145,728 |
| `layout`     |        1,573,888 |          12,480 |           9,684 |                   0 |

**Each renderer minus `none`**, load terms in milliseconds and memory in MiB.
`renderer` is the time to make the renderer's objects, and holds `bake`:

| Scene        | Renderer | Load                 | `renderer`           | `bake`               | `TOTAL PSS`       | `Graphics`        | `Native Heap`  |
| ------------ | -------- | -------------------- | -------------------- | -------------------- | ----------------- | ----------------- | -------------- |
| `surfaces`   | painter  | 350.5 [338.0, 363.5] | 45.5 [41.2, 48.6]    | 0                    | 33.6 [33.1, 33.9] | 5.6 [5.6, 5.6]    | 6.2 [6.0, 6.3] |
| `surfaces`   | Canvas   | 397.9 [361.5, 431.6] | 286.1 [254.2, 306.9] | 151.3 [130.3, 167.0] | 50.1 [49.4, 51.3] | 11.2 [11.2, 11.3] | 5.7 [5.4, 5.8] |
| `typography` | painter  | 196.1 [154.2, 210.0] | 45.6 [32.4, 51.8]    | 0                    | 28.7 [28.0, 29.4] | 5.6 [5.6, 5.6]    | 4.1 [4.0, 4.3] |
| `typography` | Canvas   | 305.8 [273.4, 321.9] | 197.3 [166.1, 211.8] | 42.7 [23.3, 51.8]    | 37.5 [36.4, 38.2] | 6.4 [6.3, 6.5]    | 4.8 [4.6, 5.0] |
| `layout`     | painter  | 181.6 [172.4, 194.1] | 45.6 [42.0, 47.4]    | 0                    | 22.1 [21.5, 22.6] | 4.0 [4.0, 4.0]    | 3.9 [3.5, 4.1] |
| `layout`     | Canvas   | 138.2 [126.8, 160.3] | 102.4 [94.1, 111.5]  | 49.2 [40.4, 53.4]    | 16.7 [15.6, 17.2] | 0.6 [0.6, 0.6]    | 2.8 [2.5, 2.9] |

`GL mtrack` is 192 KiB in every launch: this player runs on Vulkan, whose memory
is in `Gfx dev`, and `Graphics` includes both.

- **The load times of `surfaces` are not separable.** The rule set before the
  session is that a mean smaller than its range is not separable, and 47.5 is
  smaller than 66.0. The painter was the faster in each of the five rounds.
  Every other painter minus Canvas difference above passes the rule.
- **`layout` has no text, and the painter makes the same textures for it as for
  `typography`.** The Canvas makes no font atlas there.
- **Most of the painter's load is in no timed part.** Over `none`, 283 of 350 ms
  in `surfaces`, 135 of 196 in `typography` and 123 of 182 in `layout` are in
  `rest`: the work of the frame that no timer covers, before and after the first
  draw call, with the creation of GPU programs by the driver. No reading
  separates them.
- **The time to the display agrees.** From four refresh periods after the
  request, SurfaceFlinger showed no new frame until the present call, and the
  loaded frame came 24 to 35 ms after that call as the mean of each scene of the
  painter and the Canvas.
- **One launch was refused and taken again**: the player started before the
  display had turned, and read 1080x2340.

What the values do not say: a difference from `none` can be up to about 28 ms
too low, because a load of nothing waits behind the frames already queued. That
does not affect painter minus Canvas. Both renderers' memory includes the
dashscene runtime and scene, which `none` never makes. The first launches follow
a new install, but the app's older Vulkan pipeline cache stayed, so they are not
launches with every cache empty. Three small scenes, one phone, one extent.

### The thread-time line, and the URP floor (2026-09-05)

Story #1443, and D3 of
[`../decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`](../decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md).
The two instruments this project already had both bracket code it executes, so
neither sees the culling callback, the render thread or a Canvas rebuild.
`Runtime/Engine/DashsceneThreadCost.cs` reads Unity's own `ProfilerRecorder`
counters instead, which are closed over the whole frame, and reports them per
240 drawn frames in the same shape as the frame-cost line.

**The headline is the ratio.** On `scene surfaces` the frame-cost line reports a
`draw` mean of **0.20-0.22 ms** and the thread-time line reports a main-thread
mean of **32.76-32.83 ms** over the same run — so the term this project can
bracket is **under one per cent** of the frame the engine actually spends. 0.22
over 32.76 is 0.67 %. Every range below is derived from the rows of
`driftsys/dashscene-v021-lanes/probe-1443/unity-frame-cost/`, taken on the Pixel
5 (Adreno 620, Vulkan 1.1.0, rung `RawBuffer`) at 1080x2340, three sweeps of 20
s per entry, host clock `20260905T215509Z`, from the branch of PR #1456. The
sweep script stamps its own `git rev-parse` into the captures on the shelf —
`3064311` there — and that commit does not survive the branch's squash. The
commits after it change this record, the fixtures, the harness test and
`frame-table.py`, which reads the captures rather than producing them; none of
them changes code the player runs.

    entry                       mean         p50          p95          max          cpu %   n
    scene surfaces              32.76-32.83  33.38-33.42  34.16-34.67  47.65-50.90  25-27    6
    scene typography            16.68-16.76  16.68-16.72  17.35-17.68  18.54-29.28  44-57   12
    scene layout                16.68-16.69  16.68-16.72  17.17-17.47  18.51-23.94  47-49   12
    paint: fills, strokes, …    16.68-16.69  16.67-16.71  17.39-17.53  18.93-22.64  45-49   12
    layout: a variant set, …    16.68-16.69  16.66-16.71  17.35-17.63  18.25-20.84  46-49   12
    layout: the variant shelf   16.68-16.69  16.66-16.72  17.30-17.61  18.34-22.69  47-49   12

All four statistics are the main-thread term, in milliseconds. Until the owner
withdrew it on 2026-12-24, D1 stated an at-rest test against the floor's own p95
and asked the reading to state all four for both renderers, which is why the
instrument reports the same four `FrameCostSample` does rather than a mean and a
p95.

**The main-thread term is wall time, and reading it as CPU cost inverts the
answer.** `surfaces` is the slowest row at 32.8 ms and the _idlest_ at 25-27 %
of one core; the five 16.7 ms rows sit at 44-57 %. The 32.8 ms is mostly the
main thread waiting, which agrees with what this record already establishes one
section above — `surfaces` is GPU fill-bound through the overlay class's
per-pixel shader. The CPU column beside it is what separates spent time from
waited time, which is why D3 pairs the two instruments rather than publishing
either alone.

**16.7 ms is one 60 Hz frame**, so five of the six entries are paced rather than
work-bound: their main-thread cost is bounded above by a frame and is not
measured by this reading. Only `surfaces` exceeds the budget.

**Two independent instruments agree on `surfaces`.**
`dumpsys SurfaceFlinger --timestats` over a 10 s window on the same build
reports `averageFPS = 33.130` across 326 frames with none dropped, and a
present-to-present histogram of 272 intervals at 33 ms against 54 at 16 ms —
against the player's own main-thread mean of 32.8 ms. The dumps are under
`driftsys/dashscene-v021-lanes/probe-1443/gpu-thread-cost/`.

#### Which of the five counters a player carries

**A `ProfilerRecorder` over a counter Unity has not registered is not an
error**: it stays invalid and reports `LastValue` 0 for ever. The instrument
therefore reports an em dash for a term it could not record, never a zero — a
zero Canvas rebuild reads as a Canvas that rebuilds nothing, which is the
finding D3 exists to be able to make. What each player carried, measured rather
than assumed:

    player                                        Main   Render   Canvas.Send   Canvas.Build   GC Alloc
    unity/render-gate, 6000.3.23f1, macOS/Metal    yes     no          no           yes          yes
    demo player on the Pixel 5, BuildOptions.None  yes     no          no            no           no
    demo player on the Pixel 5, Development        yes     no          no            no          yes

The third row is story #1447's, measured 2026-09-06. It is the row that refutes
the sufficiency claim below: that player is neither `-batchmode` nor
`BuildOptions.None`, and `Render Thread` is still a no.

**The instrument must not allocate, and the gate measured that it stopped.**
`GC Allocated In Frame` is recordable in the render gate, so that player's own
line reports what a frame allocates. It reads **832 B/frame** on the shelf's
`render-gate-report.txt`, after the accumulator stopped composing its sampling
key as `entry + "@" + width + "x" + height` once per push; the run before that
change read 1024, and that run's report was overwritten rather than kept. The
192-byte difference is the instrument's own allocation, and it does not rest on
the missing report: `unity/ffi-check` measures the same key directly with
`GC.GetAllocatedBytesForCurrentThread` — 192 B per push for the gate's own key
and 200 for the device's longer entry name. It mattered because D3 states the
zero-allocation rule over `GC.GetAllocatedBytesForCurrentThread` around the
host's `Update` **in this gate**, which is story #1445's measurement — an
instrument that allocated would have been measuring itself. `unity/ffi-check`
pins it directly now.

The render-gate player is `-batchmode`, so it has no render thread, and it
constructs no Canvas, so `Canvas.SendWillRenderCanvases` never registers.
Building it with `BuildOptions.Development` is what made `GC Allocated In Frame`
recordable; constructing the instrument after several frames had rendered
changed nothing, so the two it lacks are absent rather than late. The Android
player at `BuildOptions.None` records only `Main Thread`; the same player built
`BuildOptions.Development` adds `GC Allocated In Frame` and nothing else, which
is the third row of the table above.

**Two of the five are confirmed by neither player, and D3 asks for all five.**
`Main Thread`, `Canvas.BuildBatch` and `GC Allocated In Frame` are confirmed on
an editor by `just unity-render`, whose report carries the line; `Main Thread`
again on the device by the table above, and `GC Allocated In Frame` on the
device too since story #1447's development player read it. `Render Thread` and
`Canvas.SendWillRenderCanvases` are not, and neither host here can confirm them:

- `Canvas.SendWillRenderCanvases` was stated here as needing a player that draws
  a Canvas. **A player that draws one still logged the counter as one it cannot
  record** (2026-12-23), with `Canvas.BuildBatch` beside it: the
  `BuildOptions.None` player under `-renderer canvas`. `DashsceneCanvasBaseline`
  creates the recorders before it creates any Canvas, and that line is logged at
  launch. The invalid state lasted after the Canvas drew: `DashsceneThreadCost`
  asks each marker's `Valid` again on every drawn frame, and the `canvas ms`
  column is a dash in all 48 windows of the transition runs of `r1` to `r3`
  under `-renderer canvas`. The column needs both markers, so the dashes show
  that at least one of the two stayed invalid, not that both did. A recorder
  started after a Canvas draws was not tried, and neither was a
  `BuildOptions.Development` player that draws one on the device;
- `Render Thread` was stated here as needing a player that is not `-batchmode`
  **and** is not built with `BuildOptions.None`, on the grounds that the demo
  player was the first and the render gate the second and neither was both.
  **That condition is not sufficient, measured on 2026-09-06** (story #1447):
  the Android demo player built with `BuildOptions.Development` is neither
  `-batchmode` nor `BuildOptions.None`, and the counter still does not register.
  The player reports it rather than leaving it to be inferred —
  `[showcase] thread cost counters this player cannot record: Render Thread, Canvas.SendWillRenderCanvases`.
  What does register on that build and did not before is
  `GC Allocated In Frame`. Issue #1458 carries what is left.

Neither is confirmed. `Render Thread` is now known to be absent on every player
**measured here** rather than merely unobserved on them — which is the three
rows above. It is not a statement about every player this repository can build:
the switch story #1447 added is target-agnostic, so a macOS development demo
player is buildable and was never read, and Metal is not the backend any row
above was taken on. Issue #1458 carries that as an open case.

**The Android reading above was deliberately NOT taken on a development
player.** Every other Unity figure in this record was taken on a
`BuildOptions.None` build, and a development player is a different build — its
rows would not be one series with theirs. The cost is the four em-dash columns
above. A reading that needs the Canvas or allocation terms on this device is a
development build and a new series, and must say so. Story #1447's rows, under
the presented-rate section's "The per-command term" sub-heading, are that new
series, and the difference is measured rather than asserted: that table's
`surfaces` rows sit above the 32.76-32.83 ms at 25-27 % of one core recorded
here.

#### The URP floor

`DemoBuild.CreatePipeline` and `RenderGateBuild.CreatePipeline` now set HDR,
MSAA, the camera depth texture, the camera opaque texture and post-processing
explicitly, and each build logs the defaults it replaced before doing so. On
6000.3.23f1 that line reads:

    [render-gate-build] URP defaults before the floor: supportsHDR True,
    msaa 1, depthTexture False, opaqueTexture False, postProcessData null

**So the change is HDR off, and four pins.** Four of the five were already at
the floor on this editor version; setting them explicitly is what stops a later
version's default from moving the reading without saying so. `just unity-render`
reads all five back off `GraphicsSettings.currentRenderPipeline` in the built
player and fails on a mismatch, so the source scan in
`unity/package-gate/tests/thread_cost_instrument.rs` and the built asset are
both held.

**The before-and-after of the one field that moves is already in this record.**
The 2026-09-04 re-read compared the same source with `supportsHDR` on and off on
this device: `surfaces` 32.0-32.6 fps on, 33.2 off. Today's reading is taken
with the floor in force and the compositor reports 33.13 fps on `surfaces` —
which reproduces that HDR-off figure to within 0.1 fps, across two days and one
commit range (`5b279f6` on 2026-09-03, this story's build on 2026-09-05). That
is corroboration across two builds, not across time. No separate "before" APK
was built for this story: the field's effect was already measured on this
device, and the other four fields were measured to be at their defaults by the
line quoted above.

#### The capture apparatus

`measure/android/unity-frame-cost.sh` no longer reshapes the player's lines with
a `sed` of its own. `frame-table.py` is the one parser for every instrument line
this apparatus reads, and the sweep script hands it the captures and gets
`unity-frames.md` and `unity-threads.md` back — and, since issue #1457 below,
`unity-cpu.md`, and since story #1451 `unity-gpu.md`, for a player launched
under `-renderer` without `-no-gpu-time`. Three consequences worth naming:

- the captures are now `adb logcat -v epoch`, which is the only format that
  parser reads. Captures taken before this story are in logcat's default
  `threadtime` format and are not re-readable by it; `record-check.py` reads
  those directly and is unaffected;
- `ds_cpu_sampler_start` runs for the Unity capture, which is why the table
  above has a CPU column at all. `frame-capture.sh` started it for the lean host
  and nothing started it for this one;
- the dwell is 20 s rather than 14, because the thread-time line needs 300 drawn
  frames — 60 warm-up discarded at every entry change plus a 240-frame window —
  where the frame-cost line needs 240.

Since story #1451, `DS_DISPLAY` chooses how the sweep reaches landscape, and
every table's `display` line names the choice. The default, `wm-size`, is what
the script did before the choice existed. `rotate` clears any override once,
before the first sweep, and sets auto-rotate off and `user_rotation 1` before
each launch. It refuses a sweep whose reported extent is not landscape, and one
that reports no extent, such as a run at rest with `-no-gpu-time`, which logs
none of the lines the script reads the extent from. `wm-size` refuses neither.
Before it sets the rotation, `rotate` waits two seconds after stopping the
player: the launcher's reset of `user_rotation` to 0 comes after the stop
returns, and overwrote a value set at once, so sweep B drew in portrait in all
three two-sweep runs taken without the wait on 2026-12-23. The setting did turn
the player when it was set before the launch, where the lifecycle section below
records it moving nothing on 2026-08-29. The `rotate` and `wm-size` setups do
not give one GPU time at one reported extent: the measured difference, and the
ruling that the GPU comparison is taken rotated, are in D1 of
[`../decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`](../decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md).

Since story #1451, `unity/demo/DemoBuild.cs` builds every Unity demo player for
Android with frame timing statistics enabled
(`PlayerSettings.enableFrameTimingStats`). That player's rows in this file dated
before 2026-12-23 were taken without the setting. Unity documents that
`FrameTimingManager` is always active in a development player, so it was active
for story #1447's rows, which are the `BuildOptions.Development` ones, and not
for the others, which are `BuildOptions.None`.

`measure/android/unity-frame-table-test.sh` holds the parser to a committed
capture cut out of this run, and `just harness-tests` runs it. It found a defect
on its first run: the first sample of a process took its interval from the
earliest CPU reading without checking that reading came first, so a sampler
started after that sample printed a **negative** wall time.

### CPU per presented frame (2026-09-06)

Issue #1457, closing the gap D1 names in
[`../decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`](../decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md):
before it, no instrument reported process CPU per presented frame. **D1 divides
by another count since 2026-12-27**, which this table does not compute yet
(issue #1519). The CPU sampler's `utime + stime` divided by the **compositor's**
frame count over the same window is now `unity-cpu.md`, which
`unity-frame-cost.sh` writes beside `unity-frames.md` and `unity-threads.md`. A
run held at rest with `-pulse 0` closes neither of those two lines, so it writes
only `unity-cpu.md` and, without `-no-gpu-time`, `unity-gpu.md`; with that flag,
`DS_DISPLAY=rotate` refuses it. "The same window" is approximate in two ways.
The CPU figure is taken over the sampler's readings at or before the window's
start and at or before its end (`cpu_over`), not over the window's own seconds,
and `cpu ms per presented frame` is that percentage times `window s`. On 16 of
the 17 rows below that have a CPU figure, the pair's span is within 2.5 % of the
window's seconds. C5 is the exception: its last sampler reading is 3.1 s before
its end marker, so its CPU figure is over a 20.2 s pair inside a 23.1 s window.
The compositor window runs from a `-clear` to a `-dump`, and is longer than the
marker window by about three `adb shell` round trips: it opens before
`keyevent 93` and the start marker, so its first frames still show the previous
entry, and it closes at the `-dump` after the end marker. That difference is not
measured. This is the instrument. The comparisons D1 asks for are in "The Unity
painter beside a faithful Canvas", "The six rows after step 2b" and "The six
rows against the corrected Canvas" above.

**The window covers the entry's dwell**, one compositor clear-and-dump per entry
per sweep rather than one per sweep, and is longer than the dwell by the round
trips above — a sweep-wide window would give one figure per sweep and not per
row. Taken on the Pixel 5 (Adreno 620, Vulkan 1.1.0, rung `RawBuffer`) at
1080x2340, three sweeps of 20 s per entry, host clock `20260906T135313Z`, from
the branch of PR #1481. The sweep script stamps its own `git rev-parse` into the
captures on the shelf — `c2a82f3` there — and that commit does not survive the
branch's squash. The script the table was taken with is not the script as built.
Later commits changed the CPU sampler's budget from `(total * dwell) + 6`
seconds to `(total * (dwell + 6)) + 6`, and moved each entry's start marker to
after `keyevent 93`. The captures' markers already carry `pid=`, which the
script at `c2a82f3` does not write, so the run used uncommitted edits that
`git rev-parse` does not record, and which of the later edits it already had is
not recorded either. None of these changes code the player runs, but the budget
and the marker position change what the script measures, and the table has not
been taken again with the script as built. Dumps are under
`driftsys/dashscene-v021-lanes/probe-1457/`, outside this repository.

    sweep entry extent      window s presented dropped cpu%  cpu ms/frame drawn(player)
    A     1     1080x2340   20.1     611       0       25    8.11         240
    A     2     1080x2340   20.0     1137      0       49    8.68         480
    A     3     1080x2340   20.1     1207      0       44    7.34         240
    A     4     —           20.1     1208      0       44    7.29         0
    A     5     —           20.1     1147      0       44    7.62         0
    A     6     —           20.1     1170      0       43    7.44         0
    B     1     1080x2340   20.1     614       0       25    8.06         240
    B     2     1080x2340   20.1     1205      0       49    8.17         480
    B     3     1080x2340   20.1     1207      0       43    7.21         240
    B     4     —           20.0     1206      0       43    7.19         0
    B     5     —           20.0     1206      0       43    7.10         0
    B     6     —           20.0     1141      0       43    7.54         0
    C     1     1080x2340   20.1     615       0       25    8.08         240
    C     2     1080x2340   20.1     1204      0       49    8.18         480
    C     3     1080x2340   20.1     1076      0       44    8.13         240
    C     4     —           20.1     1206      0       44    7.25         0
    C     5     —           23.1     1391      0       43    7.16         0
    C     6     —           20.0     1206      0       —     —            0

Zero dropped frames on every row, and no dump was reported Unreadable. Entry 1's
rate is consistent at 30.4-30.6 Hz across all three sweeps — half of 60 Hz,
matching `surfaces`'s already-documented fill-bound pacing above — and every
other entry sits at 53.5-60.3 Hz. No row is anywhere near double either rate,
which is what says `-clear` bounded each window rather than accumulating across
entries.

**C5 ran three seconds long, and C6's CPU cell reads `—` rather than a number.**
Some `adb shell` round trip inside entry 5's loop body was slow enough to push
that window to 23.1 s instead of the usual ~20.1 — the `presented frames` count
(1391) scales with it rather than doubling, so `-clear` still bounded the window
correctly; it was only slow. What that delay cost is entry 6: the CPU sampler's
own budget (`(total * dwell) + 6` seconds in the script this run used) was sized
off the NOMINAL dwell, so the sampler stopped about 3.1 s before C5's end
marker, and left no sampler reading inside C6's window to bracket a percentage
from. C5's own CPU figure is therefore over a 20.2 s pair that ends 3.1 s before
its 23.1 s window does. `cpu_over` reports that honestly as `—` rather than one
extrapolated past the sampler's actual coverage — the same guard the fixture's
own entry 3 pins, reached here for the first time by a real device rather than
by a constructed case.

**Entries 4 through 6 are the gap D1 names, on this device.** Their
`drawn frames (player)` column reads 0 — no `unity-frames.md` sample closed
inside that window — while the compositor's own count for the same window is
1141-1391. The player draws a frame only when the runtime's tick advanced or a
redraw is pending (`SettleLoop.ShouldDraw`, called in `DashsceneShowcase.cs`
before the draw), so once one of these entries settles the player stops drawing,
no 240-frame sample closes, and the compositor still presents at about 60 Hz.
The player's own drawn-frame report and the compositor's presented count diverge
here — the reason D1 takes its divisor from the compositor and not from the
player.

`drawn frames (player)` is not a count of frames drawn inside the window. It
sums the frame-cost samples whose report falls inside the window, each with all
of its frames, so a 240-frame sample that closes in the window counts 240 even
when most of those frames were drawn before the window opened.

## Unity's Android lifecycle over the lease (2026-08-29)

    status  taken 2026-08-29 on the Pixel 5 by
            `measure/android/unity-lifecycle.sh`. Issue #1346.

**A Unity host does not meet D4's three cases the way D4 describes them.**
`docs/decisions/host-integration-in-three-layers.md` D4 names rotation,
backgrounding and split-screen as the cases where getting the surface handshake
wrong is a use-after-free rather than a visual defect. That is written for a
platform host, which hands dashscene a surface. A Unity host calls **none** of
`ds_runtime_attach_surface`, `ds_runtime_detach_surface`, `ds_runtime_resize` or
`ds_runtime_draw` — the package's own `Runtime/Native.cs` says so in terms —
because it occupies layer 0 in its host-draws form: the runtime hands the
committed tables over under a lease and Unity draws them. So what these cases
exercise is the lease and the painter's GPU resources across an event Unity
owns.

**The outcomes are asymmetric, which is why the verdict has five of them.**
`docs/decisions/the-frame-crosses-under-a-lease.md`: nothing can commit while a
lease is outstanding, so an event that stops a frame loop between an acquire and
its release is a **hang** and not a crash. A run that could only report a crash
would report the hang as a pass. `ds_lifecycle_outcome` in
`measure/android/lib.sh` is that decision and `attach-outcome-test.sh` exercises
the outcomes a healthy device cannot produce.

    case                        outcome
    rotation to landscape       survived — 2340x1080 after
    rotation back to portrait   survived — 1080x2340 after
    backgrounded and resumed    survived
    split-screen cold launch    NOT EXERCISED — windowing mode fullscreen,
                                the drawable never changed

**A frame-cost line after the event is the evidence.** The showcase reports one
per 240 drawn frames, so a line after an event says 240 frames were drawn after
it. In the showcase the lease is acquired and released inside one `Update`, so
the hang the lease record describes is not reachable in this sample — that is a
property of this host and not a guarantee about the seam.

**Two levers did not rotate this player, and one of them looked as though it
had.** `settings put system user_rotation 1` — the lever `frame-capture.sh` uses
for the Kotlin harness — moved nothing, and neither did
`wm user-rotation lock 1`: `mUserRotationMode` read `USER_ROTATION_FREE` and
`mRotation=0` after both. A Unity build allowing all four orientations carries a
sensor-following `screenOrientation` in its own manifest, so the display
rotation follows the accelerometer and a handset on a desk stays portrait. **The
first run of this apparatus reported all three rotation cases as `survived`
against a player that never rotated**, which is why the verdict now takes the
drawable the player itself reports and answers `NOT EXERCISED` when it did not
change. That run is
`docs/archive/2026-08-29-v021-unity-device-measurements/unity-lifecycle-default-api/`,
kept so this paragraph can be checked rather than believed: both its rotation
rows report the portrait extent the player started at. The showcase binds the up
arrow to `Screen.orientation`, which is `setRequestedOrientation` on the
activity and so an ordinary configuration change — the surface is destroyed and
recreated and the drawable changes. What that does not reproduce is the sensor
path into the change.

**Split-screen was not exercised on this device.** `am start --windowingMode 6`
after a force-stop left the activity at `mWindowingMode=fullscreen` with the
drawable unchanged; a hand-run of `am start -W ... --windowingMode 6` did reach
`mWindowingMode=multi-window` and still held `mBounds` at the full display,
because nothing else was sharing the screen. So the mode changed and the surface
was never resized, and the resize is the half of the case that matters. Issue
**#1381** carries what a route from adb alone on a handset would need.
`just android-splitscreen` uses the same command against the Kotlin harness and
its `verdict.sh` records that the cold launch "resizes the harness window
itself" — which is an emulator reading. That difference between the emulator and
this handset is not settled here.

**The thread `OnPerformCulling` runs on is still not read on Android.** Story
#1125 measured it as Unity's main thread under macOS and Metal, and
`docs/design/unity-csharp-host.md` carries why this work did not take the
Android reading: the only place the callback's own thread can be observed is
inside `Runtime/Engine/BrgPainter.cs`.

## The measurement apparatus, and the procedure at the device

    status  as-built at story #1229 (v0.21, epic #1107). The apparatus is built
            and verified on an emulator; **no measurement in this section is a
            device measurement**, and every one of #885, #960, #969, #842 and
            #1128 stays open until a device has run it.

**One command.** `just android-measure` runs everything below in an order that
requires no decision, and writes one directory a reader who was not there can
follow:

    target/android-measure/<device timestamp>/
      README.md            what this is, which issue each file belongs to, and
                           whether it is an emulator result
      environment.md       the device, its properties, its core count
                           (present and online), the commit, and BOTH
                           clocks — the device's, which every timestamp in the
                           bundle uses, and the host's, as provenance only
      adapter-report.txt   the D3a probe — #885's measurement in full
      layer-cost.txt       the render-target sweep — Q-6, #1128
      frames.md            one row per 240 drawn frames, with the extent it
                           was drawn at and CPU beside it
      frames-<scene>.log   the raw logcat each row is derived from
      unreadable-<scene>.log  a capture that stopped watching. That scene is
                           absent from frames.md rather than reported
      gpu-launch.log       the GPU pass's own launch capture. No table is
                           derived from it; it says whether a frame was drawn
                           before that pass started
      attach.md            cold launch to first frame, release against debug
      sf-timestats.txt     the compositor's own frame statistics over a window
      sf-latency.txt       superseded on Android 15 — see below
      gfxinfo.txt          HWUI's view of the same process — see the caveat
      perfetto-*.md/pbtx   the trace configuration and the command that uses it

**Start the emulator with `-gpu host`, and check the adapter before anything
else.** The bundle runs the adapter probe first for exactly that reason: on the
images this has been measured against — the API 35 `medium_tablet` one, not the
automotive one, which gives the painter a SwiftShader device in default mode —
under the default GPU mode the painter obtains no device, every frame is black,
and the cost of discovering that from a frame capture is minutes rather than
seconds (issue #1158). The section above records what each mode reports.

### The five parts, and what each can and cannot say

**The adapter probe (#885)** is unchanged and is described below. It is the
first step because its verdict decides whether anything after it is a
measurement or an absence.

**The frame capture (#842)** launches the showcase host once per scene and reads
the lines `demo-android/src/timing.rs` has printed since 2026-08-09 and which
nothing read until now. One launch per scene is not a choice: `ShowcaseFrames`
takes its scene once, from the intent's `--es scene` extra, and nothing switches
it at run time. The capture asserts that the scene which drew is the scene that
was asked for, because `select` falls back to the first scene for an unknown
name rather than failing the launch — so a stale scene list would otherwise
produce three rows that all secretly measure `surfaces`.

Three properties of that table are easy to misread, and it states all three in
its own header:

- **`fps if unpaced` is not the frame rate.** The loop is paced by vsync;
  `Sample::fps_if_unpaced` is the rate the measured work alone would allow,
  which is what says how much headroom there is.
- **A sample of 240 drawn frames is not 240 vsyncs**, and on the showcase it is
  far more. The pulse advances every 2.5 s and the loop skips every frame that
  would draw nothing, so `advanced()` is false for most vsyncs — measured on
  2026-08-17, one sample spanned between 10 s and 57 s of wall time. The
  `wall s` column is what exposes it.
- **The first sample of a scene carries pipeline warm-up.** Measured, a first
  sample reported `max 349 ms` against a `p50` of 19 ms. Rows are numbered and
  never averaged, so the reader drops what they judge to be warm-up rather than
  having it folded in.

**CPU (#842's other half)** is `utime + stime` from `/proc/<pid>/stat`, over the
interval **each sample covers** rather than over the session. The alignment is
what makes the column mean anything: `Timing` clears its buffers on every
report, so consecutive sample lines partition the drawn frames exactly. The
sampler writes its readings **into logcat**, through the device's own `log`
command, so both line kinds carry one clock and one ordering — the alternative
needs the device epoch mapped onto the host's, and `date +%s` on the device is
whole seconds, a ±1 s error on an interval of a few seconds.

**GPU, vendor-neutral.** `dumpsys SurfaceFlinger --timestats` is the source that
describes this painter's frames, because the painter's output _is_ a composited
layer: total frames, missed frames, a present-to-present histogram, a
frame-duration histogram, and per-layer jank payloads. It is enabled,
**cleared**, collected over a window the script names, and then dumped. The
clear is what bounds the window and it is not optional: `-enable` on an
already-enabled SurfaceFlinger resets nothing, and a dump taken without it
reported a `statsStart`/`statsEnd` 161 s apart for a 12 s collection — an
unbounded interval that looks exactly like a bounded one. `statsStart` and
`statsEnd` are in the bundle, so the window can be checked rather than assumed.

**Two other sources are captured and neither is the painter's frames.** Both are
stated here rather than left to be discovered at the device:

- `dumpsys SurfaceFlinger --latency` **returns nothing on Android 15.** Measured
  on 2026-08-17 against all four layers this process has — the
  `SurfaceView[...]` container, its `(BLAST)` child that actually receives the
  buffers, a background layer and an input sink — it gives the refresh period
  and zero frame rows. The timeline sources superseded it. It is still captured,
  because the API floor is 33 and it does work on older releases, and because a
  recorded empty result is what stops the next person trying it.
- `dumpsys gfxinfo <pkg> framestats` reports HWUI's rendering of the **View
  hierarchy**, and this host's hierarchy is one `SurfaceView` that draws nothing
  after layout — the painter draws into that surface directly through wgpu, so
  its frames never enter that pipeline. On the same run it reported
  `Total frames rendered: 2` while the compositor counted 192 frames of the same
  process over 12 s. That contrast is why it is captured at all.

Vendor counters are **deliberately absent** from the committed Perfetto
configuration. The counter ids differ between Adreno, Mali and PowerVR, and the
adapter is unknown until the probe reports it on first contact; a guessed id
yields a silently empty track, which is worse than a configuration that does not
claim to hold counters. `adb shell perfetto --query` on the device names what it
actually offers.

**That query was run, and it closed the route rather than opening it** — see
"What the GPU costs" above, which supersedes this paragraph for the Pixel 5 and
records what replaced it. The paragraph stands only for an adapter whose vendor
does register the producer.

**The attach procedure (#960)** times a cold launch to its first drawn frame,
per profile, **with a timeout** — so "no completion observed within N seconds"
is a recorded outcome rather than a developer waiting. Two intervals are
reported from `machine.rs`'s own markers: `attaching` to `attached` is the
acquisition, which is what #960 says is unmeasured, and `attaching` to
`first frame` adds the first tick and draw. `am start -W`'s `TotalTime` is
recorded beside them and is a different quantity: a window can be displayed with
nothing drawn in it, which is exactly what issue #1158 produces.

Four outcomes are distinguished and not two, on the reading issue #1080
established: `attached` is a finished acquisition; `attach failed:` or
`could not rebuild the surface:` is one that finished and failed; `attaching`
with none of those after it is the wedge; and no `attaching` at all means the
loop never started. Reading "no `attached`" as a wedge on its own calls every
failed attach one.

**The capture streams into a host file opened before the launch, and that is new
at 2026-08-23.** It dumped the whole device ring with `logcat -d` once per poll
instead, which loses exactly the markers it reads for: the ring is bounded and
the wait is not. On the automotive emulator, whose audio stack writes about 650
lines a minute, a 90 s debug wait ended holding a capture that began **34 s
after the launch** — the `attaching` line had aged out of the ring, and the run
reported `never attached — no acquisition was attempted` for an acquisition that
was in flight at that moment, with `surfaceDestroyed has been waiting 34 s` in
the same capture. That is the one wrong answer this procedure must not give:
those two outcomes are the pair it exists to tell apart, and a lost marker turns
the wedge into "the loop never started".

**All three capture paths under `measure/android/` use that shape**, through
`ds_logcat_follow`, `ds_logcat_alive` and `ds_logcat_stop` in `lib.sh`.
`frame-capture.sh` and `run.sh` kept the old one until the same argument was
applied to them unchanged (issue #1304), and the mechanism moved into `lib.sh`
in that pass rather than being hand-rolled a third time. **Neither of those two
has been re-run on a device since**, so what is established of them is the shape
and the stub tests below — and of `run.sh`, only the shape: nothing drives it,
which is issue #1339.

**That scope is `measure/android/` and not the repository.**
`just android-splitscreen` still reads `adb logcat -d` after its own poll, at
four sites, and it is the recipe that decides #874's surface-destroy verdict —
so a lost marker there produces a wrong pass or fail rather than a degraded
number. It is the remaining member of the class, blocked on the same device
clause as #1304, and it is issue #1338.

**What each script does with an unreadable capture differs, because their
verdicts do.** `attach-timing.sh` records `CAPTURE UNREADABLE` for that profile
and still writes the table for the other. `frame-capture.sh` drops that scene
from the table — moving its capture to `unreadable-<scene>.log`, out of the glob
`frame-table.py` is handed — and goes on to the next scene, so a transport that
blips during the third of three scenes does not discard the two already
captured. `run.sh` warns and continues, because every step there is guarded so
the bundle index still gets written.

**The wiring between the two decisions is driven by a test rather than only by a
device.** `attach-outcome-test.sh` calls `ds_attach_outcome` and
`ds_capture_state` with synthetic arguments, which leaves the `case` that maps a
capture state onto a verdict, the follower's trap and the suppression of the
interval columns reachable only at a device — the one place this apparatus is
meant to be already proven. `attach-timing-test.sh` and `frame-capture-test.sh`
run their script against a stub `adb`, over the outcomes a working device cannot
produce. Each file's own header states what it covers and, more usefully, which
mutation each case is there to catch; the case counts are deliberately not
repeated here, because a census in a document is a second copy that drifts. Both
are inside `just harness-tests`, and so inside `check` and `build`.

**What a stub can and cannot discriminate is worth stating, because the first
version of `frame-capture-test.sh` discriminated almost none of it and a second
version still missed half.** It now distinguishes a follower opened before each
scene's launch from one opened after — the defect issue #1304 is about, and
counted per scene, because a single "something launched" marker makes every
scene after the first look late; a follower carrying `-T 1` from one without it;
a capture that left the `frames-*.log` glob from one that merely held no rows,
which needs the degraded scene's capture to hold samples; a poll that stops on a
dead follower, which only a clock can see; and a count from a flag, in both the
samples and the scenes.

**None of the three unreadable states exits from that `case`**, and an earlier
sentence here said each refusal had "its own exit". They warn, the scene is
degraded, and the run's exit comes from the closing guard — which is why the
single-scene cases assert that guard's text as well as the arm's. The degrade
path has one exit of its own, for a move it cannot make.

What no stub reaches is **the ring itself**: a stub `adb` has no bounded buffer,
so these tests hold the verdict wiring, the follower's lifetime and its
ordering, not the property that a stream keeps markers a dump would lose. That
is a device question, and it is what issue #1304 owed. **Both runs were taken on
2026-08-29 and are archived at `docs/archive/2026-08-29-v021-device-phase2/`.**
`frame-capture.sh` reproduced `paint` at 0.01-0.10 ms across three scenes with
the same glyph counts. What `run.sh`'s half establishes is narrower and the
archive README says so: the streamed path runs end to end and identifies the
same layer, not that a marker survived a ring a dump would have lost — the
figures that matched are a fixed-size latency ring and a SurfaceView frame
count, neither of which could have come out differently.

**Some behaviour in the converted scripts is reached by no test, and the honest
form of that is a rule rather than a count.** Anything whose effect is invisible
in the output is not pinned — the post-stop re-read of the sample count, the
parent-side truncation in `ds_logcat_follow`, the `am force-stop` on the degrade
path — and neither is the `*)` unrecognised-capture-state arm, which no stub can
reach because only `ds_capture_state` decides that value. **No closed count is
kept here**: three review rounds each found the previous count already stale,
which is what a census in a document does. `run.sh` is the larger case and has
its own issue, #1339.

**A device that goes away mid-wait is checked for, and it is a different failure
from a slow one.** On a host under memory pressure this emulator has stopped
answering in three different ways, only one of which can be identified while it
is happening; they are set out below rather than here. In all of them the
follower stops appending and the poll runs out its timeout, which would report
`NO COMPLETION OBSERVED` — a statement about the acquisition — for a capture
that had stopped watching. **Two questions catch that, and which one fires
depends on the state.** Asking whether the device is still attached catches the
two where it is not; an emulator that recovers before the wait ends is attached
again by then, and what catches that one is the follower having exited —
`capture-died` rather than `device-gone`. Either way the capture is reported
unreadable rather than as an outcome.

`just android release` exists for this, and is new at this story: the profile is
a parameter on `android`, `android-apk` and both `_apk-*` recipes, defaulted to
`debug` so every existing caller is unchanged. Before it there was no recipe for
the release half of #960's comparison at all, which is why the figure below it
was taken by hand.

### The witness, and which window it judges (issue #1191)

`assert-drew.py` is the only evidence that the Android painter drew anything,
and until story #1229 it surveyed the **whole display** minus a fraction of the
top and bottom. That is roughly the painter's area in the fullscreen phase and
it is not in multi-window, where the painter owns about half the screen and
another window owns the rest — so the verdict was partly about the neighbour.

It now takes `--rect X,Y,W,H`, and `HarnessActivity` logs exactly that on every
`surfaceChanged`, from `View.getLocationOnScreen`:

    I dashscene: harness: window bounds 0,176 2560x1360

`just android-splitscreen` reads the **last** such line — the cold launch and
the Settings launch each resize the window — and passes it. With no line the
script surveys the display exactly as before, so a run that cannot read the
bounds is degraded rather than broken.

**The chrome fractions do not apply inside a rect**, and that is the part the
issue did not anticipate. They exist to remove the status bar, the title bar,
the multi-window caption and the gesture-navigation bar, every one of which is
outside the painter's window — so applying them again would discard 26% of the
pane, and on this emulator it discarded the wrong 26%: an 18% top fraction of
the window above starts the survey at row 420, and the harness's document is
drawn in rows 176 to 300. The whole of what the painter drew fell inside the
exclusion, and the script reported "the painter drew nothing" about a frame that
had drawn.

**Two corrections to what that issue says**, both established by construction
rather than argued:

- Its stated defect is a false **PASS**, with a colourful neighbour supplying
  the colours and the light ground while the painter's pane is black. That
  mechanism is not reachable in the code PR #1188 shipped: the issue names
  `MIN_LIGHT_FRACTION`, which that pull request's final revision replaced with
  `MAX_INK_FRACTION`, and a black pane filling half the survey is about half its
  ink — five times over a 10% ceiling.
- What is real is the mirror image, and for a gate it is worse: the painter
  draws correctly, the neighbour is dark, and the display survey **fails**. A
  false FAIL in the one check that witnesses the painter reads as a painter
  regression.

The rect closes both directions, because the verdict stops depending on the
neighbour at all. `assert-drew-test.py` carries all four combinations.

**What it does not close is the calibration, and that needs a device (issue
#1232).** The three thresholds are derived from a host render of the fixture
filling the frame. The harness draws its document at the document's own size, so
on this emulator's 2560x1360 surface the drawn content is about 1% of the pane —
79 distinct colours, and 98.8% of the pane dark. Both bounds lose their meaning
together: the ceiling refuses a frame that did draw, and the floor, which exists
to say the glyphs drew, is satisfied by the emptiness alone.

So `just android-splitscreen` does not pass on this AVD today. **That is not a
regression from story #1229**: `origin/main`'s own script, run on the same
screenshot, gives the same FAIL with a worse diagnosis. It does contradict the
2026-08-16 line above recording an end-to-end pass on the same AVD, and this
record does not claim to know which run was anomalous.

### What an emulator run showed, and what it does not settle

**All of these are emulator results on the API 35 `medium_tablet` image with
`-gpu host`, on 2026-08-17. None of them is a device measurement, and none of
them closes any issue.** They are recorded because two of them contradict what
this file said, which is a fact about the records rather than about a device.

**The debug attach completed.** 2.37 s to first frame in debug against 1.50 s in
release — a ratio of about 1.6, not a hang. This file and issue #960 both say
"over 218 s for a debug one, abandoned before it completed", and that figure was
taken on the **automotive** image in its **default GPU mode**. So "a debug
attach never completes" is not a property of the debug build on its own. Which
of the two variables explains the earlier result is **not settled by this run**
— one measurement in one configuration cannot refute a class — and #960's device
half is what settles it. **Neither variable is separated, and "The debug attach
on the automotive image, bounded" below does not separate them either**: it
holds the automotive image and the default GPU mode together, which is the same
configuration as the 2026-08-15 run. What it adds is a bound and an instrument
where that run had an abandoned wait — the pair is confirmed sufficient, and
which half carries it is untouched.

**The render-target sweep resolves on this GPU.** `just android-layer-cost` fits
a line over 0 to 12 layers at 1920x1080 and reported **+0.198 ms per layer, with
a standard error of 0.005 ms**, on the host's Metal backend. An earlier run of
the same sweep on the same machine gave **+0.427 ms** — the difference is what
else the machine was doing, which is precisely why the figure is reported with
its own uncertainty and why neither number is a fact about anything but that
host. Q-6 is about a tiling GPU, so both are quoted only as evidence that the
probe produces a resolvable answer rather than noise.

**It produced noise first, twice, and both fixes are the interesting part.** At
30 frames per point the marginal column swung ±1.3 ms with no trend in it;
taking the **minimum** per point fixed that, since every source of error in this
measurement makes a frame slower and none makes one faster. Then the test
deciding whether the slope meant anything compared it against the residual
spread over the sweep — which reads as honest and is a **1.12-sigma** test.
Simulated over 20000 sweeps at a true slope of zero, that form declared **32%**
of pure noise resolved, at every noise level, since it is scale-free. It is now
three standard errors of the slope, which the same simulation puts at 1.1%, and
the probe prints "BELOW THIS PROBE'S RESOLUTION" with both figures rather than a
number. A six-point sweep on this host demonstrates it: `+0.0717 ms` against a
0.165 ms threshold is refused, where the old rule would have printed it as a
per-layer cost.

**The sweep is the one step of the bundle with no timeout**, because it is a
plain executable under `adb shell` with no host-side loop to bound it.
`DS_LAYER_MAX` and `DS_LAYER_FRAMES` are what bound it instead, and a first run
on unknown hardware should lower both — a shorter sweep is a weaker measurement
rather than a broken one, and the resolution test above reports the weakness
instead of hiding it.

### The debug attach on the automotive image, bounded (2026-08-23, #960)

**An emulator result, and it settles no part of the device question.** No target
device was reachable from the session that took it. What it does settle is what
the same emulator, in the same GPU mode, in the same image that produced the
"over 218 s, abandoned" figure of 2026-08-15, does when the wait is bounded and
instrumented instead of abandoned.

**The emulator.** `Automotive_1408p_landscape_with_Google_Play_API_34-ext9`,
fingerprint
`google/sdk_gcar_arm64/emulator_car64_arm64:14/UAA1.250512.001/13479943:user/release-keys`,
Android 14 / API 34, emulator **36.3.10.0**, **default GPU mode — no `-gpu`
flag**, drawable 1408x483. `just android-probe` on it reproduces this file's
recorded automotive adapter set exactly: SwiftShader (Vulkan, `Cpu`) with
`max_storage_buffers_per_shader_stage` 10 and the device request OK, and the
GLES 3.0 translator at 0, failing on `max_compute_workgroups_per_dimension`. The
painter picks the SwiftShader adapter and gets `Rgba8Unorm`. The AVD carried
`immersive_mode_confirmations=confirmed`, set by another session earlier that
day; it suppresses an overlay and nothing read here.

`measure/android/attach-timing.sh`, both profiles in one run, both a first
launch after install. **`DS_ATTACH_TIMEOUT=600`** — the default is 90 s, which
would have bounded the debug row there and recorded a different number, so the
value is part of the command.

**This is what the command wrote in 2026-08-23's layout, and the script has
since changed.** It now takes both launch conditions, so the same invocation
produces four rows with a `launch` column and waits up to four times the timeout
rather than twice. The two rows below are what was recorded then; re-running the
command today gives a differently shaped table:

    ADB=$(just _android-adb) DS_ATTACH_TIMEOUT=600 \
      ./measure/android/attach-timing.sh <outdir> release debug

What it wrote, at a drawable of 1408x483:

    profile   outcome                       acquire   to first frame   TotalTime
    release   drew                          1.11 s    1.20 s           2123 ms
    debug     no completion observed        —         —                1769 ms

**The debug bound is 645.1 s**, taken from the device clock: the `attaching`
marker at epoch 1787466557.237, and the last line of the capture at
1787467202.373. Between them there is no `attached` marker, no `attach failed:`
and no `first frame`. That is the **third** of the four outcomes this file
enumerates above — still inside the call. Not the fourth, which is no
`attaching` at all and means the loop never started; those are precisely the two
the capture fix below exists to keep apart, and an earlier draft of this
sentence numbered them the wrong way round.

**A bound in wall clock is the weaker half of the answer, because this host was
not quiet for all of it.** Two other sessions were compiling on the same machine
and the load average went from 8 to 84 during the run. The figure that does not
depend on host scheduling is the CPU the acquisition consumed without returning:

    546.6 s of CPU on one thread, over 645.1 s of wall clock

**And the contention is measured rather than assumed, which is what makes the
rest usable.** `/proc/<pid>/task/<tid>/stat` was sampled every 10 s — 61
samples, 60 intervals — and the CPU each interval bought divides the run in two
at **+467 s**:

    intervals        n    mean        min
    before +467 s   44    0.95 core   0.81 core
    from   +467 s   16    0.65 core   0.28 core

**No committed instrument takes that series**, and this record does not pretend
otherwise. `ds_cpu_sampler_start` in `measure/android/lib.sh` samples
`/proc/<pid>/stat` — the process — and `attach-timing.sh` does not call it; the
per-thread series here, the three hand readings and the thread sweep were all
taken by an ad-hoc loop over `adb shell cat`, which is not in the repository. So
the figures here are re-derivable only by writing that loop again. A per-thread
option on the sampler is what would close it, and that is issue #1305.

**Every interval below 0.80 of a core is in the second group and none is in the
first**, so the first 467 s ran against an unloaded machine. By the end of them
the acquisition had consumed **439.5 s of CPU and had not returned**. That is
the figure that survives a contended host; 546.6 s is the figure for the whole
run. An earlier draft of this paragraph said the thread held 0.88 to 1.00 of a
core to 431 s, which was read off every sixth sample and is not what the series
says.

**The acquisition is computing, not blocked, and that is new.** 61 samples of
the render thread, `dashscene-frame`:

- **State `R` in all 61 of them**, with no other value seen.
- **`majflt` at 1817 in all 61.** It is not paging the library in, and whatever
  faulting the load cost had finished before the first sample.
- **The core moved between 0, 1, 2 and 3** across samples — 23, 17, 15 and 6
  samples on each — which is why the figure above is CPU-seconds and a core
  number is recorded with every sample.

Three further readings were taken by hand, 8 s apart, inside one 16 s window
between roughly 55 s and 75 s into the run — placed by their CPU totals against
the sampled series rather than by a recorded timestamp, which is why the bound
is stated loosely. **They are three points and not a series, and the bullets
below say only what three points can:**

- **`voluntary_ctxt_switches` was 668 at all three**, while `nonvoluntary` went
  1877, 2003, 2566. Over that window the thread made no blocking call and was
  preempted 689 times.
- **`minflt` was 2854 at all three.** Over that window it took no new pages.
- **One sweep of every thread in the process**, taken once rather than
  repeatedly, found only `dashscene-frame` with CPU worth reporting: the main
  thread at 0.23 s and Android's `RenderThread` at 0.24 s against its 90.4 s,
  both in state `S`.

That refutes both mechanisms this issue has carried. It is **not a deadlock**,
which is how the body of #960 describes it, and it is **not "wedged inside one
uninterruptible FFI call"**, which is how that issue's 2026-08-15 comment
describes it and how
[`handshake.rs`](../../crates/dashscene-android/src/handshake.rs) still put it
until this measurement. A thread inside an uninterruptible call accumulates no
CPU and is not preempted at all; this one accumulated 546.6 s and was preempted
689 times in the one window that was counted. It is one long computation that
had not finished.

**This file was not among the records that said it**, which an earlier draft of
this paragraph claimed: `uninterruptible` appears nowhere in it before
2026-08-23. What it did carry, and no longer does, is the deadlock reading — see
the split-screen paragraph above.

**What the split of that CPU does not say.** 99% of it is charged to system
time, and this record does not report it as time in the kernel. With
`voluntary_ctxt_switches` flat there are no blocking syscalls for it to be
attributed to and with both fault counters flat there are no faults either, so
on this emulator the user/system split has nothing behind it. Only the total is
quoted. Attributing the computation to a function needs a profiler, and
`simpleperf` cannot profile this process: the APK declares no
`android:debuggable` and the image is a `user` build, so neither `run-as` nor
root is available.

**The artifact whose acquisition this is.** The showcase APK ships
`lib/arm64-v8a/libdemo_android.so` at **245,166,024 bytes** in the debug profile
against **8,815,336** in release — a ratio of 27.8. `just android` builds debug
and `_apk-demo` defaults `DASHSCENE_ANDROID_PROFILE` to debug, so that is the
library an ordinary run packages.

**Release is not one number either.** Three release launches were taken on this
emulator in one session: **0.72 s**, **1.11 s** and **1.17 s** to acquire. The
last was taken while another session's Unity player was the resumed activity,
and that run is also the one whose surface was destroyed under it; the other two
were quiet. Nothing here is precise enough to read a trend into, and the table
above quotes 1.11 s because it came from the same `attach-timing.sh` invocation
as the debug row, which is what makes the pair one measurement rather than two —
not because it was the cleanest, since 0.72 s was quiet too.

**What this does and does not settle.**

- It gives #960's debug half a number on a named emulator with the profile, the
  harness and the bound all stated, which is what it did not have. "Never
  completes" is still not what is measured: **it did not complete within 645.1 s
  of wall clock and 546.6 s of CPU.**
- It does **not** separate a first launch after install from a later one, and
  its gap is wider than the Pixel 5 table's. **Both rows here are first launches
  after install**, because `attach-timing.sh` uninstalls and installs before
  every profile, so this pair holds only one of the two. **So does the Pixel 5
  table, for the same reason** — this bullet said the opposite until 2026-08-29,
  that the Pixel 5 table "has four rows — two profiles over two runs — so it
  holds both conditions and lacks only the deliberate labelling", while
  asserting the mechanism that makes them all one condition two clauses later.
  **Later launches now exist in this record** — the labelled table above has one
  per profile, taken 2026-08-29 once `attach-timing.sh` could produce them;
  before that date no run in this record was one. The later launch was attempted
  twice on 2026-08-23 and abandoned both times. **The host condition is recorded
  because it is what makes the decision legible**: an Apple M3 with 8 cores and
  16 GB, carrying six worktrees of this repository at once, a load average
  reaching 172, and `sysctl vm.swapusage` reporting 35 884 MB of 36 864 used —
  97.3%. Another session's `just build` was killed by SIGTERM in that state,
  which is macOS reclaiming memory rather than anything about the code.

  **The emulator stopped answering three ways during it, and only one of the
  three can be identified while it is happening.** Whether the host condition
  caused any of them is untested.

  | state        | `adb devices` | qemu  | identifiable at the time? |
  | ------------ | ------------- | ----- | ------------------------- |
  | killed       | empty         | gone  | yes                       |
  | transient    | `offline`     | alive | no                        |
  | unresponsive | `offline`     | alive | no                        |

  An empty listing means the process is gone, and `pgrep -f qemu-system` says
  the same without depending on adb. **The other two present identically and
  nothing observed here separates them prospectively** — which one it was is
  learned from what ended it.

  **Waiting does not separate them**, which an earlier draft of this passage
  claimed. The transient case recovered at about **14.5 minutes**; the
  unresponsive one was still `offline` about 18 minutes in when it was killed —
  approximate, because its start time is. A reader who waited fifteen minutes
  and concluded "transient" would have been right once and wrong once.
  **`SIGTERM` is not a signal either**: it returned success and the process
  survived, the same pid three minutes later. `SIGKILL` removed it, and a
  replacement was up about two minutes later.

  **And the emulator's own hang detector is worse than no signal.** It logs
  `detected a hanging thread`, which is the obvious thing to reach for. On the
  two instances that session compared it fired **on the one that went on to work
  normally** — `No response for 26233 ms` — and **not on the one that had to be
  killed**. One instance on each side is enough to show the signal is
  unreliable, which is all that is claimed here; it is not enough to show it is
  inverted, and that is not claimed. An operator who found it and trusted it
  would kill the healthy emulator and wait on the wedged one.

  **So the action is a threshold chosen for cost, and this record does not
  choose one.** `SIGKILL` plus a replacement costs about two minutes; waiting
  costs whatever is left of a recovery that may not come. Any number is a
  judgement about which loss is cheaper, not a measurement.

  **`offline` is not necessarily stable.** The record this passage replaced said
  continued pressure turns it into the killed state, which is one more reason a
  wait has no guaranteed end.

  **Never start a replacement while a process is still alive.** `nohup … &`
  returns a pid and the AVD lock refuses the new emulator on the old one's
  **stderr** — so into `nohup.out`, or wherever the launcher sent it, which is
  not a file anyone is watching during a run:

      FATAL | Running multiple emulators with the same AVD is an experimental feature.Please use -read-only flag to enable this feature.

  The visible half is harmless: with an unresponsive emulator nothing usable
  appears and the operator notices. **The dangerous half is a transient one that
  recovers afterwards** — `adb devices` then lists a working device that is the
  _old_ one, and the run proceeds against it believing it is the fresh emulator
  that never started.

  Called _unresponsive_ rather than _wedged_ because **the wedge** is this
  document's term for an attach that entered and did not return.

  **Provenance, which is thin.** The figures are from the session working issue
  #1124, and they are in **neither that issue nor this repository** — its result
  file was overwritten and its transcript is the only copy. `adb kill-server` is
  recorded there as making no difference. **Scheduling is not ruled out**,
  though an earlier draft of this paragraph said that session had ruled it out:
  its figure is a one-minute load average of 7-16, and on the eight cores named
  above that is still more runnable work than cores. Swap at 97% is a
  correlation it did not test. Times are that host's local clock, the retry
  counts come from its own loop rather than a committed instrument, and issue
  #1305 is the standing gap that makes this class of figure unre-derivable. That
  session established **no upper bound on the transient state** and **never
  established that the unresponsive one would not have recovered** — both
  absences are why the paragraphs above refuse a threshold.

  Any of the three lets a run lose the device part-way, and **all three scripts
  under `measure/android/` now ask** — `attach-timing.sh` since PR #1300,
  `frame-capture.sh` and `run.sh` since issue #1304. What each does with the
  answer differs because their verdicts differ, and the attach section above
  sets the three out. `just android-splitscreen` still does not ask, which is
  issue #1338. A guest-side CPU-bound interval cannot be measured on a host in
  that state, and a figure taken anyway would not be separable from the
  contention. It needs a machine running one session.
- It does **not** say what a device does. The Pixel 5 pair above completed both
  profiles, and the two results are not in tension: one is a CPU rasteriser on
  an emulated arm64 guest and the other is an Adreno 620.
- It **isolates neither of the two variables** the `medium_tablet` paragraph
  above leaves open, and an earlier draft of this bullet claimed it isolated
  one. That paragraph records a debug build reaching its first frame in 2.37 s
  on the API 35 handheld image with `-gpu host`, and says the earlier automotive
  result might be explained by the image or by the GPU mode, with neither
  separated. This run holds the automotive image and the default GPU mode and
  reproduces the non-completion, so the pair (image, default mode) is
  sufficient. Which of the two carries it is still not separated — that needs
  the automotive image with `-gpu host`, which
  [the section below](#the-automotive-emulator-cannot-be-made-to-use-the-host-gpu-for-vulkan)
  records this emulator does not offer for Vulkan.
- **The painter obtained a device in the default GPU mode**, which corroborates
  the 2026-08-15 automotive release run rather than adding anything: issue
  #1158's `-gpu host` requirement is recorded against the `medium_tablet` image
  and the harness run, not against this one.

## The probe

`crates/dashscene-gpu/examples/adapter_report.rs`, run by `just android-probe`,
which cross-compiles it, pushes it to `/data/local/tmp` and runs it through
`adb`. A plain executable rather than an APK: adapter enumeration needs no
window and no Java, which is what makes the probe available before any of the
Android host exists.

**It replicates the painter's own `request_device`** rather than comparing two
numbers. `Renderer::on_adapter` asks for
`wgpu::Limits::downlevel_defaults().using_resolution(adapter.limits())`, and a
device that cannot meet it fails **at the device request** — earlier than
pipeline creation. So the verdict the probe prints is the painter's own.

It is an example rather than a new workspace member because it measures
`dashscene-gpu`'s own requirement against a device, and because a crate would
cost the registries a new crate has to be added to — thirteen of them when story
#794 added `dashscene-desktop`, enumerated in
[`../decisions/crate-name-map.md`](../decisions/crate-name-map.md).

**A passing probe covers the device request and no more (issue #890); what it
does not cover is enumerated under "What is not measured" below.** The largest
of those is a second requirement the probe cannot reach:
`SurfaceRenderer::new_async` calls `surface.get_capabilities(&adapter)` and
refuses with `RendererError::NoLinearFormat` when no offered format is either
`TARGET_FORMAT` or otherwise free of an sRGB conversion on write, which
[`../decisions/pipelines-and-layer-3.md`](../decisions/pipelines-and-layer-3.md)
D3 makes a term of the contract rather than a preference. That check runs
**before** `Renderer::on_adapter`, so on a real host it is reached first.

Surface formats belong to a surface and a surface needs a window. The same
property that makes this probe available before any of the Android host exists —
no window, no Java — is what stops it asking. So an adapter that satisfies the
device request and offers no linear swapchain format reports as passing here and
then fails at `for_android_ndk` on the device, which is exactly the outcome the
probe exists to predict. **Read "device request OK" as the device request
succeeding, never as the painter running.** The probe prints this caveat on
every run, passing or failing.

Closing it properly needs a throwaway window on the target, which is a larger
piece of work than the probe is; stating the limit is what is done instead.

## What was measured, and what it does not say

**Host, for comparison** — `cargo run -p dashscene-gpu --example adapter_report`
on the development machine:

    backend Metal, Apple M3, IntegratedGpu
    max_storage_buffers_per_shader_stage 29
    device request OK

**Automotive emulator** —
`Automotive_1408p_landscape_with_Google_Play_API_34-ext9`, API 34, on that same
machine. **This is an emulator result and is not the D3a measurement**; both
adapters below describe the host machine's GPU and its translation layer, not a
target device.

    adapter 0  Vulkan, SwiftShader Device (LLVM 10.0.0), Cpu
               max_storage_buffers_per_shader_stage 10
               device request OK

    adapter 1  Gl, Android Emulator OpenGL ES Translator (Apple M3), IntegratedGpu
               driver OpenGL ES 3.0 (4.1 Metal - 89.4)
               max_storage_buffers_per_shader_stage 0
               device request FAILED

**The GLES adapter reporting zero is D3a's mechanism, demonstrated.** D3a says a
device without Vulkan meets the same wall that makes WebGL2 unbuildable for this
painter, where `downlevel_webgl2_defaults` allows zero storage buffers. That
adapter translates OpenGL ES 3.0, and shader storage buffers arrived in GLES 3.1
— so zero is correct rather than a reporting gap, and the painter cannot run on
it.

One precision about the failure line: wgpu names the first limit that fails,
which here was `max_compute_workgroups_per_dimension`, not the storage-buffer
one. The GLES 3.0 adapter reports zero for a whole family of limits. The request
failed and the storage-buffer limit is zero; the request did not fail _because
of_ the storage-buffer limit specifically, and this record does not claim it
did.

### The automotive emulator cannot be made to use the host GPU for Vulkan

**This heading said "the emulator" until 2026-08-17, and as a general claim that
is false.** What is recorded below holds for the automotive image launched in
its default GPU mode, and it does not generalise: on the API 35 `medium_tablet`
image started with **`-gpu host`**, `just android-probe` reports the guest's
Vulkan adapter as the host GPU behind MoltenVK, and the painter's device request
succeeds on it. Measured on 2026-08-17, story #1229:

    adapter 0  Vulkan, Apple M3, IntegratedGpu
               driver MoltenVK 1.4.0
               max_storage_buffers_per_shader_stage 31
               device request OK

    adapter 1  Gl, Android Emulator OpenGL ES Translator (Apple M3), IntegratedGpu
               driver OpenGL ES 3.0 (4.1 Metal - 89.4)
               max_storage_buffers_per_shader_stage 0
               device request FAILED — max_compute_workgroups_per_dimension

That is still an **emulator** result and still describes this machine's GPU
rather than a device, so it changes nothing about D3a or #885. What it does
change is the reading two paragraphs below: the emulator's only painter-capable
adapter is a CPU rasteriser **in that configuration**, and with `-gpu host` on a
handheld image it is not. It is also the mechanism behind issue #1158 — the flag
does not merely make the emulator faster, it is what gets the painter an adapter
it can use at all.

The rest of this section is the automotive-image measurement, unchanged. The
emulator ships `Vulkan = off` in its own `lib/advancedFeatures.ini`, which reads
like the reason its Vulkan adapter is a CPU rasteriser. It is not. Setting
`Vulkan = on` in `~/.android/advancedFeatures.ini` and restarting applies the
flag —

    Feature 'Vulkan' (21) is overridden to 'enabled'

— and the emulator then selects SwiftShader anyway, because it sets the ICD to
SwiftShader explicitly rather than looking for a host driver:

    initIcdPaths: ICD set to 'swiftshader', using Swiftshader ICD
    Selecting Vulkan device: SwiftShader Device (LLVM 10.0.0), Version: 1.3.0
    useVulkanComposition: false
    useVulkanNativeSwapchain: false

The probe reports byte-identical output with the flag on and off. macOS exposes
no native Vulkan ICD, and this emulator build does not route to MoltenVK, so
there is nothing for the flag to select. The override was reverted.

**The consequence is the one that matters for planning.** On this emulator the
only adapter the painter can use is a CPU rasteriser, and the only adapter on
the host GPU exposes zero storage buffers. So the emulator is usable for
checking that something _works_ and is useless for checking how fast it is —
which is a second, independent reason story #842's frame-rate measurement waits
for hardware rather than being approximated here.

### What is not measured

**Whether the target device class exposes Vulkan** — **answered on 2026-08-17
for one device**, and the answer is above: an Adreno 620 exposes Vulkan with 32
storage buffers per stage. That is the D3a question settled for a Pixel 5 and
not for a class; the rest of this list is unchanged, because a device figure
does not extend the probe's reach.

**Which adapter the host would actually pick (issue #890).** The probe passes if
**any** enumerated adapter satisfies the device request.
`SurfaceRenderer::new_async` picks exactly one, through `request_adapter` with
`PowerPreference::default()` and a `compatible_surface` — and it need not be the
one that passed. The emulator run recorded above is precisely that shape:
adapter 0 (Vulkan, SwiftShader, a CPU device) passes and adapter 1 (the GLES
translator, an integrated GPU) fails. **The answer is now known for that one
emulator and not for the question in general**: running the host on it, the
painter took the SwiftShader adapter and got `Rgba8Unorm` — see "The debug
attach on the automotive image, bounded" above. The concern is that
`PowerPreference::default()` is `LowPower`, which ranks an integrated GPU above
a CPU one. Read the summary line as the at-least-one claim it makes.

**Whether a surface would offer a format the painter can blend in (issue
#890).** `SurfaceRenderer::new_async` refuses with
`RendererError::NoLinearFormat` when `linear_format` finds none, and that check
runs **before** `Renderer::on_adapter` — so a passing device request does not
even mean a host got as far as requesting a device. Surface formats belong to a
surface and a surface needs a window; this probe has none, which is the same
property that makes it available before any of the Android host exists.

**Anything after the device request.** `Renderer::on_adapter` builds the shader
module, the bind group layouts and the pipelines, and `new_async` then calls
`check_extent`. Issue #714 is a recorded failure of that last one — a host
aborted on the first resize past 2048 on a device reporting 16384.

The first three are stated rather than closed: closing any of them needs a
surface, and therefore a window on the target, which is a larger piece of work
than the probe is. **The probe prints all of this on every run**, passing or
failing, so a transcript carries it.

**It is carried as debt (#885) rather than as a slice gate** (2026-08-09). The
epic made it a gate because a lot would be built on an unverified assumption;
what discharged most of that is that nothing built is backend-specific — wgpu
selects the backend itself — and that a device which cannot meet the limit fails
at the device request rather than subtly. The painter has also now been run
through Vulkan end to end, pipelines and text and blur, rather than only
`request_device` (stories #841 and #842). Blocking a slice on a measurement
nobody can take stalls work the answer does not invalidate.

**That condition is now discharged** (2026-08-17): #885 is measured, on a Pixel
5, under "What the device measured" above. The rule it stated was "nothing
describes Android as working until #885 is measured", and what the measurement
licenses is narrow — the painter obtains a Vulkan device on that device and
draws the showcase at the rates recorded there. **Emulator results stay labelled
as emulator results**, which was always the other half of the rule and is not
affected by having a device figure to sit beside them.

### The emulator numbers depend on how the emulator was launched

Recorded here so a re-run is not read as a contradiction. The two adapter sets
above came from a **default-GPU** launch. A launch with
`-gpu swiftshader_indirect`, on 2026-08-09, reported adapter 1 as ANGLE over
SwiftShader at **GLES 3.1** with `max_storage_buffers_per_shader_stage` of
**18**, passing the device request — where this record holds a Metal-backed
translator at **GLES 3.0** reporting **0** and failing.

Both are correct for their configuration: shader storage buffers arrived in GLES
3.1, so a 3.0 translator reports zero and a 3.1 one does not. The consequence is
that **"the GLES adapter reporting zero is D3a's mechanism, demonstrated" is a
statement about a configuration**, not about the emulator — and any emulator
number quoted here should name the `-gpu` mode that produced it.

**That measurement exists since 2026-08-17**, and this paragraph said it did not
until 2026-08-23. It was taken on a Pixel 5 and is recorded under "What the
device measured" above;
[`../decisions/host-integration-in-three-layers.md`](../decisions/host-integration-in-three-layers.md)
records the verification beside the risk rather than in place of it — it still
says D3a is stated "as a risk to check, not as a measured fact", and adds that
it remains a property to check per device class. What the paragraph was
protecting still holds in a narrower form: **one handset is not the target
fleet**, so nothing may describe Android as working on the strength of it, and
every number here remains a number about the device that produced it.
