#!/usr/bin/env python3
"""Темы caelestia-* — Caelestia (github.com/caelestia-dots, GPL-3.0) в её собственных цветах.

Схемы — файлы её библиотеки (caelestia-dots/lib, src/scheme/data/<схема>/<вариант>/<режим>.txt): роли Material 3, цвета
терминала term0…15 и именованные цвета. Копия — schemes/ (обновить: python3 build.py --sync). Раскладка по приложениям
тоже её: терминал — theme/terminal.cpp, подсветка — nvim/colors/caelestia.lua, btop — theme/data/btop.theme, fastfetch —
fastfetch/config.jsonc, рамки окон — hypr/variables.lua. Цветная подсветка здесь намеренно: так у автора.

В каждой теме лежит caelestia.json {mode, roles} — перенесённая оболочка (shell/core/Colours.qml) берёт роли оттуда.
Обои — её стандартные (lib/src/wallpaper/data/wallpaper.webp): в git их нет, берутся из клона или скачиваются.

  python3 build.py                     все темы
  python3 build.py caelestia-dark …    выбранные
"""
import json
import os
import re
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
sys.path.insert(0, os.path.join(HERE, "..", "nothing"))
import build as nb  # noqa: E402
import originals  # noqa: E402
import preview  # noqa: E402
from palettes import contrast  # noqa: E402

REPO, BRANCH = "caelestia-dots/lib", "main"
CLONE = os.path.expanduser("~/src/rice-refs/caelestia-lib")
SRC_ENV = "CAELESTIA_LIB_SRC"
SCHEMES = os.path.join(HERE, "schemes")
UPSTREAM = os.path.join(HERE, "upstream")
WALL = "src/wallpaper/data/wallpaper.webp"
TITLES = {"caelestia": "Caelestia", "catppuccin": "Catppuccin", "darkgreen": "Dark Green", "dracula": "Dracula",
          "everblush": "Everblush", "everforest": "Everforest", "gruvbox": "Gruvbox", "nord": "Nord", "oldworld": "Oldworld",
          "onedark": "One Dark", "rosepine": "Rosé Pine", "shadotheme": "Shado", "solarized": "Solarized",
          "tokyonight": "Tokyo Night"}


def schemes():
    """{имя темы: (схема, вариант, режим, файл)}. Вариант в имени — только если их у схемы несколько."""
    found = []
    for s in sorted(os.listdir(SCHEMES)):
        for fl in sorted(os.listdir(os.path.join(SCHEMES, s))):
            for f in sorted(os.listdir(os.path.join(SCHEMES, s, fl))):
                found.append((s, fl, f[:-4]))
    out = {}
    for s, fl, mode in found:
        many = len({x[1] for x in found if x[0] == s}) > 1
        # у catppuccin и rosepine вариант сам задаёт режим (latte, dawn — светлые)
        both = len({x[2] for x in found if x[0] == s and x[1] == fl}) > 1
        parts = ["caelestia"] + ([] if s == "caelestia" else [s]) + ([fl] if many else [])
        if s == "caelestia" or both:
            parts.append(mode)
        out["-".join(parts)] = (s, fl, mode, os.path.join(SCHEMES, s, fl, mode + ".txt"))
    return out


def read_scheme(path):
    return {k: "#" + v.lower() for k, v in (l.split() for l in open(path) if len(l.split()) == 2)}


def readable(c, bg, need):
    """Цвет автора, при нехватке контраста — шагами к тексту (у светлых схем term-цвета бывают бледными)."""
    to = "#ffffff" if sum(nb.hex2rgb(bg)) < 384 else "#000000"
    for _ in range(40):
        if contrast(c, bg) >= need:
            break
        c = nb.mix(c, to, 0.06)
    return c


def palette(name, title, mode, c, out):
    bg = c["surface"]
    t = [c[f"term{i}"] for i in range(16)]
    r = lambda x, need=4.5: readable(x, bg, need)  # noqa: E731
    b = lambda x, a: nb.mix(bg, x, a)  # noqa: E731
    p = {
        "name": name, "title": title, "mode": mode, "out": out, "min_de": 0,
        "bg": bg, "panel": c["surfaceContainerLow"], "raised": c["surfaceContainerHigh"], "line": c["outlineVariant"],
        "fg": c["onSurface"], "dim": r(c["onSurfaceVariant"]), "comment": r(c["outline"], 3.2),
        "accent": c["primary"], "on_accent": c["onPrimary"], "selection": c["secondaryContainer"],
        # nvim/colors/caelestia.lua: String 2, Number / Constant / Type 3, Function 4, Statement 5, Special 6
        "keyword": r(t[5]), "function": r(t[4]), "string": r(t[2]), "number": r(t[3]), "constant": r(t[3]),
        "type": r(t[3]), "special": r(t[6]), "property": r(c["onSurface"]),
        "error": r(c["error"]), "warn": r(t[3]), "info": r(t[4]), "hint": r(t[6]), "ok": r(t[2]),
        "diff_add": b(t[2], 0.25), "diff_change": b(t[3], 0.20), "diff_del": b(t[1], 0.25),
        "ansi16": t, "ansi_yellow": t[3],
        "wallpapers": walls,
    }
    if mode == "light":
        p["light_mode_file"] = True
    return p


def walls(p, out_dir):
    os.makedirs(out_dir, exist_ok=True)
    originals.place(out_dir, REPO, BRANCH, [("0-original", WALL, 4320)], env=SRC_ENV, clone=CLONE)


def btop(c, title):
    text = open(os.path.join(UPSTREAM, "btop.theme")).read()
    return f"# {title} — btop из caelestia-dots/lib\n" + \
        re.sub(r"#\{\{ (\w+)\.hex \}\}", lambda m: c[m.group(1)], text)


def fastfetch(c, title):
    """Её config.jsonc; индексы 16 / 17 / 18 (primary / secondary / tertiary её терминала) — truecolor, работает везде."""
    d = json.load(open(os.path.join(UPSTREAM, "fastfetch.jsonc")))
    rgb = lambda h: "\x1b[38;2;%d;%d;%dm" % nb.hex2rgb(h)  # noqa: E731
    d["display"]["constants"] = ["\x1b[39m", rgb(c["primary"]), rgb(c["secondary"]), rgb(c["tertiary"])]
    return f"// {title}: omarchy-themes/rices/caelestia/build.py (fastfetch/config.jsonc автора)\n" + \
        json.dumps(d, indent=4, ensure_ascii=False) + "\n"


def hypr_lua(c, title):
    h = {k: v.lstrip("#") for k, v in c.items()}
    return f"""-- {title}: рамки и тень окон как в caelestia-dots (hypr/variables.lua). Отступы и скругление — пресет Customizer.
local active = "rgba({h['primary']}e6)"
local inactive = "rgba({h['onSurfaceVariant']}11)"
hl.config({{
	general = {{ col = {{ active_border = active, inactive_border = inactive }} }},
	group = {{ col = {{ border_active = active, border_inactive = inactive }} }},
	decoration = {{ shadow = {{ enabled = true, range = 15, render_power = 4, color = "rgba({h['inversePrimary']}10)" }} }},
}})
"""


def make(name, title, mode, c, out):
    p = palette(name, title, mode, c, out)
    nb.PALETTES[name] = p
    nb.build(name)
    w = lambda rel, text: open(os.path.join(out, rel), "w").write(text)  # noqa: E731
    f = os.path.join(out, "colors.toml")
    lines = open(f).read().split("\n")
    lines[0] = f"# {title} — omarchy-themes/rices/caelestia (схема caelestia-dots/lib, GPL-3.0)."
    open(f, "w").write("\n".join(lines))
    w("btop.theme", btop(c, title))
    w("apps/fastfetch.jsonc", fastfetch(c, title))
    w("hyprland.lua", hypr_lua(c, title))
    roles = {k: v for k, v in c.items() if not re.match(r"term\d+$", k)}
    w("caelestia.json", json.dumps({"mode": mode, "roles": roles}, indent=1) + "\n")
    preview.draw(c, out)


def sync():
    """Обновить schemes/ и upstream/ из клонов автора."""
    refs = os.path.expanduser("~/src/rice-refs")
    for s in os.listdir(os.path.join(CLONE, "src/scheme/data")):
        shutil.copytree(os.path.join(CLONE, "src/scheme/data", s), os.path.join(SCHEMES, s), dirs_exist_ok=True)
    os.makedirs(UPSTREAM, exist_ok=True)
    shutil.copyfile(os.path.join(CLONE, "src/theme/data/btop.theme"), os.path.join(UPSTREAM, "btop.theme"))
    shutil.copyfile(os.path.join(refs, "caelestia-dots/fastfetch/config.jsonc"), os.path.join(UPSTREAM, "fastfetch.jsonc"))


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    if "--sync" in sys.argv:
        sync()
    every = schemes()
    for name in args or every:
        s, fl, mode, path = every[name]
        title = TITLES[s] if s == "caelestia" else "Caelestia " + TITLES[s]
        title += "" if name.count("-") < 2 and s != "caelestia" else " " + " ".join(
            x.capitalize() for x in name.split("-")[(1 if s == "caelestia" else 2):])
        make(name, title, mode, read_scheme(path), os.path.join(HERE, name.removeprefix("caelestia-")))
