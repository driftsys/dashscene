// The C# P/Invoke declarations, executed against the library they declare.
//
// **What this closes.** `just unity-abi` compares the package's boundary-B
// value types against `dashpaint-abi`, and `unity/package-compat` asks whether
// the package compiles under netstandard2.1. Neither reaches
// `crates/dashscene-ffi`: until this project, nothing compiled a C# P/Invoke
// against `dashscene.h` at all, which is item 2 of issue #1266.
//
// **Every assertion is behavioural.** The statuses below are produced by real
// calls rather than read out of the header, so nothing here parses C. A gate
// that parses a foreign grammar loses to the grammar; a gate that calls the
// library and reads what comes back does not.
//
// **No Unity, and no plugin layout.** The library is the `cdylib` this run
// built, resolved by explicit path, so this gate is independent of everything
// `the-native-library-ships-inside-the-unity-package.md` rules about where a
// shipped library sits.

using System.Reflection;
using System.Runtime.InteropServices;
using System.Runtime.Loader;
using Driftsys.Dashscene;
using Driftsys.Dashscene.BoundaryB;

// **The demonstration pass must be able to say it happened.**
//
// Everything demo-side in this file sits behind `DASHSCENE_DEMO_PRODUCER`,
// which `just unity-ffi`'s second pass turns on with `-p:DemoProducer=true`.
// Misspell either side — the MSBuild property, or the symbol in
// `FfiCheck.csproj` — and this program compiles with every demo block removed,
// runs the shipped checks a second time, and exits 0. Measured during the
// review of PR #1365: `-p:DemoProducerTypo=true` reported "49 checks passed"
// and the recipe went green having compared nothing.
//
// The recipe sets this variable on the pass where it expects the define, so the
// two have to agree.
var expectDemo = Environment.GetEnvironmentVariable("DASHSCENE_FFI_EXPECT_DEMO") == "1";
#if !DASHSCENE_DEMO_PRODUCER
if (expectDemo)
{
    Console.Error.WriteLine(
        "ffi-check: DASHSCENE_FFI_EXPECT_DEMO=1 asks for the demonstration configuration, "
        + "but this build has DASHSCENE_DEMO_PRODUCER undefined — so every ds_demo_* check "
        + "was compiled out and this run would have reported the shipped checks a second "
        + "time. Check -p:DemoProducer=true against the DefineConstants condition in "
        + "FfiCheck.csproj.");
    return 1;
}
#else
if (!expectDemo)
{
    Console.Error.WriteLine(
        "ffi-check: this build has DASHSCENE_DEMO_PRODUCER defined but "
        + "DASHSCENE_FFI_EXPECT_DEMO is not set, so it is about to drive ds_demo_* against "
        + "a library that need not export them. Run it through `just unity-ffi`.");
    return 1;
}
#endif

var libPath = Environment.GetEnvironmentVariable("DASHSCENE_FFI_LIB");
if (string.IsNullOrWhiteSpace(libPath) || !File.Exists(libPath))
{
    // Refuse rather than fall back to the loader path: a check that silently
    // loads some other build of this library reports on the wrong artifact.
    Console.Error.WriteLine("ffi-check: set DASHSCENE_FFI_LIB to the cdylib to check against.");
    Console.Error.WriteLine("ffi-check: `just unity-ffi` builds it and sets it.");
    return 2;
}

var fixture = Environment.GetEnvironmentVariable("DASHSCENE_FFI_FIXTURE");
if (string.IsNullOrWhiteSpace(fixture) || !File.Exists(fixture))
{
    Console.Error.WriteLine("ffi-check: set DASHSCENE_FFI_FIXTURE to a .dsb to load.");
    Console.Error.WriteLine("ffi-check: `just unity-ffi` points it at goldens/dsb/v03-paint.dsb.");
    return 2;
}

// The older libraries — `older-library.c`, built several ways by the recipe.
// Refused rather than skipped when one is absent: the checks they carry are the
// only ones that provoke issue #1308's failure rather than describing it, and a
// gate that quietly drops them reports a surface it did not check.
string StubPath(string variable, string what)
{
    var path = Environment.GetEnvironmentVariable(variable);
    if (string.IsNullOrWhiteSpace(path) || !File.Exists(path))
    {
        Console.Error.WriteLine($"ffi-check: set {variable} to the {what} build of older-library.c.");
        Console.Error.WriteLine("ffi-check: `just unity-ffi` compiles each of them and sets it.");
        return null;
    }

    return path;
}

// The UPM package itself — the sources this project compiles are a subset of
// it, and the check below is about the rest. Named as an input rather than
// derived from a working directory, so it reads what the recipe means.
var packageDir = Environment.GetEnvironmentVariable("DASHSCENE_PACKAGE");
if (string.IsNullOrWhiteSpace(packageDir) || !Directory.Exists(packageDir))
{
    Console.Error.WriteLine("ffi-check: set DASHSCENE_PACKAGE to the UPM package directory.");
    Console.Error.WriteLine("ffi-check: `just unity-ffi` sets it.");
    return 2;
}

packageDir = Path.GetFullPath(packageDir);

var stubPath = StubPath("DASHSCENE_FFI_STUB", "default");
var stubSkewPath = StubPath("DASHSCENE_FFI_STUB_SKEW", "skewed-version");
var stubSilentPath = StubPath("DASHSCENE_FFI_STUB_SILENT", "silent");
var stubRefusesPath = StubPath("DASHSCENE_FFI_STUB_REFUSES_FREE", "refusing-free");
var stubLeasePath = StubPath("DASHSCENE_FFI_STUB_LEASE_REFUSES", "refusing-lease-release");
if (stubPath == null || stubSkewPath == null || stubSilentPath == null
    || stubRefusesPath == null || stubLeasePath == null)
{
    return 2;
}

// `Native` is internal to the package sources this project compiles, so the
// resolver is registered against this assembly — the same one those
// declarations landed in.
NativeLibrary.SetDllImportResolver(
    typeof(DashsceneRuntime).Assembly,
    (name, asm, path) => name == "dashscene_ffi" ? NativeLibrary.Load(libPath) : IntPtr.Zero);

Console.WriteLine($"ffi-check: library {libPath}");
Console.WriteLine($"ffi-check: fixture {fixture}");

// The text seam's inputs: a document that carries text, and the corpus face
// and sheet to load it with. Refused rather than skipped, on the rule the two
// above state — a gate that quietly runs fewer checks reports on less than it
// claims.
var corpus = Environment.GetEnvironmentVariable("DASHSCENE_FFI_CORPUS");
if (string.IsNullOrWhiteSpace(corpus) || !Directory.Exists(corpus))
{
    Console.Error.WriteLine("ffi-check: set DASHSCENE_FFI_CORPUS to the repository's corpus/.");
    Console.Error.WriteLine("ffi-check: `just unity-ffi` sets it.");
    return 2;
}

var textFixture = Environment.GetEnvironmentVariable("DASHSCENE_FFI_TEXT_FIXTURE");
if (string.IsNullOrWhiteSpace(textFixture) || !File.Exists(textFixture))
{
    Console.Error.WriteLine("ffi-check: set DASHSCENE_FFI_TEXT_FIXTURE to a .dsb carrying text.");
    Console.Error.WriteLine("ffi-check: `just unity-ffi` points it at goldens/dsb/.");
    return 2;
}

Console.WriteLine($"ffi-check: text fixture {textFixture}");

// The gradients whose types are not in the order of the enum, for the check that cuts
// a packed document. Refused rather than skipped, on the same rule.
var gradientFixture = Environment.GetEnvironmentVariable("DASHSCENE_FFI_GRADIENT_FIXTURE");
if (string.IsNullOrWhiteSpace(gradientFixture) || !File.Exists(gradientFixture))
{
    Console.Error.WriteLine("ffi-check: set DASHSCENE_FFI_GRADIENT_FIXTURE to gradients.dsb.");
    Console.Error.WriteLine("ffi-check: `just unity-ffi` points it at unity/ffi-check/.");
    return 2;
}

var failures = new List<string>();
var checks = 0;

// Captured by the NoDocument check and compared by the Open check: two
// different failures must not carry the same text. Seeded with a sentinel no
// message can equal, so that if the NoDocument check never reaches its
// assignment the comparison below fails rather than passing on any string.
var noDocumentDetail = "\u0000 no NoDocument failure was observed";

void Check(string what, Action body)
{
    checks++;
    try
    {
        body();
        Console.WriteLine($"  ok    {what}");
    }
    catch (Exception e)
    {
        failures.Add($"{what}: {e.Message}");
        Console.WriteLine($"  FAIL  {what}: {e.Message}");
    }
}

void Expect(bool condition, string message)
{
    if (!condition)
    {
        throw new Exception(message);
    }
}

/// Two floats agree to within a tolerance a float32 round trip can carry.
///
/// Exact equality would be sound for most of these — the packer copies or
/// multiplies — but `1.0f / width` and `range * size / pxPerEm` are computed
/// twice from the same operands in two orders, and pinning them exactly makes
/// the check about the compiler rather than about the geometry.
void Near(float actual, float expected, string what)
{
    var tolerance = Math.Max(Math.Abs(expected) * 1e-5f, 1e-6f);
    if (Math.Abs(actual - expected) > tolerance)
    {
        throw new Exception($"{what}: expected {expected}, got {actual}");
    }
}

/// Whether two sequences hold the same values in the same order.
///
/// **General, because the alternative is a message that says `False`.** Every
/// layout and coalescing check below compares a list of tuples against the list
/// it must equal, and `Expect(a.SequenceEqual(b), "…")` would report only that
/// they differ. This one is the comparison; [`Shown`] beside it is what puts
/// both sides in the failure.
bool Same<T>(IEnumerable<T> actual, IEnumerable<T> expected)
    where T : IEquatable<T>
{
    return actual.SequenceEqual(expected);
}

/// A sequence, for a failure message.
string Shown<T>(IEnumerable<T> values)
{
    return string.Join(", ", values);
}

/// One corpus face: a family, a weight, a font file and a committed sheet.
TextFontFace Face(string family, ushort weight, string font, string atlas)
{
    return new TextFontFace
    {
        Family = family,
        Weight = weight,
        FontBytes = File.ReadAllBytes(Path.Combine(corpus, font)),
        AtlasPng = File.ReadAllBytes(Path.Combine(corpus, $"atlas/{atlas}/atlas.png")),
        AtlasMetrics = File.ReadAllBytes(Path.Combine(corpus, $"atlas/{atlas}/atlas.metrics")),
    };
}

/// The corpus Inter face with its committed ASCII sheet.
TextFontFace InterFace() =>
    Face("Inter", 400, "fonts/inter/Inter-Regular.otf", "inter-ascii");

/// Inter's bold face — the SAME family as `InterFace`, which is what makes the
/// cascade group the two together whatever order a caller listed them in.
TextFontFace InterBoldFace() =>
    Face("Inter", 700, "fonts/inter/Inter-Bold.otf", "inter-ascii-bold");

/// A second family, listed between Inter's two so the two orders differ.
TextFontFace ArabicFace() =>
    Face(
        "Noto Sans Arabic",
        400,
        "fonts/noto-sans-arabic/NotoSansArabic-Regular.ttf",
        "arabic");

/// A PNG's extent, from its own IHDR — big-endian at bytes 16 and 20.
///
/// Read here rather than taken from the atlas, so the atlas's own extent is
/// compared against something other than itself.
int PngWidth(byte[] png) =>
    (png[16] << 24) | (png[17] << 16) | (png[18] << 8) | png[19];

int PngHeight(byte[] png) =>
    (png[20] << 24) | (png[21] << 16) | (png[22] << 8) | png[23];

/// `atlases` with only its first entry — a set that is non-empty and too short.
///
/// The one shape that reaches `PackGlyphRuns`'s out-of-range producer: an empty
/// set is reported as "no atlas set installed" instead, and a complete one
/// resolves every run.
TextAtlasSet TruncateToFirst(TextAtlasSet atlases) =>
    new TextAtlasSet(new[] { atlases[0] });

/// How many glyph instances a frame's runs should place against `atlases`.
///
/// **`EmitRun`'s own two skips, recomputed rather than reused**: a glyph the
/// sheet has no row for, and a quad with no area on either the plane or the
/// atlas rectangle. Sharing the packer's code would make this an echo; writing
/// the predicate again is what makes a packer that drops glyphs fail.
unsafe int ExpectedGlyphInstances(DsFrame frame, TextAtlasSet atlases)
{
    var runs = (int)frame.GlyphRuns.CountAsLong;
    var rows = (GlyphRun*)frame.GlyphRuns.Ptr;
    var quads = (GlyphQuad*)frame.GlyphQuads.Ptr;
    var total = 0;
    for (var r = 0; r < runs; r++)
    {
        var run = rows[r];
        if (!atlases.TryGet(run.Atlas, out var atlas))
        {
            continue;
        }
        for (var g = 0u; g < run.Glyphs.Count; g++)
        {
            if (!atlas.TryGlyph(quads[run.Glyphs.Offset + g].GlyphId, out var glyph))
            {
                continue;
            }
            var w = (glyph.PlaneEm.E2 - glyph.PlaneEm.E0) * run.Size;
            var h = (glyph.PlaneEm.E3 - glyph.PlaneEm.E1) * run.Size;
            var aw = glyph.AtlasPx.E2 - glyph.AtlasPx.E0;
            var ah = glyph.AtlasPx.E3 - glyph.AtlasPx.E1;
            if (w > 0.0f && h > 0.0f && aw > 0.0f && ah > 0.0f)
            {
                total++;
            }
        }
    }
    return total;
}

// ------------------------------------------------------------ symbol resolution

Check("every declared entry point resolves in the library", () =>
{
    // **.NET binds a DllImport lazily, at the first call.** So declaring an
    // entry point the checks below never call would gate nothing at all: the
    // four surface-handing calls a Unity host does not make would sit here
    // unverified until some later story called one and found it renamed.
    // Looking each symbol up is what makes declaring every one of them worth doing.
    //
    // A lookup proves the NAME exists, not that the signature matches — C
    // exports carry no signature to compare. The behavioural checks below are
    // what prove the signatures of the ones they exercise.
    // **The SET, not the count.** A count assertion pins cardinality and not
    // identity, so deleting one declaration and adding a duplicate binding for
    // another entry point keeps the count where it was, resolves, and passes —
    // leaving the deleted one bound by nothing. That mutation was run against
    // the count form of this check and reported every check green.
    var expected = new SortedSet<string>(StringComparer.Ordinal)
    {
        "ds_abi_version",
        "ds_last_error_message",
        "ds_runtime_acquire_frame",
        "ds_runtime_atlas",
        "ds_runtime_atlas_count",
        "ds_runtime_attach_surface",
        "ds_runtime_detach_surface",
        "ds_runtime_draw",
        "ds_runtime_free",
        "ds_runtime_gradient_strip",
        "ds_runtime_kind_set",
        "ds_runtime_load_document",
        "ds_runtime_load_document_mapped",
        "ds_runtime_load_document_mapped_range",
        "ds_runtime_load_document_with_text",
        "ds_runtime_new",
        "ds_runtime_release_frame",
        "ds_runtime_resize",
        "ds_runtime_set_aa_band",
        "ds_runtime_tick",
    };

#if DASHSCENE_DEMO_PRODUCER
    // The demonstration configuration's nine, which `unity/demo-producer`
    // exports beside the shipped set. Listed here rather than derived, on this
    // check's own grounds: the set is this gate's copy of the contract and
    // moves only when a person moves it.
    //
    // `just demo-exports` asserts the other direction — that the library adds
    // these and nothing else to the shipped seventeen. This asserts that the
    // package declares them, that each resolves, and the checks further down
    // that they work.
    expected.UnionWith(new[]
    {
        "ds_demo_action",
        "ds_demo_build",
        "ds_demo_face_key",
        "ds_demo_pulse",
        "ds_demo_run_text",
        "ds_demo_scene_count",
        "ds_demo_scene_name",
        "ds_demo_scene_summary",
        "ds_demo_signal",
    });
#endif

    var declared = new SortedSet<string>(
        PackageImports().Select(EntryPointOf),
        StringComparer.Ordinal);

    var missing = expected.Except(declared).ToArray();
    var unexpected = declared.Except(expected).ToArray();
    Expect(
        missing.Length == 0 && unexpected.Length == 0,
        $"declarations do not match the C ABI. undeclared: [{string.Join(", ", missing)}]; "
        + $"not in the ABI: [{string.Join(", ", unexpected)}]");

    var handle = NativeLibrary.Load(libPath);
    foreach (var symbol in declared)
    {
        if (!NativeLibrary.TryGetExport(handle, symbol, out _))
        {
            throw new Exception($"the library exports no symbol named {symbol}");
        }
    }

    // **What this still does not catch, stated rather than implied:** the
    // library gaining an entry point that nothing declares. The set above is
    // this gate's own copy of the contract, so it moves only when a person
    // edits it. Catching that direction needs the library's export table
    // enumerated, which .NET cannot do portably — `NativeLibrary` resolves a
    // name you supply and cannot list what is there. `just c-abi` compiling
    // `tests/abi.c` against the committed header is what holds the header to
    // the library; this holds the C# to the header.
});

// Every `[DllImport]` this project COMPILES, wherever it is declared.
//
// **Found by the attribute rather than under one type name**, so an entry point
// a sibling file adds — story #1123's atlas call is the next one — is held to
// the forwarder rule without editing this gate. The checks that read the ABI's
// named set still need an edit for a new entry point, and say so: that set is
// this gate's own copy of the contract and moves only when a person moves it.
//
// **`Runtime/Engine/` is outside this**, because `FfiCheck.csproj` excludes it
// — every file there references `UnityEngine`, which this project cannot
// resolve. An import declared there would be invisible to this gate, to
// `package-compat` (the same exclusion) and to `just unity-editor` (which
// compiles that directory and checks nothing about imports), so the check below
// refuses one by reading the sources rather than the assembly.
static MethodInfo[] PackageImports()
{
    var imports = PackageMethods()
        .Where(m => m.GetCustomAttribute<DllImportAttribute>() != null)
        .ToArray();

    // A gate over an empty set passes and reports nothing, which is the hazard
    // `FfiCheck.csproj`'s RefuseAnEmptyCompileSet closes for its compile set.
    if (imports.Length == 0)
    {
        throw new Exception(
            "the package declares no [DllImport] at all — has Native left the "
            + "Driftsys.Dashscene namespace? A gate over an empty set reports on nothing");
    }

    return imports;
}

static IEnumerable<MethodInfo> PackageMethods() =>
    typeof(DashsceneRuntime).Assembly.GetTypes()
        .Where(t => t.Namespace != null
                    && t.Namespace.StartsWith("Driftsys.Dashscene", StringComparison.Ordinal))
        .SelectMany(t => t.GetMethods(
            BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Static
            | BindingFlags.DeclaredOnly));

static string EntryPointOf(MethodInfo import) =>
    import.GetCustomAttribute<DllImportAttribute>().EntryPoint ?? import.Name;

// One import by its entry point, for the checks that name a single symbol.
static MethodInfo ImportNamed(string entryPoint) =>
    PackageImports().FirstOrDefault(m => EntryPointOf(m) == entryPoint)
        ?? throw new Exception($"the package declares no import for {entryPoint}");

// Return type and parameter types, by-ref included — `out ulong` is `UInt64&`
// and does not match `ulong`. Enough to tell a forwarder from an overload.
static string SignatureOf(MethodInfo m) =>
    $"{m.ReturnType.Name}({string.Join(",", m.GetParameters().Select(pm => pm.ParameterType.Name))})";

Check("every import is private, and reached through a forwarder that catches a missing symbol", () =>
{
    // **The half of issue #1308 that is structural rather than behavioural.**
    // The context below drives the managed entry points against a library that
    // exports two symbols and watches the translation happen; it can only reach
    // the entry points a host can call with no document and no surface. This
    // asks the question for all of them at once, and it is what covers an
    // import added later: declare one with no forwarder, or a forwarder with no
    // catch, and this fails.
    //
    // **What it proves is narrow, and saying so is the point.** It reads the
    // compiled exception-handling clauses, so it sees that a clause catching
    // `EntryPointNotFoundException` exists in the forwarder — not what that
    // clause builds, and not that the import call is inside the guarded region
    // at all. A forwarder that catches and swallows, or that calls the import
    // before the `try`, passes here and fails the drive below; a forwarder with
    // no clause at all fails here first, with a message that names the rule.
    // Both were measured by mutation.
    var methods = PackageMethods().ToArray();
    foreach (var import in PackageImports())
    {
        var entryPoint = EntryPointOf(import);
        var signature = SignatureOf(import);

        // **Unreachable outside its own type, or the forwarder is advice.** A
        // caller that can name the import binds it directly, and an
        // `EntryPointNotFoundException` from that call reaches a host
        // untranslated — which is the whole of issue #1308.
        Expect(
            import.DeclaringType.IsNestedPrivate,
            $"{entryPoint} is declared in {import.DeclaringType.Name}, which is not a private "
            + "nested type, so a caller can bind it directly and step around the forwarder");

        // The forwarder names the symbol through `[CallerMemberName]`, so the
        // two names agreeing is what makes the reported symbol the real one.
        Expect(
            import.Name == entryPoint,
            $"the import for {entryPoint} is declared as {import.Name}; a forwarder takes its "
            + "symbol name from its own name, so an EntryPoint alias would report the wrong one");

        var forwarders = methods
            .Where(m => m.Name == import.Name
                        && m.GetCustomAttribute<DllImportAttribute>() == null
                        && SignatureOf(m) == signature)
            .ToArray();

        Expect(
            forwarders.Length == 1,
            $"{entryPoint} has {forwarders.Length} forwarders with its signature, not one. "
            + "Every import needs exactly one same-named method a caller can reach");

        var body = forwarders[0].GetMethodBody()
            ?? throw new Exception($"{entryPoint}'s forwarder has no body to read");

        Expect(
            body.ExceptionHandlingClauses.Any(
                c => c.Flags == ExceptionHandlingClauseOptions.Clause
                     && c.CatchType == typeof(EntryPointNotFoundException)),
            $"{entryPoint}'s forwarder catches no EntryPointNotFoundException, so a library "
            + "older than this symbol escapes every catch a host was told to write (#1308)");
    }
});

Check("no [DllImport] hides in package sources this project does not compile", () =>
{
    // **A textual refusal, and deliberately the narrow kind.** It asks whether
    // a known declaration is present rather than parsing what a file declares —
    // the shape that does not lose to the grammar. Everything above reads the
    // compiled assembly and cannot see these files at all: `FfiCheck.csproj`
    // excludes `Runtime/Engine/`, because every file there references
    // `UnityEngine`, and compiles nothing outside `Runtime/`.
    //
    // Two places an import could hide, and both ship. One under
    // `Runtime/Engine/` is read by no gate: `package-compat` carries the same
    // exclusion and `just unity-editor` compiles the directory while checking
    // nothing about imports. One under `Samples~/` is worse — Unity imports a
    // sample into the CUSTOMER's assembly and compiles it there. Either would
    // need no forwarder and would reintroduce issue #1308 with every gate
    // green.
    //
    // It matches the word anywhere in the file, so a doc comment mentioning
    // `DllImport` fails it. That is the fail-closed direction. What it cannot
    // see is a P/Invoke declared some other way — `[LibraryImport]`, or a
    // pointer through `Marshal.GetDelegateForFunctionPointer` — neither of
    // which netstandard2.1 offers a Unity host today.
    var sources = Directory.GetFiles(packageDir, "*.cs", SearchOption.AllDirectories);
    Expect(sources.Length > 0, $"{packageDir} holds no C# at all; has the package moved?");

    // What this project compiles, and therefore what the checks above see:
    // `Runtime/` minus `Runtime/Engine/`. Everything else in the package ships
    // to a customer and is read by no gate here — `Samples~/` is imported into
    // a user's own assembly and compiled there.
    var compiled = Path.Combine(packageDir, "Runtime") + Path.DirectorySeparatorChar;
    var engine = Path.Combine(packageDir, "Runtime", "Engine") + Path.DirectorySeparatorChar;
    bool Seen(string path) =>
        path.StartsWith(compiled, StringComparison.Ordinal)
        && !path.StartsWith(engine, StringComparison.Ordinal);

    var offenders = sources
        .Where(f => !Seen(f) && File.ReadAllText(f).Contains("DllImport"))
        .Select(f => f.Substring(packageDir.Length).TrimStart(Path.DirectorySeparatorChar))
        .ToArray();
    Expect(
        offenders.Length == 0,
        "a P/Invoke outside the sources this project compiles is read by no gate that checks "
        + $"imports: [{string.Join(", ", offenders)}]. Move the declaration under Runtime/, "
        + "excluding Runtime/Engine/, which is where the forwarder rule is enforced");
});

// ---------------------------------------------------------------- versioning

Check("ds_abi_version resolves and matches the package's DS_ABI_VERSION", () =>
{
    var actual = DashsceneRuntime.LibraryAbiVersion;
    Expect(
        actual == DashsceneRuntime.PackageAbiVersion,
        $"library reports {actual}, package declares {DashsceneRuntime.PackageAbiVersion}");
});

Check("the handshake accepts a matching library (R-E16)", DashsceneRuntime.EnsureAbiCompatible);

Check("a MISMATCHED version is refused, reporting both numbers (R-E16)", () =>
{
    // R-E16's own check is "build a host against a mismatched value and assert
    // it refuses". `Native.AbiVersion` is a `const` and the compiler inlines it
    // at every use site, so no reflection can move it — `CompareAbiVersion`
    // exists as the seam that makes this performable, and production reaches it
    // through `EnsureAbiCompatible`.
    var wrong = DashsceneRuntime.PackageAbiVersion + 1;
    try
    {
        var compare = typeof(DashsceneRuntime).GetMethod(
            "CompareAbiVersion", BindingFlags.NonPublic | BindingFlags.Static)
            ?? throw new Exception("DashsceneRuntime.CompareAbiVersion is gone");
        compare.Invoke(null, new object[] { wrong });
        throw new Exception($"a package claiming version {wrong} was accepted");
    }
    catch (TargetInvocationException e) when (e.InnerException is DashsceneAbiMismatchException m)
    {
        // Both numbers, as fields rather than only inside the message —
        // "mismatch" without them tells a customer nothing about which half to
        // change.
        Expect(m.Expected == wrong, $"Expected was {m.Expected}, not {wrong}");
        Expect(
            m.Actual == DashsceneRuntime.LibraryAbiVersion,
            $"Actual was {m.Actual}, not the library's {DashsceneRuntime.LibraryAbiVersion}");
    }
});

// ------------------------------------------------------- lifetime and errors

Check("the CONSTRUCTOR performs the handshake, not just the seam (R-E16)", () =>
{
    // Both other R-E16 checks call `EnsureAbiCompatible` or the comparison
    // directly, so deleting the call from the constructor left all of them
    // green — measured. This asserts the ordering the requirement states:
    // `ds_abi_version` once BEFORE any other `ds_runtime_*` call.
    var latch = typeof(DashsceneRuntime).GetField(
        "_abiChecked", BindingFlags.NonPublic | BindingFlags.Static)
        ?? throw new Exception("DashsceneRuntime._abiChecked is gone");

    latch.SetValue(null, false);
    using (var runtime = new DashsceneRuntime())
    {
        Expect(
            (bool)latch.GetValue(null)!,
            "constructing a runtime did not perform the ABI handshake");
    }
});

Check("a runtime is created and freed, and says so on both properties", () =>
{
    // **Freed in a `finally`.** Reading the two properties needs the dispose
    // to have happened, so this cannot be a `using` — and a failing `Expect`
    // above an unguarded `Dispose` would leak a live slot into the library's
    // thread-affine table for every check that follows.
    var runtime = new DashsceneRuntime();
    try
    {
        Expect(!runtime.HasOutstandingLease, "a fresh runtime holds a lease");
    }
    finally
    {
        runtime.Dispose();
    }

    // **The success half of the pair `LastDisposeStatus` documents**, and the
    // one the older-library checks cannot assert: `Ok` alone does not say the
    // runtime was freed, an empty `LastDisposeDetail` beside it does. Without
    // this, a `Dispose` that reported a failure it did not have would satisfy
    // every substring assertion those checks make.
    Expect(
        runtime.LastDisposeStatus == DsStatus.Ok,
        $"a good free reported {runtime.LastDisposeStatus}");
    Expect(
        runtime.LastDisposeDetail.Length == 0,
        $"a good free left a detail behind: '{runtime.LastDisposeDetail}'");
});

Check("a tick with no document is NoDocument, and carries a message", () =>
{
    using var runtime = new DashsceneRuntime();
    try
    {
        runtime.Tick(0.016f);
        throw new Exception("the tick succeeded with no document loaded");
    }
    catch (DashsceneException e)
    {
        Expect(e.Status == DsStatus.NoDocument, $"status was {e.Status}");
        // A wrapper that returns the status without reading
        // `ds_last_error_message` discards the only description of the failure.
        // **Non-empty is not enough**: returning a constant string from
        // `LastMessage` satisfies that and never calls the library at all, and
        // that mutation was run and passed. Two different failures must
        // therefore produce two different messages, which a constant cannot.
        // **A substring only the library writes.** "Non-empty" and "differs
        // between failures" are both satisfied by synthesising the text from
        // the operation and the status, which never calls the library at all —
        // measured, and it left every check green. This phrase appears in
        // `set_last_error` and in nothing this package could compose.
        Expect(
            e.Detail.Contains("no document loaded"),
            $"the detail did not come from the library: '{e.Detail}'");
        noDocumentDetail = e.Detail;
    }
});

Check("bytes that are not a .dsb are Open", () =>
{
    using var runtime = new DashsceneRuntime();
    try
    {
        runtime.LoadDocument(new byte[] { 0x6E, 0x6F, 0x70, 0x65 });
        throw new Exception("garbage bytes loaded successfully");
    }
    catch (DashsceneException e)
    {
        Expect(e.Status == DsStatus.Open, $"status was {e.Status}");
        Expect(
            e.Detail.Length > 0 && e.Detail != noDocumentDetail,
            "two different failures produced the same message, so the detail is not "
            + $"the library speaking: '{e.Detail}'");
    }
});

Check("a mapped load of a missing path is Map", () =>
{
    // Deliberately long: the two-call sizing protocol in
    // `DashsceneException.LastMessage` allocates from what the first call
    // reports, and a short fixed buffer would truncate this.
    var missing = "/nonexistent/" + new string('d', 200) + "/no-such.dsb";
    using var runtime = new DashsceneRuntime();
    try
    {
        runtime.LoadDocumentMapped(missing, 0);
        throw new Exception("a missing path loaded successfully");
    }
    catch (DashsceneException e)
    {
        Expect(e.Status == DsStatus.Map, $"status was {e.Status}");

        // The library formats the path into this one, so a detail carrying it
        // cannot have been composed from the operation and status alone. It is
        // also long enough that a single-call implementation of the two-call
        // sizing protocol would truncate it.
        Expect(
            e.Detail.Contains(missing),
            $"the detail did not name the path the caller gave: '{e.Detail}'");
    }
});

Check("a document at an OFFSET inside a container loads (story #1124)", () =>
{
    // **The one check that executes the ranged loader's two `ulong` slots.**
    // Everything else on this surface is reachable by a path, and a document
    // packed inside an APK is not — `AssetManager.openFd` reports a start
    // offset and a length into `base.apk` and no path of its own.
    //
    // The container is built here rather than committed: what is under test is
    // the offset arithmetic across the boundary, and a committed container
    // would freeze one offset. **The offset is deliberately a multiple of no
    // page size in scope** — neither the format's 4096 nor the 16384 this host
    // and a 16 KB-page Android device use — and it is past the first page on
    // both, so it is not the trivial case either. That is what a real APK
    // gives: `zipalign` aligns an ordinary stored entry to 4 bytes, and the
    // entry measured on a Unity Android build sat at 24073616, which is 1424
    // past a 4 KiB boundary and 5520 past a 16 KiB one.
    var document = File.ReadAllBytes(fixture);
    var container = Path.Combine(
        Path.GetTempPath(), $"ffi-check-container-{Guid.NewGuid():N}.bin");
    const ulong offset = 40961;
    try
    {
        // Padded with bytes that are not zeros: a loader that ignored the
        // offset would otherwise meet a plausible run of nulls rather than
        // bytes that cannot be a header.
        var padding = new byte[offset];
        for (var i = 0; i < padding.Length; i++)
        {
            padding[i] = (byte)(i % 251 + 1);
        }

        using (var stream = File.Create(container))
        {
            stream.Write(padding, 0, padding.Length);
            stream.Write(document, 0, document.Length);
            stream.Write(padding, 0, padding.Length);
        }

        var range = DocumentRange.Window(container, offset, (ulong)document.Length);

        // **Against the whole-file load, not against zero.** "Some rects
        // arrived" is satisfied by any range that happens to parse — a shifted
        // but still-parseable window, or a dropped `shownRoot`. Comparing all
        // the slice counts against the same document loaded from its own
        // path is what says the range named THIS document and showed the same
        // root.
        var viaRange = SliceCounts(r => r.LoadDocumentMapped(range, 0));
        var viaWholeFile = SliceCounts(r => r.LoadDocumentMapped(fixture, 0));
        Expect(
            viaWholeFile["Rects"] > 0,
            "the whole-file load committed no rects, so there is nothing to compare against");
        Expect(
            viaRange.Count == viaWholeFile.Count
            && viaRange.All(e => viaWholeFile.TryGetValue(e.Key, out var n) && n == e.Value),
            "the document at the offset produced a different frame from the same document "
            + $"loaded whole: [{Describe(viaRange)}] against [{Describe(viaWholeFile)}]");

        // And the refusals, on the same container so a failure cannot be the
        // file being unreadable.
        using (var runtime = new DashsceneRuntime())
        {
            var past = DocumentRange.Window(container, offset, (ulong)document.Length + 1_000_000);
            try
            {
                runtime.LoadDocumentMapped(past, 0);
                throw new Exception("a range past the end of the container loaded");
            }
            catch (DashsceneException e)
            {
                Expect(e.Status == DsStatus.Map, $"status was {e.Status}");
                Expect(
                    e.Detail.Contains(container),
                    $"the detail did not name the container: '{e.Detail}'");
            }
        }
    }
    finally
    {
        // After the runtimes are disposed, so no mapping is outstanding.
        File.Delete(container);
    }
});

Check("DocumentRange refuses a range that cannot name bytes, before any call", () =>
{
    // The managed guard, which exists because a host that arrived at 0 got it
    // from a container query that failed rather than from a real entry — and
    // because `AssetFileDescriptor.UNKNOWN_LENGTH` is -1, which becomes a very
    // large `ulong` rather than 0.
    try
    {
        DocumentRange.Window("/some/container", 0, 0);
        throw new Exception("a length of 0 was accepted");
    }
    catch (ArgumentOutOfRangeException)
    {
    }

    try
    {
        DocumentRange.Window("/some/container", ulong.MaxValue, 2);
        throw new Exception("an overflowing range was accepted");
    }
    catch (ArgumentOutOfRangeException)
    {
    }

    try
    {
        DocumentRange.Window(null, 0, 1);
        throw new Exception("a null container was accepted");
    }
    catch (ArgumentNullException)
    {
    }

    // Empty, not only null. Without this the library reports it as
    // `File::open("")` — Map, with a message naming no argument.
    foreach (var (what, build) in new (string, Action)[]
             {
                 ("Window", () => DocumentRange.Window(string.Empty, 0, 1)),
                 ("WholeFile", () => DocumentRange.WholeFile(string.Empty)),
             })
    {
        try
        {
            build();
            throw new Exception($"{what} accepted an empty container path");
        }
        catch (ArgumentException e) when (!(e is ArgumentNullException))
        {
            Expect(
                e.Message.Contains("names no file"),
                $"{what}'s refusal did not say what was wrong: {e.Message}");
            Expect(e.ParamName != null, $"{what}'s refusal named no argument");
        }
    }

    // **The other door into the same C call, and it refuses differently on
    // purpose.** `LoadDocumentMapped(string, uint)` has answered
    // `DsStatus.Map` for a bad path since story #1121 and every host wraps a
    // load in `catch (DashsceneException)`, so its empty-path guard improves
    // the diagnosis without moving the type. Asserted, because "both refuse it"
    // would otherwise be true of a version that raised something the
    // prescribed catch does not see.
    using (var runtime = new DashsceneRuntime())
    {
        try
        {
            runtime.LoadDocumentMapped(string.Empty, 0);
            throw new Exception("LoadDocumentMapped accepted an empty path");
        }
        catch (DashsceneException e)
        {
            Expect(e.Status == DsStatus.Map, $"status was {e.Status}");
            Expect(
                e.Message.Contains("names no file"),
                $"the refusal did not say what was wrong: {e.Message}");
        }
    }
});

Check("a missing entry point is reported as an ABI mismatch with equal numbers", () =>
{
    // **The mismatch `ds_abi_version` cannot see.** Adding a symbol does not
    // move `DS_ABI_VERSION`, so a package built after story #1124 loaded
    // against a library from before passes the handshake and then meets an
    // `EntryPointNotFoundException` at the first call — which is not a
    // `DashsceneException` and escapes every catch a host was told to write.
    // `DashsceneRuntime` rethrows it as the type R-E16 already makes every host
    // handle, and this is that type's contract.
    //
    // **This is the type's contract, not the binding failure**, which is
    // provoked further down: .NET consults an assembly's `DllImportResolver`
    // once per library name and caches the module, and `SetDllImportResolver`
    // throws if called a second time for one assembly — so this run, having
    // already resolved `dashscene_ffi` to a library that DOES export the
    // symbol, cannot present one that does not. The second load context below
    // is what can, and it drives the managed entry points through it.
    // **Constructed directly, not through reflection.** This project compiles
    // the package's own sources, so the type and its internal constructor are
    // in scope — and a rename then fails to compile here rather than becoming a
    // NullReferenceException out of a `GetProperty` that returned null.
    var thrown = new DashsceneSymbolMissingException(
        "ds_runtime_load_document_mapped_range",
        DashsceneRuntime.PackageAbiVersion,
        DashsceneRuntime.LibraryAbiVersion);

    Expect(
        thrown is DashsceneAbiMismatchException,
        "it must be a DashsceneAbiMismatchException, or an R-E16 catch does not see it");
    Expect(
        thrown.Expected == thrown.Actual,
        $"against this library the two numbers must AGREE — that they do is why the handshake "
        + $"misses this class: {thrown.Expected} against {thrown.Actual}");
    Expect(
        thrown.Symbol == "ds_runtime_load_document_mapped_range",
        "the refusal must name the symbol");
    Expect(
        thrown.Message.Contains("Rebuild the native library"),
        $"the refusal must say what to do: {thrown.Message}");
});

// -------------------------------------------- libraries older than this package

// **The failure issue #1308 is about, provoked rather than described.**
//
// `DS_ABI_VERSION` deliberately does not move when a symbol is added, so a
// package built after one arrived and loaded against a library from before
// passes the handshake and then fails at the first call to it — lazily, where
// .NET binds the import. `older-library.c` is those libraries: one file built
// several ways, each reaching a case the others cannot, and that file is where
// they are enumerated.
//
// **Each needs its own `AssemblyLoadContext`.** A resolver is consulted once per
// library name per assembly and the module is cached, and
// `SetDllImportResolver` throws on a second call for one assembly — so the copy
// of this assembly that has already resolved `dashscene_ffi` to the real
// library can never see a different one. A second context holds a second copy
// of the package, with its own statics, its own resolver and its own imports. A
// second process would do as well and costs more.
//
// Everything crosses that boundary by reflection, because the probe's types are
// not this one's: `Driftsys.Dashscene.DsStatus` over there is a different `Type`
// from the one this file compiled against, and only the framework's own types —
// `string`, `IDisposable` — are shared.
var probeLocation = typeof(DashsceneRuntime).Assembly.Location;

// **Refused rather than skipped**, on the rule the paths above follow: a
// single-file publish reports no `Location` and nothing could be loaded a second
// time, and the checks that need it are the only ones that provoke the failure.
// `dotnet run`, which is how the recipe runs this, always reports one.
if (string.IsNullOrEmpty(probeLocation))
{
    Console.Error.WriteLine(
        "ffi-check: this assembly reports no Location, so the older-library checks cannot "
        + "load a second copy of it. Was this published as a single file?");
    return 2;
}

(Assembly Assembly, Type Runtime, Type Native) ProbeContext(string name, string library)
{
    var context = new AssemblyLoadContext(name);
    var assembly = context.LoadFromAssemblyPath(probeLocation);
    NativeLibrary.SetDllImportResolver(
        assembly,
        (n, asm, path) => n == Native.Lib ? NativeLibrary.Load(library) : IntPtr.Zero);
    return (
        assembly,
        assembly.GetType("Driftsys.Dashscene.DashsceneRuntime")
            ?? throw new Exception($"the {name} context has no DashsceneRuntime"),
        assembly.GetType("Driftsys.Dashscene.Native")
            ?? throw new Exception($"the {name} context has no Native"));
}

var older = ProbeContext("older-library", stubPath);
var skewed = ProbeContext("skewed-library", stubSkewPath);
var silent = ProbeContext("silent-library", stubSilentPath);
var refusesFree = ProbeContext("refusing-free-library", stubRefusesPath);
var refusesLease = ProbeContext("refusing-lease-library", stubLeasePath);

// The probe's runtime, constructed through its own handshake.
object ConstructProbeRuntime()
{
    try
    {
        return Activator.CreateInstance(older.Runtime);
    }
    catch (TargetInvocationException e)
    {
        throw new Exception(
            $"the older library refused the construction this class depends on: {e.InnerException}");
    }
}

// One face for a probe call, in the probe's own assembly.
//
// **Its bytes are never read.** The call fails where .NET binds the import,
// before the library sees an argument; what the face has to carry is what
// `TextFontFace.ThrowIfUnusable` demands, which is a family and some bytes.
object ProbeFaceList()
{
    var faceType = older.Assembly.GetType("Driftsys.Dashscene.TextFontFace")
        ?? throw new Exception("Driftsys.Dashscene.TextFontFace is gone");
    var face = Activator.CreateInstance(faceType);
    faceType.GetProperty("Family").SetValue(face, "Inter");
    faceType.GetProperty("FontBytes").SetValue(face, new byte[] { 1, 2, 3, 4 });

    var list = (System.Collections.IList)Activator.CreateInstance(
        typeof(List<>).MakeGenericType(faceType));
    list.Add(face);
    return list;
}

// What a probe call threw, unwrapped from reflection's own exception.
Exception ProbeThrow(Func<object> call)
{
    try
    {
        call();
    }
    catch (TargetInvocationException e)
    {
        return e.InnerException;
    }

    return null;
}

// Calls one forwarder on a probe's `Native` and returns what it threw.
//
// **Directly, with default arguments, and that is safe here.** The import is
// bound at the first call, so a forwarder for a symbol the library does not
// export fails before the library sees an argument — nothing dereferences the
// nulls and zeros below. It is also the only way to reach the five entry points
// no managed wrapper calls at all — the four a surface-handing host makes, and
// the loader whose font cascade story #1123 owns.
Exception DriveForwarder(Assembly probe, MethodInfo import)
{
    // **Found anywhere in the probe's package, not on one type.** `Native.cs`
    // blesses a sibling file declaring its import in a private nested type of
    // its own with a forwarder beside it, and the structural check enforces
    // exactly that — so looking only on `Native` would refuse the shape this
    // package documents, with a message naming the wrong type. Matched the same
    // way the structural check matches: name and signature, not extern.
    var entryPoint = EntryPointOf(import);
    var signature = SignatureOf(import);
    var candidates = probe.GetTypes()
        .Where(t => t.Namespace != null
                    && t.Namespace.StartsWith("Driftsys.Dashscene", StringComparison.Ordinal))
        .SelectMany(t => t.GetMethods(
            BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Static
            | BindingFlags.DeclaredOnly))
        .Where(m => m.Name == import.Name
                    && m.GetCustomAttribute<DllImportAttribute>() == null
                    && SignatureOf(m) == signature)
        .ToArray();

    var forwarder = candidates.Length == 1
        ? candidates[0]
        : throw new Exception(
            $"{entryPoint} has {candidates.Length} forwarders with its signature in the probe, "
            + "not one");

    var parameters = forwarder.GetParameters();
    var arguments = new object[parameters.Length];
    for (var i = 0; i < arguments.Length; i++)
    {
        // `out T` arrives as `T&`, and only that is unwrapped: `byte[]` is an
        // array whose ELEMENT type is `byte`, so unwrapping it too would pass a
        // boxed zero where an array is declared.
        var type = parameters[i].ParameterType;
        var declared = type.IsByRef ? type.GetElementType() : type;
        arguments[i] = declared.IsValueType ? Activator.CreateInstance(declared) : null;
    }

    try
    {
        forwarder.Invoke(null, arguments);
    }
    catch (TargetInvocationException e)
    {
        return e.InnerException;
    }

    return null;
}

// Every forwarder this library does not export must report its own symbol.
//
// **What the library exports is read from the library**, not taken on trust:
// a name skipped here is a forwarder nobody drives, so a skip-list that drifted
// — or that was widened by hand — would remove coverage silently. Measured:
// widening it by three names left the gate green before this assertion existed.
void EveryForwarderTranslates(Assembly probe, string library, uint reported)
{
    var handle = NativeLibrary.Load(library);
    var failures = new List<string>();
    var driven = 0;

    foreach (var import in PackageImports())
    {
        var entryPoint = EntryPointOf(import);
        if (NativeLibrary.TryGetExport(handle, entryPoint, out _))
        {
            // Exported here, so its own absence cannot be staged against this
            // library. Another build stages it, or it is named as unstageable.
            continue;
        }

        driven++;
        void Require(bool condition, string message)
        {
            if (!condition)
            {
                failures.Add($"{entryPoint}: {message}");
            }
        }

        var thrown = DriveForwarder(probe, import);
        if (thrown == null)
        {
            failures.Add($"{entryPoint}: the forwarder returned, against a library lacking it");
            continue;
        }

        var type = thrown.GetType();
        if (type.FullName != "Driftsys.Dashscene.DashsceneSymbolMissingException")
        {
            failures.Add(
                $"{entryPoint}: threw {type.FullName}, which is what a host's catch does not see");
            continue;
        }

        Require(
            (string)type.GetProperty("Symbol").GetValue(thrown) == entryPoint,
            $"the refusal named {type.GetProperty("Symbol").GetValue(thrown)} instead");
        Require(
            (uint)type.GetProperty("Expected").GetValue(thrown) == DashsceneRuntime.PackageAbiVersion,
            "Expected must be this package's own constant");
        Require(
            (uint)type.GetProperty("Actual").GetValue(thrown) == reported,
            $"Actual was {type.GetProperty("Actual").GetValue(thrown)} and the library reports "
            + $"{reported} — it must be READ rather than assumed");

        // R-E16's catch is `DashsceneAbiMismatchException`, and a host that
        // wrote only that one must still see this.
        Require(
            type.BaseType.FullName == "Driftsys.Dashscene.DashsceneAbiMismatchException",
            $"its base is {type.BaseType.FullName}, so an R-E16 catch misses it");
    }

    // **Every offender, not the first.** Fourteen forwarders share one shape,
    // so a change that breaks the shape breaks all of them, and reporting one
    // per run costs a run per symbol.
    Expect(
        failures.Count == 0,
        $"{failures.Count} of {driven} driven forwarders: {string.Join("; ", failures)}");

    // **And the number driven is the number this library lacks**, counted from
    // its own export table rather than from the loop. A `continue` added inside
    // the loop — or a skip-list, which this deliberately does not have — would
    // otherwise remove a forwarder's only coverage with nothing complaining.
    var lacking = PackageImports()
        .Count(m => !NativeLibrary.TryGetExport(handle, EntryPointOf(m), out _));
    Expect(
        driven == lacking && driven > 0,
        $"{driven} forwarders were driven and this library lacks {lacking} of the package's "
        + "imports; every one it lacks must be driven");
}

Check("EVERY forwarder turns a missing symbol into the R-E16 type, named for itself", () =>
{
    // **The check that covers the whole surface**, including the five entry
    // points no managed code calls at all. Without it a forwarder that rethrows
    // untranslated, or catches and swallows, is invisible for every symbol the
    // managed checks below do not drive — measured, on nine of the fifteen.
    //
    // What this library exports cannot have its own absence staged here, so
    // the other builds take those: the skewed one drives `ds_runtime_new`, and
    // the silent one drives `ds_abi_version` — whose absence is handed back
    // rather than translated, because translating needs a version read from
    // the library and it IS the read.
    EveryForwarderTranslates(older.Assembly, stubPath, DashsceneRuntime.PackageAbiVersion);
});

Check("the reported version is READ from the library, not assumed equal (#1308)", () =>
{
    // **The skewed build reports a version this package was not built against**,
    // which no other fixture can: the handshake refuses a disagreement, so a
    // constructed runtime can never see one. Driving the forwarders directly
    // steps around the handshake, and `Actual` then differs from `Expected` —
    // which is what says `SymbolMissing` reads the number rather than copying
    // its own constant. Their AGREEING in production is a fact about the
    // sequence, not about the type, and this is the check that separates them.
    //
    // It also drives `ds_runtime_new`, which the build above exports.
    // **Read from the library rather than written twice.** The recipe passes
    // the skew to the compiler; repeating the number here would be a second
    // copy of it in a second language, with nothing deriving one from the
    // other.
    var reported = (uint)skewed.Runtime.GetProperty("LibraryAbiVersion").GetValue(null);
    Expect(
        reported != DashsceneRuntime.PackageAbiVersion,
        $"the skewed library reports {reported}, the same as this package — then Actual and "
        + "Expected agree whatever SymbolMissing does, and this check discriminates nothing");

    EveryForwarderTranslates(skewed.Assembly, stubSkewPath, reported);
});

Check("a library exporting NEITHER the symbol nor the handshake is handed back unchanged", () =>
{
    // The degenerate case `Native.SymbolMissing` names: with no
    // `ds_abi_version` there is no version to report and no disagreement to
    // describe, so the binding failure keeps its own type and travels beside
    // the `DllNotFoundException` a host already handles.
    //
    // **It must still name the symbol that failed.** Losing that — by letting
    // the exception from the version read escape instead — would report
    // `ds_abi_version` for every missing symbol in the package.
    var thrown = DriveForwarder(silent.Assembly, ImportNamed("ds_runtime_tick"));
    Expect(thrown != null, "the forwarder returned against a library exporting nothing");
    Expect(
        thrown is EntryPointNotFoundException,
        $"threw {thrown.GetType().FullName}; with no version to report there is nothing to "
        + "translate it into");
    Expect(
        thrown.Message.Contains("ds_runtime_tick"),
        $"the refusal must name the symbol that failed, not the version read: {thrown.Message}");

    // **The frame that names the import survives**, which is the whole reason
    // `SymbolMissing` rethrows through `ExceptionDispatchInfo` rather than
    // handing the exception back to be thrown again: `throw caught` at the call
    // site overwrites `StackTrace` with the forwarder, and which import failed
    // to bind is the only diagnostic this case has.
    Expect(
        (thrown.StackTrace ?? string.Empty).Contains("Imports.ds_runtime_tick"),
        $"the binding frame was discarded by a rethrow: {thrown.StackTrace}");

    // **`ds_abi_version`'s own forwarder, which no other library can stage.**
    // Translating needs a version read from the library and it IS the read, so
    // its absence has nothing to become — the same hand-back, and this is the
    // only place the fifteenth forwarder is driven at all.
    var version = DriveForwarder(silent.Assembly, ImportNamed("ds_abi_version"));
    Expect(version != null, "the ds_abi_version forwarder returned against a silent library");
    Expect(
        version is EntryPointNotFoundException,
        $"ds_abi_version's forwarder threw {version.GetType().FullName}");
    Expect(
        version.Message.Contains("ds_abi_version"),
        $"it must name itself: {version.Message}");
});

Check("a package newer than its library passes the handshake and constructs (#1308)", () =>
{
    // **The premise of the whole class.** If the handshake caught this, there
    // would be nothing to fix: the library agrees on `DS_ABI_VERSION` because
    // adding a symbol does not move it, so construction succeeds against a
    // library missing thirteen of the fifteen entry points this package binds.
    var version = older.Runtime.GetProperty("LibraryAbiVersion").GetValue(null);
    Expect(
        (uint)version == DashsceneRuntime.PackageAbiVersion,
        $"the older library reports {version}, so the handshake would have caught it and this "
        + "check would be testing a different failure");

    using ((IDisposable)ConstructProbeRuntime())
    {
    }
});

Check("every managed entry point a host can call reports the missing symbol", () =>
{
    // **The host's own path, not the forwarders.** The check above proves each
    // forwarder translates; this proves the translation survives the managed
    // API a host actually writes — `LoadDocument`, the two mapped loaders, the
    // tick and the frame acquire, each on a constructed runtime.
    var rangeType = older.Assembly.GetType("Driftsys.Dashscene.DocumentRange");
    var window = rangeType.GetMethod("Window", BindingFlags.Public | BindingFlags.Static)
        .Invoke(null, new object[] { fixture, 0UL, 16UL });

    object runtime = ConstructProbeRuntime();

    object Call(string method, Type[] signature, object[] args) =>
        older.Runtime.GetMethod(method, signature).Invoke(runtime, args);

#if DASHSCENE_DEMO_PRODUCER
    // The probe's own `DemoScenes`, from the same copied assembly `older.Runtime`
    // came from — not this program's, whose imports are bound to the real
    // library and would answer rather than throw.
    Type DemoScenesType() =>
        older.Runtime.Assembly.GetType("Driftsys.Dashscene.DemoScenes")
        ?? throw new Exception(
            "the probe assembly carries no DemoScenes; is DASHSCENE_DEMO_PRODUCER "
            + "defined for the copy this context loads?");

    object CallDemoScenes(string method, int index) =>
        DemoScenesType().GetMethod(method, new[] { typeof(int) }).Invoke(null, new object[] { index });
#endif

    var driven = new (string Symbol, Func<object> Call)[]
    {
        ("ds_runtime_load_document",
            () => Call("LoadDocument", new[] { typeof(byte[]) }, new object[] { new byte[] { 1, 2, 3, 4 } })),
        ("ds_runtime_load_document_mapped",
            () => Call("LoadDocumentMapped", new[] { typeof(string), typeof(uint) }, new object[] { fixture, 0u })),
        ("ds_runtime_load_document_mapped_range",
            () => Call("LoadDocumentMapped", new[] { rangeType, typeof(uint) }, new[] { window, (object)0u })),
        ("ds_runtime_tick",
            () => Call("Tick", new[] { typeof(float) }, new object[] { 0.016f })),
        ("ds_runtime_acquire_frame",
            () => Call("AcquireFrame", Type.EmptyTypes, null)),
        // Story #1123 wrapped the loader that takes a font cascade, so it moves
        // out of the "declared and unreachable" list below and is driven like
        // the other four.
        ("ds_runtime_load_document_with_text",
            () => Call(
                "LoadDocumentWithText",
                new[] { typeof(byte[]), ProbeFaceList().GetType().GetInterfaces()
                    .First(i => i.IsGenericType
                                && i.GetGenericTypeDefinition() == typeof(IReadOnlyList<>)) },
                new object[] { new byte[] { 1, 2, 3, 4 }, ProbeFaceList() })),
        ("ds_runtime_atlas_count",
            () => Call("ReadAtlases", Type.EmptyTypes, null)),
        // Story #1449's two, wrapped rather than declared and unreachable: the
        // Unity painter reads the kind set on every drawn frame and the strip
        // on every frame whose generation moved, so both are on a host's own
        // path and both belong here.
        ("ds_runtime_kind_set",
            () => Call("KindSet", Type.EmptyTypes, null)),
        ("ds_runtime_gradient_strip",
            () => Call("GradientStrip", Type.EmptyTypes, null)),
        // Story #1450's band setter, wrapped by the sub-task that made the
        // Unity hosts call it: every host sets it beside `BrgPainter.EdgeWidth`,
        // so it is on a host's own path like the two above.
        ("ds_runtime_set_aa_band",
            () => Call("SetAaBand", new[] { typeof(float) }, new object[] { 1.0f })),
#if DASHSCENE_DEMO_PRODUCER
        // The demonstration's seven, driven rather than exempted (story #1342).
        //
        // **This is the whole reason the demo configuration exists.** These
        // imports sit behind a `#if` the shipped pass never defines, so without
        // this run they would be compiled by nothing and bound by nothing — and
        // a renamed entry point would reach the demonstration as an unhandled
        // `EntryPointNotFoundException` from inside a frame loop. That is issue
        // #1308's class, and it is what the second condition on story #1342
        // asks to be closed.
        ("ds_demo_build",
            () => Call(
                "BuildDemoScene",
                new[] { typeof(int), typeof(uint), typeof(uint) },
                new object[] { 0, 1280u, 800u })),
        ("ds_demo_pulse",
            () => Call("PulseDemoScene", new[] { typeof(ulong) }, new object[] { 1ul })),
        ("ds_demo_action",
            () => Call("RunDemoAction", Type.EmptyTypes, null)),
        // The signal is the channel a person drives, distinct from the pulse
        // above; issue #1389 found it declared and bound by nothing, because
        // story #1342's set was written when there were six.
        ("ds_demo_signal",
            () => Call("SetDemoSignal", new[] { typeof(float) }, new object[] { 0.5f })),
        // The three readers are static on `DemoScenes` rather than members of
        // the runtime, so they are reached through the probe's own copy of that
        // type rather than through `Call`.
        ("ds_demo_scene_count",
            () => DemoScenesType().GetProperty("Count").GetValue(null)),
        ("ds_demo_scene_name",
            () => CallDemoScenes("Name", 0)),
        ("ds_demo_scene_summary",
            () => CallDemoScenes("Summary", 0)),
        // Story #1444's two. The face key is a static reader like the three
        // above; the run text takes a runtime handle, so it is a member call
        // like the pulse and the signal. Both answer the empty string here —
        // no scene is installed and no library exports them — which is the
        // point: what is driven is the FORWARDER, so a missing symbol reaches
        // the caller as this package's own exception rather than as
        // EntryPointNotFoundException (issue #1308).
        ("ds_demo_face_key",
            () => CallDemoScenes("FaceKey", 0)),
        ("ds_demo_run_text",
            () => Call("DemoRunText", new[] { typeof(int) }, new object[] { 0 })),
#endif
    };

    // **Every import is accounted for, or this list is not total.** The
    // forwarder drive above covers the surface; this one covers the managed
    // API a host writes, and a tuple quietly dropped from it would be invisible
    // without this — measured: deleting the `AcquireFrame` row left the gate
    // green. The other ten are named with where they are reached instead.
    var elsewhere = new SortedSet<string>(StringComparer.Ordinal)
    {
        // The constructor makes both of these before anything else can run.
        "ds_abi_version",
        "ds_runtime_new",
        // The `Dispose` checks below, which cannot report through this shape
        // because `Dispose` must not throw.
        "ds_runtime_free",
        // The planted-lease checks below: no library here can hand out a lease,
        // so the release is reached through one that was put there.
        "ds_runtime_release_frame",
        // Reached only after a call returned a failing status, which is what
        // the refusing-free and refusing-release libraries produce.
        "ds_last_error_message",
        // Reached only after `ds_runtime_atlas_count` returns a non-zero count,
        // which no library here can stage: the count is itself missing from
        // every stub, so `ReadAtlases` throws before it. Driving it needs a
        // stub that exports the count and not the atlas, which belongs in
        // `unity/ffi-check/older-library.c` beside the five that are there.
        // Its forwarder is covered structurally by the check above.
        "ds_runtime_atlas",
    };

    var noWrapper = new SortedSet<string>(StringComparer.Ordinal)
    {
        // All four belong to a host that hands dashscene a surface, which a
        // Unity host does not do. They are declared because an unbound symbol
        // is an ungated one, and the forwarder drive is what covers them.
        // `ds_runtime_load_document_with_text` was the fifth until story #1123
        // wrapped it; it is driven above.
        "ds_runtime_attach_surface",
        "ds_runtime_detach_surface",
        "ds_runtime_draw",
        "ds_runtime_resize",
    };

    // **No symbol is named twice.** The union below cannot see a symbol left
    // in `noWrapper` after its wrapper landed and it was added to `driven`:
    // that is how story #1450's band setter would have kept a stale "no
    // managed API" entry with every check green.
    var named = driven.Select(d => d.Symbol).Concat(elsewhere).Concat(noWrapper).ToList();
    var twice = named.GroupBy(n => n).Where(g => g.Count() > 1).Select(g => g.Key).ToList();
    Expect(
        twice.Count == 0,
        $"named in more than one of driven, elsewhere and noWrapper: [{string.Join(", ", twice)}]");

    var covered = new SortedSet<string>(driven.Select(d => d.Symbol), StringComparer.Ordinal);
    covered.UnionWith(elsewhere);
    covered.UnionWith(noWrapper);
    var declared = new SortedSet<string>(PackageImports().Select(EntryPointOf), StringComparer.Ordinal);
    Expect(
        covered.SetEquals(declared),
        "every import must be driven here or named with where it is reached instead. In neither: "
        + $"[{string.Join(", ", declared.Except(covered))}]; named and not declared: "
        + $"[{string.Join(", ", covered.Except(declared))}]");

    foreach (var (symbol, call) in driven)
    {
        var thrown = ProbeThrow(call);
        Expect(thrown != null, $"{symbol}: the call succeeded against a library that lacks it");
        Expect(
            thrown.GetType().FullName == "Driftsys.Dashscene.DashsceneSymbolMissingException",
            $"{symbol}: threw {thrown.GetType().FullName}, which is what a host's catch does not see");
        Expect(
            (string)thrown.GetType().GetProperty("Symbol").GetValue(thrown) == symbol,
            $"{symbol}: the refusal named another symbol");
    }

    // The runtime is not disposed: the older library exports no
    // `ds_runtime_free`, which the next checks are about.
});

Check("Dispose reports a free that never reached the library, and does not throw", () =>
{
    // **`Dispose` reports and does not throw** is one of the binding's
    // decisions that is a defect if reversed, and until this library existed
    // nothing could make a free fail with a live handle — the gap
    // `docs/design/unity-csharp-host.md` named. A missing `ds_runtime_free` is
    // that failure, and it is the one the translation must not turn into a
    // throw out of a teardown that runs during unwinding.
    var runtime = ConstructProbeRuntime();
    ((IDisposable)runtime).Dispose();

    var status = older.Runtime.GetProperty("LastDisposeStatus").GetValue(runtime);
    var detail = (string)older.Runtime.GetProperty("LastDisposeDetail").GetValue(runtime);
    Expect(
        status.ToString() == "Ok",
        $"LastDisposeStatus was {status}; no call answered a status, so there is none to report");
    Expect(
        detail.Contains("ds_runtime_free"),
        $"LastDisposeDetail must name the symbol that could not be reached: '{detail}'");

    // **The handle stays live**, exactly as it does for a free the library
    // refused: zeroing it would make the retry the property invites hit the
    // disposed guard and do nothing.
    var handleField = older.Runtime.GetField("_handle", BindingFlags.NonPublic | BindingFlags.Instance);
    Expect((ulong)handleField.GetValue(runtime) != 0, "the handle was cleared by a free that never happened");

    // And a second `Dispose` is quiet, retries, and leaves the same report —
    // rather than clearing it or reporting a different failure.
    ((IDisposable)runtime).Dispose();
    Expect(
        (string)older.Runtime.GetProperty("LastDisposeDetail").GetValue(runtime) == detail,
        "the second Dispose changed what the first reported");
    Expect((ulong)handleField.GetValue(runtime) != 0, "the second Dispose cleared the handle");
});

Check("Dispose records a LEASE release that never reached the library, and does not throw", () =>
{
    // **The branch `DashsceneRuntime.Dispose` grew for this class**, and the
    // one no library can stage on its own: reaching it needs an outstanding
    // lease, and `ds_runtime_acquire_frame` cannot bind against this library
    // either. So the lease is planted rather than acquired — nothing reads the
    // frame it carries, because the release fails to bind before it is used.
    //
    // What it pins: the lease release's refusal is RECORDED, the free that
    // follows still runs and records its own, and neither throws out of a
    // method that executes during unwinding.
    var runtime = ConstructProbeRuntime();
    var leaseType = older.Assembly.GetType("Driftsys.Dashscene.FrameLease");
    var frameType = older.Assembly.GetType("Driftsys.Dashscene.DsFrame");
    var lease = Activator.CreateInstance(
        leaseType,
        BindingFlags.NonPublic | BindingFlags.Instance,
        null,
        new[] { runtime, Activator.CreateInstance(frameType) },
        null);
    older.Runtime.GetField("_lease", BindingFlags.NonPublic | BindingFlags.Instance)
        .SetValue(runtime, lease);

    ((IDisposable)runtime).Dispose();

    var detail = (string)older.Runtime.GetProperty("LastDisposeDetail").GetValue(runtime);
    Expect(
        detail.Contains("ds_runtime_release_frame"),
        $"the lease release's refusal was dropped: '{detail}'");
    Expect(
        detail.Contains("ds_runtime_free"),
        $"the free ran but its own refusal was dropped: '{detail}'");

    // **No status, because no call answered one.** Both the release and the
    // free failed to bind here, so `LastDisposeStatus` must stay `Ok` and the
    // detail is what says the runtime was not freed — which is why the property
    // documents the pair.
    var status = older.Runtime.GetProperty("LastDisposeStatus").GetValue(runtime);
    Expect(status.ToString() == "Ok", $"nothing answered a status, yet one was reported: {status}");
});

Check("a free that ANSWERS, with no channel to describe it, still does not throw", () =>
{
    // **The one route by which a translated exception could still escape
    // `Dispose`**, and it needs a library the other builds cannot be: one whose
    // `ds_runtime_free` binds and refuses, so the teardown asks
    // `ds_last_error_message` what happened — and that symbol is the one this
    // build does not export.
    //
    // `DashsceneException.LastMessage` is what must absorb it. A diagnostic
    // channel that throws replaces the diagnosis: the host would meet a
    // symbol-missing exception where its `DsStatus.BadHandle` should be, out of
    // a method that runs during unwinding.
    var runtime = Activator.CreateInstance(refusesFree.Runtime);
    ((IDisposable)runtime).Dispose();

    var status = refusesFree.Runtime.GetProperty("LastDisposeStatus").GetValue(runtime);
    var detail = (string)refusesFree.Runtime.GetProperty("LastDisposeDetail").GetValue(runtime);
    Expect(
        status.ToString() == "BadHandle",
        $"the status the library ANSWERED must survive: it reported {status}");
    Expect(
        detail.Contains("ds_last_error_message"),
        $"the detail must say why there is no description: '{detail}'");

    var handleField = refusesFree.Runtime
        .GetField("_handle", BindingFlags.NonPublic | BindingFlags.Instance);
    Expect((ulong)handleField.GetValue(runtime) != 0, "a refused free must leave the handle live");
});

Check("a runtime CAN be freed while LastDisposeStatus reports a failure", () =>
{
    // **The state `LastDisposeStatus` documents and nothing could produce.**
    // This library's release answers `DS_PANIC` and its free then succeeds, so
    // the status carries the release's failure while the runtime is gone — the
    // reason that property is not a "was it freed" flag, and a claim that stood
    // on reading alone until this fixture existed.
    //
    // It also drives `LastMessage`'s absorb on the path that is NOT `Dispose`'s
    // free: the release's failing status reaches `ThrowIfFailed`, which asks a
    // channel this library does not export.
    var runtime = Activator.CreateInstance(refusesLease.Runtime);
    var leaseType = refusesLease.Assembly.GetType("Driftsys.Dashscene.FrameLease");
    var frameType = refusesLease.Assembly.GetType("Driftsys.Dashscene.DsFrame");
    refusesLease.Runtime.GetField("_lease", BindingFlags.NonPublic | BindingFlags.Instance)
        .SetValue(
            runtime,
            Activator.CreateInstance(
                leaseType,
                BindingFlags.NonPublic | BindingFlags.Instance,
                null,
                new[] { runtime, Activator.CreateInstance(frameType) },
                null));

    ((IDisposable)runtime).Dispose();

    var status = refusesLease.Runtime.GetProperty("LastDisposeStatus").GetValue(runtime);
    var detail = (string)refusesLease.Runtime.GetProperty("LastDisposeDetail").GetValue(runtime);
    Expect(
        status.ToString() == "Panic",
        $"the release's own status must survive the free that followed it: {status}");
    Expect(
        detail.Contains("ds_last_error_message"),
        $"the absorbed refusal must reach the detail from the non-free path: '{detail}'");

    var handle = refusesLease.Runtime
        .GetField("_handle", BindingFlags.NonPublic | BindingFlags.Instance)
        .GetValue(runtime);
    Expect(
        (ulong)handle == 0,
        "the free succeeded, so the handle must be cleared — which is what makes this state "
        + "'freed, and the status says otherwise' rather than 'not freed'");
});

Check("the ranged loader over a whole file equals the path loader, and so does WholeFile", () =>
{
    // **Three loads, because two of them would have been the same call.**
    // `DocumentRange.WholeFile` routes to `LoadDocumentMapped(string, uint)` by
    // design — the C ABI has no sentinel length — so comparing those two
    // exercises one native entry point twice and can only fail by throwing.
    // An earlier form of this check did exactly that.
    //
    // The pair with teeth is the **ranged** loader over the whole file against
    // the path loader: two distinct C symbols, the same bytes, so a defect in
    // the offset or length arithmetic at 0 shows up here. `WholeFile` is then
    // compared as a third, which is what pins the routing: sent through the
    // ranged call with a length of 0 it would throw `Map`, and sent to the
    // owning loader its `ImagePayload` would be the payloads rather than the
    // file.
    var fileLength = (ulong)new FileInfo(fixture).Length;
    var viaPath = SliceCounts(r => r.LoadDocumentMapped(fixture, 0));
    var viaRange = SliceCounts(
        r => r.LoadDocumentMapped(DocumentRange.Window(fixture, 0, fileLength), 0));
    var viaWholeFile = SliceCounts(
        r => r.LoadDocumentMapped(DocumentRange.WholeFile(fixture), 0));

    // **By name, never by position.** `SliceCounts` is keyed on the field name
    // because `Type.GetFields`'s order is not guaranteed: a positional guard
    // could land on `GlyphRuns` — empty for this fixture — and redden the gate
    // over loaders that agree exactly.
    Expect(
        viaPath["Rects"] > 0,
        "the path loader committed no rects, so there is nothing to compare");

    bool Same(Dictionary<string, long> a, Dictionary<string, long> b) =>
        a.Count == b.Count && a.All(e => b.TryGetValue(e.Key, out var n) && n == e.Value);

    Expect(
        Same(viaPath, viaRange),
        "the ranged loader over the whole file produced a different frame from the path "
        + $"loader: [{Describe(viaPath)}] against [{Describe(viaRange)}]");
    Expect(
        Same(viaPath, viaWholeFile),
        "a whole-file DocumentRange produced a different frame from the path loader: "
        + $"[{Describe(viaPath)}] against [{Describe(viaWholeFile)}]");
});

Check("a retired handle is BadHandle", () =>
{
    // Freeing retires the value and no later runtime is ever given it again,
    // so a call on it afterwards is reportable rather than undefined. Reached
    // through the raw declaration on purpose: the wrapper zeroes its handle on
    // Dispose, which is the behaviour that makes this unreachable in ordinary
    // use.
    var runtime = new DashsceneRuntime();
    var handle = HandleOf(runtime);
    runtime.Dispose();

    var status = InvokeRaw("ds_runtime_tick", handle, 0.016f);
    Expect(status == DsStatus.BadHandle, $"status was {status}");
});

// ------------------------------------------------------ the frame data plane

Check("a real document loads, and its frame's strides all match (R-E17)", () =>
{
    using var runtime = new DashsceneRuntime();
    runtime.LoadDocument(File.ReadAllBytes(fixture));

    // Acquiring validates every stride and throws on a mismatch, so reaching
    // the body at all is the assertion. The counts below are what makes it
    // non-vacuous.
    using var lease = runtime.AcquireFrame();

    Expect(lease.Frame.Rects.CountAsLong > 0, "the fixture committed no rects");

    var frameForNames = lease.Frame;
    var populated = 0;
    foreach (var slice in AllSlices(lease.Frame))
    {
        Expect(slice.StrideAsLong > 0, "an array reported a stride of 0");
        // ptr is null exactly when count is 0.
        Expect(
            (slice.Ptr == IntPtr.Zero) == (slice.CountAsLong == 0),
            "an array's pointer and count disagree about emptiness");
        if (slice.CountAsLong > 0)
        {
            populated++;
        }
    }

    // **Named, not counted.** A count lets one array empty and another fill
    // and still read green. This is what `v03-paint.dsb` actually carries; if
    // the fixture changes deliberately, move the list with it.
    var expectedPopulated = new SortedSet<string>(StringComparer.Ordinal)
    {
        "Rects", "PaintEntries", "Strokes", "Solids", "Gradients", "GradientStops",
        "ImageFills", "ClipRegions", "ClipBoxes", "ImageEntries", "ImagePayload",
        "Pieces",
    };
    var actualPopulated = new SortedSet<string>(
        typeof(DsFrame).GetFields(BindingFlags.Public | BindingFlags.Instance)
            .Where(f => f.FieldType == typeof(DsSlice))
            .Where(f => ((DsSlice)f.GetValue(frameForNames)!).CountAsLong > 0)
            .Select(f => f.Name),
        StringComparer.Ordinal);
    Expect(
        actualPopulated.SetEquals(expectedPopulated),
        $"populated arrays were [{string.Join(", ", actualPopulated)}]");
});

Check("a MUTATED row size makes the host refuse EVERY array (R-E17)", () =>
{
    // R-E17 says "each `DsSlice::stride`". Mutating one entry proves the
    // mechanism and not the coverage: bounding ValidateStrides' loop to a
    // single index leaves that form green, which was measured.
    //
    // **Names are literal, not read back out of the mutated table.** Reading
    // the expected name from the table under test makes the assertion a
    // derived property, and a permutation of two same-sized rows then passes.
    var expectedOrder = new[]
    {
        "rects", "groups", "dirty", "paint_entries", "extra_fills", "strokes",
        "shapes", "solids", "gradients", "gradient_stops", "image_fills",
        "shadows", "blurs", "clip_regions", "clip_boxes", "image_entries",
        "image_payload", "glyph_runs", "glyph_quads", "pieces",
    };

    var field = typeof(FrameLease).GetField("RowSizes", BindingFlags.NonPublic | BindingFlags.Static)
        ?? throw new Exception("FrameLease.RowSizes is gone; this check mutates it directly");
    var rows = ((string Name, int Size)[])field.GetValue(null)!;

    Expect(
        rows.Select(r => r.Name).SequenceEqual(expectedOrder),
        $"RowSizes names or order changed: [{string.Join(", ", rows.Select(r => r.Name))}]");

    var bytes = File.ReadAllBytes(fixture);
    for (var i = 0; i < rows.Length; i++)
    {
        var original = rows[i];
        rows[i] = (original.Name, original.Size + 4);
        try
        {
            using var runtime = new DashsceneRuntime();
            runtime.LoadDocument(bytes);
            try
            {
                runtime.AcquireFrame();
                throw new Exception($"a mismatched stride on {expectedOrder[i]} was accepted");
            }
            catch (DashsceneStrideMismatchException e)
            {
                Expect(e.Array == expectedOrder[i], $"blamed {e.Array}, not {expectedOrder[i]}");
                Expect(e.Actual == original.Size, $"{e.Array}: Actual {e.Actual} != {original.Size}");
            }

            // The lease must have been released before the throw, or a mismatch
            // would refuse every later tick for the life of the runtime. A
            // successful tick is what proves it; the managed-side flag cannot,
            // because it is assigned only on the path that did not throw.
            rows[i] = original;
            runtime.Tick(0.016f);
        }
        finally
        {
            rows[i] = original;
        }
    }
});

Check("the pieces slice names its rects and lies inside them, and the band reaches it (story #1450)", () =>
{
    // **Not "every drawn rect has at least one piece".** A rect a later opaque
    // core covers entirely has none, by design, so that claim is false on a
    // correct library. What holds for every piece is below: it names a rect
    // this frame has, it has area when its rect has area, it lies inside that
    // rect's box, and the pieces arrive in rect order.
    using var runtime = new DashsceneRuntime();
    runtime.LoadDocument(File.ReadAllBytes(fixture));

    Piece[] PiecesOf(DsFrame frame)
    {
        Expect(
            frame.Pieces.StrideAsLong == Marshal.SizeOf<Piece>(),
            $"the pieces stride is {frame.Pieces.StrideAsLong}, this package's row is "
            + $"{Marshal.SizeOf<Piece>()}");
        var count = (int)frame.Pieces.CountAsLong;
        var rects = (int)frame.Rects.CountAsLong;
        var copy = new Piece[count];
        unsafe
        {
            var pieces = (Piece*)frame.Pieces.Ptr;
            var boxes = (RectEntry*)frame.Rects.Ptr;
            for (var i = 0; i < count; i++)
            {
                var p = pieces[i];
                copy[i] = p;
                Expect(p.Rect < rects, $"piece {i} names rect {p.Rect} of {rects}");
                var box = boxes[p.Rect];
                // A cut piece always has area, because the pass emits only
                // strips of positive width and height. A rect with no area is
                // never cut, and its one piece is its own zero-area box.
                Expect(
                    !(box.W > 0 && box.H > 0) || (p.Right > p.Left && p.Bottom > p.Top),
                    $"piece {i} has no area: ({p.Left}, {p.Top}) to ({p.Right}, {p.Bottom})");
                // **Exact, with no tolerance.** Every piece edge is a copy of
                // the box's edge or of a core interior's, never recomputed, and the
                // box's right and bottom edges are `X + W` and `Y + H` rounded
                // to `float` — the locals below force that rounding. A piece
                // edge one unit in the last place outside the box fails here.
                float right = box.X + box.W;
                float bottom = box.Y + box.H;
                Expect(
                    p.Left >= box.X && p.Top >= box.Y && p.Right <= right && p.Bottom <= bottom,
                    $"piece {i} ({p.Left}, {p.Top}, {p.Right}, {p.Bottom}) lies outside rect "
                    + $"{p.Rect}'s box ({box.X}, {box.Y}, {right}, {bottom})");
                Expect(
                    i == 0 || pieces[i - 1].Rect <= p.Rect,
                    $"piece {i} names rect {p.Rect} after a piece of rect {pieces[i - 1].Rect}");
            }
        }
        return copy;
    }

    // **Settled first**, as the Rust twin's `settled_paint` does: each frame
    // is drawn and the runtime ticked until a tick commits nothing, so the
    // tick after the band change below commits for the band alone and the
    // exact dirty-set check cannot read a first tick's own changes.
    var settled = false;
    for (var t = 0; t < 8 && !settled; t++)
    {
        using (var lease = runtime.AcquireFrame())
        {
            lease.MarkDrawn();
        }
        settled = !runtime.Tick(0.016f);
    }
    Expect(settled, "the fixture did not settle within eight ticks");

    Piece[] before;
    using (var lease = runtime.AcquireFrame())
    {
        before = PiecesOf(lease.Frame);
        Expect(before.Length > 0, "the fixture committed no piece");
        lease.MarkDrawn();
    }

    // The band, through the managed wrapper a host calls. 6.0 moves a cut on
    // this fixture, which the inequality below checks rather than assumes, and
    // the tick commits for it although nothing else in the scene moved.
    runtime.SetAaBand(6.0f);
    Expect(
        runtime.Tick(0.016f),
        "the tick after a band change on a settled scene committed nothing, so the band "
        + "cannot reach the pieces");

    using (var lease = runtime.AcquireFrame())
    {
        var after = PiecesOf(lease.Frame);
        Expect(
            !after.SequenceEqual(before),
            "a 6-unit band left every piece where the default band put it");
        // Nothing but the band changed, so the dirty set is exactly the rects
        // whose pieces differ, derived here rect by rect from the two cuts.
        var rectCount = (int)lease.Frame.Rects.CountAsLong;
        var expected = Enumerable.Range(0, rectCount)
            .Where(r => !before.Where(p => p.Rect == r).SequenceEqual(after.Where(p => p.Rect == r)))
            .Select(r => (uint)r)
            .ToArray();
        var dirty = FrameRows.Of<uint>(lease.Frame.Dirty).ToArray();
        Expect(
            expected.Length > 0 && dirty.SequenceEqual(expected),
            $"the band moved the pieces of rects [{string.Join(", ", expected)}] and the commit "
            + $"dirtied [{string.Join(", ", dirty)}]; a host repacks exactly the dirty rects");
    }

    Expect(
        InvokeRaw("ds_runtime_set_aa_band", 0UL, 1.0f) == DsStatus.NullArgument,
        "handle 0 is refused like every other call's");
});

Check("a second acquire is refused with FrameLeased", () =>
{
    using var runtime = new DashsceneRuntime();
    runtime.LoadDocument(File.ReadAllBytes(fixture));
    using var lease = runtime.AcquireFrame();

    var status = InvokeRaw("ds_runtime_acquire_frame", HandleOf(runtime));
    Expect(status == DsStatus.FrameLeased, $"status was {status}");
    Expect(runtime.HasOutstandingLease, "the runtime forgot its outstanding lease");

    // **The header's "DS_FRAME_LEASED leaves *out exactly as you passed it in"
    // guarantee is NOT covered here**, and an assertion on `lease.Frame` would
    // not cover it either: `DsFrame` is a struct, `FrameLease.Frame` returns a
    // copy, and `InvokeRaw` hands the library a freshly boxed frame — so no
    // library behaviour can reach the lease's own. The Rust suite pins it, in
    // `a_second_acquire_is_refused_without_touching_the_live_frame`.
});

Check("a tick under an outstanding lease is FrameLeased", () =>
{
    using var runtime = new DashsceneRuntime();
    runtime.LoadDocument(File.ReadAllBytes(fixture));
    using var lease = runtime.AcquireFrame();

    var status = InvokeRaw("ds_runtime_tick", HandleOf(runtime), 0.016f);
    Expect(status == DsStatus.FrameLeased, $"status was {status}");
});

Check("releasing ends the lease, and ticking works again", () =>
{
    using var runtime = new DashsceneRuntime();
    runtime.LoadDocument(File.ReadAllBytes(fixture));

    var lease = runtime.AcquireFrame();
    lease.MarkDrawn();
    lease.Dispose();

    Expect(!runtime.HasOutstandingLease, "the lease outlived its Dispose");
    runtime.Tick(0.016f);
});

Check("disposing a runtime with a lease outstanding still frees it", () =>
{
    // ds_runtime_free is itself refused while a lease is held, so a teardown
    // that did not release first would fail on a path nobody tests.
    var runtime = new DashsceneRuntime();
    runtime.LoadDocument(File.ReadAllBytes(fixture));
    runtime.AcquireFrame();

    // **The runtime's OWN handle, captured before the dispose.** Ticking a
    // literal 0 asserts the library's null-handle path instead, which answers
    // NullArgument whatever Dispose did — so removing the lease release from
    // Dispose left the runtime unfreed and that form still reported green.
    var handle = HandleOf(runtime);
    runtime.Dispose();

    var status = InvokeRaw("ds_runtime_tick", handle, 0.016f);
    Expect(status == DsStatus.BadHandle, $"the retired handle gave {status}");
});

// ------------------------------------------------------------------ commit pacing

Check("a released lease refuses to hand out its frame", () =>
{
    // Needs no failure injection at all — three lines against the shipped path.
    // It was listed beside two genuinely unprovokable behaviours as "pinned by
    // nothing", under a rationale that did not apply to it.
    using var runtime = new DashsceneRuntime();
    runtime.LoadDocument(File.ReadAllBytes(fixture));

    var lease = runtime.AcquireFrame();
    lease.Dispose();

    try
    {
        _ = lease.Frame;
        throw new Exception("a released lease handed out its frame");
    }
    catch (ObjectDisposedException)
    {
    }

    try
    {
        lease.MarkDrawn();
        throw new Exception("a released lease accepted MarkDrawn");
    }
    catch (ObjectDisposedException)
    {
    }
});

Check("a reduced commit rate averages the rate that was asked for", () =>
{
    // The cadence claim in CommitPacer's own remarks and in issue #851: at
    // 60 Hz a 16 Hz commit lands on 4, 4, 4, 3 frames alternating. Resetting
    // the accumulator instead of subtracting the period gives a constant
    // 4-frame interval — 15 Hz, and never the 4,4,4,3 pattern — which is what
    // this pins. Nothing else in the tree compiles this arithmetic.
    var intervals = Cadence(60, 16, 60);
    Expect(
        intervals.Take(4).SequenceEqual(new[] { 4, 4, 4, 3 }),
        $"the first four intervals were [{string.Join(", ", intervals.Take(4))}], not [4, 4, 4, 3]");

    // 25 Hz on a 60 Hz display. Asserted as a SEQUENCE — a mean alone is
    // satisfied by any arrangement with that average, including the flat
    // 3,3,3,... that resetting the accumulator produces (which is 20 Hz).
    //
    // **Measured, not predicted.** 60/25 is 2.4, so the cadence is not a clean
    // 3/2 alternation; assuming one here failed, which is why it is written
    // down from a run rather than reasoned out.
    var quarter = Cadence(60, 25, 60);
    Expect(
        quarter.Take(6).SequenceEqual(new[] { 3, 2, 3, 2, 2, 3 }),
        $"25 Hz gave intervals [{string.Join(", ", quarter.Take(6))}]");

    // A divisor is unaffected either way, which is why the defect hid.
    Expect(Cadence(60, 20, 60).All(i => i == 3), "20 Hz on 60 Hz was not a flat 3-frame interval");
});

Check("a reduced commit rate conserves scene time", () =>
{
    // **The check the cadence assertions could not be.** Reporting the residual
    // rather than the wall time since the last commit leaves every cadence
    // property intact and advances the scene 10% fast at 16 Hz — measured, and
    // it shipped through a gate that only looked at intervals.
    foreach (var hz in new[] { 16, 20, 25, 60 })
    {
        var pacer = new CommitPacer(hz);
        var delta = 1f / 60f;
        const int frames = 600;
        var advanced = 0f;
        for (var i = 0; i < frames; i++)
        {
            if (pacer.ShouldCommit(delta, out var dt))
            {
                advanced += dt;
            }
        }

        var wall = frames * delta;
        // One period of tolerance: the run can end mid-cycle with time
        // accumulated and not yet reported. Nothing else is acceptable.
        Expect(
            Math.Abs(advanced - wall) <= 1f / hz + 1e-3f,
            $"{hz} Hz advanced the scene {advanced:F3}s over {wall:F3}s of frames");
    }
});

static List<int> Cadence(int refreshHz, int commitHz, int frames)
{
    var pacer = new CommitPacer(commitHz);
    var delta = 1f / refreshHz;
    var intervals = new List<int>();
    var since = 0;
    for (var i = 0; i < frames; i++)
    {
        since++;
        if (pacer.ShouldCommit(delta, out _))
        {
            intervals.Add(since);
            since = 0;
        }
    }

    return intervals;
}

Check("a commit rate of 0 commits every frame and reports the frame delta", () =>
{
    // The shipped sample's default: `commitHz` is an uninitialised
    // `[SerializeField] int`. Inverting this branch left every other check
    // green, so the configuration a customer gets first was pinned by nothing.
    var pacer = new CommitPacer(0);
    for (var i = 0; i < 3; i++)
    {
        Expect(pacer.ShouldCommit(0.016f, out var dt), "a rate of 0 skipped a frame");
        Expect(Math.Abs(dt - 0.016f) < 1e-6f, $"reported {dt}, not the frame delta");
    }
});

Check("the wrapper refuses a second acquire before the library has to", () =>
{
    // Every other double-acquire in this file goes through InvokeRaw, which
    // bypasses the managed guard — so deleting it left the gate green.
    using var runtime = new DashsceneRuntime();
    runtime.LoadDocument(File.ReadAllBytes(fixture));
    using var lease = runtime.AcquireFrame();

    try
    {
        runtime.AcquireFrame();
        throw new Exception("a second AcquireFrame was allowed");
    }
    catch (InvalidOperationException)
    {
    }
});

Check("NearestDivisor advises a rate that divides, or leaves it alone", () =>
{
    Expect(CommitPacer.NearestDivisor(60, 16) == 15, "60/16 should advise 15");
    Expect(CommitPacer.NearestDivisor(60, 25) == 20, "60/25 should advise 20");
    Expect(CommitPacer.NearestDivisor(60, 20) == 20, "a divisor must be left alone");
    Expect(CommitPacer.NearestDivisor(60, 90) == 90, "a rate above the display is not advised on");
    Expect(CommitPacer.NearestDivisor(0, 30) == 30, "an unknown refresh rate is not advised on");
});

// ------------------------------------------------------------------- settle loop

// **The third piece of host arithmetic kept where a gate can run it.** The
// decision `SettleLoop` makes is written once and followed by three sample
// loops, none of which any CI job compiles — so this is the only place it is
// executed. `unity/package-gate`'s `settle_path` pins that the three loops
// route through it; what it cannot do is run it, and a class that skipped the
// wrong frames would pass every scan in that file.

Check("the settle loop skips only when nothing advanced and nothing is pending", () =>
{
    var loop = new SettleLoop();

    // **A fresh loop draws its first frame whatever it is told**, because the
    // pending bit starts raised rather than being raised by the first
    // `NoteExtent`. Resting that on the extent sentinel would rest it on -1
    // never being an extent a host reports, which nothing promises.
    Expect(loop.Pending, "a fresh loop had nothing pending");
    loop.NoteExtent(100, 50);
    Expect(loop.ShouldDraw(false), "a fresh loop did not draw its first frame");
    Expect(!loop.Pending, "the first draw did not consume the pending bit");
    Expect(loop.FramesDrawn == 1 && loop.FramesSkipped == 0, "the counters did not record it");

    Expect(!loop.ShouldDraw(false), "a settled frame drew");
    Expect(loop.FramesSkipped == 1, $"the skip counter reads {loop.FramesSkipped}, not 1");

    Expect(loop.ShouldDraw(true), "an advanced frame skipped");
    Expect(loop.FramesDrawn == 2, $"the draw counter reads {loop.FramesDrawn}, not 2");

    // **A forced redraw is ONE draw, not a mode.** A pending bit left set
    // would draw every frame after a rebuilt surface, which is the whole cost
    // this class removes reintroduced by the reason it exists.
    loop.ForceRedraw();
    Expect(loop.ShouldDraw(false), "a forced redraw did not draw");
    Expect(!loop.ShouldDraw(false), "a forced redraw drew twice");

    // The same extent is not a change. A host reads two integers every frame,
    // so an extent that forced on every report would never settle at all.
    loop.NoteExtent(100, 50);
    Expect(!loop.ShouldDraw(false), "the same extent forced a draw");

    // **One dimension at a time, in both directions.** A transposition alone
    // moves both fields, so a comparison that read only the width would pass
    // it — and a window dragged by its side edge, or a device rotated into a
    // letterboxed mode, moves exactly one.
    loop.NoteExtent(101, 50);
    Expect(loop.ShouldDraw(false), "a changed width forced no draw");
    loop.NoteExtent(101, 51);
    Expect(loop.ShouldDraw(false), "a changed height forced no draw");
    loop.NoteExtent(101, 51);
    Expect(!loop.ShouldDraw(false), "the same extent forced a draw after both had moved");

    loop.NoteExtent(51, 101);
    Expect(loop.ShouldDraw(false), "a transposed extent forced no draw");
});

Check("an unchanged heap table is not uploaded again, and a changed one is", () =>
{
    // **`BrgPainter.Upload`'s skip, run rather than scanned.** It is the one
    // decision in this change whose wrong direction is silent: a table reported
    // as already uploaded is never sent again, so its rows freeze at whatever
    // the last real upload left and the picture is a commit behind for the life
    // of the painter. `Runtime/Engine/` is compiled by no CI job and the render
    // gate draws one static document, so nothing else can tell "skip when
    // unchanged" from "skip always".
    var staging = new float[8];
    var source = new float[] { 1f, 2f, 3f, 4f, 0f, 0f, 0f, 0f };

    Expect(
        !HeapUpload.AlreadyUploaded(staging, source, -1, 4),
        "a buffer that was just created reported its rows as already uploaded");

    Array.Copy(source, staging, 4);
    Expect(
        HeapUpload.AlreadyUploaded(staging, source, 4, 4),
        "the rows that were just uploaded reported as changed");

    source[3] = 9f;
    Expect(
        !HeapUpload.AlreadyUploaded(staging, source, 4, 4),
        "a changed float reported as already uploaded");

    // **The length, and not only the contents.** The staging array is longer
    // than what is live, and a table that grew into floats an earlier frame
    // left there compares equal over its new length while the rows past its old
    // one were never sent.
    Array.Copy(source, staging, 4);
    Expect(
        !HeapUpload.AlreadyUploaded(staging, source, 4, 8),
        "a table that grew reported as already uploaded");
    Expect(
        !HeapUpload.AlreadyUploaded(staging, source, 8, 4),
        "a table that shrank reported as already uploaded");

    // **Past the live floats is not compared.** What sits there is whatever an
    // earlier frame left, and no row index in this frame's instances reaches
    // it, so a difference there is not a reason to send the table again.
    staging[6] = 12345f;
    Expect(
        HeapUpload.AlreadyUploaded(staging, source, 4, 4),
        "a difference past the live floats forced an upload");

    // `SequenceEqual` compares through `IEquatable<float>`, so a NaN already in
    // the buffer is the NaN the source still carries.
    var nanStaging = new float[] { float.NaN };
    var nanSource = new float[] { float.NaN };
    Expect(
        HeapUpload.AlreadyUploaded(nanStaging, nanSource, 1, 1),
        "a NaN that was uploaded reported as changed");
    Expect(
        !HeapUpload.AlreadyUploaded(nanStaging, new float[] { 1f }, 1, 1),
        "a NaN replaced by a number reported as already uploaded");
});

Check("a fresh runtime's first tick advances, so a load needs no forced redraw", () =>
{
    // **The half of the settle decision that is the runtime's**, and the
    // reason `SettleLoop` carries no "document replaced" reason of its own:
    // `LiveScene::advanced` is true until the first `mark_shown`, so the tick
    // after a load reports the advance itself. A class that took a load as a
    // host-side reason would be a second copy of a rule the library already
    // states, and the two would drift.
    using var runtime = new DashsceneRuntime();
    runtime.LoadDocument(File.ReadAllBytes(fixture));
    Expect(runtime.Tick(0f), "the first tick after a load reported no advance");

    // And it stops advancing once the commit is marked shown, which is what
    // makes a skip reachable at all: a tick that always advanced would leave
    // `ShouldDraw` correct and every frame drawn.
    using (var lease = runtime.AcquireFrame())
    {
        lease.MarkDrawn();
    }

    Expect(!runtime.Tick(0f), "a marked, static document still reported an advance");
});

// ------------------------------------------------------- the kind set and the strip

// `dashpaint::gradient_strip::bake_row` and the `ramp` under it, rewritten in
// C# so the strip the library hands back is compared against the ramp rather
// than against itself.
//
// **A rewrite is the point, not a shortcut.** The claim story #1449 rests on is
// that one filtered sample equals the stop walk it replaced, and a check that
// compared the strip against a recorded blob would agree with a baker that had
// drifted from the shading. This evaluates the same piecewise-linear function
// from the stops the ABI hands back.
//
// The arithmetic is `float` throughout, as the Rust is `f32` throughout: a
// `double` intermediate rounds a channel differently at a texel where the
// product sits within half a code point of a boundary.
static byte Quantise(float v) => (byte)(Math.Clamp(v, 0.0f, 1.0f) * 255.0f + 0.5f);

static Color Ramp(GradientStop[] stops, float t)
{
    var first = stops[0];
    var last = stops[stops.Length - 1];
    if (t < first.Offset)
    {
        return first.Color;
    }

    if (t >= last.Offset)
    {
        return last.Color;
    }

    // The first stop past `t`. `t` is below the last stop's offset, so this
    // terminates, and `above - 1` is a stop whose offset is at or below `t` —
    // so the segment below has width and a repeated offset is never the
    // divisor.
    var above = 0;
    while (stops[above].Offset <= t)
    {
        above++;
    }

    var lo = stops[above - 1];
    var hi = stops[above];
    var u = (t - lo.Offset) / (hi.Offset - lo.Offset);
    return new Color
    {
        R = lo.Color.R + ((hi.Color.R - lo.Color.R) * u),
        G = lo.Color.G + ((hi.Color.G - lo.Color.G) * u),
        B = lo.Color.B + ((hi.Color.B - lo.Color.B) * u),
        A = lo.Color.A + ((hi.Color.A - lo.Color.A) * u),
    };
}

static byte[] BakeRow(GradientStop[] stops)
{
    var row = new byte[1024];
    if (stops.Length == 0)
    {
        return row;
    }

    for (var x = 0; x < 256; x++)
    {
        // A texel's CENTRE, not its left edge. That is what makes a filtered
        // read between two centres the linear interpolation the ramp already
        // is, and what puts the two end texels 1/512 in from t = 0 and t = 1.
        var colour = Ramp(stops, (x + 0.5f) / 256.0f);
        row[(x * 4) + 0] = Quantise(colour.R);
        row[(x * 4) + 1] = Quantise(colour.G);
        row[(x * 4) + 2] = Quantise(colour.B);
        row[(x * 4) + 3] = Quantise(colour.A);
    }

    return row;
}

// **Story #1449's two calls, and the mapping the Unity painter turns one of
// them into.** `KindSetKeywords` sits in `Runtime/` rather than beside
// `BrgPainter.ApplyKindSet` in `Runtime/Engine/` for exactly the reason
// `HeapUpload` and `CommitPacer` do: this project compiles `Runtime/**` and
// excludes `Runtime/Engine/**`, so a mapping written there could be read as
// text by `unity/package-gate` and executed by nothing without a Unity editor.

Check("the kind set is the document's, and a lease does not change it", () =>
{
    using var runtime = new DashsceneRuntime();
    runtime.LoadDocument(File.ReadAllBytes(fixture));

    var bits = runtime.KindSet();

    // **Masked, and the mask is what the header asks a caller to apply.** Bits
    // above the two named are reserved and read as zero today, so an equality
    // against a literal would turn false the first time the library sets a
    // third.
    Expect(
        (bits & ~KindSetKeywords.Known) == 0u,
        $"the kind set reports {bits:x}, which sets a bit above the two this build knows");

    // **The census, checked against the tables it is a census OF.** Every
    // assertion below holds trivially for a call that always answered 0 — a
    // subset of the mask, equal to itself under a lease, equal to itself on a
    // second runtime — so the value is derived here from the frame's own clip
    // and stroke tables, which reach this host through a different call.
    // Derived rather than compared against a literal: a re-recorded fixture
    // moves the answer and must not silently pass.
    uint expectedBits;
    using (var lease = runtime.AcquireFrame())
    {
        expectedBits = (lease.Frame.ClipBoxes.CountAsLong > 0 ? 1u : 0u)
            | (lease.Frame.Strokes.CountAsLong > 0 ? 2u : 0u);

        // The set describes the front scene, which a lease only makes more
        // stable.
        Expect(
            runtime.KindSet() == bits,
            "a lease changed the kind set the same document reports");
        lease.MarkDrawn();
    }

    Expect(
        bits == expectedBits,
        $"the kind set reports {bits} and this document's tables hold "
        + $"{(expectedBits & 1u) != 0u} clip box(es) and {(expectedBits & 2u) != 0u} "
        + "stroke(s). A painter toggles a shader keyword from this word, so a bit that "
        + "does not follow the tables compiles an arm out of a document that reaches it.");

    // **And the fixture must reach at least one arm**, or every comparison
    // above holds over a document that specialises nothing and a call that
    // always answered 0 would pass them all.
    Expect(
        bits != 0u,
        $"{fixture} neither clips nor strokes, so this check cannot tell a kind set from "
        + "a call that always answers 0");

    // And it is the tables' own census: this fixture's paint entries are what
    // decides each bit, so the answer is derived here rather than asserted
    // against a literal that a re-recorded fixture would silently falsify.
    using var second = new DashsceneRuntime();
    second.LoadDocumentMapped(fixture, 0u);
    Expect(
        second.KindSet() == bits,
        "two runtimes over the same document reported different kind sets");
});

Check("the gradient strip is one baked row per gradient, and row 0 is the ramp", () =>
{
    using var runtime = new DashsceneRuntime();
    runtime.LoadDocument(File.ReadAllBytes(fixture));

    using var lease = runtime.AcquireFrame();
    var strip = runtime.GradientStrip();
    var gradients = lease.Frame.Gradients.CountAsLong;

    // **The stride, before any byte is read.** This slice does not travel in
    // `DsFrame`, so `FrameLease.ValidateStrides` does not cover it — R-E17's
    // rule reaches it here instead.
    Expect(
        strip.Rows.StrideAsLong == 1024,
        $"the strip reports a stride of {strip.Rows.StrideAsLong}, not the 1024 bytes "
        + "a 256-texel RGBA8 row is");
    Expect(
        strip.Rows.CountAsLong == gradients,
        $"the strip holds {strip.Rows.CountAsLong} rows and the paint table holds "
        + $"{gradients} gradients. A painter samples row i for gradient i, so a shorter "
        + "strip reads past it and a longer one moves every v coordinate.");

    // **This fixture must actually carry a gradient**, or every comparison
    // below holds over an empty set — the shape `unity/ffi-check`'s own
    // `RefuseAnEmptyCompileSet` closes for its compile set.
    Expect(gradients > 0, $"{fixture} carries no gradient, so the bytes below are not compared");

    var stopRows = FrameRows.Of<GradientStop>(lease.Frame.GradientStops);
    var gradientRows = FrameRows.Of<Gradient>(lease.Frame.Gradients);

    // `dashpaint::gradient_strip::bake_row`, re-derived here from the stops the
    // ABI hands back. **Re-derived rather than compared against a recorded
    // blob**: the strip is what makes a gradient pixel one sample instead of a
    // stop walk, and the property that matters is that it IS the ramp — a
    // recorded blob would agree with a baker that had drifted from the shading.
    //
    // **Every row, not row 0.** A painter samples row i for gradient i, so a
    // baker that wrote gradient 0's ramp into every row, or shifted the index
    // by one past the first, leaves row 0 correct and every gradient after the
    // first drawing another one's colours.
    var wrongRow = -1;
    var wrongByte = -1;
    byte wrongHas = 0;
    byte wrongWants = 0;
    for (var row = 0; row < gradientRows.Length && wrongRow < 0; row++)
    {
        var range = gradientRows[row].Stops;
        var stops = new GradientStop[range.Count];
        for (var i = 0; i < stops.Length; i++)
        {
            stops[i] = stopRows[(int)range.Offset + i];
        }

        var expected = BakeRow(stops);
        var actual = new byte[1024];
        Marshal.Copy(strip.Rows.Ptr + (row * 1024), actual, 0, 1024);
        for (var i = 0; i < 1024; i++)
        {
            if (expected[i] != actual[i])
            {
                wrongRow = row;
                wrongByte = i;
                wrongHas = actual[i];
                wrongWants = expected[i];
                break;
            }
        }
    }

    Expect(
        wrongRow < 0,
        wrongRow < 0
            ? $"all {gradientRows.Length} row(s) are the ramp"
            : $"row {wrongRow} differs from the ramp at byte {wrongByte}: the strip has "
              + $"{wrongHas}, the ramp {wrongWants} (texel {wrongByte / 4}, channel "
              + $"{wrongByte % 4})");

    // The generation is what a host reads to decide whether to copy again, and
    // a static document must not move it.
    var generation = strip.Generation;
    lease.MarkDrawn();
    lease.Dispose();
    runtime.Tick(0.016f);
    Expect(
        runtime.GradientStrip().Generation == generation,
        "a tick over a static document moved the strip's generation, so a painter "
        + "copies a kibibyte per row on every frame");
});

Check("the strip is copied again when the bake moves, and not otherwise", () =>
{
    // **The skip's two directions cost different things.** Copying when nothing
    // moved is a kibibyte per row on every frame, which is what the generation
    // exists to avoid; NOT copying when something did freezes the document's
    // gradients for the life of the painter, with a correct-looking first frame
    // and no diagnostic. `BrgPainter.UploadStrip` is `Runtime/Engine/`, which
    // this project excludes, so the decision itself lives in `Runtime/` and is
    // executed here — `HeapUpload.AlreadyUploaded`'s arrangement, for the same
    // reason.
    Expect(
        !GradientStripUpload.AlreadyUploaded(false, false, 1ul, 1ul),
        "a texture nothing has been copied into was reported as already holding the rows");
    Expect(
        GradientStripUpload.AlreadyUploaded(true, false, 7ul, 7ul),
        "an unchanged bake was copied again");
    Expect(
        !GradientStripUpload.AlreadyUploaded(true, false, 8ul, 7ul),
        "a bake that moved was not copied, so the painter draws the previous commit's colours");

    // **A replacement is not redundant with the generation**: the count starts
    // again per document, so the new document's 1 can follow the old one's 1
    // while naming different colours.
    Expect(
        !GradientStripUpload.AlreadyUploaded(true, true, 1ul, 1ul),
        "a replaced document reusing the previous one's generation was not copied again");

    // And the comparison is equality rather than an ordering, which is what
    // makes the line above work: a host asking whether the generation had GROWN
    // would never copy after a replacement reset it.
    Expect(
        !GradientStripUpload.AlreadyUploaded(true, false, 1ul, 9ul),
        "a generation lower than the last one was treated as already uploaded");
});

Check("KeywordsFor maps each bit to its own keyword, in bit order", () =>
{
    Expect(KindSetKeywords.KeywordsFor(0u).Length == 0, "an unspecialised document names a keyword");
    Expect(
        KindSetKeywords.KeywordsFor(1u).SequenceEqual(new[] { KindSetKeywords.Clips }),
        "bit 0 alone does not name DS_HAS_CLIPS alone");
    Expect(
        KindSetKeywords.KeywordsFor(2u).SequenceEqual(new[] { KindSetKeywords.Strokes }),
        "bit 1 alone does not name DS_HAS_STROKES alone");
    Expect(
        KindSetKeywords.KeywordsFor(3u)
            .SequenceEqual(new[] { KindSetKeywords.Clips, KindSetKeywords.Strokes }),
        "both bits do not name both keywords in bit order");

    // **The literals, not only the shape.** The names are the contract with
    // `Runtime/Shaders/DashsceneInstance.hlsl`, and a keyword the shading does
    // not guard selects nothing and reports nothing;
    // `unity/package-gate`'s `kind_set_keywords.rs` is what holds these two
    // spellings against the arms there.
    Expect(KindSetKeywords.Clips == "DS_HAS_CLIPS", "DS_HAS_CLIPS was renamed");
    Expect(KindSetKeywords.Strokes == "DS_HAS_STROKES", "DS_HAS_STROKES was renamed");
    Expect(KindSetKeywords.OneClipBox == "DS_ONE_CLIP_BOX", "OneClipBox is not DS_ONE_CLIP_BOX");
    Expect(KindSetKeywords.OnlySolid == "DS_ONLY_SOLID", "OnlySolid is not DS_ONLY_SOLID");
    Expect(KindSetKeywords.OnlySquare == "DS_ONLY_SQUARE", "OnlySquare is not DS_ONLY_SQUARE");
    Expect(KindSetKeywords.OnlyLinear == "DS_ONLY_LINEAR", "OnlyLinear is not DS_ONLY_LINEAR");
    Expect(KindSetKeywords.OnlyRadial == "DS_ONLY_RADIAL", "OnlyRadial is not DS_ONLY_RADIAL");
    Expect(KindSetKeywords.OnlyAngular == "DS_ONLY_ANGULAR", "OnlyAngular is not DS_ONLY_ANGULAR");
    Expect(KindSetKeywords.OnlyDiamond == "DS_ONLY_DIAMOND", "OnlyDiamond is not DS_ONLY_DIAMOND");
    Expect(KindSetKeywords.OnlyStroke == "DS_ONLY_STROKE", "OnlyStroke is not DS_ONLY_STROKE");

    // The keyword that selects each program. An exchanged pair draws one kind
    // of paint with the program of another.
    Expect(KindSetKeywords.ProgramKeyword(OrderedProgram.General) == null, "the general program has a keyword");
    Expect(KindSetKeywords.ProgramKeyword(OrderedProgram.Solid) == KindSetKeywords.OnlySolid,
        "the solid program is not selected by OnlySolid");
    Expect(KindSetKeywords.ProgramKeyword(OrderedProgram.Square) == KindSetKeywords.OnlySquare,
        "the square program is not selected by OnlySquare");
    Expect(KindSetKeywords.ProgramKeyword(OrderedProgram.Linear) == KindSetKeywords.OnlyLinear,
        "the linear program is not selected by OnlyLinear");
    Expect(KindSetKeywords.ProgramKeyword(OrderedProgram.Radial) == KindSetKeywords.OnlyRadial,
        "the radial program is not selected by OnlyRadial");
    Expect(KindSetKeywords.ProgramKeyword(OrderedProgram.Angular) == KindSetKeywords.OnlyAngular,
        "the angular program is not selected by OnlyAngular");
    Expect(KindSetKeywords.ProgramKeyword(OrderedProgram.Diamond) == KindSetKeywords.OnlyDiamond,
        "the diamond program is not selected by OnlyDiamond");
    Expect(KindSetKeywords.ProgramKeyword(OrderedProgram.Stroke) == KindSetKeywords.OnlyStroke,
        "the stroke program is not selected by OnlyStroke");

    // The keyword of each clip state.
    Expect(KindSetKeywords.ClipKeyword(OrderedClip.None) == null, "the state with no clip code has a keyword");
    Expect(KindSetKeywords.ClipKeyword(OrderedClip.OneBox) == KindSetKeywords.OneClipBox,
        "the one-box state is not selected by OneClipBox");
    Expect(KindSetKeywords.ClipKeyword(OrderedClip.Loop) == KindSetKeywords.Clips,
        "the loop is not selected by Clips");

    // On the ordered path the clip keyword follows the material's clip state and
    // never the document. A program for one kind never takes the stroke one:
    // `just unity-editor` does not compile that combination.
    foreach (var program in Enum.GetValues<OrderedProgram>())
    {
        foreach (var bits in new[] { 0u, 1u, 2u, 3u })
        {
            var strokes = program == OrderedProgram.General && (bits & 2u) != 0u
                ? new[] { KindSetKeywords.Strokes }
                : Array.Empty<string>();
            var none = KindSetKeywords.KeywordsFor(bits, DrawPath.Ordered, program, OrderedClip.None);
            var loop = KindSetKeywords.KeywordsFor(bits, DrawPath.Ordered, program, OrderedClip.Loop);
            var one = KindSetKeywords.KeywordsFor(bits, DrawPath.Ordered, program, OrderedClip.OneBox);
            Expect(one.SequenceEqual(strokes.Append(KindSetKeywords.OneClipBox)),
                $"{program} with the code for one clip box takes [{string.Join(", ", one)}] from {bits}");
            Expect(none.SequenceEqual(strokes),
                $"{program} without the clip loop takes [{string.Join(", ", none)}] from {bits}");
            Expect(loop.SequenceEqual(strokes.Prepend(KindSetKeywords.Clips)),
                $"{program} with the clip loop takes [{string.Join(", ", loop)}] from {bits}");
        }
    }

    // A lit painter's material takes both keywords from the document, whatever
    // clip state its index gives.
    foreach (var bits in new[] { 0u, 1u, 2u, 3u })
    {
        foreach (var clip in Enum.GetValues<OrderedClip>())
        {
            Expect(
                KindSetKeywords.KeywordsFor(bits, DrawPath.Brg, OrderedProgram.General, clip)
                    .SequenceEqual(KindSetKeywords.KeywordsFor(bits)),
                $"a lit material does not take the document's keywords for {bits}");
        }
    }

    // What the painter writes from the document on each material.
    Expect(KindSetKeywords.DocumentBits(DrawPath.Brg, OrderedProgram.General) == 3u,
        "the document does not set both keywords of a lit material");
    Expect(KindSetKeywords.DocumentBits(DrawPath.Ordered, OrderedProgram.General) == 2u,
        "the document sets more or less than the stroke keyword of a general overlay material");
    Expect(KindSetKeywords.DocumentBits(DrawPath.Ordered, OrderedProgram.Stroke) == 0u,
        "the document sets a keyword of a material for one kind");

    // The clip state the document's own bit names.
    Expect(KindSetKeywords.ClipStateOf(3u) == OrderedClip.Loop, "a document that clips does not name the loop");
    Expect(KindSetKeywords.ClipStateOf(0xFFFF_FFFEu) == OrderedClip.None,
        "a document that does not clip names the loop");

    // A reserved bit names nothing, which is the masking `dashscene.h` asks
    // for: a painter that let one through would enable a keyword no shader
    // declares.
    Expect(
        KindSetKeywords.KeywordsFor(0xFFFF_FFFCu).Length == 0,
        "a word of reserved bits named a keyword");
    Expect(
        KindSetKeywords.KeywordsFor(0xFFFF_FFFFu)
            .SequenceEqual(new[] { KindSetKeywords.Clips, KindSetKeywords.Strokes }),
        "a word with every bit set named more than the two this build knows");
});

// ------------------------------------------------------------------- thread cost

// **The other half of the same argument `CommitPacer` is here for.** The
// thread-cost line's arithmetic and its sampling sit in `Runtime/` rather than
// beside the recorders in `Runtime/Engine/` precisely so this project compiles
// and RUNS them. Two other callers execute them — the render gate and the
// showcase sample — and neither is compiled by any CI job, so this is the only
// place they are executed by a gate. The recorders themselves are Unity's and
// are checked by `just unity-render`, which constructs the instrument in a
// player and fails unless it arms.

Check("the thread-cost arithmetic is the frame-cost line's", () =>
{
    Expect(ThreadCostMath.Mean(new[] { 1.0, 2.0, 3.0 }) == 2.0, "mean");

    // **Filled in reverse, so the sort is part of what this asserts.** A
    // percentile that indexed the caller's array without sorting returns
    // element 18 of a descending run — 1.0 — and a version that sorted IN PLACE
    // would pass this while reordering an accumulator buffer that is still
    // being filled.
    var twenty = new double[20];
    for (var i = 0; i < 20; i++)
    {
        twenty[19 - i] = i;
    }

    Expect(
        ThreadCostMath.P95(twenty) == 18.0,
        "p95 is values[round(19 * 0.95)] = values[18] of the sorted copy");
    Expect(ThreadCostMath.P50(twenty) == 10.0, "p50 is values[round(19 * 0.5)] = values[10]");
    Expect(ThreadCostMath.Max(twenty) == 19.0, "max is values[19] of the sorted copy");
    Expect(
        twenty[0] == 19.0,
        "a percentile sorted the caller's array in place, so a partly filled "
        + "accumulator buffer would be reordered under the frames still to be written");

    // **31 samples, because that is where the two rounding modes disagree.**
    // (31 - 1) * 0.95 is 28.5. `MidpointRounding.AwayFromZero` — which
    // `DashsceneFrameCost.At` uses — gives 29; C#'s default banker's rounding
    // gives 28. Nothing else in this check would notice that difference, and it
    // is the one that would put the two lines of a run a frame apart.
    var thirtyOne = new double[31];
    for (var i = 0; i < 31; i++)
    {
        thirtyOne[i] = i;
    }

    Expect(
        ThreadCostMath.P95(thirtyOne) == 29.0,
        "(31 - 1) * 0.95 = 28.5 rounds away from zero, as DashsceneFrameCost.At does");

    Expect(ThreadCostMath.NsToMs(1_500_000) == 1.5, "ns to ms");
    Expect(ThreadCostMath.PerFrame(2400, 240) == 10, "bytes per frame");
    // **A pair that does NOT divide**, because an exactly divisible one is
    // satisfied by a rounding implementation too: 2399 / 240 is 9.99, which
    // truncates to 9 and rounds to 10.
    Expect(ThreadCostMath.PerFrame(2399, 240) == 9, "bytes per frame truncates, never rounds");
});

Check("the accumulator's window is 240 frames after 60 warmed up, and is not re-warmed", () =>
{
    // **The two constants, pinned as literals.** Every loop bound below is
    // written in terms of them, so a `WarmUp` of 0 — the warm-up deleted
    // outright — would satisfy every other assertion in this file while
    // `measure/android/frame-table.py` went on printing "after 60 warm-up
    // frames discarded" in the table it publishes.
    Expect(ThreadCostAccumulator.WarmUp == 60, "the warm-up is 60 frames");
    Expect(ThreadCostAccumulator.Sample == 240, "the window is 240 frames, as the frame-cost line is");

    var acc = new ThreadCostAccumulator();
    for (var f = 0; f < ThreadCostAccumulator.WarmUp + ThreadCostAccumulator.Sample - 1; f++)
    {
        Expect(
            acc.Push("a", 10, 20, 1_000_000, 500_000, 0, 24) == null,
            $"no sample before the window closes (frame {f})");
    }

    var sample = acc.Push("a", 10, 20, 1_000_000, 500_000, 0, 24);
    Expect(sample != null, "no sample after 60 warm-up and 240 collected frames");
    Expect(sample.Frames == 240, $"the sample covers {sample.Frames} frames, not 240");
    Expect(sample.Width == 10 && sample.Height == 20, "the sample carries the extent it was pushed with");
    Expect(sample.MainMean == 1.0, $"main mean {sample.MainMean} ms, not 1.0");
    Expect(sample.RenderMean == 0.5, $"render mean {sample.RenderMean} ms, not 0.5");
    Expect(
        sample.GcAllocBytesPerFrame == 24,
        $"gc {sample.GcAllocBytesPerFrame} B/frame, not 24 — the total is summed and divided once");

    // The extent is in the line and not only in the object: the sweep script
    // reads it back off every captured line and refuses a run whose sweeps
    // drifted across two geometries (issue #1236).
    Expect(
        sample.Line().Contains(" at 10x20 over 240 frames"),
        $"the line carries the extent the sweep script checks: {sample.Line()}");

    // **The second window closes 240 frames later, not 300.** The warm-up is
    // discarded at a key change and not after every report, and nothing else
    // here drives a second window — so re-applying it would go unnoticed.
    for (var f = 0; f < ThreadCostAccumulator.Sample - 1; f++)
    {
        Expect(
            acc.Push("a", 10, 20, 2_000_000, 500_000, 0, 0) == null,
            $"the second window closed early (frame {f})");
    }

    var second = acc.Push("a", 10, 20, 2_000_000, 500_000, 0, 0);
    Expect(second != null, "no second sample 240 frames after the first, so the warm-up was re-applied");
    Expect(second.MainMean == 2.0, $"the second window's mean is {second.MainMean}, not 2.0");
});

Check("a key change discards the partial window rather than carrying it", () =>
{
    // **The reset is `_n = 0` as well as `_skip = WarmUp`**, and only the
    // second is visible from a `== null`. A version that warmed up without
    // clearing the count closes the next window 100 frames early, carrying 100
    // frames of the PREVIOUS entry into it — which is the averaging across a
    // boundary this key exists to prevent.
    var acc = new ThreadCostAccumulator();
    for (var f = 0; f < ThreadCostAccumulator.WarmUp + 100; f++)
    {
        acc.Push("a", 10, 20, 1_000_000, 500_000, 0, 0);
    }

    // **Kept when it appears, not read off the last iteration.** The window
    // closes on one push out of the run and the pushes after it start the next
    // one, so assigning every result reports null for an off-by-one.
    ThreadCostSample sample = null;
    for (var f = 0; f < ThreadCostAccumulator.WarmUp + ThreadCostAccumulator.Sample; f++)
    {
        var closed = acc.Push("b", 10, 20, 4_000_000, 500_000, 0, 0);
        if (closed != null)
        {
            Expect(sample == null, $"a second window closed inside the first (frame {f})");
            sample = closed;
        }
    }

    Expect(sample != null, "the window under the new entry never closed");
    Expect(sample.Entry == "b", $"the sample is reported under {sample.Entry}, not b");
    Expect(
        sample.MainMean == 4.0,
        $"main mean {sample.MainMean} ms, not 4.0 — frames collected under the previous "
        + "entry were carried into this window");

    // **The extent is half the key, and it is the half issue #1236 is about.**
    // A key of the entry alone passes every assertion above: a rotation
    // changes the workload and not only the pixel count.
    var rotated = new ThreadCostAccumulator();
    for (var f = 0; f < ThreadCostAccumulator.WarmUp + 100; f++)
    {
        rotated.Push("a", 10, 20, 1_000_000, 500_000, 0, 0);
    }

    Expect(
        rotated.Push("a", 20, 40, 1_000_000, 500_000, 0, 0) == null,
        "a new extent under the same entry did not reset and warm up again");

    // One push above already crossed the key change and consumed a warm-up
    // frame, so this run is one short of a fresh window.
    ThreadCostSample after = null;
    for (var f = 0; f < ThreadCostAccumulator.WarmUp + ThreadCostAccumulator.Sample - 1; f++)
    {
        var closed = rotated.Push("a", 20, 40, 3_000_000, 500_000, 0, 0);
        if (closed != null)
        {
            Expect(after == null, $"a second window closed inside the first (frame {f})");
            after = closed;
        }
    }

    Expect(after != null, "the window at the new extent never closed");
    Expect(after.Width == 20 && after.Height == 40, "the sample carries the new extent");
    Expect(
        after.MainMean == 3.0,
        $"main mean {after.MainMean} ms, not 3.0 — frames drawn at the previous extent were "
        + "carried across the rotation");
});

Check("a steady frame allocates no managed bytes in the accumulator", () =>
{
    // **D3's zero-allocation rule is measured in `unity/render-gate`, and this
    // instrument is pushed from that gate's own `Update`** — so an instrument
    // that allocated would be measuring itself. `DashsceneFrameCost` composes
    // `entry + "@" + width + "x" + height` every frame, which is two
    // `int.ToString()` allocations and a concatenation; that is affordable in a
    // sample and not here.
    //
    // Measured with `GC.GetAllocatedBytesForCurrentThread`, which is the
    // counter D3 names. The window is driven past its warm-up first, so the
    // frames measured are steady ones and the sample object a closing window
    // allocates is outside the bracket.
    var acc = new ThreadCostAccumulator();
    for (var f = 0; f < ThreadCostAccumulator.WarmUp + 1; f++)
    {
        acc.Push("scene surfaces", 1080, 2340, 1_000_000, 500_000, 0, 0);
    }

    GC.Collect();
    var before = GC.GetAllocatedBytesForCurrentThread();
    for (var f = 0; f < 100; f++)
    {
        acc.Push("scene surfaces", 1080, 2340, 1_000_000, 500_000, 0, 0);
    }

    var allocated = GC.GetAllocatedBytesForCurrentThread() - before;
    Expect(
        allocated == 0,
        $"100 steady pushes allocated {allocated} managed bytes. The sampling key must be "
        + "compared field by field, never composed into a string per frame: the render gate "
        + "pushes this from its own Update, which is where D3's zero-allocation rule is "
        + "measured.");
});

Check("a counter this player cannot record is an em dash on the line, never a zero", () =>
{
    // **The hazard the whole nullable chain exists for.** A `ProfilerRecorder`
    // over a counter Unity has not registered is not an error: it reports
    // `LastValue` 0 for ever. `unity/render-gate` is such a player — measured
    // on 6000.3.23f1, macOS/Metal, 2026-09-05, it is `-batchmode` so it carries
    // no `Render Thread`, and it draws no Canvas so it carries no
    // `Canvas.SendWillRenderCanvases` — and a zero Canvas-rebuild term there
    // would read as a Canvas that rebuilds nothing, which is the finding D3's
    // instrument exists to be able to make.
    var acc = new ThreadCostAccumulator();
    ThreadCostSample sample = null;
    for (var f = 0; f < ThreadCostAccumulator.WarmUp + ThreadCostAccumulator.Sample; f++)
    {
        sample = acc.Push("a", 10, 20, 2_000_000, null, null, null);
    }

    Expect(sample != null, "no sample after 60 warm-up and 240 collected frames");
    Expect(sample.MainMean == 2.0, $"the recorded term is still reported: {sample.MainMean}");
    Expect(!sample.RenderMean.HasValue, "an unrecorded render term must not be a number");
    Expect(!sample.RenderP50.HasValue, "an unrecorded render p50 must not be a number");
    Expect(!sample.RenderP95.HasValue, "an unrecorded render p95 must not be a number");
    Expect(!sample.RenderMax.HasValue, "an unrecorded render max must not be a number");
    Expect(!sample.CanvasRebuildMean.HasValue, "an unrecorded canvas term must not be a number");
    Expect(
        !sample.GcAllocBytesPerFrame.HasValue,
        "an unrecorded allocation term must not be a number — a zero there answers D3's "
        + "allocation rule with a measurement nobody took");

    var line = sample.Line();
    Expect(
        line.Contains("render mean — p50 — p95 — max — ms, canvas — ms, gc — B/frame"),
        $"the line reports an em dash for every unrecorded term: {line}");
    Expect(!line.Contains("0.00"), $"no unrecorded term reached the line as a zero: {line}");

    // And one frame without a term disqualifies the window: a mean over a
    // sample that carried the counter for part of it describes neither part.
    var mixed = new ThreadCostAccumulator();
    for (var f = 0; f < ThreadCostAccumulator.WarmUp; f++)
    {
        mixed.Push("a", 10, 20, 1_000_000, 500_000, 0, 0);
    }

    ThreadCostSample partial = null;
    for (var f = 0; f < ThreadCostAccumulator.Sample; f++)
    {
        partial = mixed.Push("a", 10, 20, 1_000_000, f == 0 ? (long?)null : 500_000, 0, 0);
    }

    Expect(partial != null, "no sample after the window closed");
    Expect(
        !partial.RenderMean.HasValue,
        "one frame without the render term left a mean over a window that carried it for "
        + "239 of 240 frames");
});

// --------------------------------------------------------------------- gpu time

// `GpuTimeAccumulator` sits in `Runtime/` for the reason `ThreadCostMath` does:
// this project executes it, and no CI job compiles its callers.

Check("240 known GPU times close one window, and its line is the published text", () =>
{
    // Pushed in descending order, so the sort is part of what the percentiles
    // assert. The values are 15.0 down to 0.0625 in exact binary steps.
    var acc = new GpuTimeAccumulator();
    for (var f = 0; f < 239; f++)
    {
        Expect(
            acc.Push(0, "scene surfaces", 1080, 2340, (240 - f) / 16.0, true) == null,
            $"no sample before the window closes (frame {f})");
    }

    var sample = acc.Push(0, "scene surfaces", 1080, 2340, 1 / 16.0, true);
    Expect(sample != null, "the 240th push returned no sample");

    // A culture whose decimal separator is a comma, because the line is parsed
    // by a script and must not follow the device's locale.
    var comma = (System.Globalization.CultureInfo)
        System.Globalization.CultureInfo.InvariantCulture.Clone();
    comma.NumberFormat.NumberDecimalSeparator = ",";
    var previous = System.Globalization.CultureInfo.CurrentCulture;
    string line;
    try
    {
        System.Globalization.CultureInfo.CurrentCulture = comma;
        line = sample.Line();
    }
    finally
    {
        System.Globalization.CultureInfo.CurrentCulture = previous;
    }

    Expect(
        line == "scene surfaces at 1080x2340 over 240 frames — "
            + "gpu mean 7.53 p50 7.56 p95 14.25 max 15.00 ms, unread 0",
        $"the line is not the published text: {line}");
});

Check("239 GPU times leave the window open", () =>
{
    var acc = new GpuTimeAccumulator();
    for (var f = 0; f < 239; f++)
    {
        Expect(acc.Push(0, "a", 10, 20, 1.0, true) == null, $"a sample after {f + 1} pushes");
    }

    // The next push closes it, so the nulls above are an open window and not
    // an accumulator that never reports.
    Expect(acc.Push(0, "a", 10, 20, 1.0, true) != null, "the 240th push returned no sample");
});

Check("an unread GPU time is counted and excluded from the statistics", () =>
{
    // A full window at 9 ms comes first, so statistics taken over the whole
    // buffer rather than the frames read would include its values.
    var acc = new GpuTimeAccumulator();
    for (var f = 0; f < 240; f++)
    {
        acc.Push(0, "a", 10, 20, 9.0, true);
    }

    // Ten unread frames in the three forms: no timing, a zero and a negative.
    // The frames without a timing carry 99 ms, which must not be used.
    GpuTimeSample sample = null;
    for (var f = 0; f < 240; f++)
    {
        var closed = f < 4 ? acc.Push(0, "a", 10, 20, 99.0, false)
            : f < 7 ? acc.Push(0, "a", 10, 20, 0.0, true)
            : f < 10 ? acc.Push(0, "a", 10, 20, -1.0, true)
            : acc.Push(0, "a", 10, 20, 2.0, true);
        Expect((closed != null) == (f == 239), $"the window closed at the wrong push (frame {f})");
        sample = closed;
    }

    var line = sample.Line();
    Expect(line.Contains(" over 230 frames "), $"the frame count includes unread frames: {line}");
    Expect(line.EndsWith(", unread 10", StringComparison.Ordinal), $"not ten unread frames: {line}");
    Expect(
        line.Contains("gpu mean 2.00 p50 2.00 p95 2.00 max 2.00 ms"),
        $"a value that was not read in this window reached the statistics: {line}");
});

Check("a window with no GPU time read reports em dashes, never zeros", () =>
{
    var acc = new GpuTimeAccumulator();
    GpuTimeSample sample = null;
    for (var f = 0; f < 240; f++)
    {
        sample = acc.Push(0, "a", 10, 20, 0.0, false);
    }

    Expect(sample != null, "240 unread frames did not close the window");
    Expect(
        sample.Line()
            == "a at 10x20 over 0 frames — gpu mean — p50 — p95 — max — ms, unread 240",
        $"the line for an unread window: {sample.Line()}");
});

Check("Reset discards the open GPU-time window", () =>
{
    // The discarded frames include unread ones, because the window closes on
    // the sum of the two counts and both must return to zero. The entry and
    // extent stay the same, because `Push` discards the window itself when
    // either changes and would hide a `Reset` that did nothing.
    var acc = new GpuTimeAccumulator();
    for (var f = 0; f < 100; f++)
    {
        acc.Push(0, "a", 10, 20, 9.0, f % 2 == 0);
    }

    acc.Reset();
    for (var f = 0; f < 239; f++)
    {
        Expect(
            acc.Push(0, "a", 10, 20, 2.0, true) == null,
            $"the window after Reset closed early (frame {f})");
    }

    var sample = acc.Push(0, "a", 10, 20, 2.0, true);
    Expect(sample != null, "no sample 240 pushes after Reset");
    Expect(
        sample.Line()
            == "a at 10x20 over 240 frames — gpu mean 2.00 p50 2.00 p95 2.00 max 2.00 ms, unread 0",
        $"frames from before Reset reached the sample: {sample.Line()}");
});

Check("an extent change discards the open GPU-time window", () =>
{
    // Width and height change separately, so a key that lacks either one fails.
    ExpectGpuWindowRestarts(0, 30, 20);
    ExpectGpuWindowRestarts(0, 10, 40);
});

Check("an entry change discards the open GPU-time window, though both carry one label", () =>
{
    // The label stays "a": two entries of a manifest can carry one label.
    ExpectGpuWindowRestarts(1, 10, 20);
});

Check("a new label for the same entry leaves the GPU-time window open", () =>
{
    var acc = new GpuTimeAccumulator();
    for (var f = 0; f < 239; f++)
    {
        Expect(
            acc.Push(0, f < 100 ? "a" : "b", 10, 20, 2.0, true) == null,
            $"a sample at frame {f} of 239");
    }

    Expect(
        acc.Push(0, "b", 10, 20, 2.0, true) != null,
        "the 240th push of one entry returned no sample, so the label is part of the key");
});

// Expects a window to restart when the key changes from entry 0 at 10x20 to the
// given one, and when it changes back, so an increase and a decrease are both
// tested.
void ExpectGpuWindowRestarts(int entry, int width, int height)
{
    ExpectGpuWindowRestartsFrom(0, 10, 20, entry, width, height);
    ExpectGpuWindowRestartsFrom(entry, width, height, 0, 10, 20);
}

// Pushes 100 frames under the first key, half of them unread, then 240 frames
// under the second, and expects one sample that covers only the second run.
void ExpectGpuWindowRestartsFrom(
    int entry0, int width0, int height0, int entry, int width, int height)
{
    var acc = new GpuTimeAccumulator();
    for (var f = 0; f < 100; f++)
    {
        Expect(
            acc.Push(entry0, "a", width0, height0, 9.0, f % 2 == 0) == null,
            $"a sample at frame {f} of 100");
    }

    GpuTimeSample sample = null;
    for (var f = 0; f < 240; f++)
    {
        sample = acc.Push(entry, "a", width, height, 2.0, true);
        Expect(
            (sample != null) == (f == 239),
            $"entry {entry} at {width}x{height}: the window closed at the wrong push (frame {f})");
    }

    Expect(
        sample.Line() == $"a at {width}x{height} over 240 frames — "
            + "gpu mean 2.00 p50 2.00 p95 2.00 max 2.00 ms, unread 0",
        $"frames from before the change reached the sample: {sample.Line()}");
}

// ------------------------------------------------------------------- reflection helpers

static ulong HandleOf(DashsceneRuntime runtime)
{
    var field = typeof(DashsceneRuntime)
        .GetField("_handle", BindingFlags.NonPublic | BindingFlags.Instance)
        ?? throw new Exception("DashsceneRuntime._handle is gone; this gate reads it directly");
    return (ulong)(field.GetValue(runtime) ?? 0UL);
}

// Calls an entry point directly, past the managed wrapper that refuses it — a
// retired handle, a second acquire, a tick under a lease. Reflection rather
// than widening `Native` to public: these are failure modes a host must not be
// able to reach by ordinary means.
//
// **It binds the forwarder, not the import.** The imports are private to
// `Native.Imports` since issue #1308 and this cannot reach them; what it steps
// around is `DashsceneRuntime`, not the translation.
static DsStatus InvokeRaw(string entryPoint, params object[] args)
{
    var native = typeof(DashsceneRuntime).Assembly
        .GetType("Driftsys.Dashscene.Native")
        ?? throw new Exception("Driftsys.Dashscene.Native is gone");
    var method = native.GetMethod(entryPoint, BindingFlags.NonPublic | BindingFlags.Static)
        ?? throw new Exception($"Native.{entryPoint} is gone");

    // The out-parameters are filled by position; every one of these entry
    // points takes exactly one after the arguments given.
    var parameters = method.GetParameters();
    var full = new object[parameters.Length];
    Array.Copy(args, full, args.Length);
    for (var i = args.Length; i < parameters.Length; i++)
    {
        full[i] = Activator.CreateInstance(parameters[i].ParameterType.GetElementType()!);
    }

    return (DsStatus)(method.Invoke(null, full) ?? DsStatus.Panic);
}

/// Every slice's row count for one load, **keyed by field name**.
///
/// Keyed rather than positional because `Type.GetFields`'s order is not
/// guaranteed, and one load rather than two because a caller wanting both the
/// whole-frame comparison and a single array's count would otherwise map and
/// parse the document twice.
static Dictionary<string, long> SliceCounts(Action<DashsceneRuntime> load)
{
    using var runtime = new DashsceneRuntime();
    load(runtime);
    using var lease = runtime.AcquireFrame();
    var frame = lease.Frame;
    return typeof(DsFrame)
        .GetFields(BindingFlags.Public | BindingFlags.Instance)
        .Where(f => f.FieldType == typeof(DsSlice))
        .ToDictionary(f => f.Name, f => ((DsSlice)f.GetValue(frame)!).CountAsLong);
}

/// Two frames' counts, as a message a failure can be read from.
static string Describe(Dictionary<string, long> counts) =>
    string.Join(", ", counts.OrderBy(e => e.Key, StringComparer.Ordinal)
        .Select(e => $"{e.Key}={e.Value}"));

static IEnumerable<DsSlice> AllSlices(DsFrame frame)
{
    foreach (var field in typeof(DsFrame).GetFields(BindingFlags.Public | BindingFlags.Instance))
    {
        if (field.FieldType == typeof(DsSlice))
        {
            yield return (DsSlice)field.GetValue(frame)!;
        }
    }
}

// --------------------------------------------------------------------- report

Console.WriteLine();
// ------------------------------------------------- the painter's packing half

// **The half of the painter that decides the picture, executed.**
// `docs/decisions/r-e10-is-checked-in-two-halves.md` D5 puts `FramePacker` in
// `Runtime/` rather than `Runtime/Engine/` precisely so a check with no editor
// can run it — and until these checks, nothing did. The review of story #1122
// found that the entire kind/row resolution, the heap layout, the diagnostics
// and the growth path had zero behavioural coverage while a decision record
// cited their coverage as the reason for the split.
//
// These run against the same real frame every check above uses, so they assert
// over a committed document rather than over a synthetic one.

Check("the packer turns a real frame into instances (D5)", () =>
{
    using var runtime = new DashsceneRuntime();
    runtime.LoadDocument(File.ReadAllBytes(fixture));
    using var lease = runtime.AcquireFrame();

    var packer = new FramePacker();
    packer.Pack(lease.Frame, MaterialClass.UnlitOverlay);

    Expect(packer.InstanceCount > 0, "the packer emitted no instance for a fixture that has rects");

    // Every instance names a kind this painter declares. A `kind` outside the
    // three would branch to the shader's fall-through and shade a wrong
    // picture rather than fail.
    for (var i = 0; i < packer.InstanceCount; i++)
    {
        var kind = packer.Paint[i * 4];
        Expect(
            kind <= (uint)PaintKindTag.Text,
            $"instance {i} carries kind {kind}, which is not one of the four declared");
    }

    // The heap is sized as the layout says: solids are one `float4` each and
    // the gradient base is where they end.
    Expect(packer.SolidBase == 0, "the solid base moved off zero");
    Expect(
        packer.GradientBase >= 0 && packer.GradientBase * 4 <= packer.PaintFloats,
        "the gradient base is outside the heap the packer filled");
    Expect(
        packer.PaintFloats % 4 == 0 && packer.ClipFloats % 8 == 0
            && packer.StrokeFloats % 8 == 0,
        "a heap table is not a whole number of rows");
});

Check("the packer's growth preserves the instances already written", () =>
{
    // **A synthetic frame, because the fixture is too small to grow anything.**
    // `v03-paint.dsb` packs 42 instances (16 with every rect whole), and the
    // packer's arrays start at 64, so two packs of it never reach the growth
    // path — a first version of this
    // check said it exercised the reuse and did not. This builds a frame with
    // enough rects to force two doublings, which is the only shape in which a
    // growth that discarded already-written instances is visible.
    //
    // The rows are pinned managed arrays: `DsSlice` is a pointer, a count and a
    // stride, so a frame the library never produced is still a frame the packer
    // reads exactly as it reads a real one.
    const int rects = 300;

    var rectRows = new RectEntry[rects];
    for (var i = 0; i < rects; i++)
    {
        rectRows[i] = new RectEntry
        {
            X = i,
            Y = 0,
            W = 10,
            H = 10,
            Paint = 0,
            Clip = 0,
            Opacity = 1.0f,
            Rotation = 0,
        };
    }
    var entries = new[] { new PaintEntry { Fill = new PaintKind { Tag = PaintTag.Solid, Index = 0 } } };
    var regions = new[] { new ClipRegion { Offset = 0, Count = 0 } };
    var solids = new[] { new Driftsys.Dashscene.BoundaryB.Color { R = 1, G = 1, B = 1, A = 1 } };

    var pinned = new List<GCHandle>();
    DsSlice Slice<T>(T[] rows) where T : struct
    {
        var handle = GCHandle.Alloc(rows, GCHandleType.Pinned);
        pinned.Add(handle);
        return new DsSlice
        {
            Ptr = rows.Length == 0 ? IntPtr.Zero : handle.AddrOfPinnedObject(),
            Count = (UIntPtr)(ulong)rows.Length,
            Stride = (UIntPtr)(ulong)Marshal.SizeOf<T>(),
        };
    }

    try
    {
        var frame = new DsFrame
        {
            Rects = Slice(rectRows),
            PaintEntries = Slice(entries),
            ClipRegions = Slice(regions),
            Solids = Slice(solids),
        };

        var packer = new FramePacker();
        packer.Pack(frame, MaterialClass.UnlitOverlay);

        Expect(
            packer.InstanceCount == rects,
            $"the packer emitted {packer.InstanceCount} instances for {rects} single-fill rects");

        // **Every instance, not just the last.** A growth that discarded would
        // leave the ones written before the doubling zeroed, and the tail — the
        // ones written after — correct. Checking the count alone, or the last
        // row alone, is exactly what would miss it.
        for (var i = 0; i < rects; i++)
        {
            Expect(
                Math.Abs(packer.Quad[i * 4] - i) < 1e-3f,
                $"instance {i} carries x={packer.Quad[i * 4]}, not {i} — the growth path "
                + "discarded what was written before it");
            Expect(
                Math.Abs(packer.Quad[i * 4 + 2] - 10.0f) < 1e-3f,
                $"instance {i} carries w={packer.Quad[i * 4 + 2]}, not 10");
        }
    }
    finally
    {
        foreach (var handle in pinned)
        {
            handle.Free();
        }
    }
});

Check("the opaque material class refuses each thing it cannot express (P4)", () =>
{
    // **Synthetic, one term at a time.** A first version of this check compared
    // instance counts on the real fixture and passed with `NeedsCoverage`
    // gutted — the count still fell, because a translucent fill is refused by a
    // different branch. Comparing totals cannot say WHICH term did the work.
    // Each case below differs from the baseline in exactly one property.
    var pinned = new List<GCHandle>();
    DsSlice Slice<T>(T[] rows) where T : struct
    {
        var handle = GCHandle.Alloc(rows, GCHandleType.Pinned);
        pinned.Add(handle);
        return new DsSlice
        {
            Ptr = rows.Length == 0 ? IntPtr.Zero : handle.AddrOfPinnedObject(),
            Count = (UIntPtr)(ulong)rows.Length,
            Stride = (UIntPtr)(ulong)Marshal.SizeOf<T>(),
        };
    }

    try
    {
        var opaqueWhite = new[]
        {
            new Driftsys.Dashscene.BoundaryB.Color { R = 1, G = 1, B = 1, A = 1 },
            new Driftsys.Dashscene.BoundaryB.Color { R = 1, G = 1, B = 1, A = 0.5f },
        };
        // Region 0 is unclipped; region 1 names one box, so a rect can carry a
        // real clip. `dashpaint` documents index 0 as a real entry rather than
        // a sentinel, which is why the table has both.
        var regions = new[]
        {
            new ClipRegion { Offset = 0, Count = 0 },
            new ClipRegion { Offset = 0, Count = 1 },
        };
        var boxes = new[] { new ClipBox { X = 0, Y = 0, W = 5, H = 5 } };
        var strokes = new[]
        {
            new Stroke
            {
                Width = 1,
                Align = StrokeAlign.Center,
                Color = new Driftsys.Dashscene.BoundaryB.Color { R = 0, G = 0, B = 0, A = 1 },
            },
        };
        // Gradient 0 is opaque throughout; gradient 1 fades out, which only the
        // stop walk can see — the sibling of the translucent-solid case, and
        // the one an earlier version of this table had no case for.
        var stops = new[]
        {
            new GradientStop { Offset = 0, Color = opaqueWhite[0] },
            new GradientStop { Offset = 1, Color = opaqueWhite[0] },
            new GradientStop { Offset = 0, Color = opaqueWhite[0] },
            new GradientStop { Offset = 1, Color = opaqueWhite[1] },
        };
        var gradients = new[]
        {
            new Gradient { Kind = GradientKind.Linear, Stops = new StopRange { Offset = 0, Count = 2 } },
            new Gradient { Kind = GradientKind.Linear, Stops = new StopRange { Offset = 2, Count = 2 } },
        };
        var solids = Slice(opaqueWhite);
        var regionSlice = Slice(regions);
        var boxSlice = Slice(boxes);
        var strokeSlice = Slice(strokes);
        var stopSlice = Slice(stops);
        var gradientSlice = Slice(gradients);

        // (name, the rect, the paint entry, must the opaque class refuse it?)
        var cases = new (string Name, RectEntry Rect, PaintEntry Entry, bool Refused)[]
        {
            ("a plain opaque rectangle",
             new RectEntry { W = 10, H = 10, Opacity = 1.0f },
             new PaintEntry { Fill = new PaintKind { Tag = PaintTag.Solid, Index = 0 } },
             false),
            ("a corner radius",
             new RectEntry { W = 10, H = 10, Opacity = 1.0f },
             new PaintEntry
             {
                 Fill = new PaintKind { Tag = PaintTag.Solid, Index = 0 },
                 Corners = new CornerRadii { TopLeft = 2 },
             },
             true),
            ("a per-node opacity below one",
             new RectEntry { W = 10, H = 10, Opacity = 0.4f },
             new PaintEntry { Fill = new PaintKind { Tag = PaintTag.Solid, Index = 0 } },
             true),
            ("a translucent fill colour",
             new RectEntry { W = 10, H = 10, Opacity = 1.0f },
             new PaintEntry { Fill = new PaintKind { Tag = PaintTag.Solid, Index = 1 } },
             true),
            ("a stroke",
             new RectEntry { W = 10, H = 10, Opacity = 1.0f },
             new PaintEntry
             {
                 Fill = new PaintKind { Tag = PaintTag.Solid, Index = 0 },
                 Stroke = new StrokeRange { Offset = 0, Count = 1 },
             },
             true),
            ("a clip",
             new RectEntry { W = 10, H = 10, Opacity = 1.0f, Clip = 1 },
             new PaintEntry { Fill = new PaintKind { Tag = PaintTag.Solid, Index = 0 } },
             true),
            ("an opaque gradient",
             new RectEntry { W = 10, H = 10, Opacity = 1.0f },
             new PaintEntry { Fill = new PaintKind { Tag = PaintTag.Gradient, Index = 0 } },
             false),
            ("a gradient with a translucent stop",
             new RectEntry { W = 10, H = 10, Opacity = 1.0f },
             new PaintEntry { Fill = new PaintKind { Tag = PaintTag.Gradient, Index = 1 } },
             true),
        };

        foreach (var (name, rect, entry, refused) in cases)
        {
            var frame = new DsFrame
            {
                Rects = Slice(new[] { rect }),
                PaintEntries = Slice(new[] { entry }),
                ClipRegions = regionSlice,
                ClipBoxes = boxSlice,
                Strokes = strokeSlice,
                Solids = solids,
                Gradients = gradientSlice,
                GradientStops = stopSlice,
            };

            var overlay = new FramePacker();
            overlay.Pack(frame, MaterialClass.UnlitOverlay);
            Expect(
                overlay.InstanceCount >= 1,
                $"the overlay class refused {name}, which it can always express");
            Expect(
                (overlay.Diagnostics.Flags & PackDiagnostic.CoverageNotExpressible) == 0,
                $"the overlay class reported CoverageNotExpressible for {name}");

            var opaque = new FramePacker();
            opaque.Pack(frame, MaterialClass.LitOpaque);
            if (refused)
            {
                Expect(
                    opaque.InstanceCount == 0,
                    $"the opaque class drew {name}, which it cannot express — a silent drop");
                Expect(
                    (opaque.Diagnostics.Flags & PackDiagnostic.CoverageNotExpressible) != 0,
                    $"the opaque class skipped {name} and reported no diagnostic (P4)");
                Expect(
                    opaque.Diagnostics.FirstRect == 0,
                    $"the diagnostic for {name} named no rect");
            }
            else
            {
                Expect(
                    opaque.InstanceCount == 1,
                    $"the opaque class refused {name}, which it can express");
                Expect(
                    opaque.Diagnostics.IsClean,
                    $"the opaque class reported a diagnostic for {name}, which it drew");
            }
        }
    }
    finally
    {
        foreach (var handle in pinned)
        {
            handle.Free();
        }
    }
});

Check("a solid, gradient or stroke row past its table is refused, and the last row of each is drawn", () =>
{
    // The row crosses to the shader as `_DsPaint.y` and indexes the table there
    // with no bound, so this refusal is what keeps a read inside the table.
    //
    // The three tables have different lengths, so a refusal against the length
    // of another table fails here too, on the row past the end or on the last.
    var pinned = new List<GCHandle>();
    DsSlice Slice<T>(T[] rows) where T : struct
    {
        var handle = GCHandle.Alloc(rows, GCHandleType.Pinned);
        pinned.Add(handle);
        return new DsSlice
        {
            Ptr = rows.Length == 0 ? IntPtr.Zero : handle.AddrOfPinnedObject(),
            Count = (UIntPtr)(ulong)rows.Length,
            Stride = (UIntPtr)(ulong)Marshal.SizeOf<T>(),
        };
    }

    try
    {
        var white = new Driftsys.Dashscene.BoundaryB.Color { R = 1, G = 1, B = 1, A = 1 };
        var solids = new[] { white };
        var stops = new[]
        {
            new GradientStop { Offset = 0, Color = white },
            new GradientStop { Offset = 1, Color = white },
        };
        var gradient = new Gradient
        {
            Kind = GradientKind.Linear,
            Stops = new StopRange { Offset = 0, Count = 2 },
        };
        var gradients = new[] { gradient, gradient };
        var stroke = new Stroke { Width = 1, Align = StrokeAlign.Center, Color = white };
        var strokes = new[] { stroke, stroke, stroke };

        PaintEntry Solid(uint row) =>
            new PaintEntry { Fill = new PaintKind { Tag = PaintTag.Solid, Index = row } };
        PaintEntry Gradient(uint row) =>
            new PaintEntry { Fill = new PaintKind { Tag = PaintTag.Gradient, Index = row } };
        PaintEntry Stroked(uint row) =>
            new PaintEntry { Stroke = new StrokeRange { Offset = row, Count = 1 } };

        var tables = new (string Name, Func<uint, PaintEntry> Entry, uint Rows, PaintKindTag Kind)[]
        {
            ("solid", Solid, (uint)solids.Length, PaintKindTag.FillSolid),
            ("gradient", Gradient, (uint)gradients.Length, PaintKindTag.FillGradient),
            ("stroke", Stroked, (uint)strokes.Length, PaintKindTag.Stroke),
        };
        foreach (var (name, entry, rows, kind) in tables)
        {
            FramePacker Pack(uint row)
            {
                var packer = new FramePacker();
                packer.Pack(
                    new DsFrame
                    {
                        Rects = Slice(new[] { new RectEntry { W = 10, H = 10, Opacity = 1.0f } }),
                        PaintEntries = Slice(new[] { entry(row) }),
                        ClipRegions = Slice(new[] { new ClipRegion { Offset = 0, Count = 0 } }),
                        Solids = Slice(solids),
                        Gradients = Slice(gradients),
                        GradientStops = Slice(stops),
                        Strokes = Slice(strokes),
                    },
                    MaterialClass.UnlitOverlay);
                return packer;
            }

            var last = Pack(rows - 1);
            Expect(
                last.InstanceCount == 1 && last.Diagnostics.IsClean
                && last.Paint[0] == (uint)kind && last.Paint[1] == rows - 1,
                $"the last {name} row, {rows - 1}, packed {last.InstanceCount} instance(s), "
                + $"reporting {last.Diagnostics.Flags}");

            var past = Pack(rows);
            Expect(
                past.InstanceCount == 0
                && (past.Diagnostics.Flags & PackDiagnostic.CorruptRow) != 0
                && past.Diagnostics.FirstRect == 0,
                $"{name} row {rows} of a table of {rows} packed {past.InstanceCount} instance(s), "
                + $"reporting {past.Diagnostics.Flags}");
        }
    }
    finally
    {
        foreach (var handle in pinned)
        {
            handle.Free();
        }
    }
});

// ------------------------------------------------------------ occlusion pieces

// **Synthetic frames, because the questions are about the packer and not the
// pass.** `dashscene-core`'s own tests decide which pieces a document is cut
// into; what is asked here is what the packer does with a piece table it is
// handed: one set of instances per piece on the rect's box, the extent row and
// grow bits `crates/dashscene-gpu/src/pack.rs`'s `piece_extent` would write,
// and a partial pack that refuses when an extent index moved under a clean
// rect. No test can make a real document produce the last shape.
Check("a cut rect packs its ink once per piece, on its box, with the lean painter's extent word (story #1450)", () =>
{
    var pinned = new List<GCHandle>();
    DsSlice Slice<T>(T[] rows) where T : struct
    {
        var handle = GCHandle.Alloc(rows, GCHandleType.Pinned);
        pinned.Add(handle);
        return new DsSlice
        {
            Ptr = rows.Length == 0 ? IntPtr.Zero : handle.AddrOfPinnedObject(),
            Count = (UIntPtr)(ulong)rows.Length,
            Stride = (UIntPtr)(ulong)Marshal.SizeOf<T>(),
        };
    }

    try
    {
        // Rect 0 is cut around rect 2's interior into four pieces; rect 1 is
        // covered whole and has none; rect 2 is one whole piece. Rect 0's
        // origin and size are not exactly representable sums, so its far
        // edges are `X + W` and `Y + H` rounded to `float` — the value the
        // pass copied into the pieces and the one the packer must compare
        // against with `==`.
        var box = new RectEntry { X = 0.1f, Y = 0.2f, W = 100.3f, H = 50.7f, Paint = 0, Opacity = 0.5f };
        var right = (float)(box.X + box.W);
        var bottom = (float)(box.Y + box.H);
        var rects = new[]
        {
            box,
            new RectEntry { X = 40, Y = 15, W = 10, H = 5, Paint = 1, Opacity = 1.0f },
            new RectEntry { X = 30, Y = 10, W = 40, H = 20, Paint = 1, Opacity = 1.0f },
        };
        var pieces = new[]
        {
            new Piece { Rect = 0, Left = box.X, Top = box.Y, Right = right, Bottom = 11 },
            new Piece { Rect = 0, Left = box.X, Top = 11, Right = 31, Bottom = 29 },
            new Piece { Rect = 0, Left = 69, Top = 11, Right = right, Bottom = 29 },
            new Piece { Rect = 0, Left = box.X, Top = 29, Right = right, Bottom = bottom },
            new Piece { Rect = 2, Left = 30, Top = 10, Right = 70, Bottom = 30 },
        };
        // The lean painter's bits: left 1, top 2, right 4, bottom 8, set where
        // the piece edge IS the box edge.
        var masks = new[] { 1 | 2 | 4, 1, 4, 1 | 4 | 8 };

        // Rect 0 carries a fill and an Inside stroke, so each piece is two
        // instances, in the order the whole rect emits them.
        var entries = new[]
        {
            new PaintEntry
            {
                Fill = new PaintKind { Tag = PaintTag.Solid, Index = 0 },
                Stroke = new StrokeRange { Offset = 0, Count = 1 },
            },
            new PaintEntry { Fill = new PaintKind { Tag = PaintTag.Solid, Index = 1 } },
        };
        var strokes = new[] { new Stroke { Width = 2, Align = StrokeAlign.Inside, Color = new Driftsys.Dashscene.BoundaryB.Color { A = 1 } } };
        var regions = new[] { new ClipRegion { Offset = 0, Count = 0 } };
        var solids = new[]
        {
            new Driftsys.Dashscene.BoundaryB.Color { R = 1, A = 1 },
            new Driftsys.Dashscene.BoundaryB.Color { G = 1, A = 1 },
        };

        DsFrame Frame(Piece[] cut) => new DsFrame
        {
            Rects = Slice(rects),
            PaintEntries = Slice(entries),
            Strokes = Slice(strokes),
            ClipRegions = Slice(regions),
            Solids = Slice(solids),
            Pieces = Slice(cut),
        };

        var packer = new FramePacker();
        packer.Pack(Frame(pieces), MaterialClass.UnlitOverlay);

        Expect(
            packer.InstanceCount == 9,
            $"four pieces of a filled, stroked rect, a covered rect and a whole one pack to "
            + $"{packer.InstanceCount} instances, not 4 x 2 + 0 + 1");
        Expect(
            packer.Spans.Of(0).Count == 8 && packer.Spans.Of(1).Count == 0 && packer.Spans.Of(2).Count == 1,
            $"the spans are keyed by rect and hold every piece's instances: "
            + $"{packer.Spans.Of(0).Count}, {packer.Spans.Of(1).Count}, {packer.Spans.Of(2).Count}");
        Expect(
            packer.Diagnostics.IsClean,
            $"a covered rect draws nothing and that is not a drop: {packer.Diagnostics.Flags}");

        for (var p = 0; p < 4; p++)
        {
            var word = (p + 1) * PaintHeap.ExtentIndexScale + masks[p];
            for (var k = 0; k < 2; k++)
            {
                var f = ((p * 2) + k) * 4;
                Expect(
                    packer.Quad[f] == box.X && packer.Quad[f + 1] == box.Y
                    && packer.Quad[f + 2] == box.W && packer.Quad[f + 3] == box.H,
                    $"piece {p}'s instance {k} carries the quad ({packer.Quad[f]}, "
                    + $"{packer.Quad[f + 1]}, {packer.Quad[f + 2]}, {packer.Quad[f + 3]}); the SDF, "
                    + "the gradient and the image coordinates stay on the box");
                Expect(
                    packer.Shade[f + 3] == word,
                    $"piece {p}'s instance {k} carries the extent word {packer.Shade[f + 3]}, not "
                    + $"row {p + 1} with grow bits {masks[p]} ({word})");
                Expect(
                    packer.Paint[f] == (uint)(k == 0 ? PaintKindTag.FillSolid : PaintKindTag.Stroke),
                    $"piece {p}'s instance {k} is kind {packer.Paint[f]}; each piece emits the fill "
                    + "then the stroke, the order the whole rect emits them in");
            }

            var e = p * 4;
            var cut = pieces[p];
            Expect(
                packer.Extents[e] == cut.Left && packer.Extents[e + 1] == cut.Top
                && packer.Extents[e + 2] == cut.Right && packer.Extents[e + 3] == cut.Bottom,
                $"extent row {p} is ({packer.Extents[e]}, {packer.Extents[e + 1]}, "
                + $"{packer.Extents[e + 2]}, {packer.Extents[e + 3]}), not piece {p}'s edges");
        }

        Expect(
            packer.Shade[(8 * 4) + 3] == 0.0f,
            $"rect 2's one piece is its whole box and takes no extent row, yet carries "
            + $"{packer.Shade[(8 * 4) + 3]}");
        Expect(
            packer.ExtentFloats == 16,
            $"four cut pieces fill {packer.ExtentFloats} extent floats, not 16");

        // **An empty piece table draws every rect whole**, because empty means
        // every rect is one whole piece, with no extent at all: the frame a
        // library before story #1450 hands over.
        var whole = new FramePacker();
        whole.Pack(Frame(new Piece[0]), MaterialClass.UnlitOverlay);
        Expect(
            whole.InstanceCount == 4 && whole.ExtentFloats == 0,
            $"with no piece table the three rects pack to {whole.InstanceCount} instances and "
            + $"{whole.ExtentFloats} extent floats, not 2 + 1 + 1 and 0");
        for (var i = 0; i < whole.InstanceCount; i++)
        {
            Expect(whole.Shade[(i * 4) + 3] == 0.0f, $"whole instance {i} names an extent row");
        }

        // **A piece table out of rect order is refused, not followed**: the
        // walk below cannot place a piece behind its cursor, so the frame is
        // drawn whole — the same picture, every hidden pixel shaded — and the
        // refusal is named.
        var refused = new FramePacker();
        refused.Pack(Frame(new[] { pieces[4], pieces[0] }), MaterialClass.UnlitOverlay);
        Expect(
            refused.InstanceCount == 4 && refused.ExtentFloats == 0
            && (refused.Diagnostics.Flags & PackDiagnostic.CorruptRow) != 0,
            $"a piece table out of rect order packed {refused.InstanceCount} instances and "
            + $"{refused.ExtentFloats} extent floats, reporting {refused.Diagnostics.Flags}");
    }
    finally
    {
        foreach (var handle in pinned)
        {
            handle.Free();
        }
    }
});

Check("a dirty rect that gains a cut piece renumbers the extents behind it, and is packed whole (story #1450)", () =>
{
    // **The hazard the lean painter found.** Every instance count below stays
    // one per rect, so the span test alone would take the partial path; but
    // rect 0 gaining a cut piece moves rect 1's extent row from 1 to 2, and
    // rect 1 is not in the dirty set — a partial pack would leave its
    // instance naming row 1, which is now rect 0's piece.
    var pinned = new List<GCHandle>();
    DsSlice Slice<T>(T[] rows) where T : struct
    {
        var handle = GCHandle.Alloc(rows, GCHandleType.Pinned);
        pinned.Add(handle);
        return new DsSlice
        {
            Ptr = rows.Length == 0 ? IntPtr.Zero : handle.AddrOfPinnedObject(),
            Count = (UIntPtr)(ulong)rows.Length,
            Stride = (UIntPtr)(ulong)Marshal.SizeOf<T>(),
        };
    }

    try
    {
        var rects = new[]
        {
            new RectEntry { X = 0, Y = 0, W = 10, H = 10, Opacity = 0.5f },
            new RectEntry { X = 20, Y = 0, W = 10, H = 10, Opacity = 0.5f },
            new RectEntry { X = 25, Y = 0, W = 10, H = 10, Opacity = 1.0f },
        };
        var entries = new[] { new PaintEntry { Fill = new PaintKind { Tag = PaintTag.Solid, Index = 0 } } };
        var regions = new[] { new ClipRegion { Offset = 0, Count = 0 } };
        var solids = new[] { new Driftsys.Dashscene.BoundaryB.Color { R = 1, A = 1 } };
        var dirty = new[] { 0u };

        // Rect 1 is cut on its right by rect 2 in every frame: left, top and
        // bottom lie on its box, so its grow bits are 1 | 2 | 8.
        var rect1 = new Piece { Rect = 1, Left = 20, Top = 0, Right = 25, Bottom = 10 };
        var rect2 = new Piece { Rect = 2, Left = 25, Top = 0, Right = 35, Bottom = 10 };
        Piece Rect0(float right) => new Piece { Rect = 0, Left = 0, Top = 0, Right = right, Bottom = 10 };

        DsFrame Frame(ulong generation, Piece[] pieces) => new DsFrame
        {
            Generation = generation,
            Rects = Slice(rects),
            Dirty = generation == 1 ? default : Slice(dirty),
            PaintEntries = Slice(entries),
            ClipRegions = Slice(regions),
            Solids = Slice(solids),
            // Empty and with its stride, because a partial pack reads the run
            // table through `FrameRows.Of`, which refuses a stride it does not
            // expect — as a real frame's empty table never has.
            GlyphRuns = Slice(new GlyphRun[0]),
            Pieces = Slice(pieces),
        };

        var packer = new FramePacker();
        packer.Pack(Frame(1, new[] { Rect0(10), rect1, rect2 }), MaterialClass.UnlitOverlay);
        Expect(
            packer.InstanceCount == 3 && packer.Shade[(1 * 4) + 3] == 1 * 16 + 11,
            $"the first frame packs {packer.InstanceCount} instances and rect 1 carries "
            + $"{packer.Shade[(1 * 4) + 3]}, not 3 and row 1 with bits 11 (27)");

        // Rect 0 dirty and newly cut: row 1 is now rect 0's, rect 1's is row 2.
        var gained = Frame(2, new[] { Rect0(5), rect1, rect2 });
        packer.Pack(gained, MaterialClass.UnlitOverlay);
        Expect(
            !packer.LastPackWasPartial,
            "a dirty rect gained an extent row, which moved a clean rect's row, and the pack "
            + "took the partial path anyway");
        Expect(
            packer.Shade[(0 * 4) + 3] == 1 * 16 + 11 && packer.Shade[(1 * 4) + 3] == 2 * 16 + 11,
            $"after rect 0 gained a cut piece, rect 0 carries {packer.Shade[3]} and rect 1 "
            + $"carries {packer.Shade[(1 * 4) + 3]}, not 27 and 43 — rect 1 names rect 0's row");
        Expect(
            packer.Extents[4] == rect1.Left && packer.Extents[6] == rect1.Right,
            $"extent row 2 is ({packer.Extents[4]} .. {packer.Extents[6]}), not rect 1's piece");

        // **And the guard is not the whole path switched off.** Rect 0's cut
        // moves and keeps its one row, so no row behind it moves and the
        // partial path is the right one — and what it writes is what a full
        // pack of the same commit writes.
        var moved = Frame(3, new[] { Rect0(6), rect1, rect2 });
        packer.Pack(moved, MaterialClass.UnlitOverlay);
        Expect(
            packer.LastPackWasPartial,
            "a dirty rect whose cut moved without changing its extent row count was packed "
            + "whole; the extent guard refuses more than the rows that moved");
        Expect(
            packer.Extents[2] == 6.0f,
            $"extent row 1's right edge is {packer.Extents[2]} after a partial pack, not the "
            + "moved cut's 6: the extent table is rebuilt whole on both paths");
        var full = new FramePacker();
        full.Pack(moved, MaterialClass.UnlitOverlay);
        for (var w = 0; w < packer.InstanceCount * 4; w++)
        {
            Expect(
                full.Quad[w] == packer.Quad[w] && full.Shade[w] == packer.Shade[w],
                $"word {w} differs between the partial pack and a full pack of the same commit");
        }
    }
    finally
    {
        foreach (var handle in pinned)
        {
            handle.Free();
        }
    }
});

Check("on the opaque class a refused core does not leave a hole: the frame packs whole (story #1450)", () =>
{
    // **The opaque class cannot draw a rounded, clipped or stroked node**, so
    // it refuses one with `CoverageNotExpressible`. The occlusion pass does
    // not know the class, and still counts a rounded opaque rect as a core
    // that cuts the rects beneath it. Packed as pieces, the backdrop would
    // leave the refused core's interior undrawn, which is a hole the overlay
    // class never shows. So on this class a frame with any refused node packs
    // every rect whole, which is the picture before story #1450.
    var pinned = new List<GCHandle>();
    DsSlice Slice<T>(T[] rows) where T : struct
    {
        var handle = GCHandle.Alloc(rows, GCHandleType.Pinned);
        pinned.Add(handle);
        return new DsSlice
        {
            Ptr = rows.Length == 0 ? IntPtr.Zero : handle.AddrOfPinnedObject(),
            Count = (UIntPtr)(ulong)rows.Length,
            Stride = (UIntPtr)(ulong)Marshal.SizeOf<T>(),
        };
    }

    try
    {
        // Rect 0 is a square opaque backdrop the opaque class can draw; rect 1
        // is an opaque core with rounded corners, which it cannot. The pieces
        // are what the pass hands over: rect 0 cut around rect 1's interior,
        // and rect 1 whole.
        var rects = new[]
        {
            new RectEntry { X = 0, Y = 0, W = 100, H = 100, Paint = 0, Opacity = 1.0f },
            new RectEntry { X = 20, Y = 20, W = 40, H = 40, Paint = 1, Opacity = 1.0f },
        };
        var entries = new[]
        {
            new PaintEntry { Fill = new PaintKind { Tag = PaintTag.Solid, Index = 0 } },
            new PaintEntry
            {
                Fill = new PaintKind { Tag = PaintTag.Solid, Index = 0 },
                Corners = new CornerRadii { TopLeft = 4, TopRight = 4, BottomRight = 4, BottomLeft = 4 },
            },
        };
        var pieces = new[]
        {
            new Piece { Rect = 0, Left = 0, Top = 0, Right = 100, Bottom = 25 },
            new Piece { Rect = 0, Left = 0, Top = 55, Right = 100, Bottom = 100 },
            new Piece { Rect = 0, Left = 0, Top = 25, Right = 25, Bottom = 55 },
            new Piece { Rect = 0, Left = 55, Top = 25, Right = 100, Bottom = 55 },
            new Piece { Rect = 1, Left = 20, Top = 20, Right = 60, Bottom = 60 },
        };
        var frame = new DsFrame
        {
            Rects = Slice(rects),
            PaintEntries = Slice(entries),
            ClipRegions = Slice(new[] { new ClipRegion { Offset = 0, Count = 0 } }),
            Solids = Slice(new[] { new Driftsys.Dashscene.BoundaryB.Color { R = 1, A = 1 } }),
            Pieces = Slice(pieces),
        };

        // The control: the overlay class draws the core, so it keeps the cut.
        var overlay = new FramePacker();
        overlay.Pack(frame, MaterialClass.UnlitOverlay);
        Expect(
            overlay.Spans.Of(0).Count == 4 && overlay.ExtentFloats == 16,
            $"the overlay class packed rect 0 as {overlay.Spans.Of(0).Count} instances and "
            + $"{overlay.ExtentFloats} extent floats, not its 4 pieces");

        var opaque = new FramePacker();
        opaque.Pack(frame, MaterialClass.LitOpaque);
        Expect(
            (opaque.Diagnostics.Flags & PackDiagnostic.CoverageNotExpressible) != 0
            && opaque.Spans.Of(1).Count == 0,
            $"the opaque class drew the rounded core or did not name the refusal: "
            + $"{opaque.Spans.Of(1).Count} instances, {opaque.Diagnostics.Flags}");
        Expect(
            opaque.Spans.Of(0).Count == 1 && opaque.ExtentFloats == 0 && opaque.Shade[3] == 0.0f,
            $"the opaque class packed the backdrop as {opaque.Spans.Of(0).Count} instances, "
            + $"{opaque.ExtentFloats} extent floats and word {opaque.Shade[3]}; with the core "
            + "refused, a cut backdrop leaves a hole where the core's interior is");

        // **Each of the refusal's terms, one at a time, each beside a control.**
        // A core with one rounded corner, a clipped core, a stroked core and a
        // core at an opacity below 1 are each refused for their coverage, and
        // each must pack the frame whole; the same frame with that one term
        // removed keeps its cut. The region table is laid out so that a term
        // read from the wrong row is caught: rect 1's paint index is 1 and
        // names region 1, which has no clip box, while the clipped core names
        // region 2, which has one.
        var strokes = new[] { new Stroke { Width = 2, Align = StrokeAlign.Inside, Color = new Driftsys.Dashscene.BoundaryB.Color { A = 1 } } };
        var clipBoxes = new[] { new ClipBox { X = 0, Y = 0, W = 100, H = 100 } };
        var regions = new[]
        {
            new ClipRegion { Offset = 0, Count = 0 },
            new ClipRegion { Offset = 0, Count = 0 },
            new ClipRegion { Offset = 0, Count = 1 },
        };
        var solids = new[]
        {
            new Driftsys.Dashscene.BoundaryB.Color { R = 1, A = 1 },
            new Driftsys.Dashscene.BoundaryB.Color { R = 1, A = 0.5f },
        };
        var squareEntry = new PaintEntry { Fill = new PaintKind { Tag = PaintTag.Solid, Index = 0 } };
        var strokedEntry = new PaintEntry
        {
            Fill = new PaintKind { Tag = PaintTag.Solid, Index = 0 },
            Stroke = new StrokeRange { Offset = 0, Count = 1 },
        };
        PaintEntry Rounded(CornerRadii corners) => new PaintEntry
        {
            Fill = new PaintKind { Tag = PaintTag.Solid, Index = 0 },
            Corners = corners,
        };
        var core = new RectEntry { X = 20, Y = 20, W = 40, H = 40, Paint = 1, Clip = 0, Opacity = 1.0f };
        // The largest float below 1: an opacity threshold anywhere below it
        // would let this core through.
        var belowOne = BitConverter.Int32BitsToSingle(BitConverter.SingleToInt32Bits(1.0f) - 1);

        FramePacker PackOpaque(RectEntry[] rs, PaintEntry coreEntry, Piece[] ps)
        {
            var f = frame;
            f.Rects = Slice(rs);
            f.PaintEntries = Slice(new[] { entries[0], coreEntry });
            f.ClipRegions = Slice(regions);
            f.ClipBoxes = Slice(clipBoxes);
            f.Strokes = Slice(strokes);
            f.Solids = Slice(solids);
            f.Pieces = Slice(ps);
            var packer = new FramePacker();
            packer.Pack(f, MaterialClass.LitOpaque);
            return packer;
        }

        var terms = new (string Name, RectEntry Core, PaintEntry Entry, RectEntry ControlCore, PaintEntry ControlEntry)[]
        {
            ("a core with a rounded top-left corner", core, Rounded(new CornerRadii { TopLeft = 4 }), core, squareEntry),
            ("a core with a rounded top-right corner", core, Rounded(new CornerRadii { TopRight = 4 }), core, squareEntry),
            ("a core with a rounded bottom-right corner", core, Rounded(new CornerRadii { BottomRight = 4 }), core, squareEntry),
            ("a core with a rounded bottom-left corner", core, Rounded(new CornerRadii { BottomLeft = 4 }), core, squareEntry),
            ("a clipped core", new RectEntry { X = 20, Y = 20, W = 40, H = 40, Paint = 1, Clip = 2, Opacity = 1.0f }, squareEntry, core, squareEntry),
            ("a stroked core", core, strokedEntry, core, squareEntry),
            ("a core at the largest opacity below 1", new RectEntry { X = 20, Y = 20, W = 40, H = 40, Paint = 1, Clip = 0, Opacity = belowOne }, squareEntry, core, squareEntry),
        };
        foreach (var (name, termCore, entry, controlCore, controlEntry) in terms)
        {
            var term = PackOpaque(new[] { rects[0], termCore }, entry, pieces);
            Expect(
                (term.Diagnostics.Flags & PackDiagnostic.CoverageNotExpressible) != 0
                && term.Spans.Of(1).Count == 0,
                $"the opaque class drew {name} or did not name the refusal: "
                + $"{term.Spans.Of(1).Count} instances, {term.Diagnostics.Flags}");
            Expect(
                term.Spans.Of(0).Count == 1 && term.ExtentFloats == 0,
                $"with {name} refused the opaque class packed the backdrop as "
                + $"{term.Spans.Of(0).Count} instances and {term.ExtentFloats} extent floats, "
                + "not whole");

            var control = PackOpaque(new[] { rects[0], controlCore }, controlEntry, pieces);
            Expect(
                control.Spans.Of(0).Count == 4 && control.ExtentFloats == 16 && control.Diagnostics.IsClean,
                $"the control for {name}, with that term removed, packed the backdrop as "
                + $"{control.Spans.Of(0).Count} instances and {control.ExtentFloats} extent floats "
                + $"({control.Diagnostics.Flags}), not its 4 pieces");
        }

        // **A translucent fill does not trip the fallback.** The opaque class
        // refuses that fill too, but a rect whose base fill is translucent is
        // never a core, so the rects beneath it keep their cut.
        var translucentFill = new PaintEntry { Fill = new PaintKind { Tag = PaintTag.Solid, Index = 1 } };
        var fillRefused = PackOpaque(new[] { rects[0], core }, translucentFill, pieces);
        Expect(
            fillRefused.Spans.Of(1).Count == 0
            && fillRefused.Spans.Of(0).Count == 4 && fillRefused.ExtentFloats == 16,
            $"with a translucent-filled square rect on top the opaque class packed it as "
            + $"{fillRefused.Spans.Of(1).Count} instances and the backdrop as "
            + $"{fillRefused.Spans.Of(0).Count} instances and {fillRefused.ExtentFloats} extent "
            + "floats; the translucent-fill refusal must not pack the frame whole");

        // **A row with an out-of-range paint or clip index is skipped** by the
        // fallback's scan and reported by the walk, so it neither trips the
        // fallback nor stops the scan.
        var corrupt = PackOpaque(
            new[]
            {
                rects[0],
                core,
                new RectEntry { X = 70, Y = 70, W = 10, H = 10, Paint = 99, Clip = 0, Opacity = 1.0f },
                new RectEntry { X = 80, Y = 80, W = 10, H = 10, Paint = 0, Clip = 99, Opacity = 1.0f },
            },
            squareEntry,
            pieces.Concat(new[]
            {
                new Piece { Rect = 2, Left = 70, Top = 70, Right = 80, Bottom = 80 },
                new Piece { Rect = 3, Left = 80, Top = 80, Right = 90, Bottom = 90 },
            }).ToArray());
        Expect(
            corrupt.Spans.Of(0).Count == 4 && corrupt.ExtentFloats == 16
            && (corrupt.Diagnostics.Flags & PackDiagnostic.CorruptRow) != 0,
            $"with two corrupt rows the opaque class packed the backdrop as "
            + $"{corrupt.Spans.Of(0).Count} instances and {corrupt.ExtentFloats} extent floats, "
            + $"reporting {corrupt.Diagnostics.Flags}; a corrupt row must not trip the fallback");
    }
    finally
    {
        foreach (var handle in pinned)
        {
            handle.Free();
        }
    }
});

Check("a piece past the rect table is refused, and a change between whole and cut packs whole (story #1450)", () =>
{
    var pinned = new List<GCHandle>();
    DsSlice Slice<T>(T[] rows) where T : struct
    {
        var handle = GCHandle.Alloc(rows, GCHandleType.Pinned);
        pinned.Add(handle);
        return new DsSlice
        {
            Ptr = rows.Length == 0 ? IntPtr.Zero : handle.AddrOfPinnedObject(),
            Count = (UIntPtr)(ulong)rows.Length,
            Stride = (UIntPtr)(ulong)Marshal.SizeOf<T>(),
        };
    }

    try
    {
        var rects = new[]
        {
            new RectEntry { X = 0, Y = 0, W = 10, H = 10, Opacity = 0.5f },
            new RectEntry { X = 20, Y = 0, W = 10, H = 10, Opacity = 0.5f },
        };
        var entries = new[] { new PaintEntry { Fill = new PaintKind { Tag = PaintTag.Solid, Index = 0 } } };
        var regions = new[] { new ClipRegion { Offset = 0, Count = 0 } };
        var solids = new[] { new Driftsys.Dashscene.BoundaryB.Color { R = 1, A = 1 } };
        var dirty = new[] { 0u };

        DsFrame Frame(ulong generation, Piece[] pieces) => new DsFrame
        {
            Generation = generation,
            Rects = Slice(rects),
            Dirty = generation == 1 ? default : Slice(dirty),
            PaintEntries = Slice(entries),
            ClipRegions = Slice(regions),
            Solids = Slice(solids),
            GlyphRuns = Slice(new GlyphRun[0]),
            Pieces = Slice(pieces),
        };

        var whole0 = new Piece { Rect = 0, Left = 0, Top = 0, Right = 10, Bottom = 10 };

        // **A piece naming a rect the table does not hold** is refused like
        // one out of order: the frame packs whole and names the refusal.
        var past = new FramePacker();
        past.Pack(Frame(1, new[] { whole0, new Piece { Rect = 2, Left = 0, Top = 0, Right = 1, Bottom = 1 } }),
                  MaterialClass.UnlitOverlay);
        Expect(
            past.InstanceCount == 2 && past.ExtentFloats == 0
            && (past.Diagnostics.Flags & PackDiagnostic.CorruptRow) != 0,
            $"a piece naming rect 2 of a 2-rect table packed {past.InstanceCount} instances and "
            + $"{past.ExtentFloats} extent floats, reporting {past.Diagnostics.Flags}");

        // **From cut to whole, with no extent start moving.** Only the LAST
        // rect is cut, so every rect's first extent row is 0 in both packs and
        // the start comparison alone cannot see the change. Rect 1 is clean in
        // the second commit, so a partial pack would leave its two instances
        // naming extent rows 1 and 2, which the whole pack no longer has.
        var cut = new[]
        {
            whole0,
            new Piece { Rect = 1, Left = 20, Top = 0, Right = 25, Bottom = 10 },
            new Piece { Rect = 1, Left = 27, Top = 0, Right = 30, Bottom = 10 },
        };
        var packer = new FramePacker();
        packer.Pack(Frame(1, cut), MaterialClass.UnlitOverlay);
        Expect(
            packer.InstanceCount == 3 && packer.ExtentFloats == 8,
            $"the cut frame packed {packer.InstanceCount} instances and {packer.ExtentFloats} "
            + "extent floats, not 3 and 8");
        packer.Pack(Frame(2, new Piece[0]), MaterialClass.UnlitOverlay);
        Expect(
            !packer.LastPackWasPartial,
            "the frame went from cut to whole and the pack took the partial path");
        Expect(
            packer.InstanceCount == 2 && packer.Shade[3] == 0.0f && packer.Shade[(1 * 4) + 3] == 0.0f,
            $"after the frame went whole the packer holds {packer.InstanceCount} instances with "
            + $"words {packer.Shade[3]} and {packer.Shade[(1 * 4) + 3]}, not 2 instances naming "
            + "no extent row");
    }
    finally
    {
        foreach (var handle in pinned)
        {
            handle.Free();
        }
    }
});

Check("a covered rect's glyph run still packs (story #1450)", () =>
{
    // The Unity counterpart of `dashscene-gpu`'s
    // `a_covered_rects_glyph_run_still_packs`. A rect with no piece emits no
    // ink of its own, but a glyph run is never cut, so the run anchored to it
    // still packs, exactly as it packs when the rect is whole.
    using var runtime = new DashsceneRuntime();
    runtime.LoadDocumentWithText(File.ReadAllBytes(textFixture), new[] { InterFace() });
    var atlases = runtime.ReadAtlases();
    using var lease = runtime.AcquireFrame();

    var pinned = new List<GCHandle>();
    try
    {
        var frame = lease.Frame;
        var rectCount = (int)frame.Rects.CountAsLong;
        Expect(frame.GlyphRuns.CountAsLong > 0, "the text fixture anchors no run");
        uint covered;
        Piece[] pieces;
        unsafe
        {
            covered = ((GlyphRun*)frame.GlyphRuns.Ptr)[0].Rect;
            var boxes = (RectEntry*)frame.Rects.Ptr;
            pieces = Enumerable.Range(0, rectCount)
                .Where(r => r != covered)
                .Select(r => new Piece
                {
                    Rect = (uint)r,
                    Left = boxes[r].X,
                    Top = boxes[r].Y,
                    Right = (float)(boxes[r].X + boxes[r].W),
                    Bottom = (float)(boxes[r].Y + boxes[r].H),
                })
                .ToArray();
        }
        var handle = GCHandle.Alloc(pieces, GCHandleType.Pinned);
        pinned.Add(handle);

        var wholePacker = new FramePacker();
        wholePacker.Pack(frame, MaterialClass.UnlitOverlay, atlases);
        var wholeSpan = wholePacker.Spans.Of((int)covered);
        var glyphs = new List<int>();
        for (var i = wholeSpan.Offset; i < wholeSpan.Offset + wholeSpan.Count; i++)
        {
            if (wholePacker.Paint[i * 4] == (uint)PaintKindTag.Text)
            {
                glyphs.Add(i);
            }
        }
        Expect(glyphs.Count > 0, $"rect {covered} packs no glyph whole, so this asserts nothing");

        var cutFrame = frame;
        cutFrame.Pieces = new DsSlice
        {
            Ptr = handle.AddrOfPinnedObject(),
            Count = (UIntPtr)(ulong)pieces.Length,
            Stride = (UIntPtr)(ulong)Marshal.SizeOf<Piece>(),
        };
        var cutPacker = new FramePacker();
        cutPacker.Pack(cutFrame, MaterialClass.UnlitOverlay, atlases);
        var cutSpan = cutPacker.Spans.Of((int)covered);
        Expect(
            cutSpan.Count == glyphs.Count,
            $"the covered rect {covered} packs {cutSpan.Count} instances, not its "
            + $"{glyphs.Count} glyphs and no ink of its own");
        for (var k = 0; k < glyphs.Count && k < cutSpan.Count; k++)
        {
            for (var w = 0; w < 4; w++)
            {
                var a = (glyphs[k] * 4) + w;
                var b = ((cutSpan.Offset + k) * 4) + w;
                Expect(
                    wholePacker.Quad[a] == cutPacker.Quad[b] && wholePacker.Paint[a] == cutPacker.Paint[b]
                    && wholePacker.Corners[a] == cutPacker.Corners[b],
                    $"glyph {k} of the covered rect packs differently when the rect has no piece");
            }
        }
    }
    finally
    {
        foreach (var handle in pinned)
        {
            handle.Free();
        }
    }
});

// -------------------------------------------------------------- the text seam

// **The half of story #1123 that has no Unity type in it, executed.** The sheet
// a glyph run samples crosses on its own call rather than in the frame, and the
// atlas set, the packer's glyph geometry and the run heap are all engine
// independent — so this gate can run all of it. What it cannot do is draw: the
// material, the texture and the draw commands are `Runtime/Engine/`, which
// needs an editor.
//
// **Four of #851's six rules are pinned here and two are not**, and saying which
// is the point: rules 2, 3, 4 and 6 are asserted below against the row the
// packer wrote. Rule 1 — a linear, unmipped, bilinear texture — lives in
// `Runtime/Engine/AtlasTexture.cs`, which this gate cannot compile; rule 5, the
// median3 resolve, is held by `unity/package-gate` re-deriving `Sdf.hlsl` from
// the WGSL, and the CALLER of it is held by nothing.

Check("a document loaded with faces reports its atlas, and one without reports none", () =>
{
    using (var runtime = new DashsceneRuntime())
    {
        runtime.LoadDocumentWithText(File.ReadAllBytes(textFixture), new[] { InterFace() });
        var atlases = runtime.ReadAtlases();
        Expect(atlases.Count == 1, $"one face carrying a sheet gave {atlases.Count} atlases");

        var atlas = atlases[0];
        var png = File.ReadAllBytes(Path.Combine(corpus, "atlas/inter-ascii/atlas.png"));

        // **The extent against the sheet's own IHDR**, not against itself. The
        // C# `DsAtlas` is a third declaration of the header's struct and its
        // four scalars are all four bytes wide, so a `Width`/`Height` swap is
        // invisible to `Marshal.SizeOf` and to every check that reads them back
        // through the same two members. The corpus sheets are 512 x 256, so the
        // swap is visible here.
        Expect(
            atlas.Width == PngWidth(png) && atlas.Height == PngHeight(png),
            $"the atlas reports {atlas.Width} x {atlas.Height} and the sheet's IHDR "
            + $"declares {PngWidth(png)} x {PngHeight(png)}");

        // **And the other two scalars, by domain rather than by literal.** A
        // `PxPerEm`/`DistanceRangePx` swap reads a float's bit pattern as an
        // integer — around 1.08 billion for a range of 4 — and an integer's as
        // a denormal float. Neither survives a plausible range, and both
        // survive `> 0`, which is what an earlier version of this check tested.
        Expect(
            atlas.PxPerEm > 8 && atlas.PxPerEm <= 4096,
            $"px_per_em is {atlas.PxPerEm}, which is outside any size a sheet is baked at "
            + "— the likeliest cause is that it and distance_range_px are exchanged");
        Expect(
            atlas.DistanceRangePx >= 0.5f && atlas.DistanceRangePx <= 64.0f,
            $"the distance range is {atlas.DistanceRangePx} atlas texels, which is outside "
            + "any range a sheet is baked with");

        Expect(atlas.GlyphCount > 0, "the sheet places no glyph");

        // **The bytes, not merely a non-empty array.** The whole reason the
        // sheet crosses rather than being paired up host-side is that an atlas
        // index is a font slot; a check that only counted bytes would pass over
        // an export that handed back the wrong face's sheet.
        Expect(
            atlas.Png.Length == png.Length && atlas.Png.AsSpan().SequenceEqual(png),
            $"the sheet that crossed is {atlas.Png.Length} bytes and the corpus file is "
            + $"{png.Length}");
    }

    using (var runtime = new DashsceneRuntime())
    {
        // The same document, loaded WITHOUT faces. "No document" and "a
        // document with no text" are different answers, and this is the second.
        runtime.LoadDocument(File.ReadAllBytes(textFixture));
        Expect(
            runtime.ReadAtlases().Count == 0,
            "a document loaded without faces reported an atlas");
    }
});

Check("an atlas index is a font slot, and the C# loop reads each one (#1123 D2)", () =>
{
    // **Three faces, with one family's two listed non-contiguously.** The
    // cascade groups by family before flattening, so slot 1 is Inter's BOLD
    // sheet — the host's face 2 — and slot 2 is the Arabic one. A host pairing
    // by its own array index would upload the Arabic sheet for Inter's bold
    // runs and sample the wrong glyphs rather than fail.
    //
    // It is also what makes the C# loop that walks the set mean anything.
    // With one atlas, `ds_runtime_atlas(handle, i, …)` and
    // `ds_runtime_atlas(handle, 0, …)` are the same call, so a loop that read
    // index 0 every time would pass — and that loop is where a host would lose
    // the very property this story exists to establish.
    using var runtime = new DashsceneRuntime();
    runtime.LoadDocumentWithText(
        File.ReadAllBytes(textFixture),
        new[] { InterFace(), ArabicFace(), InterBoldFace() });

    var atlases = runtime.ReadAtlases();
    Expect(atlases.Count == 3, $"three faces with sheets gave {atlases.Count} atlases");

    var regular = File.ReadAllBytes(Path.Combine(corpus, "atlas/inter-ascii/atlas.png"));
    var bold = File.ReadAllBytes(Path.Combine(corpus, "atlas/inter-ascii-bold/atlas.png"));
    var arabic = File.ReadAllBytes(Path.Combine(corpus, "atlas/arabic/atlas.png"));

    Expect(atlases[0].Png.AsSpan().SequenceEqual(regular), "slot 0 is not Inter's regular sheet");
    Expect(
        atlases[1].Png.AsSpan().SequenceEqual(bold),
        "slot 1 is not Inter's BOLD sheet — the cascade groups a family's faces together "
        + "whatever order the host listed them in");
    Expect(
        !atlases[1].Png.AsSpan().SequenceEqual(arabic),
        "slot 1 is the host's face 1, which is what pairing by array index would upload");
    Expect(atlases[2].Png.AsSpan().SequenceEqual(arabic), "slot 2 is not the Arabic sheet");
});

Check("an index past the set is NoSuchAtlas, and the package's enum names it", () =>
{
    // **Provoked by a real call, not read out of the header.** The value the
    // library returns is the contract; what this asserts is that the package's
    // own `DsStatus` has a member for it, so a host can write
    // `case DsStatus.NoSuchAtlas:` rather than matching a bare 20. A status the
    // library can return and the enum does not name is silent everywhere else:
    // `DashsceneException.Status` carries it, `ToString` prints the number, and
    // nothing fails.
    using var runtime = new DashsceneRuntime();
    runtime.LoadDocumentWithText(File.ReadAllBytes(textFixture), new[] { InterFace() });
    var atlases = runtime.ReadAtlases();
    Expect(atlases.Count == 1, "one face gave one atlas to index past");

    var status = NativeText.ds_runtime_atlas(
        (ulong)typeof(DashsceneRuntime)
            .GetField("_handle", BindingFlags.NonPublic | BindingFlags.Instance)!
            .GetValue(runtime)!,
        (uint)atlases.Count,
        out var atlas);

    Expect(
        status == DsStatus.NoSuchAtlas,
        $"an index past the set answered {status} ({(int)status}), not NoSuchAtlas");
    // **The naming half is enforced by the compiler**, on the line above: the
    // file does not build unless `DsStatus.NoSuchAtlas` exists. What this adds
    // is the direction a compiler cannot see — a value this gate provokes that
    // the enum has no member for at all, which is what a FUTURE status added to
    // the library and not to the package would be.
    Expect(
        Enum.IsDefined(typeof(DsStatus), status),
        $"the library returned {(int)status} and the package's DsStatus has no member for "
        + "it, so a host cannot branch on the discriminant the header calls the contract");
    Expect(
        atlas.Png.Ptr == IntPtr.Zero && atlas.Glyphs.Ptr == IntPtr.Zero
            && atlas.Width == 0 && atlas.Height == 0 && atlas.PxPerEm == 0,
        "a refused atlas was not emptied, so a caller that ignored the status would "
        + "describe the atlas it asked about last");
});

Check("reading atlases with no document is refused rather than answered as none", () =>
{
    using var runtime = new DashsceneRuntime();
    try
    {
        runtime.ReadAtlases();
        throw new Exception("ReadAtlases succeeded with no document loaded");
    }
    catch (DashsceneException e)
    {
        Expect(e.Status == DsStatus.NoDocument, $"status was {e.Status}");
    }
});

Check("the copied glyph table is sorted, and TryGlyph finds every row in it", () =>
{
    using var runtime = new DashsceneRuntime();
    runtime.LoadDocumentWithText(File.ReadAllBytes(textFixture), new[] { InterFace() });
    var atlases = runtime.ReadAtlases();
    var atlas = atlases[0];

    // **The COPY, not the exported table.** The Rust side asserts the exported
    // rows are sorted; `TryGlyph` binary-searches the managed array this
    // package built from them, and nothing else reads it. A copy that dropped
    // or reordered rows would make some searches miss, and a miss is a
    // legitimate outcome here — a space has no quad — so it is silent.
    unsafe
    {
        using var lease = runtime.AcquireFrame();
        var frame = lease.Frame;
        var runs = (int)frame.GlyphRuns.CountAsLong;
        Expect(runs > 0, "the text fixture staged no glyph run");

        var rows = (GlyphRun*)frame.GlyphRuns.Ptr;
        var quads = (GlyphQuad*)frame.GlyphQuads.Ptr;
        var placed = 0;
        var missed = 0;
        for (var r = 0; r < runs; r++)
        {
            var run = rows[r];
            Expect(
                atlases.TryGet(run.Atlas, out _),
                $"run {r} names atlas {run.Atlas} and the set holds {atlases.Count}");
            for (var g = 0u; g < run.Glyphs.Count; g++)
            {
                var id = quads[run.Glyphs.Offset + g].GlyphId;
                if (atlas.TryGlyph(id, out var found))
                {
                    Expect(found.GlyphId == id, $"TryGlyph({id}) answered row {found.GlyphId}");
                    placed++;
                }
                else
                {
                    missed++;
                }
            }
        }
        Expect(placed > 0, "no glyph of any run resolved against the sheet");

        // **Every id the sheet holds is findable.** `placed > 0` alone passes
        // with a search that misses the table's upper half — measured as a
        // mutation of `TryGlyph`'s initial `hi`. This walks the ids the search
        // itself reports and asserts the count matches the table's own, which
        // no partial search can satisfy.
        var reachable = 0;
        for (uint id = 0; id <= ushort.MaxValue; id++)
        {
            if (atlas.TryGlyph(id, out _))
            {
                reachable++;
            }
        }
        // **Against what the LIBRARY reported, not against the copy's own
        // length.** `GlyphCount` is `_glyphs.Length`, so comparing the search's
        // reach to it compares the copy with itself: a copy that dropped half
        // the rows is perfectly self-consistent, and every other question here
        // — how many instances a run places, which ids resolve — is asked of
        // that same copy. `NativeGlyphRows` is the one value that comes from
        // the other side.
        Expect(
            atlas.GlyphCount == atlas.NativeGlyphRows,
            $"the copy holds {atlas.GlyphCount} rows and the library reported "
            + $"{atlas.NativeGlyphRows}");
        Expect(
            reachable == atlas.NativeGlyphRows,
            $"TryGlyph finds {reachable} of the sheet's {atlas.NativeGlyphRows} glyphs — a "
            + "binary search that cannot reach part of the table drops those glyphs "
            + "silently, because an absent glyph is a legitimate outcome here");
        Expect(
            missed < placed,
            $"{missed} of this document's quads resolved against no glyph and {placed} did "
            + "— a sheet baked for this text should cover most of it");
    }
});

Check("the packer turns glyph runs into instances, and says so when it cannot", () =>
{
    using var runtime = new DashsceneRuntime();
    runtime.LoadDocumentWithText(File.ReadAllBytes(textFixture), new[] { InterFace() });
    var atlases = runtime.ReadAtlases();
    using var lease = runtime.AcquireFrame();

    var withText = new FramePacker();
    withText.Pack(lease.Frame, MaterialClass.UnlitOverlay, atlases);

    var glyphInstances = 0;
    for (var i = 0; i < withText.InstanceCount; i++)
    {
        if (withText.Paint[(i * 4) + 0] == (uint)PaintKindTag.Text)
        {
            glyphInstances++;
            var runRow = withText.Paint[(i * 4) + 1];
            unsafe
            {
                var run = ((GlyphRun*)lease.Frame.GlyphRuns.Ptr)[runRow];
                // **The instance's atlas is its RUN's atlas**, not merely
                // non-negative. The painter routes a draw command by this
                // value, so a constant here would send every glyph to one
                // sheet — which is the same wrong-letters failure the export
                // exists to prevent, one layer up.
                Expect(
                    withText.InstanceAtlas[i] == (int)run.Atlas,
                    $"instance {i} names atlas {withText.InstanceAtlas[i]} and its run "
                    + $"{runRow} names {run.Atlas}");
            }
        }
        else
        {
            Expect(
                withText.InstanceAtlas[i] < 0,
                $"instance {i} is not a glyph and names an atlas");
        }
    }

    // **How many, not merely some.** `glyphInstances > 0` passes with a packer
    // that emits one glyph per run and drops the rest — every line of text
    // draws one letter. The expected count is recomputed here from the frame
    // and the sheet, applying the same two skips `EmitRun` applies: a glyph the
    // sheet has no row for, and a quad with no area.
    var expected = ExpectedGlyphInstances(lease.Frame, atlases);
    Expect(
        glyphInstances == expected,
        $"the packer emitted {glyphInstances} glyph instances and the frame's runs place "
        + $"{expected}");
    Expect(expected > 1, "the fixture places more than one glyph, or this check proves little");

    Expect(
        (withText.Diagnostics.Flags & PackDiagnostic.GlyphRun) == 0,
        "the packer reported glyph runs as undrawn while it drew them");
    Expect(
        (withText.Diagnostics.Flags & PackDiagnostic.CorruptRow) == 0,
        "the packer reported a corrupt row for a committed document");

    var runs = (int)lease.Frame.GlyphRuns.CountAsLong;
    Expect(
        withText.GlyphFloats == runs * PaintHeap.GlyphWords * 4,
        $"the run heap holds {withText.GlyphFloats} floats for {runs} runs at "
        + $"{PaintHeap.GlyphWords} words each");

    // **The same frame with no atlas set.** P4: a document carrying text
    // nothing can shade says so rather than coming out blank, and it must draw
    // no glyph instance at all rather than one that samples nothing.
    var without = new FramePacker();
    without.Pack(lease.Frame, MaterialClass.UnlitOverlay, null);
    Expect(
        (without.Diagnostics.Flags & PackDiagnostic.GlyphRun) != 0,
        "a painter with no atlas set drew a document with runs and reported nothing");
    for (var i = 0; i < without.InstanceCount; i++)
    {
        Expect(
            without.Paint[(i * 4) + 0] != (uint)PaintKindTag.Text,
            $"instance {i} is a glyph and no atlas was installed");
    }
});

Check("a run naming an atlas the installed set does not hold is a corrupt row", () =>
{
    // The producer of `CorruptRow` this story adds, reached by installing a set
    // that is non-empty and too short. Without a second atlas there is no such
    // set, which is why this check loads two faces and packs against a
    // one-atlas set.
    // **The Arabic family FIRST**, so the flattened cascade puts it at slot 0
    // and Inter — which this document's text style names — at slot 1. Listing
    // Inter first would leave every run naming slot 0, and a set truncated to
    // slot 0 would then resolve every one of them: the producer would be
    // unreachable and this check would pass having exercised nothing.
    using var runtime = new DashsceneRuntime();
    runtime.LoadDocumentWithText(
        File.ReadAllBytes(textFixture),
        new[] { ArabicFace(), InterFace() });
    var full = runtime.ReadAtlases();
    Expect(full.Count == 2, "two faces gave a set to truncate");

    using var lease = runtime.AcquireFrame();

    // A set holding only slot 0, so every run naming slot 1 is out of range.
    var truncated = TruncateToFirst(full);
    var packer = new FramePacker();
    packer.Pack(lease.Frame, MaterialClass.UnlitOverlay, truncated);

    unsafe
    {
        var runs = (int)lease.Frame.GlyphRuns.CountAsLong;
        var rows = (GlyphRun*)lease.Frame.GlyphRuns.Ptr;
        var outOfRange = 0;
        for (var r = 0; r < runs; r++)
        {
            if (rows[r].Atlas >= 1)
            {
                outOfRange++;
            }
        }

        // **Refused rather than skipped.** If every run named slot 0 the
        // truncation would resolve all of them and this check would pass
        // having exercised nothing — which is the shape of a gate that reports
        // on an empty set.
        Expect(
            outOfRange > 0,
            "every run names atlas 0, so truncating the set to one entry reaches the "
            + "out-of-range producer not at all — the face order above is what puts "
            + "this document's family at a slot above zero, and it has stopped doing so");

        Expect(
            (packer.Diagnostics.Flags & PackDiagnostic.CorruptRow) != 0,
            "a run naming an atlas the set does not hold was not reported");

        // **The rect it names, not merely that it named one.** Any constant
        // satisfies `AffectedRects > 0 && FirstRect >= 0` — including the
        // `rectCount - 1` this story deliberately stopped using. The first
        // out-of-range run's own anchor is the answer.
        var firstAnchor = -1;
        for (var r = 0; r < runs && firstAnchor < 0; r++)
        {
            if (rows[r].Atlas >= 1)
            {
                firstAnchor = (int)rows[r].Rect;
            }
        }
        Expect(
            packer.Diagnostics.FirstRect == firstAnchor,
            $"the corrupt row was attributed to rect {packer.Diagnostics.FirstRect} and the "
            + $"first run the set cannot resolve is anchored to {firstAnchor}");

        // **No glyph instance at all for those runs, which a CLAMP would not
        // satisfy.** Resolving an out-of-range index to slot 0 keeps every
        // assertion about `InstanceAtlas` true and samples another face's
        // sheet — the wrong-letters failure this whole export exists to
        // prevent. The count is what refuses it: only the runs the truncated
        // set really holds may place anything.
        var expectedUnderTruncation = ExpectedGlyphInstances(lease.Frame, truncated);
        var emitted = 0;
        for (var i = 0; i < packer.InstanceCount; i++)
        {
            if (packer.Paint[(i * 4) + 0] == (uint)PaintKindTag.Text)
            {
                emitted++;
            }
        }
        Expect(
            emitted == expectedUnderTruncation,
            $"the packer emitted {emitted} glyph instances against a set that resolves "
            + $"{expectedUnderTruncation} — a run outside the set was clamped rather than "
            + "refused");

        // And its heap row is zeroed, which is what makes an unresolved row
        // draw nothing rather than the run's colour at half alpha.
        for (var r = 0; r < runs; r++)
        {
            if (rows[r].Atlas < 1)
            {
                continue;
            }
            var row = r * PaintHeap.GlyphWords * 4;
            for (var w = 4; w < 8; w++)
            {
                Expect(
                    packer.Glyphs[row + w] == 0.0f,
                    $"run {r} names an atlas the set does not hold and its heap row's "
                    + $"word [{w - 4}] is {packer.Glyphs[row + w]}");
            }
        }
    }
});

Check("the glyph geometry is the reference painter's, rule by rule (#851)", () =>
{
    using var runtime = new DashsceneRuntime();
    runtime.LoadDocumentWithText(File.ReadAllBytes(textFixture), new[] { InterFace() });
    var atlases = runtime.ReadAtlases();
    var atlas = atlases[0];
    using var lease = runtime.AcquireFrame();

    var packer = new FramePacker();
    packer.Pack(lease.Frame, MaterialClass.UnlitOverlay, atlases);

    unsafe
    {
        var rects = (RectEntry*)lease.Frame.Rects.Ptr;
        var regions = (ClipRegion*)lease.Frame.ClipRegions.Ptr;
        var runRows = (GlyphRun*)lease.Frame.GlyphRuns.Ptr;
        var quads = (GlyphQuad*)lease.Frame.GlyphQuads.Ptr;

        // **Every glyph instance, against the quad the packer drew it from.**
        // Checking only the first would pass over a packer that emitted the
        // right instance once and the wrong metrics thereafter, and the pairing
        // has to walk `EmitRun`'s OWN skip set — a glyph the sheet has no row
        // for AND a quad with no area — or instance N is compared against quad
        // M the moment one glyph is degenerate.
        // The text instances, in the order the packer emitted them. A document
        // whose rects carry fills interleaves those with the glyphs — a rect's
        // own ink, then the runs anchored to it — so the k-th glyph is not the
        // k-th instance.
        var textInstances = new List<int>();
        for (var i = 0; i < packer.InstanceCount; i++)
        {
            if (packer.Paint[(i * 4) + 0] == (uint)PaintKindTag.Text)
            {
                textInstances.Add(i);
            }
        }

        var checked_ = 0;
        var runs = (int)lease.Frame.GlyphRuns.CountAsLong;
        for (var r = 0; r < runs; r++)
        {
            var run = runRows[r];
            var rect = rects[run.Rect];
            var region = regions[rect.Clip];
            for (var g = 0u; g < run.Glyphs.Count; g++)
            {
                var quad = quads[run.Glyphs.Offset + g];
                if (!atlas.TryGlyph(quad.GlyphId, out var glyph))
                {
                    continue;
                }
                var size = run.Size;
                var w = (glyph.PlaneEm.E2 - glyph.PlaneEm.E0) * size;
                var h = (glyph.PlaneEm.E3 - glyph.PlaneEm.E1) * size;
                var aw = glyph.AtlasPx.E2 - glyph.AtlasPx.E0;
                var ah = glyph.AtlasPx.E3 - glyph.AtlasPx.E1;
                if (!(w > 0.0f && h > 0.0f && aw > 0.0f && ah > 0.0f))
                {
                    continue;
                }

                Expect(
                    checked_ < textInstances.Count,
                    $"glyph {g} of run {r} placed no instance, and the packer emitted "
                    + $"only {textInstances.Count} — the walk here and EmitRun's skip set "
                    + "have gone out of step");
                var instance = textInstances[checked_];
                var f = instance * 4;

                // **Rule 3: `plane_em` is y-up from the baseline and document
                // space is y-down.** The top edge SUBTRACTS, and a descender
                // makes the bottom term negative. Getting this wrong moves
                // every glyph by its own height, which reads as a baseline
                // offset rather than as a transposition.
                Near(packer.Quad[f + 0], quad.X + (glyph.PlaneEm.E0 * size), "quad x");
                Near(packer.Quad[f + 1], quad.Y - (glyph.PlaneEm.E3 * size), "quad y");
                Near(packer.Quad[f + 2], w, "quad w");
                Near(packer.Quad[f + 3], h, "quad h");

                // **Rule 2: `atlas_px` is bottom-left origin and so is a Unity
                // texture coordinate, so NOTHING is flipped.** `dashscene-skia`
                // subtracts from the sheet's height because Skia's images are
                // top-left; the LEAN painter subtracts too, because wgpu's
                // coordinates are top-left as well — so this is the one place
                // where copying either reference painter's line is wrong.
                //
                // All four components, because `_DsCorners.zw` is what the
                // shader multiplies by the atlas scale to size the sub-rect: a
                // packer writing the absolute right and top edges there samples
                // the wrong texels for every glyph and leaves `xy` correct.
                Near(packer.Corners[f + 0], glyph.AtlasPx.E0, "atlas left");
                Near(packer.Corners[f + 1], glyph.AtlasPx.E1, "atlas bottom");
                Near(packer.Corners[f + 2], aw, "atlas width");
                Near(packer.Corners[f + 3], ah, "atlas height");

                // **Rule 6: the run's opacity reaches the shader.** It rides on
                // `_DsShade.x`, which `DsVertex` multiplies into the colour's
                // alpha — the same term, in the same product, as in the lean
                // painter. `outset` is zero: a glyph's ink is the
                // field inside its own quad.
                Near(packer.Shade[f + 0], run.Opacity, "run opacity");
                Near(packer.Shade[f + 1], 0.0f, "glyph outset");

                // The anchor rect's rotation about the anchor rect's pivot, not
                // the glyph's own: the reference painter turns an anchored run
                // inside the rect's rotation so a line turns as one, where
                // turning each glyph about itself leaves the line straight and
                // the letters tilted.
                Near(packer.Shade[f + 2], rect.Rotation, "anchor rotation");
                Near(packer.Pivot[f + 0], rect.X + rect.RotationAnchor.X, "pivot x");
                Near(packer.Pivot[f + 1], rect.Y + rect.RotationAnchor.Y, "pivot y");

                // The run's clip is its anchor rect's, which is what confines a
                // glyph to the region the document cut its node to.
                Expect(
                    packer.Paint[f + 2] == region.Offset && packer.Paint[f + 3] == region.Count,
                    $"instance {instance} carries clip range "
                    + $"({packer.Paint[f + 2]}, {packer.Paint[f + 3]}) and its anchor rect's "
                    + $"region is ({region.Offset}, {region.Count})");

                checked_++;
            }
        }

        Expect(checked_ > 1, "fewer than two glyph instances were checked");
        Expect(
            checked_ == textInstances.Count,
            $"the walk paired {checked_} glyphs and the packer emitted "
            + $"{textInstances.Count} text instances — the pairing above is comparing "
            + "shifted rows");

        // **Rule 4: `px_range = distance_range_px * size / px_per_em`**, and
        // the rest of the run's heap row, per run rather than per glyph.
        for (var r = 0; r < runs; r++)
        {
            var run = runRows[r];
            var row = r * PaintHeap.GlyphWords * 4;
            Near(packer.Glyphs[row + 0], run.Color.R, "run colour r");
            Near(packer.Glyphs[row + 1], run.Color.G, "run colour g");
            Near(packer.Glyphs[row + 2], run.Color.B, "run colour b");
            Near(packer.Glyphs[row + 3], run.Color.A, "run colour a");
            Near(packer.Glyphs[row + 4], 1.0f / atlas.Width, "atlas u scale");
            Near(packer.Glyphs[row + 5], 1.0f / atlas.Height, "atlas v scale");
            Near(
                packer.Glyphs[row + 6],
                atlas.DistanceRangePx * run.Size / atlas.PxPerEm,
                "px range");
            Near(packer.Glyphs[row + 7], 1.0f, "resolved");
        }
    }
});

Check("a run the packer could not resolve gets a ZEROED heap row", () =>
{
    // **The gate that makes an unresolved row draw nothing.** A zeroed row has
    // a zero `px_range`, and `msdf_coverage` then answers 0.5 whatever the
    // sample was — the run's colour at half alpha over the whole quad, in a
    // picture that is meant to be empty. It is `resolved`, not the colour, that
    // stops it. The geometry check reads that word on a RESOLVED row; this is
    // what reads it on a row the packer could not resolve.
    using var runtime = new DashsceneRuntime();
    runtime.LoadDocumentWithText(File.ReadAllBytes(textFixture), new[] { InterFace() });
    using var lease = runtime.AcquireFrame();

    var packer = new FramePacker();
    packer.Pack(lease.Frame, MaterialClass.UnlitOverlay, null);

    var runs = (int)lease.Frame.GlyphRuns.CountAsLong;
    Expect(runs > 0, "the fixture staged no run to leave unresolved");
    Expect(
        packer.GlyphFloats == runs * PaintHeap.GlyphWords * 4,
        "a heap row is written for every run, resolved or not");
    for (var r = 0; r < runs; r++)
    {
        var row = r * PaintHeap.GlyphWords * 4;
        for (var w = 4; w < 8; w++)
        {
            Expect(
                packer.Glyphs[row + w] == 0.0f,
                $"run {r}'s second heap word [{w - 4}] is {packer.Glyphs[row + w]} and the "
                + "run resolved against no atlas — a non-zero px_range or resolved word "
                + "makes msdf_coverage paint the whole quad");
        }
    }
});

Check("StreamLayout is FillStaging's layout: a batch head, then five streams", () =>
{
    // A batch of eight rows: 28 head words, then five streams of 8 * 4 words,
    // so a batch needs 188 words and stream `s` of batch `b` starts at
    // `b * stride + 28 + s * 32`.
    var ranges = new List<(int First, int Count)>();

    StreamLayout.Ranges(capacity: 8, strideWords: 188, batch: 0, row: 3, rows: 2, into: ranges);
    Expect(
        Same(ranges, new[] { (40, 8), (72, 8), (104, 8), (136, 8), (168, 8) }),
        $"head 28 + stream s * 32 + row 3 * 4, two rows of four words each: {Shown(ranges)}");

    StreamLayout.Ranges(capacity: 8, strideWords: 188, batch: 1, row: 3, rows: 2, into: ranges);
    Expect(
        Same(ranges, new[] { (228, 8), (260, 8), (292, 8), (324, 8), (356, 8) }),
        $"batch 1's rows sit one whole stride further along, not over batch 0's: {Shown(ranges)}");

    // R-E15: under the `ConstantBuffer` rung the stride is rounded up to the
    // device's alignment, so it is wider than the head and five streams. The
    // batch offset follows the STRIDE and the stream offsets follow the
    // capacity, and the two are different numbers.
    StreamLayout.Ranges(capacity: 8, strideWords: 256, batch: 1, row: 0, rows: 1, into: ranges);
    Expect(
        Same(ranges, new[] { (284, 4), (316, 4), (348, 4), (380, 4), (412, 4) }),
        $"an aligned stride moves the batch and not the streams within it: {Shown(ranges)}");

    var pieces = new List<(int Batch, int Row, int Rows)>();

    StreamLayout.Cut(capacity: 8, first: 7, count: 2, into: pieces);
    Expect(
        Same(pieces, new[] { (0, 7, 1), (1, 0, 1) }),
        $"a span straddling a batch boundary is cut in two: {Shown(pieces)}");

    StreamLayout.Cut(capacity: 8, first: 2, count: 3, into: pieces);
    Expect(
        Same(pieces, new[] { (0, 2, 3) }),
        $"a span inside one batch is one piece: {Shown(pieces)}");

    StreamLayout.Cut(capacity: 8, first: 6, count: 20, into: pieces);
    Expect(
        Same(pieces, new[] { (0, 6, 2), (1, 0, 8), (2, 0, 8), (3, 0, 2) }),
        $"a span crossing three boundaries is four pieces: {Shown(pieces)}");

    StreamLayout.Cut(capacity: 8, first: 5, count: 0, into: pieces);
    Expect(pieces.Count == 0, $"an empty range cuts into nothing: {Shown(pieces)}");

    // The bound that keeps a piece inside the batch it names. `Cut` is what
    // divides a range; a caller passing a raw range straight to `Ranges` would
    // write one batch's rows over the next batch's head.
    try
    {
        StreamLayout.Ranges(capacity: 8, strideWords: 188, batch: 0, row: 6, rows: 4, into: ranges);
        throw new Exception("rows past the end of a batch were accepted");
    }
    catch (ArgumentOutOfRangeException)
    {
    }
});

Check("a ranged upload needs all five of its conditions, and each one alone refuses", () =>
{
    // The painter that asks this question is in `Runtime/Engine/`, which this
    // project does not compile and no CI job runs. So the predicate is stated
    // where it CAN be executed, and this is the execution: every condition
    // driven false in turn, which a scan for three clause spellings cannot do —
    // it passes just as happily when the `&&` between them becomes `||`.
    Expect(
        InstanceUpload.CanSendRanges(
            packWasPartial: true, uploadedBefore: true, uploaded: 7, packed: 8,
            sameBuffer: true, sameHead: true),
        "a partial pack, uploaded before, one generation behind, same buffer and head: ranges");

    Expect(
        !InstanceUpload.CanSendRanges(
            packWasPartial: false, uploadedBefore: true, uploaded: 7, packed: 8,
            sameBuffer: true, sameHead: true),
        "a full pack moved rows no dirty range names, so it cannot be sent as ranges");

    // The clause the packer cannot supply: a painter that has uploaded nothing
    // has an `uploaded` of 0, and the FIRST commit of a document can carry a
    // generation of 1 — which satisfies the arithmetic below against a device
    // that received nothing at all.
    Expect(
        !InstanceUpload.CanSendRanges(
            packWasPartial: true, uploadedBefore: false, uploaded: 0, packed: 1,
            sameBuffer: true, sameHead: true),
        "a painter that has uploaded nothing holds no commit for a range to be a delta against");

    Expect(
        !InstanceUpload.CanSendRanges(
            packWasPartial: true, uploadedBefore: true, uploaded: 7, packed: 9,
            sameBuffer: true, sameHead: true),
        "a skipped generation leaves rows the dirty set does not name");
    Expect(
        !InstanceUpload.CanSendRanges(
            packWasPartial: true, uploadedBefore: true, uploaded: 8, packed: 8,
            sameBuffer: true, sameHead: true),
        "the commit the device already holds is not a delta against itself");

    Expect(
        !InstanceUpload.CanSendRanges(
            packWasPartial: true, uploadedBefore: true, uploaded: 7, packed: 8,
            sameBuffer: false, sameHead: true),
        "a reallocated buffer holds nothing this painter wrote");

    // **The condition that is not the commit's at all.** The document's
    // object-to-world is the host's, set on its own schedule, and it lives in
    // each batch's head — which a ranged upload never rewrites. A host that
    // repositioned the document between two commits the other conditions admit
    // would otherwise keep drawing at the previous transform.
    Expect(
        !InstanceUpload.CanSendRanges(
            packWasPartial: true, uploadedBefore: true, uploaded: 7, packed: 8,
            sameBuffer: true, sameHead: false),
        "the batch heads hold a transform the painter is no longer drawing with");

    // **The rows a ranged upload reports**, derived from the words it counted.
    // Its only caller is in `Runtime/Engine/`, which nothing compiles and
    // nothing runs, so without this the arithmetic behind every `Ranges` row
    // count is executed by no gate at all.
    Expect(InstanceUpload.RowsIn(0) == 0, "no words carry no rows");
    Expect(
        InstanceUpload.RowsIn(StreamLayout.Streams * StreamLayout.WordsPerRow) == 1,
        "one row is its five streams of four words");
    Expect(
        InstanceUpload.RowsIn(7 * StreamLayout.Streams * StreamLayout.WordsPerRow) == 7,
        "seven rows are seven times that");
});

Check("a run table a dirty walk cannot follow is refused, both shapes", () =>
{
    // **Driven here because no committed document reaches it.** Every fixture
    // in this repository carries a well-formed run table, so the packer's own
    // refusal is exercised by nothing — a mutation of it reddens no gate. These
    // are the tables a corrupt frame would carry.
    GlyphRun Run(uint rect) => new GlyphRun { Rect = rect };

    Expect(
        FramePacker.RunsAreWalkable(new GlyphRun[0], rectCount: 4),
        "a document with no runs is walkable");
    Expect(
        FramePacker.RunsAreWalkable(new[] { Run(0), Run(0), Run(2), Run(3) }, rectCount: 4),
        "anchors that do not descend, all inside the rect table, are walkable — two runs on "
        + "one rect is a document with two text nodes' worth of runs on one anchor");

    // Shape one: the table is not ordered by anchor. The full walk names this
    // `CorruptRow` when its cursor has already passed the anchor; a dirty walk
    // cannot tell it from a clean rect's own run.
    Expect(
        !FramePacker.RunsAreWalkable(new[] { Run(0), Run(2), Run(1) }, rectCount: 4),
        "a run anchored behind the one before it is a table no forward cursor can follow");

    // Shape two: a run anchored past the rect table. The full walk names it
    // after the loop, which a dirty walk that stops at the last dirty rect
    // never reaches.
    Expect(
        !FramePacker.RunsAreWalkable(new[] { Run(0), Run(4) }, rectCount: 4),
        "a run anchored past the rect table draws nothing and must not be passed over in "
        + "silence");
    Expect(
        !FramePacker.RunsAreWalkable(new[] { Run(0) }, rectCount: 0),
        "a document with no rects can carry no anchored run");
});

Check("coalescing follows dashscene-gpu's dirty_ranges, all four cases", () =>
{
    var spans = InstanceSpans.From((0, 2), (2, 3), (5, 1));
    var into = new List<(int Offset, int Count)>();

    spans.Coalesce(new uint[] { 0, 1, 2 }, into);
    Expect(
        Same(into, new[] { (0, 6) }),
        $"adjacent dirty rects merge into one range: {Shown(into)}");

    spans.Coalesce(new uint[] { 0, 2 }, into);
    Expect(
        Same(into, new[] { (0, 2), (5, 1) }),
        $"a clean rect between two dirty ones splits the range: {Shown(into)}");

    spans.Coalesce(new uint[] { 2, 0, 1 }, into);
    Expect(
        Same(into, new[] { (5, 1), (0, 5) }),
        $"an unsorted set still names every dirty rect's rows, merging less: {Shown(into)}");

    // A refused rect or a layout-only container draws nothing. Its span still
    // records where the next rect begins, so it must neither emit an empty
    // range nor break the merge across it.
    var withEmpty = InstanceSpans.From((0, 2), (2, 0), (2, 1));

    withEmpty.Coalesce(new uint[] { 1 }, into);
    Expect(into.Count == 0, $"a rect that draws nothing contributes no range: {Shown(into)}");

    withEmpty.Coalesce(new uint[] { 0, 1, 2 }, into);
    Expect(
        Same(into, new[] { (0, 3) }),
        $"and does not break the merge around it: {Shown(into)}");

    // A dirty index that names no span is the two views of one frame
    // disagreeing about what a rect index is. `FramePacker` refuses the whole
    // partial path over it; reaching it directly gets the bound.
    try
    {
        spans.Coalesce(new uint[] { 3 }, into);
        throw new Exception("a dirty index past the span table was accepted");
    }
    catch (ArgumentOutOfRangeException)
    {
    }
});

// ------------------------------------------------------- the two draw paths
//
// **Executed here because they decide the picture** (story #1448). Which
// instance takes which path, and the runs the ordered pass draws in their
// order, were decided inside `Runtime/Engine/` and pinned by text scans alone,
// where reversing every run or misplacing a run's start survived every gate.
// `Runtime/DrawRouting.cs` and `Runtime/PainterRegistry.cs` carry those
// decisions without the engine, so they run here.

/// A packer `Paint` stream: four words per instance, the kind tag first.
///
/// **The row and the clip offset carry the opposite tag**, so a reading that
/// took the kind from either of them would route every instance wrongly. The clip
/// count is 0, so no instance reads a clip box.
uint[] PaintOf(params PaintKindTag[] kinds)
{
    var paint = new uint[kinds.Length * 4];
    for (var i = 0; i < kinds.Length; i++)
    {
        var other = kinds[i] == PaintKindTag.Text ? PaintKindTag.FillSolid : PaintKindTag.Text;
        paint[i * 4] = (uint)kinds[i];
        paint[i * 4 + 1] = (uint)other;
        paint[i * 4 + 2] = (uint)other;
        paint[i * 4 + 3] = 0u;
    }
    return paint;
}

/// The `Corners` stream of `count` instances whose four corner radii are `radius`.
float[] Radii(int count, float radius)
{
    return Enumerable.Repeat(radius, count * 4).ToArray();
}

/// Four gradient rows of zeros, so the type of each is linear. `PaintOf` gives a
/// gradient the row 3.
float[] LinearRows = new float[4 * PaintHeap.GradientWords * 4];

/// The cut inputs of instances at the origin with no clip box and with the corner
/// words `corners`, for the checks whose instances name no box.
CutInputs Unclipped(float[] corners, float[] paints = null, int gradientBase = 0)
{
    return new CutInputs(
        new float[corners.Length],
        corners,
        new float[corners.Length],
        new float[corners.Length],
        Array.Empty<float>(),
        Array.Empty<float>(),
        paints ?? LinearRows,
        gradientBase,
        1.0f);
}

/// The runs `DrawRouting.CutRuns` cuts, as comparable tuples of the material
/// key, the first instance and the count. `ProgramsOf` gives the program of each.
List<(int Key, int Offset, int Count)> RunsOf(
    PaintKindTag[] kinds, int[] atlas, int count, int textMaterials, MaterialClass c)
{
    // Seeded with a run no input produces, so a cut that stopped clearing
    // what it was handed shows here.
    var into = new List<KeyedRun> { new KeyedRun(99, OrderedProgram.Stroke, OrderedClip.Loop, 99, 99) };
    DrawRouting.CutRuns(
        PaintOf(kinds), atlas, Unclipped(Radii(kinds.Length, 4)), OrderedClip.None, count, textMaterials, c, into);
    return into.Select(r => (r.Key, r.Offset, r.Count)).ToList();
}

/// The program of each run `DrawRouting.CutRuns` cuts, in run order.
OrderedProgram[] ProgramsOf(PaintKindTag[] kinds, int[] atlas, int textMaterials, MaterialClass c)
{
    var into = new List<KeyedRun>();
    DrawRouting.CutRuns(
        PaintOf(kinds), atlas, Unclipped(Radii(kinds.Length, 4)), OrderedClip.None, kinds.Length, textMaterials, c, into);
    return into.Select(r => r.Program).ToArray();
}

const PaintKindTag N = PaintKindTag.FillSolid;
const PaintKindTag G = PaintKindTag.Text;
const PaintKindTag Gr = PaintKindTag.FillGradient;
const PaintKindTag St = PaintKindTag.Stroke;
const int Cls = DrawRouting.ClassMaterial;

Check("each class takes the path its record names, and a glyph takes the ordered one", () =>
{
    Expect(DrawRouting.PathFor(MaterialClass.UnlitOverlay) == DrawPath.Ordered,
        "the overlay class no longer takes the ordered path");
    Expect(DrawRouting.PathFor(MaterialClass.LitOpaque) == DrawPath.Brg,
        "the opaque lit class no longer takes the BatchRendererGroup path");
    Expect(DrawRouting.PathFor(MaterialClass.LitCutout) == DrawPath.Brg,
        "the cutout lit class no longer takes the BatchRendererGroup path");
    Expect(DrawRouting.TextPath == DrawPath.Ordered, "text no longer takes the ordered path");

    // **An unknown class throws** rather than being routed by a default
    // nobody chose.
    try
    {
        DrawRouting.PathFor((MaterialClass)99);
        throw new Exception("an unknown material class was given a draw path");
    }
    catch (ArgumentOutOfRangeException)
    {
    }

    // **By the kind tag of the instance's FIRST Paint word.** A node of a lit
    // painter is BRG, a glyph of the same painter ordered.
    var paint = PaintOf(N, G, PaintKindTag.FillGradient, PaintKindTag.Stroke);
    Expect(DrawRouting.PathOf(paint, 0, MaterialClass.LitOpaque) == DrawPath.Brg,
        "a lit painter's solid fill does not take the BRG path");
    Expect(DrawRouting.PathOf(paint, 1, MaterialClass.LitOpaque) == DrawPath.Ordered,
        "a lit painter's glyph does not take the ordered path");
    Expect(DrawRouting.PathOf(paint, 2, MaterialClass.LitCutout) == DrawPath.Brg,
        "a lit painter's gradient fill does not take the BRG path");
    Expect(DrawRouting.PathOf(paint, 3, MaterialClass.LitCutout) == DrawPath.Brg,
        "a lit painter's stroke does not take the BRG path");
    for (var at = 0; at < 4; at++)
    {
        Expect(DrawRouting.PathOf(paint, at, MaterialClass.UnlitOverlay) == DrawPath.Ordered,
            $"an overlay painter's instance {at} does not take the ordered path");
    }
});

Check("the BRG-path count is the culling callback's predicate over the range", () =>
{
    var paint = PaintOf(N, G, G, N, N);
    Expect(DrawRouting.BrgPathInstances(paint, 0, 5, MaterialClass.LitOpaque) == 3,
        "a lit painter's three nodes are not its three BRG-path instances");
    Expect(DrawRouting.BrgPathInstances(paint, 1, 3, MaterialClass.LitOpaque) == 0,
        "a range of glyphs counts a BRG-path instance");
    Expect(DrawRouting.BrgPathInstances(paint, 2, 4, MaterialClass.LitCutout) == 1,
        "the range [2, 4) does not hold exactly one node");
    Expect(DrawRouting.BrgPathInstances(paint, 0, 5, MaterialClass.UnlitOverlay) == 0,
        "an overlay painter counts a BRG-path instance");
});

Check("the ordered runs follow instance order and are cut at every material change", () =>
{
    // An overlay painter with three text materials: two nodes, a glyph run on
    // atlas 0, one on atlas 1, a node, and a glyph whose atlas 7 is past the
    // material array — which resolves to the class material and to the solid
    // program, so it joins the solid node before it: the resolved material and
    // the program decide the cut, not the atlas.
    var kinds = new[] { N, N, G, G, G, G, N, G };
    var atlas = new[] { -1, -1, 0, 0, 1, 1, -1, 7 };
    var runs = RunsOf(kinds, atlas, 8, 3, MaterialClass.UnlitOverlay);
    var expected = new[] { (Cls, 0, 2), (0, 2, 2), (1, 4, 2), (Cls, 6, 2) };
    Expect(Same(runs, expected), $"overlay runs: got {Shown(runs)}, expected {Shown(expected)}");

    // Alternating materials: a cut at every instance.
    var alternating = RunsOf(new[] { G, N, G, N }, new[] { 0, -1, 0, -1 }, 4, 1, MaterialClass.UnlitOverlay);
    var each = new[] { (0, 0, 1), (Cls, 1, 1), (0, 2, 1), (Cls, 3, 1) };
    Expect(Same(alternating, each),
        $"alternating materials: got {Shown(alternating)}, expected {Shown(each)}");

    // **Only the first `count` instances.** The packer's arrays are longer
    // than the frame they hold.
    var prefix = RunsOf(kinds, atlas, 3, 3, MaterialClass.UnlitOverlay);
    var two = new[] { (Cls, 0, 2), (0, 2, 1) };
    Expect(Same(prefix, two), $"a three-instance frame: got {Shown(prefix)}, expected {Shown(two)}");

    var none = RunsOf(kinds, atlas, 0, 3, MaterialClass.UnlitOverlay);
    Expect(none.Count == 0, $"an empty frame cut runs: {Shown(none)}");
});

Check("the ordered runs are cut at every change of kind, and each names its program", () =>
{
    // Every kind next to every other one, two neighbours of one kind twice, and
    // a glyph run between two solids.
    var kinds = new[] { N, N, Gr, St, N, St, Gr, Gr, N, G, N };
    var atlas = new[] { -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, -1 };
    var runs = RunsOf(kinds, atlas, kinds.Length, 1, MaterialClass.UnlitOverlay);
    var expected = new[]
    {
        (Cls, 0, 2), (Cls, 2, 1), (Cls, 3, 1), (Cls, 4, 1), (Cls, 5, 1), (Cls, 6, 2), (Cls, 8, 1),
        (0, 9, 1), (Cls, 10, 1),
    };
    Expect(Same(runs, expected), $"runs by kind: got {Shown(runs)}, expected {Shown(expected)}");

    // **Every instance is in exactly one run**, in instance order.
    var next = 0;
    foreach (var run in runs)
    {
        Expect(run.Offset == next, $"the run at {run.Offset} does not start where the last one ended, {next}");
        next += run.Count;
    }
    Expect(next == kinds.Length, $"the runs end at {next}, not at {kinds.Length}");

    // A glyph run names the general program: `Text.shader` has one program.
    var programs = ProgramsOf(kinds, atlas, 1, MaterialClass.UnlitOverlay);
    var named = new[]
    {
        OrderedProgram.Solid, OrderedProgram.Linear, OrderedProgram.Stroke, OrderedProgram.Solid,
        OrderedProgram.Stroke, OrderedProgram.Linear, OrderedProgram.Solid, OrderedProgram.General,
        OrderedProgram.Solid,
    };
    Expect(programs.SequenceEqual(named),
        $"programs: got {string.Join(", ", programs)}, expected {string.Join(", ", named)}");
});

Check("a glyph with no text material draws with the solid program, an unknown kind with the general one", () =>
{
    // The general program shades a glyph's tag with the arm of a solid, because
    // no other arm of it takes that tag. So the solid program draws the same.
    var stray = ProgramsOf(new[] { N, G, N }, new[] { -1, 7, -1 }, 1, MaterialClass.UnlitOverlay);
    Expect(stray.SequenceEqual(new[] { OrderedProgram.Solid }),
        $"a stray glyph between two solids: got {string.Join(", ", stray)}");

    // A tag this build does not know cannot be given to a program that ignores
    // the tag.
    var unknown = ProgramsOf(new[] { N, (PaintKindTag)9, N }, new[] { -1, -1, -1 }, 1, MaterialClass.UnlitOverlay);
    Expect(
        unknown.SequenceEqual(new[] { OrderedProgram.Solid, OrderedProgram.General, OrderedProgram.Solid }),
        $"an unknown kind between two solids: got {string.Join(", ", unknown)}");

    // A lit painter has no program per kind, so its runs name the general one.
    var lit = ProgramsOf(new[] { N, G, St, G }, new[] { -1, 0, -1, 0 }, 1, MaterialClass.LitOpaque);
    Expect(lit.SequenceEqual(new[] { OrderedProgram.General, OrderedProgram.General }),
        $"a lit painter's glyph runs: got {string.Join(", ", lit)}");
});

Check("a solid whose four corner radii are zero draws with the square program", () =>
{
    OrderedProgram Of(PaintKindTag kind, params float[] corners)
    {
        return DrawRouting.ProgramFor(PaintOf(kind), Unclipped(corners), 0);
    }

    Expect(Of(N, 0, 0, 0, 0) == OrderedProgram.Square, $"four zero radii give {Of(N, 0, 0, 0, 0)}");
    Expect(Of(N, -0f, -0f, -0f, -0f) == OrderedProgram.Square,
        $"four radii of minus zero give {Of(N, -0f, -0f, -0f, -0f)}");

    // One radius that is not 0, in each of the four places alone.
    foreach (var radius in new[] { 4f, -1f, float.NaN })
    {
        for (var place = 0; place < 4; place++)
        {
            var corners = new float[4];
            corners[place] = radius;
            Expect(Of(N, corners) == OrderedProgram.Solid,
                $"a radius of {radius} in place {place} gives {Of(N, corners)}, not Solid");
        }
    }

    // Only a solid is tested.
    Expect(Of(Gr, 0, 0, 0, 0) == OrderedProgram.Linear, "a gradient with zero radii loses its program");
    Expect(Of(St, 0, 0, 0, 0) == OrderedProgram.Stroke, "a stroke with zero radii loses its program");
    // The corner words of a glyph are a rectangle in atlas texels.
    Expect(Of(G, 0, 0, 0, 0) == OrderedProgram.Solid,
        $"a glyph with no atlas and four zero words gives {Of(G, 0, 0, 0, 0)}, not Solid");
    Expect(Of(G, 8, 8, 24, 40) == OrderedProgram.Solid,
        $"a glyph with no atlas gives {Of(G, 8, 8, 24, 40)}, not Solid");
});

Check("the square program is chosen from the instance's own radii, and a run ends where it changes", () =>
{
    // Rounded, square, square, rounded, and a glyph with no atlas and zero words.
    var kinds = new[] { N, N, N, N, G };
    var corners = Radii(1, 4).Concat(Radii(2, 0)).Concat(Radii(1, 4)).Concat(Radii(1, 0)).ToArray();
    var into = new List<KeyedRun>();
    DrawRouting.CutRuns(
        PaintOf(kinds), new[] { -1, -1, -1, -1, -1 }, Unclipped(corners), OrderedClip.None, 5, 1,
        MaterialClass.UnlitOverlay, into);
    var runs = into.Select(r => (r.Program, r.Offset, r.Count)).ToArray();
    Expect(
        runs.SequenceEqual(new[]
        {
            (OrderedProgram.Solid, 0, 1), (OrderedProgram.Square, 1, 2), (OrderedProgram.Solid, 3, 2),
        }),
        $"rounded, two square, rounded and a glyph: got {string.Join(", ", runs)}");
});

Check("a radius that leaves zero and comes back changes the program in the same cut", () =>
{
    // The same arrays in each cut, as the packer keeps them. Nothing but the
    // radius changes.
    var paint = PaintOf(N);
    var corners = Radii(1, 0);
    var into = new List<KeyedRun>();
    OrderedProgram At(float radius)
    {
        corners[2] = radius;
        DrawRouting.CutRuns(
            paint, new[] { -1 }, Unclipped(corners), OrderedClip.None, 1, 1, MaterialClass.UnlitOverlay, into);
        return into.Single().Program;
    }

    var programs = new[] { At(0), At(4), At(0) };
    Expect(
        programs.SequenceEqual(new[] { OrderedProgram.Square, OrderedProgram.Solid, OrderedProgram.Square }),
        $"a radius of 0, 4 and 0 gives {string.Join(", ", programs)}");
});

/// The paint heap of `solids` solid rows and one gradient row for each of `types`.
///
/// Every float but the type is 7, which is the type of no gradient, so a reading
/// of any other float of the heap gives the general program.
float[] GradientRows(int solids, params float[] types)
{
    var paints = Enumerable.Repeat(7f, (solids + types.Length * PaintHeap.GradientWords) * 4).ToArray();
    for (var row = 0; row < types.Length; row++)
    {
        paints[(solids + row * PaintHeap.GradientWords + 1) * 4 + 2] = types[row];
    }
    return paints;
}

/// The programs of the runs of one gradient per entry of `rows`, each drawing from
/// that gradient row of `paints`.
OrderedProgram[] GradientPrograms(float[] paints, int gradientBase, params uint[] rows)
{
    var paint = PaintOf(rows.Select(_ => Gr).ToArray());
    for (var i = 0; i < rows.Length; i++)
    {
        paint[i * 4 + 1] = rows[i];
    }
    var into = new List<KeyedRun>();
    DrawRouting.CutRuns(
        paint, rows.Select(_ => -1).ToArray(), Unclipped(Radii(rows.Length, 0), paints, gradientBase),
        OrderedClip.None, rows.Length, 1, MaterialClass.UnlitOverlay, into);
    return into.Select(r => r.Program).ToArray();
}

Check("each gradient type draws with its own program, and an unknown one with the general program", () =>
{
    var expected = new Dictionary<GradientKind, OrderedProgram>
    {
        [GradientKind.Linear] = OrderedProgram.Linear,
        [GradientKind.Radial] = OrderedProgram.Radial,
        [GradientKind.Angular] = OrderedProgram.Angular,
        [GradientKind.Diamond] = OrderedProgram.Diamond,
    };
    var wrong = Enum.GetValues<GradientKind>()
        .Select(type => (Type: type, Program: GradientPrograms(GradientRows(0, (float)type), 0, 0).Single()))
        .Where(got => got.Program != expected[got.Type])
        .Select(got => $"{got.Type} gives {got.Program}")
        .Concat(new[] { 4f, -1f, 0.5f, 1.5f, 2.5f, float.NaN }
            .Select(type => (Type: type, Program: GradientPrograms(GradientRows(0, type), 0, 0).Single()))
            .Where(got => got.Program != OrderedProgram.General)
            .Select(got => $"a type of {got.Type} gives {got.Program}, not General"))
        .ToArray();
    Expect(wrong.Length == 0, string.Join("; ", wrong));
});

Check("the gradient type is read from the instance's own row, past the solid colours", () =>
{
    // Three solid colours, and three rows of different types, each drawn twice and
    // not in row order.
    const int Solids = 3;
    var paints = GradientRows(
        Solids, (float)GradientKind.Diamond, (float)GradientKind.Radial, (float)GradientKind.Angular);
    var programs = GradientPrograms(paints, Solids * PaintHeap.SolidWords, 1, 1, 2, 0, 0, 2);
    Expect(
        programs.SequenceEqual(new[]
        {
            OrderedProgram.Radial, OrderedProgram.Angular, OrderedProgram.Diamond, OrderedProgram.Angular,
        }),
        $"gradients of rows 1, 1, 2, 0, 0 and 2: got {string.Join(", ", programs)}");
});

Check("the cut of a packed document gives each gradient the program of its type", () =>
{
    // **The arrays that the packer writes, as `BrgPainter` hands them to the cut.**
    // Every other check of the cut has a heap written by hand, and does not see a
    // packer that writes the type elsewhere or states another `GradientBase`. The
    // expected row and program come from the frame's own tables and not from the
    // packer. The document's types are not in the order of the enum, so a row number
    // written in the place of a type is another type.
    using var runtime = new DashsceneRuntime();
    runtime.LoadDocument(File.ReadAllBytes(gradientFixture));
    using var lease = runtime.AcquireFrame();
    var packer = new FramePacker();
    packer.Pack(lease.Frame, MaterialClass.UnlitOverlay);
    Expect(packer.Diagnostics.IsClean, $"the fixture packs with diagnostics {packer.Diagnostics}");
    Expect(lease.Frame.Solids.CountAsLong > 0, "the fixture has no solid colour before its gradients");

    // One instance for each rect with a fill, in rect order: no node of the fixture has
    // a stroke, a second fill or a part under another node, and its root has no fill.
    var entries = FrameRows.Of<PaintEntry>(lease.Frame.PaintEntries);
    var gradients = FrameRows.Of<Gradient>(lease.Frame.Gradients);
    var fills = new List<PaintKind>();
    foreach (var rect in FrameRows.Of<RectEntry>(lease.Frame.Rects))
    {
        var entry = entries[(int)rect.Paint];
        if (entry.Fill.Tag != PaintTag.None)
        {
            fills.Add(entry.Fill);
        }
    }
    Expect(packer.InstanceCount == fills.Count,
        $"{fills.Count} filled rects pack to {packer.InstanceCount} instances");

    var into = new List<KeyedRun>();
    DrawRouting.CutRuns(
        packer.Paint, packer.InstanceAtlas,
        new CutInputs(
            packer.Quad, packer.Corners, packer.Shade, packer.Pivot, packer.Extents, packer.ClipBoxes,
            packer.Paints, packer.GradientBase, 1.0f),
        OrderedClip.Loop, packer.InstanceCount, 0, MaterialClass.UnlitOverlay, into);

    var seen = new HashSet<GradientKind>();
    var wrong = new List<string>();
    foreach (var run in into)
    {
        for (var i = run.Offset; i < run.Offset + run.Count; i++)
        {
            var fill = fills[i];
            if (fill.Tag != PaintTag.Gradient)
            {
                continue;
            }
            if (packer.Paint[i * 4] != (uint)Gr || packer.Paint[(i * 4) + 1] != fill.Index)
            {
                wrong.Add($"instance {i} has kind {packer.Paint[i * 4]} and row "
                    + $"{packer.Paint[(i * 4) + 1]}, not gradient row {fill.Index}");
            }
            var type = gradients[(int)fill.Index].Kind;
            seen.Add(type);
            var expected = type switch
            {
                GradientKind.Linear => OrderedProgram.Linear,
                GradientKind.Radial => OrderedProgram.Radial,
                GradientKind.Angular => OrderedProgram.Angular,
                GradientKind.Diamond => OrderedProgram.Diamond,
                _ => OrderedProgram.General,
            };
            if (run.Program != expected)
            {
                wrong.Add($"instance {i}, {type}, draws with {run.Program}");
            }
        }
    }
    Expect(wrong.Count == 0, string.Join("; ", wrong));
    Expect(seen.SetEquals(Enum.GetValues<GradientKind>()),
        $"the fixture packs the gradient types {string.Join(", ", seen)}, not all four");
});

Check("a gradient type that changes between two cuts changes the program", () =>
{
    // The same array in each cut, as the packer keeps it. Nothing but the type
    // changes.
    var paints = GradientRows(1, (float)GradientKind.Linear);
    OrderedProgram At(GradientKind type)
    {
        paints[(1 + 1) * 4 + 2] = (float)type;
        return GradientPrograms(paints, 1, 0).Single();
    }

    var programs = new[] { At(GradientKind.Radial), At(GradientKind.Diamond), At(GradientKind.Radial) };
    Expect(
        programs.SequenceEqual(new[] { OrderedProgram.Radial, OrderedProgram.Diamond, OrderedProgram.Radial }),
        $"radial, diamond and radial give {string.Join(", ", programs)}");
});

Check("the most runs of a frame cut by kind is the recorded 64", () =>
{
    // The value that `docs/design/unity-csharp-host.md` records with the reading
    // behind it. Some of the other checks derive their frames from the constant.
    // Others are written for 64, with frames of 64 and of 65 runs.
    Expect(DrawRouting.MostOrderedRuns == 64,
        $"MostOrderedRuns is {DrawRouting.MostOrderedRuns}, not the recorded 64");
});

Check("nineteen runs of alternating kinds keep the program of each kind", () =>
{
    // The number of runs of the showcase's `surfaces` scene, which has the most
    // of the three scenes. A bound below it would draw that scene with the
    // general program. The number is written here and not derived from the
    // bound, so a lower bound fails.
    const int Surfaces = 19;
    var kinds = Enumerable.Range(0, Surfaces).Select(i => i % 2 == 0 ? N : Gr).ToArray();
    var programs = ProgramsOf(kinds, Enumerable.Repeat(-1, Surfaces).ToArray(), 1, MaterialClass.UnlitOverlay);
    var expected = Enumerable.Range(0, Surfaces)
        .Select(i => i % 2 == 0 ? OrderedProgram.Solid : OrderedProgram.Linear);
    Expect(programs.SequenceEqual(expected),
        $"{Surfaces} alternating instances: got {string.Join(", ", programs)}");
});

const OrderedClip None = OrderedClip.None;
const OrderedClip OneBox = OrderedClip.OneBox;
const OrderedClip Loop = OrderedClip.Loop;

/// One instance of the clip test, over its own arrays.
///
/// The defaults are a 4 by 4 solid well inside one box that spans (10, 20) to
/// (110, 80), with an edge width of 1. `Quad` is `(x, y, w, h)`, `Piece` is
/// `(left, top, right, bottom)` or null for the whole box, `Pivot` is the point
/// it turns about or null for the quad's top left corner, and each entry of
/// `Boxes` is `(x, y, w, h)` then the four radii.
OrderedClip ClipOf(
    float[] quad = null,
    float outset = 0.0f,
    float rotation = 0.0f,
    float[] piece = null,
    float? word = null,
    float[][] boxes = null,
    float edge = 1.0f,
    float[] pivot = null)
{
    boxes ??= new[] { ClipBoxOf() };
    quad ??= new float[] { 50, 40, 4, 4 };
    pivot ??= new[] { quad[0], quad[1] };
    // One box before the instance's own that would cut it, and the instance at
    // index 1, so a test that ignored the clip offset or the instance index
    // reads the wrong values.
    var heap = new float[] { 0, 0, 1, 1, 0, 0, 0, 0 }.Concat(boxes.SelectMany(b => b)).ToArray();
    // The piece is row 1, after a row far outside every box.
    var extents = new float[] { 900, 900, 901, 901 }.Concat(piece ?? new float[4]).ToArray();
    var named = word ?? (piece == null ? 0.0f : (2 * PaintHeap.ExtentIndexScale) + PaintHeap.GrowLeft);
    var inputs = new CutInputs(
        new float[] { 900, 900, 1, 1 }.Concat(quad).ToArray(),
        Radii(2, 4),
        new float[] { 1, 0, 0, 0, 1, outset, rotation, named },
        // The instance before this one turns about a point far from every box.
        new float[] { 1e6f, 1e6f, 0, 0, pivot[0], pivot[1], 0, 0 },
        extents,
        heap,
        LinearRows,
        0,
        edge);
    return DrawRouting.ClipStateOf(
        new uint[] { 0, 0, 0, 1, (uint)N, 0, 1, (uint)boxes.Length }, inputs, 1);
}

/// The clip box that spans (10, 20) to (110, 80), with the given corner radii.
float[] ClipBoxOf(float topLeft = 0, float topRight = 0, float bottomRight = 0, float bottomLeft = 0)
{
    return new float[] { 10, 20, 100, 60, topLeft, topRight, bottomRight, bottomLeft };
}

/// `(x, y, w, h)` of the quad with these four edges.
float[] Edges(float left, float top, float right, float bottom)
{
    return new[] { left, top, right - left, bottom - top };
}

void IsNone(OrderedClip state, string what)
{
    Expect(state == OrderedClip.None, $"{what} has the clip state {state}, and no clip box cuts it");
}

/// For an instance with one clip box.
void IsOneBox(OrderedClip state, string what)
{
    Expect(state == OrderedClip.OneBox, $"{what} has the clip state {state}, not OneBox");
}

/// For an instance with more than one clip box.
void IsLoop(OrderedClip state, string what)
{
    Expect(state == OrderedClip.Loop, $"{what} has the clip state {state}, not Loop");
}

Check("an instance that lies inside every clip box needs no clip code", () =>
{
    // No box at all, and the arrays that hold them are empty.
    IsNone(
        DrawRouting.ClipStateOf(PaintOf(N), Unclipped(Radii(1, 4)), 0),
        "an instance with a clip count of 0");
    IsNone(ClipOf(), "an instance well inside one box");
    IsNone(ClipOf(boxes: new[] { ClipBoxOf(), new float[] { 40, 30, 20, 20, 0, 0, 0, 0 } }),
        "an instance inside both of two boxes");

    // The quad grows by the edge width, 1, and each box is inset by it. So the
    // quad's own limits are 2 inside the box: 12, 22, 108 and 78.
    IsNone(ClipOf(Edges(12, 22, 108, 78)), "a quad exactly on the limit");
    IsNone(ClipOf(Edges(14, 24, 106, 76), outset: 2), "a quad whose outset takes it to the limit");

    // The pixels of a piece are the piece's, whatever the whole box does.
    IsNone(ClipOf(new float[] { 0, 0, 500, 500 }, piece: new float[] { 12, 22, 108, 78 }),
        "an occlusion piece inside the box, of an instance that is not");
});

Check("the clip test keeps an instance clear of the squares of all four rounded corners", () =>
{
    // With a radius of 16 the squares end at 26 and 94 across, and at 36 and 64
    // down. The quad grows by the edge width, 1, so its own limits are 27, 93,
    // 37 and 63. Every quad here is inside the box inset by the edge width.
    var rounded = new[] { ClipBoxOf(16, 16, 16, 16) };
    IsOneBox(ClipOf(new float[] { 12, 22, 4, 4 }, boxes: rounded), "a quad in the top left corner square");
    // The clip coverage is 0 at (107.5, 22.5), a pixel of this quad.
    IsOneBox(ClipOf(new float[] { 104, 22, 4, 4 }, boxes: rounded), "a quad in the top right corner square");
    IsOneBox(ClipOf(new float[] { 104, 74, 4, 4 }, boxes: rounded), "a quad in the bottom right corner square");
    IsOneBox(ClipOf(new float[] { 12, 74, 4, 4 }, boxes: rounded), "a quad in the bottom left corner square");

    // The same quads, moved clear of the squares on one axis.
    IsNone(ClipOf(new float[] { 50, 22, 4, 4 }, boxes: rounded), "a quad at the top edge, between the squares");
    IsNone(ClipOf(new float[] { 50, 74, 4, 4 }, boxes: rounded), "a quad at the bottom edge, between the squares");
    IsNone(ClipOf(new float[] { 12, 48, 4, 4 }, boxes: rounded), "a quad at the left edge, between the squares");
    IsNone(ClipOf(new float[] { 104, 48, 4, 4 }, boxes: rounded), "a quad at the right edge, between the squares");

    // Exactly on the limit of one axis, then one step of the grown edge past it
    // on each side. The other axis is not clear, so it cannot give the answer.
    IsNone(ClipOf(Edges(27, 22, 93, 78), boxes: rounded), "a quad on the left and right limits of the squares");
    IsOneBox(ClipOf(Edges(MathF.BitDecrement(26) + 1, 22, 93, 78), boxes: rounded),
        "a quad one step past the left limit of the squares");
    IsOneBox(ClipOf(Edges(27, 22, MathF.BitIncrement(94) - 1, 78), boxes: rounded),
        "a quad one step past the right limit of the squares");
    IsNone(ClipOf(Edges(12, 37, 108, 63), boxes: rounded), "a quad on the top and bottom limits of the squares");
    IsOneBox(ClipOf(Edges(12, MathF.BitDecrement(36) + 1, 108, 63), boxes: rounded),
        "a quad one step past the top limit of the squares");
    IsOneBox(ClipOf(Edges(12, 37, 108, MathF.BitIncrement(64) - 1), boxes: rounded),
        "a quad one step past the bottom limit of the squares");
});

Check("a clipped instance takes the clip code when the edge width is not above zero", () =>
{
    IsOneBox(ClipOf(edge: 0), "an instance well inside its box, with an edge width of 0");
    IsOneBox(ClipOf(edge: -1), "an instance well inside its box, with an edge width below 0");
    // The shader's own rounding gives a coverage of 0 at a point on the edge of
    // this clip box, although the quad does not cross it.
    IsOneBox(
        ClipOf(
            new float[] { 45.30246f, 59.068787f, 45.240402f, 3.536644f },
            outset: 2.1821325f,
            boxes: new[] { new float[] { 43.120327f, 39.490353f, 49.604664f, 73.604866f, 0, 0, 0, 0 } },
            edge: 0),
        "a quad on the edge of its box, with an edge width of 0");

    var none = new CutInputs(
        new float[4], Radii(1, 4), new float[4], new float[4], Array.Empty<float>(), Array.Empty<float>(),
        LinearRows, 0, 0.0f);
    IsNone(DrawRouting.ClipStateOf(PaintOf(N), none, 0), "an instance with no clip box, with an edge width of 0");
});

Check("a clipped instance takes the clip code when the edge width is small against its coordinates", () =>
{
    var wrong = new List<string>();
    void Is(OrderedClip expected, OrderedClip state, string what)
    {
        if (state != expected)
        {
            wrong.Add($"{what}: {state}, expected {expected}");
        }
    }

    Is(OneBox, ClipOf(edge: float.Epsilon), "the smallest edge width above 0");

    // Each quad is well inside its box, so the edge width alone decides.
    var middle = new float[] { 1300, 1300, 4, 4 };
    var around = new[] { new float[] { 1200, 1200, 200, 200, 0, 0, 0, 0 } };
    Is(OneBox, ClipOf(middle, boxes: around, edge: 1e-5f), "coordinates near 1300, edge width 1e-5");
    Is(None, ClipOf(middle, boxes: around, edge: 1), "coordinates near 1300, edge width 1");
    Is(None,
        ClipOf(
            new float[] { 0.4f, 0.4f, 0.2f, 0.2f },
            boxes: new[] { new float[] { 0.1f, 0.1f, 0.8f, 0.8f, 0, 0, 0, 0 } },
            edge: 0.001f),
        "coordinates of 0 to 1, edge width 0.001");
    var far = new float[] { 99990, 99990, 4, 4 };
    var there = new[] { new float[] { 99900, 99900, 200, 200, 0, 0, 0, 0 } };
    Is(OneBox, ClipOf(far, boxes: there, edge: 1), "coordinates near 100000, edge width 1");
    Is(None, ClipOf(far, boxes: there, edge: 2), "coordinates near 100000, edge width 2");

    // The largest coordinate is 65536, so the limit is an edge width of exactly 1.
    var limit = new[] { new float[] { 10, 20, 65526, 60, 0, 0, 0, 0 } };
    Is(OneBox, ClipOf(boxes: limit, edge: 1), "an edge width exactly on the limit");
    Is(None, ClipOf(boxes: limit, edge: MathF.BitIncrement(1)), "an edge width one step above the limit");

    // One coordinate is large and the quad is near the origin.
    Is(OneBox, ClipOf(boxes: new[] { new float[] { -100000, 20, 100110, 60, 0, 0, 0, 0 } }), "a distant left edge of the box");
    Is(OneBox, ClipOf(boxes: new[] { new float[] { 10, -100000, 100, 100080, 0, 0, 0, 0 } }), "a distant top edge of the box");
    Is(OneBox, ClipOf(boxes: new[] { new float[] { 10, 20, 100000, 60, 0, 0, 0, 0 } }), "a distant right edge of the box");
    Is(OneBox, ClipOf(boxes: new[] { new float[] { 10, 20, 100, 100000, 0, 0, 0, 0 } }), "a distant bottom edge of the box");
    Is(Loop, ClipOf(boxes: new[] { ClipBoxOf(), new float[] { 10, 20, 100000, 60, 0, 0, 0, 0 } }),
        "a distant edge of the second box");

    // The vertex stage places a corner at `pivot + (corner - pivot)`, also with
    // a rotation of 0, so a distant pivot moves the point it places.
    Is(OneBox, ClipOf(pivot: new float[] { 70000, 40 }), "a pivot distant on the x axis");
    Is(OneBox, ClipOf(pivot: new float[] { 50, -70000 }), "a pivot distant on the y axis");
    Is(OneBox, ClipOf(pivot: new[] { float.NaN, 40 }), "a pivot with a NaN on the x axis");
    Is(OneBox, ClipOf(pivot: new[] { 50, float.NaN }), "a pivot with a NaN on the y axis");
    Is(OneBox, ClipOf(piece: new float[] { 50, 40, 54, 44 }, pivot: new float[] { -70000, 40 }),
        "an occlusion piece whose rect turns about a distant pivot");

    // An input that a port of the shader found: it gives this quad a clip
    // coverage of 0 at one of its points, and the pivot alone is the cause.
    var found = new[] { 0.565149844f, -0.345230401f, 0.186775088f, 0.202046126f };
    var box = new[]
    {
        0.471606523f, -0.345331907f, 0.3738617f, 0.569702685f,
        0.0934654251f, 0.0934654251f, 0.0934654251f, 0.0934654251f,
    };
    const float Edge = 2.35699063e-05f;
    Is(OneBox,
        ClipOf(found, 5.43022688e-05f, boxes: new[] { box }, edge: Edge, pivot: new[] { -878.024048f, 21391.5352f }),
        "the input that the port found");
    Is(None,
        ClipOf(found, 5.43022688e-05f, boxes: new[] { box }, edge: Edge, pivot: new[] { 0.6f, -0.3f }),
        "the input that the port found, with the pivot inside its quad");

    Expect(wrong.Count == 0, string.Join("; ", wrong));
});

Check("a glyph whose text node turns about a distant pivot takes the clip code", () =>
{
    // The packer gives a glyph the pivot of its text node.
    var runs = ClipRunsOf(
        new[] { N, G, G },
        new float[] { 50, 50, 50 },
        pivots: new float[] { 50, 70000, 50 });
    var expected = new[] { (Cls, None, 0, 1), (0, OneBox, 1, 1), (0, None, 2, 1) };
    Expect(runs.SequenceEqual(expected),
        $"got {string.Join(", ", runs)}, expected {string.Join(", ", expected)}");
});

Check("an instance that a clip box may cut takes the one-box state with one box, and the loop with two", () =>
{
    IsLoop(ClipOf(boxes: new[] { ClipBoxOf(), new float[] { 52, 30, 20, 20, 0, 0, 0, 0 } }),
        "an instance inside the first of two boxes and cut by the second");
    IsLoop(ClipOf(boxes: new[] { new float[] { 52, 30, 20, 20, 0, 0, 0, 0 }, ClipBoxOf() }),
        "an instance cut by the first of two boxes and inside the second");

    // The next float past the limit, on each side. The limits are those of the
    // check above.
    IsOneBox(ClipOf(Edges(MathF.BitDecrement(12), 22, 108, 78)), "a quad one step past the left limit");
    IsOneBox(ClipOf(Edges(12, MathF.BitDecrement(22), 108, 78)), "a quad one step past the top limit");
    IsOneBox(ClipOf(Edges(12, 22, MathF.BitIncrement(108), 78)), "a quad one step past the right limit");
    IsOneBox(ClipOf(Edges(12, 22, 108, MathF.BitIncrement(78))), "a quad one step past the bottom limit");

    IsOneBox(ClipOf(new float[] { 10, 40, 4, 4 }), "a quad that touches the clip's left edge");
    IsOneBox(ClipOf(new float[] { 50, 76, 4, 4 }), "a quad that touches the clip's bottom edge");
    IsOneBox(ClipOf(new float[] { 300, 300, 4, 4 }), "a quad outside the box");

    // The square of a corner, inside the box itself. The test takes the largest
    // of the four radii, so the radius of any corner is enough.
    var square = new float[] { 12, 22, 4, 4 };
    IsOneBox(ClipOf(square, boxes: new[] { ClipBoxOf(topLeft: 16) }), "a quad in the corner square, radius 1 of 4");
    IsOneBox(ClipOf(square, boxes: new[] { ClipBoxOf(topRight: 16) }), "a quad in the corner square, radius 2 of 4");
    IsOneBox(ClipOf(square, boxes: new[] { ClipBoxOf(bottomRight: 16) }), "a quad in the corner square, radius 3 of 4");
    IsOneBox(ClipOf(square, boxes: new[] { ClipBoxOf(bottomLeft: 16) }), "a quad in the corner square, radius 4 of 4");
    IsOneBox(ClipOf(Edges(12, 22, 108, 78), boxes: new[] { ClipBoxOf(topLeft: 16) }),
        "a quad on the limit of a box with one rounded corner");

    IsOneBox(ClipOf(rotation: 0.01f), "a rotated instance");
    IsOneBox(ClipOf(Edges(12, 22, 108, 78), outset: 1), "a quad whose outset takes it past the limit");
    // A piece's cut edges do not grow, so a negative outset would move them
    // inward in the test and not in the picture.
    IsOneBox(ClipOf(outset: -1), "an instance with an outset below zero");
    IsOneBox(ClipOf(piece: new float[] { 0, 22, 108, 78 }),
        "an occlusion piece past the box, of an instance that is inside");
    // A piece grows by the edge width as a whole box does, so its limits are the
    // same. **It grows by the outset too, and no case here shows that.** The
    // commit cuts no rect whose ink reaches past its box, so the outset of a
    // piece is 0 in every frame that core can produce, and a test without that
    // term gives the same answer there.
    IsOneBox(ClipOf(piece: new float[] { MathF.BitDecrement(12), 22, 108, 78 }),
        "an occlusion piece one step past the left limit");
    IsOneBox(ClipOf(piece: new float[] { 12, MathF.BitDecrement(22), 108, 78 }),
        "an occlusion piece one step past the top limit");
    IsOneBox(ClipOf(piece: new float[] { 12, 22, MathF.BitIncrement(108), 78 }),
        "an occlusion piece one step past the right limit");
    IsOneBox(ClipOf(piece: new float[] { 12, 22, 108, MathF.BitIncrement(78) }),
        "an occlusion piece one step past the bottom limit");
    // The rasteriser draws a quad whose edges are exchanged.
    IsOneBox(ClipOf(new float[] { 300, 40, -500, 4 }), "a quad with a width below zero, wider than the box");
    IsOneBox(ClipOf(new float[] { 50, 300, 4, -500 }), "a quad with a height below zero, higher than the box");
});

Check("a NaN in any input of the clip test selects the clip code", () =>
{
    const float Nan = float.NaN;
    for (var i = 0; i < 4; i++)
    {
        var quad = new float[] { 50, 40, 4, 4 };
        quad[i] = Nan;
        IsOneBox(ClipOf(quad), $"a NaN in word {i} of the quad");

        var piece = new float[] { 50, 40, 54, 44 };
        IsNone(ClipOf(piece: piece), "the piece before a word of it is a NaN");
        piece[i] = Nan;
        IsOneBox(ClipOf(piece: piece), $"a NaN in word {i} of the occlusion piece");
    }
    for (var i = 0; i < 8; i++)
    {
        var box = ClipBoxOf();
        box[i] = Nan;
        IsOneBox(ClipOf(boxes: new[] { box }), $"a NaN in word {i} of the clip box");
        IsLoop(ClipOf(boxes: new[] { ClipBoxOf(), box }), $"a NaN in word {i} of the second clip box");
    }
    IsOneBox(ClipOf(outset: Nan), "a NaN outset");
    IsOneBox(ClipOf(rotation: Nan), "a NaN rotation");
    IsOneBox(ClipOf(word: Nan), "a NaN in the word that names the piece");
    IsOneBox(ClipOf(edge: Nan), "a NaN edge width");
});

/// Each run of a frame of 4 by 4 instances at the given left edges, clipped by
/// the box of `ClipBoxOf`: its key, clip state, first instance and count. Each
/// one turns about its top left corner, or about the given x coordinate. Each
/// has one clip box, or the given number of copies of it.
List<(int Key, OrderedClip Clip, int Offset, int Count)> ClipRunsOf(
    PaintKindTag[] kinds,
    float[] lefts,
    float edge = 1.0f,
    OrderedClip documentClip = OrderedClip.Loop,
    MaterialClass c = MaterialClass.UnlitOverlay,
    float[] pivots = null,
    int[] counts = null)
{
    var into = new List<KeyedRun>();
    CutClipped(into, kinds, lefts, edge, documentClip, c, pivots, counts);
    return into.Select(r => (r.Key, r.Clip, r.Offset, r.Count)).ToList();
}

/// Cut the frame that `ClipRunsOf` describes into the given list.
void CutClipped(
    List<KeyedRun> into,
    PaintKindTag[] kinds,
    float[] lefts,
    float edge,
    OrderedClip documentClip,
    MaterialClass c,
    float[] pivots = null,
    int[] counts = null)
{
    var paint = PaintOf(kinds);
    for (var i = 0; i < kinds.Length; i++)
    {
        paint[i * 4 + 2] = 0u;
        paint[i * 4 + 3] = (uint)(counts?[i] ?? 1);
    }
    var atlas = kinds.Select(k => k == G ? 0 : -1).ToArray();
    var inputs = new CutInputs(
        lefts.SelectMany(x => new float[] { x, 40, 4, 4 }).ToArray(),
        Radii(kinds.Length, 4),
        new float[kinds.Length * 4],
        (pivots ?? lefts).SelectMany(x => new float[] { x, 40, 0, 0 }).ToArray(),
        Array.Empty<float>(),
        ClipBoxOf().Concat(ClipBoxOf()).ToArray(),
        LinearRows,
        0,
        edge);
    DrawRouting.CutRuns(paint, atlas, inputs, documentClip, kinds.Length, 1, c, into);
}

Check("the ordered runs are cut where the clip state changes, for nodes and for glyphs", () =>
{
    // At 50 the instance is inside the box, at 10 it touches the edge. Each of
    // the three states is next to each of the other two, for nodes and for
    // glyphs.
    var runs = ClipRunsOf(
        new[] { N, N, N, N, N, N, G, G, G, G, G },
        new float[] { 50, 60, 10, 10, 50, 10, 50, 10, 10, 10, 50 },
        counts: new[] { 1, 2, 1, 2, 2, 1, 1, 1, 1, 2, 2 });
    var expected = new[]
    {
        (Cls, None, 0, 2), (Cls, OneBox, 2, 1), (Cls, Loop, 3, 1), (Cls, None, 4, 1), (Cls, OneBox, 5, 1),
        (0, None, 6, 1), (0, OneBox, 7, 2), (0, Loop, 9, 1), (0, None, 10, 1),
    };
    Expect(runs.SequenceEqual(expected),
        $"runs by clip state: got {string.Join(", ", runs)}, expected {string.Join(", ", expected)}");

    // The document's own bit has no part in this cut.
    var unclipped = ClipRunsOf(new[] { N, N }, new float[] { 50, 10 }, documentClip: None);
    Expect(unclipped.SequenceEqual(new[] { (Cls, None, 0, 1), (Cls, OneBox, 1, 1) }),
        $"the document's bit changed the runs: {string.Join(", ", unclipped)}");

    // A lit painter's glyph runs take the clip state as well.
    var lit = ClipRunsOf(new[] { N, G, G }, new float[] { 50, 50, 10 }, c: MaterialClass.LitOpaque);
    Expect(lit.SequenceEqual(new[] { (0, None, 1, 1), (0, OneBox, 2, 1) }),
        $"a lit painter's glyph runs: {string.Join(", ", lit)}");
});

Check("the general program takes the loop for an instance with one clip box", () =>
{
    // A kind that this build does not know draws with the general program, whose
    // vertex stage has no storage buffer left for the clip boxes.
    var unknown = (PaintKindTag)9;
    var runs = ClipRunsOf(new[] { unknown, unknown, N, G }, new float[] { 50, 10, 10, 10 });
    Expect(
        runs.SequenceEqual(new[] { (Cls, None, 0, 1), (Cls, Loop, 1, 1), (Cls, OneBox, 2, 1), (0, OneBox, 3, 1) }),
        $"an unknown kind, a solid and a glyph: got {string.Join(", ", runs)}");
});

Check("the same frame cut again with a larger edge width takes the clip code", () =>
{
    var kinds = new[] { N };
    // 2 inside the box: on the limit with a width of 1, and past it with 1.5.
    var at = new float[] { 12 };
    var narrow = ClipRunsOf(kinds, at, edge: 1.0f);
    var wide = ClipRunsOf(kinds, at, edge: 1.5f);
    Expect(narrow.SequenceEqual(new[] { (Cls, None, 0, 1) }), $"at a width of 1: {string.Join(", ", narrow)}");
    Expect(wide.SequenceEqual(new[] { (Cls, OneBox, 0, 1) }), $"at a width of 1.5: {string.Join(", ", wide)}");
});

/// The gradient rows that a `CutCase` names by its type: one row for each of the
/// four types, then one whose type is no gradient's.
var TypeRows = GradientRows(
    0, (float)GradientKind.Linear, (float)GradientKind.Radial, (float)GradientKind.Angular,
    (float)GradientKind.Diamond, 7f);

/// The packed arrays of a frame of `cases`, each a 4 by 4 instance that lies inside
/// its clip boxes or that each of them cuts.
(uint[] Paint, int[] Atlas, CutInputs Inputs) FrameOf(CutCase[] cases)
{
    var paint = PaintOf(cases.Select(x => x.Kind).ToArray());
    for (var i = 0; i < cases.Length; i++)
    {
        if (cases[i].Kind == Gr)
        {
            paint[i * 4 + 1] = (uint)cases[i].Type;
        }
        paint[i * 4 + 2] = 0u;
        paint[i * 4 + 3] = (uint)cases[i].Boxes;
    }
    var placed = cases.SelectMany(x => new float[] { x.Inside ? 50 : 10, 40, 4, 4 }).ToArray();
    var inputs = new CutInputs(
        placed,
        cases.SelectMany(x => Radii(1, x.Radius)).ToArray(),
        new float[cases.Length * 4],
        placed,
        Array.Empty<float>(),
        ClipBoxOf().Concat(ClipBoxOf()).ToArray(),
        TypeRows,
        0,
        1.0f);
    return (paint, cases.Select(x => x.Atlas).ToArray(), inputs);
}

/// The runs `DrawRouting.CutRuns` cuts from `cases`, in a painter with two atlases.
/// The document's clip state is the loop unless one is given. Without `most` the
/// bound is the default of `CutRuns`, which is the one that the painter uses.
KeyedRun[] CutOf(
    CutCase[] cases,
    MaterialClass c = MaterialClass.UnlitOverlay,
    bool general = false,
    int? most = null,
    OrderedClip document = OrderedClip.Loop)
{
    var (paint, atlas, inputs) = FrameOf(cases);
    // Seeded with a run that no frame has, so a cut that does not clear the list
    // fails.
    var into = new List<KeyedRun> { new KeyedRun(99, OrderedProgram.Stroke, OrderedClip.Loop, 99, 99) };
    if (most is { } bound)
    {
        DrawRouting.CutRuns(paint, atlas, inputs, document, cases.Length, 2, c, into, general, bound);
    }
    else
    {
        DrawRouting.CutRuns(paint, atlas, inputs, document, cases.Length, 2, c, into, general);
    }
    return into.ToArray();
}

string Listed(IEnumerable<KeyedRun> runs)
{
    return string.Join(", ", runs.Select(r => (r.Key, r.Program, r.Clip, r.Offset, r.Count)));
}

void ExpectRuns(string frame, KeyedRun[] got, params KeyedRun[] expected)
{
    Expect(got.SequenceEqual(expected),
        $"{frame}: got {got.Length} run(s) {Listed(got)}, expected {expected.Length}: {Listed(expected)}");
}

/// `length` instances that take the entries of `cases` in turn.
CutCase[] InTurn(int length, params CutCase[] cases)
{
    return Enumerable.Range(0, length).Select(i => cases[i % cases.Length]).ToArray();
}

var Rounded = new CutCase(N);
var SquareBox = new CutCase(N, Radius: 0);
var Outline = new CutCase(St);
var Label = new CutCase(G, Atlas: 0);
var CutLabel = new CutCase(G, Atlas: 0, Boxes: 1, Inside: false);

Check("a frame whose cut by material key has as many runs keeps its programs above the bound", () =>
{
    // Each row of a list is a solid and its label. The cut by material key has 66
    // runs too, so it would save no draw.
    var rows = InTurn(66, Rounded, Label);
    ExpectRuns(
        "33 rows of a solid and a label", CutOf(rows),
        Enumerable.Range(0, 66).Select(i => i % 2 == 0
            ? new KeyedRun(Cls, OrderedProgram.Solid, None, i, 1)
            : new KeyedRun(0, OrderedProgram.General, None, i, 1)).ToArray());

    // One more clip state inside the last run of glyphs: 67 runs against 66.
    ExpectRuns(
        "the same with one clip state more", CutOf(rows.Append(CutLabel).ToArray()),
        Enumerable.Range(0, 66).Select(i => i % 2 == 0
            ? new KeyedRun(Cls, OrderedProgram.General, Loop, i, 1)
            : new KeyedRun(0, OrderedProgram.General, Loop, i, i == 65 ? 2 : 1)).ToArray());
});

Check("sixty-four runs keep their programs, whatever the cut by material key has", () =>
{
    ExpectRuns(
        "64 alternating solids and strokes", CutOf(InTurn(64, Rounded, Outline)),
        Enumerable.Range(0, 64).Select(i => new KeyedRun(
            Cls, i % 2 == 0 ? OrderedProgram.Solid : OrderedProgram.Stroke, None, i, 1)).ToArray());
});

Check("past the bound, square solids join the rounded ones before the kinds are given up", () =>
{
    // The run that rejects the full cut is the last instance of the first frame.
    foreach (var length in new[] { 65, 100 })
    {
        ExpectRuns(
            $"{length} alternating square and rounded solids", CutOf(InTurn(length, SquareBox, Rounded)),
            new KeyedRun(Cls, OrderedProgram.Solid, None, 0, length));
    }

    // Runs that are not merged keep their program and clip state, before the
    // rejection and after it.
    var clipped = new CutCase(N, Radius: 0, Boxes: 1, Inside: false);
    var frame = new[] { Outline, clipped }
        .Concat(InTurn(65, SquareBox, Rounded))
        .Concat(new[] { clipped, Label, Outline })
        .ToArray();
    ExpectRuns(
        "a stroke, a clipped square, squares and rounded, a clipped square, a label and a stroke", CutOf(frame),
        new KeyedRun(Cls, OrderedProgram.Stroke, None, 0, 1),
        new KeyedRun(Cls, OrderedProgram.Solid, OneBox, 1, 1),
        new KeyedRun(Cls, OrderedProgram.Solid, None, 2, 65),
        new KeyedRun(Cls, OrderedProgram.Solid, OneBox, 67, 1),
        new KeyedRun(0, OrderedProgram.General, None, 68, 1),
        new KeyedRun(Cls, OrderedProgram.Stroke, None, 69, 1));
});

Check("past the bound, alternating gradient types take the general program and the document's clip state", () =>
{
    var linear = new CutCase(Gr, Type: (int)GradientKind.Linear);
    var radial = new CutCase(Gr, Type: (int)GradientKind.Radial);
    foreach (var document in new[] { None, Loop })
    {
        ExpectRuns(
            "65 alternating linear and radial gradients", CutOf(InTurn(65, linear, radial), document: document),
            new KeyedRun(Cls, OrderedProgram.General, document, 0, 65));
    }

    // Clip states that alternate count towards the bound as kinds do.
    var clipped = new CutCase(N, Boxes: 1, Inside: false);
    ExpectRuns(
        "65 solids that a box cuts in turn", CutOf(InTurn(65, Rounded, clipped)),
        new KeyedRun(Cls, OrderedProgram.General, Loop, 0, 65));

    // The atlas still ends a run there.
    ExpectRuns(
        "the gradients, a glyph of each atlas and a solid",
        CutOf(InTurn(65, linear, radial)
            .Concat(new[] { Label, new CutCase(G, Atlas: 1), Rounded }).ToArray()),
        new KeyedRun(Cls, OrderedProgram.General, Loop, 0, 65),
        new KeyedRun(0, OrderedProgram.General, Loop, 65, 1),
        new KeyedRun(1, OrderedProgram.General, Loop, 66, 1),
        new KeyedRun(Cls, OrderedProgram.General, Loop, 67, 1));
});

Check("a frame that loses the full cut can lose the one with merged solids later", () =>
{
    // The first 70 instances are one run once their solids are merged. The strokes
    // and solids after them add one run each.
    CutCase[] Frame(int more)
    {
        return InTurn(70, SquareBox, Rounded).Concat(InTurn(more, Outline, Rounded)).ToArray();
    }

    ExpectRuns(
        "64 runs of merged solids and strokes", CutOf(Frame(63)),
        Enumerable.Range(0, 64).Select(i => i == 0
            ? new KeyedRun(Cls, OrderedProgram.Solid, None, 0, 70)
            : new KeyedRun(
                Cls, i % 2 == 0 ? OrderedProgram.Solid : OrderedProgram.Stroke, None, 69 + i, 1)).ToArray());

    // The run that rejects the second cut is the last instance, and then not.
    foreach (var more in new[] { 64, 80 })
    {
        ExpectRuns(
            $"squares and rounded, then {more} strokes and solids", CutOf(Frame(more)),
            new KeyedRun(Cls, OrderedProgram.General, Loop, 0, 70 + more));
    }
});

Check("a lit painter's node ends a glyph run in every cut", () =>
{
    // A lit painter's glyph runs differ in clip state alone, so its frame has the
    // full cut or the one by material key: the merge of the solids joins nothing.
    const MaterialClass Lit = MaterialClass.LitOpaque;
    ExpectRuns(
        "a glyph, a node and a glyph", CutOf(new[] { Label, Rounded, Label }, Lit),
        new KeyedRun(0, OrderedProgram.General, None, 0, 1),
        new KeyedRun(0, OrderedProgram.General, None, 2, 1));
    ExpectRuns(
        "the same, by material key", CutOf(new[] { Label, Rounded, Label }, Lit, general: true),
        new KeyedRun(0, OrderedProgram.General, Loop, 0, 1),
        new KeyedRun(0, OrderedProgram.General, Loop, 2, 1));

    // The node before the run that rejects the cut, and after it.
    foreach (var before in new[] { 33, 65 })
    {
        var frame = InTurn(before, Label, CutLabel).Append(Rounded)
            .Concat(InTurn(33, Label, CutLabel)).ToArray();
        ExpectRuns(
            $"{before} glyphs of alternating clip state, a node and 33 more", CutOf(frame, Lit),
            new KeyedRun(0, OrderedProgram.General, Loop, 0, before),
            new KeyedRun(0, OrderedProgram.General, Loop, before + 1, 33));
    }
});

Check("no instance, and nodes of a lit painter alone, give no run in any cut", () =>
{
    // A bound of 0 rejects a cut at its first run, and there is none.
    foreach (var general in new[] { false, true })
    {
        foreach (var most in new[] { DrawRouting.MostOrderedRuns, 0 })
        {
            foreach (var c in Enum.GetValues<MaterialClass>())
            {
                ExpectRuns($"an empty frame of {c}", CutOf(Array.Empty<CutCase>(), c, general, most));
            }
            ExpectRuns(
                "70 nodes of a lit painter",
                CutOf(InTurn(70, SquareBox, Rounded, Outline), MaterialClass.LitOpaque, general, most));
        }
    }
});

Check("a cut that is asked for by material key alone names the general program", () =>
{
    ExpectRuns(
        "one solid", CutOf(new[] { Rounded }, general: true),
        new KeyedRun(Cls, OrderedProgram.General, Loop, 0, 1));
    ExpectRuns(
        "a solid, a stroke, a label and a square", CutOf(
            new[] { Rounded, Outline, Label, SquareBox }, general: true, document: None),
        new KeyedRun(Cls, OrderedProgram.General, None, 0, 2),
        new KeyedRun(0, OrderedProgram.General, None, 2, 1),
        new KeyedRun(Cls, OrderedProgram.General, None, 3, 1));
});

Check("the walk equals three separate cuts and the rule", () =>
{
    // The material of a case, written from the case and not read from
    // `DrawRouting`. Null is an instance that the ordered path does not draw.
    (int Key, OrderedProgram Program, OrderedClip Clip)? MaterialOf(CutCase x, MaterialClass c)
    {
        var clip = x.Boxes == 0 || x.Inside ? None : x.Boxes == 1 ? OneBox : Loop;
        if (x.Kind == G && x.Atlas is 0 or 1)
        {
            return (x.Atlas, OrderedProgram.General, clip);
        }
        if (c != MaterialClass.UnlitOverlay)
        {
            return null;
        }
        var program = x.Kind switch
        {
            N => x.Radius == 0 ? OrderedProgram.Square : OrderedProgram.Solid,
            G => OrderedProgram.Solid,
            St => OrderedProgram.Stroke,
            Gr => x.Type switch
            {
                0 => OrderedProgram.Linear,
                1 => OrderedProgram.Radial,
                2 => OrderedProgram.Angular,
                3 => OrderedProgram.Diamond,
                _ => OrderedProgram.General,
            },
            _ => OrderedProgram.General,
        };
        return (Cls, program, program == OrderedProgram.General && clip == OneBox ? Loop : clip);
    }

    // One cut of a whole frame: a run is a longest stretch of one material.
    KeyedRun[] Cut((int Key, OrderedProgram Program, OrderedClip Clip)?[] materials)
    {
        var runs = new List<KeyedRun>();
        for (var start = 0; start < materials.Length;)
        {
            var end = start + 1;
            while (end < materials.Length && materials[end] == materials[start])
            {
                end++;
            }
            if (materials[start] is { } m)
            {
                runs.Add(new KeyedRun(m.Key, m.Program, m.Clip, start, end - start));
            }
            start = end;
        }
        return runs.ToArray();
    }

    var random = new Random(1504);
    var kinds = new[] { N, N, N, G, Gr, St, (PaintKindTag)9 };
    var radii = new[] { 0f, 0f, 4f, -1f, float.NaN };
    CutCase Any()
    {
        return new CutCase(
            kinds[random.Next(kinds.Length)], radii[random.Next(radii.Length)], random.Next(5), random.Next(3),
            random.Next(3) != 0, random.Next(4) - 1);
    }

    const int Frames = 20000;
    var results = new int[3];
    for (var f = 0; f < Frames; f++)
    {
        // A few cases for each frame, so that a material comes back in it.
        var palette = Enumerable.Range(0, random.Next(1, 6)).Select(_ => Any()).ToArray();
        var cases = Enumerable.Range(0, random.Next(41)).Select(_ => palette[random.Next(palette.Length)]).ToArray();
        var c = random.Next(4) == 0 ? MaterialClass.LitOpaque : MaterialClass.UnlitOverlay;
        var document = random.Next(2) == 0 ? None : Loop;
        var most = random.Next(1, 9);

        var full = cases.Select(x => MaterialOf(x, c)).ToArray();
        var cuts = new[]
        {
            Cut(full),
            Cut(full.Select(m => m is { Program: OrderedProgram.Square } s
                ? (s.Key, OrderedProgram.Solid, s.Clip) : m).ToArray()),
            Cut(full.Select(m => m is { } s
                ? (s.Key, OrderedProgram.General, document)
                : ((int, OrderedProgram, OrderedClip)?)null).ToArray()),
        };
        var bound = Math.Max(most, cuts[2].Length);
        var finest = Array.FindIndex(cuts, cut => cut.Length <= bound);
        results[finest]++;
        ExpectRuns(
            $"frame {f} of {c}, bound {most}, cut {"abc"[finest]}, [{string.Join("; ", cases)}]",
            CutOf(cases, c, most: most, document: document), cuts[finest]);
    }
    Expect(results.All(n => n >= 100), $"of {Frames} frames the three cuts gave {string.Join(", ", results)}");
});

Check("a second cut of a frame allocates nothing, whichever cut it takes", () =>
{
    var gradients = InTurn(
        80, new CutCase(Gr, Type: (int)GradientKind.Linear), new CutCase(Gr, Type: (int)GradientKind.Radial));
    foreach (var (name, cases, program) in new[]
    {
        ("the full cut", InTurn(40, Rounded, Outline), OrderedProgram.Solid),
        ("the cut with merged solids", InTurn(80, SquareBox, Rounded), OrderedProgram.Solid),
        ("the cut by material key", gradients, OrderedProgram.General),
    })
    {
        var (paint, atlas, inputs) = FrameOf(cases);
        var into = new List<KeyedRun>();
        void Again()
        {
            DrawRouting.CutRuns(
                paint, atlas, inputs, Loop, cases.Length, 2, MaterialClass.UnlitOverlay, into);
        }

        Again();
        var before = GC.GetAllocatedBytesForCurrentThread();
        Again();
        var allocated = GC.GetAllocatedBytesForCurrentThread() - before;
        Expect(allocated == 0, $"{name}: the second cut allocated {allocated} bytes");
        Expect(into[0].Program == program && into.Count == (cases.Length == 40 ? 40 : 1),
            $"the frame for {name} gives {Listed(into)}");
    }
});

Check("at an edge width below the least one, the frame is cut by material key alone", () =>
{
    // One node of each kind and a glyph inside the clip box, and a solid that
    // the box cuts.
    var kinds = new[] { N, Gr, St, G, N };
    var lefts = new float[] { 50, 50, 50, 50, 10 };
    List<KeyedRun> At(float edge, OrderedClip document, MaterialClass c = MaterialClass.UnlitOverlay)
    {
        var into = new List<KeyedRun>();
        CutClipped(into, kinds, lefts, edge, document, c);
        return into;
    }

    string Named(List<KeyedRun> runs)
    {
        return string.Join(", ", runs.Select(r => (r.Key, r.Program, r.Clip, r.Offset, r.Count)));
    }

    // The value that `docs/design/unity-csharp-host.md` records, written here and
    // not read from the constant. A larger one would send the frames of a host with
    // small document units to the general program. One near 1e-5 would let the
    // painter keep a bound width of 0.
    const float Least = 1e-4f;
    Expect(DrawRouting.LeastEdgeWidth == Least,
        $"LeastEdgeWidth is {DrawRouting.LeastEdgeWidth:R}, not the recorded {Least:R}");

    // 5e-6 is above zero, and Unity's comparison of the bound scalars does not
    // tell it from 0. The last one is the largest `float` below the limit.
    foreach (var edge in new[] { 0f, -1f, float.NaN, 5e-6f, MathF.BitDecrement(Least) })
    {
        foreach (var document in new[] { None, Loop })
        {
            var runs = At(edge, document);
            Expect(runs.All(r => r.Program == OrderedProgram.General),
                $"at an edge width of {edge:R} a run does not name General: {Named(runs)}");
            Expect(runs.All(r => r.Clip == document),
                $"at an edge width of {edge:R} a run does not have the document's {document}: {Named(runs)}");
            // The nodes before the glyph join, whatever their kinds.
            Expect(
                runs.Select(r => (r.Key, r.Offset, r.Count))
                    .SequenceEqual(new[] { (Cls, 0, 3), (0, 3, 1), (Cls, 4, 1) }),
                $"at an edge width of {edge:R} the runs are {Named(runs)}");
        }
    }

    // The limit itself keeps the program of each kind and the state of each
    // instance. Each names one clip box, and so small a width is too little margin
    // at these coordinates to leave the box out, so each state is the one-box one
    // and never the document's.
    foreach (var document in new[] { None, Loop })
    {
        ExpectRuns(
            $"the least edge width in a document of state {document}", At(Least, document).ToArray(),
            new KeyedRun(Cls, OrderedProgram.Solid, OneBox, 0, 1),
            new KeyedRun(Cls, OrderedProgram.Linear, OneBox, 1, 1),
            new KeyedRun(Cls, OrderedProgram.Stroke, OneBox, 2, 1),
            new KeyedRun(0, OrderedProgram.General, OneBox, 3, 1),
            new KeyedRun(Cls, OrderedProgram.Solid, OneBox, 4, 1));
    }
});

Check("a frame after one with an edge width of zero has its kind programs again", () =>
{
    // One list, as the painter keeps one.
    var kinds = new[] { N, Gr, St, G, N };
    var lefts = new float[] { 50, 50, 50, 50, 10 };
    var into = new List<KeyedRun>();
    KeyedRun[] At(float edge)
    {
        CutClipped(into, kinds, lefts, edge, Loop, MaterialClass.UnlitOverlay);
        return into.ToArray();
    }

    var before = At(1f);
    var between = At(0f);
    var after = At(1f);
    Expect(before.Where(r => r.Key == Cls).All(r => r.Program != OrderedProgram.General),
        "at a width of 1 a node's run names General");
    Expect(between.All(r => r.Program == OrderedProgram.General),
        "at a width of 0 a run names the program of one kind");
    Expect(after.SequenceEqual(before), "a width of 1 after a width of 0 gives other runs than before it");
});

Check("at an edge width of zero a lit painter's cut glyph takes the document's clip state", () =>
{
    // The second glyph is cut by exactly one box.
    var kinds = new[] { N, G, G };
    var lefts = new float[] { 50, 50, 10 };
    foreach (var document in new[] { None, Loop })
    {
        var runs = ClipRunsOf(kinds, lefts, edge: 0f, documentClip: document, c: MaterialClass.LitOpaque);
        Expect(runs.SequenceEqual(new[] { (0, document, 1, 2) }),
            $"a lit painter's glyph runs at a width of 0: {string.Join(", ", runs)}, not {document}");
    }
});

Check("a stroke is drawn with the 24 vertices of its ring, and every other program draws a quad", () =>
{
    foreach (var program in Enum.GetValues<OrderedProgram>())
    {
        var expected = program == OrderedProgram.Stroke ? 24 : 6;
        Expect(DrawRouting.VerticesOf(program) == expected,
            $"{program} draws {DrawRouting.VerticesOf(program)} vertices per instance, not {expected}");
    }
});

Check("an overlay painter has a class material per program and clip state it draws with, and a lit one has one", () =>
{
    // Every material has its own index, and the index says which it is.
    var programs = Enum.GetValues<OrderedProgram>();
    var clips = Enum.GetValues<OrderedClip>();
    var indices = new List<int>();
    foreach (var program in programs)
    {
        foreach (var clip in clips)
        {
            // The general program has no material for one box.
            if (program == OrderedProgram.General && clip == OrderedClip.OneBox)
            {
                continue;
            }
            var at = DrawRouting.ClassMaterialAt(program, clip);
            indices.Add(at);
            Expect(DrawRouting.ProgramAt(at) == program && DrawRouting.ClassClipAt(at) == clip,
                $"class material {at} is not the one of {program} and {clip}");
        }
    }
    Expect(indices.OrderBy(i => i).SequenceEqual(Enumerable.Range(0, 23)),
        $"the class materials have the indices {string.Join(", ", indices)}");

    // Asked for it, the lookup answers with the loop, which is right for every
    // instance.
    Expect(
        DrawRouting.ClassMaterialAt(OrderedProgram.General, OrderedClip.OneBox)
            == DrawRouting.ClassMaterialAt(OrderedProgram.General, OrderedClip.Loop),
        "the general program's material for one box is not the one with the loop");

    var texts = new List<int>();
    foreach (var atlas in new[] { 0, 1, 2 })
    {
        foreach (var clip in clips)
        {
            var at = DrawRouting.TextMaterialAt(atlas, clip);
            texts.Add(at);
            Expect(DrawRouting.AtlasAt(at) == atlas && DrawRouting.TextClipAt(at) == clip,
                $"text material {at} is not the one of atlas {atlas} and {clip}");
        }
    }
    Expect(texts.OrderBy(i => i).SequenceEqual(Enumerable.Range(0, DrawRouting.TextMaterials(3))),
        $"the text materials of three atlases have the indices {string.Join(", ", texts)}");

    Expect(DrawRouting.TextMaterials(1) == 3, "an atlas does not have three text materials");
    Expect(DrawRouting.ClassMaterials(MaterialClass.UnlitOverlay) == 23,
        "an overlay painter does not have two general class materials and three for each other program");
    Expect(DrawRouting.ClassMaterials(MaterialClass.LitOpaque) == 1, "an opaque lit painter has a kind material");
    Expect(DrawRouting.ClassMaterials(MaterialClass.LitCutout) == 1, "a cutout lit painter has a kind material");
    // A lit painter's one material is the first, whatever the document clips.
    Expect(DrawRouting.ProgramAt(0) == OrderedProgram.General, "the first class material is not a general one");
});

Check("a lit painter's glyph runs are cut around its nodes, and its nodes cut none", () =>
{
    // Nodes take BatchRendererGroup, so each one ends a glyph run. The second
    // run starts at instance 5, after the two nodes — a run's start that
    // stayed behind when a node ended nothing would name instance 3.
    var kinds = new[] { N, G, G, N, N, G, G, N };
    var atlas = new[] { -1, 0, 0, -1, -1, 0, 1, -1 };
    var lit = RunsOf(kinds, atlas, 8, 2, MaterialClass.LitOpaque);
    var expected = new[] { (0, 1, 2), (0, 5, 1), (1, 6, 1) };
    Expect(Same(lit, expected), $"lit runs: got {Shown(lit)}, expected {Shown(expected)}");
    var cutout = RunsOf(kinds, atlas, 8, 2, MaterialClass.LitCutout);
    Expect(Same(cutout, expected), $"cutout runs: got {Shown(cutout)}, expected {Shown(expected)}");

    // **A lit glyph whose atlas fell out of step draws on neither path**: it
    // would map to the lit class material, which has no procedural variant.
    var stray = RunsOf(new[] { G, G }, new[] { 0, 5 }, 2, 1, MaterialClass.LitOpaque);
    var one = new[] { (0, 0, 1) };
    Expect(Same(stray, one), $"a stray lit glyph: got {Shown(stray)}, expected {Shown(one)}");
    Expect(
        DrawRouting.OrderedKeyOf(PaintOf(G), new[] { -1 }, Unclipped(Radii(1, 4)), 0, 1, MaterialClass.LitOpaque).Key
            == DrawRouting.NotOrdered,
        "a lit glyph with no atlas resolves to a material on the ordered path");
});

Check("a lit painter's node never takes a text material, whatever atlas it carries", () =>
{
    // **The path guard decides before the atlas is read.** Every node the
    // packer writes has atlas -1, so only a fixture that gives a node a valid
    // atlas can tell a guard that is there from one that is not.
    Expect(
        DrawRouting.OrderedKeyOf(PaintOf(N), new[] { 0 }, Unclipped(Radii(1, 4)), 0, 2, MaterialClass.LitOpaque).Key
            == DrawRouting.NotOrdered,
        "a lit painter's node with atlas 0 resolves to a material on the ordered path");
    Expect(
        DrawRouting.OrderedKeyOf(PaintOf(N), new[] { 1 }, Unclipped(Radii(1, 4)), 0, 2, MaterialClass.LitCutout).Key
            == DrawRouting.NotOrdered,
        "a lit cutout painter's node with atlas 1 resolves to a material on the ordered path");
    // **An overlay painter's node takes the class material whatever its atlas
    // says**: only a glyph reads the atlas.
    Expect(
        DrawRouting.OrderedKeyOf(PaintOf(N), new[] { 0 }, Unclipped(Radii(1, 4)), 0, 2, MaterialClass.UnlitOverlay).Key == Cls,
        "an overlay painter's node with atlas 0 resolves to a text material");
    var runs = RunsOf(new[] { N, G, N }, new[] { 0, 0, 1 }, 3, 2, MaterialClass.LitOpaque);
    var expected = new[] { (0, 1, 1) };
    Expect(Same(runs, expected),
        $"a lit painter's nodes with atlases: got {Shown(runs)}, expected {Shown(expected)}");
});

Check("an atlas exactly at the material count is the class material, not an index", () =>
{
    // Two text materials: indices 0 and 1 are materials, 2 is one past the end.
    var paint = PaintOf(G);
    Expect(DrawRouting.OrderedKeyOf(paint, new[] { 1 }, Unclipped(Radii(1, 4)), 0, 2, MaterialClass.UnlitOverlay).Key == 1,
        "the last text material's atlas does not resolve to itself");
    Expect(DrawRouting.OrderedKeyOf(paint, new[] { 2 }, Unclipped(Radii(1, 4)), 0, 2, MaterialClass.UnlitOverlay).Key == Cls,
        "an atlas equal to the material count resolves to an index past the array");
    Expect(DrawRouting.OrderedKeyOf(paint, new[] { 2 }, Unclipped(Radii(1, 4)), 0, 2, MaterialClass.LitOpaque).Key
            == DrawRouting.NotOrdered,
        "a lit glyph with an atlas equal to the material count is drawn");
    var runs = RunsOf(new[] { G, G }, new[] { 1, 2 }, 2, 2, MaterialClass.UnlitOverlay);
    var expected = new[] { (1, 0, 1), (Cls, 1, 1) };
    Expect(Same(runs, expected), $"at the bound: got {Shown(runs)}, expected {Shown(expected)}");
});

Check("the ordered buffer grows only when it is short, by doubling from the larger of its capacity and 64", () =>
{
    // 0 means keep the buffer. A missing buffer (capacity 0) is always allocated.
    var cases = new[]
    {
        (Current: 0, Wanted: 0, Expect: 64),
        (Current: 0, Wanted: 1, Expect: 64),
        (Current: 0, Wanted: 64, Expect: 64),
        (Current: 0, Wanted: 65, Expect: 128),
        (Current: 64, Wanted: 0, Expect: 0),
        (Current: 64, Wanted: 64, Expect: 0),
        (Current: 64, Wanted: 65, Expect: 128),
        (Current: 64, Wanted: 128, Expect: 128),
        (Current: 64, Wanted: 129, Expect: 256),
        (Current: 128, Wanted: 100, Expect: 0),
        (Current: 100, Wanted: 100, Expect: 0),
        (Current: 100, Wanted: 101, Expect: 200),
    };
    foreach (var c in cases)
    {
        var got = DrawRouting.OrderedCapacity(c.Current, c.Wanted);
        Expect(got == c.Expect,
            $"OrderedCapacity({c.Current}, {c.Wanted}) = {got}, expected {c.Expect}");
    }
});

Check("an ordered row is the five streams' bits in DsInstance order, for the rows asked for", () =>
{
    Expect(DrawRouting.OrderedRowWords == 20, "a row is not twenty words");

    // Three instances, every word distinct, floats that a value cast would
    // truncate.
    float[] Stream(int stream)
    {
        var a = new float[12];
        for (var i = 0; i < 12; i++)
        {
            a[i] = 1000f * stream + i + 0.5f;
        }
        return a;
    }

    var paint = new uint[12];
    for (var i = 0; i < 12; i++)
    {
        paint[i] = 0x80000000u + (uint)i;
    }
    float[][] f = { Stream(1), Stream(2), Stream(3), Stream(4) };

    var staging = new uint[3 * 20];
    Array.Fill(staging, 0xDEADBEEFu);
    DrawRouting.InterleaveRows(f[0], f[1], f[2], f[3], paint, staging, 1, 2);

    for (var k = 0; k < 20; k++)
    {
        Expect(staging[k] == 0xDEADBEEFu, $"row 0 was written at word {k} though only rows 1 and 2 were asked for");
    }
    for (var i = 1; i < 3; i++)
    {
        for (var s = 0; s < 5; s++)
        {
            for (var k = 0; k < 4; k++)
            {
                var want = s < 4
                    ? unchecked((uint)BitConverter.SingleToInt32Bits(f[s][i * 4 + k]))
                    : paint[i * 4 + k];
                var got = staging[i * 20 + s * 4 + k];
                Expect(got == want,
                    $"row {i} stream {s} word {k}: got 0x{got:X8}, expected 0x{want:X8}");
            }
        }
    }
});

Check("the painter registry subscribes on the first painter and unsubscribes on the last", () =>
{
    var registry = new PainterRegistry<object>();
    var a = new object();
    var b = new object();

    Expect(registry.Add(a), "the first painter does not subscribe the pass");
    Expect(!registry.Add(b),
        "a second painter subscribes the pass again, so every run would be drawn twice");
    Expect(!registry.Add(a), "registering a painter twice subscribes the pass again");
    Expect(!registry.Add(null), "a null painter subscribes the pass");
    Expect(registry.Count == 2 && ReferenceEquals(registry[0], a) && ReferenceEquals(registry[1], b),
        $"the registry does not hold each painter once, in registration order: {registry.Count}");

    Expect(!registry.Remove(b),
        "removing one of two painters unsubscribes the pass, so the other stops drawing");
    Expect(!registry.Remove(b), "removing a painter that is not registered unsubscribes the pass");
    Expect(registry.Remove(a), "removing the last painter does not unsubscribe the pass");
    Expect(registry.Count == 0, "the registry is not empty after the last painter left");
    Expect(!registry.Remove(a),
        "removing a painter from an empty registry unsubscribes the pass a second time");
    Expect(!new PainterRegistry<object>().Remove(a),
        "removing a painter that was never registered from a fresh registry unsubscribes the pass");

    Expect(registry.Add(b), "the first painter after the last left does not subscribe again");
    registry.Clear();
    Expect(registry.Count == 0, "a reset leaves a painter registered");
    Expect(registry.Add(a), "the first painter after a reset does not subscribe");
});

#if DASHSCENE_DEMO_PRODUCER
Check("every showcase scene names itself, and an index past the end names nothing", () =>
{
    Expect(DemoScenes.Count > 0, "the library carries no showcase scene at all");

    for (var i = 0; i < DemoScenes.Count; i++)
    {
        Expect(DemoScenes.Name(i).Length > 0, $"scene {i} reports no name");
        Expect(DemoScenes.Summary(i).Length > 0, $"scene {i} reports no summary");
    }

    // **The one answer a caller cannot mistake for a name.** Without this the
    // string reader passes over a producer that returns a fixed buffer length
    // for every index, and the readout would name a scene that does not exist.
    Expect(
        DemoScenes.Name(DemoScenes.Count).Length == 0,
        "an index one past the end reported a name");
});

Check("the producer builds a scene, and the shipped calls then work over it", () =>
{
    using var runtime = new DashsceneRuntime();

    // **A pulse before a build is refused rather than ignored.** The producer
    // holds which scene was installed, so a pulse against a runtime that has
    // none has no script to run — and answering `Ok` would leave a host
    // believing its animation was running.
    try
    {
        runtime.PulseDemoScene(1);
        throw new Exception("a pulse succeeded before any scene was built");
    }
    catch (DashsceneException e)
    {
        Expect(e.Status == DsStatus.NoDocument, $"status was {e.Status}");
    }

    runtime.BuildDemoScene(0, 1280, 800);
    runtime.Tick(0.016f);

    using var lease = runtime.AcquireFrame();

    // The whole point of building through the seam rather than beside it: after
    // it, the SHIPPED calls behave as they do over a loaded document.
    Expect(lease.Frame.Rects.CountAsLong > 0, "the built scene committed no rects");

    // **The scene's own solver carries a typesetter and its sheets**, which the
    // untexted `.dsb` load path's does not (issue #863). If that stopped being true the
    // scenes would lay out with collapsed text boxes and shade no glyphs, and
    // nothing else here would say so.
    Expect(
        lease.Frame.GlyphRuns.CountAsLong > 0,
        "the built scene staged no glyph runs — has the producer stopped installing "
        + "the showcase solver, or its atlases?");

    lease.MarkDrawn();
});

Check("the pulse and the variant switch reach the scene through the seam", () =>
{
    using var runtime = new DashsceneRuntime();

    // The scene that declares a variant set is the one this exercises, so find
    // it by asking rather than by hard-coding an ordinal that the corpus can
    // reorder.
    var switched = -1;
    for (var i = 0; i < DemoScenes.Count && switched < 0; i++)
    {
        runtime.BuildDemoScene(i, 1280, 800);
        if (runtime.RunDemoAction())
        {
            switched = i;
        }
    }

    Expect(
        switched >= 0,
        "no showcase scene declares a variant set, so nothing here drives `SceneAction` "
        + "and the demonstration's space bar is bound to nothing");

    // A pulse stages; the tick commits. Both must survive the switch that just
    // ran against the same arena.
    runtime.PulseDemoScene(1);
    runtime.Tick(0.016f);

    using var lease = runtime.AcquireFrame();
    Expect(lease.Frame.Rects.CountAsLong > 0, "the scene committed no rects after a switch");
    lease.MarkDrawn();
});

Check("a commit's dirty rects repack into their spans, and every row that moved is in a range", () =>
{
    using var runtime = new DashsceneRuntime();

    // Scene 0 is `surfaces`, whose scripted phase drives one signal to either
    // end of its range: a width that reflows a row and a panel that slides.
    // Geometry moves and the node set does not, which is the commit shape the
    // partial path exists for.
    runtime.BuildDemoScene(0, 1280, 800);
    runtime.Tick(0.016f);
    var atlases = runtime.ReadAtlases();

    var packer = new FramePacker();
    float[] quad;
    float[] corners;
    float[] shade;
    float[] pivot;
    uint[] paint;
    int packed;

    using (var first = runtime.AcquireFrame())
    {
        packer.Pack(first.Frame, MaterialClass.UnlitOverlay, atlases);
        Expect(!packer.LastPackWasPartial, "the first pack of a document holds no previous commit");
        packed = packer.InstanceCount;
        Expect(packed > 0, "the scene packed no instances, so nothing below compares anything");

        // The rows as they stand on the device after the first commit, so the
        // check below can ask which of them the second commit moved. Copied
        // because the packer's arrays are rewritten in place, which is the
        // whole point of the path under test.
        quad = packer.Quad.Take(packed * 4).ToArray();
        corners = packer.Corners.Take(packed * 4).ToArray();
        shade = packer.Shade.Take(packed * 4).ToArray();
        pivot = packer.Pivot.Take(packed * 4).ToArray();
        paint = packer.Paint.Take(packed * 4).ToArray();
        first.MarkDrawn();
    }

    runtime.PulseDemoScene(1);
    Expect(runtime.Tick(0.016f), "the pulse committed nothing, so there is no second commit");

    using (var second = runtime.AcquireFrame())
    {
        var frame = second.Frame;
        Expect(
            frame.Dirty.CountAsLong > 0,
            "the commit after a pulse named no dirty rect, so the partial path cannot be reached");

        // Read BEFORE the pack, from the spans the FIRST commit left: how many
        // rows the dirty rects hold between them. Comparing this against the
        // coalesced ranges' total is what says the coalescing neither dropped a
        // span nor counted one twice.
        var dirty = FrameRows.Of<uint>(frame.Dirty);
        var spanned = 0;
        for (var d = 0; d < dirty.Length; d++)
        {
            spanned += packer.Spans.Of((int)dirty[d]).Count;
        }

        packer.Pack(frame, MaterialClass.UnlitOverlay, atlases);

        Expect(
            packer.LastPackWasPartial,
            "the commit after a pulse changed no rect's instance count, so it is a partial pack");
        Expect(
            packer.InstanceCount == packed,
            $"a partial pack moves no row: {packed} instances became {packer.InstanceCount}");

        var ranged = 0;
        foreach (var range in packer.DirtyRanges)
        {
            Expect(
                range.Offset >= 0 && range.Count > 0 && range.Offset + range.Count <= packed,
                $"the range [{range.Offset}, {range.Offset + range.Count}) is outside the "
                + $"{packed} rows this frame has");
            ranged += range.Count;
        }

        Expect(
            ranged == spanned,
            $"the coalesced ranges carry {ranged} rows and the dirty rects' spans hold {spanned}");

        // **The assertion the whole path rests on**, and the one
        // `dashscene-gpu` makes as a debug assertion for the same reason: a row
        // that changed and that no range names is a stale instance on the
        // device — the wrong picture this optimisation can produce, and the one
        // no golden catches, because every golden is drawn from a full pack.
        for (var row = 0; row < packed; row++)
        {
            var moved = false;
            for (var w = row * 4; w < row * 4 + 4 && !moved; w++)
            {
                moved = quad[w] != packer.Quad[w]
                        || corners[w] != packer.Corners[w]
                        || shade[w] != packer.Shade[w]
                        || pivot[w] != packer.Pivot[w]
                        || paint[w] != packer.Paint[w];
            }

            if (!moved)
            {
                continue;
            }

            var covered = false;
            foreach (var range in packer.DirtyRanges)
            {
                covered |= row >= range.Offset && row < range.Offset + range.Count;
            }

            Expect(
                covered,
                $"instance row {row} changed between the two commits and no dirty range names "
                + $"it, so the device would keep the first commit's row. Ranges: "
                + $"{Shown(packer.DirtyRanges)}");
        }

        // And the rows themselves are what a full pack of this very commit
        // would have written. Not the same question as the one above: that one
        // asks whether the ranges cover what moved, this one asks whether what
        // was written into them is right.
        var whole = new FramePacker();
        whole.Pack(frame, MaterialClass.UnlitOverlay, atlases);
        Expect(
            !whole.LastPackWasPartial && whole.InstanceCount == packer.InstanceCount,
            $"a fresh packer over the same commit produced {whole.InstanceCount} instances "
            + $"against the partial pack's {packer.InstanceCount}");

        for (var w = 0; w < packed * 4; w++)
        {
            Expect(
                whole.Quad[w] == packer.Quad[w]
                && whole.Corners[w] == packer.Corners[w]
                && whole.Shade[w] == packer.Shade[w]
                && whole.Pivot[w] == packer.Pivot[w]
                && whole.Paint[w] == packer.Paint[w],
                $"word {w} of instance row {w / 4} differs between the partial pack and a full "
                + "pack of the same commit");
        }

        for (var row = 0; row < packed; row++)
        {
            Expect(
                whole.InstanceAtlas[row] == packer.InstanceAtlas[row],
                $"instance row {row} samples atlas {packer.InstanceAtlas[row]} after a partial "
                + $"pack and {whole.InstanceAtlas[row]} after a full one, so it would draw with "
                + "the wrong material");
        }

        // Story #1446's carry-forward, asserted against a full pack of the same
        // commit rather than against the value it was copied from — which would
        // pin the assignment and nothing else.
        Expect(
            whole.Diagnostics.Equals(packer.Diagnostics),
            $"a partial pack carries the last full pack's report forward, and a full pack of "
            + $"this commit reports {whole.Diagnostics.Flags} over "
            + $"{whole.Diagnostics.AffectedRects} rect(s) against the carried "
            + $"{packer.Diagnostics.Flags} over {packer.Diagnostics.AffectedRects}");

        second.MarkDrawn();
    }
});

Check("a replaced document and a skipped generation are both packed whole", () =>
{
    // Two of the packer's five refusals that the drives above do not reach.
    // Both are cases where the spans are stated over rect indices this commit
    // does not use, or over a commit the arrays never held.
    using var runtime = new DashsceneRuntime();
    runtime.BuildDemoScene(0, 1280, 800);
    runtime.Tick(0.016f);
    var atlases = runtime.ReadAtlases();

    var packer = new FramePacker();
    using (var first = runtime.AcquireFrame())
    {
        packer.Pack(first.Frame, MaterialClass.UnlitOverlay, atlases);
        first.MarkDrawn();
    }

    // **A skipped generation.** Two pulses and two ticks, one pack: the frame
    // the packer is handed is two commits past the one its spans describe, and
    // the dirty set of the second says nothing about the first.
    runtime.PulseDemoScene(1);
    Expect(runtime.Tick(0.016f), "the first pulse committed nothing");
    runtime.PulseDemoScene(2);
    Expect(runtime.Tick(0.016f), "the second pulse committed nothing");

    using (var skipped = runtime.AcquireFrame())
    {
        Expect(
            skipped.Frame.Dirty.CountAsLong > 0,
            "the skipped-generation frame names no dirty rect, so the refusal below could be "
            + "the empty-set clause rather than the generation one");
        packer.Pack(skipped.Frame, MaterialClass.UnlitOverlay, atlases);
        Expect(
            !packer.LastPackWasPartial,
            "a commit two generations past the one the arrays hold is packed whole: its dirty "
            + "set is stated against a commit this packer never saw");
        skipped.MarkDrawn();
    }

    // **A replaced document.** The rect indices the spans are stated over do
    // not name what they named, whatever the counts happen to be.
    runtime.BuildDemoScene(0, 1280, 800);
    runtime.Tick(0.016f);

    using (var replaced = runtime.AcquireFrame())
    {
        Expect(
            replaced.Frame.DocumentReplacedFlag,
            "a fresh build did not report a replacement, so the refusal below would be some "
            + "other clause");
        packer.Pack(replaced.Frame, MaterialClass.UnlitOverlay, atlases);
        Expect(
            !packer.LastPackWasPartial,
            "a commit that replaced the document is packed whole: the same rect index names a "
            + "different node on either side of it");
        replaced.MarkDrawn();
    }
});

Check("a commit that changes what the instance buffer holds is packed whole", () =>
{
    using var runtime = new DashsceneRuntime();

    // Scene 2 is `layout`, whose scripted phase takes the middle chip out of
    // the laid-out set and puts it back — a node that comes and goes, which is
    // the shape no dirty set can describe in place.
    runtime.BuildDemoScene(2, 1280, 800);
    runtime.Tick(0.016f);
    var atlases = runtime.ReadAtlases();

    var packer = new FramePacker();
    (int Offset, int Count)[] spans;

    using (var first = runtime.AcquireFrame())
    {
        packer.Pack(first.Frame, MaterialClass.UnlitOverlay, atlases);
        spans = Enumerable.Range(0, packer.Spans.RectCount)
            .Select(rect => (packer.Spans.Of(rect).Offset, packer.Spans.Of(rect).Count))
            .ToArray();
        Expect(spans.Length > 0, "the scene committed no rect");
        first.MarkDrawn();
    }

    // Phase 1 hides the middle chip; phase 0 put it there.
    runtime.PulseDemoScene(1);
    Expect(runtime.Tick(0.016f), "the pulse committed nothing");

    using (var second = runtime.AcquireFrame())
    {
        // **Read from a FRESH packer, not from the one under test.** A partial
        // pack leaves `Spans` holding the previous commit's, so asking the
        // packer under test what this commit's shape is would answer with the
        // shape it assumed — and this check would go quiet exactly when the
        // guard it stands over stops working.
        var whole = new FramePacker();
        whole.Pack(second.Frame, MaterialClass.UnlitOverlay, atlases);

        var moved = -1;
        if (whole.Spans.RectCount != spans.Length)
        {
            moved = spans.Length;
        }
        else
        {
            for (var rect = 0; rect < spans.Length && moved < 0; rect++)
            {
                if (whole.Spans.Of(rect).Count != spans[rect].Count)
                {
                    moved = rect;
                }
            }
        }

        Expect(
            moved >= 0,
            $"the pulse left every one of the {spans.Length} rects packing to the same number of "
            + "instances, so this check is asserting the whole path over a commit the partial "
            + "path would have served");

        packer.Pack(second.Frame, MaterialClass.UnlitOverlay, atlases);
        Expect(
            !packer.LastPackWasPartial,
            $"rect {moved} no longer packs to the number of instances its span holds, so no "
            + "range describes this commit — every row behind that rect has moved as well — "
            + "and it must be packed whole");

        second.MarkDrawn();
    }
});

#endif

// **The verdict, and it must come after EVERY check.** Story #1122 appended the
// packer checks below this block and then, while rewriting one of them, spliced
// the block itself away — so a failing check printed `FAIL` and the process
// exited 0. Both mistakes have the same shape: a gate's own verdict is not a
// section of the file, it is the last thing that runs.
if (failures.Count > 0)
{
    Console.Error.WriteLine($"ffi-check: {failures.Count} of {checks} checks failed");
    foreach (var failure in failures)
    {
        Console.Error.WriteLine($"  {failure}");
    }
    return 1;
}

// A gate that ran nothing passes and reports nothing, which is the hazard
// `package-compat`'s RefuseAnEmptyCompileSet closes for its compile set.
if (checks == 0)
{
    Console.Error.WriteLine("ffi-check: no checks ran");
    return 1;
}

Console.WriteLine($"ffi-check: {checks} checks passed");
return 0;

/// One instance of a frame for the checks of the three cuts. `Type` is a row of
/// `TypeRows`, and `Inside` says that no clip box cuts the instance.
internal readonly record struct CutCase(
    PaintKindTag Kind, float Radius = 4, int Type = 0, int Boxes = 0, bool Inside = true, int Atlas = -1);
