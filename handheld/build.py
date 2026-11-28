#!/usr/bin/env python3
"""Темы handheld-* — пиксельный райс Handheld (свой): весь стол — экран карманной консоли в четыре тона, сетка LCD,
без полупрозрачности. 27 вариантов: четыре своих (dmg, pocket, virtual, amber) и 23 открытые 4-тонные палитры с
Lospec (автор — в PALETTES и README), плюс custom — свои четыре цвета (omarchy-handheld-colors, ../handheld/colors.py).

Тоны c0…c3 — от тёмного к светлому. Экран: фон — c3, текст — c0; у «перевёрнутых» (invert: светятся на тёмном) —
наоборот. Всё в теме — только из этих четырёх тонов (где не хватает контраста для чтения, тон чуть сдвигается).

Кроме тем приложений (поверх ../nothing/build.py) пишет:
  handheld.json         — тоны экрана и корпуса для оболочки;
  hh/<спрайт>.png       — консоль, картридж, сердце и предметы в четыре тона;
  apps/fastfetch.jsonc  — консоль полублоками (apps/handheld-logo.txt);
  backgrounds/          — 1-scene.png (холмы и солнце генератора) и обои пользователя из ~/Wallpapers, сведённые в
                          четыре тона с сеткой LCD (0-original / 0r-*, в git не входят).

  python3 build.py              все варианты
  python3 build.py dmg kirokaze выбранные
"""
import json
import math
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "nothing"))
sys.path.insert(0, os.path.join(HERE, "..", "pixel"))
import build as nb  # noqa: E402
import kit  # noqa: E402
from palettes import contrast  # noqa: E402

# id: (название, автор палитры (Lospec) или "", четыре тона, invert)
PALETTES = {
    "dmg": ("Зелёный", "", ["#0f380f", "#306230", "#8bac0f", "#9bbc0f"], False),
    "pocket": ("Серый", "", ["#222420", "#4e5340", "#8b9474", "#c5cba8"], False),
    "virtual": ("Красный", "", ["#0c0000", "#4a0000", "#a00000", "#ff3030"], True),
    "amber": ("Янтарь", "", ["#110900", "#462700", "#b8740e", "#ffc34d"], True),
    "bgb": ("Nintendo Gameboy (bgb)", "", ["#081820", "#346856", "#88c070", "#e0f8d0"], False),
    "kirokaze": ("Kirokaze Gameboy", "Kirokaze", ["#332c50", "#46878f", "#94e344", "#e2f3e4"], False),
    "icecream": ("Ice Cream GB", "Kerrie Lake", ["#7c3f58", "#eb6b6f", "#f9a875", "#fff6d3"], False),
    "mist": ("Mist GB", "Kerrie Lake", ["#2d1b00", "#1e606e", "#5ab9a8", "#c4f0c2"], False),
    "rustic": ("Rustic GB", "Kerrie Lake", ["#2c2137", "#764462", "#a96868", "#edb4a1"], False),
    "hollow": ("Hollow", "Poltergasm", ["#0f0f1b", "#565a75", "#c6b7be", "#fafbf6"], False),
    "ayy4": ("AYY4", "Polyducks", ["#00303b", "#ff7777", "#ffce96", "#f1f2da"], False),
    "spacehaze": ("SpaceHaze", "WildLeoKnight", ["#0b0630", "#6b1fb1", "#cc3495", "#f8e3c4"], False),
    "coldfire": ("Coldfire GB", "Kerrie Lake", ["#46425e", "#5b768d", "#d17c7c", "#f6c6a8"], False),
    "nymph": ("Nymph GB", "Kerrie Lake", ["#2c2137", "#446176", "#3fac95", "#a1ef8c"], False),
    "blkaqu4": ("BLK AQU4", "BurakoIRL", ["#002b59", "#005f8c", "#00b9be", "#9ff4e5"], False),
    "links": ("Links Awakening (SGB)", "", ["#5a3921", "#6b8c42", "#7bc67b", "#ffffb5"], False),
    "gold": ("Gold GB", "Isa", ["#210b1b", "#4d222c", "#9d654c", "#cfab51"], False),
    "andrade": ("Andrade Gameboy", "", ["#202020", "#5e6745", "#aeba89", "#e3eec0"], False),
    "nostalgia": ("Nostalgia", "WildLeoKnight", ["#405010", "#708028", "#a0a840", "#d0d058"], False),
    "pumpkin": ("Pumpkin GB", "Isa", ["#142b23", "#19692c", "#e06e16", "#f7db7e"], False),
    "redisdead": ("Red is Dead", "Devine Devine", ["#11070a", "#860020", "#ff0015", "#fffcfe"], False),
    "grapefruit": ("Grapefruit", "", ["#65296c", "#b76591", "#f4b26b", "#fff5dd"], False),
    "moonlight": ("Moonlight GB", "Tofu", ["#0f052d", "#203671", "#36868f", "#5fc75d"], True),
    "velvet": ("Velvet Cherry GB", "Klafooty", ["#2d162c", "#412752", "#683a68", "#9775a6"], True),
    "lava": ("Lava-GB", "Aero", ["#051f39", "#4a2480", "#c53a9d", "#ff8e80"], False),
    "wish": ("Wish GB", "Kerrie Lake", ["#622e4c", "#7550e8", "#608fcf", "#8be5ff"], False),
    "nso": ("DMG-NSO", "", ["#214231", "#426b29", "#6c9421", "#8cad28"], False),
}
# свои четыре цвета: ~/.config/omarchy/handheld-custom.json (пишет omarchy-handheld-colors), сборка — в ~/.config/…
CUSTOM_CFG = os.path.expanduser("~/.config/omarchy/handheld-custom.json")
# как сводить обои в четыре тона: pixel — размер пикселя, grid — сетка LCD (0 — нет), dither — сила дизеринга,
# map — tones (по яркости, как экран консоли) | nearest (ближайший из четырёх цветов); панель настроек → «ОБОИ»
WALLS_CFG = os.path.expanduser("~/.config/omarchy/handheld-walls.json")
WALLS_DEFAULT = {"pixel": 4, "grid": 0.12, "dither": 0.19, "map": "tones"}


def walls_cfg():
    try:
        d = json.load(open(WALLS_CFG))
    except (OSError, ValueError):
        d = {}
    return {**WALLS_DEFAULT, **{k: d[k] for k in WALLS_DEFAULT if k in d}}

# обои пользователя (первое — 0-original) — сводятся в четыре тона с сеткой LCD
WALLS = [("island", "tropic_island_day.jpg"), ("space", "space.png"), ("pacman", "pacman-ghosts.png"),
         ("earth", "pixel-earth.png"), ("galaxy", "pixel-galaxy.png"), ("moon-car", "voyager-10.jpg")]


def variant(v):
    name, author, tones, inv = PALETTES[v]
    return {"name": name, "author": author, "c": list(tones), "invert": inv}


def readable(c, bg, need, dark_text):
    for _ in range(60):
        if contrast(c, bg) >= need:
            break
        c = nb.mix(c, "#000000" if dark_text else "#ffffff", 0.06)
    return c


def screen(t):
    """(фон, текст, средний тёмный, средний светлый) экрана: обычный — c3 / c0, перевёрнутый — c0 / c3."""
    c = t["c"]
    return (c[0], c[3], c[2], c[1]) if t["invert"] else (c[3], c[0], c[1], c[2])


def palette(v, t=None):
    t = t or variant(v)
    bg, ink, mid, soft = screen(t)
    light = kit_lum(bg) > 0.45
    r = lambda c, need=4.5: readable(c, bg, need, light)  # noqa: E731
    ink = r(ink)   # текст — не ниже 4.5 к фону (у бархатной вишни тоны близки; у своих цветов — какие угодно)
    p = {
        "mode": "light" if light else "dark", "title": "Handheld " + t["name"], "name": f"handheld-{v}",
        "out": os.path.join(HERE, v),
        "bg": bg, "panel": nb.mix(bg, soft, 0.5), "raised": soft, "line": nb.mix(soft, mid, 0.5),
        "fg": ink, "dim": r(mid), "comment": r(mid, 3), "accent": r(mid, 3), "on_accent": bg,
        "selection": nb.mix(bg, mid, 0.4),
        "error": r(ink), "info": r(mid), "warn": r(mid), "hint": r(mid), "ok": r(mid),
        "diff_add": nb.mix(bg, mid, 0.25), "diff_del": nb.mix(bg, ink, 0.25), "diff_change": nb.mix(bg, soft, 0.5),
        # одноцветный синтаксис в тонах экрана: ключевые и типы — текст, строки и числа — средний тон
        "keyword": ink, "string": r(mid), "number": r(nb.mix(mid, ink, 0.3)), "type": ink, "function": r(nb.mix(ink, mid, 0.35)),
        "property": r(nb.mix(mid, ink, 0.5)), "special": ink, "constant": r(nb.mix(mid, ink, 0.6)), "ansi_yellow": r(mid),
        "min_de": 0,
    }
    if light:
        p["light_mode_file"] = True
    p["wallpapers"] = lambda pp, d, v=v, t=t: walls(v, t, d)
    return p


def kit_lum(h):
    r, g, b = kit.hex2rgb(h)
    return (0.299 * r + 0.587 * g + 0.114 * b) / 255


# ── сцена генератора: холмы, солнце, облака, дерево и герой (320×200 → 2880×1800) ──
def scene(t, dst, grid=0.0):
    from PIL import ImageDraw
    c = t["c"]
    sky, hill, ground, ink = (c[3], c[1], c[0], c[0]) if not t["invert"] else (c[0], c[1], c[2], c[3])
    light = c[2]
    img = kit.canvas(sky)
    d = ImageDraw.Draw(img)
    for y in range(-14, 15):
        for x in range(-14, 15):
            if x * x + y * y <= 160:
                d.point((250 + x, 46 + y), fill=light)
    for a in range(16):
        rr = 20 + (a % 2) * 3
        d.rectangle([250 + int(math.cos(a / 16 * 6.283) * rr), 46 + int(math.sin(a / 16 * 6.283) * rr),
                     251 + int(math.cos(a / 16 * 6.283) * rr), 47 + int(math.sin(a / 16 * 6.283) * rr)], fill=light)
    for cx, cy in ((40, 40), (140, 62), (200, 30)):
        d.rectangle([cx, cy + 5, cx + 36, cy + 11], fill=light)
        d.rectangle([cx + 7, cy, cx + 22, cy + 5], fill=light)
    for x in range(kit.LOW_W):
        h = 132 - abs(math.sin(x * 0.03)) * 30
        d.line([(x, int(h)), (x, kit.LOW_H)], fill=hill)
    d.rectangle([0, 160, kit.LOW_W, kit.LOW_H], fill=ground)
    for x in range(0, kit.LOW_W, 6):
        d.rectangle([x, 157 + (x % 12 == 0), x + 2, 160], fill=ground)
    d.rectangle([272, 126, 278, 160], fill=ink)
    for y in range(-16, 17):
        for x in range(-16, 17):
            if x * x + y * y <= 230:
                d.point((275 + x, 112 + y), fill=ink)
    cols = {"k": ink, "s": light, "W": sky, "w": sky, "e": light, "h": light, "b": hill, "r": hill}
    kit.draw(img, "hero", 196, 144, cols)
    kit.save_scene(img, dst, grid=grid, dark=c[0])


def walls(v, t, out_dir):
    os.makedirs(out_dir, exist_ok=True)
    tones = list(t["c"])
    wc = walls_cfg()
    # сцена генератора: своя крупная сетка пикселей, из настроек — только сетка LCD
    scene(t, os.path.join(out_dir, "1-scene.png"), grid=float(wc["grid"]))
    for i, (stem, rel) in enumerate(WALLS):
        src = os.path.join(kit.WALLS, rel)
        if not os.path.isfile(src):
            continue
        dst = os.path.join(out_dir, ("0-original" if i == 0 else f"0r-{stem}") + ".png")
        stamp = os.path.join(out_dir, "." + os.path.basename(dst) + ".src")   # скрытая метка: из чего и в каких тонах
        key = json.dumps([rel, tones, wc])
        if os.path.exists(dst) and os.path.exists(stamp) and open(stamp).read() == key:
            continue
        kit.quantize(src, dst, tones, pixel=int(wc["pixel"]), dither=float(wc["dither"]), tones=wc["map"] != "nearest",
                     grid=float(wc["grid"]))
        open(stamp, "w").write(key)


# ── файлы райса поверх тем nothing ─────────────────────────────────────────

def tokens(v, t):
    bg, ink, mid, soft = screen(t)
    return {"rice": "handheld", "variant": v, "title": "Handheld " + t["name"], "author": t["author"],
            "c0": t["c"][0], "c1": t["c"][1], "c2": t["c"][2], "c3": t["c"][3], "invert": t["invert"],
            "bg": bg, "ink": ink, "mid": mid, "soft": soft,
            "font": "Press Start 2P", "mono": "Departure Mono"}


def sprite_colors(t):
    bg, ink, mid, soft = screen(t)
    return {"k": ink, "w": soft, "g": bg, "r": mid, "W": bg, "s": mid, "e": mid, "h": mid, "b": soft, "y": mid,
            "c": mid, "n": soft, "N": ink, "m": mid, "p": mid, "f": mid}


def sprites(t, out):
    cols = sprite_colors(t)
    for name in list(kit.HANDHELD) + ["star", "skull", "antenna", "horn", "gem", "cat", "cat-sleep", "mic", "mic-off",
                                      "star-off", "candle", "candle-off", "door", "camera", "wrench", "radio", "potion"]:
        kit.png(name, cols, os.path.join(out, "hh", name + ".png"))


def hypr_lua(v, t):
    bg, ink, mid, soft = screen(t)
    return f"""-- Handheld {t['name']}: рамка окна — текст экрана, у неактивного — светлый средний тон (omarchy-themes/rices/handheld/build.py).
hl.config({{
	general = {{ col = {{ active_border = "rgb({ink.lstrip('#')})", inactive_border = "rgb({soft.lstrip('#')})" }} }},
	group = {{ col = {{ border_active = "rgb({ink.lstrip('#')})", border_inactive = "rgb({soft.lstrip('#')})" }} }},
}})
"""


def fastfetch_conf(v, t):
    bg, ink, mid, soft = screen(t)
    e = lambda h: "38;2;%d;%d;%d" % kit.hex2rgb(h)  # noqa: E731
    esc = lambda h: "\x1b[%sm" % e(h)  # noqa: E731
    sw = "".join("\x1b[48;2;%d;%d;%dm    " % kit.hex2rgb(c) for c in t["c"])
    mod = lambda typ, key, fmt=None: dict({"type": typ, "key": key}, **({"format": fmt} if fmt else {}))  # noqa: E731
    custom = lambda s: {"type": "custom", "format": s}  # noqa: E731
    conf = {
        "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
        "logo": {"type": "file-raw", "source": "~/.local/state/omarchy/current/theme/apps/handheld-logo.txt",
                 "padding": {"top": 1, "left": 2, "right": 4}},
        "display": {"separator": " ", "color": {"keys": e(mid), "title": e(ink), "output": e(ink), "separator": e(mid)},
                    "key": {"width": 9}},
        "modules": [
            custom(esc(ink) + "PRESS START"), custom(esc(mid) + "▀" * 22),
            mod("title", "PLAYER 1", "{user-name}@{host-name}"), mod("os", "SYSTEM", "{pretty-name}"),
            mod("wm", "CARTRIDGE", "{pretty-name}"), mod("shell", "SHELL", "{pretty-name}"),
            mod("uptime", "PLAYTIME"), mod("memory", "RAM", "{used} / {total}"),
            "break", custom(sw + "\x1b[0m"),
        ],
    }
    return f"// Handheld {t['name']}: omarchy-themes/rices/handheld/build.py\n" + json.dumps(conf, indent=2, ensure_ascii=False) + "\n"


def make(v, out=None, name=None, t=None):
    t = t or variant(v)
    p = palette(v, t)
    if out:
        p["out"], p["name"] = out, name
    nb.PALETTES[v] = p
    nb.build(v)
    out = p["out"]
    f = os.path.join(out, "colors.toml")
    lines = open(f).read().split("\n")
    credit = f"; палитра {t['name']} — {t['author']}, Lospec" if t["author"] else ""
    lines[0] = f"# {p['title']} — omarchy-rices/handheld (свой пиксельный райс{credit}; сборка: build.py поверх ../nothing/build.py)."
    open(f, "w").write("\n".join(lines))
    open(os.path.join(out, "hyprland.lua"), "w").write(hypr_lua(v, t))
    with open(os.path.join(out, "handheld.json"), "w") as fh:
        json.dump(tokens(v, t), fh, indent=1, ensure_ascii=False)
        fh.write("\n")
    open(os.path.join(out, "apps", "handheld-logo.txt"), "w").write(kit.ansi_logo("console", sprite_colors(t)))
    open(os.path.join(out, "apps", "fastfetch.jsonc"), "w").write(fastfetch_conf(v, t))
    sprites(t, out)
    shutil.copyfile(os.path.join(HERE, "starship.toml"), os.path.join(out, "starship.toml"))


DYNAMIC_BASE = "dmg"
DYNAMIC_MODE = "light"


def base_modes():
    return {v: palette(v)["mode"] for v in PALETTES}


def dynamic(s, out, name, base=DYNAMIC_BASE, scheme="wallpaper", flip=False):
    """Тема из обоев: четыре тона — от фона обоев к его акценту (тёмный → светлый)."""
    a, b = s.get("background", "#101010"), s["accent"]
    lo, hi = (a, b) if kit_lum(a) < kit_lum(b) else (b, a)
    t = {"name": "Dynamic", "author": "", "c": [lo, nb.mix(lo, hi, 0.35), nb.mix(lo, hi, 0.7), hi], "invert": False}
    make("dynamic", out, name, t)


if __name__ == "__main__":
    for v in [a for a in sys.argv[1:] if not a.startswith("--")] or list(PALETTES):
        make(v)
