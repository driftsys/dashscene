//! Every draw command that carries `HasSortingPosition` names exactly one
//! visible instance.
//!
//! **Why.** Issue #1401: Unity's sorted-transparent path was measured
//! dropping a contiguous subset of draw commands for single frames when a
//! flagged command carried more than one visible instance — ~300
//! dropped-band frames per 20,000 as built, 0 per 60,000 with one instance
//! per command, on macOS/Metal, 6000.3.23f1. Unity documents no
//! restriction; `docs/technotes/batch-renderer-group.md` §3 attributes
//! `visibleCount = 1` commands to Unity's own GPU Resident Drawer, and that
//! shape is the only one measured safe. §5d carries the tables.
//!
//! **What is pinned, and why each piece is bound rather than searched.** A
//! review found the first version of this file defeatable by three
//! mutations that each restored a material-run walk while leaving every
//! `contains` check green: a `while` loop spliced between `var end = at +
//! 1;` and `var run = end - at;`, `run` rewritten through `Math.Min`, and a
//! one-iteration `if` inserted between the two lines. The two lines are now
//! pinned CONTIGUOUSLY — squeezed to one line and asserted as one unbroken
//! sequence — which defeats every one of those three. `assignment_count`
//! bounds `end` and `run` to one assignment each, and the increment and
//! compound-operator spellings `assignment_count` does not itself see as an
//! assignment (`end++`, `end +=`, `end--`, `end -=`, and the same four for
//! `run`) are named and excluded directly. The per-command material
//! (`materialID = _materialId,`, the class material, since story #1448) and
//! the visible-instance stream
//! (`visibleOffset`, `visible += run;`, bounded to zero bare assignments to
//! `visible`) are pinned the same way.
//!
//! Text is weak: this pins that the painter still emits the safe shape,
//! never that Unity honours it — the same trade every scan beside this one
//! makes, stated in `sorting_keys.rs`.

use package_gate::PAINTER_PATH as PAINTER;
use package_gate::cs_scan::{assignment_count, member_body, squeeze};
use package_gate::painter_source;

const CULLING: &str = "private unsafe JobHandle OnPerformCulling(";

/// The emission loop still fixes every run at one instance, and does so with
/// nothing splicing the two lines that state it apart.
#[test]
fn every_flagged_draw_command_names_one_visible_instance() {
    let source = painter_source();
    let (s, e) = member_body(&source, CULLING);
    let culling = &source[s..=e];
    let (ls, le) = member_body(culling, "for (var at = first;");
    let emission = &culling[ls..=le];
    let squeezed = squeeze(emission);

    // **Pinned CONTIGUOUSLY, through the same squeeze that normalises the
    // needle.** A review defeated the unbounded, two-assertion version of
    // this check with three mutations, each leaving both lines present while
    // putting a material-run walk between them: a `while` advancing `end`
    // while a later instance shares `at`'s material, `run` rewritten through
    // `Math.Min` instead of read straight off `end - at`, and a
    // one-iteration `if` spliced in. All three break this one contiguous
    // sequence even though each leaves the two lines individually findable.
    let needle = squeeze("var end = at + 1; var run = end - at;");
    assert!(
        squeezed.contains(&needle),
        "{PAINTER}'s emission loop no longer fixes every run's end at one \
         instance with nothing between the two lines that state it. \
         `{needle}` must appear as one unbroken sequence (whitespace \
         normalised) — anything spliced between `var end = at + 1;` and \
         `var run = end - at;` is a walk past the single instance issue \
         #1401 removed."
    );

    // **The increment and compound-operator spellings, named directly.**
    // `assignment_count` matches a bare `=` and refuses `==`, but a compound
    // operator or `++`/`--` is neither — `end += 1` and `end++` are not an
    // assignment by that function's own rule, so a mutation using either
    // form would pass an `assignment_count(emission, "end") == 1` bound with
    // no other change. Checked here as literal text instead.
    for forbidden in [
        "end++", "end +=", "end--", "end -=", "run++", "run +=", "run--", "run -=",
    ] {
        assert!(
            !emission.contains(forbidden),
            "{PAINTER}'s emission loop contains `{forbidden}`. Neither `end` \
             nor `run` is ever advanced after its one assignment from `at` — \
             either spelling reintroduces a walk that `assignment_count` \
             alone cannot see."
        );
    }

    for name in ["end", "run"] {
        let seen = assignment_count(emission, name);
        assert_eq!(
            seen, 1,
            "{PAINTER}'s emission loop assigns `{name}` {seen} time(s), not \
             once. A second assignment ties `{name}` to something other than \
             the one-instance arithmetic above, even where the contiguous \
             sequence and the literal negatives above stay clean."
        );
    }

    // **The class material, since story #1448.** A glyph takes the ordered
    // path (`BrgPainter.TextPath`), so every instance this loop emits is a
    // node drawn with the painter's own class material, and no text material
    // is registered with the group at all. The material used to be read per
    // instance through `MaterialOf(at)`; the ordered path's runs now name
    // their material by key, through `DrawRouting.OrderedKeyOf`.
    assert!(
        emission.contains("materialID = _materialId,"),
        "{PAINTER}'s emission loop no longer draws every command with the \
         class material. Only nodes reach this loop since story #1448: a \
         glyph is skipped and drawn by the ordered pass."
    );

    assert!(
        emission.contains("visibleOffset = (uint)visible,"),
        "{PAINTER}'s emission loop no longer sets `visibleOffset` from \
         `visible`."
    );
    assert!(
        emission.contains("visible += run;"),
        "{PAINTER}'s emission loop no longer advances `visible` by `run`."
    );
    let visible_assignments = assignment_count(emission, "visible");
    assert_eq!(
        visible_assignments, 0,
        "{PAINTER}'s emission loop assigns `visible` directly {visible_assignments} \
         time(s) (as opposed to through `+=`). `visible` is only ever \
         accumulated — a bare assignment anywhere in the loop resets the \
         offset the next command reads, silently, with both fragments above \
         still present."
    );

    assert!(
        emission.contains("visibleCount = (uint)run,"),
        "{PAINTER}'s emission loop no longer sets `visibleCount` from `run`. \
         A literal `visibleCount` would defeat the one-instance rule \
         silently — the loop could still fix `run` at one instance while the \
         emitted command claimed a different count (issue #1401)."
    );
}

/// A single, literal spelling of the material-run comparison — one belt
/// beside the arithmetic pins above, which are the real guard.
#[test]
fn no_material_run_walk_survives_anywhere_in_the_painter() {
    let source = painter_source();
    assert!(
        !source.contains("InstanceAtlas[end]"),
        "{PAINTER} contains the literal text `InstanceAtlas[end]` — one exact \
         spelling of the material-run comparison this file exists to rule \
         out. This check pins nothing beyond that spelling: the arithmetic \
         assertions in `every_flagged_draw_command_names_one_visible_instance` \
         (the contiguous `var end = at + 1; var run = end - at;` and the \
         bound assignment counts around it) are what actually guard against \
         the walk returning under different code."
    );
}

/// `Draw`'s cached command count is the number of instances that take the
/// BatchRendererGroup path, counted inside its own accumulation loop and
/// assigned nowhere else in the member.
///
/// **Not the instance count since story #1448.** A glyph takes the ordered
/// path, so on a lit painter the commands are its node instances only, and an
/// overlay painter registers no batch at all — `_batchCount` stays zero, the
/// loop below adds nothing, and `OnPerformCulling` returns at its guard.
#[test]
fn the_command_count_is_the_brg_path_instance_count() {
    let source = painter_source();
    let (s, e) = member_body(&source, "public void Draw(FrameLease lease)");
    let draw = &source[s..=e];

    let (bs, be) = member_body(draw, "for (var b = 0; b < _batchCount; b++)");
    let accumulation = &draw[bs..=be];
    assert!(
        accumulation.contains("_commandCount += BrgInstancesInBatch(b);"),
        "{PAINTER}'s Draw no longer counts one command per BRG-path instance \
         INSIDE its own accumulation loop over `_batchCount`. The cached count \
         and the emission loop must agree exactly — Unity allocates the \
         command array from the count and the loop writes into it — and a \
         count that included the glyphs the loop skips would leave the last \
         commands unwritten."
    );

    let assignments = assignment_count(draw, "_commandCount");
    assert_eq!(
        assignments, 1,
        "{PAINTER}'s Draw assigns `_commandCount` {assignments} time(s), not \
         once — the reset to zero before the accumulation loop above."
    );

    // **Counted by `DrawRouting.BrgPathInstances`**, which `unity/ffi-check`
    // executes over `DrawRouting.PathOf` — the predicate the emission loop
    // skips by, through `PathOf` below. Two predicates could disagree about
    // one instance, and the count and the loop would part.
    let (cs, ce) = member_body(&source, "private int BrgInstancesInBatch(int b)");
    let counted = squeeze(&source[cs..=ce]);
    assert!(
        counted.contains(
            "return DrawRouting.BrgPathInstances( _packer.Paint, first, first + InstancesInBatch(b), _materialClass);"
        ),
        "{PAINTER}'s BrgInstancesInBatch no longer counts batch `b`'s \
         instances with `DrawRouting.BrgPathInstances` over this painter's \
         class, the count the emission loop's predicate makes."
    );

    // **An overlay painter registers no batch.** `UploadInstances` is the only
    // caller of `EnsureCapacity`, which is the only caller of `AddBatches`, and
    // `Draw` reaches it only on the BRG path.
    let squeezed_draw = squeeze(draw);
    assert!(
        squeezed_draw
            .contains("if (PathFor(_materialClass) == DrawPath.Brg) { UploadInstances(); }"),
        "{PAINTER}'s Draw no longer reaches `UploadInstances` only on the BRG \
         path. An ordered painter that called it would register batches, and \
         every overlay node would draw twice: once in the culling callback and \
         once in the ordered pass."
    );
    assert_eq!(
        draw.matches("UploadInstances()").count(),
        1,
        "{PAINTER}'s Draw calls `UploadInstances` more than once."
    );
    for (callee, caller) in [
        ("EnsureCapacity(", "private void UploadInstances()"),
        ("AddBatches(", "private void EnsureCapacity(int wanted)"),
    ] {
        let (ms, me) = member_body(&source, caller);
        let total = source.matches(callee).count();
        let inside = source[ms..=me].matches(callee).count();
        assert_eq!(
            (total, inside),
            (2, 1),
            "{PAINTER} calls `{callee}` outside `{caller}` (found {total} \
             occurrence(s) including the declaration, {inside} inside the \
             caller). Batches are registered on the BRG path alone."
        );
    }
}

/// The emission loop skips every instance that does not take the
/// BatchRendererGroup path, before it lays out a command.
///
/// **What keeps a lit painter's glyphs from drawing twice** (R4 of the plan's
/// rulings): the ordered pass draws them in runs, so a command here for the
/// same instance would draw it a second time, after every lit node.
#[test]
fn the_culling_callback_emits_only_brg_path_instances() {
    let source = painter_source();
    let (s, e) = member_body(&source, CULLING);
    let culling = &source[s..=e];
    let (ls, le) = member_body(culling, "for (var at = first;");
    let emission = squeeze(&culling[ls..=le]);

    let skip = "if (PathOf(at) != DrawPath.Brg) { at++; continue; }";
    let skip_at = emission.find(skip).unwrap_or_else(|| {
        panic!(
            "{PAINTER}'s emission loop no longer skips the instances that do \
             not take the BRG path with `{skip}`."
        )
    });
    let end_at = emission
        .find("var end = at + 1;")
        .expect("pinned by every_flagged_draw_command_names_one_visible_instance");
    assert!(
        skip_at < end_at,
        "{PAINTER}'s emission loop decides an instance's path after it starts \
         laying out its command."
    );

    // **The routing itself is executed, not scanned.** `DrawRouting.PathOf`
    // routes a glyph by `TextPath` and every other instance by its painter's
    // class, reading the kind tag of the instance's first Paint word and never
    // its atlas (R4); `unity/ffi-check` runs it over both classes. What is
    // left to pin here is that the painter's `PathOf` hands it this frame's
    // Paint stream and this painter's class.
    let (ps, pe) = member_body(&source, "private DrawPath PathOf(int at)");
    assert!(
        squeeze(&source[ps..=pe])
            .contains("return DrawRouting.PathOf(_packer.Paint, at, _materialClass);"),
        "{PAINTER}'s PathOf no longer routes instance `at` by \
         `DrawRouting.PathOf` over the packer's Paint stream and this \
         painter's class."
    );
}

/// The two lit classes take the BatchRendererGroup path, the overlay class and
/// text the ordered one.
///
/// **One arm per class and a throwing default**, so a class added to
/// `MaterialClass` is a failure at its first draw rather than a silent choice
/// of path. The ordered path draws in document order with no sorting key; the
/// lit classes write and test depth, so their order is the depth buffer's.
///
/// **The arms are executed by `unity/ffi-check`**, in
/// `Runtime/DrawRouting.cs`, every class and an unknown one. This pins that
/// the painter's public answers are those, not a second copy that could
/// disagree.
#[test]
fn each_class_takes_the_path_the_spec_names() {
    let source = painter_source();
    let squeezed = squeeze(&source);
    let (s, e) = member_body(&source, "public static DrawPath PathFor(MaterialClass c)");
    assert_eq!(
        squeeze(&source[s + 1..e]),
        "return DrawRouting.PathFor(c);",
        "{PAINTER}'s PathFor no longer answers with `DrawRouting.PathFor`, the \
         arms `unity/ffi-check` executes."
    );
    assert!(
        squeezed.contains("public const DrawPath TextPath = DrawRouting.TextPath;"),
        "{PAINTER}'s `TextPath` is no longer `DrawRouting.TextPath`, the value \
         `unity/ffi-check` holds to the ordered path."
    );
}

/// The ordered pass draws one procedural draw per run, in the order the runs
/// were cut, the runs are cut in instance order, and each draws with the
/// material of its key and its program.
///
/// **`SetInteger`, never `SetInt`.** `_DsFirstInstance` is an `int` in the
/// shading, and `SetInteger` is the typed, non-deprecated setter for it.
/// `SetInt` is the deprecated float path, and story #1448's mutation run
/// measured that it does NOT change the picture on Metal with editor
/// 6000.3.23f1 — the order probes stayed 7 of 7 — so this scan, not
/// `just unity-render`, is what pins the choice.
#[test]
fn the_ordered_pass_issues_one_draw_per_material_run_in_run_order() {
    let pass = package_gate::package_cs_files()
        .into_iter()
        .find(|(path, _)| path.ends_with(PASS))
        .unwrap_or_else(|| panic!("the package no longer ships {PASS}"))
        .1;
    let scanned = package_gate::cs_scan::blank_comments_and_strings(&pass);
    let (s, e) = member_body(
        &scanned,
        "public override void RecordRenderGraph(RenderGraph renderGraph, ContextContainer frameData)",
    );
    let body = squeeze(&scanned[s..=e]);

    let iterate = body
        .find("foreach (var run in d.Runs)")
        .unwrap_or_else(|| panic!("{PASS}'s render function no longer iterates `d.Runs` in order"));
    let first = body
        .find("d.Block.SetInteger(FirstInstanceId, run.Offset);")
        .unwrap_or_else(|| {
            panic!(
                "{PASS} no longer sets the run's first instance as an integer \
                 from `run.Offset`"
            )
        });
    let draw = body
        .find("ctx.cmd.DrawProcedural(d.Sheet, run.Material, 0, MeshTopology.Triangles, run.Vertices, run.Count, d.Block);")
        .unwrap_or_else(|| {
            panic!(
                "{PASS} no longer draws each run with the seven-argument \
                 `DrawProcedural`: `run.Vertices` vertices per instance, `run.Count` \
                 instances, the run's material and the block. With another number \
                 a stroke run draws one side of its ring, or the quad of another \
                 run also draws empty triangles"
            )
        });
    assert!(
        iterate < first && first < draw,
        "{PASS} sets the first instance after the draw, or outside the loop \
         over the runs."
    );
    assert_eq!(
        body.matches("DrawProcedural(").count(),
        1,
        "{PASS} draws more than once per run."
    );
    for forbidden in ["Sort(", "OrderBy(", "Reverse(", "SetInt("] {
        assert!(
            !body.contains(forbidden),
            "{PASS}'s RecordRenderGraph contains `{forbidden}`. The runs are \
             drawn in the order they were cut, and the first instance is an \
             integer."
        );
    }

    // **The cut is executed, not scanned.** `DrawRouting.CutRuns` walks the
    // instances in order, and cuts where the resolved material key, the
    // program or the clip state changes (R8, story #1504), in the finest of
    // three cuts that the bound allows; `unity/ffi-check` runs it over an
    // overlay and a lit
    // painter, and reversing the runs or misplacing a run's start turns it
    // red. What is left here is the engine half: the painter cuts this
    // frame's instances, and names each run's material in the order the runs
    // were cut. A solid or a gradient given the general material by mistake
    // looks the same, and so does a run given the clip loop that it does not
    // need, up to rounding. `just unity-render` reads each run's material back, but no CI job
    // runs it, so in CI this text is what holds the index.
    //
    // **The edge width is read here, on every cut.** A clip state taken from an
    // older width can leave the clip loop out of a run that a clip box cuts.
    let painter = painter_source();
    let (s, e) = member_body(&painter, "private void CutRuns()");
    let cut = squeeze(&painter[s..=e]);
    for forbidden in ["Sort(", "OrderBy(", "Reverse(", "Insert("] {
        assert!(
            !cut.contains(forbidden),
            "{PAINTER}'s CutRuns contains `{forbidden}`: the runs are drawn in \
             the order `DrawRouting.CutRuns` cut them."
        );
    }
    let delegated = "DrawRouting.CutRuns( _packer.Paint, _packer.InstanceAtlas, \
                     new CutInputs( _packer.Quad, _packer.Corners, _packer.Shade, \
                     _packer.Pivot, _packer.Extents, _packer.ClipBoxes, _packer.Paints, \
                     _packer.GradientBase, EdgeWidth), documentClip, InstanceCount, _atlasTextures.Length, _materialClass, _keyedRuns, general);";
    let named = "_runs.Clear(); for (var r = 0; r < _keyedRuns.Count; r++) { var run = \
                 _keyedRuns[r]; var material = run.Key == DrawRouting.ClassMaterial ? \
                 _classMaterials[DrawRouting.ClassMaterialAt(run.Program, run.Clip)] : \
                 _textMaterials[DrawRouting.TextMaterialAt(run.Key, run.Clip)]; _runs.Add(new OrderedRun( material, run.Offset, run.Count, DrawRouting.VerticesOf(run.Program))); }";
    let at_cut = cut.find(delegated).unwrap_or_else(|| {
        panic!(
            "{PAINTER}'s CutRuns no longer cuts this frame's instances with \
             `{delegated}`."
        )
    });
    let at_named = cut.find(named).unwrap_or_else(|| {
        panic!(
            "{PAINTER}'s CutRuns no longer turns each cut run, in order, into \
             one `OrderedRun` with the material of its key, program and clip state, \
             and the vertices of its program: \
             `{named}`."
        )
    });
    assert!(
        at_cut < at_named,
        "{PAINTER}'s CutRuns names the runs' materials before it cuts them."
    );

    // **The bound is the recorded one, in every build.** It is the default of
    // `DrawRouting.CutRuns`, and `unity/ffi-check` cuts frames of 64 and of 65 runs
    // with that default. This pins that the painter names no other bound. It also
    // pins that the painter asks for no cut by key alone, and hands over the
    // document's own clip state, in every build but the render gate's.
    let routing = package_gate::package_cs_files()
        .into_iter()
        .find(|(path, _)| path.ends_with(ROUTING))
        .unwrap_or_else(|| panic!("the package no longer ships {ROUTING}"))
        .1;
    assert_eq!(
        package_gate::cs_const_int(&routing, "MostOrderedRuns"),
        Some(64),
        "{ROUTING}'s `MostOrderedRuns` is not the 64 that \
         `docs/design/unity-csharp-host.md` records."
    );
    assert_eq!(
        words(&painter[s..=e], "most"),
        0,
        "{PAINTER}'s CutRuns names `most`, the bound that `unity/ffi-check` alone \
         gives."
    );
    let handed = "{ var general = false; \
                  var documentClip = KindSetKeywords.ClipStateOf(_kindSet); \
                  #if DASHSCENE_RENDER_GATE ";
    assert!(
        cut.starts_with(handed),
        "{PAINTER}'s CutRuns does not begin with `{handed}`."
    );
    let shipped = without_render_gate_code(&painter[s..=e]);
    for (name, count) in [("general", 2), ("documentClip", 2)] {
        assert_eq!(
            words(&shipped, name),
            count,
            "{PAINTER}'s CutRuns names `{name}` other than where it declares it and \
             where it hands it over, outside `#if DASHSCENE_RENDER_GATE`."
        );
    }

    let (s, e) = member_body(&painter, "public void Draw(FrameLease lease)");
    let draw = &painter[s..=e];
    assert_eq!(
        draw.matches("CutRuns();").count(),
        1,
        "{PAINTER}'s Draw does not cut the runs exactly once per frame."
    );
    // The cut by material key takes the clip state from `_kindSet`.
    let applied = draw.find("ApplyKindSet(lease.Runtime.KindSet());");
    assert!(
        applied.is_some() && applied < draw.find("CutRuns();"),
        "{PAINTER}'s Draw does not read the document's kind set before it cuts \
         the runs, so a cut by material key can take the clip state of the \
         previous frame's document."
    );
}

/// `scanned` without the lines between `#if DASHSCENE_RENDER_GATE` and the next
/// `#endif`, which are the code of `just unity-render`'s player alone.
fn without_render_gate_code(scanned: &str) -> String {
    let mut inside = false;
    let mut kept = String::new();
    for line in scanned.lines() {
        match line.trim() {
            "#if DASHSCENE_RENDER_GATE" => inside = true,
            "#endif" if inside => inside = false,
            other => {
                assert!(
                    !(inside && other.starts_with('#')),
                    "a directive inside `#if DASHSCENE_RENDER_GATE`: {other}"
                );
                if !inside {
                    kept.push_str(line);
                    kept.push('\n');
                }
            }
        }
    }
    assert!(!inside, "an `#if DASHSCENE_RENDER_GATE` never closes");
    kept
}

/// How often `name` is a whole word of `text`.
fn words(text: &str, name: &str) -> usize {
    text.split(|c: char| !(c.is_ascii_alphanumeric() || c == '_'))
        .filter(|word| *word == name)
        .count()
}

/// The way `just unity-render` forces another cut is in no build but its own.
///
/// It draws a frame with materials that the document does not select, so it must
/// not be a part of the package that a host can reach.
///
/// **This reads the build inputs under `unity/` only**: the C#, assembly
/// definition, project, response, JSON and asset files. Among the ways to define
/// the symbol that it does not find: the `justfile` and any script, whose
/// commands can write project settings, and a symbol whose name is built from
/// parts of a string.
#[test]
fn a_forced_cut_is_compiled_for_the_render_gate_alone() {
    let painter = painter_source();
    assert!(
        words(&painter, "CutForGate") > 1,
        "{PAINTER} has no `CutForGate`, so the render gate cannot draw the general \
         program or every clip loop."
    );
    // The general program has no material for one clip box, so a stroke run that has
    // that state takes the loop with it. No other run changes.
    let (s, e) = member_body(&painter, "private void CutRuns()");
    let cut = package_gate::cs_scan::squeeze(&painter[s..=e]);
    let full = "for (var r = 0; CutForGate == GateCut.FullQuadStrokes && r < _keyedRuns.Count; r++) \
                { var run = _keyedRuns[r]; if (run.Program == OrderedProgram.Stroke) { \
                _keyedRuns[r] = new KeyedRun( run.Key, OrderedProgram.General, \
                run.Clip == OrderedClip.OneBox ? OrderedClip.Loop : run.Clip, \
                run.Offset, run.Count); } }";
    assert!(
        cut.contains(full),
        "{PAINTER}'s CutRuns does not contain `{full}`, so the render gate does not \
         draw every stroke with the general program."
    );
    for (path, source) in package_gate::package_cs_files() {
        let scanned = package_gate::cs_scan::blank_comments_and_strings(&source);
        let shipped = without_render_gate_code(&scanned);
        for name in ["CutForGate", "GateCut"] {
            assert_eq!(
                words(&shipped, name),
                0,
                "{path} names `{name}` outside `#if DASHSCENE_RENDER_GATE`."
            );
        }
    }
    let build =
        std::fs::read_to_string(package_gate::root().join("unity/render-gate/RenderGateBuild.cs"))
            .expect("the render gate's build");
    assert!(
        package_gate::cs_scan::blank_comments_only(&build)
            .contains("extraScriptingDefines = new[] { \"DASHSCENE_RENDER_GATE\" },"),
        "the render gate's player is built without `DASHSCENE_RENDER_GATE`."
    );

    // Any other line that names the symbol can define it: a `#define`, another
    // build's scripting defines, a compiler response file, an assembly definition.
    let mut files = Vec::new();
    collect_build_inputs(&package_gate::root().join("unity"), &mut files);
    let mut naming = Vec::new();
    for path in files {
        let source = std::fs::read_to_string(&path)
            .unwrap_or_else(|e| panic!("cannot read {}: {e}", path.display()));
        let shown = path
            .strip_prefix(package_gate::root())
            .expect("a path under the root")
            .display()
            .to_string();
        // A line that starts with `//` is a comment and defines nothing.
        let lines = source.lines().map(str::trim);
        for line in lines.filter(|line| !line.starts_with("//")) {
            if line.contains("DASHSCENE_RENDER_GATE") && line != "#if DASHSCENE_RENDER_GATE" {
                naming.push((shown.clone(), line.to_string()));
            }
        }
    }
    // The gate's own message to a player without the symbol names it too.
    naming.retain(|(path, line)| {
        !(path == "unity/render-gate/DashsceneRenderGate.cs"
            && line.starts_with("Fail(\"this player was built without DASHSCENE_RENDER_GATE"))
    });
    assert_eq!(
        naming,
        [(
            "unity/render-gate/RenderGateBuild.cs".to_string(),
            "extraScriptingDefines = new[] { \"DASHSCENE_RENDER_GATE\" },".to_string()
        )],
        "`DASHSCENE_RENDER_GATE` is named outside an `#if` by more than the build of \
         the render gate's player, so another build can have `CutForGate`."
    );
}

/// Every file under `dir` that can define a scripting symbol: C# source,
/// assembly definitions, project files, response files and settings.
fn collect_build_inputs(dir: &std::path::Path, out: &mut Vec<std::path::PathBuf>) {
    let entries =
        std::fs::read_dir(dir).unwrap_or_else(|e| panic!("cannot read {}: {e}", dir.display()));
    for entry in entries {
        let path = entry.expect("a readable directory entry").path();
        if path.is_dir() {
            // The output of `dotnet build`.
            if !path.ends_with("bin") && !path.ends_with("obj") {
                collect_build_inputs(&path, out);
            }
        } else if path.extension().is_some_and(|e| {
            [
                "cs", "asmdef", "csproj", "props", "targets", "rsp", "json", "asset",
            ]
            .iter()
            .any(|known| e == *known)
        }) {
            out.push(path);
        }
    }
}

/// The ordered pass, relative to the package root.
const PASS: &str = "Runtime/Engine/OrderedDrawPass.cs";

/// The engine-free half of the cut, relative to the package root.
const ROUTING: &str = "Runtime/DrawRouting.cs";
