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
import math
import os
import re
import shutil
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
sys.path.insert(0, os.path.join(HERE, "..", "nothing"))
sys.path.insert(0, os.path.join(HERE, "..", "scripts"))
sys.path.append(HERE)  # в конце: иначе import build нашёл бы сам этот файл, а не nothing/build.py
import build as nb  # noqa: E402
import eye  # noqa: E402
import hct  # noqa: E402
import originals  # noqa: E402
import preview  # noqa: E402
import wallpaper_colors as wc  # noqa: E402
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


def make(name, title, mode, c, out, picture=None):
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
    preview.draw(c, out, picture)


# ── тема из обоев (omarchy-rice-dynamic) ──
# Оригинал (caelestia-lib, src/scheme/generator.cpp) берёт цвет, которого на картинке больше всего, и приводит его к
# пастели Material: розовый свет на синем давал бледно-голубую тему. Здесь цвета ищет eye.py — по заметности — и они
# остаются такими, какие есть; от Material — набор ролей и их светлоты, от оригинала — цвета терминала (gruvbox) и
# именованные (catppuccin), подстроенные под обои. Видео — по представительному кадру (wallpaper_colors.still).
DYNAMIC_BASE = "dark"
TERM = {"dark": "282828 cc241d 98971a d79921 458588 b16286 689d6a a89984 928374 fb4934 b8bb26 fabd2f 83a598 d3869b 8ec07c ebdbb2",
        "light": "fdf9f3 ff6188 a9dc76 fc9867 ffd866 f47fd4 78dce8 333034 121212 ff6188 a9dc76 fc9867 ffd866 f47fd4 78dce8 333034"}
NAMED = dict(zip("rosewater flamingo pink mauve red maroon peach yellow green teal sky sapphire blue lavender".split(), zip(
    "f5e0dc f2cdcd f5c2e7 cba6f7 f38ba8 eba0ac fab387 f9e2af a6e3a1 94e2d5 89dceb 74c7ec 89b4fa b4befe".split(),
    "dc8a78 dd7878 ea76cb 8839ef d20f39 e64553 fe640b df8e1d 40a02b 179299 04a5e5 209fb5 1e66f5 7287fd".split())))
KDE = {"klink": "2980b9", "kvisited": "9b59b6", "knegative": "da4453", "kneutral": "f67400", "kpositive": "27ae60"}
SUCCESS = {"success": ("b5ccba", "4f6354"), "onSuccess": ("213528", "ffffff"),
           "successContainer": ("374b3e", "d1e8d5"), "onSuccessContainer": ("d1e9d6", "0c1f13")}


def base_modes():
    return {name.removeprefix("caelestia-"): x[2] for name, x in schemes().items()}


ROLES = {"surface": "N 6 98", "surfaceDim": "N 6 87", "surfaceBright": "N 24 98", "surfaceContainerLowest": "N 4 100",
         "surfaceContainerLow": "N 10 96", "surfaceContainer": "N 12 94", "surfaceContainerHigh": "N 17 92",
         "surfaceContainerHighest": "N 22 90", "background": "N 6 98", "onBackground": "N 90 10", "onSurface": "N 90 10",
         "surfaceVariant": "V 30 90", "onSurfaceVariant": "V 80 30", "outline": "V 60 50", "outlineVariant": "V 30 80",
         "inverseSurface": "N 90 20", "inverseOnSurface": "N 20 95", "inversePrimary": "P 40 80"}
for _k, _w in (("P", "primary"), ("S", "secondary"), ("T", "tertiary"), ("E", "error")):
    _up = _w.capitalize()
    ROLES.update({_w: f"{_k} 80 40", f"on{_up}": f"{_k} 20 100", f"{_w}Container": f"{_k} 30 90",
                  f"on{_up}Container": f"{_k} 90 30"})
    if _k != "E":
        ROLES.update({f"{_w}Fixed": f"{_k} 90 90", f"{_w}FixedDim": f"{_k} 80 80", f"on{_up}Fixed": f"{_k} 10 10",
                      f"on{_up}FixedVariant": f"{_k} 30 30"})


def spread(tones, mode):
    """Роли Material 3 от палитр {буква: (тон, насыщенность)}; светлоты — tonal-spot, спецификация 2021."""
    out = {}
    for role, spec in ROLES.items():
        k, dark, light = spec.split()
        out[role] = hct.to_hex(tones[k][0] % 360, tones[k][1], float(dark if mode == "dark" else light))
    return out


# режим → (множитель насыщенности акцентов, её пределы, множитель и потолок насыщенности фона, пределы светлоты акцента)
SEEN = {"wallpaper": (1.0, 26, 72, 1.0, 10, (62, 82), (34, 46)), "pure": (1.0, 0, 120, 1.3, 16, (56, 90), (28, 47)),
        "soft": (0.6, 16, 34, 0.7, 6, (72, 84), (38, 47)), "vivid": (1.35, 48, 120, 1.4, 14, (62, 82), (38, 47)),
        "pure-soft": (0.7, 0, 50, 1.0, 10, (62, 90), (28, 47)), "pure-vivid": (1.3, 0, 120, 1.6, 20, (56, 86), (32, 47)),
        "grey": (0, 0, 0, 0, 0, (72, 88), (28, 44))}
SEEN.update(mono=SEEN["wallpaper"], accent=SEEN["wallpaper"], vitreus=SEEN["wallpaper"])


def seen(picture, mode, scheme):
    """Тема из цветов, которые видны на картинке (eye.py): акценты — её самые заметные цвета с их насыщенностью и
    светлотой (в пределах читаемого), панели — оттенка её же тёмных или светлых мест. Возвращает (роли, акценты)."""
    dark = mode == "dark"
    gain, least, most, ground_gain, ground_most, on_dark, on_light = SEEN[scheme]
    got = eye.look(picture)
    ground = got["dark" if dark else "light"]
    found = got["accents"] or [(ground[0], ground[1], 60, 0)]
    if scheme == "mono":
        found = found[:1]
    lo, hi = on_dark if dark else on_light

    def fit(x):
        # у почти серых картинок насыщенность не выдумываем: пол — не выше полутора своих
        return x[0], max(min(x[1] * gain, most), min(least, x[1] * 1.5)), max(lo, min(hi, x[2]))
    acc = [fit(x) for x in found]
    p = acc[0]
    s = acc[1] if len(acc) > 1 else (p[0], p[1] * 0.55, p[2])
    t = acc[2] if len(acc) > 2 else (s[0], s[1] * 0.75, min(hi, s[2] + 6)) if len(acc) > 1 else (p[0], p[1] * 0.75, min(hi, p[2] + 6))
    n = min(ground_most, ground[1] * ground_gain) * (1 if dark else 0.6)
    c = spread({"P": p, "S": s, "T": t, "N": (ground[0], n), "V": (ground[0], n * 1.5), "E": (25, 84)}, mode)
    for w, x in (("primary", p), ("secondary", s), ("tertiary", t)):
        up = w.capitalize()
        c[w] = hct.to_hex(*x)
        c["on" + up] = max((hct.to_hex(x[0], min(x[1], 30), 8), "#ffffff"), key=lambda v: contrast(v, c[w]))
        c[w + "Container"] = hct.to_hex(x[0], x[1] * (0.7 if dark else 0.5), 30 if dark else 90)
        c["on" + up + "Container"] = hct.to_hex(x[0], x[1] * 0.4, 90 if dark else 20)
    c["surfaceTint"] = c["primary"]
    return c, acc


def paint(colour, acc, boost, scheme, dark):
    """Цвет терминала: тон — от ближайшего цвета обоев, если он рядом, иначе свой, чуть сдвинутый к акценту: красный
    остаётся красным, зелёный — зелёным. Насыщенность и светлота — в настроении обоев: на пастельных терминал тоже
    пастельный, на ярких — яркий."""
    h, c, t = hct.from_hex(colour)
    if c > 12:
        turn = lambda x: (x[0] - h + 180) % 360 - 180  # noqa: E731
        near = min(acc, key=lambda x: abs(turn(x)))
        d = turn(near)
        mood = max(26, min(acc[0][1] * 1.05, 64))
        c, t = min(c, mood) * 0.5 + mood * 0.5, t + (acc[0][2] - t) * 0.5
        if abs(d) < 32:
            h = near[0]
        else:
            d = turn(acc[0])
            h += math.copysign(min(abs(d) * 0.5, 12), d)
        c *= {"soft": 0.65, "vivid": 1.15, "grey": 0}.get(scheme, 1)
    return hct.to_hex(h % 360, c, t + (100 - t) * boost if dark else t * (1 - boost))


def tint(colour, towards, boost, scheme):
    """Именованный цвет: тон чуть сдвинут к обоям, светлота — на boost; в grey — без цвета."""
    h, c, t = hct.harmonise(colour, towards, 12)
    return hct.to_hex(h, 0 if scheme == "grey" else c, t * (1 + boost))


def dynamic(s, out, name, base=DYNAMIC_BASE, scheme="wallpaper", flip=False):
    mode = s["mode"]
    dark = mode == "dark"
    every = {n.removeprefix("caelestia-"): x for n, x in schemes().items()}
    with tempfile.TemporaryDirectory() as tmp:
        picture = wc.still(s["image"], tmp)
        c, acc = seen(picture, mode, scheme)
        key = c["primary"]
        if scheme == "accent":
            # палитра схемы облика, с обоев — только три акцентных семейства; в другом режиме — та же схема, если она в нём есть
            src = every.get(base, every[DYNAMIC_BASE])
            same = [x for x in every.values() if x[:2] == src[:2] and x[2] == mode] or \
                   [x for x in every.values() if x[0] == src[0] and x[2] == mode] or [every["dark" if dark else "light"]]
            own = read_scheme(same[0][3])
            own.update({k: v for k, v in c.items() if re.search(r"primary|secondary|tertiary", k, re.I)})
            c = own
        else:
            for i, t in enumerate(TERM[mode].split()):
                c[f"term{i}"] = paint("#" + t, acc, 0.12 if i < 8 else 0.08, scheme, dark)
            for k, (d, l) in NAMED.items():
                c[k] = tint("#" + (d if dark else l), key, 0.05 if dark else -0.2, scheme)
            for k, v in KDE.items():
                c[k] = tint("#" + v, c["primary"], 0.1, scheme)
                c[k + "Selection"] = tint("#" + v, c["onPrimaryFixedVariant"], 0.1, scheme)
            for k, (d, l) in SUCCESS.items():
                c[k] = tint("#" + (d if dark else l), "#" + (d if dark else l), 0, scheme)
            if scheme == "mono":  # терминал — ступени одного тона; красный остаётся красным
                h, ch, _ = hct.from_hex(c["primary"])
                for i in range(16):
                    if i not in (1, 9):
                        _, was, t = hct.from_hex(c[f"term{i}"])
                        c[f"term{i}"] = hct.to_hex(h, min(ch, was), t)
        make(name, "Caelestia Dynamic", mode, c, out, picture)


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
