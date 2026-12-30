// One player, two renderers and a floor: the painter beside a faithful uGUI
// Canvas over the same document, on one key.
//
// Story #1444, D3 of
// `docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`.
//
// **Why this component draws through the painter as well as the Canvas.** D3's
// own argument is that a comparison built on two harnesses is between the
// harnesses rather than between the renderers — the trap issue #1347's body
// names. So the entry walk, the pacer, the settle decision, the capture and the
// `drew` line are written once here and the renderer is the only term that
// changes. `DashsceneShowcase` supplies the original document framing. This
// component is inert until `-renderer` is passed, and takes the scene over then.
//
// **`-renderer none` is D3's floor**: the camera, the clear and nothing else. Its
// readings are the empty scene's, taken in the same player.
// The showcase is removed before its Update runs. Under -renderer its Awake
// saves framing and reports the census without constructing a painter.
//
// **Attached at `AfterSceneLoad` rather than placed in the scene.**
// `unity/demo/DemoBuild.cs` builds the scene with one `DashsceneShowcase` on one
// object and belongs to another lane, so this component adds itself to that
// object instead. The consequence is that the showcase's `Awake` HAS already run
// when this one does — it has read the manifest and written the census — which
// is why the census below is written only when this component takes over.

using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using Driftsys.Dashscene;
using Unity.Profiling;
using UnityEngine;
using UnityEngine.Rendering;
using Stopwatch = System.Diagnostics.Stopwatch;

namespace Driftsys.Dashscene.Samples
{
    [DefaultExecutionOrder(-100)]
    [DisallowMultipleComponent]
    public sealed class DashsceneCanvasBaseline : MonoBehaviour
    {
        /// Which renderer draws the entries.
        public enum Renderer
        {
            /// The Unity painter, through `BrgPainter`.
            Painter,

            /// A faithful uGUI Canvas, through `CanvasScene`.
            Canvas,

            /// Neither: the camera, the clear and nothing else. D3's floor.
            None,
        }

        /// The renderer `-renderer painter|canvas|none` names.
        ///
        /// **An unrecognised value is the painter**, which is the value a run
        /// with no argument at all takes: this parses a switch rather than
        /// validating one, and [`Requested`] is what says whether the switch was
        /// there.
        public static Renderer FromArguments(string[] args)
        {
            for (var i = 0; i + 1 < args.Length; i++)
            {
                if (args[i] == "-renderer")
                {
                    return args[i + 1] == "canvas"
                        ? Renderer.Canvas
                        : args[i + 1] == "none"
                            ? Renderer.None
                            : Renderer.Painter;
                }
            }
            return Renderer.Painter;
        }

        /// Whether this launch asked for a renderer at all.
        ///
        /// Without it the showcase runs as it always has, which is what keeps
        /// `just unity-demo run` a demonstration rather than a harness.
        public static bool Requested(string[] args)
        {
            return Array.IndexOf(args, "-renderer") >= 0;
        }

        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
        private static void Attach()
        {
            if (!Requested(Environment.GetCommandLineArgs()))
            {
                return;
            }

            var showcase = FindAnyObjectByType<DashsceneShowcase>();
            if (showcase == null)
            {
                Debug.LogError(
                    "[dashscene] -renderer was passed and this scene carries no "
                    + "DashsceneShowcase to take over from. unity/demo/DemoBuild.cs is what "
                    + "puts one there.");
                return;
            }

            showcase.gameObject.AddComponent<DashsceneCanvasBaseline>();
        }

        /// The scripted pulse's period when `-pulse` is not passed.
        private const float PulseSeconds = 2.5f;

        /// The period `-pulse <seconds>` names, or [`PulseSeconds`] without it.
        /// Zero never pulses. A judged run does not read it: it pulses on its own
        /// frame count, `JudgePulses`.
        private float _pulseSeconds = PulseSeconds;

        /// The dt every tick is driven with under `-judge`.
        ///
        /// **`Time.captureDeltaTime`, not a constant passed to `Tick`.** A spring
        /// in flight is a function of the time that has passed, so two launches
        /// at different frame rates photograph two different pictures — and the
        /// comparison would then measure the machine's load. Setting the capture
        /// delta makes `Time.deltaTime` exactly this on every frame of both runs.
        private const float JudgeDelta = 1.0f / 60.0f;

        /// Frames each entry is held for under `-judge`, before it is
        /// photographed and between two of its pulses.
        ///
        /// 1.5 seconds of scene time at [`JudgeDelta`]: long enough for a
        /// scripted pulse's spring to settle. The timed pulse does not run.
        private const int JudgeFrames = 90;

        /// The scripted pulses a judged scene takes after its first photograph,
        /// [`JudgeFrames`] apart, and before its final photograph.
        ///
        /// Four, because every showcase scene is back at its first state then: an
        /// element that a pulse hid or moved is drawn as it was, through what
        /// `CanvasScene.Apply` did to it on the way.
        private const int JudgePulses = 4;

        /// The pulse after which a changed picture and census are taken.
        /// `layout` hides a node with it.
        private const int HidingPulse = 1;

        /// `CANVAS_FIXTURE` of `unity/demo-producer`, a scene that is judged and
        /// that no other run lists.
        private const int FixtureScene = 1000;

        private int _loadEntry = -1;
        private bool _loadRequested;
        private float _loadAfter;
        private long _requestTicks;
        private long _runtimeTicks;
        private long _rendererTicks;
        private long _drawTicks;
        private long _drawDoneTicks;
        private long _bakeTicks;
        private int _bakeCount;
        private CanvasText _canvasText;
        private bool _loadDrawn;
        private bool _loadFinished;
        private ulong _requestTimer;
        private ulong _previousUpdateTimer;
        private ulong _matchedStart;
        private ulong _matchedPresent;
        private readonly FrameTiming[] _loadTimings = new FrameTiming[16];

        private static double Milliseconds(long ticks) => ticks * 1000.0 / Stopwatch.Frequency;

        private Renderer _renderer;
        private DashsceneRuntime _runtime;
        private BrgPainter _painter;
        private CanvasScene _scene;
        private CanvasSprites _sprites;
        private Canvas _canvas;
        private Camera _camera;
        private CommitPacer _pacer;
        private readonly DashsceneFrameCost _frameCost = new DashsceneFrameCost();

        /// The thread-time instrument, whose terms are the ones the frame-cost
        /// line excludes by construction: the culling callback, the render
        /// thread's encode and a Canvas rebuild. D3 of
        /// `docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`,
        /// and `Runtime/Engine/DashsceneThreadCost.cs` states the definition
        /// term by term.
        ///
        /// **Both renderers push it**, which is the whole reason this component
        /// carries it: the Canvas rebuild the instrument watches happens on one
        /// side and not the other, and a term measured only on the painter's
        /// side is not a comparison.
        private readonly DashsceneThreadCost _threadCost =
            new DashsceneThreadCost(Environment.GetCommandLineArgs());

        /// The GPU-time instrument. Built in `Awake` and not here, because Unity
        /// refuses many of its calls from a component's field initializer.
        private DashsceneGpuTime _gpuTime;

        /// The showing entry's [`Label`], composed once per entry: the GPU-time
        /// push runs on settled frames too, and a judged run with
        /// `-no-frame-cost` fails when a settled frame allocates.
        private string _entryLabel;

        /// The one decision this loop makes per frame, shared with every other
        /// host loop in the package rather than written again here.
        private readonly SettleLoop _settle = new SettleLoop();

        private readonly List<ShowcaseEntry> _entries = new List<ShowcaseEntry>();
        private string[] _sceneNames = Array.Empty<string>();
        private int _index;
        private ulong _phase;
        private float _sincePulse;
        private float _sinceSwitch;
        private float _cycleSeconds;
        private bool _reported;
        private bool _failed;
        private bool _announced;
        private readonly HashSet<int> _drawnEntries = new HashSet<int>();
        private bool _quitWhenEveryEntryHasDrawn;

        private uint _builtWidth;
        private uint _builtHeight;
        private float _documentSize;
        private Vector3 _documentCameraPosition;

        private string _judgeDirectory;
        private int _framesOnEntry;
        private int _judgedPulses;
        private RenderTexture _target;

        /// The three run-time pins the judged run carries beside the pictures.
        ///
        /// A capture answers "does it draw the same thing"; these answer the
        /// three things a picture cannot show — that the Canvas touched only the
        /// dirty rows, that it rebuilt nothing at rest (rule 8), and that a
        /// settled frame allocates nothing.
        private ProfilerRecorder _batchBuilds;
        private int _skippedFrames;
        private int _rebuiltAtRest;
        private long _allocatedAtSettle = -1;
        private long _allocatedDelta;
        private bool _noFrameCost;

        private int SceneCount => _sceneNames.Length;

        private int TotalCount => SceneCount + _entries.Count;

        private bool IsScene(int index) => index < SceneCount;

#if DASHSCENE_DEMO_PRODUCER
        /// The producer's index of listed scene `index`.
        private static int SceneId(int index) => index < DemoScenes.Count ? index : FixtureScene;
#endif

        private void Awake()
        {
            var args = Environment.GetCommandLineArgs();
            _renderer = FromArguments(args);
            _loadRequested = Array.IndexOf(args, "-load-entry") >= 0;

            // Remove the showcase before its Update runs.
            var showcase = GetComponent<DashsceneShowcase>();
            var hasDocumentFraming =
                showcase.TryGetDocumentFraming(out _documentSize, out _documentCameraPosition);
            DestroyImmediate(showcase);

            // **Read before the first `Fail` this method can reach.** `Fail`
            // quits only while `_judgeDirectory` or `_loadRequested` is set, so a
            // refusal ahead of this read would leave a judged run up, drawing
            // nothing, forever. The run's own directory is made below, once the
            // arguments pass.
            _judgeDirectory = ArgumentAfter(args, "-judge");

            _camera = Camera.main;
            if (_camera == null)
            {
                Fail("there is no camera tagged MainCamera in this scene.");
                return;
            }
            // If the showcase stopped before saving framing, it showed no entry.
            if (!hasDocumentFraming)
            {
                _documentSize = _camera.orthographicSize;
                _documentCameraPosition = _camera.transform.position;
            }

            _pacer = new CommitPacer(0);
            _cycleSeconds = FloatAfter(args, "-cycle");
            _quitWhenEveryEntryHasDrawn = Array.IndexOf(args, "-quit") >= 0;
            // `DashsceneFrameCost.Push` builds a key string per push by design —
            // `entry + "@" + width + "x" + height` — and the instrument is not the
            // renderer under test, so the allocation pin is read in a run that
            // disarms it. The flag disarms the thread-cost push beside it for the
            // same reason: `DashsceneThreadCost.Push` builds a key the same way,
            // so a run reading the allocation pin has to be a run with both
            // instruments quiet. The GPU-time instrument stays armed in that
            // run and allocates only when its window closes, which no judged
            // run reaches: `JudgeFrames` is below `GpuTimeAccumulator.Sample`,
            // and each new entry and each judged pulse discards the window.
            _noFrameCost = Array.IndexOf(args, "-no-frame-cost") >= 0;

            // **Said once, at launch, rather than left as an absent line**, the
            // way `DashsceneShowcase` says it. `DashsceneThreadCost.Push`
            // returns null while the instrument is disarmed and the call site
            // below only logs when it is not null, so a run whose thread-cost
            // lines never appear would otherwise be indistinguishable from a
            // run too short to close a window — which is the fail-open shape
            // D3's thread-cost term exists to refuse.
            if (!_threadCost.Armed)
            {
                Debug.LogWarning($"[showcase] thread cost disarmed: {_threadCost.Reason}");
            }
            else if (_threadCost.UnrecordedCounters.Length > 0)
            {
                Debug.LogWarning(
                    "[showcase] thread cost counters this player cannot record: "
                    + _threadCost.UnrecordedCounters);
            }

            _gpuTime = new DashsceneGpuTime(args);
            if (!_gpuTime.Armed)
            {
                Debug.LogWarning($"[showcase] gpu time disarmed: {_gpuTime.Reason}");
            }

            // **`-pulse <seconds>` holds one state for a whole reading.** D1 of
            // `docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`
            // reads every scene at rest and during a transition, and a dump
            // spanning both describes neither. At the fixed 2.5 s period the
            // spring settles in about 1.5 s, and a `--latency` dump is 127
            // rows, about 2 s at 60 fps and longer at lower rates, so every
            // dump holds both. `0` never pulses, which is at rest; a period
            // shorter than the settle keeps a spring in flight. The readback is
            // round-trip formatted (`R`), so a small non-zero period never
            // prints as `0`.
            var pulse = PulseFromArguments(args);
            if (pulse == null)
            {
                Fail("-pulse takes a period in seconds, zero or more, and got '"
                     + ArgumentAfter(args, "-pulse") + "'.");
                return;
            }
            // `-judge` with no directory after it is refused too: it asked for a
            // judged run, and `_judgeDirectory` alone cannot say so.
            if (Array.IndexOf(args, "-pulse") >= 0 && Array.IndexOf(args, "-judge") >= 0)
            {
                Fail("-pulse and -judge do not combine: a judged entry is photographed "
                     + "after JudgeFrames, and a judged run pulses on its own frame count.");
                return;
            }
            _pulseSeconds = pulse.Value;
            Debug.Log($"[showcase] pulse: "
                      + (_pulseSeconds > 0.0f
                          ? "every " + _pulseSeconds.ToString("R", CultureInfo.InvariantCulture) + " s"
                          : "off"));

            var size = JudgeSizeFromArguments(args);
            if (size == null)
            {
                Fail("-judge-size takes <width>x<height>, both above zero, and got '"
                     + ArgumentAfter(args, "-judge-size") + "'.");
                return;
            }

            if (_judgeDirectory != null)
            {
                // Rule 8's own pin. `Canvas.BuildBatch` is the marker a uGUI
                // batch rebuild raises, and D3 names it beside
                // `Canvas.SendWillRenderCanvases` as what the thread-time
                // instrument watches; this reads it locally, because the pin is
                // a property of THIS run rather than a reading to report.
                _batchBuilds = ProfilerRecorder.StartNew(
                    ProfilerCategory.Render, "Canvas.BuildBatch");
                Time.captureDeltaTime = JudgeDelta;
                _judgeDirectory = Path.Combine(_judgeDirectory, Name(_renderer));
                Directory.CreateDirectory(_judgeDirectory);

                // A `-batchmode` player's screen is 640x480 whatever its
                // `-screen-width` says, so the extent of a judged run is an
                // argument of its own.
                PrepareRenderTarget(size.Value);
            }

            if (!ReadSceneTable() || !LoadManifest())
            {
                return;
            }

            if (TotalCount == 0)
            {
                Fail("nothing to show: the manifest lists no document and this build "
                     + "carries no showcase scene either.");
                return;
            }

            // The census `just unity-demo`'s `cycle` action reads to learn how
            // many entries to wait for. Written by whichever component is
            // driving, which under `-renderer` is this one.
            Debug.Log($"[showcase] entries: {TotalCount} ({SceneCount} scene(s), "
                      + $"{_entries.Count} document(s))");
            Debug.Log($"[showcase] renderer: {Name(_renderer)}");
            Debug.Log($"[showcase] graphics: {SystemInfo.graphicsDeviceType}, "
                      + $"{SystemInfo.graphicsDeviceName}");

            if (_loadRequested)
            {
                _quitWhenEveryEntryHasDrawn = false;
                if (!int.TryParse(ArgumentAfter(args, "-load-entry"), NumberStyles.None,
                        CultureInfo.InvariantCulture, out _loadEntry)
                    || _loadEntry < 0 || _loadEntry >= TotalCount
                    || Array.IndexOf(args, "-judge") >= 0 || Array.IndexOf(args, "-cycle") >= 0)
                {
                    Fail("-load-entry requires one valid entry index without -judge or -cycle.");
                    return;
                }
                _loadAfter = Time.realtimeSinceStartup + 3;
                return;
            }
            Show(0);
        }

        private void Update()
        {
            if (_failed || TotalCount == 0)
            {
                return;
            }

            var ready = true;
            if (_loadRequested)
            {
                ready = AdvanceLoad();
            }
            else
            {
                ReadInput();
                AdvanceOnItsOwn();
                PulseIfShowingAScene();
            }

            // Above every return a frame with nothing to draw takes, so a
            // settled scene and the empty floor are counted as a drawn frame is.
            var gpu = _gpuTime.Push(_index, _entryLabel, Screen.width, Screen.height);
            if (gpu != null)
            {
                Debug.Log($"[showcase] gpu time — {gpu.Line()}");
            }

            if (!ready) return;

            // **The floor reports a drawn entry, having drawn nothing.** The
            // `cycle` action's bound is the player's own "all N entries drew"
            // line, and `-renderer none` is one of the three renderers issue
            // #1444 asks that action to pass under — so an entry it showed and
            // deliberately did not draw is still an entry it reached.
            if (_renderer == Renderer.None)
            {
                if (!_reported)
                {
                    _reported = true;
                    _drawnEntries.Add(_index);
                    Debug.Log($"[showcase] drew {Label(_index)}: the empty floor");
                    AnnounceIfEveryEntryHasDrawn();
                }
                return;
            }

            if (_failed || _runtime == null
                || !_pacer.ShouldCommit(Time.deltaTime, out var dt))
            {
                return;
            }

            // The drawable, on every commit rather than every frame — this
            // sits below the pacer's early return, as `UpdateEdgeWidth` does
            // and for the same reason. Why it is polled at all is
            // `SettleLoop.NoteExtent`'s own remark.
            _settle.NoteExtent(Screen.width, Screen.height);

            try
            {
                var tickStart = Stopwatch.GetTimestamp();
                var advanced = _runtime.Tick(dt);
                var tickTicks = Stopwatch.GetTimestamp() - tickStart;

                // The settle decision, one class for both renderers and for
                // every other host loop in the package. It replaces the inline
                // skip this file landed with: `_reported` stood in for "the
                // first frame has drawn", and `SettleLoop` answers that from
                // the extent instead — the first `NoteExtent` above is a change
                // from the extent it starts at, so the first frame draws
                // whatever the tick reports.
                if (!_settle.ShouldDraw(advanced))
                {
                    _skippedFrames++;

                    // **Rule 8, read at rest.** A settled Canvas rebuilds
                    // nothing: every element the pulses move is on its own child
                    // canvas by now, and nothing is moving. A non-zero count here
                    // is a Canvas being given work the record says it is not
                    // given, which would make its CPU reading a measurement of
                    // this file's mistake.
                    if (_renderer == Renderer.Canvas && _batchBuilds.Valid
                        && _batchBuilds.LastValue > 0)
                    {
                        _rebuiltAtRest++;
                    }

                    // **Allocation, over settled frames only.** The first
                    // settled frame records the total and each one after it
                    // takes the difference, so a steady frame that allocates is
                    // visible as a non-zero delta rather than as a number that
                    // has to be interpreted.
                    var allocated = GC.GetAllocatedBytesForCurrentThread();
                    if (_allocatedAtSettle < 0)
                    {
                        _allocatedAtSettle = allocated;
                    }
                    else
                    {
                        _allocatedDelta = allocated - _allocatedAtSettle;
                    }
                    return;
                }

                var first = !_reported;
                var drawStart = Stopwatch.GetTimestamp();
                using (var frame = _runtime.AcquireFrame())
                {
                    if (_renderer == Renderer.Painter)
                    {
                        _painter.Draw(frame);
                    }
                    else
                    {
                        _scene.Apply(frame.Frame);

                        // **Rule 5's own pin.** The scan in `canvas_baseline.rs`
                        // holds `Apply` to one loop over the dirty set; this
                        // holds the loop to having actually walked it. A scan
                        // cannot see a loop that runs zero times, and a Canvas
                        // that applied nothing would draw the right picture for
                        // every frame after the first and cost nothing to do it.
                        var dirty = frame.Frame.Dirty.CountAsLong;
                        if (_scene.AppliedLastFrame != dirty)
                        {
                            Fail($"the canvas applied {_scene.AppliedLastFrame} row(s) "
                                 + $"and the frame's dirty set holds {dirty}.");
                        }
                    }

                    frame.MarkDrawn();
                }
                if (_renderer == Renderer.Canvas)
                {
                    _scene.RefreshText(_runtime);
                }
                var drawTicks = Stopwatch.GetTimestamp() - drawStart;

                if (first)
                {
                    if (_loadRequested) RecordFirstDraw(tickTicks + drawTicks);
                    _reported = true;
                    _drawnEntries.Add(_index);
                    ReportDrew();
                    AnnounceIfEveryEntryHasDrawn();
                }

                if (_noFrameCost)
                {
                    return;
                }

                var cost = _frameCost.Push(
                    Label(_index), Screen.width, Screen.height, tickTicks, drawTicks);
                if (cost != null)
                {
                    Debug.Log($"[showcase] frame cost — {cost.Line()}");
                }

                // **Directly after the frame-cost push, on drawn frames only.**
                // Both instruments then cover the same frames, so the two lines
                // of one run can be read together — which is the whole point of
                // a term that includes what the other excludes. A recorder's
                // `LastValue` moves once per Unity frame, so one push here is
                // one reading. Issue #1465 holds what is still owed beside this.
                var thread = _threadCost.Push(Label(_index), Screen.width, Screen.height);
                if (thread != null)
                {
                    Debug.Log($"[showcase] thread cost — {thread.Line()}");
                }
            }
            catch (DashsceneException e)
            {
                Fail($"frame failed: {e.Message}");
            }
            catch (Exception e)
            {
                // **Broader than the showcase's four catches, and deliberately.**
                // `CanvasScene.Apply` indexes the paint tables by the indices a
                // rect names, where `FramePacker.PackRect` bounds-checks each one
                // and skips the rect. A span index throws rather than reading
                // native memory, so a corrupt row is memory-safe here — but the
                // exception is not a `DashsceneException`, and without this it
                // would escape before `MarkDrawn`, leaving the same dirty rows to
                // throw again on every frame with nothing reported and no run
                // ever ending.
                Fail($"the frame threw: {e.GetType().Name}: {e.Message}");
            }
        }

        private bool AdvanceLoad()
        {
            if (!_loadFinished) FrameTimingManager.CaptureFrameTimings();
            if (_requestTicks == 0)
            {
                var now = Stopwatch.GetTimestamp();
                var timer = (ulong)(now
                    * ((double)FrameTimingManager.GetCpuTimerFrequency() / Stopwatch.Frequency));
                if (Time.realtimeSinceStartup < _loadAfter)
                {
                    _previousUpdateTimer = timer;
                    return false;
                }
                _requestTicks = now;
                _requestTimer = timer;
                Debug.Log(FormattableString.Invariant(
                    $"[showcase] load request {Label(_loadEntry)}: renderer {Name(_renderer)}, t {(long)(_requestTicks * (1e9 / Stopwatch.Frequency))}"));
                Show(_loadEntry);
                _gpuTime.Reset();
                if (_failed) return false;
                if (_renderer == Renderer.None) RecordFirstDraw(0);
            }
            if (_loadDrawn && !_loadFinished) ReadLoadTiming();
            return true;
        }

        private void RecordFirstDraw(long ticks)
        {
            _drawTicks = ticks;
            _drawDoneTicks = Stopwatch.GetTimestamp();
            _bakeTicks = _sprites?.BakeTicks ?? 0;
            _bakeCount = _sprites?.BakeCount ?? 0;
            Debug.Log($"[showcase] load extent: {Screen.width}x{Screen.height}");
            _loadDrawn = true;
        }

        private void ReadLoadTiming()
        {
            var count = FrameTimingManager.GetLatestTimings((uint)_loadTimings.Length, _loadTimings);
            var later = false;
            for (var i = 0; i < count; i++)
            {
                var timing = _loadTimings[i];
                // A frame that began before the preceding Update cannot be the request frame.
                if (timing.frameStartTimestamp <= _requestTimer
                    && timing.frameStartTimestamp > _previousUpdateTimer
                    && timing.frameStartTimestamp > _matchedStart)
                {
                    _matchedStart = timing.frameStartTimestamp;
                    _matchedPresent = timing.cpuTimePresentCalled;
                }
                if (timing.frameStartTimestamp > _requestTimer) later = true;
            }
            var matched = later && _matchedStart != 0 && _previousUpdateTimer != 0
                && _matchedPresent >= _requestTimer;
            if (!matched && Milliseconds(Stopwatch.GetTimestamp() - _drawDoneTicks) < 5000)
                return;
            _loadFinished = true;
            var present = matched
                ? ((double)(_matchedPresent - _requestTimer) * 1000
                    / FrameTimingManager.GetCpuTimerFrequency()).ToString("F3", CultureInfo.InvariantCulture)
                : "unread";
            Debug.Log(FormattableString.Invariant(
                $"[showcase] load {_entryLabel}: runtime {Milliseconds(_runtimeTicks):F3}, renderer {Milliseconds(_rendererTicks):F3}, bake {Milliseconds(_bakeTicks):F3} ({_bakeCount}), draw {Milliseconds(_drawTicks):F3}, present {present}"));
            ReportCreated();
        }

        /// Read after the loaded frame has rendered: TextMeshPro gives a font's
        /// atlas its size in the canvas rebuild, which runs after `Update`.
        private void ReportCreated()
        {
            var textures = _painter != null ? _painter.CreatedTextures
                : _sprites != null ? _sprites.CreatedTextures : (0L, 0);
            var fonts = _canvasText != null ? _canvasText.CreatedAtlases() : (0L, 0);
            // Unity owns the Canvas's vertex and index buffers and reports no size.
            var buffers = _renderer == Renderer.Canvas ? "uncounted"
                : _painter != null
                    ? FormattableString.Invariant(
                        $"{_painter.CreatedBuffers.Bytes} ({_painter.CreatedBuffers.Count})")
                    : "0 (0)";
            Debug.Log(FormattableString.Invariant(
                $"[showcase] created {_entryLabel}: textures {textures.Item1} ({textures.Item2}), buffers {buffers}, font atlases {fonts.Item1} ({fonts.Item2})"));
        }

        /// The photograph, after everything else has had its frame.
        ///
        /// **`LateUpdate`, so the painter's own `Update` has packed and uploaded
        /// before the camera renders.** The capture family is
        /// `unity/render-gate`'s — the camera disabled and rendered on demand
        /// into a `RenderTexture` this object owns, read back with `ReadPixels`.
        /// `ScreenCapture.CaptureScreenshotAsTexture` returned once and then hung
        /// on macOS/Metal, which that gate's header records as a measurement.
        private void LateUpdate()
        {
            if (_judgeDirectory == null || _failed || TotalCount == 0)
            {
                return;
            }

            RenderToTarget();
            _framesOnEntry++;
            if (_framesOnEntry < JudgeFrames)
            {
                return;
            }

            _framesOnEntry = 0;
            if (_judgedPulses == 0)
            {
                Capture($"{_index:D2}");
                JudgeThePins();
                LogCensus(string.Empty);
                if (_failed)
                {
                    return;
                }
            }
            else if (_judgedPulses == HidingPulse)
            {
                // The next pulse resets the settled-frame pins.
                Capture($"{_index:D2}-changed");
                LogCensus($" after {_judgedPulses} pulse(s)");
                if (_failed)
                {
                    return;
                }
            }
            if (IsScene(_index) && _judgedPulses < JudgePulses)
            {
                PulseTheJudgedScene();
                return;
            }
            if (_judgedPulses > 0)
            {
                Capture($"{_index:D2}-pulsed");
                JudgeThePins();
                LogCensus($" after {_judgedPulses} pulse(s)");
                if (_failed)
                {
                    return;
                }
            }

            if (_index + 1 >= TotalCount)
            {
                Debug.Log($"[showcase] judged {TotalCount} entries into {_judgeDirectory}");
                Application.Quit(0);
                enabled = false;
                return;
            }
            Show(_index + 1);
        }

        /// Reads the three settled-frame pins, reports them, and fails the run on
        /// the two that are verdicts.
        ///
        /// **After a judged scene's pulses the pins cover little.** `surfaces`
        /// then logs no settled frame and `layout` at most one, so a reading
        /// taken there checks almost nothing on those two scenes.
        ///
        /// **They were computed and thrown away, which is worse than not
        /// computing them.** The fields' own remarks called them "the three
        /// run-time pins the judged run carries beside the pictures", and D2's
        /// rule 8 says the batch-build marker is "pinned at run time" — while
        /// nothing read either. A judged run in which the Canvas rebuilt a batch
        /// on every settled frame wrote its seven pictures and exited 0, so the
        /// two of D3's conditions a photograph cannot show were unverified and
        /// reported as met.
        ///
        /// The skip count is reported rather than enforced: it is the rest
        /// signal, and an entry whose scene never settles inside the judged
        /// window is a scene fact rather than a Canvas defect.
        private void JudgeThePins()
        {
            if (_renderer != Renderer.Canvas)
            {
                return;
            }

            Debug.Log($"[showcase] pins {Label(_index)}: {_skippedFrames} settled frame(s), "
                      + $"{_rebuiltAtRest} rebuild(s) at rest, {_allocatedDelta} byte(s) "
                      + $"allocated while settled, {_scene.IsolatedCount} of "
                      + $"{_scene.ElementCount} rect(s) isolated");

            if (_judgedPulses > 0
                && (_scene.IsolatedCount == 0 || _scene.IsolatedCount == _scene.ElementCount))
            {
                Fail($"{_scene.IsolatedCount} of the {_scene.ElementCount} rects of "
                     + $"{Label(_index)} are isolated after its pulses. Rule 8 isolates "
                     + "those that the pulses move and no other.");
            }

            if (_rebuiltAtRest > 0)
            {
                Fail($"the canvas rebuilt a batch on {_rebuiltAtRest} settled frame(s) of "
                     + $"{Label(_index)}. Rule 8 isolates a moving rect onto its own child "
                     + "canvas so a rebuild covers the moving elements and not the scene, "
                     + "and at rest nothing is moving — so this is the Canvas being given "
                     + "work the record says it is not given.");
            }

            if (_allocatedDelta != 0 && _noFrameCost)
            {
                Fail($"a settled frame of {Label(_index)} allocated {_allocatedDelta} "
                     + "managed byte(s) on the main thread. D3 makes allocation part of "
                     + "CPU and asks a steady frame for zero.");
            }
        }

        /// What the Canvas shades, which `just unity-demo`'s `compare` action
        /// holds to `unity/demo/canvas-census.txt`. It first fails the run if a
        /// placed text does not show the producer's current string.
        private void LogCensus(string when)
        {
            if (_renderer == Renderer.Canvas)
            {
                var compared = 0;
                try
                {
                    compared = _scene.JudgeText(_runtime, Fail);
                }
                catch (DashsceneException e)
                {
                    Fail($"the text check failed: {e.Message}");
                }
                Debug.Log($"[showcase] census {Label(_index)} at {Drawable.x}x{Drawable.y}{when}: "
                          + _scene.Census(compared));
            }
        }

        private void PulseTheJudgedScene()
        {
#if DASHSCENE_DEMO_PRODUCER
            _judgedPulses++;

            // The pins are read again after the last pulse, over the frames since.
            _skippedFrames = 0;
            _rebuiltAtRest = 0;
            _allocatedDelta = 0;
            _allocatedAtSettle = -1;
            _gpuTime.Reset();
            try
            {
                _runtime.PulseDemoScene((ulong)_judgedPulses);

                // The fixture's changes are variant switches. A showcase scene's
                // own switch is not judged: it does not return in four steps.
                if (SceneId(_index) == FixtureScene)
                {
                    _runtime.RunDemoAction();
                }
            }
            catch (DashsceneException e)
            {
                Fail($"the judged pulse failed: {e.Message}");
            }
#endif
        }

        private void ReportDrew()
        {
            var refused = _renderer == Renderer.Canvas
                ? _scene.Diagnostics
                : _painter.Diagnostics;
            var tail = refused.IsClean ? string.Empty : $", refused {refused}";

            if (_renderer == Renderer.Canvas)
            {
                Debug.Log($"[showcase] drew {Label(_index)}: {_scene.ElementCount} "
                          + $"element(s) through the canvas, {_sprites.Count} sprite(s), "
                          + $"{_scene.IsolatedCount} isolated, {_scene.TextRefused} run(s) "
                          + $"without text{tail}");
            }
            else
            {
                Debug.Log($"[showcase] drew {Label(_index)}: {_painter.InstanceCount} "
                          + $"instance(s), rung {_painter.Rung}{tail}");
            }
        }

        private void ReadInput()
        {
            if (Input.GetKeyDown(KeyCode.C))
            {
                var next = _renderer == Renderer.Painter
                    ? Renderer.Canvas
                    : _renderer == Renderer.Canvas ? Renderer.None : Renderer.Painter;
                Debug.Log($"[showcase] renderer: {Name(next)}");
                _renderer = next;

                // `Push` discards its window on a change of entry or extent, and
                // this change is neither.
                _gpuTime.Reset();
                Show(_index);
            }
            else if (Input.GetKeyDown(KeyCode.PageDown))
            {
                Show((_index + 1) % TotalCount);
            }
            else if (Input.GetKeyDown(KeyCode.PageUp))
            {
                Show((_index + TotalCount - 1) % TotalCount);
            }
        }

        /// The `-cycle` timer, which is how a run with no keyboard walks the
        /// entries. Off under `-judge`, which walks them on its own frame count.
        private void AdvanceOnItsOwn()
        {
            if (_judgeDirectory != null || _cycleSeconds <= 0.0f || TotalCount <= 1)
            {
                return;
            }

            _sinceSwitch += Time.deltaTime;
            if (_sinceSwitch >= _cycleSeconds)
            {
                Show((_index + 1) % TotalCount);
            }
        }

        private void PulseIfShowingAScene()
        {
#if DASHSCENE_DEMO_PRODUCER
            if (_pulseSeconds <= 0.0f)
            {
                return;
            }

            // A judged run pulses on its own frame count.
            if (!IsScene(_index) || _runtime == null || _failed || _judgeDirectory != null)
            {
                return;
            }

            _sincePulse += Time.deltaTime;
            if (_sincePulse < _pulseSeconds)
            {
                return;
            }

            _sincePulse -= _pulseSeconds;
            _phase++;
            try
            {
                _runtime.PulseDemoScene(_phase);
            }
            catch (DashsceneException e)
            {
                Fail($"the scripted pulse failed: {e.Message}");
            }
#endif
        }

        /// Loads entry `index` and builds whatever the showing renderer draws it
        /// with.
        private void Show(int index)
        {
            _index = index;
            _entryLabel = Label(index);
            _sinceSwitch = 0.0f;
            _sincePulse = 0.0f;
            _phase = 0;
            _reported = false;
            _framesOnEntry = 0;
            _judgedPulses = 0;

            // Per entry, because the verdict is per entry: without this the
            // first entry that rebuilt at rest would fail every entry after it,
            // and an entry that settled cleanly would inherit a pass it did not
            // earn once the counters were read.
            _skippedFrames = 0;
            _rebuiltAtRest = 0;
            _allocatedDelta = 0;
            _allocatedAtSettle = -1;

            TearDownScene();

            if (_renderer == Renderer.None)
            {
                return;
            }

            var entry = IsScene(index) ? null : _entries[index - SceneCount];
            if (entry != null && entry.text && entry.shownRoot != 0)
            {
                Fail($"{entry.path} asks for root {entry.shownRoot} and carries text, which "
                     + "the loader that takes a font cascade cannot honour (issue #1332).");
                return;
            }

            var runtimeStart = Stopwatch.GetTimestamp();
            try
            {
                _runtime = new DashsceneRuntime();
            }
            catch (Exception e)
            {
                Fail($"the runtime could not be created: {e.Message}");
                return;
            }

            _runtimeTicks = Stopwatch.GetTimestamp() - runtimeStart;
            _rendererTicks = 0;
            if (_renderer == Renderer.Painter)
            {
                var constructorStart = Stopwatch.GetTimestamp();
                try
                {
                    _painter = new BrgPainter(MaterialClass.UnlitOverlay);
                }
                catch (DashscenePainterException e)
                {
                    Fail($"the painter could not be created: {e.Message}");
                    return;
                }
                _painter.DocumentToWorld = Matrix4x4.Scale(new Vector3(1, -1, 1));
                _rendererTicks = Stopwatch.GetTimestamp() - constructorStart;
            }

            runtimeStart = Stopwatch.GetTimestamp();
            if (!LoadEntry(entry, index))
            {
                return;
            }
            _runtimeTicks += Stopwatch.GetTimestamp() - runtimeStart;
            if (_painter != null)
            {
                var atlasStart = Stopwatch.GetTimestamp();
                try
                {
                    _painter.SetAtlases(_runtime.ReadAtlases());
                }
                catch (Exception e)
                {
                    Fail($"could not load entry {index}: {e.Message}");
                    return;
                }
                _rendererTicks += Stopwatch.GetTimestamp() - atlasStart;
            }

            FrameCamera();
            UpdateEdgeWidth();
            var rendererStart = Stopwatch.GetTimestamp();

            if (_renderer == Renderer.Canvas && !BuildCanvas())
            {
                return;
            }
            if (_renderer == Renderer.Canvas)
                _rendererTicks = Stopwatch.GetTimestamp() - rendererStart;
        }

        private bool LoadEntry(ShowcaseEntry entry, int index)
        {
            try
            {
                if (entry == null)
                {
#if DASHSCENE_DEMO_PRODUCER
                    _builtWidth = (uint)Drawable.x;
                    _builtHeight = (uint)Drawable.y;
                    _runtime.BuildDemoScene(SceneId(index), _builtWidth, _builtHeight);
                    _runtime.PulseDemoScene(_phase);
#else
                    Fail($"scene {index} was listed and this build carries no producer.");
                    return false;
#endif
                }
                else if (entry.text)
                {
                    _runtime.LoadDocumentWithText(
                        StreamingAssetText.ReadBytes(entry.path), Cascade());
                }
                else
                {
                    _runtime.LoadDocumentMapped(
                        StreamingAssetDocument.Resolve(entry.path), entry.shownRoot);
                }

                return true;
            }
            catch (Exception e)
            {
                Fail($"could not load entry {index}: {e.Message}");
                return false;
            }
        }

        /// The Canvas, and the hierarchy under it.
        ///
        /// `ScreenSpaceCamera` at `planeDistance 1`, so the Canvas is inside the
        /// camera's frustum and `RenderPipeline.SubmitRenderRequest` draws it —
        /// a `ScreenSpaceOverlay` canvas is composited outside the camera's
        /// render and would be absent from every capture.
        private bool BuildCanvas()
        {
            try
            {
                var host = new GameObject("DashsceneCanvas", typeof(RectTransform), typeof(Canvas));
                _canvas = host.GetComponent<Canvas>();
                _canvas.renderMode = RenderMode.ScreenSpaceCamera;
                _canvas.worldCamera = _camera;
                _canvas.planeDistance = 1.0f;

                // **One sprite texel is one canvas unit, and this is what makes
                // that true.** A sliced `Image` scales its sprite's border by
                // `referencePixelsPerUnit / sprite.pixelsPerUnit`, which at
                // Unity's default 100 against `CanvasSprites`' 1 draws every
                // 9-slice corner a hundred times too large — the corner slices
                // then cover the whole element and every rect renders as a
                // blurred ellipse. Measured on the first judged run with text:
                // the geometry and the colours were exactly right and every
                // shape was a blob.
                _canvas.referencePixelsPerUnit = 1.0f;

                _sprites = new CanvasSprites();
#if DASHSCENE_DEMO_PRODUCER
                // Both halves come from `ds_demo_*`, the library a customer does
                // not install: boundary B carries shaped glyph ids and neither
                // the string nor the face behind them. A document entry answers
                // the empty string here — the producer reaches an arena through
                // the scene it installed — and `CanvasText` counts each run it
                // could not draw.
                var text = new CanvasText(DemoScenes.FaceKey, _runtime.DemoRunText);
#else
                var text = new CanvasText(null, null);
#endif
                // **Forced before the height is read.** Unity sizes a
                // screen-space canvas's own RectTransform during the canvas
                // update, so `rect.height` on a canvas created two statements
                // ago can still be 0 — and a zero height is a zero scale, which
                // draws nothing while every count reads right.
                Canvas.ForceUpdateCanvases();
                var canvasHeight = ((RectTransform)host.transform).rect.height;
                if (canvasHeight <= 0.0f)
                {
                    canvasHeight = Drawable.y;
                }

                using (var lease = _runtime.AcquireFrame())
                {
                    var map = new DocumentToCanvas(_camera, canvasHeight);
                    _scene = CanvasScene.Build(
                        lease.Frame, host.transform, _sprites, map, _runtime.ReadAtlases());
                }

                // **After the lease, and that is not tidiness.** Every call on
                // the producer's demonstration seam is refused while a frame
                // lease is outstanding, because the views the lease handed out
                // would stop being valid under it — so a `PlaceText` inside the
                // `using` above answers the empty string for every run and the
                // Canvas draws no text at all, with nothing reported. Measured.
                _canvasText = text;
                _scene.PlaceText(text);
                return true;
            }
            catch (Exception e)
            {
                Fail($"the canvas could not be built: {e.GetType().Name}: {e.Message}");
                return false;
            }
        }

        /// What the last `Dispose` reported, which is silent unless it is read.
        ///
        /// `DashsceneRuntime.Dispose` cannot throw, so a refused free leaves an
        /// `Ok` status beside a non-empty detail (issue #1308) and leaks one
        /// runtime per entry switch. `DashsceneShowcase` reads both on every
        /// switch for this reason, and this component switches at least as
        /// often — once per judged entry, and again on every `C` key.
        private void ReportDisposeVerdict(DashsceneRuntime runtime)
        {
            if (runtime.LastDisposeStatus == DsStatus.Ok
                && string.IsNullOrEmpty(runtime.LastDisposeDetail))
            {
                return;
            }

            Fail($"the runtime was not freed cleanly: {runtime.LastDisposeStatus}. "
                 + runtime.LastDisposeDetail);
        }

        private void TearDownScene()
        {
            _canvasText = null;
            _scene?.Dispose();
            _scene = null;
            _sprites?.Dispose();
            _sprites = null;

            if (_canvas != null)
            {
                Destroy(_canvas.gameObject);
                _canvas = null;
            }

            _painter?.Dispose();
            _painter = null;

            if (_runtime != null)
            {
                _runtime.Dispose();
                ReportDisposeVerdict(_runtime);
                _runtime = null;
            }
        }

        /// The extent a scene is built at and drawn into.
        private Vector2Int Drawable => _target != null
            ? new Vector2Int(_target.width, _target.height)
            : new Vector2Int(Screen.width, Screen.height);

        private void PrepareRenderTarget(Vector2Int size)
        {
            _target = new RenderTexture(size.x, size.y, 24, RenderTextureFormat.ARGB32)
            {
                name = "DashsceneCanvasBaseline",
            };
            _camera.targetTexture = _target;
            _camera.enabled = false;
        }

        private void RenderToTarget()
        {
            var request = new RenderPipeline.StandardRequest
            {
                destination = _target,
                mipLevel = 0,
                slice = 0,
                face = CubemapFace.Unknown,
            };

            if (!RenderPipeline.SupportsRenderRequest(_camera, request))
            {
                Fail("the active render pipeline does not support "
                     + "RenderPipeline.StandardRequest, so every capture would be the "
                     + "uninitialised target.");
                return;
            }

            RenderPipeline.SubmitRenderRequest(_camera, request);
        }

        private void Capture(string name)
        {
            var shot = new Texture2D(_target.width, _target.height, TextureFormat.RGBA32, false);
            var previous = RenderTexture.active;
            RenderTexture.active = _target;
            shot.ReadPixels(new Rect(0, 0, _target.width, _target.height), 0, 0);
            RenderTexture.active = previous;

            // **The alpha channel is flattened, on both sides equally.**
            // `Runtime/Resources/Dashscene/UnlitOverlay.shader` blends
            // `SrcAlpha OneMinusSrcAlpha`, so what accumulates in the TARGET's
            // alpha is `src.a * src.a` where uGUI's own blend leaves `src.a` —
            // that shader's remarks say so, and say it is irrelevant against an
            // opaque backbuffer and not irrelevant the moment a host draws into
            // a render texture whose alpha it then consumes. Capturing is
            // exactly that host. Measured on the first judged run: a blended
            // pixel read `[52, 88, 120, 198]` through the painter and
            // `[51, 87, 120, 255]` through the Canvas — the same colour and a
            // different alpha, on most of the frame.
            //
            // Flattening removes a difference that is a property of the capture
            // rather than of either renderer. It hides nothing: both sides are
            // opaque against the camera's own clear, so alpha carries no
            // information here, and the colour channels are untouched.
            var pixels = shot.GetPixels32();
            for (var i = 0; i < pixels.Length; i++)
            {
                pixels[i].a = 255;
            }
            shot.SetPixels32(pixels);
            shot.Apply();

            var path = Path.Combine(_judgeDirectory, $"{name}.png");
            File.WriteAllBytes(path, shot.EncodeToPNG());
            Destroy(shot);

            File.AppendAllText(
                Path.Combine(_judgeDirectory, "entries.txt"),
                $"{name}\t{Label(_index)}\n");
            Debug.Log($"[showcase] judged {Label(_index)} -> {path}");
        }

        private void FrameCamera()
        {
            if (!_camera.orthographic)
            {
                return;
            }

            var z = _camera.transform.position.z;
            if (IsScene(_index) && _builtHeight > 0)
            {
                _camera.orthographicSize = _builtHeight / 2.0f;
                _camera.transform.position =
                    new Vector3(_builtWidth / 2.0f, -(_builtHeight / 2.0f), z);
            }
            else
            {
                _camera.orthographicSize = _documentSize;
                _camera.transform.position = new Vector3(
                    _documentCameraPosition.x, _documentCameraPosition.y, z);
            }
        }

        private void UpdateEdgeWidth()
        {
            if (_painter == null)
            {
                return;
            }

            if (_camera.orthographic && _camera.pixelHeight > 0)
            {
                _painter.EdgeWidth = _camera.orthographicSize * 2.0f / _camera.pixelHeight;
            }

            // The occlusion pass's band is the painter's edge width (story
            // #1450), handed over before the first tick. The Canvas renderer
            // cuts no occlusion pieces and sets no band.
            _runtime.SetAaBand(_painter.EdgeWidth);
        }

        private bool ReadSceneTable()
        {
#if DASHSCENE_DEMO_PRODUCER
            try
            {
                var count = DemoScenes.Count;
                _sceneNames = new string[count + (_judgeDirectory != null ? 1 : 0)];
                for (var i = 0; i < _sceneNames.Length; i++)
                {
                    _sceneNames[i] = DemoScenes.Name(SceneId(i));
                }
                return true;
            }
            catch (Exception e)
            {
                Fail($"the staged library exports no usable ds_demo_* ({e.GetType().Name}: "
                     + $"{e.Message}).");
                return false;
            }
#else
            return true;
#endif
        }

        private bool LoadManifest()
        {
            try
            {
                var text = StreamingAssetText.ReadStreamingAssetText("showcase.json");
                var manifest = JsonUtility.FromJson<ShowcaseManifest>(text);
                if (manifest?.documents != null)
                {
                    _entries.AddRange(manifest.documents);
                }
                return true;
            }
            catch (Exception e)
            {
                Fail($"showcase.json did not read: {e.Message}");
                return false;
            }
        }

        private IReadOnlyList<TextFontFace> Cascade()
        {
            return new[]
            {
                new TextFontFace
                {
                    Family = "Inter",
                    Weight = 400,
                    FontBytes = StreamingAssetText.ReadBytes("cascade/Inter-Regular.otf"),
                    AtlasPng = StreamingAssetText.ReadBytes("cascade/atlas.png"),
                    AtlasMetrics = StreamingAssetText.ReadBytes("cascade/atlas.metrics"),
                },
            };
        }

        private void AnnounceIfEveryEntryHasDrawn()
        {
            if (_announced || _drawnEntries.Count < TotalCount)
            {
                return;
            }

            _announced = true;
            Debug.Log($"[showcase] all {TotalCount} entries drew "
                      + $"({SceneCount} scene(s), {_entries.Count} document(s))");

            if (_quitWhenEveryEntryHasDrawn && _judgeDirectory == null)
            {
                Application.Quit(0);
            }
        }

        private string Label(int index)
        {
            if (IsScene(index))
            {
                return $"scene {_sceneNames[index]}";
            }

            var entry = index - SceneCount < _entries.Count ? _entries[index - SceneCount] : null;
            return entry == null
                ? "no document"
                : string.IsNullOrEmpty(entry.label) ? Path.GetFileName(entry.path) : entry.label;
        }

        private static string Name(Renderer renderer)
        {
            return renderer == Renderer.Painter
                ? "painter"
                : renderer == Renderer.Canvas ? "canvas" : "none";
        }

        /// The pulse period `-pulse <seconds>` names: [`PulseSeconds`] when the
        /// flag is absent, the value when it is a finite number at or above
        /// zero, and null when it is anything else, which `Awake` refuses rather
        /// than reading as the default. `Infinity` parses, and would never pulse
        /// while the readback claimed a period.
        public static float? PulseFromArguments(string[] args)
        {
            if (Array.IndexOf(args, "-pulse") < 0)
            {
                return PulseSeconds;
            }

            var value = ArgumentAfter(args, "-pulse");
            return value != null
                   && float.TryParse(value, NumberStyles.Float, CultureInfo.InvariantCulture,
                       out var seconds)
                   && seconds >= 0.0f && !float.IsInfinity(seconds) ? seconds : (float?)null;
        }

        /// The extent `-judge-size <width>x<height>` names, the screen's without
        /// the flag, and null when the value is anything else.
        private static Vector2Int? JudgeSizeFromArguments(string[] args)
        {
            if (Array.IndexOf(args, "-judge-size") < 0)
            {
                return new Vector2Int(Screen.width, Screen.height);
            }

            var parts = (ArgumentAfter(args, "-judge-size") ?? string.Empty).Split('x');
            return parts.Length == 2
                   && int.TryParse(parts[0], NumberStyles.None, CultureInfo.InvariantCulture, out var width)
                   && int.TryParse(parts[1], NumberStyles.None, CultureInfo.InvariantCulture, out var height)
                   && width > 0 && height > 0 ? new Vector2Int(width, height) : (Vector2Int?)null;
        }

        private static string ArgumentAfter(string[] args, string flag)
        {
            var at = Array.IndexOf(args, flag);
            return at >= 0 && at + 1 < args.Length ? args[at + 1] : null;
        }

        private static float FloatAfter(string[] args, string flag)
        {
            var value = ArgumentAfter(args, flag);
            return value != null
                   && float.TryParse(
                       value, NumberStyles.Float, CultureInfo.InvariantCulture, out var seconds)
                   && seconds > 0.0f
                ? seconds
                : 0.0f;
        }

        /// **A judged or load run that fails quits, where a demonstration stays
        /// up.** `Update` and `LateUpdate` both return once this is set, and under
        /// `-judge` the camera is disabled and driven by hand — so a failure that
        /// only logged would leave a process that renders nothing, writes
        /// nothing and exits never, which is indistinguishable from a slow run to
        /// whatever is waiting on it. A person watching a `run` window is the
        /// case that wants the opposite, and gets it.
        private void Fail(string message)
        {
            _failed = true;
            Debug.LogError($"[dashscene] {message}", this);
            if (_judgeDirectory != null || _loadRequested)
            {
                Application.Quit(1);
            }
        }

        private void OnDestroy()
        {
            TearDownScene();

            // A `ProfilerRecorder` holds a native handle and accumulates while
            // it is valid, which is why the package's own thread-cost instrument
            // disposes its recorders too.
            if (_batchBuilds.Valid)
            {
                _batchBuilds.Dispose();
            }
            _threadCost.Dispose();
            if (_target != null)
            {
                // Re-enabled before the target it was disabled for goes away: a
                // camera left disabled draws nothing for whatever runs next in
                // this player, and the disable is this component's doing.
                if (_camera != null)
                {
                    _camera.targetTexture = null;
                    _camera.enabled = true;
                }
                _target.Release();
                Destroy(_target);
                _target = null;
            }
        }
    }
}
