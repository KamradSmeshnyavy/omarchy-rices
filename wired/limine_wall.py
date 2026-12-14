#!/usr/bin/env python3
"""Фон меню Limine в стиле Wired: Limine рисует меню текстовым терминалом, окно и подписи — на этой картинке.

Экран W×H, отступ терминала MARGIN (одинаковый со всех сторон, term_margin) — терминал занимает прямоугольник
в центре; вокруг него рисуется окно как у замка и экрана входа Wired: шапка с блочным WIRED, «operator // boot»,
«node 00 :: pick a layer», тег «[ boot ]», черта rose под шапкой, подсказки внизу. Под окном — притемнённая
ASCII-комната оператора (cells.py, свой арт). Цвета — роли текущей темы Wired.

  python3 limine_wall.py каталог [ширина высота]   → каталог/limine-wall.png и строка «margin=… scale=…»
"""
import json
import os
import subprocess
import sys

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ORDER = ["base", "love", "pine", "gold", "foam", "iris", "rose", "text",
         "muted", "surface", "overlay", "highlight_med", "highlight_high", "iris_bright", "subtle", "text_bright"]
BLOCK = {"W": ["10001", "10001", "10001", "10101", "10101", "10101", "01010"],
         "I": ["11111", "00100", "00100", "00100", "00100", "00100", "11111"],
         "R": ["11110", "10001", "10001", "11110", "10100", "10010", "10001"],
         "E": ["11111", "10000", "10000", "11110", "10000", "10000", "11111"],
         "D": ["11100", "10010", "10001", "10001", "10001", "10010", "11100"]}


def roles():
    try:
        return json.load(open(os.path.expanduser("~/.local/state/omarchy/current/theme/wired.json")))["roles"]
    except (OSError, ValueError, KeyError):
        return dict(zip(ORDER, "#191724 #eb6f92 #31748f #f6c177 #9ccfd8 #c4a7e7 #ebbcba #e0def4 #6e6a86 #1f1d2e "
                               "#26233a #403d52 #524f67 #c4a7e7 #908caa #e0def4".split()))


def rgb(h):
    return tuple(int(h.lstrip("#")[i:i + 2], 16) for i in (0, 2, 4))


def font(size):
    out = subprocess.run(["fc-list", "-f", "%{file}|%{family}|%{style}\n"], capture_output=True, text=True).stdout
    for want in ("SemiBold", "Regular"):
        for row in out.splitlines():
            f, fam, st = (row.split("|") + ["", ""])[:3]
            if "CaskaydiaCove Nerd Font Mono" in fam.split(",") and want in st and "Italic" not in st:
                return ImageFont.truetype(f, size)
    return ImageFont.load_default(size)


def layout(W, H):
    """Отступ терминала и масштаб шрифта Limine под экран: окно ~60 % ширины, остальное — по высоте."""
    scale = 2 if W >= 2560 else 1
    margin = round(min(W * 0.20, (H - 21 * 16 * scale) / 2))
    return margin, scale


def build(out, W=2880, H=1800):
    r = roles()
    margin, scale = layout(W, H)
    os.makedirs(out, exist_ok=True)
    # притемнённая ASCII-комната
    subprocess.run([sys.executable, "-I", os.path.join(HERE, "cells.py"), "plymouth", out], check=True,
                   stdout=subprocess.DEVNULL)
    room = Image.open(os.path.join(out, "frame-00.png")).convert("RGB").resize((W, H), Image.LANCZOS)
    im = Image.blend(Image.new("RGB", (W, H), rgb(r["base"])), room, 0.5)
    d = ImageDraw.Draw(im, "RGBA")
    s = scale
    # окно: терминал + поля, шапка над ним и подсказки под ним
    tx0, ty0, tx1, ty1 = margin, margin, W - margin, H - margin
    pad, head, foot = 18 * s, 92 * s, 34 * s
    x0, y0, x1, y1 = tx0 - pad, ty0 - pad - head, tx1 + pad, ty1 + pad + foot
    d.rectangle([x0, y0, x1, y1], fill=rgb(r["base"]) + (252,), outline=rgb(r["iris"]), width=s)
    # подписи в верхней кромке
    f_small, f_mid = font(11 * s), font(13 * s)
    for text, x, col, right in (("boot :: wired", x0 + 16 * s, r["subtle"], False), ("[ boot ]", x1 - 16 * s, r["love"], True)):
        w = d.textlength(text, font=f_small)
        bx = x - w - 6 * s if right else x - 6 * s
        d.rectangle([bx, y0 - 9 * s, bx + w + 12 * s, y0 + 9 * s], fill=rgb(r["base"]))
        d.text((bx + 6 * s, y0 - 8 * s), text, font=f_small, fill=rgb(col))
    # блочное WIRED
    cell, bx, by = 4 * s, x0 + 24 * s, y0 + 26 * s
    for ch in "WIRED":
        for yy, row in enumerate(BLOCK[ch]):
            for xx, bit in enumerate(row):
                if bit == "1":
                    d.rectangle([bx + xx * cell, by + yy * cell, bx + (xx + 1) * cell - 1, by + (yy + 1) * cell - 1],
                                fill=rgb(r["text"]))
        bx += 6 * cell
    lx = bx + 18 * s
    d.text((lx, by - 2 * s), "operator // boot", font=f_mid, fill=rgb(r["text"]))
    d.text((lx, by + 16 * s), "node 00 :: pick a layer to wake up in", font=f_mid, fill=rgb(r["gold"]))
    # черта rose под шапкой (на 40 % ширины, как прогресс)
    ly = ty0 - pad - 10 * s
    d.line([x0 + 1, ly, x1 - 1, ly], fill=rgb(r["highlight_med"]), width=s)
    d.line([x0 + 1, ly, x0 + (x1 - x0) * 0.4, ly], fill=rgb(r["rose"]), width=2 * s)
    # подсказки
    hints = [("enter", "boot"), ("e", "edit"), ("c", "console"), ("↑↓", "select")]
    total = sum(d.textlength(k + " " + v, font=f_small) + 26 * s for k, v in hints)
    hx, hy = (x0 + x1) / 2 - total / 2, y1 - 24 * s
    for k, v in hints:
        d.text((hx, hy), k, font=f_small, fill=rgb(r["text"]))
        hx += d.textlength(k + " ", font=f_small)
        d.text((hx, hy), v, font=f_small, fill=rgb(r["muted"]))
        hx += d.textlength(v, font=f_small) + 26 * s
    im.save(os.path.join(out, "limine-wall.png"), optimize=True)
    print(f"margin={margin} scale={s}x{s}")


if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else "."
    W, H = (int(sys.argv[2]), int(sys.argv[3])) if len(sys.argv) > 3 else (2880, 1800)
    build(out, W, H)
