"""Writes unity/render-gate/stroke.json (story #1504, step 2b, Task 8).

usage: stroke_fixture.py <output path> [--one]
--one writes a document with a single stroke, for the first run of the fixture's test."""
import json
import math
import sys

BLACK, WHITE = (0.0, 0.0, 0.0), (1.0, 1.0, 1.0)
ids = iter(range(2, 1000))


def solid(colour, opacity=None):
    r, g, b = colour
    paint = {"type": "SOLID", "color": {"r": r, "g": g, "b": b, "a": 1.0}}
    return paint if opacity is None else {"opacity": opacity, **paint}


def node(name, x, y, w, h, *, fill=None, clips=False, children=()):
    made = {
        "id": f"1:{next(ids)}", "name": name, "type": "FRAME", "clipsContent": clips,
        "absoluteBoundingBox": {"x": x, "y": y, "width": w, "height": h},
    }
    if fill is not None:
        made["fills"] = [solid(fill)]
    if children:
        made["children"] = list(children)
    return made


def stroke(name, x, y, w, h, width, align, radii=None, opacity=None):
    made = node(name, x, y, w, h)
    made["strokes"] = [solid(WHITE, opacity)]
    made["strokeWeight"] = width
    made["strokeAlign"] = align
    if isinstance(radii, list):
        made["rectangleCornerRadii"] = radii
    elif radii is not None:
        made["cornerRadius"] = radii
    return made


def rotated(at, opacity):
    """Two cells of 60 units for angle `at`, one for each opacity. The 64 angles are
    different modulo a quarter turn too, and all four quarter turns are used."""
    angle = (at + 0.5) * (math.pi / 2) / 64 + (at % 4) * (math.pi / 2)
    cell = 2 * at + (0 if opacity is None else 1)
    cx, cy = 60 * (cell % 16) + 30, 60 * (cell // 16) + 30
    w, h = 40, 26
    sin, cos = abs(math.sin(angle)), abs(math.cos(angle))
    bw, bh = w * cos + h * sin, w * sin + h * cos
    made = stroke(
        f"turned-{at}" + ("" if opacity is None else "-half"), cx - bw / 2, cy - bh / 2, bw, bh, 3,
        ("INSIDE", "CENTER", "OUTSIDE")[at % 3], (None, 4, [0, 5, 2, 4])[at // 3 % 3], opacity)
    made["size"] = {"x": w, "y": h}
    made["rotation"] = angle
    return made


one = "--one" in sys.argv
if one:
    children = [stroke("thick", 20, 500, 60, 40, 30, "INSIDE")]
else:
    children = [rotated(at, opacity) for at in range(64) for opacity in (None, 0.5)]
    children += [
        stroke("thick", 20, 500, 60, 40, 30, "INSIDE"),
        stroke("zero-width", 110, 500, 60, 40, 0, "INSIDE"),
        stroke("pill", 200, 500, 120, 50, 6, "INSIDE", 130),
        stroke("zero-size", 370, 525, 0, 0, 12, "OUTSIDE"),
        node("one-clip", 420, 495, 80, 70, clips=True, children=[
            stroke("in-one-box", 430, 505, 110, 50, 10, "INSIDE")]),
        node("outer-clip", 570, 495, 100, 70, clips=True, children=[
            node("inner-clip", 590, 505, 120, 80, clips=True, children=[
                stroke("in-two-boxes", 580, 498, 110, 60, 16, "INSIDE")])]),
        stroke("cut", 20, 590, 160, 70, 12, "INSIDE"),
        stroke("cut-half", 240, 590, 160, 70, 12, "INSIDE", None, 0.5),
        node("cover", 80, 580, 40, 50, fill=BLACK),
        node("cover-half", 300, 580, 40, 50, fill=BLACK),
    ]
root = node("stroke", 0, 0, 960, 680, fill=BLACK, children=children)
document = {"document": {
    "id": "0:0", "name": "Document", "type": "DOCUMENT",
    "children": [{"id": "0:1", "name": "Page 1", "type": "CANVAS",
                  "children": [root]}]}}
with open(sys.argv[1], "w") as out:
    json.dump(document, out, indent=2)
    out.write("\n")
