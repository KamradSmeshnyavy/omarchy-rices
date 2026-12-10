#!/usr/bin/env python3
"""Темы bruteon-* — Bruteon (github.com/Darkkal44/Bruteon, GPL-3.0) на его же движке цветов (engine.py).

У него палитра всегда из обоев: matugen (dark, tonal-spot) → его wall_accents.py (пастели из оттенков обоев), а
светлый и тёмный режимы — одна палитра в двух видах:
  • светлый — кремовые карточки (on_surface обоев), тёмные чернила, контур и жёсткая тень #161110, пастельные плитки;
  • тёмный — его «уголь»: тот же оттенок primary с насыщенностью 0.22 (окна l 0.11, карточки 0.145, полоса 0.188),
    контур и кнопки #04060a, тень #050403, пастели ярче (pop).
Варианты: `light` — на его main.jpg (персиковая палитра его прежних скриншотов), `dark` — на его обоях по умолчанию
(луна в поле, голубая палитра его тёмных превью). -color — его разноцветные терминал и синтаксис как есть; без -color —
одноцветные (оттенки персика: правило dotfiles), остальное — как у него.

Обои — его (0-original — главная варианта, 0r-* — остальные из его Pictures/Wallpapers): в git их нет, build.py
берёт их из клона (~/src/rice-refs/bruteon, BRUTEON_SRC) или скачивает; свой только 2-paper (фон цветом карточки).

  python3 build.py              все
  python3 build.py dark         выбранные
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, ".."))
sys.path.insert(0, os.path.join(HERE, "..", "nothing"))
import build as nb  # noqa: E402
import engine as en  # noqa: E402
import originals  # noqa: E402
from palettes import contrast  # noqa: E402

REPO, BRANCH = "Darkkal44/Bruteon", "main"
WALLS = "files/home/Pictures/Wallpapers/"
MOON = "a_person_standing_on_a_broken_object_in_a_field_with_a_large_white_moon.png"
ALL_WALLS = [MOON, "main.jpg", "adrian-infernus-GLf7bAwCdYg-unsplash.jpg", "plufow-le-studio-5Q6yZN8ckuY-unsplash.jpg",
             "Aesthetic2.png", "a_girl_standing_on_a_railroad_crossing.png", "wallhaven-7j1l6y_3840x2160.png",
             "wallhaven-9orlxx_3840x2160.png", "wallhaven-d5d1em_3840x2160.png", "wallhaven-lywevp_3840x2160.png",
             "wallhaven-qrgvll_3840x2160.png", "wallhaven-yqw7vl.png", "wallhaven-zp5z2w_3840x2160.png",
             "1323076-3840x2160-desktop-4k-science-background-image.jpg"]
VARIANTS = {
    "light": {"title": "Bruteon", "mode": "light", "wall": "main.jpg"},
    "dark": {"title": "Bruteon Dark", "mode": "dark", "wall": MOON},
}
SRC_ENV = "BRUTEON_SRC"
CLONE = os.path.expanduser("~/src/rice-refs/bruteon")


def wall_file(name):
    """Его обои: путь в клоне или скачанный файл (None — если не вышло)."""
    return originals.fetch(REPO, BRANCH, WALLS + name, env=SRC_ENV, clone=CLONE)


def readable(c, bg, need):
    dark = sum(nb.hex2rgb(bg)) < 384
    for _ in range(40):
        if contrast(c, bg) >= need:
            break
        c = nb.mix(c, "#ffffff" if dark else "#000000", 0.06)
    return c


def colors_of(v):
    """colors.json его оболочки для варианта v — с обоев (кэш рядом с build.py: matugen и magick не дёргать зря)."""
    cache = os.path.join(HERE, ".palette-cache.json")
    try:
        memo = json.load(open(cache))
    except (OSError, ValueError):
        memo = {}
    name = VARIANTS[v]["wall"]
    if name not in memo:
        f = wall_file(name)
        if not f:
            sys.exit(f"bruteon: нет обоев {name} — нужны для палитры")
        memo[name] = en.scheme(f)
        json.dump(memo, open(cache, "w"), indent=1)
    return memo[name]


def palette(v, color, d=None):
    t = VARIANTS[v]
    d = d or colors_of(v)
    mode = t["mode"]
    dark = mode == "dark"
    n = en.nvim(d, mode)
    term = en.terminal(d, mode)
    s = n["syn"]
    bg = term["bg"]
    p = {
        "mode": mode, "title": t["title"] + (" Color" if color else ""),
        "name": f"bruteon-{v}" + ("-color" if color else ""), "out": os.path.join(HERE, v + ("-color" if color else "")),
        "bg": bg, "panel": n["panel"], "raised": n["card"], "line": nb.mix(bg, n["ink"], 0.22),
        "fg": n["ink"], "dim": readable(n["dim"], bg, 4.5), "comment": readable(n["dim"], bg, 3),
        "accent": n["peach"], "on_accent": d["ink"], "selection": n["select"],
        "error": readable(s["red"], bg, 4.5), "info": readable(s["c"], bg, 4.5),
        "diff_add": nb.mix(bg, n["mint"], 0.2 if dark else 0.55), "diff_del": nb.mix(bg, n["rose"], 0.2 if dark else 0.55),
        "diff_change": nb.mix(bg, n["peach"], 0.15 if dark else 0.4), "min_de": 0,
    }
    if not dark:
        p["light_mode_file"] = True
    if color:
        # его theme.lua: Keyword / Statement — red, Function / Special — a, String — b, Type / свойства — c, числа — d
        syn = {"keyword": s["red"], "function": s["a"], "special": s["a"], "string": s["b"], "type": s["c"],
               "property": s["c"], "number": s["d"], "constant": s["d"]}
        p["ansi16"] = term["ansi16"]
    else:
        # одноцветный: оттенки персика (его акцент), ошибки — его розовый
        a = s["a"]
        sh = (lambda l, sat=0.52: en.deep(n["peach"], l, sat)) if not dark else \
             (lambda l, sat=0.6: en.deep(n["peach"], 1 - l * 0.55, sat))
        syn = {"keyword": a, "function": sh(0.30), "special": s["red"], "string": sh(0.44, 0.32), "type": n["ink"],
               "property": sh(0.40, 0.22), "number": sh(0.38, 0.7), "constant": sh(0.38, 0.7)}
        an = term["ansi16"]
        mono = [an[0], s["red"], sh(0.44, 0.32), sh(0.38, 0.7), a, sh(0.30), sh(0.40, 0.22), an[7]]
        p["ansi16"] = mono + [an[8]] + mono[1:7] + [an[15]]
    for role, c in syn.items():
        p[role] = readable(c, bg, 4.5)
    p["ansi16"] = [p["ansi16"][0]] + [readable(c, bg, 3) for c in p["ansi16"][1:7]] + p["ansi16"][7:9] + \
                  [readable(c, bg, 3) for c in p["ansi16"][9:15]] + [p["ansi16"][15]]
    p["ansi_yellow"] = p["number"]
    p["warn"] = readable(s["a"], bg, 4.5)
    p["hint"] = p["dim"]
    p["ok"] = p["string"]
    p["wallpapers"] = lambda pp, out_dir, v=v, n=n: walls(v, n, out_dir)
    return p


def walls(v, n, out_dir):
    """Его обои: главная варианта — 0-original, остальные — 0r-<имя> (крупные ужаты до 2880 px); свой 2-paper."""
    from PIL import Image
    os.makedirs(out_dir, exist_ok=True)
    main = VARIANTS[v]["wall"]
    items = [("0-original", WALLS + main, 2880)]
    items += [("0r-" + os.path.splitext(w)[0][:40], WALLS + w, 2880) for w in ALL_WALLS if w != main]
    originals.place(out_dir, REPO, BRANCH, items, env=SRC_ENV, clone=CLONE)
    for f in os.listdir(out_dir):  # прежние свои обои (закат) — больше не нужны
        if f.startswith("1-sunset"):
            os.unlink(os.path.join(out_dir, f))
    Image.new("RGB", (2880, 1800), nb.hex2rgb(n["panel"])).save(os.path.join(out_dir, "2-paper.jpg"), quality=90)


def fastfetch_conf(d, mode):
    """Его fastfetch (wall_accents.py «Fetch config»): пилюли «ARCH LINUX» и «HYPRLAND», строки «значок ключ › значение»,
    внизу шесть пилюль. У него цвета — индексы 16…26 из alacritty; здесь те же цвета truecolor-ом (работает везде)."""
    term = en.terminal(d, mode)
    x = term["extra"]
    black = term["ansi16"][0]
    rgbs = lambda h: "%d;%d;%d" % nb.hex2rgb(h)  # noqa: E731
    fgi = lambda c: "\x1b[38;2;%sm" % rgbs(c)  # noqa: E731
    bgi = lambda c: "\x1b[48;2;%sm" % rgbs(c)  # noqa: E731
    RESET, BOLD = "\x1b[0m", "\x1b[1m"
    L, R = chr(0xE0B6), chr(0xE0B4)
    pill = lambda text, c: fgi(c) + L + bgi(c) + fgi(black) + BOLD + text + RESET + fgi(c) + R + RESET  # noqa: E731
    rows = [("title", "user", 0xF0009), ("os", "os", 0xF08C7), ("kernel", "kernel", 0xF0322),
            ("wm", "wm", 0xF10AC), ("shell", "shell", 0xF024B), ("packages", "pkgs", 0xF03D6),
            ("uptime", "uptime", 0xF13AB), ("memory", "memory", 0xF035B)]
    mods = ["break", {"type": "custom", "format": pill(" ARCH LINUX ", x[0]) + "   " + pill(" HYPRLAND ", x[1])}, "break"]
    for i, (typ, name, cp) in enumerate(rows):
        key = fgi(x[6 + i % 5]) + chr(cp) + RESET + " " + BOLD + (" " + name).ljust(9) + RESET
        m = {"type": typ, "key": key}
        if typ == "memory":
            m["format"] = "{1} / {2} (" + fgi(x[7]) + BOLD + "{3}" + RESET + ")"
        mods.append(m)
    mods += ["break", {"type": "custom", "format": "  ".join(pill("   ", x[i]) for i in range(6))}, "break"]
    conf = {"$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
            "logo": {"type": "none"}, "display": {"separator": "  \x1b[90m›" + RESET + "  "}, "modules": mods}
    return "// Bruteon: omarchy-themes/rices/bruteon/build.py (его wall_accents.py)\n" + \
        json.dumps(conf, indent=4, ensure_ascii=False) + "\n"


def btop_theme(p, n, color):
    lo, mid, hi = (n["mint"], n["yellow"], n["rose"]) if color else (n["peach"], p["function"], p["keyword"])
    th = [("main_bg", ""), ("main_fg", p["fg"]), ("title", p["fg"]), ("hi_fg", p["keyword"]), ("selected_bg", p["raised"]),
          ("selected_fg", p["fg"]), ("inactive_fg", p["comment"]), ("graph_text", p["dim"]), ("meter_bg", p["raised"]),
          ("proc_misc", p["keyword"]), ("cpu_box", p["fg"]), ("mem_box", p["fg"]), ("net_box", p["fg"]),
          ("proc_box", p["fg"]), ("div_line", p["dim"])]
    for name in ("temp", "cpu", "free", "cached", "available", "used", "download", "upload", "process"):
        th += [(name + "_start", readable(lo, p["bg"], 1.6)), (name + "_mid", readable(mid, p["bg"], 2)),
               (name + "_end", readable(hi, p["bg"], 2.5))]
    return "# Bruteon: omarchy-themes/rices/bruteon/build.py\n" + "".join(f'theme[{k}]="{v}"\n' for k, v in th)


def hypr_lua(d, mode):
    """Окна как в его hypr/hyprland.lua: рамка 2 px цветом контура (неактивная — прозрачная), скругление 12, жёсткая тень
    5 × 5 без размытия; hyprbars — полоса 38 px, жирное имя по центру, одна кнопка 󰅖 (цвета — его colors.lua)."""
    w = {k: v.lstrip("#") for k, v in en.windows(d, mode).items()}
    return f"""-- Bruteon: окна как в его hyprland.lua (omarchy-themes/rices/bruteon/build.py, цвета — engine.windows).
local border = "rgb({w['border']})"
hl.config({{
	general = {{ border_size = 2, col = {{ active_border = border, inactive_border = "rgba(00000000)" }} }},
	group = {{ col = {{ border_active = border, border_inactive = border }} }},
	decoration = {{
		rounding = 12,
		shadow = {{ enabled = true, range = 0, render_power = 1, sharp = true, offset = "5 5", color = "rgb({w['shadow']})", color_inactive = "rgb({w['shadow']})" }},
	}},
}})
-- заголовки окон (плагин hyprbars, грузит apps/hyprland/looknfeel.lua; собрать — just hypr-plugins)
omarchy_theme_bars = {{
	config = {{
		bar_height = 38, bar_color = "rgb({w['bar']})", ["col.text"] = "rgb({w['bar_text']})",
		bar_text_font = "JetBrainsMono Nerd Font Bold", bar_text_size = 12, bar_text_align = "center",
		bar_padding = 15, bar_part_of_window = true, bar_precedence_over_border = true,
		on_double_click = [[hyprctl dispatch 'hl.dsp.window.fullscreen({{ mode = "maximized", action = "toggle" }})']],
	}},
	buttons = {{
		{{ bg_color = "rgb({w['button']})", fg_color = "rgb({w['button_fg']})", size = 16, icon = "󰅖", action = "hyprctl dispatch 'hl.dsp.window.close()'" }},
	}},
}}
"""


def make(v, color, out=None, name=None, d=None):
    """Собрать вариант v — обычный или разноцветный (color) — в out (по умолчанию — каталог в репо). d — свой colors.json."""
    t = VARIANTS[v]
    d = d or colors_of(v)
    key = v + ("-color" if color else "")
    p = palette(v, color, d)
    if out:
        p["out"], p["name"] = out, name
        p.pop("wallpapers", None)  # у dynamic-* фоны — пул обоев райса (omarchy-rice-dynamic)
    nb.PALETTES[key] = p
    nb.build(key)
    out = p["out"]
    f = os.path.join(out, "colors.toml")
    lines = open(f).read().split("\n")
    lines[0] = f"# {p['title']} — omarchy-themes/rices/bruteon (Bruteon by Darkkal44, его движок цветов: engine.py)."
    # его Theme.qml — для скина бара и модулей (bar-skin.json: "background": "bruteon_base" и т.п.)
    qt = en.qs_theme(d, t["mode"])
    lines = [l for l in lines if not l.startswith("bruteon_")]
    while lines and lines[-1] == "":
        lines.pop()
    lines += ["", "# Bruteon: его Theme.qml (скин бара kamradsmeshnyavy.bar и модули bruteon)"]
    lines += [f'bruteon_{k} = "{v}"' for k, v in qt.items()] + [""]
    open(f, "w").write("\n".join(lines))
    open(os.path.join(out, "apps", "fastfetch.jsonc"), "w").write(fastfetch_conf(d, t["mode"]))
    open(os.path.join(out, "btop.theme"), "w").write(btop_theme(p, en.nvim(d, t["mode"]), color))
    open(os.path.join(out, "hyprland.lua"), "w").write(hypr_lua(d, t["mode"]))
    # его colors.json — для перенесённой оболочки (Theme.qml читает его отсюда через текущую тему)
    json.dump(dict(d, mode=t["mode"]), open(os.path.join(out, "bruteon.json"), "w"), indent=2)


# omarchy-rice-dynamic: как у него — палитра его движком прямо с обоев, режим — из настроек динамической темы
DYNAMIC_BASE = "light"


def base_modes():
    return {v: t["mode"] for v, t in VARIANTS.items() if v != "dynamic"}


def dynamic(s, out, name, base=DYNAMIC_BASE, scheme="wallpaper", flip=False):
    """Тема из обоев (omarchy-rice-dynamic, движок rice) — его apply_wallpaper.sh: matugen + wall_accents по картинке.
    scheme accent — палитра варианта base, с обоев только primary / peach (акцент и оттенок «угля»)."""
    d = en.scheme(s["image"])
    if scheme == "accent":
        d = dict(colors_of(base), primary=d["primary"], peach=d["peach"])
    VARIANTS["dynamic"] = {"title": "Bruteon Dynamic", "mode": s["mode"], "wall": None}
    make("dynamic", False, out, name, d=d)


if __name__ == "__main__":
    for v in [a for a in sys.argv[1:] if not a.startswith("--")] or list(VARIANTS):
        for color in (False, True):
            make(v, color)
