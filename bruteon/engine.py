"""Движок цветов Bruteon (Darkkal44/Bruteon, GPL-3.0) — его скрипты почти дословно, собранные в функции.

Источник (files/home/.config/…):
  • matugen/templates/quickshell.json — роли из matugen (схема dark, tonal-spot) → colors.json его оболочки;
  • quickshell/scripts/wall_accents.py — пастели peach / mint / lavender / yellow из оттенков обоев, 16 цветов терминала
    обоих режимов и fastfetch с пилюлями;
  • quickshell/scripts/gtk_theme.py, charcoal.py — «уголь» тёмного режима (оттенок primary, насыщенность 0.22);
  • nvim/lua/brutal/theme.lua — палитра nvim обоих режимов (фон, карточки, синтаксис);
  • matugen/templates/colors.lua (+ dark/), hypr/hyprland.lua — цвета окон и hyprbars.
Отличие одно: он пишет файлы в ~/.config, а здесь функции возвращают словари — их раскладывает build.py.
"""
import colorsys
import json
import subprocess

# ── цветовая математика (gtk_theme.py) ────────────────────────────────────────────────────────────────────────────


def rgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))


def hexa(c):
    return "#%02x%02x%02x" % tuple(round(max(0, min(1, v)) * 255) for v in c)


def mix(a, b, k):
    x, y = rgb(a), rgb(b)
    return hexa(tuple(x[i] + (y[i] - x[i]) * k for i in range(3)))


def pop(c):
    h, l, s = colorsys.rgb_to_hls(*rgb(c))
    return hexa(colorsys.hls_to_rgb(h, min(0.78, max(0.68, l)), min(0.85, s * 1.15 + 0.05)))


def soften(c, k, l=None):
    h, light, s = colorsys.rgb_to_hls(*rgb(c))
    return hexa(colorsys.hls_to_rgb(h, light if l is None else l, s * k))


def tint(p, light, sat):
    h = colorsys.rgb_to_hls(*rgb(p["primary"]))[0]
    return hexa(colorsys.hls_to_rgb(h, light, sat))


def charcoal(p):
    return {
        "panel": tint(p, 0.07, 0.22),
        "view": tint(p, 0.09, 0.22),
        "win": tint(p, 0.11, 0.22),
        "card": tint(p, 0.145, 0.22),
        "bar": tint(p, 0.188, 0.22),
        "edge": "#04060a",
        "outer": "#04060a",
        "drop": "#050403",
    }


def deep(c, l, s=0.52):
    """theme.lua deep(): оттенок c с заданной светлотой — чернила синтаксиса светлого режима."""
    h = colorsys.rgb_to_hls(*rgb(c))[0]
    return hexa(colorsys.hls_to_rgb(h, l, s))


def neutral(c):
    """charcoal.py neutral(): тёмные цвета терминала в тёмном режиме — с насыщенностью ×0.7."""
    if colorsys.rgb_to_hls(*rgb(c))[1] >= 0.45:
        return c
    return soften(c, 0.7)


# ── палитра из обоев (matugen + wall_accents.py) ──────────────────────────────────────────────────────────────────

# matugen/templates/quickshell.json: имя в colors.json ← роль matugen
QS_ROLES = {
    "surface": "surface", "surface_container": "surface_container", "surface_variant": "surface_variant",
    "primary": "primary", "primary_container": "primary_container", "on_primary_container": "on_primary_container",
    "on_surface": "on_surface", "on_surface_variant": "on_surface_variant", "outline": "outline",
    "outline_variant": "outline_variant", "base": "on_surface", "container": "on_surface_variant", "ink": "surface",
    "peach": "primary", "rose": "error", "mint": "tertiary", "lavender": "secondary", "yellow": "tertiary_fixed_dim",
}


def scheme(img, index=0):
    """apply_wallpaper.sh: `matugen image --mode dark --type scheme-tonal-spot --source-color-index N` → colors.json."""
    def run(i):
        r = subprocess.run(["matugen", "image", img, "--mode", "dark", "--type", "scheme-tonal-spot",
                            "--source-color-index", str(i), "--json", "hex", "--dry-run", "-q"],
                           capture_output=True, text=True)
        return r.stdout if r.returncode == 0 and r.stdout.strip() else None
    out = run(index) or run(0)
    if not out:
        raise RuntimeError("matugen не смог взять цвета из " + img)
    roles = json.loads(out)["colors"]
    pick = lambda role: roles[role]["default"]["color"].lower()  # noqa: E731
    d = {k: pick(r) for k, r in QS_ROLES.items()}
    return accents(img, d)


def accents(img, d):
    """wall_accents.py: пастели peach / mint / lavender / yellow — главные оттенки обоев (гистограмма 24 цветов)."""
    out = subprocess.run(["magick", img, "-resize", "200x200", "-colors", "24", "-format", "%c", "histogram:info:-"],
                         capture_output=True, text=True).stdout
    bins = {}
    for line in out.splitlines():
        if "#" not in line or ":" not in line:
            continue
        cnt = int(line.split(":")[0])
        h = line.split("#")[1][:6]
        r, g, b = (int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))
        hh, s, v = colorsys.rgb_to_hsv(r, g, b)
        if s < 0.1 or v < 0.2:
            continue
        k = int(hh * 36) % 36
        w = cnt * s
        e = bins.setdefault(k, [0.0, 0.0, 0.0])
        e[0] += w
        e[1] += w * hh if abs(hh - (k + 0.5) / 36) < 0.5 else w * (k + 0.5) / 36
        e[2] += w * s
    cols = [(hs / w, ss / w, 1.0, w) for k, (w, hs, ss) in bins.items()]

    def pastel(hh, s, l=0.76):
        r, g, b = colorsys.hls_to_rgb(hh, l, min(0.75, max(0.45, s)))
        return "#%02x%02x%02x" % (round(r * 255), round(g * 255), round(b * 255))

    def dist(a, b):
        x = abs(a - b) % 1
        return min(x, 1 - x)

    total = sum(c[3] for c in cols) or 1
    ranked = [c for c in sorted(cols, key=lambda c: -c[3]) if c[3] / total >= 0.03]
    main = ranked[0][0] if ranked else colorsys.rgb_to_hsv(*rgb(d["peach"]))[0]
    hues = [main]
    for c in ranked[1:]:
        if all(dist(c[0], h_) > 0.07 for h_ in hues):
            hues.append(c[0])
        if len(hues) == 4:
            break
    if len(hues) == 1:
        hues.append(next((w for w in (0.96, 0.05, 0.58) if dist(w, main) > 0.1), (main + 0.5) % 1))
    n = len(hues)
    tone = [0.77] * n
    while len(hues) < 4:
        hues.append(hues[(len(hues) - n) % n])
        tone.append(0.67 if len(hues) <= n * 2 else 0.85)
    sat = {round(h, 3): s_ for h, s_, v, n_ in cols}
    d = dict(d)
    for slot, i in zip(("peach", "mint", "lavender", "yellow"), range(4)):
        d[slot] = pastel(hues[i], max(0.58, sat.get(round(hues[i], 3), 0.62)), tone[i])
    return d


# ── терминал (wall_accents.py «Terminal inks» + charcoal.py terminal()) ───────────────────────────────────────────


def _ink(hex_):
    h = colorsys.rgb_to_hls(*rgb(hex_))[0]
    return hexa(colorsys.hls_to_rgb(h, 0.36, 0.48))


def terminal(d, mode):
    """Его alacritty: {bg, fg, cursor_text, cursor, sel_text, sel, ansi16[16], extra[...] (индексы 16+)}."""
    soft = mix(d["base"], "#ffffff", 0.55)
    m = {"red": _ink("#ffb4ab"), "green": _ink(d["mint"]), "yellow": _ink(d["yellow"]), "blue": _ink(d["lavender"]),
         "cyan": _ink(d["lavender"]), "magenta": _ink(d["peach"])}
    dim = mix(d["ink"], soft, 0.45)
    fills = [d["peach"], d["mint"], d["lavender"], d["yellow"], d["rose"], d["container"]]
    order = ("red", "green", "yellow", "blue", "magenta", "cyan")
    if mode == "dark":
        ch = charcoal(d)
        bg, fg = ch["win"], d["on_surface"]
        pal = {"red": d["rose"], "green": d["mint"], "yellow": d["yellow"], "blue": d["lavender"],
               "cyan": d["lavender"], "magenta": d["peach"]}
        black, white, dimblack = d["surface_variant"], d["on_surface"], d["outline"]
        extra = fills[:5] + [d["surface_variant"]] + fills[:5]
        fix = neutral
    else:
        bg, fg = soft, d["ink"]
        pal, black, white, dimblack = m, d["ink"], d["ink"], dim
        extra = fills + [_ink(c) for c in fills[:5]]
        fix = lambda c: c  # noqa: E731
    normal = [black] + [pal[k] for k in order] + [white]
    bright = [dimblack] + [pal[k] for k in order] + [white]
    return {"bg": bg, "fg": fix(fg), "cursor_text": bg, "cursor": fix(fg), "sel_text": fix(d["ink"]),
            "sel": fix(d["peach"]), "ansi16": [fix(c) for c in normal + bright], "extra": [fix(c) for c in extra]}


# ── nvim (nvim/lua/brutal/theme.lua M.palette) ────────────────────────────────────────────────────────────────────


def nvim(d, mode):
    if mode == "dark":
        tb = terminal(d, "dark")["bg"]
        c = {"bg": tb, "panel": mix(tb, "#ffffff", 0.04), "card": soften(d["surface_variant"], 0.4, 0.2),
             "ink": d["on_surface"], "dim": mix(d["on_surface"], tb, 0.45), "line": "#050403",
             "edge": soften(d["surface_variant"], 0.45, 0.31), "on": d["ink"]}
        for k in ("peach", "rose", "mint", "lavender", "yellow"):
            c[k] = pop(d[k])
        c["syn"] = {"red": c["rose"], "a": c["peach"], "b": c["mint"], "c": c["lavender"], "d": pop(d["yellow"])}
    else:
        bg = mix(d["base"], "#ffffff", 0.55)
        c = {"bg": bg, "panel": d["base"], "card": mix(d["base"], d["container"], 0.6), "ink": d["ink"],
             "dim": mix(d["ink"], bg, 0.45), "line": d["ink"], "edge": d["ink"], "on": d["ink"]}
        for k in ("peach", "rose", "mint", "lavender", "yellow"):
            c[k] = d[k]
        c["syn"] = {"red": deep(d["rose"], 0.37), "a": deep(d["peach"], 0.36), "b": deep(d["mint"], 0.36),
                    "c": deep(d["lavender"], 0.27), "d": deep(d["yellow"], 0.27)}
    c["select"] = mix(c["bg"], c["peach"], 0.28 if mode == "dark" else 0.75)
    c["cursorline"] = mix(c["bg"], c["peach"], 0.1 if mode == "dark" else 0.22)
    return c


# ── окна (matugen/templates/colors.lua, dark/colors.lua + charcoal.py windows(), hypr/hyprland.lua) ────────────────


def windows(d, mode):
    """Рамка, тень и hyprbars: светлый — значения по умолчанию его hyprland.lua (#161110, кнопка #85736b), заголовок
    кремовый (on_surface) с тёмным текстом; тёмный — «уголь»: рамка и кнопка #04060a, тень #050403, полоса — bar."""
    if mode == "dark":
        ch = charcoal(d)
        return {"border": ch["outer"], "shadow": ch["drop"], "bar": ch["bar"], "bar_inactive": ch["card"],
                "bar_text": d["on_surface"], "button": ch["edge"], "button_fg": "#efdfd6"}
    return {"border": "#161110", "shadow": "#161110", "bar": d["on_surface"], "bar_inactive": d["on_surface_variant"],
            "bar_text": d["surface"], "button": "#85736b", "button_fg": "#efdfd6"}


# ── его Theme.qml (цвета оболочки в светлом / тёмном режиме) ────────────────────────────────────────────────────────


def qs_theme(d, mode):
    """services/Theme.qml при t = 0 / 1: base, container, panel, ink, line, shadow и пастели — для скина бара
    (ключи bruteon_* в colors.toml темы) и прочих частей Omarchy, что рисуют «как у него»."""
    if mode == "dark":
        t = {"base": tint(d, 0.145, 0.22), "container": tint(d, 0.075, 0.22), "panel": tint(d, 0.07, 0.22),
             "ink": d["on_surface"], "line": "#04060a", "shadow": "#050403"}
        for k in ("peach", "rose", "mint", "lavender"):
            t[k] = pop(d[k])
    else:
        t = {"base": d["base"], "container": d["container"], "panel": d["base"], "ink": d["ink"], "line": d["ink"],
             "shadow": d["ink"]}
        for k in ("peach", "rose", "mint", "lavender"):
            t[k] = d[k]
    t["yellow"] = d["yellow"]
    t["outline"] = d["outline"]
    return t
