"""Applies the scratch change that gate-cut.patch holds to a detached worktree.
usage: make-gate-cut-patch.py <scratch worktree>   (then: git diff --cached > gate-cut.patch)"""
import os, sys
os.chdir(sys.argv[1])
def edit(path, pairs):
    s = open(path).read()
    for old, new in pairs:
        assert s.count(old) == 1, (path, s.count(old), old)
        s = s.replace(old, new)
    open(path, 'w').write(s)
S = 'unity/com.driftsys.dashscene/Samples~/Showcase/'
edit('unity/demo/DemoBuild.cs', [(
    'extraScriptingDefines = new[] { "DASHSCENE_DEMO_PRODUCER" },',
    'extraScriptingDefines = new[] { "DASHSCENE_DEMO_PRODUCER", "DASHSCENE_RENDER_GATE" },')])
edit('unity/com.driftsys.dashscene/Runtime/Engine/BrgPainter.cs', [(
    '        public GateCut CutForGate { get; set; }\n#endif\n',
    '''        public GateCut CutForGate { get; set; }

        /// Scratch, step 2b of #1504: the cut of the last [`Draw`], as its runs were
        /// handed to the ordered pass. Allocates.
        public string GateCutReadback()
        {
            var counts = new SortedDictionary<string, int>();
            var oneBoxStrokes = 0;
            foreach (var run in _keyedRuns)
            {
                var name = (run.Key == DrawRouting.ClassMaterial ? run.Program.ToString() : "Glyph")
                    + "/" + run.Clip;
                counts[name] = counts.TryGetValue(name, out var known) ? known + 1 : 1;
                oneBoxStrokes +=
                    run.Program == OrderedProgram.Stroke && run.Clip == OrderedClip.OneBox ? 1 : 0;
            }
            var parts = new List<string>();
            foreach (var count in counts)
            {
                parts.Add(count.Key + " " + count.Value);
            }
            var disagreeing = OrderedRunAgreement(_kindSet).Disagreeing;
            return $"cut {CutForGate}, {_keyedRuns.Count} run(s): {string.Join(", ", parts)}; "
                + $"stroke runs with one box {oneBoxStrokes}; {disagreeing} with a wrong material";
        }
#endif
''')])
open(S + 'GateCutArgument.cs', 'w').write('''// Scratch, step 2b of #1504, never committed: `-gate-cut <name>`.
using System;

namespace Driftsys.Dashscene.Samples
{
    internal static class GateCutArgument
    {
        /// Sets the cut that `-gate-cut` names. False for a name that is no cut and
        /// for the argument without a name. No argument is the painter's own cut.
        internal static bool Apply(BrgPainter painter, out string refusal)
        {
            refusal = null;
#if DASHSCENE_RENDER_GATE
            var args = Environment.GetCommandLineArgs();
            var at = Array.IndexOf(args, "-gate-cut");
            if (at < 0)
            {
                return true;
            }
            var name = at + 1 < args.Length ? args[at + 1] : string.Empty;
            var names = Enum.GetNames(typeof(BrgPainter.GateCut));
            if (Array.IndexOf(names, name) < 0)
            {
                refusal = $"-gate-cut takes one of {string.Join(", ", names)}, and got '{name}'.";
                return false;
            }
            painter.CutForGate = (BrgPainter.GateCut)Enum.Parse(typeof(BrgPainter.GateCut), name);
#endif
            return true;
        }

        internal static string Line(BrgPainter painter)
        {
#if DASHSCENE_RENDER_GATE
            return painter.GateCutReadback();
#else
            return "no gate cut in this build";
#endif
        }
    }
}
''')
edit(S + 'DashsceneCanvasBaseline.cs', [
    ('''                _painter.DocumentToWorld = Matrix4x4.Scale(new Vector3(1, -1, 1));
''', '''                if (!GateCutArgument.Apply(_painter, out var refusal))
                {
                    Fail(refusal);
                    return;
                }
                _painter.DocumentToWorld = Matrix4x4.Scale(new Vector3(1, -1, 1));
'''),
    ('''                          + $"instance(s), rung {_painter.Rung}{tail}");
''', '''                          + $"instance(s), rung {_painter.Rung}{tail}");
                Debug.Log($"[showcase] gate cut — {Label(_index)}: {GateCutArgument.Line(_painter)}");
''')])
edit(S + 'DashsceneShowcase.cs', [
    ('''            // The document's y runs down, so scaling y by -1 is the identity
            // placement.
''', '''            if (!GateCutArgument.Apply(_painter, out var refusal))
            {
                Fail(refusal);
                return;
            }

            // The document's y runs down, so scaling y by -1 is the identity
            // placement.
'''),
    ('''                                  : $", refused {_painter.Diagnostics}"));
''', '''                                  : $", refused {_painter.Diagnostics}"));
                    Debug.Log($"[showcase] gate cut — {Label(_index)}: {GateCutArgument.Line(_painter)}");
''')])
