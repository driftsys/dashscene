# com.driftsys.dashscene

The C# side of dashscene.

**This package draws a subset of the document, and it ships the library that
draws it.** The `BatchRendererGroup` painter landed at story #1122; the native
library travels inside the package under `Runtime/Plugins/`, so an install
resolves it with nothing to build — on **macOS arm64 and Android arm64**, which
are the two platforms that ship. On any other platform the first call still
raises `DllNotFoundException`.

**One case needs saying because Unity's default produces it**: a macOS _player_
built for the universal `x64ARM64` architecture gets no library at all. Unity
copies nothing rather than failing the build, and the player raises
`DllNotFoundException` on its first call. Build a macOS player for Apple silicon
only. That is a supported configuration rather than a limitation awaiting a fix:
this package ships arm64 for macOS because the editor that consumes it is itself
arm64-only.

[R-E21](../../docs/specification/07-embedding-and-distribution.md) is the
requirement that governs which ones ship.

**What the painter draws:** fills, both solid and gradient; corner radii;
strokes; clips; per-node opacity and rotation; and text, as MSDF quads sampled
from the atlas a glyph run names — call `DashsceneRuntime.ReadAtlases` after
each load and hand the result to `BrgPainter.SetAtlases`. **What it does not:**
shadows, layer blurs, backdrop blurs, image fills, baked vector nodes and
render-target groups. Every one of those is reported by name through
`PackDiagnostic` rather than skipped quietly. A backdrop blur is the one that is
not merely unbuilt: it reads what the painter itself composited, and a Unity
host's target also holds the engine's own scene.

What is here:

- `Runtime/BoundaryB.cs` — the value types that cross boundary B, declared so a
  painter written against them agrees with the Rust side byte for byte.
- `Runtime/Native.cs` — the C ABI's entry points, as
  `crates/dashscene-ffi/include/dashscene.h` declares them.
- `Runtime/DocumentRange.cs` — where a `.dsb` is, when it does not begin a file.
  On Android that is a byte range inside `base.apk`.
- `Runtime/DashsceneRuntime.cs`, `DashsceneException.cs`, `FrameLease.cs` — the
  host: version negotiation, runtime lifetime, document load, the tick, and the
  committed frame under a lease.
- `Runtime/CommitPacer.cs` — committing below the display rate without drifting
  off it. In `Runtime/` rather than in the sample because no CI job compiles a
  sample, and this carries a numeric claim worth gating.
- `Runtime/ThreadCostMath.cs`, `ThreadCostAccumulator.cs` — the thread-time
  line's arithmetic and its sampling window. In `Runtime/` for `CommitPacer`'s
  reason, and `unity/ffi-check` executes both.
- `Runtime/Engine/DashsceneThreadCost.cs` — the five `ProfilerRecorder` counters
  those two report over: what the frame-cost line excludes by construction,
  which is the culling callback, the render thread's encode and a Canvas
  rebuild.
- `Runtime/GpuTimeAccumulator.cs` — the GPU-time line and its sampling window,
  over `ThreadCostMath`'s arithmetic. In `Runtime/` for `CommitPacer`'s reason,
  and `unity/ffi-check` executes it.
- `Runtime/Engine/DashsceneGpuTime.cs` — the `FrameTimingManager` reading that
  line reports: the GPU's own time for a frame, read on every frame whether or
  not the host drew.
- `Runtime/PaintHeap.cs`, `PaintProperties.cs`, `PaintBindings.cs`,
  `FramePacker.cs`, `PackDiagnostics.cs` — the half of the painter that decides
  what the picture is: the heap layout, the per-instance and per-material
  binding names, the packing of the committed tables into instances, and what
  was skipped. Engine-independent, so it compiles under netstandard2.1 like
  everything else at this level.
- `Runtime/DrawRouting.cs`, `PainterRegistry.cs` — which draw path each instance
  takes, the runs the ordered path draws with their material keys, shader
  programs and clip states, the test that an instance needs no clip code, the
  bound on how many a cut by shader program and clip state may give, the ordered
  buffer's capacity and its interleaved rows, and when the ordered pass
  subscribes. Engine-independent, and `unity/ffi-check` executes them;
  `BrgPainter` composes them and keeps only the engine calls.
- `Runtime/Plugins/` — the native libraries the host loads, one per platform
  that ships: `macOS/libdashscene_ffi.dylib` and `Android/libdashscene_ffi.so`,
  both arm64. Each carries a committed `.meta` declaring its platform and CPU,
  and **that `.meta` is the mechanism, not the folder name**: a package's path
  reaches no Unity path-inference rule, so a library without one is Editor-only
  and silently absent from every player build
  ([the-native-library-ships-inside-the-unity-package](../../docs/decisions/the-native-library-ships-inside-the-unity-package.md)).
- `Runtime/Engine/BrgPainter.cs` — the `BatchRendererGroup` itself: the buffer
  target and its rung, the instance upload, the batches and the culling
  callback. **Everything under `Runtime/Engine/` references `UnityEngine`**,
  which is why that directory is one level down: `unity/package-compat` has no
  Unity reference assemblies, so R-E10's netstandard check cannot compile any of
  it and a Unity editor checks it instead
  ([r-e10-is-checked-in-two-halves](../../docs/decisions/r-e10-is-checked-in-two-halves.md)).
- `Runtime/Engine/OrderedDrawPass.cs` — the render-graph pass that draws the
  overlay class and text in document order. The package enqueues it on game and
  scene cameras itself, so a host adds no renderer feature. It implements only
  the render-graph path, so a project in URP Compatibility Mode draws no overlay
  node and no text; this is read from the code, not measured
  ([Two draw paths](../../docs/design/unity-csharp-host.md#two-draw-paths-story-1448)).
  Its shading reads up to four `StructuredBuffer`s in the vertex stage, which
  OpenGL ES 3.x need not support, and the painter checks no such capability, so
  a GLES device may draw no overlay node and no text (issue #1492). Every class
  also reads `_DsExtents`, the occlusion pieces' quads, in the vertex stage
  (story #1450), so on such a device the lit classes may draw nothing too.
- `Runtime/Resources/Dashscene/` — the `.shader` files: one per material class,
  and the text shader beside them, which is not a class. **They sit in a
  `Resources` folder because a player build strips a shader that no scene and no
  material references** — the painter loads each with `Resources.Load<Shader>`
  by the shader's own declared name, so the name doubles as the path and there
  is no second constant to drift. Issue #1313 is the run that measured the
  alternative failing.
- `Runtime/Shaders/` — the shading those four include, and `Sdf.hlsl`. An
  `.hlsl` is not loaded at run time, so it needs no `Resources` folder.
  **`Sdf.hlsl` is generated** from the lean painter's WGSL shader library by
  `naga` and must not be edited: the point is that both painters evaluate one
  compiled module rather than two ports of one file.
- `Samples~/Showcase/` — the demonstration: the three corpus showcase scenes and
  several documents from a manifest in `StreamingAssets`, walked with the arrow
  keys, with the rung, the instance count and every construct the painter
  refused reported on screen. Space runs a scene's own variant switch where it
  declares one. `just unity-demo` builds a player over it. The scenes need a
  native producer the shipped library does not carry, so a build without the
  `DASHSCENE_DEMO_PRODUCER` define draws the documents alone.
- `Samples~/FrameLoop/` — a `MonoBehaviour` driving all of it from
  `Time.deltaTime`. It is a sample rather than `Runtime/` code because R-E10
  requires every type under `Runtime/` to compile against netstandard2.1 and
  names `unity/package-compat` as the check; that project has no Unity reference
  assemblies, so a `MonoBehaviour` there fails R-E10's own check.
  `Runtime/ Engine/` is the other answer to the same problem, for code that is
  not a sample.

**The runtime is thread-affine and has no finalizer.** It is reachable only from
the thread that created it, and `Dispose` must run there too — a finalizer runs
on the GC's thread, where `ds_runtime_free` answers `DS_WRONG_THREAD` and the
runtime leaks with nothing reported.

## What checks the declarations

Each check asks a different question and none subsumes another. `just unity-abi`
runs the first two below, `just unity-ffi` the third and `just test` the fourth
— all four run on any pull request whose diff is not documentation-only, and
**none of those four needs a Unity editor**. Three do need one and therefore run
on no CI runner: `just unity-editor`, the only thing that compiles a Unity
`.shader` without building a player and the one whose purpose is to compile
`Runtime/Engine/`; `just unity-conformance`, which evaluates the committed
layer-2 probe table through the generated `Runtime/Shaders/Sdf.hlsl` on a real
graphics device (issue #1312) and is the only one here that reads a shader's own
computed values back and compares them against a committed table; and
`just unity-render`, which builds a player and draws a document through the
painter, so it runs shader code too and reads pixels.

`unity/package-compat` compiles `Runtime/` **minus `Runtime/Engine/`** against
**netstandard2.1**, which is what Unity's default API compatibility level
accepts — R-E10. `unity/abi-check` cannot stand in for it: that project targets
`net10.0`, a strict superset, so it accepts declarations Unity would refuse.

`unity/ffi-check` **loads a `dashscene-ffi` cdylib and calls it.** (`abi-check`
executes too, against `dashpaint-abi`; `package-compat` is the one that only
compiles.) It looks up every declared entry point (.NET binds a `DllImport`
lazily, so one nothing calls would otherwise be checked by nothing), performs
R-E16's version handshake, produces each status from a real call rather than
reading the header, and compares every one of a frame's `DsSlice::stride` values
against this package's row sizes, which is R-E17.

It also builds more libraries beside it, each exporting less than this package
calls, and drives the package against each in its own `AssemblyLoadContext`.
That is the one failure a version number cannot report: adding an entry point
does not move `DS_ABI_VERSION`, so a package newer than the library it loads
agrees on the version and then fails where .NET binds the import. Every entry
point but `ds_abi_version` turns that into `DashsceneSymbolMissingException` —
an issue #1308 defect if it does not, and `Runtime/Native.cs` is where the
translation lives. That one is the version read itself, so its absence has no
version to report and is handed back as it arrived. `Dispose` is the one place
the refusal is recorded rather than thrown, because it runs during unwinding.

`unity/abi-check` compiles **this package's own `BoundaryB.cs`**, builds
`crates/dashpaint-abi` as a dynamic library, and compares every type against
what the Rust build reports — member by member, matched by name.

It catches anything wrong with **this file**: a member added, removed, renamed,
moved or widened, including two same-width members exchanged and an enum that
lost its `: byte`.

Two things it does not catch, both measured rather than reasoned about:

- A member whose C# type has the right size and the wrong meaning — `uint`
  declared as `float`.
- A member added to the **Rust** type that fits inside padding already there, so
  no size and no offset moves. `abi_surface!`'s member lists are hand-written,
  which is what left that open until issue #1252 closed it: `abi_surface!`
  rebuilds each type from its declared members, so an unlisted one fails the
  build.

`unity/abi-check/Program.cs` states both.

## What a consumer must satisfy

Story #1125's spike settled the questions a consumer will ask — the distribution
form, the minimum Unity version, the render pipeline, the scripting backend, the
API compatibility level, and where the native library sits per platform. They
are requirements now, in
[`../../docs/specification/07-embedding-and-distribution.md`](../../docs/specification/07-embedding-and-distribution.md),
with the reasoning in the three records
[`../../docs/decisions/README.md`](../../docs/decisions/README.md) lists under
story #1125.

Story #1121 closed the ones about this package's own contents — the `.meta`
files, the `unity` field, `allowUnsafeCode`, and the two the host owes the ABI.
**What remains unmet is about a release rather than about this directory**: the
git tag that names one. The native library is here since story #1334 and R-E21
is met. R-E18 is that tag. R-E3 needs it too and needs one thing more — nothing
records which commit either binary was built from.

Read
[the requirements file](../../docs/specification/07-embedding-and-distribution.md)
for the current set. This is a pointer and not a census — an enumeration here is
a second place for the status to go stale, and it already had been.

## Licence

Apache-2.0. `LICENSE` and `NOTICE` travel with the package because §4 of that
licence requires both to.

**`LICENSE`, not `LICENSE.md`**, which is what UPM conventionally expects. The
repository formats every tracked Markdown file with `prim`, and on the `.md`
name it rewrites 325 lines of the licence text. The extensionless name is what
the Rust crates already carry for the same reason.
