# House style: follow driftsys/git-std, driftsys/upskill, driftsys/markspec conventions

    status   accepted
    date     2026-07-11 — git-std dogfooding and the docs/ taxonomy confirmed
             2026-07-12
    scope    repo-wide: Cargo workspace shape, justfile, CI, docs/ taxonomy,
             governance files

## Context

`dashscene` needed a set of repo-tooling conventions — workspace shape, task
runner, formatting, versioning, CI — rather than inventing its own.
`driftsys/git-std`, `driftsys/upskill`, and `driftsys/markspec` were read
directly as the house-style reference.

## Decision

Follow those three repos' conventions:

**Cargo workspace shape** (git-std): `resolver = "3"`; `[workspace.package]`
with `edition = "2024"` (not 2021), `license = "MIT"`, shared `repository`;
`[workspace.dependencies]` with `path + version` for every internal crate;
`[profile.release]` — `lto = true`, `strip = true`, `codegen-units = 1`.

**This repository diverges on the licence.** git-std's convention is MIT, and
git-std is itself MIT-licensed. dashscene is Apache-2.0, for the patent grant —
see `docs/decisions/apache-2-0-for-the-patent-grant.md`. The rest of the
workspace shape above is followed as written.

`[workspace.package]` also carries **`version`**, added by story #795 when the
workspace's together-versioning was made structural: every publishable crate
takes `version.workspace = true` and holds no version of its own to drift
([publishable-and-the-first-version.md](publishable-and-the-first-version.md)).

**`justfile`** (git-std's is the template): `assemble` (cargo build), `test`,
`lint` (`cargo clippy -- -D warnings` + `cargo fmt -- --check` + `prim`),
`audit` (`cargo audit`), `check` (test + lint + audit), `build` (assemble +
check), `verify` (the pre-push hook: `git std lint --range origin/main..HEAD` +
`lint` + `audit` + a secret scan scoped to the objects being pushed — seconds,
and no test tier; `just build` is the thorough gate), `fmt`, `doc`
(`cargo doc --open`), `book` (`mdbook serve`), `bump` and `tag` (the two halves
of a release, on either side of its merge), `publish` (ordered `cargo publish`
per crate, dependency order), `install`, `clean`. Add two dashscene-specific
recipes: `wasm` (build `dashc` for `wasm32-unknown-unknown`, needed by the Deno
importer) and `deno-check`/`deno-test`/`deno-fmt` scoped to `importers/figma/`.

The `test` and `check` recipes deviate from that template: `test` runs the
sanity tier and `check` the regression tier, and `test-regression`, `calibrate`
and `test-all` are additions. The reason, the measurements and the tier
definitions are in [test-tiers.md](test-tiers.md).

The dashscene-specific set has grown past those two, and the `justfile` itself
is the authority rather than this list. Two additions are worth naming here
because they carry decisions: **`package`**, which runs the registry-consistency
test and then `cargo package` for every publishable member — the step that
answers "what does a consumer actually get" — and **`measure-runtime`**, which
weighs `measure/web-minimal` beside `demo-web` because a library crate has no
measurable size of its own. Both came from story #795, and both are explained in
[publishable-and-the-first-version.md](publishable-and-the-first-version.md).

**`doc-links`, and what it did to `doc`.** The intra-doc-link gate is a third
addition carrying a decision, and it changed a template recipe rather than only
adding one. `doc-links` runs
`RUSTDOCFLAGS='-D warnings' cargo doc --workspace --document-private-items`, and
`doc` — the template's `cargo doc --open` — now passes exactly the same flags.
Two reasons: rustdoc flags enter the fingerprint, so an unaligned pair
re-documented every workspace member on each alternation (measured warm, 2.9 s
aligned against 35-48 s each way); and `doc` would otherwise not render the
private items the gate reads, so a rejected link could not be inspected after
being repaired. **`just doc` therefore fails closed** — it refuses to open the
browser on a broken link, where the template's form opened and hid it. The gate
is one pass per triple, not one pass: `wasm-lint` and `android-lint` carry their
own, and issues #1046, #1108, #1109 and #1117 are the sequence that got it
there.

**prim** replaced dprint and markdownlint-cli in one step, because the two were
a pair over one file set and swapping either alone would have reformatted those
files twice. prim covers Markdown, JSON, YAML and TOML, so the migration also
gained the JSON, YAML and TOML that nothing formatted before it. It does not
replace `cargo fmt` or `deno fmt`, both of which stay as their own lint and fmt
steps for their respective languages.

**No config file.** prim reads `.editorconfig` and nothing else, so
`dprint.json` and `.markdownlint.json` are both gone rather than replaced.
`.editorconfig` carries the one prim-specific key, `prim_mdlint_strict`, which
selects the lint tier: the floor tier everywhere, and the strict tier for the
shipped mdBook under `docs/book`, whose readers are outside this repository.
`**/SUMMARY.md` is put back on the floor tier — scaffolded by `prim init`, and
kept so re-running it changes nothing, though this repository's contents page
carries one top-level heading and passes the strict tier without it.

**One rule tightens.** The strict tier makes MD024 an error, where
`.markdownlint.json` allowed a repeated heading under a different parent
(`siblings_only`). It is the only place the migration is stricter than what it
replaced, it applies to `docs/book` alone, and it is deliberate: in a published
document a repeated heading is an ambiguous anchor. prim has no per-rule
override, so the way back is to drop the section rather than to configure it.

**`.primignore`** is the exclusion list, in gitignore syntax, and the file
itself is the authority for what it holds. `corpus/` and `goldens/` carry
`dprint.json`'s excludes forward — without them prim would rewrite two vendored
OFL licence texts and the fixture captures the Deno tooling regenerates — and
`**/node_modules` and `**/.git-std` come with them, because `.gitignore` covers
neither. `.claude/` is new: `.gitignore` stops at `.claude/worktrees/`, so the
rest of a developer's untracked agent content sat inside prim's walk. And
`CHANGELOG.md` is there because `git std bump` writes it: without the entry the
two tools fight once per release, the pre-commit hook rewrapping what the bump
generated and the next bump regenerating it unwrapped.

**No manifest is excluded.** The workspace `Cargo.toml` was, until prim 0.3.0:
the TOML formatter collapsed an array nested in an inline table onto one line
and ignored `max_line_length` while doing it, taking that file to 198 columns
from 91 (driftsys/prim#96). Fixed, and measured on the real manifest — 0.3.0
leaves it at 91 columns and 335 lines, changing only two feature lists from a
four-space indent to the two `.editorconfig` already asked for. Long lines do
remain in other manifests, and they are not this: they are `description`
strings, which no formatter wraps.

**Every gate invokes prim on a directory.** Since 0.3.0 `.primignore` holds
however prim is invoked, with `--no-primignore` as the deliberate override. Up
to 0.2.4 the two verbs disagreed: `prim fmt <path>` rewrote an ignored file, and
`prim lint <path>` reported nothing on one, so a hook written that way was a
gate that checked nothing (driftsys/prim#98). Nothing here depended on either
behaviour, because every gate points at `.` — keep it that way.

**prim has a minimum version, not a pin** (changed 2026-10-11). `bootstrap`
declares `PRIM_MIN_VERSION` and accepts any installed prim at or above it.
Otherwise it installs the latest release, and checks the downloaded binary
before it replaces the installed one. The CI `prim` job installs the latest
release and fails if it is below the same minimum, which it reads from
`bootstrap` through `scripts/prim-min-version`. Both compare versions with
`scripts/prim-version-at-least`. `demo/tests/toolchain_pins.rs` executes the two
scripts and checks the install lines that call them.

This departs from two rules the rest of this record follows. It drops the
version pin, so a prim release that changes a wrap decision turns CI's `prim`
job red with no commit in this repository. And it drops the committed checksum
that the gitleaks and flatc installs carry: CI checks the tarball against the
release's own `.sha256`, which proves only that the transfer was not corrupted.

The pre-commit hook reformats Markdown with the local prim, and `bootstrap` does
not upgrade a prim that already meets the minimum. So when a prim release
changes a wrap decision, a reformat commit alone is not stable: a developer with
the older prim reverts it on their next commit. The stable fix is to raise
`PRIM_MIN_VERSION` to that release and reformat in the same pull request. To get
the latest prim locally, run `PRIM_MIN_VERSION=<latest version> ./bootstrap`.

**The compiler is pinned**, on 2026-08-21 in `rust-toolchain.toml`, by the rule
that prim departs from: pin a tool whose input is only this repository, and
track one that reads a live upstream feed (the `audit` job in
`.github/workflows/ci.yml`). Rust 1.98.0 added two clippy lints that fire on 52
pre-existing sites, `clippy` runs with `-D warnings`, and `main` went red on
code nobody had touched — the same shape as a prim release rewrapping the tree,
and on every open branch at once. It is one copy rather than two: the file
outranks the `rustup default` that `dtolnay/rust-toolchain@stable` sets, so no
workflow names a version and none passes `components:` or `targets:` any more.
The deferred bump is issue #1282.

**One job is exempted, deliberately.** `audit` is the only one that runs `cargo`
with no toolchain step, and it is ungated — it runs on documentation-only pull
requests, where the eleven gated jobs skip. `test` runs there too since issue
#1361 and installs a toolchain, so this remains the only `cargo` job that does
not. It sets `RUSTUP_TOOLCHAIN: stable`, which outranks the toolchain file, so
an audit that only reads `Cargo.lock` does not provision a compiler and two
cross targets to do it. That is the one place a floating toolchain is correct:
`cargo audit` compiles nothing, and this record already says the same commit
audits differently tomorrow.

**Two verbs, not one.** `just prim` runs `prim fmt --check .` and then
`prim lint .`. They are not redundant: `prim lint` reports format drift for
JSON, YAML and TOML but not for Markdown, so it exits 0 on a Markdown file that
`prim fmt --check` rejects.

**`.git-std.toml`**: `scheme = "semver"`, `strict = true`, `scopes` as an
explicit list rather than `"auto"`, which only discovers `crates/*` and leaves
no valid scope for commits that aren't crate-specific. The list is every crate
name — 13 when this was written, **19 today** — plus a scope for each non-crate
component that has its own artifacts and tooling — `goldens` (the golden images
and their diff tooling), `corpus` (the fixture corpus itself: captured Figma
JSON, fonts, generated stress scenes — data only, since the capture tool is code
and lives under `importers/`), `importers` (the Deno/TypeScript Figma importer
and its capture tool, which have their own toolchain and their own CI job),
`demo` (both showcase hosts), `measure` (artifacts built to be weighed rather
than run) and `unity` (the Unity C# package and its check, outside the Cargo
workspace as `importers/` is, added by story #1239) — plus the repo-wide scopes
`repo`, `docs`, `ci`, `hooks`, `deps`, `release`. `specs/` and `docs/` share the
`docs` scope: `specs/` is documentation and earns no scope of its own. Also
`[versioning] tag_prefix = "v"`.

**That count is now load-bearing rather than descriptive.**
`demo/tests/registry_consistency.rs` derives the crate list from
`[workspace] members` and fails when `scopes` disagrees with it, so a crate
added without its scope no longer merges (story #795).

**`[[version_files]]` changed shape entirely at story #795, and the description
above no longer holds.** There is no longer one entry per crate pointing at that
crate's own version string: the crates inherit `version.workspace = true` and
hold no version to point at. The entries are now one per **internal dependency
requirement** in the root manifest, each anchored on its own crate name —
nineteen of them, plus one that is not a crate at all: story #1239 added an
entry for `unity/com.driftsys.dashscene/package.json`, the UPM package, which
sits outside the Cargo workspace and which nothing else would move. Twenty
entries, and it is the only one whose `path` is not `Cargo.toml`. The anchoring
matters because git-std's `write_version` splices exactly one span per entry, so
a single unanchored entry would move one requirement and leave the rest at the
old version behind a registry that looked covered. The workspace version itself
needs no entry, since git-std's builtin Cargo handling moves
`[workspace.package] version` section-scoped. The full reasoning, including the
eighteenth entry that was written and removed on review, is in
[publishable-and-the-first-version.md](publishable-and-the-first-version.md).

**CI** (`.github/workflows/ci.yml`, git-std's shape): separate jobs for `fmt`
(`cargo fmt -- --check`), `prim` (`just prim`, on a checksum-verified release
tarball), `clippy` (`cargo clippy -- -D warnings`, `Swatinem/rust-cache`),
`test` (`cargo test`, `Swatinem/rust-cache`), `convco` (PR-only conventional-
commit-message validation), aggregated by a final `ci` job that fails if any of
the above failed. The `prim` job runs the recipe rather than repeating its two
verbs, for the reason `wasm-gates` does: a second copy in YAML is the drift this
repository keeps hitting. dashscene adds `audit` as a job of its own: it runs in
`just lint`/`just check`, and until the pre-push hook stopped being where the
whole gate ran it had no CI job at all — which meant a pull request from a fork
ran neither it nor the markdown gate. For dashscene, add a `deno` job
(check/lint/ test/fmt, scoped to `importers/figma/` via a `dorny/paths-filter`
gate so Rust-only changes don't trigger it), a `wasm-build` job (`dashc` →
`wasm32-unknown-unknown`, verifies the Deno importer's dependency actually
builds) and a `wasm-gates` job (everything in `just check` and `just lint` that
names that triple and is not `dashc` — `just wasm-painter`, `just wasm-host` and
`just wasm-lint`, invoked as recipes so CI holds no second copy of the list).
The two are separate because `deno` waits on the first for its artifact and need
not wait on the second. Neither covers the **release**-profile wasm builds
`just web-build` and `just measure-runtime` run, so a failure that appears only
under `lto = true` is caught by no job.

Every job that compiles something reaching `dashbuf` needs `flatc`, whose
build.rs shells out to it — more of them than this paragraph names, so derive
the list with
`grep -c 'uses: ./.github/actions/install-flatc' .github/workflows/ci.yml`
rather than from the prose above. Match the `uses:` line, not the bare name,
which a comment in that file also holds. That install is a **local composite
action**, `.github/actions/install-flatc`, referenced as a path so the reference
needs no release and no third-party trust. It installs on the Linux and macOS
runners, and reads the version from the workspace manifest's exact `flatbuffers`
requirement rather than restating it, and asserts what it installed — so the pin
has one home and a mismatch fails there by name (issue #909). Why each job needs
it differs per job and stays at the call site.

**The payload is checksum-verified since issue #922.**
`.github/actions/install-flatc/flatc-sha256.txt` maps a version to the sha256 of
each platform's release asset, and the action refuses a version it holds no row
for. So **bumping `flatbuffers` means adding a row in the same commit** — an
obligation stated at the pin in `Cargo.toml`, which is where a bump is actually
written, because no local gate runs the composite action and the first signal is
otherwise a red CI run.

Alternatives considered, and why each was rejected. **Verify a signature**:
flatbuffers publishes none — no `.sig`, no `.asc`, no `SHA256SUMS`, and no SLSA
attestation, all measured against v25.12.19. **Read GitHub's per-asset `digest`
field**: it is served by the host that serves the asset, so it proves the
transfer was not corrupted and nothing more, where a committed sum also has to
match bytes the repository already agreed to. It is recorded because it looks
like an option and is not. **Vendor flatc**: declined for the reason
[atlas-gen-external-pinned-binary.md](atlas-gen-external-pinned-binary.md) gives
for rejecting its own Option 3 — vendoring a **build tool** makes every
workspace build pay a C++ toolchain cost and complicates contributor setup. Note
that this repository does vendor C++ where the cost buys something else:
`crates/dashpack-astcenc-sys/vendor/` holds the astcenc sources, recorded in
[native-astc-codec-table.md](native-astc-codec-table.md). The distinction is
library-linked-into-a-crate versus compiler-run-at-build-time, not a blanket
position against vendoring — and issue #922's own phrasing, "declines to do for
its size", is not a reason any record here gives. **A hardcoded sum**: cannot
survive a version derived from the manifest, which is what makes this a table
keyed on that version rather than a constant.

**`release-check`** (`.github/workflows/release-check.yml`) is a second
workflow, on Linux and macOS: the workspace built in release, `just package`,
every test tier and the importer's tests. It runs on request, on a pull request
that changes `CHANGELOG.md`, which `just bump` writes, and on one that changes
the workflow or `install-flatc`. It is not a required check. `ci` runs on Linux
only, so this is the one place that builds on macOS.

No cross-platform `build-release` matrix yet — that's git-std's own
binary-distribution concern, not relevant until dashscene ships a distributable
binary of its own.

The `test` job deviates from that template: it runs
`cargo nextest run --workspace` (the regression tier) plus
`cargo test --workspace --doc` rather than a plain `cargo test`, and a
`calibration` job runs the calibration tier on the `packer` path filter. The
reason and the tier definitions are in [test-tiers.md](test-tiers.md).

**`bootstrap` script**: ensures `git-std` itself is installed (detects platform,
downloads the matching release, verifies the sha256, installs to
`~/.local/bin`), then `exec git-std bootstrap` — git-std's own subcommand
handles the repo-specific setup (git hooks, etc.) from there. Run after cloning
or creating a worktree.

**Deno side** (markspec's `deno.json` is the template, applies to
`importers/figma/`): a `workspace` array pointing at the package directory
(Deno's native workspace feature, same idea as the Cargo workspace); imports
preferring JSR (`jsr:@std/...`) over npm where a JSR package exists, `npm:`
specifier otherwise (e.g. `@figma/rest-api-spec` is npm-only); `tasks` for
`check` (`deno check` on entry points), `test` (`deno test` with the narrowest
`--allow-*` set that works), `lint` (`deno lint`), `fmt` (`deno fmt`);
`fmt.include` scoped to `ts/tsx/js/jsx/mts/cts/mjs/cjs`;
`test.exclude`/`lint.exclude` covering `editors/`, `.worktrees/`,
`.claude/worktrees/`.

**Governance/docs files**, present in all three reference repos and expected
here too: `LICENSE` (MIT in the reference repos; Apache-2.0 here, per the
divergence above), `CODE_OF_CONDUCT.md`, `CONTRIBUTING.md`, `SECURITY.md`,
`.editorconfig`, `.primignore`, `book.toml` + `docs/book/` (mdBook source — an
overview and a usage guide, the online guide's actual content).

**`docs/` follows the `sdd-working-memory-lifecycle` rule's taxonomy** (separate
from `docs/book/`, the online guide): `docs/wip/` (Superpowers spec+plan working
memory, transient, tracked), `docs/archive/` (raw wip content once gardened),
`docs/specification/` (requirements), `docs/design/` (architecture),
`docs/decisions/` (decision records), `docs/technotes/` (explanatory notes).

**Dogfooding**: `dashscene` dogfoods `git-std` from day one. The `justfile`
(`bump`/`verify` recipes), `.git-std.toml`, `bootstrap` script, and CI `convco`
job all wire it in for real rather than as stubs/placeholders.

## Why

Copying conventions already proven across three sibling repos avoids re-deriving
repo tooling from scratch and keeps `dashscene` consistent with the rest of the
driftsys house style.
