#!/usr/bin/env bash
# Exercises fetch.py beside it against small archives made here, and checks the
# committed manifest.json. Needs no network: the manifests made here name
# file:// URLs.
#
#     ./corpus/svg/fetch-test.sh

set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT

# Uncompressed tars, so that the tampered archive has the same size as the good
# one and only its hash differs.
python3 -I - "${tmp}" <<'PY'
import hashlib, io, json, pathlib, sys, tarfile

tmp = pathlib.Path(sys.argv[1])
GOOD = [("LICENSE", b"licence"), ("svg/a.svg", b"<svg/>"), ("svg/b.svg", b"<svg/>")]
GOOD += [("png/a.png", b"png")]


def make(name, entries, links=()):
    path = tmp / (name + ".tar")
    with tarfile.open(path, "w") as tar:
        for entry, data in entries:
            info = tarfile.TarInfo(entry)
            info.size = len(data)
            info.mode = 0o755
            tar.addfile(info, io.BytesIO(data))
        for entry, kind, target in links:
            info = tarfile.TarInfo(entry)
            info.type = kind
            info.linkname = target
            tar.addfile(info)
    return path


def count(directory, expected, suffix=".svg", **more):
    return dict(dir=directory, suffix=suffix, expected=expected, **more)


def entry(path, name="set", url=None, size=None, sha256=None, counts=None, **more):
    data = path.read_bytes()
    archive = {
        "name": name,
        "kind": "other",
        "version": "1",
        "url": url or path.as_uri(),
        "size": len(data) if size is None else size,
        "sha256": sha256 or hashlib.sha256(data).hexdigest(),
        "include": ["svg/", "png/", "LICENSE"],
        "counts": counts or [count("svg/", 2), count("png/", 1, ".png")],
    }
    archive.update(more)
    return archive


def manifest(name, *archives, **more):
    (tmp / (name + ".json")).write_text(json.dumps(dict(archives=archives, **more)))


good = make("good", GOOD)
manifest("good", entry(good))
# Other bytes behind the good archive's hash. The extra entry is one the script
# refuses by name, so its message would show that the archive was opened before
# its hash was checked.
tampered = make("tampered", GOOD + [("svg/../x.svg", b"x")])
bad = dict(sha256=hashlib.sha256(good.read_bytes()).hexdigest())
manifest("tampered", entry(tampered, **bad))
manifest("size", entry(good, size=good.stat().st_size + 1))
manifest("absent", entry(good, url=(tmp / "absent.tar").as_uri()))
manifest("nofile", entry(make("nofile", GOOD[1:])))
manifest("nodir", entry(good, include=["svg/", "png/", "fonts/"]))
# The include list selects the hostile entries, so that only the name check
# keeps them from being written.
outside = str(tmp / "absolute.svg")
absolute = make("absolute", GOOD + [(outside, b"x")])
manifest("absolute", entry(absolute, include=["svg/", str(tmp) + "/"]))
manifest("dotdot", entry(make("dotdot", GOOD + [("svg/../../../dotdot.svg", b"x")])))
# `include` does not select the hostile entry, and it comes after a selected
# entry that is refused: the message shows which check ran first.
links = [("svg/c.svg", tarfile.SYMTYPE, "a.svg"), ("../x", tarfile.SYMTYPE, "a")]
manifest("unlisted", entry(make("unlisted", GOOD, links)))
for name, kind in (("symlink", tarfile.SYMTYPE), ("hardlink", tarfile.LNKTYPE)):
    manifest(name, entry(make(name, GOOD, [("svg/c.svg", kind, "svg/a.svg")])))
manifest("count", entry(good, counts=[count("svg/", 3)]))
second = [count("svg/", 2), count("png/", 2, ".png")]
manifest("count2", entry(good, counts=second))

manifest("two", entry(good, "one"), entry(good, "two"))
manifest("first-fails", entry(tampered, "one", **bad), entry(good, "two"))
manifest("second-fails", entry(good, "one"), entry(tampered, "two", **bad))

reused = tmp / "reused.tar"
reused.write_bytes(good.read_bytes())
manifest("reused", entry(reused))

# The report. Every category and element has its own number, and some names
# match two of the W3C rules.
names = ["animate-dom-1", "filters-conform-1", "script-1", "interact-1"]  # dom
names += ["filters-tref-1", "filters-1", "filters-2"]  # filters
names += ["animate-tref-1", "text-altglyph-1"]  # SVG fonts
names += ["fonts-%d" % n for n in range(3)]
names += ["animate-%d" % n for n in range(8)]
names += ["text-%d" % n for n in range(6)]
names += ["shapes-%d" % n for n in range(7)]
# A rule anchored with ^ does not match these.
names += ["x-filters-1", "x-fonts-1", "x-animate-1", "x-text-1"]
entries = [("svg/%s.svg" % n, b"<svg/>") for n in names]
w3c = make("w3c", entries + [("png/%d.png" % n, b"png") for n in range(3)])
resvg = make("resvg", [("t/%s.svg" % n, b"<svg/>") for n in
                       ("paint/1", "paint/2", "shapes/x/1", "shapes/2", "shapes/3")])
stroke = b'<svg fill="none"><path/><path/><rect/></svg>'
fill = b"<svg><path/></svg>"
one = make("one", [("i/a.svg", stroke), ("i/b.svg", stroke), ("i/c.svg", fill)])
two = make("two-icons", [("i/d.svg", stroke), ("i/e.svg", fill)])


def kind(path, name, directory, number, capture, **more):
    counts = [count(directory, number, capture=capture)]
    return entry(path, name, kind=name.split("-")[0], include=[directory], counts=counts, **more)


w3c_counts = [count("svg/", 37, capture=37), count("png/", 3, ".png", capture=1)]


manifest(
    "report",
    entry(w3c, "w3c", kind="w3c", include=["svg/", "png/"], counts=w3c_counts),
    kind(resvg, "resvg", "t/", 5, 9),
    kind(one, "icons-one", "i/", 3, 3, capture_stroked=2),
    kind(two, "icons-two", "i/", 2, 2, capture_stroked=3),
    capture={
        "w3c_categories": {
            "dom/script/interact": 4,
            "filters": 1,
            "SVG fonts": 5,
            "animation": 8,
            "text": 6,
            "rest": 11,
        },
        "icon_elements": {"path": 8, "svg": 5, "rect": 4, "line": 1},
    },
)
PY

failed=0
total=0

result() {
    total=$((total + 1))
    if [ "$1" = ok ]; then
        printf '  ok   %s\n' "$2"
    else
        printf '  FAIL %s\n' "$2"
        sed 's/^/         /' "${tmp}/log"
        failed=$((failed + 1))
    fi
}

# run <manifest> <out> — the log holds both streams; returns the exit status.
run() {
    python3 -I "${here}/fetch.py" --manifest "${tmp}/$1.json" --out "${tmp}/$2" \
        >"${tmp}/log" 2>&1
}

# passes <description> <manifest> <out> <text the output must hold>
passes() {
    if run "$2" "$3" && grep -qF -- "$4" "${tmp}/log"; then
        result ok "$1"
    else
        result fail "$1"
    fi
}

# prints <line> — the log of the last run holds this line, spaces squeezed.
prints() {
    if tr -s ' ' <"${tmp}/log" | grep -qxF -- " $1"; then
        result ok "the report prints: $1"
    else
        result fail "the report prints: $1"
    fi
}

# says <message> — the log holds the message and no Python traceback: a crash
# is not a refusal.
says() {
    grep -qF -- "$1" "${tmp}/log" && ! grep -qF Traceback "${tmp}/log"
}

# refuses <description> <manifest> <message> — the run must fail with that
# message and leave no unpacked set.
refuses() {
    if ! run "$2" "out-$2" && says "$3" &&
        [ ! -e "${tmp}/out-$2/set" ]; then
        result ok "$1"
    else
        result fail "$1"
    fi
}

# holds <description> <test arguments...>
holds() {
    local name="$1"
    shift
    if test "$@"; then
        result ok "${name}"
    else
        result fail "${name}"
    fi
}

passes "a good archive is unpacked and counted" good out "set .svg"
holds "the unpacked files are there" -f "${tmp}/out/set/svg/b.svg"
holds "no unpacked file is executable" ! -x "${tmp}/out/set/svg/a.svg"
passes "a second run succeeds" good out "set .svg"

printf 'not the archive' >"${tmp}/out/downloads/good.tar"
passes "a damaged cached file is fetched again" good out "cached file rejected"

passes "an archive is fetched once" reused reuse "set .svg"
rm "${tmp}/reused.tar"
passes "and then read from the cache" reused reuse "set .svg"

refuses "a tampered archive" tampered "SHA-256 is"
refuses "a wrong size" size "size is"
refuses "an archive that is not at its address" absent "download failed"
refuses "an archive without a listed file" nofile "missing from the archive: LICENSE"
refuses "an archive without a listed directory" nodir "missing from the archive: fonts/"
refuses "an absolute entry name" absolute "unsafe entry name"
holds "the absolute entry was not written" ! -e "${tmp}/absolute.svg"
refuses "an entry name with .." dotdot "unsafe entry name"
refuses "an unsafe name that include does not select" unlisted "unsafe entry name"
holds "the .. entry was not written" ! -e "${tmp}/dotdot.svg"
refuses "a symbolic link among the selected entries" symlink "not a regular file"
refuses "a hard link among the selected entries" hardlink "not a regular file"
refuses "a wrong file count" count "2 .svg files under svg/, the manifest expects 3"
refuses "a wrong second count" count2 "1 .png files under png/, the manifest expects 2"

# A failed run leaves no set that its manifest names from an earlier run.
# removes <description> <earlier manifest> <failing manifest> <out> <message>
#     <set>...
removes() {
    local name="$1" before="$2" after="$3" out="$4" message="$5" set left=""
    shift 5
    run "${before}" "${out}" || left="the earlier run failed"
    ! run "${after}" "${out}" || left="the run succeeded"
    says "${message}" || left="${left} no message: ${message}"
    for set in "$@"; do
        [ ! -e "${tmp}/${out}/${set}" ] || left="${left} ${set}"
    done
    if [ -z "${left}" ]; then
        result ok "${name}"
    else
        result fail "${name}: ${left}"
    fi
}

removes "a wrong count removes the earlier set" \
    good count stale1 "the manifest expects 3" set
removes "a failed download removes the earlier set" \
    good absent stale2 "download failed" set
removes "a wrong hash removes the earlier set" \
    good tampered stale3 "SHA-256 is" set
removes "a failure in the first archive removes both sets" \
    two first-fails stale4 "SHA-256 is" one two
removes "a failure in the second archive fails the run" \
    two second-fails stale5 "SHA-256 is" two

passes "a difference from the capture does not fail the run" report rep "unpacked under"
prints "w3c .svg 37 37 same"
prints "w3c .png 3 1 differs by +2"
prints "resvg .svg 5 9 differs by -4"
prints "dom/script/interact 4 4 same"
prints "filters 3 1 differs by +2"
prints "SVG fonts 5 5 same"
prints "animation 8 8 same"
prints "text 6 6 same"
prints "rest 11 11 same"
prints "paint 2 -"
prints "shapes 3 -"
prints "path 8 8 same"
prints "svg 5 5 same"
prints "rect 3 4 differs by -1"
prints "line 0 1 differs by -1"
prints "icons-one 2 2 same"
prints "icons-two 1 3 differs by -2"
prints "total stroked 3 5 differs by -2"
prints "total icons 5"

# The committed manifest, read without the network. The names, kinds and counts
# are stated a second time here, so that a change to one is deliberate.
if python3 -I - "${here}/manifest.json" >"${tmp}/log" 2>&1 <<'PY'; then
import json, re, sys

manifest = json.load(open(sys.argv[1]))
archives = manifest["archives"]
got = [(a["name"], a["kind"], [c["expected"] for c in a["counts"]]) for a in archives]
assert got == [
    ("w3c-svg11", "w3c", [525, 544]),
    ("resvg-0.50.0", "resvg", [1780]),
    ("lucide-static", "icons", [2022]),
    ("bootstrap-icons", "icons", [2078]),
    ("heroicons", "icons", [1288]),
    ("feather-icons", "icons", [287]),
], got
for a in archives:
    assert a["url"].startswith("https://"), a["name"]
    assert re.fullmatch("[0-9a-f]{64}", a["sha256"]), a["name"]
    assert a["size"] > 0 and a["licence"] and a["version"], a["name"]
    assert a["include"] and all("capture" in c for c in a["counts"]), a["name"]
    assert a["kind"] != "icons" or "capture_stroked" in a, a["name"]
assert manifest["capture"]["w3c_categories"] and manifest["capture"]["icon_elements"]
PY
    result ok "the committed manifest is complete"
else
    result fail "the committed manifest is complete"
fi

printf '%s of %s checks failed\n' "${failed}" "${total}"
[ "${failed}" -eq 0 ]
