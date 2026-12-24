"""Логотип Caelestia (upstream/logo.svg) в двух цветах темы для fastfetch.

draw(top, bottom) → (картинка, рисунок): картинка — готовая последовательность протокола kitty (понимают kitty и
Ghostty), рисунок — то же блоками 2×3 точки на клетку, для tmux и остальных терминалов. Обе — уже с
цветом, COLS × ROWS клеток; печатает их fastfetch (build.py fastfetch)."""
import base64
import io
import os
import subprocess
import tempfile

import numpy as np
from PIL import Image

SVG = os.path.join(os.path.dirname(os.path.abspath(__file__)), "upstream", "logo.svg")
PNG = SVG[:-3] + "png"
COLS, ROWS = 26, 9  # те же числа — в scripts/fastfetch-logo.sh


def render():
    """logo.svg → logo.png (python3 logo.py): верхний цвет красным, нижний зелёным. PNG лежит в репо, чтобы темам из
    обоев не был нужен rsvg-convert."""
    svg = open(SVG).read().replace("@top", "#ff0000").replace("@bottom", "#00ff00")
    with tempfile.NamedTemporaryFile("w", suffix=".svg") as f:
        f.write(svg)
        f.flush()
        subprocess.run(["rsvg-convert", "-w", "640", "-o", PNG, f.name], check=True)


_shape = None


def draw(top, bottom):
    global _shape
    _shape = _shape or Image.open(PNG).convert("RGBA")
    rgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))  # noqa: E731
    top, bottom = rgb(top), rgb(bottom)
    a = np.asarray(_shape, dtype=float)
    share = a[..., :1] / np.maximum(a[..., :1] + a[..., 1:2], 1)
    out = np.dstack([np.array(top) * share + np.array(bottom) * (1 - share), a[..., 3]]).round().astype("uint8")

    buf = io.BytesIO()
    Image.fromarray(out, "RGBA").quantize(64).save(buf, "PNG", optimize=True)
    data = base64.b64encode(buf.getvalue()).decode()
    parts = [data[i:i + 4096] for i in range(0, len(data), 4096)]
    picture = ""
    for i, p in enumerate(parts):
        # C=1 — курсор остаётся на месте, высоту считает терминал: пропорции не зависят от шрифта
        head = f"a=T,f=100,q=2,C=1,c={COLS}," if i == 0 else ""
        picture += f"\x1b_G{head}m={int(i < len(parts) - 1)};{p}\x1b\\"

    # клетка — 2×3 точки (Symbols for Legacy Computing), в клетке один цвет: чей больше
    small = _shape.resize((COLS * 2, ROWS * 3), Image.BOX)
    s = np.asarray(small, dtype=float)
    text = ""
    for y in range(ROWS):
        last = None
        for x in range(COLS):
            cell = s[y * 3:y * 3 + 3, x * 2:x * 2 + 2].reshape(-1, 4)
            bits = sum(1 << i for i, v in enumerate(cell[:, 3]) if v > 110)
            red, green = (cell[:, :2] * cell[:, 3:]).sum(0)
            colour = "\x1b[38;2;%d;%d;%dm" % (top if red > green else bottom)
            if bits and colour != last:
                text, last = text + colour, colour
            text += sextant(bits)
        text += "\x1b[0m\n"
    return picture, text


def sextant(bits):
    if bits in (0, 21, 42, 63):
        return {0: " ", 21: "▌", 42: "▐", 63: "█"}[bits]
    return chr(0x1FB00 + bits - 1 - (bits > 21) - (bits > 42))


if __name__ == "__main__":
    render()
