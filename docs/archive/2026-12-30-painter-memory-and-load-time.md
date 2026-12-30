# Memory and load time of the Unity painter against the faithful Canvas

    status    IMPLEMENTED, design of 2026-12-30 for story #1525. Every ruling here is the
              session's unless a sentence names the owner.
    scope     `Samples~/Showcase`, one read-only property pair on `BrgPainter`,
              a new script under `measure/android`, the gates in
              `unity/package-gate`, one Pixel 5 session, and the records in
              section 7
    Satisfies: none; the story asks for a reading, not for a requirement

## 1. Intent and why

The Canvas comparison reads the cost of a frame only. The design claims that the
painter also needs less memory and loads faster, because the Canvas bakes one
texture per distinct shape and the painter bakes none. Nobody has measured it.

The result is two tables, for `surfaces`, `typography` and `layout`, each cell a
renderer's value minus the value of `-renderer none`. Whether the two quantities
enter the decision record's comparison is the owner's ruling, not this story's.

## 2. What prevents a correct reading today

1. **`-renderer` starts with a painter.** `DashsceneShowcase.Awake` builds a
   `BrgPainter` and shows its first entry, and `DashsceneCanvasBaseline`
   destroys it afterwards. So `canvas` and `none` start with the painter's
   shaders, and memory that the allocators keep, already loaded, and `painter`
   loads its first entry with warm shaders. Frames read later are not affected.
2. **Every launch shows entry 0 first.** `typography` and `layout` are reached
   through the entries before them, whose memory can remain.
3. **An entry is shown in `Awake`**, so its load is mixed with Unity's start.
4. No line reports load time or the bytes that a renderer created.

## 3. The player

- Under `-renderer`, `DashsceneShowcase.Awake` builds no painter and shows no
  entry. It still saves the camera framing and writes its start-up lines.
- `-load-entry <n>`, with `-renderer`: the player draws the empty floor for
  three seconds, shows entry `n` (from 0) once from `Update`, and stays on it. A
  missing or invalid number, a value past the last entry, or the argument beside
  `-judge` or `-cycle` is refused through `Fail`.
- Four lines are written once per load, in the invariant culture:
  - `[showcase] load request <label>: renderer <r>, t <ns>`
  - `[showcase] load extent: <w>x<h>`
  - `[showcase] load <label>: runtime <ms>, renderer <ms>, bake <ms> (<n>), draw <ms>, present <ms>`
  - `[showcase] created <label>: textures <bytes> (<n>), buffers <bytes> (<n>), font atlases <bytes> (<n>)`

| Term       | Painter                                                              | Canvas                                       | None     |
| ---------- | -------------------------------------------------------------------- | -------------------------------------------- | -------- |
| `runtime`  | runtime made, scene built                                            | the same                                     | 0        |
| `renderer` | constructor and `SetAtlases`                                         | `BuildCanvas`, `bake` included               | 0        |
| `bake`     | 0, count 0                                                           | `CanvasSprites.Rasterise`, readback included | 0        |
| `draw`     | tick, first `Draw`                                                   | tick, first `Apply`, `RefreshText`           | 0        |
| `present`  | request to `cpuTimePresentCalled` of the frame that made the request | the same                                     | the same |

`t` is `Stopwatch` converted to nanoseconds. The frame is matched by
`FrameTiming.frameStartTimestamp`, not by taking the latest timing. If the
timings cannot name the frame, the line says `present unread`; it never carries
another frame's value.

The table adds `rest`: `present` minus `runtime`, `renderer` and `draw`. It holds what no timer covers: a little work before the first draw call, and all the work after `Update`, which is for the Canvas the parsing of most texts, their
glyphs and meshes, and every batch; for the painter its culling callback; and
for all three the camera, the creation of GPU programs by the graphics driver,
and the wait for the frame's submission. No line separates these. So the sum of
the named terms is not a renderer's load cost, and `present` is.

The bytes are computed from extents, formats and strides of the objects that the
renderer created, not from Unity's memory profiler, after the loaded frame has
rendered. The painter answers them from `BrgPainter` (atlas sheets, gradient
strip, every `GraphicsBuffer`); the Canvas from its `CanvasSprites` and from the
TextMeshPro atlases it draws with. Unity owns the Canvas's vertex and index
buffers and reports no size for them: the line says `buffers uncounted`.

## 4. The session

- One release player of one commit, on the Pixel 5, 2340x1080 rotated, Wi-Fi
  off, `-pulse 0`. The rules are written before the first timed launch.
- 45 launches: three scenes, three renderers, five rounds, the order of the
  renderers rotated between rounds. One launch of each of the nine runs first
  and is reported apart: it can hold the compilation of shader programs that a
  later launch reads from a cache. The player is installed again before the
  nine, and the app's data stays, so they are not launches with every cache
  empty. `surfaces` runs first, so the first launches of `typography` and
  `layout` can use programs that it compiled.
- Per launch: the four lines; `dumpsys SurfaceFlinger --latency` of the player's
  layer directly after the load, as an independent reading of the first
  presented frame; `dumpsys meminfo` ten seconds after the load.
- A launch is refused, and retaken, when a line is missing, the readback names
  another renderer, entry or extent, or the process id changed.
- A table reports the mean of the five differences and their range. A difference
  smaller than the range is reported as not separable.

## 5. Alternatives considered

- **Reading typography and layout through `-cycle`.** Rejected: section 2.2.
- **A throwaway patched player.** Rejected: the story asks for the player that
  the comparison uses, and a later reading would need the patch again.
- **`Profiler.GetRuntimeMemorySizeLong` for the bytes.** Rejected: its answer in
  a release player is not established, and it does not cover the buffers.
- **Clearing the app's data before every launch**, to read a cold start.
  Rejected here: it measures shader compilation, a different question. The nine
  first launches show whether that question is worth a story.

## 6. Verification

- Gates over the sample's text, each with a mutation that fails it: no painter
  and no `Show` under `-renderer`; every `GraphicsBuffer` and `Texture2D` field
  of `BrgPainter` is in the count; the refusals; the frame match.
- `just unity-demo 6000.3.23f1 compare` is unchanged: pictures and census.
- A test of the script against recorded text fixtures, with no device.
- On every launch, `present` against SurfaceFlinger. Its frames after the
  request are first the ones that were already queued, at most four periods, and
  then none until the loaded frame. Another frame in between, or none within
  four periods after `present`, refuses the launch. The table also reports `shown`, the time to the display of the loaded frame, as the renderer's own value. In a load shorter than four periods, which only `none` has, a queued frame can also be shown after `present`, and nothing in the dump tells it from the loaded one, so `shown` is not read there.

## 7. Records

`docs/design/unity-csharp-host.md` (the arguments, the measured values and their
limits), `docs/design/android-toolchain.md` (the session), the archive with logs
and script, the package's changelog, and the **project-gates** skill if a recipe
changes. The decision record changes only if the owner rules that it does.

## 8. Limits known before the reading

Three small scenes, one device, one extent. Android's proportional set size
divides shared pages by the number of processes that hold them, so it moves with
what else runs. Each renderer's fonts and atlases differ, and both are counted.

A renderer's figure is its difference from `none`. That has three consequences:

- `none` waits for a free buffer behind the frames already queued, which a long
  load probably does not. In the trial its `present` was 28 ms with no work
  done, so the `present` and `rest` differences can be up to about that much too
  low. The painter and the Canvas are affected alike.
- `none` creates no runtime and no scene, so both renderers' memory differences
  include them.
- The player runs on Vulkan, so the renderers differ in `Gfx dev` and not in
  `GL mtrack`. `Graphics` includes both.
