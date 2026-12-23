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
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
sys.path.insert(0, os.path.join(HERE, "..", "nothing"))
sys.path.insert(0, os.path.join(HERE, "..", "scripts"))
sys.path.append(HERE)  # в конце: иначе import build нашёл бы сам этот файл, а не nothing/build.py
import build as nb  # noqa: E402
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


# ── тема из обоев (omarchy-rice-dynamic) ──
# Оригинал (caelestia-lib, src/scheme/generator.cpp): роли Material 3 от главного цвета картинки, цвета терминала —
# gruvbox, именованные — catppuccin, всё сдвинуто по тону к обоям. Роли здесь считает matugen (те же схемы Material),
# остальное — hct.py. Видео — по представительному кадру (wallpaper_colors.still).
DYNAMIC_BASE = "dark"
# режим omarchy-rice-dynamic → схема Material; wallpaper — «умный» выбор оригинала по красочности картинки (smart.cpp)
M3 = {"wallpaper": "smart", "vitreus": "tonal-spot", "accent": "tonal-spot", "mono": "tonal-spot", "soft": "neutral",
      "vivid": "vibrant", "pure": "fidelity", "pure-soft": "content", "pure-vivid": "expressive", "grey": "monochrome"}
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


def smart(picture):
    """Красочность Хаслера — Зюсструнк: серые картинки — neutral, бледные — content, прочие — tonal-spot (smart.cpp)."""
    import numpy as np
    from PIL import Image
    im = Image.open(picture).convert("RGB")
    im.thumbnail((256, 256))
    r, g, b = np.asarray(im, dtype=float).reshape(-1, 3).T
    rg, yb = r - g, (r + g) / 2 - b
    v = np.hypot(rg.std(), yb.std()) + 0.3 * np.hypot(rg.mean(), yb.mean())
    return "neutral" if v < 10 else "content" if v < 20 else "tonal-spot"


def tonal_spot(source, mode):
    """Запасной путь без matugen: схема tonal-spot (Material 3, спецификация 2021) от одного цвета."""
    h = hct.from_hex(source)[0]
    tones = {"P": (h, 36), "S": (h, 16), "T": (h + 60, 24), "N": (h, 6), "V": (h, 8), "E": (25, 84)}
    table = {"surface": "N 6 98", "surfaceDim": "N 6 87", "surfaceBright": "N 24 98", "surfaceContainerLowest": "N 4 100",
             "surfaceContainerLow": "N 10 96", "surfaceContainer": "N 12 94", "surfaceContainerHigh": "N 17 92",
             "surfaceContainerHighest": "N 22 90", "background": "N 6 98", "onBackground": "N 90 10", "onSurface": "N 90 10",
             "surfaceVariant": "V 30 90", "onSurfaceVariant": "V 80 30", "outline": "V 60 50", "outlineVariant": "V 30 80",
             "inverseSurface": "N 90 20", "inverseOnSurface": "N 20 95", "inversePrimary": "P 40 80"}
    for k, w in (("P", "primary"), ("S", "secondary"), ("T", "tertiary"), ("E", "error")):
        up = w.capitalize()
        table.update({w: f"{k} 80 40", f"on{up}": f"{k} 20 100", f"{w}Container": f"{k} 30 90", f"on{up}Container": f"{k} 90 30"})
        if k != "E":
            table.update({f"{w}Fixed": f"{k} 90 90", f"{w}FixedDim": f"{k} 80 80", f"on{up}Fixed": f"{k} 10 10",
                          f"on{up}FixedVariant": f"{k} 30 30"})
    out = {}
    for role, spec in table.items():
        k, dark, light = spec.split()
        out[role] = hct.to_hex(tones[k][0] % 360, tones[k][1], float(dark if mode == "dark" else light))
    return out, source


def material(picture, seed, mode, flavour):
    """({роль: цвет}, ключевой цвет палитры). matugen берёт цвета картинки тем же алгоритмом Material, что и оригинал."""
    if shutil.which("matugen"):
        r = subprocess.run(["matugen", "image", str(picture), "--mode", mode, "--type", "scheme-" + flavour, "--json", "hex",
                            "--dry-run", "--quiet", "--source-color-index", "0"], capture_output=True, text=True)
        try:
            got = json.loads(r.stdout)["colors"]
            camel = lambda k: re.sub(r"_(\w)", lambda m: m.group(1).upper(), k)  # noqa: E731
            roles = {camel(k): v[mode]["color"].lower() for k, v in got.items()}
            return roles, roles.pop("sourceColor")
        except (ValueError, KeyError):
            print(f"matugen: {r.stderr.strip()[:200]} — считаю сам", file=sys.stderr)
    return tonal_spot(seed["accent"], mode)


def tint(colour, towards, boost, flavour, dark):
    """adjusted() оригинала: тон — к обоям, светлота — на boost, у neutral меньше насыщенности, у monochrome её нет."""
    if flavour == "monochrome":
        h, _, t = hct.from_hex(colour)
        return hct.to_hex(h, 0, t + (100 - t) * 0.65 if dark else t * 0.65)
    h, c, t = hct.harmonise(colour, towards, 100)
    return hct.to_hex(h, max(0, c - (15 if flavour == "neutral" else 0)), t * (1 + boost))


def dynamic(s, out, name, base=DYNAMIC_BASE, scheme="wallpaper", flip=False):
    mode = s["mode"]
    dark = mode == "dark"
    every = {n.removeprefix("caelestia-"): x for n, x in schemes().items()}
    with tempfile.TemporaryDirectory() as tmp:
        picture = wc.still(s["image"], tmp)
        flavour = M3.get(scheme, "smart")
        if flavour == "smart":
            flavour = smart(picture)
        c, key = material(picture, s, mode, flavour)
    if not dark and flavour in ("fidelity", "content") and hct.from_hex(c["primary"])[2] < 25:
        # fidelity и content держат светлоту самой картинки: от тёмных обоев акцент светлой темы выходил чёрным
        h, ch, _ = hct.from_hex(key)
        c.update(primary=hct.to_hex(h, max(ch, 36), 40), onPrimary="#ffffff", surfaceTint=hct.to_hex(h, max(ch, 36), 40),
                 primaryContainer=hct.to_hex(h, max(ch, 36), 90), onPrimaryContainer=hct.to_hex(h, max(ch, 36), 30))
    if flavour == "neutral":  # adjustNeutral
        c = {k: hct.to_hex(h, max(0, ch - 15), t) for k, (h, ch, t) in ((k, hct.from_hex(v)) for k, v in c.items())}
    if scheme == "accent":
        # палитра схемы облика, с обоев — только три акцентных семейства; в другом режиме — та же схема, если она в нём есть
        src = every.get(base, every[DYNAMIC_BASE])
        same = [x for x in every.values() if x[:2] == src[:2] and x[2] == mode] or \
               [x for x in every.values() if x[0] == src[0] and x[2] == mode] or [every["dark" if dark else "light"]]
        own = read_scheme(same[0][3])
        own.update({k: v for k, v in c.items() if re.search(r"primary|secondary|tertiary", k, re.I)})
        c = own
    else:
        sign = 1 if dark else -1
        for i, t in enumerate(TERM[mode].split()):
            c[f"term{i}"] = tint("#" + t, key, (0.35 if i < 8 else 0.2) * sign, flavour, dark)
        for k, (d, l) in NAMED.items():
            c[k] = tint("#" + (d if dark else l), key, 0.05 if dark else -0.2, flavour, dark)
        for k, v in KDE.items():
            c[k] = tint("#" + v, c["primary"], 0.1, flavour, dark)
            c[k + "Selection"] = tint("#" + v, c["onPrimaryFixedVariant"], 0.1, flavour, dark)
        for k, (d, l) in SUCCESS.items():
            c[k] = tint("#" + (d if dark else l), "#" + (d if dark else l), 0, flavour, dark)
        if scheme == "mono":  # терминал — ступени одного тона; красный остаётся красным
            h, ch, _ = hct.from_hex(c["primary"])
            for i in range(16):
                if i not in (1, 9):
                    _, was, t = hct.from_hex(c[f"term{i}"])
                    c[f"term{i}"] = hct.to_hex(h, min(ch, was), t)
    make(name, "Caelestia Dynamic", mode, c, out)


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
