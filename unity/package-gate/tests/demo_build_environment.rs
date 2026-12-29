//! Source checks for the demo editor script. Unity must verify the built player.

use package_gate::cs_scan::{
    assignment_count, blank_comments_and_strings, blank_comments_only, member_body, same_chars,
    squeeze,
};

fn source() -> String {
    std::fs::read_to_string(package_gate::root().join("unity/demo/DemoBuild.cs"))
        .expect("DemoBuild.cs is readable")
}

fn body(source: &str, signature: &str) -> String {
    let scanned = blank_comments_and_strings(source);
    let (open, close) = member_body(&scanned, signature);
    squeeze(&same_chars(
        &scanned,
        open..close + 1,
        &blank_comments_only(source),
    ))
}

#[test]
fn development_options_follow_the_setting() {
    let source = source();
    let player = body(&source, "private static void BuildPlayer(");
    assert!(
        player.contains(
            "options = DevPlayerSetting == \"1\" ? BuildOptions.Development : BuildOptions.None,"
        ),
        "options must select Development exactly when DevPlayerSetting equals 1"
    );
    let scanned = blank_comments_and_strings(&source);
    assert_eq!(assignment_count(&scanned, "DevPlayerSetting"), 1);
    assert_eq!(
        assignment_count(&blank_comments_and_strings(&player), "options"),
        2
    );
    assert_eq!(
        player.matches("options.options").count(),
        1,
        "only the log line may name the player options after they are chosen"
    );
    assert!(player.contains("BuildPipeline.BuildPlayer(options)"));
    let build = body(&source, "public static void Build()");
    assert!(
        build.contains(
            "DevPlayerSetting = ReadChoice(\"DASHSCENE_DEV_PLAYER\", failures, \"\", \"0\", \"1\");"
        ),
        "DevPlayerSetting must come from DASHSCENE_DEV_PLAYER"
    );
}

#[test]
fn choices_are_checked_before_any_build_branch() {
    let source = source();
    let build = body(&source, "public static void Build()");
    assert!(
        build.starts_with(concat!(
            "{ var failures = new List<string>(); ",
            "var target = ReadChoice(\"DASHSCENE_DEMO_TARGET\", failures, \"\", \"android\"); ",
            "DevPlayerSetting = ReadChoice(\"DASHSCENE_DEV_PLAYER\", failures, \"\", \"0\", \"1\"); "
        )),
        "Build must check both allow-lists unconditionally before branching"
    );
    let choice = body(&source, "private static string ReadChoice(");
    assert_eq!(
        choice,
        r#"{ var raw = Environment.GetEnvironmentVariable(name) ?? string.Empty; if (Array.IndexOf(allowed, raw) >= 0) { return raw; } InvalidSetting(name, raw, "unset or one of '" + string.Join("', '", allowed) + "'", failures); return null; }"#,
        "only listed choices may pass"
    );
    assert!(build.contains(r#"BuildingForAndroid = target == "android"; if (target != null) {"#));
    assert_eq!(
        assignment_count(&blank_comments_and_strings(&source), "BuildingForAndroid"),
        1
    );
    assert!(
        build.contains(
            "if (BuildingForAndroid \
             && EditorUserBuildSettings.activeBuildTarget != BuildTarget.Android \
             && !EditorUserBuildSettings.SwitchActiveBuildTarget( \
             NamedBuildTarget.Android, BuildTarget.Android)) { failures.Add("
        ),
        "a failed switch to Android must be a failure"
    );
    assert!(
        build.contains(
            "else { CreatePipeline(failures); RefuseAlwaysIncludedShaders(failures); \
             if (BuildingForAndroid) { SetAndroidPlayerSettings(failures); } \
             SetBrgStripping(failures); ImportNativeLibrary(failures); } } \
             if (failures.Count == 0) { BuildScene(); BuildPlayer(failures); } \
             foreach (var failure in failures) { Debug.LogError($\"[demo-build] {failure}\"); } \
             Debug.Log( failures.Count == 0 ? \"[demo-build] OK\" \
             : $\"[demo-build] FAILED with {failures.Count} problem(s).\"); \
             EditorApplication.Exit(failures.Count == 0 ? 0 : 1); }"
        ),
        "every configuration step must run when the target is accepted and any switch to \
         Android succeeds, and every failure must stop the build, be logged and set the exit code"
    );
}

#[test]
fn integer_requires_ascii_digits() {
    let source = source();
    let integer = body(&source, "private static bool ReadInteger(");
    assert!(
        integer
            == "{ value = 0; if (raw != null && raw.All(c => c >= '0' && c <= '9') && int.TryParse(raw, out value)) { return true; } InvalidSetting(name, raw, \"ASCII digits representing an integer\", failures); return false; }",
        "integer must reject whitespace and signs with an ASCII digit check"
    );
}

#[test]
fn a_refused_value_is_a_failure_on_one_line() {
    let refusal = body(&source(), "private static void InvalidSetting(");
    assert_eq!(
        refusal,
        r#"{ var shown = raw == null ? "unset" : "'" + raw.Replace("\r", "\\r").Replace("\n", "\\n") + "'"; failures.Add($"{name} is {shown}; allowed values: {allowed}."); }"#,
        "a refused value must be a failure that shows it with its line breaks escaped"
    );
}

#[test]
fn each_variable_is_read_once() {
    let source = source();
    let code = blank_comments_only(&source);
    // The SDK floor is named twice: once to read it and once to report it.
    for (name, times) in [
        ("DASHSCENE_DEMO_TARGET", 1),
        ("DASHSCENE_DEV_PLAYER", 1),
        ("DASHSCENE_ANDROID_API", 2),
    ] {
        assert_eq!(
            code.matches(&format!("\"{name}\"")).count(),
            times,
            "{name} must be read in one place"
        );
    }
    let android = body(&source, "private static void SetAndroidPlayerSettings(");
    assert!(
        android.contains(r#"var floorText = Environment.GetEnvironmentVariable("DASHSCENE_ANDROID_API"); if (!ReadInteger("DASHSCENE_ANDROID_API", floorText, failures, out var floor)) { return; } PlayerSettings.Android.minSdkVersion = (AndroidSdkVersions)floor;"#),
        "the Android SDK floor must come from the integer check"
    );
}
