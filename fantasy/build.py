#!/usr/bin/env python3
"""Темы fantasy-* — пиксельный райс Fantasy (свой): стол — выдуманная 16-цветная консоль со встроенным редактором
(как у фэнтези-консолей): красная строка редактора, вкладки, спрайты, карта тайлов. 12 открытых 16-цветных палитр
(Lospec; автор — в PALETTES и README) и custom — свои 16 цветов (omarchy-fantasy-colors, ../fantasy/colors.py).

Роли (фон, текст, красный, синий…) выбираются из 16 цветов палитры автоматически: фон — самый тёмный, текст — самый
светлый, остальные — ближайший цвет палитры к образцу роли. Терминал (ANSI 16) — тоже цвета палитры как есть (где не
хватает контраста для чтения, цвет чуть сдвигается).

Кроме тем приложений (поверх ../nothing/build.py) пишет:
  fantasy.json          — 16 цветов и роли для оболочки;
  fx/<спрайт>.png       — спрайты набора в цветах палитры;
  apps/fastfetch.jsonc  — герой полублоками (apps/fantasy-logo.txt) и полоска 16 цветов;
  backgrounds/          — 1-scene.png (карта тайлов генератора) и обои пользователя из ~/Wallpapers, сведённые к
                          16 цветам с дизерингом (0-original / 0r-*, в git не входят).

  python3 build.py              все варианты
  python3 build.py pico8 db16   выбранные
"""
import colorsys
import json
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "nothing"))
sys.path.insert(0, os.path.join(HERE, "..", "pixel"))
import build as nb  # noqa: E402
import kit  # noqa: E402
from palettes import contrast  # noqa: E402

# id: (название, автор палитры, 16 цветов в порядке автора)
PALETTES = {
    "sweetie16": ("Sweetie 16", "GrafxKid", "1a1c2c 5d275d b13e53 ef7d57 ffcd75 a7f070 38b764 257179 29366f 3b5dc9 41a6f6 73eff7 f4f4f4 94b0c2 566c86 333c57"),
    "pico8": ("PICO-8", "Lexaloffle", "000000 1d2b53 7e2553 008751 ab5236 5f574f c2c3c7 fff1e8 ff004d ffa300 ffec27 00e436 29adff 83769c ff77a8 ffccaa"),
    "endesga16": ("Endesga 16", "ENDESGA", "e4a672 b86f50 743f39 3f2832 9e2835 e53b44 fb922b ffe762 63c64d 327345 193d3f 4f6781 afbfd2 ffffff 2ce8f4 0484d1"),
    "db16": ("DB16", "DawnBringer", "140c1c 442434 30346d 4e4a4e 854c30 346524 d04648 757161 597dce d27d2c 8595a1 6daa2c d2aa99 6dc2ca dad45e deeed6"),
    "arne16": ("Arne 16", "Arne Niklas Jansson", "000000 9d9d9d ffffff be2633 e06f8b 493c2b a46422 eb8931 f7e26b 2f484e 44891a a3ce27 1b2632 005784 31a2f2 b2dcef"),
    "na16": ("Na16", "Nauris", "8c8fae 584563 3e2137 9a6348 d79b7d f5edba c0c741 647d34 e4943a 9d303b d26471 70377f 7ec4c1 34859d 17434b 1f0e1c"),
    "steamlords": ("Steam Lords", "Slynyrd", "213b25 3a604a 4f7754 a19f7c 77744f 775c4f 603b3a 3b2137 170e19 2f213b 433a60 4f5277 65738c 7c94a1 a0b9ba c0d1cc"),
    "aap16": ("AAP-16", "Adigun A. Polack", "070708 332222 774433 cc8855 993311 dd7711 ffdd55 ffff33 55aa44 115522 44eebb 3388dd 5544aa 555577 aabbbb ffffff"),
    "bubblegum16": ("Bubblegum 16", "PineappleOnPizza", "16171a 7f0622 d62411 ff8426 ffd100 fafdff ff80a4 ff2674 94216a 430067 234975 68aed4 bfff3c 10d275 007899 002859"),
    "islandjoy16": ("Island Joy 16", "Kerrie Lake", "ffffff 6df7c1 11adc1 606c81 393457 1e8875 5bb361 a1e55a f7e476 f99252 cb4d68 6a3771 c92464 f48cb6 f7b69e 9b9c82"),
    "c64": ("Commodore 64", "Pepto", "000000 626262 898989 adadad ffffff 9f4e44 cb7e75 6d5412 a1683c c9d487 9ae29b 5cab5e 6abfc6 887ecb 50459b a057a3"),
    "cga": ("CGA 16", "IBM PC", "000000 0000aa 00aa00 00aaaa aa0000 aa00aa aa5500 aaaaaa 555555 5555ff 55ff55 55ffff ff5555 ff55ff ffff55 ffffff"),
}
# свои 16 цветов: ~/.config/omarchy/fantasy-custom.json (пишет omarchy-fantasy-colors), сборка — в ~/.config/…
CUSTOM_CFG = os.path.expanduser("~/.config/omarchy/fantasy-custom.json")
# как сводить обои: pixel — размер пикселя, dither — сила дизеринга Байера, grid — сетка (0 — нет); панель настроек
WALLS_CFG = os.path.expanduser("~/.config/omarchy/fantasy-walls.json")
WALLS_DEFAULT = {"pixel": 4, "dither": 0.22, "grid": 0.0}

# обои пользователя (первое — 0-original)
WALLS = [("city", "city.png"), ("pitstop", "pitstop.png"), ("alley", "pixel-alley.png"), ("street", "main-street.png"),
         ("japan", "japan-alley.png"), ("coffee", "coffee-shop.png"), ("harbor", "city-harbor.png"),
         ("haven", "haven-city.jpg")]

# образцы ролей: роль берёт ближайший цвет палитры (кроме фона и текста)
ROLE_SAMPLES = [("red", "#e03040"), ("blue", "#3070e0"), ("green", "#40c050"), ("yellow", "#ffd040"),
                ("orange", "#f08030"), ("cyan", "#50e0f0"), ("magenta", "#c050c0"), ("skin", "#f0b090"),
                ("brown", "#8b5a3c"), ("pink", "#ff80a8")]


def walls_cfg():
    try:
        d = json.load(open(WALLS_CFG))
    except (OSError, ValueError):
        d = {}
    return {**WALLS_DEFAULT, **{k: d[k] for k in WALLS_DEFAULT if k in d}}


def variant(v):
    name, author, cs = PALETTES[v]
    return {"name": name, "author": author, "c": ["#" + c for c in cs.split()]}


def lum(h):
    r, g, b = kit.hex2rgb(h)
    return (0.299 * r + 0.587 * g + 0.114 * b) / 255


def sat(h):
    return colorsys.rgb_to_hsv(*[v / 255 for v in kit.hex2rgb(h)])[1]


def dist(a, b):
    a, b = kit.hex2rgb(a), kit.hex2rgb(b)
    return 3 * (a[0] - b[0]) ** 2 + 4 * (a[1] - b[1]) ** 2 + 2 * (a[2] - b[2]) ** 2


def roles(c):
    """Роли из 16 цветов: bg / fg / panel / line / dim и цветные по образцам."""
    s = sorted(c, key=lum)
    bg, fg = s[0], s[-1]
    r = {"bg": bg, "fg": fg, "panel": s[1], "dim": min(s[4:12], key=sat)}
    used = {bg, fg}
    for k, t in ROLE_SAMPLES:
        free = [x for x in c if x not in used] or c
        r[k] = min(free, key=lambda x: dist(x, t))
        if k in ("red", "blue", "green", "yellow"):
            used.add(r[k])
    return r


def readable(c, bg, need):
    for _ in range(60):
        if contrast(c, bg) >= need:
            break
        c = nb.mix(c, "#ffffff", 0.06)
    return c


def palette(v, t=None):
    t = t or variant(v)
    R = roles(t["c"])
    bg = R["bg"]
    r = lambda c, need=4.5: readable(c, bg, need)  # noqa: E731
    # акцент — красная строка редактора; текст на нём — что контрастнее: фон или белый
    on_acc = bg if contrast(bg, R["red"]) >= contrast(R["fg"], R["red"]) else R["fg"]
    p = {
        "mode": "dark", "title": "Fantasy " + t["name"], "name": f"fantasy-{v}", "out": os.path.join(HERE, v),
        "bg": bg, "panel": nb.mix(bg, R["panel"], 0.6), "raised": R["panel"], "line": nb.mix(R["panel"], R["dim"], 0.4),
        "fg": r(R["fg"], 7), "dim": r(R["dim"]), "comment": r(R["dim"], 3), "accent": r(R["red"], 3), "on_accent": on_acc,
        "selection": nb.mix(bg, R["blue"], 0.45),
        "error": r(R["red"]), "info": r(R["blue"]), "warn": r(R["orange"]), "hint": r(R["cyan"]), "ok": r(R["green"]),
        "diff_add": nb.mix(bg, R["green"], 0.25), "diff_del": nb.mix(bg, R["red"], 0.25), "diff_change": nb.mix(bg, R["blue"], 0.25),
        # синтаксис цветами палитры, как в редакторе кода фэнтези-консоли
        "keyword": r(R["pink"]), "string": r(R["green"]), "number": r(R["orange"]), "type": r(R["yellow"]),
        "function": r(R["blue"]), "property": r(R["cyan"]), "special": r(R["magenta"]), "constant": r(R["skin"]),
        "ansi_yellow": r(R["yellow"]),
        "min_de": 0,  # 16 цветов: роли синтаксиса могут совпасть — это цвета палитры как есть
    }
    a = [p["line"], r(R["red"]), r(R["green"]), r(R["yellow"]), r(R["blue"]), r(R["magenta"]), r(R["cyan"]), r(R["dim"])]
    p["ansi16"] = a + [r(R["dim"], 3), r(R["pink"]), r(nb.mix(R["green"], "#ffffff", 0.2)), r(nb.mix(R["yellow"], "#ffffff", 0.2)),
                       r(nb.mix(R["blue"], "#ffffff", 0.2)), r(R["pink"]), r(nb.mix(R["cyan"], "#ffffff", 0.2)), p["fg"]]
    p["wallpapers"] = lambda pp, d, v=v, t=t: walls(v, t, d)
    return p


# ── сцена генератора: карта тайлов 8×8 (луг, река, лес, дорога, домики, герой) ──
def scene(t, dst, grid=0.0):
    """Карта тайлов 8×8 на 160×100 (×2 → 320×200 → 2880×1800): луг, река с мостом, дорога, лес, домики, герой."""
    import math
    from PIL import Image, ImageDraw
    R = roles(t["c"])
    def hue(x):
        return colorsys.rgb_to_hsv(*[v / 255 for v in kit.hex2rgb(x)])[0] * 360
    greens = [x for x in t["c"] if 70 <= hue(x) <= 170 and sat(x) > 0.25 and 0.15 < lum(x) < 0.75]
    grass = min(greens or t["c"], key=lambda x: dist(x, "#3a8a44"))
    darker = [x for x in t["c"] if lum(x) < lum(grass) - 0.08 and x != R["bg"]] or [x for x in t["c"] if x != grass]
    leaf = min(darker, key=lambda x: dist(x, "#1d4a34"))
    img = Image.new("RGB", (160, 100), grass)
    d = ImageDraw.Draw(img)
    rnd = kit.Rng(16)
    T, W, H = 8, 20, 13
    for _ in range(260):
        d.point((int(rnd() * 160), int(rnd() * 100)), fill=leaf)
    # река
    rows = {}
    for tx in range(W):
        cy = int(7 + math.sin(tx * 0.55) * 1.5)
        rows[tx] = cy
        d.rectangle([tx * T, cy * T, tx * T + T - 1, cy * T + T + 3], fill=R["blue"])
        d.line([(tx * T + 1, cy * T + 3), (tx * T + 4, cy * T + 3)], fill=R["cyan"])
    # дорога и мост
    rx = 7 * T
    d.rectangle([rx, 0, rx + T - 1, 100], fill=R["brown"])
    for y in range(2, 100, 6):
        d.point((rx + 3, y), fill=R["skin"])
    cy = rows[7]
    d.rectangle([rx - 2, cy * T - 1, rx + T + 1, cy * T + T + 4], fill=R["orange"])
    for i in range(0, 12, 3):
        d.line([(rx - 2 + i, cy * T - 1), (rx - 2 + i, cy * T + T + 4)], fill=R["brown"])

    def tree(x, y):
        d.polygon([(x + 4, y), (x + 8, y + 7), (x, y + 7)], fill=leaf)
        d.rectangle([x + 3, y + 7, x + 4, y + 8], fill=R["brown"])
    for _ in range(22):
        tree(int(rnd() * 5) * T + int(rnd() * 3), int(rnd() * 4) * T + int(rnd() * 3))
    for _ in range(16):
        tree((14 + int(rnd() * 6)) * T, (9 + int(rnd() * 3)) * T + int(rnd() * 3))
    for hx, hy, roof in ((9, 1, R["red"]), (12, 2, R["pink"]), (10, 4, R["orange"])):
        x, y = hx * T, hy * T
        d.rectangle([x, y + 6, x + 11, y + 13], fill=R["skin"])
        d.polygon([(x - 1, y + 7), (x + 5, y + 1), (x + 12, y + 7)], fill=roof)
        d.rectangle([x + 4, y + 9, x + 6, y + 13], fill=R["brown"])
        d.point((x + 9, y + 9), fill=R["yellow"])
    for _ in range(26):
        d.point((int(rnd() * 160), int(rnd() * 100)), fill=[R["yellow"], R["pink"], R["fg"]][int(rnd() * 3)])
    cols = sprite_colors(t)
    kit.draw(img, "chest", 15 * T, 4 * T, cols)
    img = img.resize((kit.LOW_W, kit.LOW_H), Image.NEAREST)
    kit.draw(img, "hero", 2 * (rx - 4), 2 * ((cy + 2) * T + 2), cols)
    kit.save_scene(img, dst, grid=grid, dark=R["bg"])


def walls(v, t, out_dir):
    os.makedirs(out_dir, exist_ok=True)
    wc = walls_cfg()
    scene(t, os.path.join(out_dir, "1-scene.png"), grid=float(wc["grid"]))
    for i, (stem, rel) in enumerate(WALLS):
        src = os.path.join(kit.WALLS, rel)
        if not os.path.isfile(src):
            continue
        dst = os.path.join(out_dir, ("0-original" if i == 0 else f"0r-{stem}") + ".png")
        stamp = os.path.join(out_dir, "." + os.path.basename(dst) + ".src")
        key = json.dumps([rel, t["c"], wc])
        if os.path.exists(dst) and os.path.exists(stamp) and open(stamp).read() == key:
            continue
        kit.quantize(src, dst, t["c"], pixel=int(wc["pixel"]), dither=float(wc["dither"]), tones=False,
                     grid=float(wc["grid"]))
        open(stamp, "w").write(key)


# ── файлы райса поверх тем nothing ─────────────────────────────────────────

def tokens(v, t):
    R = roles(t["c"])
    p = palette(v, t)
    d = {"rice": "fantasy", "variant": v, "title": "Fantasy " + t["name"], "author": t["author"], "colors": t["c"],
         "accent": R["red"], "onAccent": p["on_accent"], "font": "Press Start 2P", "mono": "Departure Mono"}
    d.update(R)
    return d


def sprite_colors(t):
    R = roles(t["c"])
    s = sorted(t["c"], key=lum)
    metal = min(t["c"], key=lambda x: dist(x, "#a0a4b0"))
    return {"k": s[1] if lum(s[1]) < 0.3 else s[0], "w": R["fg"], "W": R["fg"], "s": R["skin"], "e": R["blue"],
            "b": R["blue"], "h": R["dim"], "r": R["red"], "y": R["yellow"], "f": R["orange"], "n": R["brown"],
            "N": nb.mix(R["brown"], R["bg"], 0.5), "m": metal, "g": R["green"], "c": R["cyan"]}


def sprites(t, out):
    cols = sprite_colors(t)
    for sheet in (kit.SPRITES, kit.ROOM, kit.HANDHELD):
        for name in sheet:
            kit.png(name, cols, os.path.join(out, "fx", name + ".png"))


def hypr_lua(v, t):
    R = roles(t["c"])
    return f"""-- Fantasy {t['name']}: рамка окна — красный редактора, у неактивного — тусклый цвет палитры (omarchy-themes/rices/fantasy/build.py).
hl.config({{
	general = {{ col = {{ active_border = "rgb({R['red'].lstrip('#')})", inactive_border = "rgb({R['panel'].lstrip('#')})" }} }},
	group = {{ col = {{ border_active = "rgb({R['red'].lstrip('#')})", border_inactive = "rgb({R['panel'].lstrip('#')})" }} }},
}})
"""


def fastfetch_conf(v, t):
    R = roles(t["c"])
    e = lambda h: "38;2;%d;%d;%d" % kit.hex2rgb(h)  # noqa: E731
    esc = lambda h: "\x1b[%sm" % e(h)  # noqa: E731
    sw1 = "".join("\x1b[48;2;%d;%d;%dm   " % kit.hex2rgb(c) for c in t["c"][:8])
    sw2 = "".join("\x1b[48;2;%d;%d;%dm   " % kit.hex2rgb(c) for c in t["c"][8:])
    mod = lambda typ, key, fmt=None: dict({"type": typ, "key": key}, **({"format": fmt} if fmt else {}))  # noqa: E731
    custom = lambda s: {"type": "custom", "format": s}  # noqa: E731
    conf = {
        "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
        "logo": {"type": "file-raw", "source": "~/.local/state/omarchy/current/theme/apps/fantasy-logo.txt",
                 "padding": {"top": 1, "left": 2, "right": 4}},
        "display": {"separator": " ", "color": {"keys": e(R["pink"]), "title": e(R["fg"]), "output": e(R["fg"]),
                                                "separator": e(R["dim"])}, "key": {"width": 8}},
        "modules": [
            custom(esc(R["red"]) + "▌" + esc(R["fg"]) + " FANTASY " + esc(R["dim"]) + t["name"].upper()),
            mod("title", "USER", "{user-name}@{host-name}"), mod("os", "SYSTEM", "{pretty-name}"),
            mod("wm", "CART", "{pretty-name}"), mod("shell", "SHELL", "{pretty-name}"),
            mod("uptime", "UPTIME"), mod("memory", "RAM", "{used} / {total}"),
            "break", custom(sw1 + "\x1b[0m"), custom(sw2 + "\x1b[0m"),
        ],
    }
    return f"// Fantasy {t['name']}: omarchy-themes/rices/fantasy/build.py\n" + json.dumps(conf, indent=2, ensure_ascii=False) + "\n"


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
    lines[0] = f"# {p['title']} — omarchy-rices/fantasy (свой пиксельный райс{credit}; сборка: build.py поверх ../nothing/build.py)."
    open(f, "w").write("\n".join(lines))
    open(os.path.join(out, "hyprland.lua"), "w").write(hypr_lua(v, t))
    with open(os.path.join(out, "fantasy.json"), "w") as fh:
        json.dump(tokens(v, t), fh, indent=1, ensure_ascii=False)
        fh.write("\n")
    open(os.path.join(out, "apps", "fantasy-logo.txt"), "w").write(kit.ansi_logo("hero", sprite_colors(t)))
    open(os.path.join(out, "apps", "fastfetch.jsonc"), "w").write(fastfetch_conf(v, t))
    sprites(t, out)
    shutil.copyfile(os.path.join(HERE, "starship.toml"), os.path.join(out, "starship.toml"))


DYNAMIC_BASE = "sweetie16"
DYNAMIC_MODE = "dark"


def base_modes():
    return {v: "dark" for v in PALETTES}


def dynamic(s, out, name, base=DYNAMIC_BASE, scheme="wallpaper", flip=False):
    """Тема из обоев: 16 цветов — фон, акцент и цвета обоев (color0…15 схемы), сведённые в палитру."""
    cs = [s.get(f"color{i}") for i in range(16)]
    cs = [c for c in cs if c] or variant(base)["c"]
    cs = (cs + variant(base)["c"])[:16]
    make("dynamic", out, name, {"name": "Dynamic", "author": "", "c": cs})


if __name__ == "__main__":
    for v in [a for a in sys.argv[1:] if not a.startswith("--")] or list(PALETTES):
        make(v)
