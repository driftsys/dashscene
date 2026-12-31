//! `scripts/release`, over real repositories (issue #938).
//!
//! The script is run once per release, so nothing else would find a defect in
//! it before the release that meets it. `git-std` is replaced by a stub that
//! records its arguments: the CI `test` job does not install it, and what is
//! under test is which command is run and when it is refused, not `git-std`.

mod support;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};

fn workspace_root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .expect("demo sits one level below the repository root")
        .to_path_buf()
}

/// A bare `origin`, a repository in `work` that pushes to it, and a stub
/// `git-std` in `bin`.
struct Fixture(PathBuf);

impl Drop for Fixture {
    fn drop(&mut self) {
        if std::thread::panicking() {
            eprintln!("[release_script] kept for inspection: {}", self.0.display());
            return;
        }
        let _ = std::fs::remove_dir_all(&self.0);
    }
}

impl Fixture {
    /// `main` holds one commit, at version 0.0.0, and is pushed.
    fn new() -> Self {
        use std::sync::atomic::{AtomicU32, Ordering};
        static NEXT: AtomicU32 = AtomicU32::new(0);
        let root = std::env::temp_dir().join(format!(
            "dashscene-release-{}-{}",
            std::process::id(),
            NEXT.fetch_add(1, Ordering::Relaxed)
        ));
        let _ = std::fs::remove_dir_all(&root);
        std::fs::create_dir_all(root.join("work")).expect("creating the fixture");
        std::fs::create_dir_all(root.join("bin")).expect("creating the stub directory");
        let fixture = Self(root);

        executable(
            &fixture.0.join("bin/git-std"),
            "#!/bin/sh\necho \"$@\" >> \"$STUB_LOG\"\nexit \"${STUB_EXIT:-0}\"\n",
        );

        fixture.git(&["init", "-q", "--bare", "-b", "main", "../origin.git"]);
        fixture.git(&["init", "-q", "-b", "main"]);
        fixture.git(&["remote", "add", "origin", "../origin.git"]);
        fixture.commit_version("0.0.0");
        fixture.git(&["push", "-q", "origin", "main"]);
        fixture
    }

    fn work(&self) -> PathBuf {
        self.0.join("work")
    }

    fn command(&self, program: &Path) -> Command {
        let mut command = support::command_in(program, &self.work());
        let path = std::env::var("PATH").expect("PATH");
        command
            .env("PATH", format!("{}:{path}", self.0.join("bin").display()))
            .env("STUB_LOG", self.0.join("stub.log"))
            .env("GIT_CONFIG_GLOBAL", "/dev/null")
            .env("GIT_CONFIG_SYSTEM", "/dev/null")
            .env("GIT_AUTHOR_NAME", "t")
            .env("GIT_AUTHOR_EMAIL", "t@example.com")
            .env("GIT_COMMITTER_NAME", "t")
            .env("GIT_COMMITTER_EMAIL", "t@example.com");
        command
    }

    fn git(&self, args: &[&str]) -> String {
        let out = self
            .command(Path::new("git"))
            .args(args)
            .output()
            .unwrap_or_else(|error| panic!("running git {args:?}: {error}"));
        assert!(
            out.status.success(),
            "git {args:?} failed: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        String::from_utf8_lossy(&out.stdout).trim().to_string()
    }

    /// The other versions are there to be read by a loose match: `rust-version`
    /// in the same table, and a `version` line in the tables around it.
    fn commit_version(&self, version: &str) {
        let manifest = format!(
            "[workspace.metadata.a]\nversion = \"7.7.7\"\n\n\
             [workspace.package]\nrust-version = \"1.88\"\nversion = \"{version}\"\n\n\
             [workspace.metadata.b]\nversion = \"8.8.8\"\n"
        );
        std::fs::write(self.work().join("Cargo.toml"), manifest).expect("the manifest");
        self.git(&["add", "-A"]);
        self.git(&["commit", "-qm", &format!("version {version}")]);
    }

    /// Merges a branch carrying `version` the way this repository lands one,
    /// and returns the merge commit.
    fn land_version(&self, version: &str) -> String {
        self.git(&["checkout", "-qB", "release"]);
        self.commit_version(version);
        self.git(&["checkout", "-q", "main"]);
        self.git(&["merge", "-q", "--no-ff", "-m", "merge", "release"]);
        self.land();
        self.git(&["rev-parse", "HEAD"])
    }

    fn land_another_change(&self, name: &str) {
        std::fs::write(self.work().join(name), "x").expect("another change");
        self.git(&["add", "-A"]);
        self.git(&["commit", "-qm", name]);
        self.land();
    }

    /// Pushed by path rather than by remote name, so `origin/main` stays where
    /// it was, as it does when GitHub makes the merge.
    fn land(&self) {
        self.git(&["push", "-q", "../origin.git", "main"]);
    }

    fn release(&self, args: &[&str]) -> Output {
        self.command(&workspace_root().join("scripts/release"))
            .args(args)
            .output()
            .expect("running scripts/release")
    }

    fn stub_calls(&self) -> String {
        std::fs::read_to_string(self.0.join("stub.log")).unwrap_or_default()
    }

    fn tags(&self) -> String {
        self.git(&["tag", "--list"])
    }
}

fn executable(path: &Path, contents: &str) {
    use std::os::unix::fs::PermissionsExt;
    std::fs::write(path, contents).expect("writing a stub");
    std::fs::set_permissions(path, std::fs::Permissions::from_mode(0o755))
        .expect("making a stub executable");
}

fn accepted(out: &Output) {
    assert!(
        out.status.success(),
        "refused: {}",
        String::from_utf8_lossy(&out.stderr)
    );
}

/// The reason is asserted as well as the refusal: a script that fails for
/// another reason would otherwise pass every refusal case here.
fn refused(out: &Output, reason: &str) {
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert!(!out.status.success(), "accepted, wanted: {reason}");
    assert!(stderr.contains(reason), "wanted {reason:?}, got: {stderr}");
}

#[test]
fn bump_asks_git_std_for_the_named_version_and_no_tag() {
    let f = Fixture::new();
    f.git(&["checkout", "-qb", "release"]);
    accepted(&f.release(&["bump", "0.2.0"]));
    assert_eq!(
        f.stub_calls(),
        "bump --release-as 0.2.0 --no-tag --yes\n",
        "--no-tag is what keeps the tag off a commit the merge replaces"
    );
}

#[test]
fn bump_refuses_a_missing_or_malformed_version() {
    let f = Fixture::new();
    f.git(&["checkout", "-qb", "release"]);
    for version in ["", "v0.2.0", "minor", "0.2", "0.2.0-rc1", "0.2.0 extra"] {
        refused(&f.release(&["bump", version]), "wanted a version");
    }
    refused(&f.release(&["bump"]), "wanted a version");
    assert_eq!(f.stub_calls(), "");
}

#[test]
fn bump_refuses_a_version_that_is_not_higher() {
    let f = Fixture::new();
    f.git(&["checkout", "-qb", "release"]);
    f.commit_version("0.9.0");
    for version in ["0.9.0", "0.8.9"] {
        refused(&f.release(&["bump", version]), "not higher than 0.9.0");
    }
    f.commit_version("1.2.5");
    for version in ["1.2.4", "0.9.9"] {
        refused(&f.release(&["bump", version]), "not higher than 1.2.5");
    }
    assert_eq!(f.stub_calls(), "");
    // Compared as numbers: as text, 1.10.0 sorts before 1.2.5.
    for version in ["1.2.6", "1.10.0", "10.0.0"] {
        accepted(&f.release(&["bump", version]));
    }
}

#[test]
fn bump_refuses_a_manifest_with_no_workspace_version() {
    let f = Fixture::new();
    f.git(&["checkout", "-qb", "release"]);
    std::fs::write(
        f.work().join("Cargo.toml"),
        "[package]\nversion = \"0.1.0\"\n",
    )
    .expect("the manifest");
    f.git(&["commit", "-qam", "no workspace version"]);
    refused(&f.release(&["bump", "0.2.0"]), "no workspace version");
    assert_eq!(f.stub_calls(), "");
}

#[test]
fn bump_fails_when_git_std_fails() {
    let f = Fixture::new();
    f.git(&["checkout", "-qb", "release"]);
    let out = f
        .command(&workspace_root().join("scripts/release"))
        .env("STUB_EXIT", "3")
        .args(["bump", "0.2.0"])
        .output()
        .expect("running scripts/release");
    assert!(!out.status.success());
}

#[test]
fn bump_refuses_uncommitted_and_untracked_files() {
    // `git std bump` commits the whole working tree, not only what it wrote.
    let f = Fixture::new();
    f.git(&["checkout", "-qb", "release"]);
    std::fs::write(f.work().join("stray.txt"), "x").expect("a stray file");
    refused(&f.release(&["bump", "0.2.0"]), "not clean");
    std::fs::remove_file(f.work().join("stray.txt")).expect("removing it");
    std::fs::write(f.work().join("Cargo.toml"), "edited").expect("an edit");
    refused(&f.release(&["bump", "0.2.0"]), "not clean");
    assert_eq!(f.stub_calls(), "");
}

#[test]
fn bump_refuses_main_and_a_detached_head() {
    let f = Fixture::new();
    refused(&f.release(&["bump", "0.2.0"]), "on a branch");
    f.git(&["checkout", "-q", "--detach"]);
    refused(&f.release(&["bump", "0.2.0"]), "on a branch");
    assert_eq!(f.stub_calls(), "");
}

#[test]
fn tag_names_the_merge_commit_and_does_not_push() {
    let f = Fixture::new();
    let merge = f.land_version("0.2.0");
    accepted(&f.release(&["tag"]));
    assert_eq!(f.tags(), "v0.2.0");
    assert_eq!(f.git(&["rev-parse", "v0.2.0^{commit}"]), merge);
    assert_eq!(f.git(&["cat-file", "-t", "v0.2.0"]), "tag", "annotated");
    assert_eq!(f.git(&["ls-remote", "--tags", "origin"]), "");
}

#[test]
fn tag_finds_the_release_under_later_merges_and_from_any_checkout() {
    let f = Fixture::new();
    let merge = f.land_version("0.2.0");
    f.land_another_change("later");
    f.git(&["checkout", "-q", "release"]);
    accepted(&f.release(&["tag"]));
    assert_eq!(f.git(&["rev-parse", "v0.2.0^{commit}"]), merge);
}

#[test]
fn tag_names_the_second_release_and_not_the_first() {
    let f = Fixture::new();
    let first = f.land_version("0.2.0");
    accepted(&f.release(&["tag"]));
    f.git(&["push", "-q", "origin", "v0.2.0"]);
    f.land_another_change("between");
    let second = f.land_version("0.3.0");
    f.land_another_change("later");
    accepted(&f.release(&["tag"]));
    assert_eq!(f.git(&["rev-parse", "v0.2.0^{commit}"]), first);
    assert_eq!(f.git(&["rev-parse", "v0.3.0^{commit}"]), second);
}

#[test]
fn tag_refuses_a_manifest_with_no_workspace_version() {
    let f = Fixture::new();
    std::fs::write(
        f.work().join("Cargo.toml"),
        "[package]\nversion = \"1.0.0\"\n",
    )
    .expect("the manifest");
    f.land_another_change("later");
    refused(&f.release(&["tag"]), "no workspace version");
}

#[test]
fn tag_stops_when_the_remote_tags_cannot_be_read() {
    // A stub `git` that fails for `ls-remote` alone, so the fetch succeeds.
    let f = Fixture::new();
    f.land_version("0.2.0");
    let real = f
        .command(Path::new("sh"))
        .args(["-c", "command -v git"])
        .output();
    let real = String::from_utf8(real.expect("finding git").stdout).expect("a path");
    executable(
        &f.0.join("bin/git"),
        &format!(
            "#!/bin/sh\n[ \"$1\" = ls-remote ] && exit 128\nexec {} \"$@\"\n",
            real.trim()
        ),
    );
    assert!(!f.release(&["tag"]).status.success());
    assert_eq!(f.tags(), "");
}

/// Asserted on the command rather than by setting `GIT_DIR` here: the tests of
/// one binary share an environment.
#[test]
fn the_fixtures_drop_the_variables_that_name_a_repository() {
    let command = support::command_in("git", Path::new("."));
    for name in [
        "GIT_DIR",
        "GIT_WORK_TREE",
        "GIT_INDEX_FILE",
        "GIT_CONFIG_PARAMETERS",
    ] {
        assert!(
            command
                .get_envs()
                .any(|(key, value)| key == name && value.is_none()),
            "{name} would be inherited"
        );
    }
}

#[test]
fn tag_refuses_a_shallow_repository() {
    // The oldest commit held has no parent there, so it would be taken for the
    // one that brought the version in.
    let f = Fixture::new();
    f.land_version("0.2.0");
    f.git(&["fetch", "-q", "--depth", "1", "origin", "main"]);
    refused(&f.release(&["tag"]), "shallow");
    assert_eq!(f.tags(), "");
}

#[test]
fn tag_reads_the_remote_main_not_the_local_one() {
    // The release commit exists locally and has not landed.
    let f = Fixture::new();
    f.commit_version("0.2.0");
    refused(&f.release(&["tag"]), "still 0.0.0");
    assert_eq!(f.tags(), "");
}

#[test]
fn tag_refuses_a_version_already_tagged_here_or_on_the_remote() {
    let f = Fixture::new();
    f.land_version("0.2.0");
    accepted(&f.release(&["tag"]));
    refused(&f.release(&["tag"]), "already exists");
    f.git(&["push", "-q", "origin", "v0.2.0"]);
    f.git(&["tag", "-d", "v0.2.0"]);
    refused(&f.release(&["tag"]), "already exists");
    assert_eq!(f.tags(), "");
}

/// The recipes are what a person runs, so a correct script behind a wrong
/// recipe is still issue #938. Read as text: the CI `test` job has no `just`.
#[test]
fn the_recipes_call_the_script() {
    let justfile = std::fs::read_to_string(workspace_root().join("justfile")).expect("justfile");
    for recipe in [
        "\nbump version:\n    ./scripts/release bump {{ quote(version) }}\n\n",
        "\ntag:\n    ./scripts/release tag\n\n",
    ] {
        assert!(justfile.contains(recipe), "missing: {recipe}");
    }
}
