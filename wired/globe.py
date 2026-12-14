#!/usr/bin/env python3
"""Маска суши для ASCII-глобуса дашборда Wired: Natural Earth 110m land (общественное достояние) → сетка 360×180
по одному градусу → строки-пробеги в JS-модуль.

  python3 globe.py                       скачать ne_110m_land.geojson и записать land.js
  python3 globe.py land.geojson out.js   из своего файла

По умолчанию пишет в kamradsmeshnyavy.widgets/wired/land.js (рядом с DashWired.qml).
"""
import json
import os
import sys
import urllib.request

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
URL = "https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/ne_110m_land.geojson"
OUT = os.path.join(HERE, "..", "..", "..", "apps", "omarchy-shell", "plugins", "kamradsmeshnyavy.widgets", "wired",
                   "land.js")
S = 4  # растеризация в 4× и усреднение — край суши по доле клетки


def rings(geo):
    for f in geo["features"]:
        g = f["geometry"]
        polys = [g["coordinates"]] if g["type"] == "Polygon" else g["coordinates"]
        for poly in polys:
            yield poly[0]


def mask(geo):
    im = Image.new("L", (360 * S, 180 * S), 0)
    d = ImageDraw.Draw(im)
    for ring in rings(geo):
        d.polygon([((lon + 180) * S, (90 - lat) * S) for lon, lat in ring], fill=255)
    small = im.resize((360, 180), Image.BOX)
    return [[1 if small.getpixel((x, y)) >= 96 else 0 for x in range(360)] for y in range(180)]


def runs(row):
    """Строка 0/1 → длины чередующихся пробегов, начиная с моря."""
    out, cur, n = [], 0, 0
    for v in row:
        if v == cur:
            n += 1
        else:
            out.append(n)
            cur, n = v, 1
    out.append(n)
    return out


def main():
    if len(sys.argv) >= 2:
        geo = json.load(open(sys.argv[1]))
    else:
        with urllib.request.urlopen(URL, timeout=60) as r:
            geo = json.load(r)
    out = sys.argv[2] if len(sys.argv) >= 3 else OUT
    m = mask(geo)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, "w") as f:
        f.write("// Суша по одному градусу: 180 строк (широта 90 → −90), в каждой — длины пробегов «море, суша, море…»\n"
                "// по долготе от −180. Natural Earth 110m land, общественное достояние; omarchy-themes/rices/wired/globe.py\n"
                ".pragma library\n\nvar rows = " + json.dumps([runs(r) for r in m], separators=(",", ":")) + "\n\n"
                "function grid() {\n  var g = []\n  for (var y = 0; y < rows.length; y++) {\n"
                "    var r = [], land = 0\n    for (var i = 0; i < rows[y].length; i++) {\n"
                "      for (var k = 0; k < rows[y][i]; k++) r.push(land)\n      land = 1 - land\n    }\n"
                "    g.push(r)\n  }\n  return g\n}\n")
    print(f"globe: {sum(map(sum, m))} клеток суши → {out}")


if __name__ == "__main__":
    main()
