//! The faithful Canvas's per-frame shape, and what stages it.
//!
//! Story #1444. Rule 5 of the fairness rules
//! (`docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`
//! D2) says the Canvas is driven from the lease's dirty set, and that a Canvas
//! rewriting every element each frame would be the painter's advantage — an
//! advantage the record says is not taken. **A per-frame walk over every element
//! is the one way to lose the comparison silently**: the picture would be
//! identical, every capture would pass, and the CPU reading would be the
//! painter's own gap handed to the baseline.
//!
//! No CI job compiles `Samples~/`, so this is a scan rather than a test over
//! behaviour, and it is scoped to `Apply`'s own body — a needle found anywhere
//! in the file pins nothing about the method. What the scan cannot see is
//! whether the loop is correct; the `compare` action's run-time pin
//! (`AppliedLastFrame == frame.Dirty.CountAsLong` on a pulse frame) is that half,
//! and story #1444's mutation drives the scan by making `Apply` walk `Rects`.
//!
//! **The samples may hold no `unsafe`.** A sample is copied into a consumer's
//! `Assets/` and compiles into `Assembly-CSharp`, which does not allow unsafe
//! code and which nothing in this repository configures. `Runtime/FrameRows.cs`
//! is the seam that reads the runtime's rows, inside the package whose assembly
//! definition does allow it.

use package_gate::cs_scan;

/// Under `package_gate::PACKAGE_PATH`.
const SHOWCASE_DIR: &str = "Samples~/Showcase";

/// The files this story adds under that directory.
const ADDED: [&str; 4] = [
    "CanvasScene.cs",
    "CanvasSprites.cs",
    "DashsceneCanvasBaseline.cs",
    "CanvasText.cs",
];

fn showcase(name: &str) -> String {
    let path = package_gate::root()
        .join(package_gate::PACKAGE_PATH)
        .join(SHOWCASE_DIR)
        .join(name);
    std::fs::read_to_string(&path).unwrap_or_else(|e| panic!("{}: {e}", path.display()))
}

fn justfile() -> String {
    let path = package_gate::root().join("justfile");
    std::fs::read_to_string(&path).unwrap_or_else(|e| panic!("{}: {e}", path.display()))
}

/// Rule 5: one loop, over the dirty set, and over nothing else.
#[test]
fn apply_walks_the_dirty_set_and_never_the_element_list() {
    let scanned = cs_scan::blank_comments_and_strings(&showcase("CanvasScene.cs"));
    let (start, end) = cs_scan::member_body(&scanned, "public void Apply(DsFrame frame)");
    let body = cs_scan::squeeze(&scanned[start..end]);

    assert!(
        body.contains("var dirty = FrameRows.Of<uint>(frame.Dirty);"),
        "the dirty set is the span the loop walks: {body}"
    );
    assert!(
        body.contains("for (var d = 0; d < dirty.Length; d++)"),
        "the one loop is bounded by the dirty count: {body}"
    );
    assert!(
        body.contains("var i = (int)dirty[d];"),
        "the element index comes from the dirty set: {body}"
    );

    // `ElementCount` and the two counts among them: each is a way to bound a
    // loop by the whole scene, and `_count` — the cached length the class keeps
    // for `ElementCount` — is refused here for the same reason, so a bounds
    // check cannot become a walk.
    for forbidden in [
        "_elements.Count",
        "frame.Rects.Count",
        "rects.Length",
        "foreach (",
        "ElementCount",
        "_count",
    ] {
        assert!(
            !body.contains(forbidden),
            "Apply reaches every element through `{forbidden}`: {body}"
        );
    }

    // **The loop's index must reach the row, not just exist.** Scoping the scan
    // to the bounds and the index source left `Isolate(_elements[0])` green — a
    // loop that walks the dirty set and applies the same element every time,
    // measured. Naming the three subscripted reads is what closes that.
    for used in [
        "Isolate(_elements[i]);",
        "Place(_elements[i], rects[i]);",
        "Tint(_elements[i], rects[i], PaintOf(rects[i], entries), frame);",
        "AppliedLastFrame++;",
        "NoteTextChange(_elements[i], rects[i], frame);",
    ] {
        assert!(
            body.contains(used),
            "Apply's loop does not carry `{used}`, so the index it reads from the \
             dirty set may reach no row: {body}"
        );
    }

    // **The counter is incremented, never assigned.** `AppliedLastFrame =
    // dirty.Length` before the loop made the run-time pin that compares it
    // against `frame.Dirty.CountAsLong` a tautology — the two are the same
    // number by construction, so emptying the loop body left it green.
    assert!(
        body.contains("AppliedLastFrame = 0;"),
        "AppliedLastFrame is zeroed before the loop and counted inside it; \
         assigning the span's length makes the run-time pin compare a number \
         against itself: {body}"
    );
    assert!(
        !body.contains("AppliedLastFrame = dirty.Length"),
        "AppliedLastFrame is assigned the dirty count rather than counting the \
         rows the loop actually wrote, which is the tautology the pin died of: \
         {body}"
    );

    assert_eq!(
        body.matches("for (").count(),
        1,
        "exactly one loop in Apply: {body}"
    );
    assert!(
        !body.contains("while ("),
        "a `while` walks as well as a `for` does, and the loop count above \
         cannot see one: {body}"
    );
}

/// A stroke's `Image` leaves its middle out, and its sprite holds no ink there.
///
/// Transparent pixels cost what any other does and change no picture, so no
/// capture can fail on either half. `unity/demo/canvas-census.txt` pins the
/// result in a player, which CI does not run; this holds the lines it
/// depends on.
#[test]
fn a_stroke_leaves_its_middle_out() {
    let scene = cs_scan::blank_comments_and_strings(&showcase("CanvasScene.cs"));
    let (start, end) = cs_scan::member_body(&scene, "private void MakeRing(Element element)");
    let ring = cs_scan::squeeze(&scene[start..end]);
    assert!(
        ring.contains("element.Ring.fillCenter = false;"),
        "a stroke's Image draws its stretched centre: {ring}"
    );
    assert_eq!(
        scene.matches("fillCenter =").count(),
        1,
        "fillCenter is assigned twice"
    );
    assert!(
        ring.contains("element.Ring.type = Image.Type.Sliced;"),
        "only a sliced Image leaves its centre out: {ring}"
    );
    assert_eq!(
        ring.matches("_sprites.Ring(").count(),
        1,
        "the stroke's Image does not take the stroke's sprite: {ring}"
    );
    assert_eq!(
        scene.matches("_sprites.Ring(").count(),
        ring.matches("_sprites.Ring(").count(),
        "a stroke sprite is given to an Image outside MakeRing, which is where \
         fillCenter is turned off"
    );

    let sprites = cs_scan::blank_comments_and_strings(&showcase("CanvasSprites.cs"));
    let (start, end) = cs_scan::member_body(&sprites, "public static int Border(");
    let border = cs_scan::squeeze(&sprites[start..end]);
    assert!(
        border.contains("Mathf.Max(radius, Inset(strokeWidth, align)) + Pad(strokeWidth, align)"),
        "the 9-slice border omits the stroke's inward reach, so the stretched \
         centre of a stroke on square corners is opaque: {border}"
    );
    let (start, end) = cs_scan::member_body(&sprites, "private static float Inset(");
    let inset = cs_scan::squeeze(&sprites[start..end]);
    assert!(
        inset.contains("return Mathf.Max(strokeWidth, 0.0f) - Outset(strokeWidth, align);"),
        "the inward reach is not the width less the outward one: {inset}"
    );
}

/// D2 rule 2: a solid fill and a solid stroke are one `Image`, and stay one
/// when a pulse hides the rect.
#[test]
fn a_solid_fill_and_stroke_are_one_image() {
    let scene = cs_scan::blank_comments_and_strings(&showcase("CanvasScene.cs"));
    let (start, end) = cs_scan::member_body(&scene, "private Element Make(");
    let make = cs_scan::squeeze(&scene[start..end]);
    assert!(
        make.contains(
            "element.OneImage = entry.Fill.Tag == PaintTag.Solid && entry.Stroke.Count > 0; \
             if (entry.Stroke.Count > 0 && !element.OneImage) { MakeRing(element); }"
        ),
        "a solid fill and a solid stroke are not one Image: {make}"
    );

    let (start, end) = cs_scan::member_body(&scene, "private void Tint(");
    let tint = cs_scan::squeeze(&scene[start..end]);
    assert!(
        tint.contains("if (element.OneImage && (hasFill || hasStroke))"),
        "a hidden rect, which has neither, is made two Images: {tint}"
    );
}

/// D2 rule 9, as far as a scan sees it: a commit applies the clip, a gradient
/// that one box cuts is baked with it, and a rounded cut is a `Mask` where a
/// straight one is a `RectMask2D`. `compare` checks the result, which CI does
/// not run.
#[test]
fn a_clip_is_applied_by_the_means_that_the_record_names() {
    let scene = cs_scan::blank_comments_and_strings(&showcase("CanvasScene.cs"));
    for (member, code, what) in [
        (
            "private void Tint(",
            "Clip(element, rect, frame); var hasFill",
            "a commit does not apply the rect's clip region",
        ),
        (
            "private void ClipInk(",
            "element.BakedClip = null; \
             if (paints && element.GradientRow >= 0 && element.Ring == null && rect.Rotation == 0.0f) \
             { var cutting = Cutting(new List<Rect> { paint }, element.Clips); \
             if (cutting.Count == 1 && (element.BakedStops == null \
             || StillBaked(element, rect, ClipInTheNode(cutting[0].Box, rect)))) \
             { element.BakedClip = cutting[0].Box; } }",
            "a gradient that one box cuts is not baked at its clipped shape",
        ),
        (
            "private MaskObjects NewMasks(",
            "if (cut == Cut.Corner) { var shape = host.AddComponent<Image>(); \
             shape.type = Image.Type.Sliced; shape.raycastTarget = false; \
             host.AddComponent<Mask>().showMaskGraphic = false; } \
             else { host.AddComponent<RectMask2D>(); }",
            "a rounded cut is not a Mask, or a straight one not a RectMask2D",
        ),
    ] {
        let (start, end) = cs_scan::member_body(&scene, member);
        let body = cs_scan::squeeze(&scene[start..end]);
        assert!(body.contains(code), "{what}: {body}");
    }
}

/// What the `compare` action checks beside the bands, and that a failure of it
/// fails the recipe. CI does not run the recipe, so this holds its lines.
#[test]
fn the_compare_action_fails_on_what_it_checks() {
    let justfile = justfile();
    let recipe = package_gate::recipe_code(&justfile, "unity-demo");
    let body = cs_scan::squeeze(&recipe);
    for (line, what) in [
        (
            "for side in painter canvas census; do",
            "the three runs are not the painter's, the Canvas's and the census",
        ),
        (
            "judge=(-renderer canvas -judge \"${out}/2340x1080\" -judge-size 2340x1080)",
            "the census run is not at the extent D1 names",
        ),
        (
            "bands=\"00=0.051 00-changed=0.051 00-pulsed=0.051 01=0.106 01-changed=0.106 \
             01-pulsed=0.106 02=0.032 02-changed=0.032 02-pulsed=0.032 03=0.007 \
             03-changed=0.007 03-pulsed=0.007 04=0.048 05=0.001 06=0\"",
            "a band moved: change it here too, with the reading it comes from",
        ),
        (
            r#"exit 1
      fi
      for band in ${bands}; do
        if [ ! -f "${out}/painter/${band%%=*}.png" ]; then
          echo "FAIL ${band%%=*}.png has a band and no picture" >> "${report}"
          status=1
        fi
      done"#,
            "a band whose picture is missing passes",
        ),
        (
            r#"band="$(printf '%s\n' ${bands} | sed -n "s/^${name%.png}=//p")"
        if [ -z "${band}" ]; then
          echo "FAIL ${name} has no band" >> "${report}"
          status=1
          continue
        fi
        json="$(COMPARE_THRESHOLD=2 cargo run -q -p goldens --bin compare-images \
          "${left}" "${right}")"
        fraction="$(printf '%s' "${json}" | jq -r .fraction)"
        delta="$(printf '%s' "${json}" | jq -r .max_channel_delta)"
        verdict="PASS"
        if awk -v f="${fraction}" -v b="${band}" 'BEGIN { exit !(f > b) }'; then
          verdict="FAIL"
          status=1
        fi
        echo "${verdict} ${name} fraction ${fraction} band ${band} max_channel_delta ${delta}" \
          >> "${report}"
      done"#,
            "a picture is not held to its band",
        ),
        (
            r#"points="00=30,293 00=139,353 00=20,125 00=90,182 01=392,279
        03=15,30 03=17,30 03=30,15 03=30,17 03=126,90 03=128,90 03=90,110 03=90,112
        03=371,60 03=372,60 03=320,99 03=320,100 03=290,35 03=288,34 03=248,23
        03=239,184 03=240,184 03=319,184 03=320,184 03=280,143 03=280,144
        03=280,223 03=280,224 03=246,151 03=244,149
        03=216,460 03=158,460 03=163,449 03=200,460 03=433,452
        03-pulsed=96,456 03-pulsed=296,462 01-changed=91,173"
      for point in ${points}; do
        name="${point%%=*}.png"
        pair="$(COMPARE_AT="${point#*=}" cargo run -q -p goldens --bin compare-images \
          "${out}/painter/${name}" "${out}/canvas/${name}")"
        if ! printf '%s\n' "${pair}" | tr -c '0-9\n' ' ' | awk '
          NF != 10 { exit 1 }
          { for (c = 3; c <= 5; c++) if ($c - $(c + 4) > 2 || $(c + 4) - $c > 2) exit 1 }'; then
          echo "FAIL ${name} differs at a point that is read: ${pair}" >> "${report}"
          status=1
        fi
      done"#,
            "the points are not read, or not on both sides",
        ),
        (
            "if ! diff \"${root}/unity/demo/canvas-census.txt\" \\ \
             <(sed -n 's/^\\[showcase\\] census //p' \"${out}/canvas.log\" \"${out}/census.log\") \\ \
             > \"${out}/census.diff\"; then",
            "the census is not compared with the committed one",
        ),
        (
            "cat \"${out}/census.diff\" >> \"${report}\" status=1 fi",
            "a census that differs does not fail the action",
        ),
        (
            "cat \"${report}\" if [ \"${status}\" -ne 0 ]; then \
             echo \"unity-demo: FAILED, by the lines above.\" >&2 \
             echo \"unity-demo: captures under ${out}\" >&2 exit 1 fi",
            "a failed check does not end the action with an error",
        ),
    ] {
        let line = cs_scan::squeeze(line);
        assert!(body.contains(&line), "{what}. `unity-demo` lacks: {line}");
    }
    for once in ["bands=", "points="] {
        assert_eq!(body.matches(once).count(), 1, "`{once}` is assigned twice");
    }

    let path = package_gate::root().join("unity/demo/canvas-census.txt");
    let census = std::fs::read_to_string(&path).expect("the committed census");
    for scene in ["surfaces", "typography", "layout", "canvas fixture"] {
        for extent in ["640x480", "2340x1080"] {
            for when in ["", " after 1 pulse(s)", " after 4 pulse(s)"] {
                let line = format!("scene {scene} at {extent}{when}: ");
                assert_eq!(
                    census.lines().filter(|l| l.starts_with(&line)).count(),
                    1,
                    "canvas-census.txt has no one line for `{line}`"
                );
            }
        }
    }

    assert!(
        census.contains("clip: solids, strokes and gradients that clip boxes cut at 2340x1080: ")
    );
    for line in census.lines() {
        assert!(
            line.contains(" stroke(s) with 0 filled middle(s), "),
            "a stroke draws its empty middle: {line}"
        );
        assert!(
            !(line.starts_with("scene canvas fixture") && line.contains(", 0 mask(s)")),
            "the fixture drives no Mask: {line}"
        );
    }

    let baseline = cs_scan::blank_comments_only(&showcase("DashsceneCanvasBaseline.cs"));
    let (start, end) = cs_scan::member_body(&baseline, "private void LogCensus(string when)");
    let log = cs_scan::squeeze(&baseline[start..end]);
    assert!(
        log.contains(
            "Debug.Log($\"[showcase] census {Label(_index)} at \
             {Drawable.x}x{Drawable.y}{when}: \" + _scene.Census(compared));"
        ),
        "the judged Canvas run does not write what the scene counts: {log}"
    );
}

/// `-judge-size` takes `<width>x<height>`, refuses anything else, and a refusal
/// ends a judged run.
#[test]
fn a_judge_size_that_is_no_extent_is_refused() {
    let baseline = cs_scan::blank_comments_only(&showcase("DashsceneCanvasBaseline.cs"));
    let (start, end) = cs_scan::member_body(
        &baseline,
        "private static Vector2Int? JudgeSizeFromArguments(string[] args)",
    );
    let parse = cs_scan::squeeze(&baseline[start..end]);
    assert!(
        parse.contains(
            "var parts = (ArgumentAfter(args, \"-judge-size\") ?? string.Empty).Split('x'); \
             return parts.Length == 2 \
             && int.TryParse(parts[0], NumberStyles.None, CultureInfo.InvariantCulture, out var width) \
             && int.TryParse(parts[1], NumberStyles.None, CultureInfo.InvariantCulture, out var height) \
             && width > 0 && height > 0 ? new Vector2Int(width, height) : (Vector2Int?)null;"
        ),
        "a malformed or empty extent is not answered with null: {parse}"
    );
    let (start, end) = cs_scan::member_body(&baseline, "private void Awake()");
    let awake = cs_scan::squeeze(&baseline[start..end]);
    assert!(
        awake.contains(
            "var size = JudgeSizeFromArguments(args); if (size == null) { \
             Fail(\"-judge-size takes <width>x<height>, both above zero, and got '\""
        ),
        "a refused extent does not end the run: {awake}"
    );
}

/// The samples stay safe, and the package's seam is what reads the rows.
#[test]
fn no_sample_this_story_adds_declares_unsafe() {
    for name in ADDED {
        let scanned = cs_scan::blank_comments_and_strings(&showcase(name));
        assert!(
            !scanned.contains("unsafe"),
            "{SHOWCASE_DIR}/{name} declares `unsafe`. A sample compiles into \
             Assembly-CSharp, which does not allow it; Runtime/FrameRows.cs is the \
             seam that reads a DsSlice's rows."
        );
    }

    let seam = package_gate::root()
        .join(package_gate::PACKAGE_PATH)
        .join("Runtime/FrameRows.cs");
    let source =
        std::fs::read_to_string(&seam).unwrap_or_else(|e| panic!("{}: {e}", seam.display()));
    let scanned = cs_scan::blank_comments_and_strings(&source);
    assert!(
        scanned.contains("public static unsafe ReadOnlySpan<T> Of<T>(DsSlice slice)"),
        "Runtime/FrameRows.cs no longer carries the accessor the samples read rows \
         through, so the assertion above holds them to nothing."
    );
}

/// The forbidden-call half of issue #1469's fix, over one file: no
/// `File.ReadAllText(`/`ReadAllBytes(`/`OpenRead(` call anywhere in `file`
/// has an argument naming `streamingAssetsPath`.
///
/// **A shared helper because the check itself, not only its target, must run
/// against every file the fix touches** — `DashsceneCanvasBaseline.cs`,
/// `DashsceneShowcase.cs`, and `StreamingAssetText.cs` itself. A regression
/// that reintroduced the direct read inside the shared reader, rather than in
/// either caller, would pass a check scoped to the callers alone.
fn assert_no_direct_streaming_assets_path_read(file: &str, scanned: &str) {
    // The capture path's `File.WriteAllBytes`/`File.AppendAllText` write to
    // `_judgeDirectory`, the caller-provided `-judge <dir>` argument, and are
    // untouched by this — only a read whose argument NAMES
    // `streamingAssetsPath` is forbidden.
    for call in ["File.ReadAllText(", "File.ReadAllBytes(", "File.OpenRead("] {
        for args in cs_scan::call_arguments(scanned, call) {
            assert!(
                !args.contains("streamingAssetsPath"),
                "{file}: {call}{args}) reads a StreamingAssets path directly with \
                 `File`, which cannot open a path inside the APK on Android \
                 (issue #1469)"
            );
        }
    }
}

/// The replacement half, over one showcase component: each of the three call
/// sites — the `entry.text` branch, the manifest read, and the font cascade
/// — routes through the shared `StreamingAssetText` reader.
///
/// **The `entry.text` check is scoped to the branch itself, not to the
/// enclosing method.** `LoadEntry`/`Show` also carries the `else` branch,
/// which legitimately calls `StreamingAssetDocument.Resolve` directly for the
/// mapped-document path — a check scoped to the whole method would still pass
/// a mutation that moved the correct call into that unreachable branch while
/// the `entry.text` branch called something else entirely. `entry_text_anchor`
/// names the branch's own condition (`"else if (entry.text)"` /
/// `"if (entry.text)"`), and `member_body` — written for a member's signature
/// — works identically for any text immediately followed by the `{...}` block
/// to scope: an `if`'s condition is not a signature, but the brace-matching it
/// needs is the same.
///
/// **Shared by both showcase components**, because both carried the identical
/// defect: `DashsceneCanvasBaseline` is what #1469 measured, and
/// `DashsceneShowcase`'s own byte reader had the same `File`-on-Android defect,
/// latent only because no showcase entry exercised its font cascade. A scan
/// that checked one file and not the other would stay green over a
/// regression that reintroduced the broken read in whichever file it did not
/// cover.
fn assert_reads_through_the_shared_resolver(
    file: &str,
    scanned: &str,
    entry_text_anchor: &str,
    manifest_signature: &str,
) {
    let (entry_start, entry_end) = cs_scan::member_body(scanned, entry_text_anchor);
    assert!(
        scanned[entry_start..entry_end].contains("StreamingAssetText.ReadBytes(entry.path)"),
        "{file}: the `entry.text` branch (`{entry_text_anchor}`) no longer reads \
         through StreamingAssetText"
    );

    let (manifest_start, manifest_end) = cs_scan::member_body(scanned, manifest_signature);
    assert!(
        scanned[manifest_start..manifest_end]
            .contains("StreamingAssetText.ReadStreamingAssetText("),
        "{file}: {manifest_signature} no longer reads the manifest through \
         StreamingAssetText"
    );

    // Unlike `entry_text_anchor` and `manifest_signature`, `Cascade`'s own
    // signature is identical in both files, so it is not a parameter.
    let (cascade_start, cascade_end) =
        cs_scan::member_body(scanned, "private IReadOnlyList<TextFontFace> Cascade()");
    let cascade = &scanned[cascade_start..cascade_end];
    for field in ["FontBytes", "AtlasPng", "AtlasMetrics"] {
        assert!(
            cascade.contains(&format!("{field} = StreamingAssetText.ReadBytes(")),
            "{file}: Cascade's {field} no longer reads through StreamingAssetText: \
             {cascade}"
        );
    }
}

#[test]
fn the_baseline_reads_streaming_assets_only_through_the_shared_resolver() {
    let file = "DashsceneCanvasBaseline.cs";
    let scanned = cs_scan::blank_comments_and_strings(&showcase(file));
    assert_no_direct_streaming_assets_path_read(file, &scanned);
    assert_reads_through_the_shared_resolver(
        file,
        &scanned,
        "else if (entry.text)",
        "private bool LoadManifest()",
    );
}

/// `DashsceneShowcase` carried the identical defect `DashsceneCanvasBaseline`
/// did, and this commit fixed both — so both are pinned. Without this, a
/// regression reintroducing the direct `File` read in `DashsceneShowcase.cs`
/// specifically would pass every check above, since none of them read this
/// file.
#[test]
fn the_showcase_reads_streaming_assets_only_through_the_shared_resolver() {
    let file = "DashsceneShowcase.cs";
    let scanned = cs_scan::blank_comments_and_strings(&showcase(file));
    assert_no_direct_streaming_assets_path_read(file, &scanned);
    assert_reads_through_the_shared_resolver(
        file,
        &scanned,
        "if (entry.text)",
        "private void LoadManifest()",
    );
}

/// The shared reader itself: no forbidden direct read has been reintroduced
/// inside it, and it actually reads the range `Resolve` returned rather than
/// merely mentioning the resolver somewhere in its body.
///
/// **Tied to `range`'s own fields, not to the word `Resolve`.** A scan that
/// only checked for the substring `StreamingAssetDocument.Resolve(` would
/// still pass a mutation that resolved the range and then discarded it,
/// reading through the original `Application.streamingAssetsPath` path
/// instead — measured. Requiring the read calls to name `range.ContainerPath`
/// / `range.Offset` ties the read to what `Resolve` actually returned, since
/// `range` has no other origin in this method.
#[test]
fn the_shared_reader_resolves_and_reads_the_range_it_resolved() {
    let shared = cs_scan::blank_comments_and_strings(&showcase("StreamingAssetText.cs"));
    assert_no_direct_streaming_assets_path_read("StreamingAssetText.cs", &shared);

    let (bytes_start, bytes_end) =
        cs_scan::member_body(&shared, "internal static byte[] ReadBytes(string relative)");
    let bytes_body = cs_scan::squeeze(&shared[bytes_start..bytes_end]);
    assert!(
        bytes_body.contains("var range = StreamingAssetDocument.Resolve(relative);"),
        "StreamingAssetText.ReadBytes does not resolve through StreamingAssetDocument: \
         {bytes_body}"
    );
    assert!(
        bytes_body.contains("File.ReadAllBytes(range.ContainerPath)"),
        "StreamingAssetText.ReadBytes's whole-file read no longer reads the range \
         Resolve returned, so resolving and then discarding the result would still \
         satisfy the check above: {bytes_body}"
    );
    assert!(
        bytes_body.contains("new FileStream( range.ContainerPath, FileMode.Open, FileAccess.Read)")
            && bytes_body.contains("stream.Seek((long)range.Offset, SeekOrigin.Begin)"),
        "StreamingAssetText.ReadBytes's windowed (Android) read no longer reads the \
         range Resolve returned: {bytes_body}"
    );

    let (text_start, text_end) = cs_scan::member_body(
        &shared,
        "internal static string ReadStreamingAssetText(string relative)",
    );
    let text_body = &shared[text_start..text_end];
    assert!(
        text_body.contains("ReadBytes("),
        "StreamingAssetText.ReadStreamingAssetText no longer reads through ReadBytes, \
         so it could diverge from the byte reader's resolver path"
    );
    // A manifest saved with a UTF-8 BOM decodes to a leading U+FEFF that
    // `File.ReadAllText` (what this reader replaced) stripped automatically;
    // `Encoding.UTF8.GetString` does not, so `JsonUtility` would refuse a
    // manifest that parsed fine before this reader existed. Checking only
    // that the method calls `ReadBytes(` (above) would stay green if this
    // strip were ever deleted.
    //
    // **The whole ternary, as one string, not its two halves separately.**
    // Two independent `contains` checks for `text[0] == '﻿'` and
    // `text.Substring(1)` both still pass if the branches are swapped —
    // stripping the byte when the BOM is ABSENT and keeping it when present,
    // the opposite of the intended behaviour — measured. Squeezed so the
    // pin does not also pin how the line wraps.
    let text_squeezed = cs_scan::squeeze(text_body);
    assert!(
        text_squeezed
            .contains("text.Length > 0 && text[0] == '\\uFEFF' ? text.Substring(1) : text;"),
        "StreamingAssetText.ReadStreamingAssetText no longer strips a leading UTF-8 \
         BOM, or strips it on the wrong branch: {text_squeezed}"
    );
}

/// The `drew` line, in the shape `just unity-demo`'s `cycle` action reads.
///
/// **Read with the comments blanked and the STRINGS kept.** The scanner this
/// crate uses everywhere else blanks string bodies, so a test written on it
/// would find nothing whatever the file says; blanking only the comments is what
/// makes a comment quoting the message fail to satisfy this and the message
/// itself satisfy it.
#[test]
fn the_baseline_logs_the_drew_line_the_cycle_recipe_reads() {
    let code = cs_scan::blank_comments_only(&showcase("DashsceneCanvasBaseline.cs"));
    let squeezed = cs_scan::squeeze(&code);

    assert!(
        squeezed.contains("Debug.Log($\"[showcase] drew {Label(_index)}: {_scene.ElementCount} \""),
        "the canvas `drew` line names the entry and its element count in code"
    );
    assert!(
        squeezed.contains("element(s) through the canvas"),
        "the canvas `drew` line carries the phrase the report reads"
    );
    assert!(
        squeezed
            .contains("Debug.Log($\"[showcase] entries: {TotalCount} ({SceneCount} scene(s), \""),
        "the census line the `cycle` action waits for is written by whichever \
         component drives, and under `-renderer` that is this one"
    );
    assert!(
        squeezed.contains("Debug.Log($\"[showcase] all {TotalCount} entries drew \""),
        "the line the `cycle` action's bound is satisfied by is written here too"
    );
}

/// The bake shader is staged where a player build keeps it, by both recipes.
///
/// **It sits outside the package deliberately**, and that is what this pins from
/// the other side. `shader_pragmas.rs` holds every `.shader` INSIDE
/// `unity/com.driftsys.dashscene` to being a painter material class registered
/// by `PaintShaders` and sitting under `Runtime/Resources/`; this one registers
/// with no `BatchRendererGroup` and belongs to no material class. Outside the
/// package it is invisible to `Resources.Load` unless a recipe stages it, and a
/// shader `Shader.Find` cannot resolve is a `CanvasSprites` that throws at load
/// — which is a failure at the end of a player build rather than at the start of
/// one, so it is pinned here.
#[test]
fn both_demo_recipes_stage_the_bake_shader_into_resources() {
    let shader = package_gate::root().join("unity/demo/SpriteBake.shader");
    let source =
        std::fs::read_to_string(&shader).unwrap_or_else(|e| panic!("{}: {e}", shader.display()));
    assert_eq!(
        package_gate::declared_shader_name(&source).as_deref(),
        Some("Dashscene/Samples/SpriteBake"),
        "the bake shader's declared name is what CanvasSprites resolves it by"
    );
    assert!(
        source.contains("#include \"Packages/com.driftsys.dashscene/Runtime/Shaders/Sdf.hlsl\""),
        "R-T5: the bake evaluates the generated shader library rather than a third \
         copy of the rounded-box distance written in C#"
    );

    let names: Vec<String> = package_gate::shader_sources()
        .into_iter()
        .map(|(path, _)| path)
        .collect();
    assert!(
        !names.iter().any(|path| path.ends_with("SpriteBake.shader")),
        "the bake shader has moved INSIDE the package, where four assertions in \
         shader_pragmas.rs hold every shader to being a registered painter material \
         class at Runtime/Resources/. The shaders the package ships are {names:?}."
    );

    let justfile = justfile();
    for recipe in ["unity-demo", "unity-demo-android"] {
        let body = package_gate::recipe_code(&justfile, recipe);
        // **One statement, not two substrings.** Asserting the source path and
        // the destination directory separately passed over a `cp` redirected to
        // `Assets/Plugins/` with the now-orphaned `mkdir -p .../Assets/Resources`
        // left in place — measured. The copy is what has to be right.
        assert!(
            body.contains(
                "cp \"${root}/unity/demo/SpriteBake.shader\" \"${project}/Assets/Resources/\""
            ),
            "`{recipe}` does not copy unity/demo/SpriteBake.shader into \
             Assets/Resources/ in one statement, so Shader.Find returns null in \
             the player it builds and a player build strips a shader no scene \
             references (issue #1313)."
        );
    }
}

/// Rule 4's inputs: the fonts are staged, the assets are built, and the two
/// sides agree on the name.
///
/// **The prefix is the whole contract between them.** `DemoFonts` writes
/// `Assets/Resources/<prefix><face key>.asset` and `CanvasText` loads
/// `<prefix><face key>`, where the key comes from `ds_demo_face_key` — so
/// neither side holds a list of faces and a disagreement about the PREFIX is the
/// one way they can both look right and never meet. A missing asset is a warning
/// and a counted refusal at run time, which is visible; a prefix that drifted
/// would make every run refuse, which reads as a font problem rather than as a
/// naming one.
#[test]
fn the_font_assets_the_canvas_loads_are_the_ones_the_recipes_build() {
    let canvas_text = showcase("CanvasText.cs");
    let scanned = cs_scan::blank_comments_only(&canvas_text);
    assert!(
        cs_scan::squeeze(&scanned)
            .contains("public const string ResourcePrefix = \"DashsceneFont-\";"),
        "CanvasText's resource prefix has moved; DemoFonts writes the other half of \
         this name."
    );

    let demo_fonts = package_gate::root().join("unity/demo/DemoFonts.cs");
    let source = std::fs::read_to_string(&demo_fonts)
        .unwrap_or_else(|e| panic!("{}: {e}", demo_fonts.display()));
    let fonts = cs_scan::squeeze(&cs_scan::blank_comments_only(&source));
    assert!(
        fonts.contains("public const string Prefix = \"DashsceneFont-\";"),
        "DemoFonts' prefix and CanvasText's ResourcePrefix are the same string, and \
         they have drifted apart."
    );
    assert!(
        fonts.contains("AssetDatabase.AddObjectToAsset(created.atlasTextures[0], created);")
            && fonts.contains("AssetDatabase.AddObjectToAsset(created.material, created);"),
        "a TMP font asset saved without its atlas texture and its material loads with \
         neither, which is a TMP_Text that renders nothing and reports nothing."
    );

    let justfile = justfile();
    for recipe in ["unity-demo", "unity-demo-android"] {
        let body = package_gate::recipe_code(&justfile, recipe);
        assert!(
            body.contains("-executeMethod DemoFonts.Create"),
            "`{recipe}` stages no font assets, so the Canvas draws no text at all — \
             which reads as a large difference rather than as a missing input."
        );
        // **Source and staged stem in one statement, for the shader's reason
        // and one more.** `Inter-Regular.otf` already appears twice in
        // `unity-demo` — once in the text document's cascade check and once
        // here — so a bare substring for it is satisfied by the OTHER line, and
        // deleting this copy left the assertion green with `Assets/Fonts`
        // missing the file `DemoFonts.Create` reads.
        //
        // The staged stem is the producer's own face key, which is what
        // `CanvasText` loads the asset by; pinning the pair here is what makes
        // a reweighted face a red gate rather than a silently text-free Canvas.
        for (source, staged) in [
            (
                "corpus/fonts/inter/Inter-Regular.otf",
                "Assets/Fonts/Inter-400.otf",
            ),
            (
                "corpus/fonts/inter/Inter-SemiBold.otf",
                "Assets/Fonts/Inter-600.otf",
            ),
            (
                "corpus/fonts/noto-sans-arabic/NotoSansArabic-Regular.ttf",
                "Assets/Fonts/NotoSansArabic-400.ttf",
            ),
        ] {
            let statement =
                format!("cp \"${{root}}/{source}\" \\\n      \"${{project}}/{staged}\"");
            assert!(
                body.contains(&statement),
                "`{recipe}` does not stage {source} as {staged} in one statement. \
                 The showcase's cascade is those three faces and the staged stem is \
                 the face key `ds_demo_face_key` answers, so a run shaped by a face \
                 the player does not carry under that name is a counted refusal \
                 rather than a drawn word."
            );
        }
    }
}

/// Both recipes give the project the package the Canvas needs.
///
/// `com.unity.ugui` carries `UnityEngine.UI` and TextMeshPro, and URP does not
/// depend on it — so without this line every sample this story adds fails to
/// compile, in the player build rather than in any check that runs in seconds.
#[test]
fn every_project_that_compiles_the_samples_resolves_ugui() {
    let justfile = justfile();
    for recipe in ["unity-demo", "unity-demo-android", "unity-editor"] {
        let body = package_gate::recipe_code(&justfile, recipe);
        assert!(
            body.contains("com.unity.ugui"),
            "`{recipe}` compiles the package's samples and writes a manifest \
             without com.unity.ugui. URP does not depend on it, so UnityEngine.UI \
             and TMPro resolve to nothing there."
        );
    }
}

/// `-pulse <seconds>` holds a scene in one state for a whole reading.
///
/// D1 of `docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`
/// reads every scene **at rest** and **during a transition**, and says a dump
/// spanning both states describes neither. A fixed 2.5 s pulse whose spring
/// settles in about 1.5 s puts both states inside every `--latency` dump, so
/// the period is the player's argument: `0` never pulses, which is at rest, and
/// a period shorter than the settle keeps a spring in flight.
///
/// **The period the loop compares against is the argument's, never the
/// constant.** A loop still reading `PulseSeconds` would ignore `-pulse` and
/// print a readback line claiming otherwise.
#[test]
fn the_pulse_period_is_the_argument_and_zero_never_pulses() {
    let scanned = cs_scan::blank_comments_and_strings(&showcase("DashsceneCanvasBaseline.cs"));
    let (start, end) = cs_scan::member_body(&scanned, "private void PulseIfShowingAScene()");
    let body = cs_scan::squeeze(&scanned[start..end]);

    assert_eq!(
        cs_scan::first_if_condition(&body),
        "_pulseSeconds <= 0.0f",
        "the zero guard is the body's first `if`, so nothing before it adds to \
         `_sincePulse` or pulses: {body}"
    );
    assert!(
        body.contains("if (_pulseSeconds <= 0.0f) { return; }"),
        "a period of zero returns before any pulse: {body}"
    );
    assert!(
        body.contains("if (_sincePulse < _pulseSeconds)")
            && body.contains("_sincePulse -= _pulseSeconds;"),
        "the loop waits for the argument's period: {body}"
    );
    assert!(
        !body.contains("PulseSeconds)") && !body.contains("-= PulseSeconds"),
        "the loop no longer reads the constant: {body}"
    );

    let parse = body_with_strings(
        "DashsceneCanvasBaseline.cs",
        "public static float? PulseFromArguments(string[] args)",
    );
    assert!(
        parse.contains("if (Array.IndexOf(args, \"-pulse\") < 0) { return PulseSeconds; }"),
        "no `-pulse` keeps the 2.5 s the demonstration and `-judge` rely on, and \
         only no `-pulse` does: {parse}"
    );
    assert_eq!(
        cs_scan::first_if_condition(&parse),
        "Array.IndexOf(args, \"-pulse\") < 0",
        "the absent flag is the first question asked: {parse}"
    );
    assert!(
        parse.contains(
            "var value = ArgumentAfter(args, \"-pulse\"); return value != null \
             && float.TryParse(value, NumberStyles.Float, CultureInfo.InvariantCulture, \
             out var seconds) && seconds >= 0.0f && !float.IsInfinity(seconds) \
             ? seconds : (float?)null;"
        ),
        "the period is read from `-pulse` in the invariant culture, and a \
         negative, infinite or unparsable one is refused rather than read as \
         the default: {parse}"
    );

    let awake = body_with_strings("DashsceneCanvasBaseline.cs", "private void Awake()");
    // **`-judge` is read before the first `Fail` that `-pulse` can raise.**
    // `Fail` quits only while `_judgeDirectory` is set, so a refusal ahead of
    // the read would leave a judged run up forever, drawing nothing.
    let judge = awake
        .find("_judgeDirectory = ArgumentAfter(args, \"-judge\");")
        .unwrap_or_else(|| panic!("`Awake` reads `-judge`: {awake}"));
    let first_fail = awake
        .find("Fail(")
        .unwrap_or_else(|| panic!("`Awake` can fail: {awake}"));
    assert!(
        judge < first_fail,
        "`-judge` is read before the first `Fail` in `Awake`, so every refusal \
         there quits a judged run: {awake}"
    );
    assert!(
        awake.contains("var pulse = PulseFromArguments(args);"),
        "`Awake` reads the period: {awake}"
    );
    assert!(
        awake.contains("if (pulse == null) { Fail("),
        "a refused period fails the run: {awake}"
    );
    assert!(
        awake.contains(
            "if (Array.IndexOf(args, \"-pulse\") >= 0 \
             && Array.IndexOf(args, \"-judge\") >= 0) { Fail("
        ),
        "`-pulse` beside `-judge` fails the run, a `-judge` with no directory \
         after it included: {awake}"
    );
    assert_eq!(
        cs_scan::assignment_count(&awake, "_pulseSeconds"),
        1,
        "`Awake` sets the period once: {awake}"
    );
    assert!(
        awake.contains("_pulseSeconds = pulse.Value;"),
        "the period set is the one `-pulse` named: {awake}"
    );
    assert!(
        awake.contains(
            "Debug.Log($\"[showcase] pulse: \" + (_pulseSeconds > 0.0f ? \"every \" \
             + _pulseSeconds.ToString(\"R\", CultureInfo.InvariantCulture) + \" s\" \
             : \"off\"));"
        ),
        "the player says which period it took, round-trip formatted so a \
         non-zero period never reads as `0`, and `off` only for zero: {awake}"
    );
}

/// The squeezed body of the member `signature` names in `file`, with comments
/// blanked and string literals kept.
///
/// **The span is found with the strings blanked, then cut from the text that
/// keeps them**, because `member_body` must not count a brace inside a literal
/// and the assertions over this body quote literals. The two scanners keep
/// every char at its position, so the span is carried over in chars.
fn body_with_strings(file: &str, signature: &str) -> String {
    let source = showcase(file);
    let scanned = cs_scan::blank_comments_and_strings(&source);
    let (start, end) = cs_scan::member_body(&scanned, signature);
    let kept = cs_scan::blank_comments_only(&source);
    cs_scan::squeeze(&cs_scan::same_chars(&scanned, start..end, &kept))
}

/// Issue #1524: a changed string is fetched outside the lease, inside the
/// Canvas's measured cost, and only when the glyphs changed.
///
/// The whole of `RefreshText` is held, because no player runs in CI and each of its
/// lines is one that can be left out with the suite still green.
#[test]
fn text_refresh_is_outside_the_lease_and_inside_draw_cost() {
    let update = body_with_strings("DashsceneCanvasBaseline.cs", "private void Update()");
    assert!(
        update.contains(
            "frame.MarkDrawn(); } if (_renderer == Renderer.Canvas) \
             { _scene.RefreshText(_runtime); } var drawTicks ="
        ),
        "refresh must run after the lease closes and before drawTicks: {update}"
    );

    let note = body_with_strings("CanvasScene.cs", "private void NoteTextChange(");
    assert!(
        note.contains(
            "if (hash == element.GlyphHash) { return; } \
             element.GlyphHash = hash; element.TextRun = run; \
             element.TextRow = run < 0 ? default : runs[run]; \
             element.TextRect = rect; _textChanges.Add(element);"
        ),
        "{note}"
    );
    let apply = body_with_strings("CanvasScene.cs", "public void Apply(DsFrame frame)");
    assert!(
        apply.contains(
            "PaintOf(rects[i], entries), frame); \
             NoteTextChange(_elements[i], rects[i], frame); AppliedLastFrame++;"
        ),
        "every dirty row is looked at: {apply}"
    );
    for (name, body) in [("Apply", &apply), ("NoteTextChange", &note)] {
        for call in ["TextOf(", "ReadText(", "RefreshText("] {
            assert!(!body.contains(call), "{name} runs under the lease: {body}");
        }
    }

    let refresh = body_with_strings("CanvasScene.cs", "public void RefreshText(");
    let whole = cs_scan::squeeze(
        r#"
        var clipped = false;
        foreach (var element in _textChanges)
        {
            var source = element.TextRun < 0
                ? string.Empty
                : _text.TextOf(element.TextRun) ?? string.Empty;
            if (source == (element.Text == null ? string.Empty : element.Text.text))
            {
                continue;
            }
            if (source.Length > 0)
            {
                var font = _text.FontFor((int)element.TextRow.Atlas);
                if (font == null)
                {
                    continue;
                }
                if (element.Text == null)
                {
                    element.Text = MakeText(
                        element, element.TextRow, element.TextRect, source, font);
                }
                element.Text.font = font;
            }
            element.Text.text = source;
            _stringChanges++;
            element.TextUnclipped = element.Clips.Length > 0;
            clipped |= element.TextUnclipped;
        }
        if (clipped)
        {
            using (var lease = runtime.AcquireFrame())
            {
                var rects = FrameRows.Of<RectEntry>(lease.Frame.Rects);
                foreach (var element in _textChanges)
                {
                    if (!element.TextUnclipped)
                    {
                        continue;
                    }
                    element.TextUnclipped = false;
                    element.Text.ForceMeshUpdate();
                    ClipInk(element, rects[element.Index], rects);
                }
            }
        }
        _textChanges.Clear();
        "#,
    );
    assert_eq!(
        refresh
            .trim_matches(['{', ' '])
            .trim_end_matches([' ', '}']),
        whole.trim().trim_end_matches([' ', '}'])
    );

    // A text that became empty adds no ink to the clip.
    let ink = body_with_strings("CanvasScene.cs", "private void ClipInk(");
    assert!(
        ink.contains(
            "if (element.Text != null && !string.IsNullOrEmpty(element.Text.text)) \
             { AddGlyphs(element.Text, rect, inks); }"
        ),
        "{ink}"
    );
}

/// The judged run compares the strings themselves, because equal glyphs do not
/// prove equal strings, and says how many it compared.
#[test]
fn a_judged_run_compares_the_placed_strings_with_the_producers() {
    let census = body_with_strings("DashsceneCanvasBaseline.cs", "private void LogCensus(");
    assert!(
        census.contains("compared = _scene.JudgeText(_runtime, Fail);")
            && census.contains("_scene.Census(compared)"),
        "{census}"
    );
    let judge = body_with_strings("CanvasScene.cs", "public int JudgeText(");
    let whole = cs_scan::squeeze(
        r#"
        var indices = new int[_count];
        using (var lease = runtime.AcquireFrame())
        {
            var runs = FrameRows.Of<GlyphRun>(lease.Frame.GlyphRuns);
            for (var r = 0; r < runs.Length; r++)
            {
                var anchor = (int)runs[r].Rect;
                if (anchor < indices.Length && indices[anchor] == 0)
                {
                    indices[anchor] = r + 1;
                }
            }
        }
        var compared = 0;
        foreach (var element in _elements)
        {
            var run = indices[element.Index] - 1;
            var expected = run < 0 ? string.Empty : _text.ReadText(run) ?? string.Empty;
            if (element.Text == null && expected.Length == 0)
            {
                continue;
            }
            compared++;
            var shown = element.Text == null ? string.Empty : element.Text.text;
            if (run >= 0 && expected.Length == 0)
            {
                fail($"text at rect {element.Index}: the producer answers no string "
                     + $"for glyph run {run}.");
            }
            else if (shown != expected)
            {
                fail($"text at rect {element.Index}: Canvas '{shown}', "
                     + $"producer '{expected}'.");
            }
        }
        return compared;
        "#,
    );
    assert_eq!(
        judge.trim_matches(['{', ' ']).trim_end_matches([' ', '}']),
        whole.trim().trim_end_matches([' ', '}'])
    );

    // The committed lines are what a player run is held to, so they must hold a
    // change: a file regenerated from a Canvas that sets nothing reads zero.
    let lines = std::fs::read_to_string(package_gate::root().join("unity/demo/canvas-census.txt"))
        .expect("the committed census");
    // The clip of the fixture's `words-cut` is the tenth `RectMask2D`, and only
    // while its text is longer than the box.
    for (scene, when, masks, tail) in [
        ("typography", 1, None, "1 string change(s), 8"),
        ("typography", 4, None, "4 string change(s), 8"),
        ("canvas fixture", 1, Some(10), "4 string change(s), 4"),
        ("canvas fixture", 4, Some(9), "16 string change(s), 4"),
    ] {
        for extent in ["640x480", "2340x1080"] {
            let entry = format!("scene {scene} at {extent} after {when} pulse(s): ");
            let line = lines
                .lines()
                .find(|line| line.starts_with(&entry))
                .unwrap_or_else(|| panic!("no line `{entry}`"));
            assert!(
                line.ends_with(&format!(", {tail} string(s) compared")),
                "{line}"
            );
            if let Some(masks) = masks {
                assert!(
                    line.contains(&format!(", {masks} rect mask(s), ")),
                    "{line}"
                );
            }
        }
    }
}

/// The hash covers every run of the node, in order, and the arrangement of its
/// glyphs. The whole loop is held, because a skipped run or a reset hash leaves
/// each of its lines in place.
#[test]
fn glyph_signature_visits_every_run_and_glyph_of_the_anchor() {
    let body = body_with_strings("CanvasScene.cs", "private static ulong GlyphSignature(");
    assert!(
        body.contains(
            "for (var r = 0; r < runs.Length; r++) { \
             if (runs[r].Rect != (uint)anchor) { continue; } \
             if (firstRun < 0) { firstRun = r; } \
             var range = runs[r].Glyphs; \
             hash = (hash ^ range.Count) * Prime; \
             for (var g = 0u; g < range.Count; g++) { \
             var quad = quads[(int)(range.Offset + g)]; \
             if (!placed) { origin = quad; placed = true; } \
             hash = (hash ^ quad.GlyphId) * Prime; \
             hash = (hash ^ (uint)Mathf.RoundToInt(quad.X - origin.X)) * Prime; \
             hash = (hash ^ (uint)Mathf.RoundToInt(quad.Y - origin.Y)) * Prime; } } } \
             return hash;"
        ),
        "{body}"
    );
    let load = body_with_strings("CanvasScene.cs", "private void CopyGlyphRuns(");
    assert!(
        load.contains("_elements[i].GlyphHash = GlyphSignature(i, runs, quads, out _);"),
        "{load}"
    );
}

/// Issue #1510: the framing for documents is the one the camera had before the
/// showcase showed an entry. A picture cannot show it, because every
/// `-renderer` run would be framed equally wrong.
#[test]
fn the_document_framing_is_the_one_from_before_the_first_entry() {
    let awake = body_with_strings("DashsceneCanvasBaseline.cs", "private void Awake()");
    let read = awake
        .find("showcase.TryGetDocumentFraming(out _documentSize, out _documentCameraPosition)")
        .expect("the baseline reads the showcase's saved framing");
    let destroy = awake
        .find("DestroyImmediate(showcase);")
        .expect("the baseline destroys the showcase");
    assert!(read < destroy, "{awake}");
    assert!(
        awake.contains(
            "if (!hasDocumentFraming) { _documentSize = _camera.orthographicSize; \
             _documentCameraPosition = _camera.transform.position; }"
        ),
        "{awake}"
    );
    for field in ["_documentSize", "_documentCameraPosition"] {
        assert_eq!(
            cs_scan::assignment_count(&awake, field),
            1,
            "{field} is read from the camera only when the showcase saved none: {awake}"
        );
    }

    let shown = body_with_strings("DashsceneShowcase.cs", "private void Awake()");
    let saved = shown
        .find(
            "_documentSize = startingCamera.orthographicSize; \
             _documentCameraPosition = startingCamera.transform.position; \
             _hasDocumentFraming = true;",
        )
        .expect("the showcase saves the framing and says that it did");
    let first_entry = shown
        .find("Show(opening);")
        .expect("the showcase shows its opening entry");
    assert!(saved < first_entry, "{shown}");
    let whole = cs_scan::blank_comments_and_strings(&showcase("DashsceneShowcase.cs"));
    for field in [
        "_documentSize",
        "_documentCameraPosition",
        "_hasDocumentFraming",
    ] {
        assert_eq!(
            cs_scan::assignment_count(&whole, field),
            1,
            "{field} is saved once, before the first entry"
        );
    }
    let answer = body_with_strings("DashsceneShowcase.cs", "public bool TryGetDocumentFraming(");
    for part in [
        "size = _documentSize;",
        "position = _documentCameraPosition;",
        "return _hasDocumentFraming;",
    ] {
        assert!(answer.contains(part), "{answer}");
    }
}

#[test]
fn renderer_takeover_skips_showcase_painter_and_entry() {
    let awake = body_with_strings("DashsceneShowcase.cs", "private void Awake()");
    assert!(awake.contains("var baseline = DashsceneCanvasBaseline.Requested(Environment.GetCommandLineArgs()); if (!baseline) {"));
    assert!(awake.contains("if (!baseline) { Show(opening); }"));
    let constructor = awake.find("new BrgPainter(").unwrap();
    let guard = awake.find("if (!baseline) {").unwrap();
    let (start, end) = cs_scan::member_body(&awake, "if (!baseline)");
    assert!(guard < constructor && start < constructor && constructor < end);
    assert_eq!(awake.matches("new BrgPainter(").count(), 1);
    assert_eq!(awake.matches("Show(").count(), 1);
}

#[test]
fn painter_counts_all_gpu_storage_fields() {
    let source = std::fs::read_to_string(
        package_gate::root()
            .join(package_gate::PACKAGE_PATH)
            .join("Runtime/Engine/BrgPainter.cs"),
    )
    .unwrap();
    let code = cs_scan::blank_comments_and_strings(&source);
    let buffers = cs_scan::member_body(&code, "public (long Bytes, int Count) CreatedBuffers");
    let textures = cs_scan::member_body(&code, "public (long Bytes, int Count) CreatedTextures");
    let mut fields = 0;
    for line in code.lines().map(str::trim) {
        for (kind, body) in [
            ("GraphicsBuffer", buffers),
            ("Texture2D", textures),
            ("Texture2D[]", textures),
        ] {
            let mut line = line;
            while let Some(rest) = [
                "private ",
                "protected ",
                "internal ",
                "public ",
                "static ",
                "readonly ",
            ]
            .iter()
            .find_map(|modifier| line.strip_prefix(modifier))
            {
                line = rest;
            }
            if let Some(rest) = line.strip_prefix(&format!("{kind} ")) {
                let field = rest.split([' ', ';', '=']).next().unwrap();
                if field.contains('(') {
                    continue;
                }
                fields += 1;
                assert!(
                    if kind == "Texture2D[]" {
                        code[body.0..body.1].contains(&format!("foreach (var texture in {field})"))
                            && code[body.0..body.1]
                                .contains("AddTexture(texture, ref bytes, ref count)")
                    } else {
                        let helper = if kind == "GraphicsBuffer" {
                            "AddBuffer"
                        } else {
                            "AddTexture"
                        };
                        code[body.0..body.1]
                            .contains(&format!("{helper}({field}, ref bytes, ref count)"))
                    },
                    "uncounted {kind} {field}"
                );
            }
        }
    }
    assert_eq!(fields, 9, "a field was added or is no longer read here");
}

#[test]
fn load_entry_refuses_invalid_arguments() {
    let awake = body_with_strings("DashsceneCanvasBaseline.cs", "private void Awake()");
    let (start, end) = cs_scan::member_body(&awake, "if (_loadRequested)");
    assert!(
        awake[start..end].contains(
            "if (!int.TryParse(ArgumentAfter(args, \"-load-entry\"), NumberStyles.None, \
             CultureInfo.InvariantCulture, out _loadEntry) \
             || _loadEntry < 0 || _loadEntry >= TotalCount \
             || Array.IndexOf(args, \"-judge\") >= 0 || Array.IndexOf(args, \"-cycle\") >= 0) \
             { Fail(\"-load-entry requires one valid entry index without -judge or -cycle.\"); \
             return; }"
        ),
        "{}",
        &awake[start..end]
    );
    let showcase = body_with_strings("DashsceneShowcase.cs", "private void Awake()");
    assert!(showcase.contains(
        "if (!baseline) { if (Array.IndexOf(Environment.GetCommandLineArgs(), \"-load-entry\") >= 0) \
         { Fail(\"-load-entry requires -renderer.\"); return; } try {"
    ));
}

/// Story #1525. No player runs in CI, and a wrong term is a plausible number, so
/// the bodies that make the figures are held whole.
#[test]
fn the_load_figures_are_the_ones_their_names_say() {
    for (file, signature, expected) in [
        (
            "DashsceneCanvasBaseline.cs",
            "private bool AdvanceLoad()",
            r#"{ if (!_loadFinished) FrameTimingManager.CaptureFrameTimings(); if (_requestTicks == 0) { var now = Stopwatch.GetTimestamp(); var timer = (ulong)(now * ((double)FrameTimingManager.GetCpuTimerFrequency() / Stopwatch.Frequency)); if (Time.realtimeSinceStartup < _loadAfter) { _previousUpdateTimer = timer; return false; } _requestTicks = now; _requestTimer = timer; Debug.Log(FormattableString.Invariant( $"[showcase] load request {Label(_loadEntry)}: renderer {Name(_renderer)}, t {(long)(_requestTicks * (1e9 / Stopwatch.Frequency))}")); Show(_loadEntry); _gpuTime.Reset(); if (_failed) return false; if (_renderer == Renderer.None) RecordFirstDraw(0); } if (_loadDrawn && !_loadFinished) ReadLoadTiming(); return true; }"#,
        ),
        (
            "DashsceneCanvasBaseline.cs",
            "private void ReadLoadTiming()",
            r#"{ var count = FrameTimingManager.GetLatestTimings((uint)_loadTimings.Length, _loadTimings); var later = false; for (var i = 0; i < count; i++) { var timing = _loadTimings[i]; if (timing.frameStartTimestamp <= _requestTimer && timing.frameStartTimestamp > _previousUpdateTimer && timing.frameStartTimestamp > _matchedStart) { _matchedStart = timing.frameStartTimestamp; _matchedPresent = timing.cpuTimePresentCalled; } if (timing.frameStartTimestamp > _requestTimer) later = true; } var matched = later && _matchedStart != 0 && _previousUpdateTimer != 0 && _matchedPresent >= _requestTimer; if (!matched && Milliseconds(Stopwatch.GetTimestamp() - _drawDoneTicks) < 5000) return; _loadFinished = true; var present = matched ? ((double)(_matchedPresent - _requestTimer) * 1000 / FrameTimingManager.GetCpuTimerFrequency()).ToString("F3", CultureInfo.InvariantCulture) : "unread"; Debug.Log(FormattableString.Invariant( $"[showcase] load {_entryLabel}: runtime {Milliseconds(_runtimeTicks):F3}, renderer {Milliseconds(_rendererTicks):F3}, bake {Milliseconds(_bakeTicks):F3} ({_bakeCount}), draw {Milliseconds(_drawTicks):F3}, present {present}")); ReportCreated(); }"#,
        ),
        (
            "BrgPainter.cs",
            "public (long Bytes, int Count) CreatedBuffers",
            r#"{ get { long bytes = 0; int count = 0; AddBuffer(_instanceBuffer, ref bytes, ref count); AddBuffer(_paintBuffer, ref bytes, ref count); AddBuffer(_clipBuffer, ref bytes, ref count); AddBuffer(_strokeBuffer, ref bytes, ref count); AddBuffer(_extentBuffer, ref bytes, ref count); AddBuffer(_glyphBuffer, ref bytes, ref count); AddBuffer(_orderedBuffer, ref bytes, ref count); return (bytes, count); } }"#,
        ),
        (
            "BrgPainter.cs",
            "public (long Bytes, int Count) CreatedTextures",
            r#"{ get { long bytes = 0; int count = 0; foreach (var texture in _atlasTextures) AddTexture(texture, ref bytes, ref count); AddTexture(_stripTexture, ref bytes, ref count); return (bytes, count); } }"#,
        ),
        (
            "DashsceneCanvasBaseline.cs",
            "private void RecordFirstDraw(long ticks)",
            r#"{ _drawTicks = ticks; _drawDoneTicks = Stopwatch.GetTimestamp(); _bakeTicks = _sprites?.BakeTicks ?? 0; _bakeCount = _sprites?.BakeCount ?? 0; Debug.Log($"[showcase] load extent: {Screen.width}x{Screen.height}"); _loadDrawn = true; }"#,
        ),
        (
            "DashsceneCanvasBaseline.cs",
            "private void ReportCreated()",
            r#"{ var textures = _painter != null ? _painter.CreatedTextures : _sprites != null ? _sprites.CreatedTextures : (0L, 0); var fonts = _canvasText != null ? _canvasText.CreatedAtlases() : (0L, 0); var buffers = _renderer == Renderer.Canvas ? "uncounted" : _painter != null ? FormattableString.Invariant( $"{_painter.CreatedBuffers.Bytes} ({_painter.CreatedBuffers.Count})") : "0 (0)"; Debug.Log(FormattableString.Invariant( $"[showcase] created {_entryLabel}: textures {textures.Item1} ({textures.Item2}), buffers {buffers}, font atlases {fonts.Item1} ({fonts.Item2})")); }"#,
        ),
        (
            "CanvasSprites.cs",
            "public (long Bytes, int Count) CreatedTextures",
            r#"{ get { long bytes = 0; int count = 0; foreach (var texture in _textures) { if (texture == null) { continue; } bytes += (long)texture.width * texture.height * 4; count++; } return (bytes, count); } }"#,
        ),
        (
            "CanvasText.cs",
            "public (long Bytes, int Count) CreatedAtlases()",
            r#"{ var textures = new HashSet<UnityEngine.Texture2D>(); long bytes = 0; foreach (var font in _fonts.Values) { if (font == null || font.atlasTextures == null) { continue; } foreach (var texture in font.atlasTextures) { if (texture != null && textures.Add(texture)) { for (var level = 0; level < texture.mipmapCount; level++) { bytes += UnityEngine.Experimental.Rendering.GraphicsFormatUtility .ComputeMipmapSize( Math.Max(1, texture.width >> level), Math.Max(1, texture.height >> level), texture.graphicsFormat); } } } } return (bytes, textures.Count); }"#,
        ),
        (
            "BrgPainter.cs",
            "private static void AddBuffer(",
            r#"{ if (buffer == null || !buffer.IsValid()) return; bytes += (long)buffer.count * buffer.stride; count++; }"#,
        ),
        (
            "BrgPainter.cs",
            "private static void AddTexture(",
            r#"{ if (texture == null) return; bytes += (long)UnityEngine.Experimental.Rendering.GraphicsFormatUtility .ComputeMipmapSize(texture.width, texture.height, texture.graphicsFormat); count++; }"#,
        ),
    ] {
        let body = if file == "BrgPainter.cs" {
            painter_body(signature)
        } else {
            body_with_strings(file, signature)
        };
        // The scan ends a body before its closing brace.
        let open = body.find('{').expect("a body");
        let expected = expected.strip_suffix('}').expect("a closed body");
        assert_eq!(body[open..].trim_end(), expected.trim_end(), "{signature}");
    }

    let show = body_with_strings("DashsceneCanvasBaseline.cs", "private void Show(int index)");
    let mut from = 0;
    for part in [
        "var runtimeStart = Stopwatch.GetTimestamp();",
        "_runtime = new DashsceneRuntime();",
        "_runtimeTicks = Stopwatch.GetTimestamp() - runtimeStart; _rendererTicks = 0;",
        "var constructorStart = Stopwatch.GetTimestamp();",
        "_painter = new BrgPainter(",
        "_rendererTicks = Stopwatch.GetTimestamp() - constructorStart;",
        "runtimeStart = Stopwatch.GetTimestamp(); if (!LoadEntry(entry, index)) { return; } \
         _runtimeTicks += Stopwatch.GetTimestamp() - runtimeStart;",
        "var atlasStart = Stopwatch.GetTimestamp();",
        "_painter.SetAtlases(_runtime.ReadAtlases());",
        "_rendererTicks += Stopwatch.GetTimestamp() - atlasStart;",
        "var rendererStart = Stopwatch.GetTimestamp(); \
         if (_renderer == Renderer.Canvas && !BuildCanvas()) { return; } \
         if (_renderer == Renderer.Canvas) \
         _rendererTicks = Stopwatch.GetTimestamp() - rendererStart;",
    ] {
        let at = show[from..]
            .find(part)
            .unwrap_or_else(|| panic!("missing or moved: {part}"));
        from += at + part.len();
    }

    let update = body_with_strings("DashsceneCanvasBaseline.cs", "private void Update()");
    assert!(update.contains("if (_loadRequested) RecordFirstDraw(tickTicks + drawTicks);"));
    let baseline = body_with_strings(
        "DashsceneCanvasBaseline.cs",
        "class DashsceneCanvasBaseline",
    );
    for part in [
        "_loadRequested = Array.IndexOf(args, \"-load-entry\") >= 0;",
        "_loadAfter = Time.realtimeSinceStartup + 3; return; } Show(0); }",
        "var ready = true; if (_loadRequested) { ready = AdvanceLoad(); } else {",
        "if (!ready) return;",
        "_canvasText = text;",
        "_canvasText = null;",
        "instance(s), rung {_painter.Rung}{tail}",
        "if (_judgeDirectory != null || _loadRequested) { Application.Quit(1); }",
    ] {
        assert!(baseline.contains(part), "missing: {part}");
    }
    // `Fail` quits only when the flag is known.
    let awake = body_with_strings("DashsceneCanvasBaseline.cs", "private void Awake()");
    assert!(awake.find("_loadRequested =").unwrap() < awake.find("Fail(").unwrap());
    let bake = body_with_strings("CanvasSprites.cs", "private Texture2D Rasterise(");
    let start = bake.find("var bakeStart = System.Diagnostics.Stopwatch.GetTimestamp();");
    let end = bake
        .find("BakeTicks += System.Diagnostics.Stopwatch.GetTimestamp() - bakeStart; BakeCount++;");
    assert!(start < bake.find("GetTemporary(") && bake.find("ReleaseTemporary(") < end);
    assert!(start.is_some() && end.is_some());
}

fn painter_body(signature: &str) -> String {
    let source = std::fs::read_to_string(
        package_gate::root()
            .join(package_gate::PACKAGE_PATH)
            .join("Runtime/Engine/BrgPainter.cs"),
    )
    .unwrap();
    let scanned = cs_scan::blank_comments_and_strings(&source);
    let (start, end) = cs_scan::member_body(&scanned, signature);
    cs_scan::squeeze(&scanned[start..end])
}
