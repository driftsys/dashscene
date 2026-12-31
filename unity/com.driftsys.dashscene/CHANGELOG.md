# Changelog

All notable changes to this package are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the version tracks
the Cargo workspace rather than moving on its own.

## [0.2.0] - 2026-12-31

### Added

- The showcase accepts `-renderer` with `-load-entry` to report load time and
  allocated texture and buffer storage after the first draw (story #1525).
  `BrgPainter.CreatedBuffers` and `CreatedTextures` answer the bytes and the
  number of the GPU buffers and textures that a painter holds.

- **The overlay class draws each run with a program for its kind of paint**
  (story #1504). `UnlitOverlay.shader` has the local keywords `DS_ONLY_SOLID`,
  `DS_ONLY_SQUARE`, `DS_ONLY_LINEAR`, `DS_ONLY_RADIAL`, `DS_ONLY_ANGULAR`,
  `DS_ONLY_DIAMOND` and `DS_ONLY_STROKE`, one group, so at most one is set. Each
  makes the kind a constant in both stages of the ordered path, so the program
  holds the code of that kind alone. With none the program is the general one,
  which draws every kind. `DS_ONLY_SQUARE` is for a solid whose four corner
  radii are 0, and its fragment stage reads no radius. Each gradient type has a
  program, which holds the arithmetic of that type alone.
  `DrawRouting.ProgramFor` reads the radii and the gradient type on every
  `BrgPainter.Draw`, so a radius in a transition changes the program in the
  frame that shows it, and a gradient of an unknown type draws with the general
  program. An overlay painter has class materials for each program, and
  `DrawRouting.CutRuns` also ends a run where the kind changes, where solids
  with square corners meet solids with a rounded one, or where the gradient type
  changes, so a document takes more draws than before. A frame that would need
  more than 64 runs that way (`DrawRouting.MostOrderedRuns`), and more than a
  cut by material alone, first draws its square solids with `DS_ONLY_SOLID`. If
  that is still more than both, it is cut by material alone, as before, and its
  nodes are drawn with the general program. So a list of more than 64 runs whose
  nodes and labels alternate keeps its programs, and more than 64 gradients
  whose types alternate do not. No picture changes but by rounding, in two
  places. A pixel on the edge of a single clip box can change, because the
  general program has no code for one box and uses the clip loop. A pixel of a
  stroke can change by 1 level of 255, because the stroke program draws a ring,
  as the entry under "Changed" says. `BrgPainter.KindSetKeywordAgreement` takes
  the document's kind set and compares each material with the keywords of its
  own program, and `BrgPainter.OrderedRunAgreement` does the same for the
  material of each run. Both are for a test. `Runtime/KindSetKeywords.cs` spells
  the names. The group multiplies the shader's keyword combinations by eight,
  and R-E6's `KeepAll` compiles them all into a player.

- **A GPU-time instrument, beside the frame-cost and thread-cost lines** (story
  #1451). `Runtime/Engine/DashsceneGpuTime.cs` reads `gpuFrameTime` from Unity's
  `FrameTimingManager`, and `DashsceneCanvasBaseline` logs
  `[showcase] gpu time — …` with the mean, p50, p95 and max per 240 frames. It
  counts every frame, drawn or not, on the painter, the Canvas and the empty
  floor, so a scene at rest has a reading. A frame with no reading above zero,
  or whose timing Unity had already returned for an earlier frame, is counted as
  `unread` and stays out of the four statistics. `-no-gpu-time` turns it off,
  and a release player built without `PlayerSettings.enableFrameTimingStats`
  logs `[showcase] gpu time disarmed:` with the reason;
  `unity/demo/DemoBuild.cs` sets it for the Android player.
  `Runtime/GpuTimeAccumulator.cs` carries the sampling, which `unity/ffi-check`
  executes. A change of entry, extent or renderer discards the open window, and
  an entry is identified by its index, since two can carry one label.
  `measure/android/frame-table.py --table unity-gpu` reads the line, and
  `measure/android/unity-frame-cost.sh` writes `unity-gpu.md` from it, one row
  per window with the renderer that drew it, for a run launched under
  `-renderer painter` or `-renderer canvas`, at rest or not. The empty floor
  (`-renderer none`) is taken at rest, with `-pulse 0`: it draws no frame, so
  without that flag the script refuses the run for its missing frame-cost lines.
  A window logged before the sweep's `entry 1 start` marker is left out and
  counted in the table's provenance. `DS_DISPLAY=rotate` takes the sweep on the
  rotated display at its physical size, and the default, `wm-size`, overrides
  the display size; one APK gives different GPU times under the two at one
  reported extent, so their tables are not one series. `rotate` refuses a sweep
  whose extent is not landscape or that reports none, such as one at rest with
  `-no-gpu-time`.

- **`-pulse <seconds>` sets the Canvas baseline's scripted pulse period** (issue
  #1488, for story #1451). `DashsceneCanvasBaseline` pulsed every 2.5 s with no
  switch, and the spring settles in about 1.5 s. A compositor `--latency` dump
  is 127 rows, about 2 s at 60 fps and longer at lower rates, so every dump held
  a scene both at rest and in a transition, which D1 of
  `docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`
  says describes neither. `0` never pulses, so the scene stays at rest; a period
  shorter than the settle keeps a spring in flight. Without the flag the period
  stays 2.5 s. The flag is read only under `-renderer`, where this component
  drives; the showcase on its own keeps 2.5 s. A negative, infinite or
  unparsable value, or `-pulse` beside `-judge`, fails the run, and a judged run
  that fails quits. The player logs `[showcase] pulse: off` or
  `[showcase] pulse: every <s> s`, with the period round-trip formatted.
  `measure/android/unity-frame-cost.sh` passes `DS_UNITY_ARGS` to the player as
  one quoted `-e unity` extra, records them in every table's provenance, and
  refuses a sweep whose `[showcase] renderer:` or `[showcase] pulse:` readback
  does not match them. Held at rest (`-pulse 0`), the player skips drawing a
  settled scene, so the frame-cost and thread-cost lines do not close: that run
  writes only `unity-cpu.md` and, without `-no-gpu-time`, `unity-gpu.md`, and
  the at-rest main-thread term is not reported by this script.

- **The painter draws each rect's occlusion pieces rather than its whole box**
  (story #1450). `FramePacker` emits a rect's fill, stacked fills and stroke
  once per row of `DsFrame.Pieces`, every instance on the rect's box, and writes
  `_DsShade.w` as 0 for a whole box or `row * 16 + grow bits` for a cut piece,
  whose edges sit in a new per-frame `_DsExtents` buffer
  (`FramePacker.Extents`). `DashsceneInstance.hlsl`'s vertex stage places a cut
  quad from that row and grows only the edges that lie on the box, so the pieces
  of one rect neither overlap nor leave a gap. Both draw paths carry the word:
  the `BatchRendererGroup` streams and the ordered pass's `_DsInstances` rows,
  so an `UnlitOverlay` rect is cut as a lit one is. A stroke that the
  `DS_ONLY_STROKE` program draws is the exception under a rotated sheet, as the
  entry on its ring under "Changed" says. `_DsExtents` is read in the vertex
  stage on both paths, so the OpenGL ES 3.x concern issue #1492 records now
  covers the lit classes too. A rect a later opaque core covers entirely draws
  nothing. A partial pack also refuses a commit in which any rect's extent rows
  moved. On the `LitOpaque` class a frame with any rect that has a corner
  radius, a clip, a stroke or an opacity below 1 (the rects that class refuses
  with `CoverageNotExpressible` when nothing refuses them first) packs every
  rect whole, so a refused opaque core leaves no hole in the rects beneath it. A
  translucent fill, which that class also refuses, does not trip it: such a rect
  is never a core. The grow bits are `PaintHeap.GrowLeft` .. `GrowBottom`, the
  lean painter's values.
- **`DashsceneRuntime.SetAaBand(float)`** hands the occlusion pass the painter's
  edge width, the band it shrinks every opaque core by. The `FrameLoop` and
  `Showcase` samples call it with `BrgPainter.EdgeWidth` wherever they set that,
  before the tick; a host of its own does the same.

- **A commit's dirty rects are repacked where they sit and uploaded as ranges**
  (story #1446, R-T4). `FramePacker` records each rect's span of instance rows
  on every full pack (`Runtime/InstanceSpans.cs`), and a commit that follows the
  one those spans were taken from — same document, same rect count, a non-empty
  dirty set, and every dirty rect still packing to the number of instances its
  span holds — rewrites only those rows. `LastPackWasPartial` says which path a
  pack took and `DirtyRanges` is the dirty rects' spans with adjacent ones
  merged, a port of `dashscene-gpu`'s `dirty_ranges`.
  `BrgPainter.UploadInstances` sends those ranges through
  `GraphicsBuffer.SetData`'s offset form — five word ranges per batch a range
  touches, because the buffer is laid out stream-major
  (`Runtime/StreamLayout.cs`) — and reports what it sent as `LastUpload`, whose
  `Uploads` and `Words` are counted as the writes happen rather than hand-set.
  Any other commit is packed and uploaded whole, as before, and so is any frame
  where the painter did not upload the preceding commit, where the
  `GraphicsBuffer` was reallocated, or where the host moved `DocumentToWorld` —
  a ranged upload rewrites instance rows and never a batch head, which is where
  that transform lives. `InstanceUpload.CanSendRanges` states all five
  conditions in one Unity-free place, so `unity/ffi-check` drives each of them
  false in turn. The paint, clip, stroke and glyph heaps are still rebuilt whole
  on every commit, deliberately: a changed paint earns a new interned row rather
  than rewriting one, so there is no stable slot to rewrite.

- **The shading specialises by the document's paint kind set, and gradients are
  one texture sample** (story #1449). `DashsceneRuntime.KindSet()` wraps
  `ds_runtime_kind_set` — bit 0 the document clips, bit 1 it strokes — and
  `BrgPainter.ApplyKindSet` toggles `DS_HAS_CLIPS` and `DS_HAS_STROKES` on the
  class materials, on every drawn frame and only when the bits moved; a material
  for one kind of paint never takes the second, and since story #1504 a material
  of the ordered path takes the first from its clip state. With the keyword
  undefined the clip loop, or the stroke arm and its table read, are compiled
  out; the `DS_ONLY_STROKE` program keeps its stroke arm.
  `Runtime/KindSetKeywords.cs` carries the bits-to-keywords mapping, in
  `Runtime/` rather than beside the painter because `unity/ffi-check` compiles
  `Runtime/**` and excludes `Runtime/Engine/**`. `Text.shader` declares no
  `DS_HAS_STROKES`: its arm returns before that branch, so the keyword would
  remove no code and R-E6's `KeepAll` would compile both halves of it anyway.
  `DashsceneRuntime.GradientStrip()` wraps `ds_runtime_gradient_strip`, and a
  gradient now takes one filtered texel of `_DsGradientStrip` — a 256-texel row
  per gradient row of the paint heap, baked by the library and copied into a
  `Texture2D(256, rows, RGBA32, linear)` when the strip's generation moves — in
  place of the walk over eight offsets and up to eight colours it did per
  fragment. Nothing on the C# side evaluates a ramp. On the `BatchRendererGroup`
  path `DsShade` also returns early for a solid fill on a sharp box that nothing
  clips, computing the general path's own arithmetic in the same grouping.

- **A thread-time instrument, beside the frame-cost line** (story #1443).
  `Runtime/Engine/DashsceneThreadCost.cs` reads five of Unity's own
  `ProfilerRecorder` counters — `Main Thread` and `Render Thread` under
  `ProfilerCategory.Internal`, `Canvas.SendWillRenderCanvases` and
  `Canvas.BuildBatch` under `Gui`, and `GC Allocated In Frame` under `Memory` —
  and reports them per 240 drawn frames after a 60-frame warm-up. It measures
  what a bracket in `Update` cannot reach: the culling callback, the render
  thread's encode and a Canvas rebuild. `-no-thread-cost` turns it off.
  `Runtime/ThreadCostMath.cs` and `Runtime/ThreadCostAccumulator.cs` carry the
  arithmetic and the sampling, in `Runtime/` rather than in the sample because
  no CI job compiles a sample and `unity/ffi-check` executes these. A counter
  this player cannot record reports an **em dash** rather than a zero: a
  `ProfilerRecorder` over an unregistered counter is not an error, and a zero
  Canvas-rebuild term reads as a Canvas that rebuilds nothing. The sampling key
  is compared field by field rather than composed into a string, so a steady
  frame allocates no managed bytes **in the accumulator** — 192 per push before
  the change, measured. That is not the whole frame: the render gate's own line
  reads 832 B/frame after it, and D3's zero-allocation rule over the host's
  `Update` is story #1445's measurement.

- **The Showcase sample asks for 60 fps before its first frame** (issue #1408).
  `Samples~/Showcase/DashsceneFramePacing.cs` sets
  `Application.targetFrameRate = 60` at `SubsystemRegistration` — process-wide,
  in every player and Editor play session that compiles the sample, before the
  first scene: a project that imports the sample and sets its own target
  elsewhere gets this one first. On Android, which honours the target, a panel
  above 60 Hz is capped by it; on desktop the target is ignored while vsync is
  on, which is Unity's default for a player; the Editor's Game view has it off
  by default, so a play session there is capped. Unity's Android default paces
  at 30 fps whatever the panel does, and a player asked for 60 with Unity's
  default pacing presented on every other vsync, so the repository's own demo
  build script also turns optimized frame pacing on — measured on a Pixel 5,
  `docs/design/android-toolchain.md`.
- **The showcase reports what a frame cost, and states what the figure is.**
  `Samples~/Showcase/DashsceneFrameCost.cs` reports one line per 240 drawn
  frames: the runtime tick, and the drawing this package executes — the frame
  lease, `BrgPainter.Draw` and the release. It **excludes** the GPU's execution
  of the batches, the render pipeline's passes, culling and the swapchain
  present, because Unity runs all of them after `Update` returns, so the figure
  is a floor on the painter's per-frame cost and not the whole of it. The header
  states the definition term by term against `demo/src/shell.rs`, which is the
  instrument the other three hosts report through. Each line names the extent it
  was drawn at, and a sample is discarded when the entry or the extent changes
  part-way. Armed by default; `-no-frame-cost` on the command line turns it off.
- **The showcase rotates on the up arrow**, so a player can be put through an
  orientation change on a device that will not rotate for a script — a build
  allowing all four orientations follows the sensor, and a handset lying flat
  reports portrait whatever the window manager is told.

### Fixed

- **The native libraries for macOS and Android are rebuilt from the current
  source.** They now hold the fix for a negative corner radius in the occlusion
  pass (issue #1517): four radii below minus the anti-aliasing band made an
  opaque core's interior larger than its box, so the rect under it lost a ring
  that nothing covered.

- **The Canvas baseline shows a string that changes after load** (issue #1524).
  It set each text once, so a pulse that changed a string left the first one on
  the screen, and a node that was empty at load stayed empty. A judged run
  compares every placed string with the producer's, and photographs each scene
  after its first pulse too.
- **Under `-renderer`, a document has the framing it has without it** (issue
  #1510). The baseline saved the camera's size after the showcase had set it for
  the first scene.
- **The Canvas baseline shades no pixel that a careful Canvas would not, and
  applies clip regions** (issues #1464 and #1461). A stroke's `Image` no longer
  draws its empty middle, and the sprite's border includes the stroke's inward
  reach, so the middle of a stroke on square corners no longer covers the fill
  with stroke ink. A solid fill and a solid stroke are one `Image`. A gradient
  with no stroke and no rotation that one clip box cuts is baked at its clipped
  shape and size; other clipped ink takes a `RectMask2D` or a `Mask`, and none
  where the clip cuts nothing. A judged Canvas run logs `[showcase] census …`,
  with the images and the shaded area read from the meshes, and
  `-judge-size <width>x<height>` sets a judged run's extent, which is the
  screen's without it. Stacked fills and the text of a committed document are
  still not drawn.
- **`-renderer` draws on Android.** `DashsceneCanvasBaseline.LoadManifest` read
  `showcase.json` with
  `File.ReadAllText(Path.Combine(Application.streamingAssetsPath, ...))`, and
  its font-cascade `ReadBytes` read the same way — on Android that path is
  `jar:file:///data/app/<pkg>/base.apk!/assets`, which `File` cannot open, so
  `LoadManifest` threw, `Fail` ran, and because `Attach` had already destroyed
  `DashsceneShowcase` the three scenes — which need no manifest at all — drew
  nothing either. `DashsceneShowcase`'s own byte reader had the same defect,
  latent because no showcase entry exercises its font cascade on that path. Both
  readers are now defined once, in `Samples~/Showcase/StreamingAssetText.cs`,
  and resolve through `StreamingAssetDocument.Resolve` the mapped load already
  uses. Measured on a Pixel 5 with `-cycle 3`: `-renderer painter`,
  `-renderer canvas` and `-renderer none` each report `[showcase] drew` and
  `[showcase] all 6 entries drew` for all six entries, where before the fix all
  three reported zero. Under `canvas` the three scenes' element counts are
  non-zero: surfaces 33, typography 16, layout 30. Issues #1469, #1465, #1451.
- **A sorted draw command now names exactly one visible instance.** Unity's
  sorted-transparent `BatchRendererGroup` path was measured dropping a
  contiguous subset of draw commands for single frames when a command carrying
  `BatchDrawCommandFlags.HasSortingPosition` named more than one: the affected
  region of that frame renders as bare backdrop, nothing is logged, no exception
  is raised, and the painter's own culling emission is byte-identical on it.
  `BrgPainter` now emits one draw command per instance, the shape
  `docs/technotes/batch-renderer-group.md` §3 attributes to Unity's own GPU
  Resident Drawer and the only one measured free of the defect. On macOS/Metal,
  Apple M3, Unity 6000.3.23f1, the showcase typography scene: 410 affected
  frames per 20,000 before, 0 per 20,000 after. The showcase's reported frame
  cost held its mean at 0.19 ms, though the command count rose from 11 to 381
  per view — the small movements in the median, 95th percentile and maximum are
  run-to-run noise, and the figure excludes Unity's culling callback;
  `docs/design/unity-csharp-host.md` states what it covers.
  `docs/technotes/batch-renderer-group.md` §5d carries the tables. Issue #1401.
- **The painter draws its text.** `BrgPainter` drew every surface and no glyph,
  in every player build on every platform, through ten green configurations —
  `BatchRendererGroup` groups draw commands by material before drawing them, so
  the painter's emission order did not survive and the document's backdrop was
  drawn over the glyphs. The painter now sets
  `BatchDrawCommandFlags.HasSortingPosition` on every command and writes one
  sorting key per command, which is what makes the glyphs reach the screen
  (issue #1389). **The order it draws them in is the emission order**, measured
  under one instance per command on one graphics API (issue #1402): the keys'
  rank is the draw order, farthest first, on the flagged path — the fixture
  composites in order with the flag off as well, which the record lists as
  unexplained — and `just unity-render`'s order phase reads seven composite
  pixels of a fixture built for it on every run;
  `docs/decisions/brg-draw-command-order-is-not-guaranteed.md` D1 carries the
  claim and its limits.
- **Every batch after the first is registered on the RawBuffer rung.**
  `AddBatches` passed a non-zero window offset there, where Unity requires both
  window parameters to be zero and refuses the batch otherwise — through a log
  line rather than an exception, so the loss was silent. The batch's byte offset
  is folded into the metadata offsets instead. Unreachable through this
  package's own API today, because the rung's per-batch capacity doubles until
  one batch covers the whole document. Issue #1389.
- **A frame the painter cuts short says so.** `OnPerformCulling` now reports,
  once, when it emitted fewer instances than the frame packed — which happens
  when `Draw` throws part-way — instead of handing over a partial picture in
  silence.

- **The manifest no longer says the painter draws no text.** `package.json`'s
  `description` — what a UPM registry listing shows — still said the painter
  draws "no shadows, blurs, images or text" after story #1123 had landed the
  text seam. It now points at this package's README and at `PackDiagnostic`
  instead of carrying a list of its own (issue #1325).
- **The R-E5 warning no longer fires on a correctly configured host.**
  `BrgPainter` read `GraphicsSettings.useScriptableRenderPipelineBatching` in
  its constructor, and URP assigns that global inside its own pipeline
  instance's constructor — which Unity runs at the first render, after the
  `Awake` of the first frame where a host builds a painter. The global was
  therefore `false` in every process that had not yet rendered, whatever the
  project was set to. The read now happens in `Draw`, guarded on
  `RenderPipelineManager.currentPipeline`, and is decided once per pipeline
  instance rather than once per painter — so a host that switches to an asset
  with the batcher off is told (issue #1317).
- **Rung 3 is reported rather than selected silently.** Where
  `BatchRendererGroup.BufferTarget` answers
  `UnsupportedByUnderlyingGraphicsApi`, the painter took
  `BrgRung.InstancedWithoutBrg`, built no group and drew nothing, logging
  nothing — while R-E6's default produces a blank frame that Unity itself names
  on every frame. The two were indistinguishable from the console, and reading
  `Rung` was the only way to tell them apart. The constructor now warns on that
  arm (issue #1326).

- **The showcase reads its manifest inside an APK.**
  `Application.streamingAssetsPath` on Android is a `jar:` URL into the APK, so
  `File.Exists` answered false for a `showcase.json` that was present: the
  sample reported it missing, `Awake` ended, and the showcase scenes — which
  need no manifest at all — never loaded either. The read now goes through
  `Runtime/Engine/StreamingAssetDocument.Resolve`, which asks the APK's own
  asset manager where the entry is, and a short read is refused rather than
  returned as a partial document.

- **The showcase scenes draw in the demonstration, with their motion.**
  `Samples~/Showcase` now walks the three `corpus/showcase` scenes — the ones
  `demo`, `demo-web` and `demo-android` draw — ahead of the committed documents,
  with the scripted pulse on `demo/src/shell.rs`'s own 2500 ms cadence and the
  scene's own variant switch on the space bar where it declares one — of the
  three, only `layout` does. `Runtime/` gains the `ds_demo_*` declarations for
  it, behind `DASHSCENE_DEMO_PRODUCER`, which no shipped configuration defines:
  the entry points are exported by `unity/demo-producer`, a demonstration
  library that is `dashscene-ffi` plus seven calls, and the shipped C ABI still
  has no producer-side entry point. When layers 1 and 2 land the demonstration
  moves to C# and all of this goes away (story #1342,
  `docs/decisions/the-demo-producer-links-the-abi-rather-than-shipping-in-it.md`).
- **A showcase sample, and `just unity-demo` to build and run it.**
  `Samples~/Showcase` reads a manifest of documents from `StreamingAssets`,
  switches on the page keys or on a `-cycle <seconds>` argument, and reports the
  rung, the instance count and every construct the painter refused. The recipe
  stages the committed documents, the font cascade and — because the package
  ships no binary — the native library itself, which is why it demonstrates the
  package's C# and shaders as installed but says nothing about a released plugin
  layout (issue #1334). It is a demonstration rather than a gate: its `cycle`
  action asserts that every entry reached the painter, and `unity/render-gate`
  is what asserts anything about the picture (issue #1329).
- **Text.** The MSDF glyph atlas a run samples crosses the C ABI on its own call
  — `ds_runtime_atlas_count` and `ds_runtime_atlas`, keyed by a `GlyphRun`'s
  atlas index and carrying the sheet as well as the per-glyph placement, because
  an atlas index is the typesetter's font slot and not the index of the face a
  host passed (story #1123). `DashsceneRuntime.ReadAtlases` wraps it and
  `BrgPainter.SetAtlases` consumes it, one linear texture and three materials
  over `Dashscene/Text` per sheet. Read the atlases after each load, not each
  frame: the set is installed by a load and is not part of a commit.
- `DashsceneRuntime.LoadDocumentWithText` and `TextFontFace` — the loader that
  takes a font cascade, which the package had left unwrapped, and without which
  a document's text shapes to nothing (story #1123).
- The C# declaration of boundary B — the value types `crates/dashpaint-abi`
  holds to a C representation (story #1239).
- The C# host on the C ABI: a P/Invoke declaration for every entry point, a
  thread-affine managed lifetime, the `ds_last_error_message` channel on every
  failure a `DsStatus` describes, and the committed frame under a lease that
  checks each array's stride before a row is read (story #1121).
- **A library that does not export an entry point this package calls is reported
  as `DashsceneSymbolMissingException`** — the R-E16 type — rather than as the
  `EntryPointNotFoundException` .NET raises where it binds an import, which is
  neither a `DashsceneException` nor a `DashsceneAbiMismatchException` and so
  escapes every catch a host is told to write. A package built after a symbol
  arrived and loaded against a library from before passes the version handshake,
  because adding a symbol does not move `DS_ABI_VERSION`, and then fails at the
  first call to it (issue #1308). **Catch `DashsceneAbiMismatchException`
  wherever you call**, not only around the constructor: the tick and the frame
  acquire raise it too. `Dispose` is the exception and does not throw — it
  records the refusal on `LastDisposeDetail` and leaves `LastDisposeStatus` at
  `Ok`, because no call answered a status. **Read the pair rather than either
  property**: a status is what a call answered, a detail is why, and neither on
  its own says whether the runtime was freed.
- `DocumentRange`, and `LoadDocumentMapped(DocumentRange, uint)` over it: a
  `.dsb` held as a byte range inside a larger file is mapped where it lies. That
  is what makes a document in `StreamingAssets` loadable on Android, where the
  path resolves to a `jar:file://…!/assets` URI inside the APK and the
  whole-file mapped loader answers `DsStatus.Map`. No copy to
  `Application.persistentDataPath`, so demand paging survives the first run
  (story #1124, issue #1288).
- `CommitPacer`, for committing below the display rate without drifting off it.
- A `Frame Loop` sample — a `MonoBehaviour` that loads a `.dsb`, ticks it, hands
  each committed frame to `BrgPainter` and marks it drawn (story #1121, issue
  #1298). It needs a host project meeting R-E4, R-E5 and R-E6.
- The `BatchRendererGroup` painter, in three material classes — unlit-overlay,
  lit-opaque and lit-cutout (story #1122). It draws fills, both solid and
  gradient, corner radii, strokes, clips, per-node opacity and rotation. What it
  does **not** draw is reported by name through `PackDiagnostic` rather than
  listed here — P4 forbids a silent drop, and the list belongs where it cannot
  go stale. It was written out here until this entry, and text sat in it until
  story #1123, the first entry above.
- The three material classes' `.shader` files sit under
  `Runtime/Resources/Dashscene/`, one per class, and `BrgPainter` loads each
  with `Resources.Load<Shader>` by the shader's own declared name. They were
  under `Runtime/Shaders/` and resolved with `Shader.Find` until issue #1313,
  which measured that a player build strips a shader no scene and no material
  references — so the painter threw its R-E2 diagnostic in the one configuration
  a consumer ships. A host referencing one of these by asset path has to follow
  the move.
- `Runtime/Shaders/Sdf.hlsl`, generated from
  `crates/dashscene-gpu/src/shaders/sdf.wgsl` by `naga` rather than ported by
  hand. The signed-distance, coverage and gradient math a Unity shader evaluates
  is the same compiled module the lean painter evaluates
  (`docs/specification/03-target-hardware-rules.md` R-T5). Do not edit it.
- A dependency on `com.unity.render-pipelines.universal`. The painter's shaders
  include URP's `Core.hlsl`, which is what reaches the DOTS instancing
  declarations a `BatchRendererGroup` needs.
- `.meta` files for every path Unity imports, without which a Git-URL package
  delivers nothing (R-E2), and a `unity` field declaring `6000.3` (R-E1).

### Changed

- **A stroke is drawn as a ring round its empty middle** (story #1504). On the
  ordered path the `DS_ONLY_STROKE` program draws four trapezoids, 24 vertices
  per instance, between the quad's edge and the hole that `stroke_hole_inset` of
  `Sdf.hlsl` reports, so no pixel of that hole is shaded. Every other program
  draws six vertices, and `DrawRouting.VerticesOf` gives the number. **A pixel
  of a stroke can change by 1 level of 255**, because its distance is now
  interpolated between other vertices. A pill or a circle gets no hole and is
  shaded over its whole quad as before. So is every stroke of a frame that is
  cut by material alone. A pixel of a stroke on the edge between two occlusion
  pieces of one rect can be missed or drawn twice where that edge is neither
  horizontal nor vertical on the render target: under a rotated
  `BrgPainter.DocumentToWorld`, a rolled camera, or a perspective view of a
  tilted sheet. `BrgPainter.OrderedRunAgreement` also returns the vertices of
  the stroke runs and of the others. The `BatchRendererGroup` path is unchanged.
- **The text program holds glyph code only** (story #1504). On the ordered path
  `DsKind` returns the glyph kind as a constant in all three clip states of
  `Text.shader`, and not only with `DS_ONE_CLIP_BOX`. The compiled programs then
  read no `_DsPaints` and sample `_DsAtlas` alone. No keyword changes, and the
  `BatchRendererGroup` path is unchanged. On a Mac, with Metal, three pixels on
  the edges of glyphs in the seven demo pictures change by 1 level of 255, and
  no frame of the render gate changes. The cause is inferred to be rounding in
  the shorter compiled program.
- **An `EdgeWidth` below 1e-4 is decided for the whole frame** (story #1504).
  `DrawRouting.CutRuns` cuts such a frame by material key alone, the last of its
  three cuts: its nodes are drawn with the general program, and its runs take
  the clip state of the document. A width of zero or less is a hard edge as
  before. On the ordered path, outside the clip loop, only the general program
  tests for it in the fragment stage. Such a frame costs more GPU time than one
  with a usual width, and a pixel on the edge of a single clip box can change in
  it, because the clip loop computes that edge.
- **On the ordered path the clip code follows the run and not the document**
  (story #1504). `DrawRouting.ClipStateOf` tests each instance on every
  `BrgPainter.Draw`, and an instance that lies fully inside its clip boxes is
  drawn by a material without clip code. The test takes the packed arrays and
  the current `EdgeWidth`, and anything it cannot decide keeps clip code, as
  does a clipped instance when that width is zero or less, or not greater than
  2^-16 of the largest coordinate among its quad, its clip box and its pivot.
  Rounding in the shader's distance grows with the coordinates, and half an edge
  width is the test's only margin against it. An instance that keeps it and
  names exactly one clip box draws with the local keyword `DS_ONE_CLIP_BOX`: the
  vertex stage reads the box and passes it in three more interpolant locations,
  and the fragment stage reads no table. One that names more has the loop over
  the boxes, `DS_HAS_CLIPS`. The two are one keyword group, which
  `UnlitOverlay.shader` and `Text.shader` declare, so `UnlitOverlay.shader` has
  192 keyword combinations and `Text.shader` 12. The general program takes the
  loop for one box as well, because its vertex stage has no storage buffer left.
  An overlay painter has twenty-three class materials, and every painter three
  text materials per atlas. `DrawRouting.CutRuns` also ends a run where the clip
  state changes. A frame that is cut by material alone, because of
  `DrawRouting.MostOrderedRuns` or of an `EdgeWidth` below 1e-4, takes the clip
  state of the document. `BrgPainter.ApplyKindSet` now sets `DS_HAS_CLIPS` on a
  lit painter's class material alone. `BrgPainter.EnabledKindSetKeywords` reads
  the general class material that the document's clip bit names, and
  `BrgPainter.OrderedRunAgreement` also counts the runs with the clip loop and
  those with the code for one clip box. A pixel on the edge of a single clip box
  can move by a level or two at an edge width near one pixel, and by more where
  the edge width is very small against the coordinates, because its position in
  the box is now interpolated after a division.
- **The ordered path computes in the vertex stage every shading value that is
  constant or linear over a quad** (story #1504): the radius clamp, a stroke's
  two limits, a gradient's local coordinate, a glyph's atlas coordinate, and the
  colour times the node's opacity. The fragment stage evaluates the rest and
  divides by no edge width outside the clip loop. An `EdgeWidth` of zero or less
  still gives a hard edge. A pixel on an anti-aliased edge or a glyph can move
  by a level or two, because a value is now interpolated after a division.
  `DsStripColour` takes the gradient strip's texel on both paths, and the early
  return for a plain fill is on the `BatchRendererGroup` path alone. An angular
  gradient takes a point within 1/64 of `EdgeWidth` of either axis of its handle
  frame as being on that axis, so such a point on the line where the gradient
  starts takes the first stop. The `BatchRendererGroup` path is unchanged.
- **The ordered path reads its tables in the vertex stage, once per vertex and
  not once per pixel** (story #1504). `DsVertex` loads the instance row and the
  two paint, stroke or glyph rows of its kind, so the fragment stage reads no
  storage buffer except the clip boxes. The vertex stage now reads up to four,
  which widens the OpenGL ES 3.x limit issue #1492 records: a device that
  exposes two or three there could draw this path before and may not now.
  `_DsGradientStrip` and `_DsAtlas` are declared `TEXTURE2D_FLOAT`, which
  removes the wrong anti-aliased edges seen on a Pixel 5 (issue #1509); a colour
  can move by a level or two. The compiled GLES text held a document coordinate
  at 16 bits in the temporary that takes the strip's sample. That the phone's
  Vulkan binary does the same is inference. `docs/design/android-toolchain.md`
  has the interim reading.

- **The overlay class and text draw in document order through a render-graph
  pass** (story #1448). `UnlitOverlay` nodes and every glyph run, in every
  painter, are drawn by `OrderedDrawPass`: one `DrawProcedural` per contiguous
  run of instances that share a material, in instance order, with no sorting
  key. `LitOpaque` and `LitCutout` nodes stay on `BatchRendererGroup`, and text
  materials are no longer registered with it. The package enqueues the pass
  itself, from `RenderPipelineManager.beginCameraRendering`, on game and scene
  cameras whose culling mask includes the document's layer, so a host adds no
  renderer feature. `UnlitOverlay.shader` and `Text.shader` gain a
  `DASHSCENE_PROCEDURAL` variant that reads each instance row from
  `_DsInstances`, a buffer uploaded by dirty range. The runtime assembly now
  references `Unity.RenderPipelines.Core.Runtime` and
  `Unity.RenderPipelines.Universal.Runtime`. The pass implements only the render
  graph path, so URP Compatibility Mode draws no overlay node and no text; this
  is read from the code, not measured. Two more consequences: an overlay node or
  a glyph now paints over every transparent object the scene draws, at any
  distance, where it used to be sorted among them; and the procedural variant
  reads a `StructuredBuffer` in the vertex stage, which OpenGL ES 3.x need not
  support, with no capability check (issue #1492). The reason for the change is
  draw order, and `docs/decisions/unity-painter-uses-brg.md` D1 records it;
  `docs/design/unity-csharp-host.md`, "Two draw paths", describes the pass.

- **`DS_ABI_VERSION` is 3, and this package refuses a library built for 2**
  (story #1450). `DsFrame` gained `Pieces`, every rect cut into the
  sub-rectangles no later opaque core covers, and `FrameLease` validates its
  stride against `Piece` in `Runtime/BoundaryB.cs` like every other array. The
  package also declares `ds_runtime_set_aa_band`, which sets how far inside an
  opaque core the cut stops, and wraps it as `DashsceneRuntime.SetAaBand`. The
  libraries under `Runtime/Plugins/` are rebuilt at ABI 3.
- **`PaintGlobals` is gone; its five names are now members of
  `PaintMaterialProperties`.** Nothing the painter binds is process-wide any
  more, so the class that named the global buffers has no subject. A host
  referencing `PaintGlobals.Paints` renames it to
  `PaintMaterialProperties.Paints`; the string values are unchanged.

### Fixed

- **Two painters in one process no longer shade from one paint heap.**
  `BrgPainter` bound `_DsPaints`, `_DsClipBoxes`, `_DsStrokes`, `_DsGlyphs` and
  the `_DsGlobals` scalars with `Shader.SetGlobalBuffer` and
  `Shader.SetGlobalVector`, both process-wide, so the last painter to draw
  supplied the gradients, strokes and clip boxes every painter's fragments read.
  It binds them on the materials it registered itself instead, and the
  constructor warning that told a host to "draw one document per process" is
  gone with the constraint it reported — **a second painter in one process is
  now a supported configuration** (issue #1297). All four shipped shaders gained
  a `_DsGlobals` entry in their `Properties` blocks, and the three that lacked
  one gained `_DsCutoff`: a `UnityPerMaterial` member a pass reads and the
  property section does not declare makes the pass SRP-Batcher-incompatible, and
  a `BatchRendererGroup` refuses every draw command that uses it. `_DsGlobals`
  is read by every class and was measured doing exactly that; `_DsCutoff` is
  read by one and drew all the same without its entry, and is declared
  everywhere rather than resting on an explanation no run measured.
- **The manifest no longer says the painter draws no text.** `package.json`'s
  `description` — what a UPM registry listing shows — still said the painter
  draws "no shadows, blurs, images or text" after story #1123 had landed the
  text seam. It now points at this package's README and at `PackDiagnostic`
  instead of carrying a list of its own (issue #1325).
- **The R-E5 warning no longer fires on a correctly configured host.**
  `BrgPainter` read `GraphicsSettings.useScriptableRenderPipelineBatching` in
  its constructor, and URP assigns that global inside its own pipeline
  instance's constructor — which Unity runs at the first render, after the
  `Awake` of the first frame where a host builds a painter. The global was
  therefore `false` in every process that had not yet rendered, whatever the
  project was set to. The read now happens in `Draw`, guarded on
  `RenderPipelineManager.currentPipeline`, and is decided once per pipeline
  instance rather than once per painter — so a host that switches to an asset
  with the batcher off is told (issue #1317).
- **Rung 3 is reported rather than selected silently.** Where
  `BatchRendererGroup.BufferTarget` answers
  `UnsupportedByUnderlyingGraphicsApi`, the painter took
  `BrgRung.InstancedWithoutBrg`, built no group and drew nothing, logging
  nothing — while R-E6's default produces a blank frame that Unity itself names
  on every frame. The two were indistinguishable from the console, and reading
  `Rung` was the only way to tell them apart. The constructor now warns on that
  arm (issue #1326).
