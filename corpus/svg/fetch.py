#!/usr/bin/env python3
"""Fetch, verify, unpack and count the SVG test corpora (story #1243).

    python3 -I corpus/svg/fetch.py [--manifest FILE] [--out DIR]

`corpus/svg/README.md` states what each set is and under which licence. The
archives are untrusted data. Each one is checked against the manifest's size
and SHA-256 before it is opened, every entry name is checked before any entry
is written, and files are written without an executable bit. No link is ever
created.

Exit status is 0 only when every archive verified, unpacked and matched its
expected file counts. A difference from the design capture's figures is
printed and does not change the exit status.
"""

import argparse
import collections
import hashlib
import json
import lzma
import os
import re
import shutil
import subprocess
import sys
import tarfile
import tempfile

USER_AGENT = "dashscene-corpus-fetch"

# The design capture's classifier: the first matching rule wins.
W3C_RULES = (
    ("dom/script/interact", r"dom|script|interact|conform"),
    ("filters", r"^filters-"),
    ("SVG fonts", r"^fonts-|altglyph|tref"),
    ("animation", r"^animate-"),
    ("text", r"^text-"),
    ("rest", r""),
)


class Failure(Exception):
    pass


def check(path, archive):
    size = os.path.getsize(path)
    if size != archive["size"]:
        raise Failure(f"size is {size} bytes, the manifest says {archive['size']}")
    digest = hashlib.sha256()
    with open(path, "rb") as stream:
        for block in iter(lambda: stream.read(1 << 20), b""):
            digest.update(block)
    if digest.hexdigest() != archive["sha256"]:
        raise Failure(
            f"SHA-256 is {digest.hexdigest()}, the manifest says {archive['sha256']}"
        )


def download(archive, downloads):
    """Return the path of a verified copy of the archive."""
    path = os.path.join(downloads, os.path.basename(archive["url"]))
    if os.path.exists(path):
        try:
            check(path, archive)
            return path
        except Failure as error:
            print(f"{archive['name']}: cached file rejected ({error}), fetching again")
            os.remove(path)
    part = path + ".part"
    command = ["curl", "--silent", "--show-error", "--fail", "--location"]
    command += ["--proto", "=https,file", "--proto-redir", "=https"]
    # Give up on no connection in 30 s, or under 1 kB/s for 60 s.
    command += ["--connect-timeout", "30", "--speed-limit", "1000", "--speed-time", "60"]
    command += ["--user-agent", USER_AGENT, "--output", part, archive["url"]]
    try:
        if subprocess.run(command).returncode != 0:
            raise Failure(f"download failed: {archive['url']}")
        check(part, archive)
        os.replace(part, path)
    finally:
        if os.path.exists(part):
            os.remove(part)
    return path


def unpack(path, include, dest):
    """Write the entries that `include` selects under `dest`."""
    with tarfile.open(path) as tar:
        members = tar.getmembers()
        for member in members:
            if member.name.startswith("/") or ".." in member.name.split("/"):
                raise Failure(f"unsafe entry name in the archive: {member.name!r}")
        found = set()
        for member in members:
            # An entry ending in "/" selects a directory, any other one a file.
            matches = [
                p
                for p in include
                if member.name == p or (p.endswith("/") and member.name.startswith(p))
            ]
            if not matches or member.isdir():
                continue
            if not member.isreg():
                raise Failure(f"entry is not a regular file: {member.name!r}")
            found.update(matches)
            target = os.path.join(dest, member.name)
            os.makedirs(os.path.dirname(target), exist_ok=True)
            with tar.extractfile(member) as source, open(target, "wb") as sink:
                shutil.copyfileobj(source, sink)
        for prefix in include:
            if prefix not in found:
                raise Failure(f"missing from the archive: {prefix}")


def files_under(root, suffix):
    return sorted(
        os.path.join(parent, name)
        for parent, _, names in os.walk(root)
        for name in names
        if name.endswith(suffix)
    )


def fetch(archive, out):
    path = download(archive, os.path.join(out, "downloads"))
    dest = os.path.join(out, archive["name"])
    staging = tempfile.mkdtemp(prefix=".unpack-", dir=out)
    try:
        unpack(path, archive["include"], staging)
        for count in archive["counts"]:
            got = len(files_under(os.path.join(staging, count["dir"]), count["suffix"]))
            if got != count["expected"]:
                raise Failure(
                    f"{got} {count['suffix']} files under {count['dir']}, "
                    f"the manifest expects {count['expected']}"
                )
        os.chmod(staging, 0o755)
        os.rename(staging, dest)
    finally:
        shutil.rmtree(staging, ignore_errors=True)
    return dest


def row(label, got, capture):
    if capture is None:
        note = ""
    elif got == capture:
        note = "same"
    else:
        note = f"differs by {got - capture:+d}"
    shown = "-" if capture is None else capture
    print(f"  {label:<28}{got:>7}{shown:>9}  {note}".rstrip())


def header(title):
    print(f"\n{title}\n  {'':<28}{'here':>7}{'capture':>9}")


def read(path):
    with open(path, encoding="utf-8", errors="replace") as stream:
        return stream.read()


def report(manifest, dests):
    capture = manifest.get("capture", {})
    header("SVG and reference files")
    for archive in manifest["archives"]:
        for count in archive["counts"]:
            root = os.path.join(dests[archive["name"]], count["dir"])
            got = len(files_under(root, count["suffix"]))
            row(f"{archive['name']} {count['suffix']}", got, count.get("capture"))

    for archive in manifest["archives"]:
        root = os.path.join(dests[archive["name"]], archive["counts"][0]["dir"])
        names = files_under(root, ".svg")
        if archive["kind"] == "w3c":
            table = collections.Counter(
                next(
                    label
                    for label, rule in W3C_RULES
                    if re.search(rule, os.path.basename(name))
                )
                for name in names
            )
            header(f"{archive['name']} categories (first matching rule wins)")
            for label, _ in W3C_RULES:
                row(label, table[label], capture.get("w3c_categories", {}).get(label))
        elif archive["kind"] == "resvg":
            table = collections.Counter(
                os.path.relpath(name, root).split(os.sep)[0] for name in names
            )
            header(f"{archive['name']} categories (directories)")
            for label in sorted(table):
                row(label, table[label], None)

    icons = [a for a in manifest["archives"] if a["kind"] == "icons"]
    if not icons:
        return
    elements = collections.Counter()
    stroked = {}
    total = 0
    for archive in icons:
        root = os.path.join(dests[archive["name"]], archive["counts"][0]["dir"])
        names = files_under(root, ".svg")
        total += len(names)
        stroked[archive["name"]] = 0
        for name in names:
            text = read(name)
            # The capture's two textual tests: every `<name`, and `fill="none"`.
            elements.update(re.findall(r"<([a-zA-Z][a-zA-Z0-9:-]*)", text))
            stroked[archive["name"]] += 'fill="none"' in text

    header("Icon elements, all icon sets")
    expected = capture.get("icon_elements", {})
    for label in sorted(set(elements) | set(expected), key=lambda e: (-elements[e], e)):
        row(label, elements[label], expected.get(label, 0) if expected else None)

    header('Stroked icons (files with fill="none")')
    for archive in icons:
        row(archive["name"], stroked[archive["name"]], archive.get("capture_stroked"))
    captured = [a.get("capture_stroked") for a in icons]
    row(
        "total stroked",
        sum(stroked.values()),
        None if None in captured else sum(captured),
    )
    print(f"  {'total icons':<28}{total:>7}")


def main():
    here = os.path.dirname(os.path.abspath(__file__))
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--manifest", default=os.path.join(here, "manifest.json"))
    parser.add_argument(
        "--out",
        default=os.path.join(here, "..", "..", "target", "svg-corpora"),
    )
    arguments = parser.parse_args()
    out = os.path.normpath(os.path.abspath(arguments.out))
    with open(arguments.manifest, encoding="utf-8") as stream:
        manifest = json.load(stream)
    os.makedirs(os.path.join(out, "downloads"), exist_ok=True)

    # Remove every set this manifest names, so that none of them is left from an
    # earlier run, whichever archive this run fails on.
    for archive in manifest["archives"]:
        shutil.rmtree(os.path.join(out, archive["name"]), ignore_errors=True)

    dests = {}
    for archive in manifest["archives"]:
        print(f"{archive['name']}: {archive['version']}", flush=True)
        try:
            dests[archive["name"]] = fetch(archive, out)
        # `EOFError` and `LZMAError` are what a truncated archive raises.
        except (Failure, OSError, EOFError, lzma.LZMAError, tarfile.TarError) as error:
            print(f"svg-corpora: {archive['name']}: {error}", file=sys.stderr)
            return 1
    report(manifest, dests)
    print(f"\nunpacked under {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
