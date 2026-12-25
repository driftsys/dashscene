"""Player 3: arm xc2 on top of player 2's edits. Run once from the worktree root."""
R='unity/com.driftsys.dashscene/'
def ed(f,*prs):
    s=open(f).read()
    for a,b in prs:
        assert s.count(a)==1,(f,a,s.count(a)); s=s.replace(a,b)
    open(f,'w').write(s)
ed(R+'Runtime/Engine/BrgPainter.cs',
 (': _probeArm == "xc" || _probeArm == "ec" ? 2',': _probeArm == "xc" || _probeArm == "xc2" || _probeArm == "ec" ? 2'),
 ('|| _probeArm == "de" || _probeArm == "xc"\n','|| _probeArm == "de" || _probeArm == "xc" || _probeArm == "xc2"\n'),
 ('? 1 : count == 1 ? 2 : 3;','? 1 : count == 1 && _probeArm != "xc2" ? 2 : 3; // xc2: none or the loop'),
 ('if (k.name == "DS_CLIP_ONE") { some.Add("CLIP1"); }\n                }',
  'if (k.name == "DS_CLIP_ONE") { some.Add("CLIP1"); }\n                }\n'
  '                if (!run.Material.IsKeywordEnabled("DS_HAS_CLIPS")) { some.Add("NOCLIP"); }\n'
  '                else if (!run.Material.IsKeywordEnabled("DS_CLIP_ONE")) { some.Add("LOOP"); }'),
 ('        /// Count and quad area of each finest key,',
  '''        /// Instances by the clip state their material draws, and each run in order.
        public string ProbeClipStates()
        {
            var n = new int[3];
            var runs = new List<string>();
            foreach (var run in _runs)
            {
                var m = run.Material;
                var state = !m.IsKeywordEnabled("DS_HAS_CLIPS") ? 0 : m.IsKeywordEnabled("DS_CLIP_ONE") ? 1 : 2;
                n[state] += run.Count;
                var kind = "any";
                foreach (var k in m.enabledKeywords) { if (k.name.StartsWith("DS_K_")) { kind = k.name.Substring(5); } }
                runs.Add($"{kind}/{new[] { "none", "one", "loop" }[state]}x{run.Count}");
            }
            return $"none {n[0]} one {n[1]} loop {n[2]} | {string.Join(" ", runs)}";
        }

        /// Count and quad area of each finest key,'''))
ed(R+'Samples~/Showcase/DashsceneCanvasBaseline.cs',
 ('"ec", "xc", "xf"','"ec", "xc", "xc2", "xf"'),
 ('arm {Arms[_arm]}: {_painter.ProbeReadback()}");','arm {Arms[_arm]}: {_painter.ProbeReadback()}");\n                        Debug.Log($"[probe] clip states {_entryLabel} arm {Arms[_arm]}: {_painter.ProbeClipStates()}");'))
ed('unity/demo/DemoBuild.cs',
 ('("UnlitOverlay", "XF-square"','("UnlitOverlay", "XC-gradient-clip1", "DS_P_LEAN DS_K_GRADIENT DS_CLIP_ONE"), ("UnlitOverlay", "XC-stroke-clip1", "DS_P_LEAN DS_K_STROKE DS_CLIP_ONE"), ("UnlitOverlay", "XF-square"'))
