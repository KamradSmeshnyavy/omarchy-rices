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
import hashlib
import json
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
import logo  # noqa: E402
import originals  # noqa: E402
import numpy as np  # noqa: E402
import preview  # noqa: E402
import syntax  # noqa: E402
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


def palette(name, title, mode, c, out, code="classic"):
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
    p.update(syntax.roles(c, mode, code))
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
    """Её config.jsonc; индексы 16 / 17 / 18 (primary / secondary / tertiary её терминала) — truecolor, работает везде.
    Наше: логотип Caelestia слева (logo.py) и полоса цветов темы под рамкой."""
    d = json.load(open(os.path.join(UPSTREAM, "fastfetch.jsonc")))
    rgb = lambda h: "\x1b[38;2;%d;%d;%dm" % nb.hex2rgb(h)  # noqa: E731
    d["display"]["constants"] = ["\x1b[39m", rgb(c["primary"]), rgb(c["secondary"]), rgb(c["tertiary"])]
    script = 'sh "${OMARCHY_APP_THEME_DIR:-$HOME/.local/state/omarchy/current/theme}/apps/fastfetch-logo.sh" '
    d["logo"] = {"type": "command-raw", "source": script + "logo", "padding": {"top": 2, "left": 2, "right": 3}}
    assert d["modules"][0] == "break"  # вместо пустой строки сверху — картинка (scripts/fastfetch-logo.sh)
    d["modules"][0] = {"type": "command", "key": " ", "text": script + "picture", "format": "{}"}
    row, width = swatch_row(c), 35
    bar = "".join("\x1b[48;2;%d;%d;%dm" % nb.hex2rgb(x) + " " * (width * (i + 1) // len(row) - width * i // len(row))
                  for i, x in enumerate(row))
    d["modules"].insert(-1, {"type": "custom", "key": f" {bar}\x1b[0m"})
    return f"// {title}: omarchy-themes/rices/caelestia/build.py (fastfetch/config.jsonc автора)\n" + \
        json.dumps(d, indent=4, ensure_ascii=False) + "\n"


def swatch_row(c, ground=False):
    """Главные цвета темы без повторов: три акцента и терминал (ground — ещё и фон первым)."""
    every = [c["surface"]] * ground + [c[k] for k in ("primary", "secondary", "tertiary")] + \
        [c[f"term{i}"] for i in (3, 2, 6, 4, 5, 1)]
    return list(dict.fromkeys(every))[:7 + ground]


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


def make(name, title, mode, c, out, picture=None, code="classic"):
    p = palette(name, title, mode, c, out, code)
    nb.PALETTES[name] = p
    nb.build(name)
    w = lambda rel, text: open(os.path.join(out, rel), "w").write(text)  # noqa: E731
    f = os.path.join(out, "colors.toml")
    lines = open(f).read().split("\n")
    lines[0] = f"# {title} — omarchy-themes/rices/caelestia (схема caelestia-dots/lib, GPL-3.0)."
    open(f, "w").write("\n".join(lines))
    w("btop.theme", btop(c, title))
    w("apps/fastfetch.jsonc", fastfetch(c, title))
    for ext, text in zip(("kitty", "txt"), logo.draw(c["secondary"], c["primary"])):
        w(f"apps/fastfetch-logo.{ext}", text)
    shutil.copyfile(os.path.join(HERE, "scripts", "fastfetch-logo.sh"), os.path.join(out, "apps", "fastfetch-logo.sh"))
    w("hyprland.lua", hypr_lua(c, title))
    roles = {k: v for k, v in c.items() if not re.match(r"term\d+$", k)}
    w("caelestia.json", json.dumps({"mode": mode, "roles": roles}, indent=1) + "\n")
    preview.draw(c, out, picture)


# ── тема из обоев (omarchy-rice-dynamic) ──
# Оригинал (caelestia-lib, src/scheme/generator.cpp) берёт цвет, которого на картинке больше всего, и приводит его к
# пастели Material: розовый свет на синем давал бледно-голубую тему. Здесь цвета ищет eye.py — по заметности — и они
# остаются такими, какие есть; терминал — тоже из цветов картинки. От Material — только набор ролей и их светлоты.
# Видео — по представительному кадру (wallpaper_colors.still).
DYNAMIC_BASE = "dark"
# слоты терминала 1…6 и тон (HCT), который от них ждут: красный — ошибки, зелёный — «добавлено» и строки, …
SLOTS = [("red", 25), ("green", 142), ("yellow", 88), ("blue", 262), ("magenta", 335), ("cyan", 200)]
NAMED = {"rosewater": "magenta", "flamingo": "magenta", "pink": "magenta", "mauve": "magenta", "red": "red", "maroon": "red",
         "peach": "yellow", "yellow": "yellow", "green": "green", "teal": "cyan", "sky": "cyan", "sapphire": "blue",
         "blue": "blue", "lavender": "blue"}
KDE = {"klink": "blue", "kvisited": "magenta", "knegative": "red", "kneutral": "yellow", "kpositive": "green"}
SUCCESS = {"success": (76, 38), "onSuccess": (15, 100), "successContainer": (30, 90), "onSuccessContainer": (90, 12)}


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
SEEN = {"wallpaper": (1.0, 0, 100, 1.0, 12, (55, 86), (28, 46)), "pure": (1.0, 0, 150, 1.0, 24, (55, 92), (20, 47)),
        "soft": (0.65, 0, 40, 0.8, 8, (66, 86), (34, 47)), "vivid": (1.3, 40, 150, 1.3, 16, (55, 82), (34, 47)),
        "pure-soft": (0.8, 0, 60, 1.0, 12, (60, 90), (28, 47)), "pure-vivid": (1.2, 0, 150, 1.4, 24, (55, 86), (28, 47)),
        "grey": (0, 0, 0, 0, 0, (72, 88), (28, 44))}
SEEN.update(mono=SEEN["wallpaper"], accent=SEEN["wallpaper"], vitreus=SEEN["wallpaper"])
# Режимы только этого райса, в общем списке dynamic_map.SCHEMES их нет. pywal — цвета, как в Modern (pywal16 --cols16,
# акценты — его ячейки 9, 13, 14), поднятые до читаемой светлоты
EXTRA_SCHEMES = ("pywal",)
SEEN["pywal"] = (1.0, 0, 150, 1.0, 20, (62, 92), (20, 46))

# ── разбор картинки с кэшем: карусель обоев показывает палитру каждой карточки (swatches) ──
CACHE = os.path.join(os.environ.get("XDG_CACHE_HOME") or os.path.expanduser("~/.cache"), "omarchy-caelestia", "looks")


def look(image, what="eye"):
    """Что прочитано с обоев: eye — цвета (eye.look), pywal — то же из 16 цветов pywal, dark — тёмные ли они (Iris)."""
    st = os.stat(image)
    code = "".join(open(os.path.join(HERE, f)).read() for f in ("eye.py", "hct.py"))
    ident = f"{os.path.realpath(image)}\0{st.st_size}\0{st.st_mtime_ns}\0{what}\0{code}"
    f = os.path.join(CACHE, hashlib.sha1(ident.encode()).hexdigest()[:24] + ".json")
    try:
        with open(f) as fh:
            return json.load(fh)
    except (OSError, ValueError):
        pass
    if what == "dark":
        got = bool(wc.iris(image)["dark"])
    else:
        with tempfile.TemporaryDirectory() as tmp:
            picture = str(wc.still(image, tmp))
            got = eye.look(picture) if what == "eye" else wal_look(picture)
    os.makedirs(CACHE, exist_ok=True)
    tmp = f"{f}.{os.getpid()}.tmp"
    with open(tmp, "w") as fh:
        json.dump(got, fh, default=float)
    os.replace(tmp, f)
    with open(f) as fh:  # одинаковые типы и из кэша, и сразу
        return json.load(fh)


def wal_look(picture):
    """16 цветов pywal в том же виде, что eye.look. Без pywal — приблизительно (crt/colors.py quantize)."""
    import importlib.util
    spec = importlib.util.spec_from_file_location("crt_colors", os.path.join(HERE, "..", "crt", "colors.py"))
    crt = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(crt)
    got = crt.cb.pywal(picture)
    cols = [got["colors"][f"color{i}"] for i in range(16)] if got else crt.quantize(picture)
    if not cols:
        raise wc.Error("pywal не прочитал картинку")
    x = [hct.from_hex(c) for c in cols]
    # у светлой темы фон — самый светлый из его цветов, а не 15-й: тот подмешан к белому
    light = max(x[9:15], key=lambda v: v[2])
    return {"accents": [(*x[i], 1) for i in (9, 13, 14)], "dark": x[0][:2], "light": light[:2],
            "colours": [(*v, 1 / (i + 2)) for i, v in enumerate(x[9:15] + x[1:7])]}


def away(a, b):
    return abs((a - b + 180) % 360 - 180)


# Какой цвет обоев главный (lead) и какой фон у панелей (panels) — отдельно от режима. Идеи: «второй» — Noctalia
# (dysfunctional), фон в цвет обоев — Iris, HyDE и Noctalia. Код свой.
def common(colours, but, dark):
    """Чего на картинке больше всего, кроме почти чёрного (белого) и цвета but: близкие оттенки складываются."""
    pool = [x for x in colours if (x[2] > 14 if dark else x[2] < 92) and (x[1] < 9 or away(x[0], but[0]) > 34)] or colours
    like = lambda x, y: (x[1] < 9 and y[1] < 9) or (min(x[1], y[1]) >= 9 and away(x[0], y[0]) < 34)  # noqa: E731
    best = max(pool, key=lambda x: sum(y[3] for y in pool if like(x, y)) + x[3] * 0.01)
    # лицо семьи — насыщенный и не слишком редкий её цвет, а не средняя муть
    return max((y for y in pool if like(best, y)), key=lambda y: (y[1] + 4) * y[3] ** 0.35)


def seen(image, mode, scheme, lead="bright", panels="dark"):
    """Тема из цветов, которые видны на картинке (eye.py): акценты — её самые заметные цвета с их насыщенностью и
    светлотой (в пределах читаемого), панели — оттенка её же тёмных или светлых мест. Цвета
    терминала — тоже только её (terminal)."""
    dark = mode == "dark"
    gain, least, most, ground_gain, ground_most, on_dark, on_light = SEEN[scheme]
    got = look(image, "pywal" if scheme == "pywal" else "eye")
    ground = got["dark" if dark else "light"]
    found = got["accents"] or [(ground[0], ground[1], 60, 0)]
    if lead == "second":
        found = [found[1], found[0], *found[2:]] if len(found) > 1 else [common(got["colours"], found[0], dark), *found]
    if scheme == "mono":
        found = found[:1]
    lo, hi = on_dark if dark else on_light
    if panels == "colour":  # панели светлее обычных (или темнее — в светлой теме): акценту нужен запас
        lo, hi = (max(lo, 62), max(hi, 82)) if dark else (lo, min(hi, 42))

    def fit(x):
        # у почти серых картинок насыщенность не выдумываем: пол — не выше полутора своих
        return x[0], max(min(x[1] * gain, most), min(least, x[1] * 1.5)), max(lo, min(hi, x[2]))
    acc = [fit(x) for x in found]
    p = acc[0]
    # общий цвет картинки: чего на ней больше всего, кроме фона панелей и самого акцента (серебро машины, синева ночи)
    rest = [x for x in got["colours"] if (x[2] > 22 if dark else x[2] < 88) and (away(x[0], p[0]) > 34 or x[1] < 12)]
    body = fit(max(rest, key=lambda x: x[3])) if rest and scheme != "mono" else (p[0], p[1] * 0.55, p[2])
    s = acc[1] if len(acc) > 1 else body
    t = acc[2] if len(acc) > 2 else body if len(acc) > 1 else (p[0], p[1] * 0.75, min(hi, p[2] + 6))
    n = min(ground_most, ground[1] * ground_gain) * (1 if dark else 0.6)
    c = spread({"P": p, "S": s, "T": t, "N": (ground[0], n), "V": (ground[0], n * 1.5), "E": (25, 84)}, mode)
    if panels == "colour":
        # фон — цвет самих обоев: тот же тон, живая насыщенность, светлота на ступень ближе к картинке
        rich = min(34 if dark else 16, max(ground[1] * 1.15, 0)) * (gain if scheme in ("soft", "grey") else 1)
        for role, spec in ROLES.items():
            k, a, b = spec.split()
            if k in "NV" and (float(a) < 35 if dark else float(b) > 78):
                c[role] = hct.to_hex(ground[0], rich, 7 + float(a) * 0.95 if dark else float(b) - 4)
    for w, x in (("primary", p), ("secondary", s), ("tertiary", t)):
        up = w.capitalize()
        c[w] = hct.to_hex(*x)
        c["on" + up] = max((hct.to_hex(x[0], min(x[1], 30), 8), "#ffffff"), key=lambda v: contrast(v, c[w]))
        c[w + "Container"] = hct.to_hex(x[0], x[1] * (0.7 if dark else 0.5), 30 if dark else 90)
        c["on" + up + "Container"] = hct.to_hex(x[0], x[1] * 0.4, 90 if dark else 20)
    c["surfaceTint"] = c["primary"]
    c.update(terminal(got["colours"], acc, c, lo, hi, gain, scheme, dark))
    h, ch, _ = hct.from_hex(c["term1"])  # ошибки и кнопка выключения — тем же красным, что в терминале
    c.update(error=c["term1"], onError=max((hct.to_hex(h, 20, 8), "#ffffff"), key=lambda v: contrast(v, c["term1"])),
             errorContainer=hct.to_hex(h, ch * 0.7, 30 if dark else 90), onErrorContainer=hct.to_hex(h, ch * 0.4, 90 if dark else 20))
    return c


def terminal(found, acc, c, lo, hi, gain, scheme, dark):
    """Палитра терминала из цветов картинки, чужих нет. Слоту достаётся цвет, похожий по тону; если такого нет — другой
    цвет картинки, в том числе серый: пусть «зелёный» будет серебром машины, а не зеленью, которой на обоях нет.
    Исключение — красный: если его на картинке нет, остаётся приглушённый, иначе не увидеть ошибок."""
    lo, hi = (max(lo, 60), max(hi, 88)) if dark else (lo, hi)
    if scheme == "mono":
        found = [x for x in found if away(x[0], acc[0][0]) < 34 or x[1] < 8]
    pool = [(x[0], x[1], x[2]) for x in acc]
    for h, ch, t, _ in found:
        x = (h, ch * gain, max(lo, min(hi, t)))
        lab = lambda v: eye.oklab(np.array([nb.hex2rgb(hct.to_hex(*v))], float))[0]  # noqa: E731
        if (t > 30 if dark else t < 80) and all(np.linalg.norm(lab(x) - lab(y)) > 0.05 for y in pool):
            pool.append(x)
    # мало разных цветов — добавляем ступени светлоты тех же
    step = 0
    while len(pool) < 7:
        h, ch, t = pool[step % len(pool)]
        t2 = t + 14 if t + 14 <= (92 if dark else hi) else t - 14
        pool.append((h, ch * 0.8, max(lo, t2)))
        step += 1
    got, free = {}, list(pool)
    pairs = sorted((away(x[0], want), i, k) for i, x in enumerate(pool) for k, want in SLOTS if x[1] >= 14)
    for d, i, k in pairs:
        if d <= 40 and k not in got and pool[i] in free:
            got[k] = pool[i]
            free.remove(pool[i])
    if "red" not in got:
        got["red"] = (25, 0 if scheme == "grey" else max(36, min(acc[0][1], 60)) * min(gain, 1), 64 if dark else 42)
    for k, _ in SLOTS:
        if k in got:
            continue
        # «добавлено» и строки не должны сливаться с ошибками
        good = [x for x in free if away(x[0], got["red"][0]) > 34 or x[1] < 14] if k == "green" else free
        got[k] = (good or free or pool)[0]
        if got[k] in free:
            free.remove(got[k])
    out = {"term0": c["surfaceContainerHigh"], "term7": c["onSurfaceVariant"], "term8": c["outline"], "term15": c["onSurface"]}
    for i, (k, _) in enumerate(SLOTS, 1):
        h, ch, t = got[k]
        out[f"term{i}"] = hct.to_hex(h, ch, t)
        out[f"term{i + 8}"] = hct.to_hex(h, ch, min(94, t + 7) if dark else max(18, t - 7))
    return out


def colours(image, mode, base=DYNAMIC_BASE, scheme="wallpaper", lead="bright", panels="dark"):
    """Все роли темы из обоев image."""
    dark = mode == "dark"
    every = {n.removeprefix("caelestia-"): x for n, x in schemes().items()}
    c = seen(image, mode, scheme, lead, panels)
    if scheme == "accent":
        # палитра схемы облика, с обоев — только три акцентных семейства; в другом режиме — та же схема, если она в нём есть
        src = every.get(base, every[DYNAMIC_BASE])
        same = [x for x in every.values() if x[:2] == src[:2] and x[2] == mode] or \
               [x for x in every.values() if x[0] == src[0] and x[2] == mode] or [every["dark" if dark else "light"]]
        own = read_scheme(same[0][3])
        own.update({k: v for k, v in c.items() if re.search(r"primary|secondary|tertiary", k, re.I)})
        return own
    # именованные цвета оболочки — те же шесть слотов, а не свои
    slot = {k: c[f"term{i}"] for i, (k, _) in enumerate(SLOTS, 1)}
    for k, v in NAMED.items():
        c[k] = slot[v]
    for k, v in KDE.items():
        c[k], c[k + "Selection"] = slot[v], c["primaryContainer"]
    h, ch, _ = hct.from_hex(slot["green"])
    for k, (d, l) in SUCCESS.items():
        c[k] = hct.to_hex(h, min(ch, 40), d if dark else l)
    return c


def swatches(image, mode=None, **kw):
    """Палитра, которую поставят эти обои: фон, три акцента и цвета терминала без повторов. mode None — решают обои."""
    c = colours(image, mode or ("dark" if look(image, "dark") else "light"), **kw)
    return swatch_row(c, ground=True)


def dynamic(s, out, name, base=DYNAMIC_BASE, scheme="wallpaper", flip=False, lead="bright", panels="dark", code="classic"):
    c = colours(s["image"], s["mode"], base, scheme, lead, panels)
    with tempfile.TemporaryDirectory() as tmp:
        make(name, "Caelestia Dynamic", s["mode"], c, out, wc.still(s["image"], tmp), code)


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
