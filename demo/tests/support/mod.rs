//! Shared by the test binaries that run git over a scratch repository.

use std::ffi::OsStr;
use std::path::Path;
use std::process::Command;

/// A command in `dir`, without the variables that tie git to one repository.
///
/// Git sets some of them for a hook and for `rebase --exec`. Inherited, they
/// would point a test at the real repository instead of its scratch one. The
/// list is git's own.
pub fn command_in(program: impl AsRef<OsStr>, dir: &Path) -> Command {
    let listed = Command::new("git")
        .args(["rev-parse", "--local-env-vars"])
        .output()
        .expect("asking git for its variables");
    let listed = String::from_utf8(listed.stdout).expect("variable names");
    assert!(listed.lines().any(|name| name == "GIT_DIR"), "{listed}");

    let mut command = Command::new(program);
    command.current_dir(dir);
    for name in listed.lines() {
        command.env_remove(name);
    }
    command
}
