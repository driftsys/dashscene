"""Print each renderer's own values, and painter minus Canvas paired by round.

Cells show the mean and the range of the five rounds. "Not separable" follows
the rule of the session's tables: the mean is smaller than the range.

Run from the repository root: python3 -B docs/archive/<this directory>/direct.py
"""
import importlib.util
import statistics
from pathlib import Path

here = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("table", "measure/android/unity-load-memory-table.py")
table = importlib.util.module_from_spec(spec)
spec.loader.exec_module(table)


def values(round_number, scene, renderer):
    folder = here / "session" / f"round-{round_number}-{scene}-{renderer}"
    _, times, memory = table.read_launch(folder, scene, renderer)
    time = dict(zip(table.TIME, times))
    size = dict(zip(table.MEMORY, memory))
    return (time["present"], time["shown"], size["TOTAL PSS KiB"] / 1024,
            size["Graphics KiB"] / 1024, size["Native Heap KiB"] / 1024)


def line(cells, difference=False):
    if None in cells:
        return "not read"
    text = f"{statistics.mean(cells):.1f} [{min(cells):.1f}, {max(cells):.1f}]"
    return text if not difference or table.separable(cells) else text + " (not separable)"


names = ("present ms", "shown ms", "total PSS MiB", "Graphics MiB", "Native Heap MiB")
for index, name in enumerate(names):
    print(f"{name}\n")
    print("| Scene | none | painter | Canvas | painter minus Canvas |\n| --- | --- | --- | --- | --- |")
    for scene in table.SCENES:
        read = {r: [values(n, scene, r)[index] for n in range(1, 6)] for r in table.RENDERERS}
        paired = [p - c for p, c in zip(read["painter"], read["canvas"])]
        print(f"| {scene} | " + " | ".join(line(read[r]) for r in table.RENDERERS) + f" | {line(paired, True)} |")
    print()
