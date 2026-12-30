#!/usr/bin/env python3
"""Read the load probe's raw captures and report paired differences."""
import argparse
import re
import statistics
import sys
from pathlib import Path

SCENES = ("surfaces", "typography", "layout")
RENDERERS = ("none", "painter", "canvas")
TIME = ("runtime", "renderer", "bake", "bake count", "draw", "rest", "present", "shown")
# Frames that Android can hold between the player and the display.
IN_FLIGHT = 4
MEMORY = ("textures B", "textures count", "buffers B", "buffers count",
          "font atlases B", "font atlases count", "TOTAL PSS KiB",
          "Graphics KiB", "Gfx dev KiB", "GL mtrack KiB", "Native Heap KiB")
NUMBER = r"(\d+(?:\.\d+)?)"


def one(text, pattern):
    matches = re.findall(pattern, text, re.MULTILINE)
    if len(matches) != 1:
        raise ValueError(f"missing, unreadable or repeated field: {pattern}")
    return matches[0]


def read_launch(folder, scene, renderer):
    log = (folder / "player.log").read_text()
    mem = (folder / "meminfo.txt").read_text()
    for marker in ("load request", "load", "created"):
        if len(re.findall(rf"\[showcase\] {marker} scene [^:\n]+:", log)) != 1:
            raise ValueError(f"missing or repeated {marker} line")
    request = int(one(log, rf"\[showcase\] load request scene {scene}: renderer {renderer}, t (\d+)\s*$"))
    timing = one(log, rf"\[showcase\] load scene {scene}: runtime {NUMBER}, renderer {NUMBER}, bake {NUMBER} \((\d+)\), draw {NUMBER}, present {NUMBER}\s*$")
    created = one(log, rf"\[showcase\] created scene {scene}: textures (\d+) \((\d+)\), buffers (\d+ \(\d+\)|uncounted), font atlases (\d+) \((\d+)\)\s*$")
    total = one(mem, r"^\s*TOTAL PSS:\s*(\d+)\b")
    summary = mem.split("App Summary", 1)
    if len(summary) != 2:
        raise ValueError("missing App Summary")
    graphics = one(summary[1], r"^\s*Graphics:\s*(\d+)(?:[ \t]+\d+)?[ \t]*$")
    gl = one(summary[0], r"^\s*GL mtrack\s+(\d+)\b")
    gfx = one(summary[0], r"^\s*Gfx dev\s+(\d+)\b")
    native = one(summary[0], r"^\s*Native Heap\s+(\d+)\b")
    terms = tuple(map(float, timing))
    runtime, build, _, _, draw, present = terms
    # What no term names: for the Canvas, most of its text and all its batches.
    rest = present - runtime - build - draw
    times = (*terms[:-1], rest, present, shown(folder, request, present))
    if (created[2] == "uncounted") != (renderer == "canvas"):
        raise ValueError("buffers must be uncounted for the Canvas, and only there")
    buffers = (None, None) if renderer == "canvas" else tuple(map(int, re.findall(r"\d+", created[2])))
    objects = (*map(int, created[:2]), *buffers, *map(int, created[3:]))
    if renderer == "none" and (any(times[:-3]) or any(objects)):
        raise ValueError("none reported nonzero renderer terms")
    return request, times, (*objects, *map(int, (total, graphics, gfx, gl, native)))


def validate(folder, scene, renderer):
    read_launch(folder, scene, renderer)
    if not (folder / "pid.txt").read_text().strip().isdigit():
        raise ValueError("the process id was not confirmed")
    log = (folder / "player.log").read_text()
    if one(log, r"\[showcase\] renderer: (\w+)\s*$") != renderer:
        raise ValueError("renderer readback differs")
    if one(log, r"\[showcase\] load extent: (\d+x\d+)\s*$") != "2340x1080":
        raise ValueError("extent readback differs")
    if one(log, r"\[showcase\] pulse: (.*)$").strip() != "off":
        raise ValueError("pulse readback differs")
    # On this rung the painter draws nothing, and its times and bytes say so nowhere.
    if renderer == "painter" and one(log, r"\[showcase\] drew scene .*, rung (\w+)") == "InstancedWithoutBrg":
        raise ValueError("the painter draws nothing on this graphics API")


def shown(folder, request, present_ms):
    """Milliseconds from the request to the display of the frame that made it.

    The display can still show frames that were queued before the request, for
    up to IN_FLIGHT periods. After those it shows none until the loaded frame,
    so any other frame before `present` contradicts the player's own reading.
    In a shorter load a queued frame can follow `present`, and nothing in the
    dump tells it from the loaded one, so the answer is None.
    """
    rows = (folder / "latency.txt").read_text().splitlines()
    period = int(rows[0])
    frames = [tuple(map(int, row.split())) for row in rows[1:] if len(row.split()) == 3]
    # The second column is the time of display; a pending frame has none yet.
    times = sorted(f[1] for f in frames if 0 < f[1] < 2**63 - 1)
    present = request + present_ms * 1e6
    if period <= 0 or not times or times[0] > request:
        raise ValueError("SurfaceFlinger's frames do not cover the request")
    if any(request + IN_FLIGHT * period < t < present for t in times):
        raise ValueError("SurfaceFlinger showed a frame while the player was loading")
    first = min((t for t in times if t >= present), default=None)
    if first is None or first - present > IN_FLIGHT * period:
        raise ValueError(f"SurfaceFlinger showed no frame within {IN_FLIGHT} periods of present")
    if present <= request + IN_FLIGHT * period:
        return None
    return (first - request) / 1e6


def separable(values):
    return abs(statistics.mean(values)) >= max(values) - min(values)


def cell(values, absent):
    if None in values:
        return absent
    mean = statistics.mean(values)
    result = f"{mean:.3f} [{min(values):.3f}, {max(values):.3f}]"
    if len(values) > 1:
        result += " {" + ", ".join(f"{value:.3f}" for value in values) + "}"
    if not separable(values):
        result += " (not separable)"
    return result


def table(root, columns, index, title, absent):
    lines = [f"## {title}", "", "Cells show mean [minimum, maximum] {rounds} of the renderer minus `none`."
             + (" `shown` is the renderer's own value." if "shown" in columns else ""), "", "| Scene | Renderer | Launches | " + " | ".join(columns) + " |",
             "|---|---|---|" + "---|" * len(columns)]
    for scene in SCENES:
        for renderer in RENDERERS[1:]:
            for label, rounds in (("First", [0]), ("Rounds 1–5", range(1, 6))):
                differences = []
                for round_number in rounds:
                    def values(r):
                        folder = root / f"round-{round_number}-{scene}-{r}"
                        try:
                            validate(folder, scene, r)
                            return read_launch(folder, scene, r)[index]
                        except (OSError, ValueError) as error:
                            raise ValueError(f"{folder}: {error}") from error
                    differences.append([
                        a if a is None or column == "shown" else a - b
                        for column, a, b in zip(columns, values(renderer), values("none"))])
                lines.append(f"| {scene} | {renderer} | {label} | "
                             + " | ".join(cell(v, absent) for v in zip(*differences)) + " |")
    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path)
    parser.add_argument("--validate", nargs=2, metavar=("SCENE", "RENDERER"))
    args = parser.parse_args()
    try:
        if args.validate:
            validate(args.folder, *args.validate)
        else:
            print(table(args.folder, TIME, 1, "Load time (ms except bake count)", "not read")
                  + "\n\n" + table(args.folder, MEMORY, 2, "Memory", "not counted"))
    except (OSError, ValueError, IndexError) as error:
        sys.exit(f"{args.folder}: {error}")


if __name__ == "__main__":
    main()
