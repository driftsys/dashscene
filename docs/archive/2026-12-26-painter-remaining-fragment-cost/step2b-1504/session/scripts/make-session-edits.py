"""Edits of the session build of step 2b, over applied.patch and the documents. usage: make-session-edits.py <worktree>
The result is saved as ../session.patch; this script says how it was made."""
import sys
W = sys.argv[1]; U = W + '/unity/com.driftsys.dashscene/'
def edit(path, pairs):
    s = open(path).read()
    for old, new in pairs:
        assert s.count(old) == 1, (path, s.count(old), old)
        s = s.replace(old, new)
    open(path, 'w').write(s)

edit(W + '/justfile', [('''      "diag-A6.dsb|diag A6|0|false"
''', '''      "diag-A6.dsb|diag A6|0|false"
      "diag-K400.dsb|diag K400|0|false"
      "diag-rows33.dsb|diag rows33|0|true"
      "diag-thin.dsb|diag thin|0|false"
      "diag-thick.dsb|diag thick|0|false"
      "diag-stroke.dsb|diag stroke|0|false"
''')])

edit(U + 'Runtime/Engine/BrgPainter.cs', [
('''        /// The cut that the next [`Draw`] makes.
        public GateCut CutForGate { get; set; }
#endif
''', '''        /// The cut that the next [`Draw`] makes.
        public GateCut CutForGate { get; set; }
#endif

        // Scratch, #1504 step 2b phone session, never committed: what the cuts since
        // [`ResetCutTimes`] took, in stopwatch ticks.
        public int Cuts;
        public long RoutingTicks;
        public long RoutingMaxTicks;
        public long CutTicks;
        public long CutMaxTicks;

        public void ResetCutTimes()
        {
            Cuts = 0;
            RoutingTicks = 0;
            RoutingMaxTicks = 0;
            CutTicks = 0;
            CutMaxTicks = 0;
        }

        /// The runs of the last [`Draw`] as they draw, read from the materials they
        /// draw with. Allocates, so it is asked for outside the timed frames or once
        /// in 240 frames. It uses no `LocalKeyword`, which logs an error for a keyword
        /// that a shader does not declare.
        public string SessionRuns()
        {
            var groups = new SortedDictionary<string, (int Runs, int Instances, int Vertices)>(
                StringComparer.Ordinal);
            var materials = new HashSet<Material>();
            for (var r = 0; r < _runs.Count; r++)
            {
                var run = _keyedRuns[r];
                var material = _runs[r].Material;
                materials.Add(material);
                var on = new List<string>();
                foreach (var keyword in material.enabledKeywords) { on.Add(keyword.name); }
                on.Sort(StringComparer.Ordinal);
                var name = (run.Key == DrawRouting.ClassMaterial ? run.Program.ToString() : "Text")
                    + "/" + run.Clip + "[" + string.Join("+", on) + "]";
                groups.TryGetValue(name, out var had);
                groups[name] = (had.Runs + 1, had.Instances + _runs[r].Count,
                    had.Vertices + _runs[r].Vertices * _runs[r].Count);
            }
            var parts = new List<string>();
            foreach (var g in groups)
            {
                parts.Add($"{g.Key} runs {g.Value.Runs} instances {g.Value.Instances} vertices {g.Value.Vertices}");
            }
            var cut = "no gate cut in this build";
#if DASHSCENE_RENDER_GATE
            cut = CutForGate.ToString();
#endif
            return $"cut {cut}, draws {_runs.Count}, materials {materials.Count}, edge "
                + EdgeWidth.ToString("R", System.Globalization.CultureInfo.InvariantCulture)
                + ": " + string.Join(", ", parts);
        }
'''),
('''        private void CutRuns()
        {
            var general = false;
''', '''        private void CutRuns()
        {
            var sessionStart = System.Diagnostics.Stopwatch.GetTimestamp();
            var general = false;
'''),
('''                _keyedRuns,
                general);
#if DASHSCENE_RENDER_GATE
''', '''                _keyedRuns,
                general);
            var sessionRouted = System.Diagnostics.Stopwatch.GetTimestamp();
#if DASHSCENE_RENDER_GATE
'''),
('''                    material, run.Offset, run.Count, DrawRouting.VerticesOf(run.Program)));
            }
        }
''', '''                    material, run.Offset, run.Count, DrawRouting.VerticesOf(run.Program)));
            }
            var sessionEnd = System.Diagnostics.Stopwatch.GetTimestamp();
            Cuts++;
            RoutingTicks += sessionRouted - sessionStart;
            RoutingMaxTicks = Math.Max(RoutingMaxTicks, sessionRouted - sessionStart);
            CutTicks += sessionEnd - sessionStart;
            CutMaxTicks = Math.Max(CutMaxTicks, sessionEnd - sessionStart);
        }
'''),
])

edit(U + 'Samples~/Showcase/GateCutArgument.cs', [('''
        internal static string Line(BrgPainter painter)
        {
#if DASHSCENE_RENDER_GATE
            return painter.GateCutReadback();
#else
            return "no gate cut in this build";
#endif
        }
''', '')])

edit(U + 'Samples~/Showcase/DashsceneCanvasBaseline.cs', [
('''        private bool _noFrameCost;

''', '''        private bool _noFrameCost;

        // Scratch, #1504 step 2b phone session, never committed.
        private const int FirstWindow = 240;
        private readonly double[] _intervals = new double[FirstWindow];
        private int _intervalCount;
        private long _lastUpdate;
        private bool _everyFrame;

        /// The entries that this run walks, in order: `-entries <name>,<name>`, where
        /// a name is the last word of a label. All of them without the argument.
        private int[] _walk = Array.Empty<int>();
        private int _walkAt;

        private bool ReadWalk(string[] args)
        {
            _walk = new int[TotalCount];
            for (var i = 0; i < TotalCount; i++) { _walk[i] = i; }
            if (Array.IndexOf(args, "-entries") < 0) { return true; }
            var walk = new List<int>();
            foreach (var name in (ArgumentAfter(args, "-entries") ?? string.Empty).Split(','))
            {
                var at = Array.FindIndex(_walk, i => Label(i).EndsWith(" " + name, StringComparison.Ordinal));
                if (name.Length == 0 || at < 0 || walk.Contains(at))
                {
                    Fail($"-entries takes the last words of different labels, and got '{name}'.");
                    Application.Quit(1);
                    return false;
                }
                walk.Add(at);
            }
            _walk = walk.ToArray();
            return true;
        }

        private void Step(int by)
        {
            _walkAt = (_walkAt + by + _walk.Length) % _walk.Length;
            Show(_walk[_walkAt]);
        }

        private string SessionState()
        {
            var state = $"renderer {Name(_renderer)}, draw every frame {(_everyFrame ? "yes" : "no")}, "
                + "pulse " + _pulseSeconds.ToString("R", CultureInfo.InvariantCulture);
            return state + "; " + (_painter != null ? _painter.SessionRuns() : "no painter");
        }

        private void LogSessionCut()
        {
            if (_painter == null || _painter.Cuts == 0) { return; }
            var us = 1e6 / Stopwatch.Frequency;
            Debug.Log(string.Format(CultureInfo.InvariantCulture,
                "[session] cut cost — {0}: {1} cuts, routing mean {2:F3} max {3:F3} us, "
                + "with materials mean {4:F3} max {5:F3} us; {6}",
                Label(_index), _painter.Cuts,
                _painter.RoutingTicks * us / _painter.Cuts, _painter.RoutingMaxTicks * us,
                _painter.CutTicks * us / _painter.Cuts, _painter.CutMaxTicks * us, SessionState()));
            _painter.ResetCutTimes();
        }

        /// The intervals between the first updates of an entry. The first one
        /// holds the load of the entry itself.
        private void NoteInterval()
        {
            var now = Stopwatch.GetTimestamp();
            if (_lastUpdate != 0 && _intervalCount < FirstWindow)
            {
                _intervals[_intervalCount++] = (now - _lastUpdate) * 1000.0 / Stopwatch.Frequency;
                if (_intervalCount == FirstWindow)
                {
                    var longest = 1;
                    var late = string.Empty;
                    for (var i = 0; i < FirstWindow; i++)
                    {
                        if (i > 0 && _intervals[i] > _intervals[longest]) { longest = i; }
                        if (_intervals[i] > 20.0)
                        {
                            late += string.Format(
                                CultureInfo.InvariantCulture, " {0}:{1:F1}", i, _intervals[i]);
                        }
                    }
                    Debug.Log(string.Format(CultureInfo.InvariantCulture,
                        "[session] first window — {0}: load frame {1:F2} ms, longest after it "
                        + "{2:F2} ms at {3}, above 20 ms:{4}; {5}",
                        Label(_index), _intervals[0], _intervals[longest], longest,
                        late.Length == 0 ? " none" : late, SessionState()));
                }
            }
            _lastUpdate = now;
        }

'''),
('''            if (TotalCount == 0)
            {
                Fail("nothing to show: the manifest lists no document and this build "
                     + "carries no showcase scene either.");
                return;
            }
''', '''            if (TotalCount == 0)
            {
                Fail("nothing to show: the manifest lists no document and this build "
                     + "carries no showcase scene either.");
                return;
            }
            _everyFrame = Array.IndexOf(args, "-draw-every-frame") >= 0;
            if (!ReadWalk(args)) { return; }
'''),
('''[showcase] entries: {TotalCount} (''', '''[showcase] entries: {_walk.Length} ('''),
('''                      + $"{SystemInfo.graphicsDeviceName}");

            Show(0);
''', '''                      + $"{SystemInfo.graphicsDeviceName}");

            Step(0);
'''),
('''            ReadInput();
            AdvanceOnItsOwn();
            PulseIfShowingAScene();
''', '''            NoteInterval();
            ReadInput();
            AdvanceOnItsOwn();
            PulseIfShowingAScene();
'''),
('''                Debug.Log($"[showcase] gpu time — {gpu.Line()}");
''', '''                Debug.Log($"[showcase] gpu time — {gpu.Line()}");
                Debug.Log($"[session] window — {_entryLabel} at {Screen.width}x{Screen.height}: {SessionState()}");
'''),
('''            _settle.NoteExtent(Screen.width, Screen.height);

            try
''', '''            _settle.NoteExtent(Screen.width, Screen.height);
            if (_everyFrame) { _settle.ForceRedraw(); }

            try
'''),
('''                    Debug.Log($"[showcase] frame cost — {cost.Line()}");
''', '''                    Debug.Log($"[showcase] frame cost — {cost.Line()}");
                    LogSessionCut();
'''),
('''            else if (Input.GetKeyDown(KeyCode.PageDown))
            {
                Show((_index + 1) % TotalCount);
''', '''            else if (Input.GetKeyDown(KeyCode.PageDown))
            {
                Step(1);
'''),
('''                Show((_index + TotalCount - 1) % TotalCount);
''', '''                Step(-1);
'''),
('''            _reported = false;
            _framesOnEntry = 0;
''', '''            _reported = false;
            _framesOnEntry = 0;
            _intervalCount = 0;
            Debug.Log($"[session] entry {Label(index)}: renderer {Name(_renderer)}, draw every frame "
                      + (_everyFrame ? "yes" : "no"));
'''),
('''                    Fail($"the painter could not be created: {e.Message}");
                    return;
                }
''', '''                    Fail($"the painter could not be created: {e.Message}");
                    return;
                }
                if (!GateCutArgument.Apply(_painter, out var refusal))
                {
                    Fail(refusal);
                    return;
                }
'''),
('''_drawnEntries.Count < TotalCount''', '''_drawnEntries.Count < _walk.Length'''),
('''[showcase] all {TotalCount} entries drew''', '''[showcase] all {_walk.Length} entries drew'''),
])
