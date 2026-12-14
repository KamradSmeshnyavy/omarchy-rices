#!/usr/bin/env python3
"""ASCII-ячейки для райса Wired: картинка (или свой SVG-персонаж из art/) → сетка символов 8×16 в ролях палитры.

Формат «cells» (его читает шейдер оболочки): PNG, один пиксель на ячейку, кадры друг под другом;
R — код символа (32…126), G — роль цвета символа, B — роль фона (индексы ролей wired.json → order). Рядом — JSON
(сетка, кадры, длительность кадра) и общий атлас глифов glyphs.png (95 символов × 8×16). Роли, а не цвета: одна
анимация рисуется в любой из семи палитр.

  python3 cells.py                       свои сцены из art/ → art/out/ (+ превью по палитрам)
  python3 cells.py картинка.png out/имя  любая картинка или гиф → ячейки (--columns 240 --lines 67)
  python3 cells.py ramp файл.png         лестница 16 глифов для ASCII-вида обоев (kamradsmeshnyavy.background)
  python3 cells.py plymouth каталог      12 кадров комнаты PNG в цветах текущей темы (для install-plymouth.sh)
"""
import argparse
import json
import os
import subprocess
import sys
import tempfile

import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageSequence

HERE = os.path.dirname(os.path.abspath(__file__))
import importlib.util  # noqa: E402

# build.py райса грузится под своим именем: сам он делает `import build as nb` (генератор nothing), и одноимённый
# модуль в sys.modules вернул бы его самого
_spec = importlib.util.spec_from_file_location("wired_build", os.path.join(HERE, "build.py"))
wb = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(wb)

CW, CH = 8, 16
# символы от «пустого» к «плотному»: плотность чернил на ячейку растёт по списку
RAMP = " .'`,:;-~^\"=+<>i!lI?/|)(1}{][rcvunxzjftLCJUYXZO0Qoahkbdpqwm*#MW&8%B@$"
# яркость → роль символа (от тёмного к светлому) и роль фона
FG_BANDS = [(0.10, "overlay"), (0.22, "muted"), (0.36, "subtle"), (0.52, "iris"), (0.68, "rose"),
            (0.84, "text"), (1.01, "text_bright")]
BG_BANDS = [(0.55, "base"), (0.80, "surface"), (1.01, "overlay")]

FONTS = ["CaskaydiaCove Nerd Font Mono", "CaskaydiaCove Nerd Font", "DejaVu Sans Mono"]


def font_path():
    """Файл шрифта по fc-list, не fc-match: здесь fontconfig подменяет моноширинные семейства (DotMatrix)."""
    out = subprocess.run(["fc-list", "-f", "%{file}|%{family}|%{style}\n"], capture_output=True, text=True).stdout
    rows = [r.split("|") for r in out.splitlines() if r.count("|") == 2]
    for name in FONTS:
        for want in ("SemiBold", "Regular", "Book", "Medium", ""):
            for path, fam, style in rows:
                if name in fam.split(",") and want in style and "Italic" not in style and "Oblique" not in style:
                    return path
    raise SystemExit("cells: нет моноширинного шрифта (ttf-cascadia-code-nerd или DejaVu Sans Mono)")


def atlas(dst):
    """95 печатных символов, 8×16 каждый, белым по чёрному; заодно — доля чернил каждого символа (для RAMP)."""
    font = ImageFont.truetype(font_path(), 14)
    im = Image.new("L", (95 * CW, CH), 0)
    d = ImageDraw.Draw(im)
    for i in range(95):
        ch = chr(32 + i)
        l, t, r, b = d.textbbox((0, 0), ch, font=font)
        d.text((i * CW + (CW - (r - l)) / 2 - l, (CH - 14) / 2 - 1), ch, font=font, fill=255)
    im.save(dst)
    return im


_RAMP = None


def ramp_by_ink():
    """RAMP, отсортированный по настоящей доле чернил символа в атласе текущего шрифта."""
    global _RAMP
    if _RAMP is None:
        with tempfile.TemporaryDirectory() as tmp:
            gl = np.asarray(atlas(os.path.join(tmp, "g.png")), dtype=np.float32)
        ink = {c: gl[:, (ord(c) - 32) * CW:(ord(c) - 31) * CW].mean() for c in RAMP}
        _RAMP = "".join(sorted(RAMP, key=ink.get))
    return _RAMP


def band(v, bands):
    for edge, role in bands:
        if v < edge:
            return wb.ROLES.index(role)
    return wb.ROLES.index(bands[-1][1])


def fit(img, columns, lines, mode="cover"):
    """Вписать картинку в экран сетки (columns·8 × lines·16) без искажений: cover — обрезать края, contain — поля."""
    W, H = columns * CW, lines * CH
    k = (max if mode == "cover" else min)(W / img.width, H / img.height)
    im = img.convert("L").resize((max(1, round(img.width * k)), max(1, round(img.height * k))), Image.LANCZOS)
    canvas = Image.new("L", (W, H), 0)
    canvas.paste(im, ((W - im.width) // 2, (H - im.height) // 2))
    return canvas


def to_cells(img, columns, lines, gamma=1.0, mode="cover", stretch=True):
    """Кадр → массив (lines, columns, 3): символ, роль символа, роль фона."""
    g = np.asarray(fit(img, columns, lines, mode).resize((columns * 2, lines * 2), Image.LANCZOS),
                   dtype=np.float32) / 255.0
    lum = g.reshape(lines, 2, columns, 2).mean(axis=(1, 3))
    lit = lum[lum > 0.03]  # растянуть контраст по видимой части (поля contain и чёрный фон не считаются)
    if stretch and lit.size:
        lo, hi = np.percentile(lit, [2, 99.5])
        lum = np.where(lum > 0.03, np.clip((lum - lo) / max(hi - lo, 1e-3), 0, 1) * 0.94 + 0.06, lum)
    lum = lum ** (1.0 / gamma)
    ramp = ramp_by_ink()
    idx = np.minimum((lum * (len(ramp) - 1)).round().astype(int), len(ramp) - 1)
    out = np.zeros((lines, columns, 3), dtype=np.uint8)
    out[..., 0] = np.vectorize(lambda i: ord(ramp[i]))(idx)
    out[..., 1] = np.vectorize(lambda v: band(v, FG_BANDS))(lum)
    out[..., 2] = np.vectorize(lambda v: band(v, BG_BANDS))(lum)
    out[lum < 0.04, 0] = 32
    return out


BG_SHADE = [(0.06, "base"), (0.14, "surface"), (0.24, "overlay"), (0.38, "highlight_med"), (1.01, "highlight_high")]
_GLYPHS = None


def glyph_maps():
    """Карты чернил 95 символов атласа (95, 16, 8) — для подбора символа по форме клетки."""
    global _GLYPHS
    if _GLYPHS is None:
        with tempfile.TemporaryDirectory() as tmp:
            gl = np.asarray(atlas(os.path.join(tmp, "g.png")), dtype=np.float32) / 255.0
        _GLYPHS = gl.reshape(CH, 95, CW).transpose(1, 0, 2)
    return _GLYPHS


def to_cells_shaded(img, columns, lines, gamma=1.0, mode="cover", dim=1.0):
    """Точный способ (как asciify --style shaded): символ — ближайший по форме к нормированной яркости клетки,
    роль символа — по яркости светлой части клетки, роль подложки — по тёмной; ровные клетки — плотная фактура."""
    g = np.asarray(fit(img, columns, lines, mode), dtype=np.float32) / 255.0          # (lines·16, columns·8)
    g = g ** (1.0 / gamma)
    P = g.reshape(lines, CH, columns, CW).transpose(0, 2, 1, 3).reshape(lines * columns, CH * CW)
    G = glyph_maps().reshape(95, -1)
    lo, hi = np.percentile(P, 8, axis=1), np.percentile(P, 92, axis=1)
    span = hi - lo
    N = np.clip((P - lo[:, None]) / np.maximum(span[:, None], 1e-3), 0, 1)
    d = (N * N).sum(1)[:, None] - 2 * N @ G.T + (G * G).sum(1)[None, :]
    best = d.argmin(1)
    m = P.mean(1)
    flat = span < 0.06
    ramp = ramp_by_ink()
    dens = np.array([ord(ramp[min(len(ramp) - 1, int(v * 0.6 * (len(ramp) - 1)))]) - 32 for v in np.clip(m, 0, 1)])
    best = np.where(flat, dens, best)
    mask = N > 0.5
    l_hi = np.where(flat, np.clip(m * 1.2, 0, 1), (P * mask).sum(1) / np.maximum(mask.sum(1), 1))
    l_lo = np.where(flat, m * 0.55, (P * ~mask).sum(1) / np.maximum((~mask).sum(1), 1) * 0.85)
    l_hi = np.where(m < 0.035, 0, l_hi)
    # dim < 1 — тёмный вариант: подложки к самым тёмным ролям, символы чуть тусклее
    l_lo, l_hi = l_lo * dim * dim, l_hi * (0.55 + 0.45 * dim)
    out = np.zeros((lines * columns, 3), dtype=np.uint8)
    out[:, 0] = best + 32
    out[:, 1] = np.vectorize(lambda v: band(v, FG_BANDS))(l_hi)
    out[:, 2] = np.vectorize(lambda v: band(v, BG_SHADE))(l_lo)
    out[m < 0.035, 0] = 32
    return out.reshape(lines, columns, 3)


def write(frames, dst, frame_seconds, columns, lines):
    """frames — список массивов to_cells; dst — путь без расширения."""
    os.makedirs(os.path.dirname(dst) or ".", exist_ok=True)
    Image.fromarray(np.concatenate(frames, axis=0), "RGB").save(dst + ".cells.png", optimize=True)
    with open(dst + ".cells.json", "w") as f:
        json.dump({"columns": columns, "lines": lines, "frames": len(frames), "frameSeconds": frame_seconds,
                   "cells": os.path.basename(dst) + ".cells.png", "glyphs": "glyphs.png"}, f)
        f.write("\n")


def render(cells, glyphs, roles):
    """Ячейки → картинка в цветах палитры (так же, как шейдер): превью, обои-стоп-кадр, fastfetch."""
    lines, columns, _ = cells.shape
    pal = np.array([wb.nb.hex2rgb(roles[r]) for r in wb.ROLES], dtype=np.float32)
    gl = np.asarray(glyphs, dtype=np.float32) / 255.0  # (16, 95*8)
    tiles = gl.reshape(CH, 95, CW).transpose(1, 0, 2)  # (95, 16, 8)
    ink = tiles[cells[..., 0].astype(int) - 32]  # (lines, columns, 16, 8)
    fg, bg = pal[cells[..., 1]], pal[cells[..., 2]]
    px = bg[:, :, None, None, :] + (fg - bg)[:, :, None, None, :] * ink[..., None]
    return Image.fromarray(px.transpose(0, 2, 1, 3, 4).reshape(lines * CH, columns * CW, 3).round().astype(np.uint8))


def svg_frame(path, **subst):
    src = open(path).read()
    for k, v in subst.items():
        src = src.replace("{" + k + "}", v)
    with tempfile.TemporaryDirectory() as tmp:
        s, p = os.path.join(tmp, "f.svg"), os.path.join(tmp, "f.png")
        open(s, "w").write(src)
        subprocess.run(["rsvg-convert", "-w", "1920", s, "-o", p], check=True)
        return Image.open(p).convert("RGB")


EYES_OPEN = ('<g fill="#161616"><ellipse cx="540" cy="525" rx="17" ry="13"/><ellipse cx="660" cy="525" rx="17" '
             'ry="13"/></g><g fill="#eeeeee"><circle cx="546" cy="520" r="4"/><circle cx="666" cy="520" r="4"/></g>')
EYES_SHUT = ('<g stroke="#262626" stroke-width="7" fill="none" stroke-linecap="round"><path d="M522 528 C 535 536, '
             '548 536, 560 528"/><path d="M642 528 C 655 536, 668 536, 680 528"/></g>')


def operator_frames():
    """Портрет: дыхание света экрана (12 ступеней) и одно моргание. 40 кадров по 0.12 с ≈ 5 с на цикл."""
    svg = os.path.join(HERE, "art", "operator.svg")
    seq = []
    for i in range(40):
        glow = 0.10 + 0.05 * np.sin(i / 40 * 2 * np.pi)
        eyes = EYES_SHUT if i in (31, 32) else EYES_OPEN
        seq.append((eyes, f"{glow:.3f}"))
    cache = {}
    for eyes, glow in seq:
        key = (eyes, glow)
        if key not in cache:
            cache[key] = svg_frame(svg, EYES=eyes, GLOW=glow)
        yield cache[key]


def room_frames(n=48):
    """Комната оператора (art/scene.py, своя подробная сцена): огоньки стоек мигают, строки на экранах бегут,
    свет экранов дышит. n кадров по 0.15 с."""
    sys.path.insert(0, os.path.join(HERE, "art"))
    import scene  # noqa: E402
    with tempfile.TemporaryDirectory() as tmp:
        s, pth = os.path.join(tmp, "f.svg"), os.path.join(tmp, "f.png")
        for i in range(n):
            open(s, "w").write(scene.svg(i, n))
            subprocess.run(["rsvg-convert", "-w", "1920", s, "-o", pth], check=True)
            yield Image.open(pth).convert("RGB")


def room_classic_frames():
    """Прежняя комната (art/room.svg, простая): огоньки стойки, строки на экране, свет — 48 × 0.15 с.
    Сохранена отдельными обоями 1-room-classic по просьбе пользователя."""
    svg = os.path.join(HERE, "art", "room.svg")
    rng = np.random.default_rng(7)
    leds = [(1570 + 26 * (k % 8), 278 + 80 * (k // 8)) for k in range(48)]
    period = rng.integers(3, 12, len(leds))
    phase = rng.integers(0, 12, len(leds))
    widths = rng.integers(80, 400, 64)
    for i in range(48):
        on = "".join(f'<rect x="{x}" y="{y}" width="12" height="8" fill="#e6e6e6"/>'
                     for k, (x, y) in enumerate(leds) if (i + phase[k]) % period[k] < period[k] // 2 + 1)
        rows = "".join(f'<rect x="455" y="{305 + 24 * r}" width="{widths[(r + i // 2) % 64]}" height="10"/>'
                       for r in range(10))
        glow = 0.16 + 0.04 * np.sin(i / 48 * 4 * np.pi)
        yield svg_frame(svg, LEDS=on, SCREEN=rows, GLOW=f"{glow:.3f}")


def machines_frames(n=48):
    """Машинная комната (art/machines.py, своя сцена): импульсы по трубам, огоньки, экраны. n кадров по 0.12 с."""
    sys.path.insert(0, os.path.join(HERE, "art"))
    import machines  # noqa: E402
    with tempfile.TemporaryDirectory() as tmp:
        s, pth = os.path.join(tmp, "f.svg"), os.path.join(tmp, "f.png")
        for i in range(n):
            open(s, "w").write(machines.svg(i, n))
            subprocess.run(["rsvg-convert", "-w", "1920", s, "-o", pth], check=True)
            yield Image.open(pth).convert("RGB")


def face_png(cells, glyphs, roles, dst):
    """Лицо для fastfetch: кроп портрета вокруг очков, фон прозрачный там, где ячейка пустая."""
    lines, columns, _ = cells.shape
    crop = cells[4:40, 70:170]
    im = render(crop, glyphs, roles).convert("RGBA")
    a = np.asarray(im).copy()
    base = np.array(wb.nb.hex2rgb(roles["base"]))
    a[(np.abs(a[..., :3].astype(int) - base).sum(axis=2) < 6), 3] = 0
    Image.fromarray(a).save(dst, optimize=True)


def own_scenes(out):
    """Свои сцены: лицо (полоса бара и fastfetch) и портрет на весь экран (обои, замок)."""
    os.makedirs(out, exist_ok=True)
    glyphs = atlas(os.path.join(out, "glyphs.png"))
    # крупный план: голова и плечи на весь экран (рендер 1920 px, рамка — в долях кадра)
    frames = [f.crop((int(f.width * 0.10), int(f.height * 0.12), int(f.width * 0.90), int(f.height * 0.70)))
              for f in operator_frames()]
    face = [to_cells(f, 240, 67, gamma=1.15, mode="cover") for f in frames]
    write(face, os.path.join(out, "operator"), 0.12, 240, 67)
    room = [to_cells_shaded(f, 240, 67, gamma=1.7) for f in room_frames()]
    write(room, os.path.join(out, "room"), 0.15, 240, 67)
    classic = [to_cells(f, 240, 67, gamma=0.85, mode="cover", stretch=False) for f in room_classic_frames()]
    # зин «WIRED» (art/zine.py): страница текстового хакерского зина, эмблема — портрет оператора
    sys.path.insert(0, os.path.join(HERE, "art"))
    import zine  # noqa: E402
    portrait = next(operator_frames())
    portrait = portrait.crop((int(portrait.width * 0.18), int(portrait.height * 0.10),
                              int(portrait.width * 0.82), int(portrait.height * 0.72)))
    emblem = to_cells_shaded(portrait, 46, 22, gamma=1.1, mode="cover")
    zin = zine.frames(320, 100, 24, emblem)
    write(zin, os.path.join(out, "zine"), 0.25, 320, 100)
    mach_src = list(machines_frames())
    mach = [to_cells_shaded(f, 240, 67, gamma=1.5) for f in mach_src]
    write(mach, os.path.join(out, "machines"), 0.12, 240, 67)
    # тёмный вариант: та же сцена, ниже яркость, подложки почти чёрные
    mach_dark = [to_cells_shaded(f, 240, 67, gamma=1.0, dim=0.55) for f in mach_src]
    write(mach_dark, os.path.join(out, "machines-dark"), 0.12, 240, 67)
    write(classic, os.path.join(out, "room-classic"), 0.15, 240, 67)
    for v in wb.PALETTES:
        d = os.path.join(out, v)
        os.makedirs(d, exist_ok=True)
        r = wb.roles(v)
        render(face[0], glyphs, r).save(os.path.join(d, "operator.png"), optimize=True)
        render(room[0], glyphs, r).save(os.path.join(d, "room.png"), optimize=True)
        render(classic[0], glyphs, r).save(os.path.join(d, "room-classic.png"), optimize=True)
        render(zin[0], glyphs, r).save(os.path.join(d, "zine.png"), optimize=True)
        render(mach[0], glyphs, r).save(os.path.join(d, "machines.png"), optimize=True)
        render(mach_dark[0], glyphs, r).save(os.path.join(d, "machines-dark.png"), optimize=True)
        face_png(face[0], glyphs, r, os.path.join(d, "face.png"))
    print(f"cells: operator {len(face)} и room {len(room)} кадров, превью для {len(wb.PALETTES)} палитр → {out}")


def ramp_atlas(dst, n=16):
    """Лестница глифов для ASCII-вида обоев (шейдер look.frag): n символов от пустого к самому плотному по доле
    чернил (RAMP по атласу шрифта), подряд, 8×16 каждый, белым по чёрному."""
    ramp = ramp_by_ink()
    picks = [ramp[round(i * (len(ramp) - 1) / (n - 1))] for i in range(n)]
    font = ImageFont.truetype(font_path(), 14)
    im = Image.new("L", (n * CW, CH), 0)
    d = ImageDraw.Draw(im)
    for i, ch in enumerate(picks):
        l, t, r, b = d.textbbox((0, 0), ch, font=font)
        d.text((i * CW + (CW - (r - l)) / 2 - l, (CH - 14) / 2 - 1), ch, font=font, fill=255)
    im.save(dst)
    print(f"cells: лестница «{''.join(picks)}» → {dst}")


def plymouth_frames(out, n=12):
    """Кадры комнаты для Plymouth: n PNG (каждый k-й из анимации) в цветах текущей темы Wired (иначе Rosé Pine)."""
    art = os.path.join(HERE, "art", "out")
    meta = json.load(open(os.path.join(art, "room.cells.json")))
    strip = np.asarray(Image.open(os.path.join(art, meta["cells"])).convert("RGB"))
    glyphs = Image.open(os.path.join(art, "glyphs.png")).convert("L")
    try:
        roles = json.load(open(os.path.expanduser("~/.local/state/omarchy/current/theme/wired.json")))["roles"]
    except (OSError, ValueError, KeyError):
        roles = wb.roles("rose-pine")
    L, total = meta["lines"], meta["frames"]
    step = max(1, total // n)
    os.makedirs(out, exist_ok=True)
    for k, f in enumerate(range(0, total, step)[:n]):
        render(strip[f * L:(f + 1) * L], glyphs, roles).save(os.path.join(out, f"frame-{k:02d}.png"), optimize=True)
    with open(os.path.join(out, "palette"), "w") as fh:
        fh.write(" ".join(roles[k] for k in ("base", "text", "rose", "love", "iris", "muted")) + "\n")
    print(f"cells: {min(n, len(range(0, total, step)))} кадров Plymouth → {out}")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("source", nargs="?")
    ap.add_argument("dst", nargs="?")
    ap.add_argument("--columns", type=int, default=240)
    ap.add_argument("--lines", type=int, default=67)
    ap.add_argument("--gamma", type=float, default=1.0)
    ap.add_argument("--frame-seconds", type=float, default=0.1)
    a = ap.parse_args()
    if a.source == "ramp":
        ramp_atlas(a.dst or "ascii-ramp.png")
        return
    if a.source == "plymouth":
        plymouth_frames(a.dst or ".")
        return
    if not a.source:
        own_scenes(os.path.join(HERE, "art", "out"))
        return
    if not a.dst:
        ap.error("нужен путь результата")
    im = Image.open(a.source)
    frames = [to_cells(f.convert("RGB"), a.columns, a.lines, a.gamma) for f in ImageSequence.Iterator(im)]
    write(frames, a.dst, a.frame_seconds, a.columns, a.lines)
    atlas(os.path.join(os.path.dirname(a.dst) or ".", "glyphs.png"))
    print(f"cells: {len(frames)} кадров → {a.dst}.cells.png")


if __name__ == "__main__":
    main()
