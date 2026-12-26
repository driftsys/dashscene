//! The shading's `DS_HAS_*` arms, and the `#pragma` that lets a player build
//! the variant with the arm removed.
//!
//! **A `#if` with no `#pragma` behind it is a fast path nothing can take.**
//! Unity compiles the variants a shader's `multi_compile` pragmas enumerate and
//! no others, so an arm guarded by a keyword no `.shader` declares is compiled
//! in exactly one form — the form with the keyword undefined. The clip loop
//! would then be removed from every document, clipped or not, and the picture
//! would be wrong wherever a clip box exists. Nothing else here would report
//! it: `Material.EnableKeyword` on a keyword the shader does not declare
//! selects nothing, silently.
//!
//! **And the converse costs.** R-E6 keeps every variant (`KeepAll`), so a
//! keyword declared by a shader whose class cannot reach the arm doubles that
//! shader's variant set for a compile-out that removes no code. The text class
//! is the case: its arm returns before the stroke branch, so `DS_HAS_STROKES`
//! there would double the text variants and change nothing.
//!
//! **The keywords are read from the shading, not listed here.** A `DS_HAS_*`
//! arm added to `DashsceneInstance.hlsl` and named nowhere else fails
//! [`the_reach_table_names_every_keyword_the_shading_guards`] rather than
//! passing unchecked, which is the direction a gate that can be incomplete has
//! to fail in.
//!
//! **The `DS_ONLY_*` keywords are another group** (story #1504). One of them, or
//! none, selects the overlay program that draws one kind of paint. They are held
//! by [`the_overlay_shader_alone_declares_one_program_per_kind`].
//!
//! **`DS_ONE_CLIP_BOX` shares a group with `DS_HAS_CLIPS`** on the two blended
//! shaders (story #1504), because the two exclude each other. It is held by
//! [`the_blended_shaders_alone_declare_the_one_box_clip_state`].

use std::collections::BTreeMap;
use std::collections::BTreeSet;

use package_gate::cs_scan::{blank_comments_and_strings, member_body};

/// The hand-written shading. `Sdf.hlsl` beside it is generated from the WGSL
/// and guards nothing.
const SHADING: &str = "Runtime/Shaders/DashsceneInstance.hlsl";

/// Where the keywords are spelled on the C# side.
const KEYWORDS: &str = "Runtime/KindSetKeywords.cs";

/// Where they are applied to a material.
const PAINTER: &str = "Runtime/Engine/BrgPainter.cs";

/// Which `DASHSCENE_CLASS_*` a keyword's arm is reachable from.
///
/// **A table rather than a parse of the arm's position.** Deciding "does this
/// class reach this `#if`" from the source means matching `#ifdef
/// DASHSCENE_CLASS_TEXT` blocks against brace nesting in a language this crate
/// does not parse, and a gate that parses a foreign grammar loses to the
/// grammar. The table is small, it is stated with its reason, and
/// [`the_reach_table_names_every_keyword_the_shading_guards`] fails when the
/// shading grows an arm this does not name — so what the table cannot do is
/// silently omit one.
///
/// `None` means every class; `Some(set)` means those classes and no others.
fn reach() -> BTreeMap<&'static str, Option<BTreeSet<&'static str>>> {
    let mut table: BTreeMap<&'static str, Option<BTreeSet<&'static str>>> = BTreeMap::new();
    // The clip is multiplied into every kind's coverage, on the text arm as
    // much as on the three node classes.
    table.insert("DS_HAS_CLIPS", None);
    // The text arm shades a glyph run and returns before the stroke branch, so
    // no text fragment reaches the arm this removes.
    table.insert(
        "DS_HAS_STROKES",
        Some(
            ["LIT_CUTOUT", "LIT_OPAQUE", "UNLIT_OVERLAY"]
                .into_iter()
                .collect(),
        ),
    );
    table
}

/// The `DS_HAS_*` names the shading guards an arm with.
///
/// Read from preprocessor lines alone, with any trailing comment cut off: the
/// prose in this file names both keywords, and a scan over the whole text would
/// report a paragraph as an arm.
fn guarded() -> BTreeSet<String> {
    tested("DS_HAS_")
}

/// The names that start with `prefix` in the shading's `#if` and `#elif` lines.
fn tested(prefix: &str) -> BTreeSet<String> {
    let source = shading();
    let mut names = BTreeSet::new();
    for line in source.lines() {
        let line = line.trim();
        if !(line.starts_with("#if") || line.starts_with("#elif")) {
            continue;
        }
        let line = line.split("//").next().unwrap_or("");
        let mut rest = line;
        while let Some(at) = rest.find(prefix) {
            rest = &rest[at..];
            let end = rest
                .find(|c: char| !(c.is_ascii_alphanumeric() || c == '_'))
                .unwrap_or(rest.len());
            names.insert(rest[..end].to_string());
            rest = &rest[end..];
        }
    }
    names
}

fn shading() -> String {
    package_gate::hlsl_sources()
        .into_iter()
        .find(|(path, _)| path.ends_with(SHADING))
        .unwrap_or_else(|| panic!("the package no longer ships {SHADING}"))
        .1
}

/// Every shader, as (path, class, source).
fn shaders() -> Vec<(String, String, String)> {
    let sources = package_gate::shader_sources();
    assert!(
        !sources.is_empty(),
        "the package ships no .shader, so every assertion below would hold over \
         an empty set."
    );
    sources
        .into_iter()
        .map(|(path, source)| {
            let class = package_gate::declared_class(&source).unwrap_or_else(|| {
                panic!("{path} defines no DASHSCENE_CLASS_* macro, so nothing ties it to a class")
            });
            (path, class, source)
        })
        .collect()
}

/// The reach table names exactly the keywords the shading guards.
///
/// **Both directions.** A keyword added to the shading and not here would be
/// checked by nothing below; a keyword named here and no longer in the shading
/// would make every `.shader` declare a `multi_compile` for an arm that no
/// longer exists, which is variants compiled for nothing.
///
/// The non-empty assertion is the one that matters most: until this story the
/// shading guarded no arm at all, and every per-keyword loop below would have
/// run zero times and passed.
#[test]
fn the_reach_table_names_every_keyword_the_shading_guards() {
    let guarded = guarded();
    assert!(
        !guarded.is_empty(),
        "{SHADING} guards no `#if DS_HAS_…` arm. The painter then toggles \
         keywords that remove nothing, and the specialisation story #1449 adds \
         exists only in the C#."
    );

    let named: BTreeSet<String> = reach().keys().map(|k| k.to_string()).collect();
    assert_eq!(
        guarded,
        named,
        "the reach table and {SHADING} name different keyword sets. In the \
         shading and not the table: {:?}; in the table and not the shading: {:?}",
        guarded.difference(&named).collect::<Vec<_>>(),
        named.difference(&guarded).collect::<Vec<_>>(),
    );
}

/// Every shader whose class reaches an arm declares the keyword that removes
/// it, in every one of its programs — and no other shader declares it.
///
/// **Per program, not per file**, for the reason `shader_pragmas.rs` states
/// about `DOTS_INSTANCING_ON`: a `#pragma` in one pass does not reach another.
///
/// **`multi_compile_local`, not `multi_compile`.** A global keyword takes a
/// slot in Unity's process-wide budget, and nothing here varies per anything
/// but a material.
#[test]
fn every_class_that_reaches_an_arm_declares_the_keyword_that_removes_it() {
    let table = reach();
    let shaders = shaders();

    for (keyword, classes) in &table {
        let mut declared_by = 0usize;

        for (path, class, source) in &shaders {
            let reaches = classes
                .as_ref()
                .is_none_or(|set| set.contains(class.as_str()));

            let pragma = if *keyword == "DS_HAS_CLIPS" && BLENDED.contains(&class.as_str()) {
                CLIP_GROUP.to_string()
            } else {
                format!("#pragma multi_compile_local _ {keyword}")
            };

            let programs = package_gate::hlsl_programs(source);
            assert!(
                !programs.is_empty(),
                "{path} holds no HLSLPROGRAM block, so this check would hold \
                 that file over an empty set."
            );

            for (at, body) in programs {
                let present = body.lines().any(|line| line.trim() == pragma);
                if reaches {
                    assert!(
                        present,
                        "{path}: the HLSLPROGRAM at byte {at} does not declare \
                         `{pragma}`, and DASHSCENE_CLASS_{class} reaches the \
                         `{keyword}` arm. Unity then builds only the variant \
                         with `{keyword}` undefined, so the arm is removed from \
                         every document — a wrong picture rather than a failure, \
                         because `Material.EnableKeyword` on an undeclared \
                         keyword selects nothing and says nothing."
                    );
                    declared_by += 1;
                } else {
                    assert!(
                        !present,
                        "{path}: the HLSLPROGRAM at byte {at} declares \
                         `{pragma}`, and DASHSCENE_CLASS_{class} cannot reach \
                         the `{keyword}` arm. R-E6 keeps every variant, so this \
                         doubles the variant set this shader compiles for a \
                         removal that removes no code."
                    );
                }
            }
        }

        assert!(
            declared_by > 0,
            "no shader declares `{keyword}`, so its arm is compiled in one form \
             on every class."
        );
    }
}

/// The keywords the C# toggles are the keywords the shading guards.
///
/// **Neither half is checked by the other.** The shading compiles whatever the
/// pragmas enumerate whether or not a painter ever enables one, and the painter
/// enables whatever string it holds whether or not a shader declares it — so a
/// rename on one side is a fast path that is never selected, with both halves
/// green.
#[test]
fn the_painter_spells_the_keywords_the_shading_guards() {
    let raw = package_gate::package_cs_files();
    let source = &raw
        .iter()
        .find(|(path, _)| path.ends_with(KEYWORDS))
        .unwrap_or_else(|| panic!("the package no longer ships {KEYWORDS}"))
        .1;

    for keyword in guarded() {
        assert!(
            source.contains(&format!("\"{keyword}\"")),
            "{KEYWORDS} does not spell `{keyword}`, which {SHADING} guards an \
             arm with. The painter cannot enable a keyword it cannot name, so \
             that arm is removed from every document."
        );
    }
}

/// The classes that draw on the ordered path.
const BLENDED: [&str; 2] = ["TEXT", "UNLIT_OVERLAY"];

/// The clip states of the ordered path: no clip code, the code for one box, and
/// the loop.
const CLIP_GROUP: &str = "#pragma multi_compile_local _ DS_ONE_CLIP_BOX DS_HAS_CLIPS";

/// The two blended shaders alone declare `DS_ONE_CLIP_BOX`, in one group with
/// `DS_HAS_CLIPS` and with the empty choice first, and the C# spells it.
///
/// **One line, because the names exclude each other**: a material that carried
/// both would read the clip boxes in both stages. The empty choice is first
/// because Unity selects the first one for a material that enables none. The lit
/// shaders keep `DS_HAS_CLIPS` alone: they draw with BatchRendererGroup, where
/// the one-box state has no code.
#[test]
fn the_blended_shaders_alone_declare_the_one_box_clip_state() {
    let mut declaring = BTreeSet::new();
    for (path, class, source) in shaders() {
        let blended = BLENDED.contains(&class.as_str());
        for (at, body) in package_gate::hlsl_programs(&source) {
            let lines: Vec<&str> = body
                .lines()
                .map(str::trim)
                .filter(|line| {
                    line.starts_with("#pragma")
                        && (line.contains("DS_HAS_CLIPS") || line.contains("DS_ONE_CLIP_BOX"))
                })
                .collect();
            let expected = if blended {
                CLIP_GROUP
            } else {
                "#pragma multi_compile_local _ DS_HAS_CLIPS"
            };
            assert_eq!(
                lines,
                [expected],
                "{path}: the HLSLPROGRAM at byte {at} must declare `{expected}` once."
            );
            if blended {
                declaring.insert(class.clone());
            }
        }
    }
    assert_eq!(declaring, BLENDED.map(str::to_string).into());

    // `DS_ONE_GRADIENT` is a macro that the shading defines, and no keyword.
    assert_eq!(
        tested("DS_ONE_"),
        BTreeSet::from(["DS_ONE_CLIP_BOX", "DS_ONE_GRADIENT"].map(str::to_string)),
        "{SHADING} does not test exactly the name the pragma declares and its own macro."
    );
    let raw = package_gate::package_cs_files();
    let source = &raw
        .iter()
        .find(|(path, _)| path.ends_with(KEYWORDS))
        .unwrap_or_else(|| panic!("the package no longer ships {KEYWORDS}"))
        .1;
    let source = package_gate::cs_scan::blank_comments_only(source);
    for declared in [
        "public const string OneClipBox = \"DS_ONE_CLIP_BOX\";",
        "public const string Clips = \"DS_HAS_CLIPS\";",
    ] {
        assert!(
            source.contains(declared),
            "{KEYWORDS} does not contain `{declared}`."
        );
    }
    assert_eq!(source.matches("\"DS_ONE_").count(), 1);
}

/// The keywords of the overlay programs that draw one kind of paint each, in the
/// order the pragma declares them. Two are for solids: `DS_ONLY_SQUARE` for those
/// whose corner radii are all 0, and `DS_ONLY_SOLID` for every solid. Four are for
/// gradients, one per type.
const ONLY: [&str; 7] = [
    "DS_ONLY_SOLID",
    "DS_ONLY_SQUARE",
    "DS_ONLY_LINEAR",
    "DS_ONLY_RADIAL",
    "DS_ONLY_ANGULAR",
    "DS_ONLY_DIAMOND",
    "DS_ONLY_STROKE",
];

/// The overlay shader alone declares the `DS_ONLY_*` group, on one line with the
/// empty choice first. The shading tests each name, and the C# spells each.
///
/// **One line, because the names exclude each other.** On seven lines Unity
/// builds 128 combinations in place of eight, and a material can carry two. The
/// empty choice is first because Unity selects the first one for a material that
/// enables none, and that is the program that draws every kind.
///
/// A name the shading does not test selects a second copy of that program, and
/// one the C# does not spell is a program that nothing can select. Neither is an
/// error to Unity.
#[test]
fn the_overlay_shader_alone_declares_one_program_per_kind() {
    let pragma = format!("#pragma multi_compile_local _ {}", ONLY.join(" "));
    let mut declaring = Vec::new();
    for (path, class, source) in shaders() {
        for (at, body) in package_gate::hlsl_programs(&source) {
            let lines: Vec<&str> = body
                .lines()
                .map(str::trim)
                .filter(|line| line.starts_with("#pragma") && line.contains("DS_ONLY_"))
                .collect();
            if class == "UNLIT_OVERLAY" {
                assert_eq!(
                    lines,
                    [pragma.as_str()],
                    "{path}: the HLSLPROGRAM at byte {at} must declare `{pragma}` once."
                );
                declaring.push(path.clone());
            } else {
                assert!(
                    lines.is_empty(),
                    "{path}: the HLSLPROGRAM at byte {at} has {lines:?}. \
                     DASHSCENE_CLASS_{class} has no program per kind of paint, and R-E6 \
                     keeps every variant."
                );
            }
        }
    }
    assert_eq!(declaring.len(), 1, "the overlay programs: {declaring:?}");

    let named: BTreeSet<String> = ONLY.iter().map(|name| name.to_string()).collect();
    assert_eq!(
        tested("DS_ONLY_"),
        named,
        "{SHADING} does not test exactly the names the pragma declares."
    );
    let raw = package_gate::package_cs_files();
    let source = &raw
        .iter()
        .find(|(path, _)| path.ends_with(KEYWORDS))
        .unwrap_or_else(|| panic!("the package no longer ships {KEYWORDS}"))
        .1;
    let source = package_gate::cs_scan::blank_comments_only(source);
    // Each constant with its own value: exchanged values draw one kind of paint
    // with the program of another.
    for (constant, name) in [
        "OnlySolid",
        "OnlySquare",
        "OnlyLinear",
        "OnlyRadial",
        "OnlyAngular",
        "OnlyDiamond",
        "OnlyStroke",
    ]
    .into_iter()
    .zip(ONLY)
    {
        let declared = format!("public const string {constant} = \"{name}\";");
        assert!(
            source.contains(&declared),
            "{KEYWORDS} does not contain `{declared}`."
        );
    }
    let spelled: BTreeSet<String> = source
        .split('"')
        .filter(|text| text.starts_with("DS_ONLY_"))
        .map(str::to_string)
        .collect();
    assert_eq!(
        spelled, named,
        "{KEYWORDS} does not spell exactly the names the pragma declares."
    );
}

/// `KeywordsFor` is a pure static, and it lives where a check without Unity can
/// execute it.
///
/// **The storage class is the point.** `unity/ffi-check` compiles
/// `Runtime/**` and excludes `Runtime/Engine/**` — every file there references
/// `UnityEngine`, which that project has no reference assemblies for — so a
/// `KeywordsFor` on `BrgPainter` could be read as text here and executed by
/// nothing. The mapping from bits to keywords is the half of this story that
/// can be wrong without a device, and `unity/ffi-check` is what drives it.
#[test]
fn keywords_for_is_a_pure_static_outside_the_engine_half() {
    let raw = package_gate::package_cs_files();
    let (_, source) = raw
        .iter()
        .find(|(path, _)| path.ends_with(KEYWORDS))
        .unwrap_or_else(|| panic!("the package no longer ships {KEYWORDS}"));

    let scanned = blank_comments_and_strings(source);
    let squeezed = package_gate::cs_scan::squeeze(&scanned);
    assert!(
        squeezed.contains("public static string[] KeywordsFor(uint bits)"),
        "{KEYWORDS} does not declare `public static string[] KeywordsFor(uint \
         bits)`. `unity/ffi-check` reaches it as a static on a type it \
         compiles; an instance member, or one on a type in Runtime/Engine/, is \
         a mapping no check without a Unity editor can execute."
    );

    // **Nothing UnityEngine, which is what keeps it compilable there.** A
    // `using UnityEngine;` added to this file removes it from `ffi-check`'s
    // compile set by failing that compile, which reads as an unrelated break.
    assert!(
        !scanned.contains("UnityEngine"),
        "{KEYWORDS} names UnityEngine. `unity/ffi-check` compiles this file \
         with no Unity reference assemblies, so the whole gate stops building."
    );

    // And the painter reaches the mapping rather than carrying a second one.
    let painter = raw
        .iter()
        .find(|(path, _)| path.ends_with(PAINTER))
        .unwrap_or_else(|| panic!("the package no longer ships {PAINTER}"))
        .1
        .as_str();
    let painter = blank_comments_and_strings(painter);
    let (start, end) = member_body(&painter, "private void ApplyKindSet(uint bits)");
    let apply = package_gate::cs_scan::squeeze(&painter[start..=end]);
    assert!(
        apply.contains("KindSetKeywords.KeywordsFor("),
        "{PAINTER}'s `ApplyKindSet` does not call \
         `KindSetKeywords.KeywordsFor`. A second mapping in the engine half is \
         one `unity/ffi-check` cannot execute, so the bits it applies would be \
         checked by nothing."
    );
    // **Each class material by its own program** (story #1504).
    // `DocumentBits` leaves out the keywords that the document does not decide:
    // `DS_HAS_CLIPS` on the ordered path, and `DS_HAS_STROKES` for a program
    // that draws one kind, a combination `just unity-editor` does not compile.
    let walked = "for (var i = 0; i < _classMaterials.Length; i++) { var own = \
                  KindSetKeywords.DocumentBits( PathFor(_materialClass), DrawRouting.ProgramAt(i)); \
                  SetKeywords( _classMaterials[i], KindSetKeywords.KeywordsFor(own), \
                  KindSetKeywords.KeywordsFor(bits & own)); }";
    assert!(
        apply.contains(walked),
        "{PAINTER}'s `ApplyKindSet` does not contain `{walked}`."
    );
    // **The painter keeps the bits it applied.** In a frame that is cut by material
    // key alone, every run takes its clip state from `_kindSet`, so a painter that
    // does not store them draws a clipped document with no clip code. A return that
    // does not compare them keeps the first document's set.
    let kept = "{ bits &= KindSetKeywords.Known; \
                if (_kindSetApplied && bits == _kindSet) { return; }";
    assert!(
        apply.starts_with(kept) && apply.matches("return").count() == 1,
        "{PAINTER}'s `ApplyKindSet` does not return early for an unchanged set alone: \
         expected `{kept}`."
    );
    assert!(
        apply.ends_with("_kindSet = bits; _kindSetApplied = true; }"),
        "{PAINTER}'s `ApplyKindSet` does not store the bits it applied."
    );
    // A text material's only `DS_HAS_*` keyword is the one of its clip state,
    // which is set when it is made.
    assert!(
        !apply.contains("_textMaterials"),
        "{PAINTER}'s `ApplyKindSet` writes a keyword on the text materials, and \
         the document decides none of theirs."
    );

    // The keyword that selects a program is mapped in the same file, for the
    // same reason. `ordered_draw_path.rs` pins the call in the painter.
    assert!(
        squeezed.contains("internal static string ProgramKeyword(OrderedProgram program)"),
        "{KEYWORDS} does not map a program to its keyword."
    );
}

/// The readback compares every material with the keywords of its own program and
/// clip state, and with the kind keywords as well as the `DS_HAS_*` ones (story
/// #1504).
///
/// **A solid or a gradient material without its keyword looks the same**: it
/// draws with the general program, at the general program's cost. A material with
/// a clip loop it should not have draws the same picture, up to rounding. So no
/// picture shows them, and `just unity-render` reads this member instead.
#[test]
fn the_keyword_readback_covers_every_material_and_the_kind_keywords() {
    let raw = package_gate::package_cs_files();
    let painter = blank_comments_and_strings(
        &raw.iter()
            .find(|(path, _)| path.ends_with(PAINTER))
            .unwrap_or_else(|| panic!("the package no longer ships {PAINTER}"))
            .1,
    );
    let (start, end) = member_body(
        &painter,
        "public (int Compared, int Disagreeing) KindSetKeywordAgreement(uint bits)",
    );
    let walk = package_gate::cs_scan::squeeze(&painter[start..=end]);
    for needle in [
        "for (var i = 0; i < _classMaterials.Length; i++) { compared++; if \
         (!CarriesKeywordsOf( _classMaterials[i], bits, PathFor(_materialClass), \
         DrawRouting.ProgramAt(i), DrawRouting.ClassClipAt(i))) { disagreeing++; } }",
        "for (var i = 0; i < _textMaterials.Length; i++) { compared++; if \
         (!CarriesKeywordsOf( _textMaterials[i], bits, TextPath, \
         OrderedProgram.General, DrawRouting.TextClipAt(i))) { disagreeing++; } }",
    ] {
        assert!(
            walk.contains(needle),
            "{PAINTER}'s `KindSetKeywordAgreement` does not contain `{needle}`."
        );
    }

    let (start, end) = member_body(&painter, "private static bool CarriesKeywordsOf(");
    let one = package_gate::cs_scan::squeeze(&painter[start..=end]);
    for needle in [
        "KindSetKeywords.KeywordsFor(bits, path, program, clip)",
        "if (Declares(material, KindSetKeywords.OneClipBox, out var oneBox) \
         && material.IsKeywordEnabled(oneBox) \
         != (Array.IndexOf(expected, KindSetKeywords.OneClipBox) >= 0)) { return false; }",
        "foreach (OrderedProgram other in Enum.GetValues(typeof(OrderedProgram)))",
        "KindSetKeywords.ProgramKeyword(other)",
        "other == program",
    ] {
        assert!(
            one.contains(needle),
            "{PAINTER}'s `CarriesKeywordsOf` does not contain `{needle}`, so a \
             keyword of one of the groups is not compared."
        );
    }
}

/// The readback of the ordered runs compares each run's own material with the
/// run's own program and clip state, and nothing in the package calls it.
///
/// It is for `just unity-render`, and it allocates, so a call from a normal
/// frame would allocate on every frame.
#[test]
fn the_run_readback_compares_each_run_and_no_frame_calls_it() {
    let raw = package_gate::package_cs_files();
    let mut named = Vec::new();
    for (path, text) in &raw {
        let code = blank_comments_and_strings(text);
        for _ in code.matches("OrderedRunAgreement") {
            named.push(path.clone());
        }
        if path.ends_with(PAINTER) {
            let (start, end) = member_body(&code, "OrderedRunAgreement(uint bits)");
            let walk = package_gate::cs_scan::squeeze(&code[start..=end]);
            let needle = "for (var r = 0; r < _runs.Count; r++) { var run = _keyedRuns[r]; \
                          runs[(int)run.Program]++; clips[(int)run.Clip]++; \
                          if (run.Program == OrderedProgram.Stroke) { \
                          strokeVertices += _runs[r].Vertices; } else { \
                          otherVertices += _runs[r].Vertices; } \
                          if (!CarriesKeywordsOf( _runs[r].Material, bits, \
                          DrawPath.Ordered, run.Program, run.Clip)) { disagreeing++; } }";
            assert!(
                walk.contains(needle),
                "{PAINTER}'s `OrderedRunAgreement` does not contain `{needle}`."
            );
        }
    }
    assert!(
        named.len() == 1 && named[0].ends_with(PAINTER),
        "`OrderedRunAgreement` is named in {named:?}. It is declared once in {PAINTER} and \
         called by the render gate alone."
    );
}

/// `just unity-render` reads the stroke and gradient points, the runs and the
/// class materials. That gate is not in CI, and this test is.
#[test]
fn the_render_gate_judges_the_kinds_the_runs_and_the_class_materials() {
    const GATE: &str = "unity/render-gate/DashsceneRenderGate.cs";
    let path = package_gate::root().join(GATE);
    let code = blank_comments_and_strings(
        &std::fs::read_to_string(&path).unwrap_or_else(|e| panic!("cannot read {GATE}: {e}")),
    );
    for (member, needles) in [
        (
            "void Update(",
            &[
                "_overlayRuns = _painter.OrderedRunAgreement(_runtime.KindSet());",
                "_takeRuns = _painter.OrderedRunAgreement(_runtime.KindSet());",
                "JudgeClip(ClipTakes[_take]);",
                "if (_take + 1 == ClipTakes.Length ? !BeginStroke() \
                 : !BeginTake(ClipTakes, _take + 1, ClipDocumentFile))",
                "if (!BeginClip())",
                "JudgeStroke(StrokeTakes[_take]); if (_take + 1 == StrokeTakes.Length) { \
                 JudgeStrokePictures(",
                "if (!BeginTake(StrokeTakes, _take + 1, StrokeDocumentFile))",
            ][..],
        ),
        ("void BuildSamples(", &["BuildKindProbes(probe);"][..]),
        (
            "void Judge(",
            &[
                "JudgeKindSetKeywords();",
                "JudgeKindProbes(overlay, control);",
                "JudgeOverlayRuns();",
            ][..],
        ),
        (
            "bool BeginClip(",
            &[
                "_clipPhase = true;",
                "return BeginTake(ClipTakes, 0, ClipDocumentFile);",
            ][..],
        ),
        (
            "bool BeginStroke(",
            &[
                "_strokePhase = true;",
                "return BeginTake(StrokeTakes, 0, StrokeDocumentFile);",
            ][..],
        ),
        (
            "bool BeginTake(",
            &[
                "_painter.EdgeWidth = take.EdgeWidth;",
                "_painter.CutForGate = (BrgPainter.GateCut)Enum.Parse(typeof(BrgPainter.GateCut), take.Cut);",
            ][..],
        ),
        (
            "void JudgeTakeRuns(",
            &[
                "_strokeProgramRuns[take.Label] = r.Stroke;",
                "if (r.Disagreeing != 0)",
                "var counts = new[] { r.General, r.Solid, r.Square, r.Linear, r.Radial, r.Angular, \
                 r.Diamond, r.Stroke, r.OneBox, r.Loop, };",
                "if (!counts.SequenceEqual(take.Runs))",
                "var others = counts.Take(7).Sum();",
                "if (r.StrokeVertices != RingVertices * r.Stroke \
                 || r.OtherVertices != QuadVertices * others)",
            ][..],
        ),
        (
            "void JudgeClip(",
            &[
                "JudgeTakeRuns(take);",
                "foreach (var probe in points) { \
                 JudgeClipPoint(take, packer, clip, control, probe, ClipBackdrop); }",
                "if (take.EdgeWidth == 0.0f) { JudgeHardEdges(take, clip, control, packer, solid, stroke); }",
            ][..],
        ),
        (
            "void JudgeClipPoint(",
            &[
                "var expected = probe.OutsideArc ? Read(control, point) \
                 : probe.Kept || !take.Clips ? probe.Own : backdrop;",
                "var pixel = Read(frame, point);",
                "if (boxes != probe.Boxes || !Reaches(packer, probe.Instance, probe.Document) \
                 || (probe.OutsideArc && !ClipContains(packer, probe.Instance, probe.Document)))",
                "var undrawn = Distance(Read(control, point), probe.OutsideArc ? probe.Own : expected);",
                "if (undrawn <= ColourEpsilon)",
                "if (distance > ColourEpsilon)",
            ][..],
        ),
        (
            "void JudgeStroke(",
            &[
                "JudgeTakeRuns(take);",
                "if (width == 0.0f) { noWidth++; \
                 JudgeNoInk(take, packer, frame, control, i, origin, size); continue; } drawn++; \
                 var own = new Color(alpha, alpha, alpha);",
                "var band = sides.Where(side => PieceContains(packer, word, origin + side)) \
                 .Select(side => Placed(packer, i, origin + side)) \
                 .Where(point => ClipContains(packer, i, point))",
                "continue; } inked++; }",
                "if (inked != drawn)",
                "if (Distance(seen, own) > ColourEpsilon || Distance(undrawn, own) <= ColourEpsilon)",
                "if (word != 0) { pieces += alpha == 1.0f ? 1 : 0; \
                 piecesHalf += alpha == 0.5f ? 1 : 0; }",
                "if (pieces != StrokePieces || piecesHalf != StrokePieces || rotated < 64 \
                 || rotatedHalf < 64 || aboveSize == 0 || noWidth == 0 || noSize == 0)",
                "foreach (var probe in points) { \
                 JudgeClipPoint(take, packer, frame, control, probe, Color.black); }",
            ][..],
        ),
        (
            "bool PieceContains(",
            &["{ if (word == 0) { return true; } \
                 var at = ((word / PaintHeap.ExtentIndexScale) - 1) * 4; \
                 return point.x > packer.Extents[at] && point.x < packer.Extents[at + 2] \
                 && point.y > packer.Extents[at + 1] && point.y < packer.Extents[at + 3]; }"][..],
        ),
        (
            "void JudgeNoInk(",
            &["if (read == 0 || ink > 0 || undrawnBlack > 0)"][..],
        ),
        (
            "void JudgeHardEdges(",
            &[
                "if (inside <= 0.0f || inside >= MostInsideAHardEdge)",
                "if (undrawn <= ColourEpsilon)",
                "if (distance > ColourEpsilon)",
            ][..],
        ),
        (
            "void BuildKindProbes(",
            &[
                "var known = Array.Find( GradientPoints, p => (float)p.Type == packer.Paints[at + 6]);",
                "own = known.Document;",
                "colour = RampColour(packer.Paints, at, known.Position);",
            ][..],
        ),
        (
            "void JudgeKindProbes(",
            &[
                "if (distance > ColourEpsilon)",
                "if (undrawn <= ColourEpsilon)",
                "if (gradients.Count != GradientPoints.Length)",
                "if (_strokeRows == 0 || strokes.Count != _strokeRows)",
            ][..],
        ),
        (
            "void JudgeOverlayRuns(",
            &[
                "if (r.Disagreeing != 0)",
                "if (ofOneKind == 0)",
                "if (r.Loop == 0 || r.OneBox != 0 || r.Loop == total)",
            ][..],
        ),
        (
            "void JudgeKindSetKeywords(",
            &[
                "_painter.KindSetKeywordAgreement(bits);",
                "agreement.Compared != OverlayClassMaterials || agreement.Disagreeing != 0",
            ][..],
        ),
    ] {
        let (start, end) = member_body(&code, member);
        let body = package_gate::cs_scan::squeeze(&code[start..=end]);
        for needle in needles {
            assert!(
                body.contains(needle),
                "{GATE}: `{member}` does not contain `{needle}`."
            );
        }
    }
}

/// The render gate draws the clip fixture with the general program, with it and no
/// clip code, with every clip loop, and with the painter's own cut at an edge width
/// of zero, and expects each cut's own runs.
///
/// R-E22 names those programs as held by that gate. Without one of the takes, no
/// picture of any gate shows its program.
#[test]
fn the_render_gate_draws_the_programs_that_no_document_selects() {
    const GATE: &str = "unity/render-gate/DashsceneRenderGate.cs";
    let raw = std::fs::read_to_string(package_gate::root().join(GATE))
        .unwrap_or_else(|e| panic!("cannot read {GATE}: {e}"));
    let code = package_gate::cs_scan::squeeze(&package_gate::cs_scan::blank_comments_only(&raw));
    let takes = "Take[] ClipTakes = { \
                 new Take(\"clip\", \"None\", true, PixelWidth, 1, 3, 3, 1, 1, 1, 1, 1, 8, 2), \
                 new Take(\"clip-general\", \"General\", true, PixelWidth, 3, 0, 0, 0, 0, 0, 0, 0, 0, 3), \
                 new Take( \"clip-general-unclipped\", \"GeneralWithoutClips\", false, PixelWidth, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0), \
                 new Take(\"clip-loop\", \"LoopForOneBox\", true, PixelWidth, 1, 3, 3, 1, 1, 1, 1, 1, 0, 10), \
                 new Take(\"clip-hard\", \"None\", true, 0.0f, 3, 0, 0, 0, 0, 0, 0, 0, 0, 3), };";
    assert!(code.contains(takes), "{GATE} does not contain `{takes}`.");
    let width = "const float PixelWidth = OrthographicSize * 2.0f / Height;";
    assert!(code.contains(width), "{GATE} does not contain `{width}`.");
}

/// The render gate compares the stroke program with the general program on the stroke
/// fixture, both with the clip loop, and allows one level of 255 on any pixel.
///
/// The comparison refuses a picture that it would compare with itself, which agrees
/// at any limit.
#[test]
fn the_render_gate_compares_the_stroke_program_with_the_general_one() {
    const GATE: &str = "unity/render-gate/DashsceneRenderGate.cs";
    let raw = std::fs::read_to_string(package_gate::root().join(GATE))
        .unwrap_or_else(|e| panic!("cannot read {GATE}: {e}"));
    let kept = package_gate::cs_scan::blank_comments_only(&raw);
    let code = package_gate::cs_scan::squeeze(&kept);
    for needle in [
        "Take[] StrokeTakes = { \
         new Take(\"stroke\", \"None\", true, PixelWidth, 0, 0, 2, 0, 0, 0, 0, 4, 1, 1), \
         new Take(\"stroke-loop\", \"LoopForOneBox\", true, PixelWidth, 0, 0, 2, 0, 0, 0, 0, 4, 0, 2), \
         new Take(\"stroke-full\", \"FullQuadStrokes\", true, PixelWidth, 4, 0, 2, 0, 0, 0, 0, 0, 0, 2), };",
        "JudgeStrokePictures(\"stroke-loop\", \"stroke-full\");",
        "private const int MostStrokeLevels = 1;",
        "private const int RingVertices = 24;",
        "private const int StrokePieces = 3;",
        "private const int QuadVertices = 6;",
    ] {
        assert!(code.contains(needle), "{GATE} does not contain `{needle}`.");
    }
    let (start, end) = member_body(&kept, "void JudgeStroke(");
    let body = package_gate::cs_scan::squeeze(&kept[start..=end]);
    let points = "var points = new[] { \
                  ClipAt(\"one-box stroke\", oneBox, 1, 435, 530, true, Color.white), \
                  ClipAt(\"one-box stroke\", oneBox, 1, 535, 530, false, Color.white), };";
    assert!(
        body.contains(points),
        "{GATE}: `JudgeStroke` does not read exactly the points `{points}`."
    );
    let (start, end) = member_body(&kept, "void JudgeStrokePictures(");
    let body = package_gate::cs_scan::squeeze(&kept[start..=end]);
    for needle in [
        "var own = Shot(strokeProgram); var full = Shot(generalProgram);",
        "if (own == full || _strokeProgramRuns[strokeProgram] == 0 \
         || _strokeProgramRuns[generalProgram] != 0)",
        "var a = own.GetPixels32(); var b = full.GetPixels32();",
        "for (var i = 0; i < a.Length; i++) { var levels = Mathf.Max( \
         Mathf.Max(Mathf.Abs(a[i].r - b[i].r), Mathf.Abs(a[i].g - b[i].g)), \
         Mathf.Max(Mathf.Abs(a[i].b - b[i].b), Mathf.Abs(a[i].a - b[i].a)));",
        "over += levels > MostStrokeLevels ? 1 : 0;",
        "if (over > 0)",
    ] {
        assert!(
            body.contains(needle),
            "{GATE}: `JudgeStrokePictures` does not contain `{needle}`."
        );
    }
}

/// The frame with an edge width of zero is read just inside an edge of a solid, of
/// a stroke and of a clip box.
///
/// A point in the middle of a node has the node's colour with a ramp too. Only a
/// pixel nearer to the edge than the ramp's inner half shows that the edge is hard.
#[test]
fn the_render_gate_reads_a_pixel_just_inside_three_hard_edges() {
    const GATE: &str = "unity/render-gate/DashsceneRenderGate.cs";
    let raw = std::fs::read_to_string(package_gate::root().join(GATE))
        .unwrap_or_else(|e| panic!("cannot read {GATE}: {e}"));
    let code = package_gate::cs_scan::blank_comments_only(&raw);
    let limit = "private const float MostInsideAHardEdge = 0.4f;";
    assert!(code.contains(limit), "{GATE} does not contain `{limit}`.");
    let (start, end) = member_body(&code, "void JudgeHardEdges(");
    let body = package_gate::cs_scan::squeeze(&code[start..=end]);
    let edges = "var box = (int)packer.Paint[(solid * 4) + 2] * PaintHeap.ClipWords * 4; \
                 var edges = new[] { \
                 (\"solid\", packer.Quad[solid * 4], 1.0f, red), \
                 (\"stroke\", packer.Quad[stroke * 4], 1.0f, Color.white), \
                 (\"clip box\", packer.ClipBoxes[box] + packer.ClipBoxes[box + 2], -1.0f, red), \
                 }; foreach (var (name, edge, inward, own) in edges)";
    assert!(
        body.contains(edges),
        "{GATE}: `JudgeHardEdges` does not read exactly the edges `{edges}`."
    );
}

/// Every frame of the clip fixture is read at a point that a box keeps and at one
/// that it cuts, on a node of each kind and on a glyph.
///
/// Without the points of the gradients, the stroke and the glyph, the clip loops of
/// their programs are in no picture that a gate judges. **Each rounded solid is
/// also read outside the arc of a corner**: the square program in the place of the
/// solid one draws there, and every other point looks the same.
#[test]
fn the_render_gate_reads_each_kind_inside_and_outside_its_clip_box() {
    const GATE: &str = "unity/render-gate/DashsceneRenderGate.cs";
    let raw = std::fs::read_to_string(package_gate::root().join(GATE))
        .unwrap_or_else(|e| panic!("cannot read {GATE}: {e}"));
    let code = package_gate::cs_scan::blank_comments_only(&raw);
    let (start, end) = member_body(&code, "void JudgeClip(");
    let body = package_gate::cs_scan::squeeze(&code[start..=end]);
    let points = "var points = new[] { \
                  ClipAt(\"solid\", solid, 1, 180, 160, true, red), \
                  ClipAt(\"solid\", solid, 1, 300, 160, false, red), \
                  ClipAt(\"stroke\", stroke, 1, 410, 160, true, Color.white), \
                  ClipAt(\"stroke\", stroke, 1, 630, 160, false, Color.white), \
                  ClipAt(\"glyph\", glyph, 1, stem, 415, true, Color.black), \
                  ClipAt(\"glyph\", glyph, 1, stem, 455, false, Color.black), \
                  ClipAt(\"nested\", nested, 2, 780, 160, true, cyan), \
                  ClipAt(\"nested inner box\", nested, 2, 875, 160, false, cyan), \
                  ClipAt(\"nested outer box\", nested, 2, 780, 330, false, cyan), \
                  ClipAt(\"backdrop\", backdrop, 0, 30, 30, true, ClipBackdrop), \
                  ClipAt(\"rounded\", rounded, 0, 160, 640, true, yellow), \
                  ArcAt(\"rounded\", rounded, 0, 64, 716, yellow), \
                  ClipAt(\"rounded in one box\", roundedOne, 1, 450, 640, true, magenta), \
                  ClipAt(\"rounded in one box\", roundedOne, 1, 550, 640, false, magenta), \
                  ArcAt(\"rounded in one box\", roundedOne, 1, 384, 716, magenta), \
                  ClipAt(\"rounded in two boxes\", roundedTwo, 2, 780, 660, true, green), \
                  ClipAt(\"rounded in two boxes, inner box\", roundedTwo, 2, 780, 610, false, green), \
                  ClipAt(\"rounded in two boxes, outer box\", roundedTwo, 2, 870, 660, false, green), \
                  ArcAt(\"rounded in two boxes\", roundedTwo, 2, 684, 716, green), \
                  }; foreach (var probe in points)";
    assert!(
        body.contains(points),
        "{GATE}: `JudgeClip` does not read exactly the points `{points}`."
    );
    // `order_fixture` holds the points themselves.
    for needle in [
        "[GradientKind.Linear] = gradient, [GradientKind.Radial] = radial, \
         [GradientKind.Angular] = angular, [GradientKind.Diamond] = diamond, };",
        "foreach (var (known, kept) in new[] { (KeptGradientPoints, true), \
         (CutGradientPoints, false) }) { foreach (var point in known)",
        "var own = RampColour(packer.Paints, at, point.Position);",
        "JudgeClipPoint(take, packer, clip, control, probe, ClipBackdrop); } }",
    ] {
        assert!(
            body.contains(needle),
            "{GATE}: `JudgeClip` does not contain `{needle}`, so a gradient program \
             that evaluates another type is seen by nothing."
        );
    }
}
