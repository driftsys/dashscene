//! The GPU-time instrument's engine half: what pushes it, what resets it, and
//! the build setting it reads through.
//!
//! No CI job compiles `Runtime/Engine/`, `Samples~/` or `unity/demo/`, so these
//! are source scans, each scoped to the member or block the call must be in.
//! They hold that the calls are written; a player on a device is what shows
//! that Unity returns a reading. `unity/ffi-check` executes the arithmetic,
//! which is in `Runtime/GpuTimeAccumulator.cs`.

use package_gate::cs_scan::{
    assignment_count, blank_comments_and_strings, blank_comments_only, first_if_condition,
    member_body, squeeze,
};
use package_gate::root;

const INSTRUMENT: &str = "unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs";
const ACCUMULATOR: &str = "unity/com.driftsys.dashscene/Runtime/GpuTimeAccumulator.cs";
const BASELINE: &str = "unity/com.driftsys.dashscene/Samples~/Showcase/DashsceneCanvasBaseline.cs";
const DEMO_BUILD: &str = "unity/demo/DemoBuild.cs";
const PARSER: &str = "measure/android/frame-table.py";

const SETTING: &str = "PlayerSettings.enableFrameTimingStats";

fn read(rel: &str) -> String {
    std::fs::read_to_string(root().join(rel)).unwrap_or_else(|e| panic!("cannot read {rel}: {e}"))
}

/// The squeezed body of the member `signature` names, braces included, with
/// comments and string bodies blanked.
///
/// A preprocessor directive in the body is refused, because this scan does not
/// evaluate `#if` and a line compiled out would read as present.
fn body(rel: &str, signature: &str) -> String {
    let scanned = blank_comments_and_strings(&read(rel));
    let (start, end) = member_body(&scanned, signature);
    let body = &scanned[start..=end];
    refuse_directives(rel, signature, body);
    squeeze(body)
}

/// Panics on a preprocessor directive in `body`, whose strings are blanked.
fn refuse_directives(rel: &str, signature: &str, body: &str) {
    for line in body.lines() {
        assert!(
            !line.trim_start().starts_with('#'),
            "{rel}: `{signature}` holds the directive `{}`, which this scan does \
             not evaluate.",
            line.trim()
        );
    }
}

/// As [`body`], with string literals kept, for an assertion over a log line.
///
/// The span is found with strings blanked, so a brace in a literal is not
/// counted, and is carried over in chars because both scanners keep every char
/// at its position. A preprocessor directive is refused as [`body`] refuses it.
fn body_with_strings(rel: &str, signature: &str) -> String {
    let source = read(rel);
    let scanned = blank_comments_and_strings(&source);
    let (start, end) = member_body(&scanned, signature);
    refuse_directives(rel, signature, &scanned[start..=end]);
    let from = scanned[..start].chars().count();
    let len = scanned[start..=end].chars().count();
    let kept: String = blank_comments_only(&source)
        .chars()
        .skip(from)
        .take(len)
        .collect();
    squeeze(&kept)
}

/// The brace depth at `at` in a member's body: 1 is the member's top level.
fn depth_at(body: &str, at: usize) -> usize {
    body[..at].matches('{').count() - body[..at].matches('}').count()
}

/// The one offset of `needle` in `body`.
fn only(body: &str, needle: &str) -> usize {
    assert_eq!(
        body.matches(needle).count(),
        1,
        "`{needle}` appears other than once in: {body}"
    );
    body.find(needle).expect("counted above")
}

/// The one offset of `statement` in `body`, required to be at brace depth
/// `depth` and directly after another statement or block.
///
/// The second condition is what refuses `if (x) statement`, which adds no brace.
fn only_statement(body: &str, statement: &str, depth: usize) -> usize {
    let at = only(body, statement);
    assert_eq!(depth_at(body, at), depth, "`{statement}` is nested: {body}");
    assert!(
        body[..at].trim_end().ends_with([';', '{', '}']),
        "a condition governs `{statement}`: {body}"
    );
    at
}

/// The constructor disarms on the flag and on a player without the feature,
/// each with a reason, and arms only after both.
#[test]
fn the_instrument_disarms_on_the_flag_and_on_a_player_without_the_feature() {
    let ctor = body_with_strings(INSTRUMENT, "public DashsceneGpuTime(string[] args)");
    let armed = only_statement(&ctor, "Armed = true;", 1);

    let flag = only_statement(
        &ctor,
        "if (System.Array.IndexOf(args, OffArgument) >= 0) { Reason = OffArgument; return; }",
        1,
    );
    let feature = only_statement(
        &ctor,
        "if (!FrameTimingManager.IsFeatureEnabled()) { Reason = \"",
        1,
    );
    assert!(
        flag < feature && feature < armed,
        "both refusals come before arming: {ctor}"
    );
    assert!(
        ctor[feature..armed].contains("return; }"),
        "a player without frame timing stats returns before arming: {ctor}"
    );

    assert!(
        squeeze(&blank_comments_only(&read(INSTRUMENT)))
            .contains("public const string OffArgument = \"-no-gpu-time\";"),
        "{INSTRUMENT} does not name `-no-gpu-time` as its off switch"
    );
}

/// `Push` captures, reads one timing, and forwards whether it was a new one.
///
/// The body is compared whole, so a frame skipped by an added condition or
/// `return`, and a timing counted twice, are each a difference here.
#[test]
fn push_captures_then_reads_one_timing_and_forwards_whether_it_was_new() {
    let push = body(
        INSTRUMENT,
        "public GpuTimeSample Push(int entry, string label, int width, int height)",
    );
    assert_eq!(
        push,
        "{ if (!Armed) { return null; } \
         FrameTimingManager.CaptureFrameTimings(); \
         var read = FrameTimingManager.GetLatestTimings(1, _timings) > 0 \
         && _timings[0].frameStartTimestamp != _lastFrameStart; \
         if (read) { _lastFrameStart = _timings[0].frameStartTimestamp; } \
         return _accumulator.Push( entry, label, width, height, \
         read ? _timings[0].gpuFrameTime : 0.0, read); }"
    );

    let reset = body(INSTRUMENT, "public void Reset()");
    assert_eq!(reset, "{ _accumulator.Reset(); }");
}

/// The baseline pushes once per `Update`, before the first return that a frame
/// with nothing to draw takes, on every renderer.
///
/// At rest the host does not call `Draw`, and the empty floor never does, so a
/// push on drawn frames only would publish no line in either state.
#[test]
fn the_baseline_pushes_on_every_frame_whether_or_not_it_drew() {
    let update = body(BASELINE, "private void Update()");
    let push = only(
        &update,
        "var gpu = _gpuTime.Push(_index, _entryLabel, Screen.width, Screen.height);",
    );
    assert_eq!(
        depth_at(&update, push),
        1,
        "the push is inside a branch of `Update`, so a condition decides which \
         frames it counts: {update}"
    );

    // One `return` precedes it: the refusal of a run that failed or has no
    // entry. The entry can change in the two calls named here, so the push
    // comes after them and names the entry this frame shows.
    assert_eq!(
        first_if_condition(&update),
        "_failed || TotalCount == 0",
        "{update}"
    );
    assert_eq!(
        update[..push].matches("return;").count(),
        1,
        "a second early return precedes the push, so some frames are not \
         counted: {update}"
    );
    for moves_the_entry in ["ReadInput();", "AdvanceOnItsOwn();"] {
        assert!(
            only(&update, moves_the_entry) < push,
            "the push precedes `{moves_the_entry}`: {update}"
        );
    }

    assert_eq!(
        blank_comments_and_strings(&read(BASELINE))
            .matches("_gpuTime.Push(")
            .count(),
        1,
        "a second push in one frame reads one timing twice"
    );

    only_statement(
        &body_with_strings(BASELINE, "private void Update()"),
        "if (gpu != null) { Debug.Log($\"[showcase] gpu time — {gpu.Line()}\"); }",
        1,
    );
}

/// The index and the label pushed every frame are set once per entry, in `Show`.
///
/// The index is what the open window is compared by, so an entry change that
/// left it behind would keep one window over two entries.
///
/// `Label` builds a string for a scene, and a judged run with `-no-frame-cost`
/// fails when a settled frame allocates, so a push that called it would fail
/// that run.
#[test]
fn the_pushed_index_and_label_are_set_when_the_entry_changes_and_not_per_frame() {
    let show = body(BASELINE, "private void Show(int index)");
    let file = blank_comments_and_strings(&read(BASELINE));
    for (field, assignment) in [
        ("_index", "_index = index;"),
        ("_entryLabel", "_entryLabel = Label(index);"),
    ] {
        let set = only_statement(&show, assignment, 1);
        assert!(
            !show[..set].contains("return;"),
            "`Show` can return before it sets `{field}`: {show}"
        );
        assert_eq!(
            assignment_count(&file, field),
            1,
            "`{field}` is assigned outside `Show`"
        );
    }
}

/// A judged entry ends before a GPU-time window can close.
///
/// A closing window allocates, and a judged run with `-no-frame-cost` fails
/// when a settled frame does. That flag does not disarm this instrument, so the
/// two constants are what keep the allocation out of the run.
#[test]
fn a_judged_entry_ends_before_a_window_closes() {
    let judged = package_gate::cs_const_int(&read(BASELINE), "JudgeFrames")
        .unwrap_or_else(|| panic!("{BASELINE} declares no `const int JudgeFrames`"));
    let window = package_gate::cs_const_int(&read(ACCUMULATOR), "Sample")
        .unwrap_or_else(|| panic!("{ACCUMULATOR} declares no `const int Sample`"));
    assert!(
        judged < window,
        "JudgeFrames is {judged} and the GPU-time window is {window} frames, so a \
         window closes and allocates inside a judged entry"
    );
}

/// A renderer change discards the open window.
///
/// `GpuTimeAccumulator.Push` discards it on a change of entry or extent and
/// cannot see the renderer, so the sample calls `Reset` where it assigns one.
/// The assignments are counted over the file, so a second place that changes
/// the renderer is refused here until it resets too.
#[test]
fn a_renderer_change_discards_the_open_window() {
    let input = body(BASELINE, "private void ReadInput()");
    // Adjacent, so no condition can come between the change and the reset.
    let reset = only(&input, "_renderer = next; _gpuTime.Reset();");
    let shown = only(&input, "Show(_index);");
    assert!(
        reset < shown,
        "the window is not discarded before the entry is shown again: {input}"
    );

    let awake = body(BASELINE, "private void Awake()");
    assert_eq!(assignment_count(&awake, "_renderer"), 1, "{awake}");
    assert_eq!(
        assignment_count(&blank_comments_and_strings(&read(BASELINE)), "_renderer"),
        2,
        "{BASELINE} assigns `_renderer` somewhere other than `Awake` and \
         `ReadInput`, so that change needs its own `_gpuTime.Reset()`"
    );
}

/// A disarmed instrument is logged at start-up, with its reason.
#[test]
fn a_disarmed_instrument_says_so_at_start_up() {
    let awake = body_with_strings(BASELINE, "private void Awake()");
    let built = only_statement(&awake, "_gpuTime = new DashsceneGpuTime(args);", 1);
    let logged = only_statement(
        &awake,
        "if (!_gpuTime.Armed) { Debug.LogWarning($\"[showcase] gpu time disarmed: \
         {_gpuTime.Reason}\"); }",
        1,
    );
    assert!(built < logged, "{awake}");
}

/// The Android player is built with frame timing stats on, and the build reads
/// the setting back.
///
/// Without it `FrameTimingManager.IsFeatureEnabled` is false in a release
/// player and the instrument disarms. `frame_pacing.rs` holds that `Build`
/// calls `SetAndroidPlayerSettings` before it builds the player.
#[test]
fn the_android_player_is_built_with_frame_timing_stats_on() {
    assert_eq!(
        assignment_count(&blank_comments_and_strings(&read(DEMO_BUILD)), SETTING),
        1,
        "{DEMO_BUILD} assigns `{SETTING}` other than exactly once"
    );
    let settings = body(DEMO_BUILD, "void SetAndroidPlayerSettings(");
    let set = only_statement(&settings, &format!("{SETTING} = true;"), 1);
    let read_back = only_statement(&settings, &format!("if (!{SETTING}) {{ failures.Add("), 1);
    assert!(set < read_back, "{settings}");
    assert!(
        !settings[..read_back].contains("return;"),
        "`SetAndroidPlayerSettings` can return before the setting is read back: {settings}"
    );
}

/// The line's format is pinned whole, beside the parser that reads it.
///
/// `SAMPLE_UNITY_GPU` in the parser is anchored on the whole line, so a changed
/// format would file every line of a run as unreadable. Its fixture is a file
/// of its own and would not notice.
#[test]
fn the_line_format_the_table_parses_is_pinned_whole() {
    const FORMAT: &str = r#""{0} at {1}x{2} over {3} frames — "
                + "gpu mean {4} p50 {5} p95 {6} max {7} ms, unread {8}""#;
    assert!(
        read(ACCUMULATOR).contains(FORMAT),
        "GpuTimeSample.Line's format has changed. Move SAMPLE_UNITY_GPU in \
         {PARSER} and measure/android/fixtures/unity-gpu-time.log with it, then \
         update this literal:\n{FORMAT}"
    );
}

/// The parser's window and renderer names are the C# side's.
///
/// The parser refuses a line whose two counts do not add up to the window, and
/// reports a renderer name it does not know as a dash, so either value left
/// behind would empty the table or its renderer column.
#[test]
fn the_parser_carries_the_window_and_the_renderer_names() {
    let parser = read(PARSER);
    let window = package_gate::cs_const_int(&read(ACCUMULATOR), "Sample")
        .unwrap_or_else(|| panic!("{ACCUMULATOR} declares no `const int Sample`"));
    let declared = format!("\nGPU_SAMPLE = {window}\n");
    assert!(
        parser.contains(&declared),
        "{PARSER} does not declare GPU_SAMPLE = {window}"
    );

    let name = body_with_strings(BASELINE, "private static string Name(Renderer renderer)");
    // Whole, so that each name is held to its renderer and not only to its place
    // in the text.
    assert_eq!(
        name,
        "{ return renderer == Renderer.Painter ? \"painter\" \
         : renderer == Renderer.Canvas ? \"canvas\" : \"none\"; }"
    );
    let names: Vec<&str> = name.split('"').skip(1).step_by(2).collect();
    let declared = format!("\nRENDERERS = (\"{}\")\n", names.join("\", \""));
    assert!(
        parser.contains(&declared),
        "{PARSER} does not declare{declared}"
    );
}

/// The renderer readback's shape is the one the parser's `RENDERER` matches.
///
/// The table takes each row's renderer from this line, so a changed prefix
/// would leave a dash in every row, and a change of renderer that did not log
/// it would leave later rows under the previous name. In `ReadInput` the line is
/// adjacent to the assignment, so both run or neither does.
#[test]
fn the_renderer_line_the_table_parses_is_pinned() {
    for (member, line, depth) in [
        (
            "private void Awake()",
            "Debug.Log($\"[showcase] renderer: {Name(_renderer)}\");",
            1,
        ),
        (
            "private void ReadInput()",
            "Debug.Log($\"[showcase] renderer: {Name(next)}\"); _renderer = next;",
            2,
        ),
    ] {
        only_statement(&body_with_strings(BASELINE, member), line, depth);
    }
    let pattern = r#"UNITY_PREFIX + r"\[showcase\] renderer:\s*(?P<name>.*?)\s*$""#;
    assert!(read(PARSER).contains(pattern), "{PARSER} lacks {pattern}");
}
