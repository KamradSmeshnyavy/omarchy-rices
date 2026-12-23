#!/usr/bin/env python3
"""zen-place.py ОБОИ ШИРИНА ВЫСОТА ДОЛЯ_W ДОЛЯ_H — где поставить часы варианта Zen (JSON в одну строку).

Маску объекта обоев вырезает плагин kamradsmeshnyavy.background (scripts/wallpaper-fx-outline map: BiRefNet, кэш по
содержимому). Здесь выбирается место: часы должны заходить за объект, но читаться — закрыта от 6 до 30 % площади и ни
одна цифра не закрыта больше чем наполовину, дата сверху свободна; ближе к верху и к середине. ДОЛЯ_W/H — размер часов в долях экрана. Ответ:
  {"mask": путь или "", "x": 0..1, "y": 0..1 (центр часов), "lum": средняя светлота под часами 0..1, "wait": вырезка в очереди}
"""
import json
import os
import subprocess
import sys

VENV = os.path.expanduser("~/.local/share/wallpaper-fx/venv/bin/python")
TOOL = os.path.expanduser("~/.config/omarchy/plugins/kamradsmeshnyavy.background/scripts/wallpaper-fx-outline")

try:
    import numpy as np
    from PIL import Image
except ImportError:
    if os.path.exists(VENV) and os.path.realpath(sys.prefix) != os.path.realpath(os.path.dirname(os.path.dirname(VENV))):
        os.execv(VENV, [VENV, os.path.abspath(__file__), *sys.argv[1:]])
    print(json.dumps({"mask": "", "x": .5, "y": .24, "lum": .3, "wait": False}))
    sys.exit(0)


def fit(img, w, h):
    """Как рисует обои Omarchy: заполнить экран, лишнее обрезать поровну."""
    s = max(w / img.width, h / img.height)
    img = img.resize((max(w, round(img.width * s)), max(h, round(img.height * s))), Image.BILINEAR)
    x, y = (img.width - w) // 2, (img.height - h) // 2
    return img.crop((x, y, x + w, y + h))


def main():
    path, sw, sh, cw, ch = sys.argv[1], *map(float, sys.argv[2:6])
    w, h = 320, round(320 * sh / sw)
    img = Image.open(path)
    img.draft("RGB", (640, 640))
    lum = np.asarray(fit(img.convert("L"), w, h), dtype=np.float32) / 255
    mask, wait = "", False
    if os.path.exists(TOOL):
        try:
            out = subprocess.run([TOOL, "map", path], capture_output=True, text=True, timeout=20).stdout.split()
            if len(out) == 3 and out[2] == "char":
                mask = out[0]
            elif out:
                # карта линий: объект ещё в очереди на вырезку либо его нет (тогда рядом лежит <ключ>.json с ok: false)
                wait = not os.path.exists(out[0].replace("-edge1-field.png", ".json"))
        except (OSError, subprocess.SubprocessError):
            pass
    bw, bh = max(8, round(cw * w)), max(4, round(ch * h))
    best = (1e9, .5, .24)
    if mask:
        g = np.asarray(fit(Image.open(mask).convert("RGB"), w, h))[..., 1] < 128
        total = np.pad(g.astype(np.float32).cumsum(0).cumsum(1), ((1, 0), (1, 0)))
        top, bottom = round(h * .06), round(h * .62) - bh
        for x in range(round(w * .05), w - bw - round(w * .05) + 1, 4):
            for y in range(top, max(top, bottom) + 1, 3):
                def share(a, b, c, d):
                    x0, x1, y0, y1 = x + round(bw * a), x + round(bw * b), y + round(bh * c), y + round(bh * d)
                    return (total[y1, x1] - total[y0, x1] - total[y1, x0] + total[y0, x0]) / max(1, (x1 - x0) * (y1 - y0))

                part = share(0, 1, .25, 1)
                worst = max(share(a, a + .22, .25, 1) for a in (.02, .24, .54, .76))
                miss = 0 if .06 <= part <= .30 else (.06 - part) * 1.5 if part < .06 else (part - .30) * 6
                cx, cy = (x + bw / 2) / w, (y + bh / 2) / h
                miss += max(0, worst - .5) * 4 + share(.2, .8, 0, .2) * 2
                cost = miss + abs(part - .17) * .4 + abs(cx - .5) * .5 + abs(cy - .27) * .5
                if cost < best[0]:
                    best = (cost, cx, cy)
    _, cx, cy = best
    x, y = round(cx * w - bw / 2), round(cy * h - bh / 2)
    under = lum[max(0, y):y + bh, max(0, x):x + bw]
    print(json.dumps({"mask": mask, "x": round(cx, 4), "y": round(cy, 4), "lum": round(float(under.mean()), 3), "wait": wait}))


main()
