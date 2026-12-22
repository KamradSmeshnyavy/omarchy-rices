#!/usr/bin/python3
"""Темы hex-<профиль> — свой райс HEX, «рабочее место оператора» (tmux, msfconsole, nmap, hexdump на живых данных).

Палитра профиля — одиннадцать ролей оболочки (ROLES) и раскладка кода (SYNTAX): код многоцветный, в основе
цвета самой темы плюс несколько добавленных; главные роли различимы между собой (check_syntax). Исключение — Mono: там роли различаются
яркостью и начертанием. Pastel и оба BlackArch — по мотивам ручных тем pastel-hacker и black-arch-* из dotfiles.

Каждая тема несёт hex.json — роли и вид профиля (шрифт, шейдер, скругление), его читают части оболочки.
Обои рисует hexart.py; своя палитра — colors.py (omarchy-hex-colors).

  python3 build.py                 все профили
  python3 build.py crt mono        выбранные
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, "..", "nothing"))
import build as nb  # noqa: E402
import hexart  # noqa: E402
from palettes import contrast, delta_e, lab, luminance  # noqa: E402

ROLES = ["bg", "panel", "line", "dim", "fg", "bright", "accent", "accent2", "alert", "warn", "ok"]

# вид профиля по умолчанию; у профилей ниже — только отличия
LOOK = {"font": "DotMatrix Term", "shader": "", "rounding": 0, "glow": 0.0, "scan": 0.0, "grey": False,
        "rain": False}

PALETTES = {
    "pastel": ("Pastel", "0d0e1a 15172a 2a2d48 7f7c9c dcd7e6 f6f3fb 7dcea0 c9a0dc f1948a f5cba7 a9dc9a",
               {"font": "Departure Mono", "rounding": 8}),
    # спокойный вид райса: цвета BlackArch Pastel, один обычный шрифт; variant читают части оболочки (бар — HxCalm)
    "minimal": ("Minimal", "14161a 1b1e23 2c3038 81868f dcd7cf f2efe8 6bb8e0 b8cc80 e8a0a0 e8c890 b8cc80",
                {"font": "JetBrainsMono Nerd Font", "rounding": 0, "variant": "minimal"}),
    "blackarch": ("BlackArch", "000000 0a0c0f 1d2229 6e757e e6e1cf ffffff 36a3d9 b8cc52 f07178 e6b673 b8cc52", {}),
    "blackarch-pastel": ("BlackArch Pastel",
                         "14161a 1b1e23 2c3038 81868f dcd7cf f2efe8 6bb8e0 b8cc80 e8a0a0 e8c890 b8cc80", {"rounding": 4}),
    "crt": ("CRT", "030a04 071209 123a1a 2f8a45 7dfc9b d4ffe0 33ff66 a8ff3e ff5a4e e8ff6a 33ff66",
            {"font": "VT323 HEX", "shader": "crt", "glow": 0.55, "scan": 0.28}),
    "amber": ("Amber", "0b0700 150d02 3a2608 93651c ffc56a ffe6b8 ffb000 ff8a00 ff4f3a ffd25a d8c25a",
              {"font": "VT323 HEX", "shader": "crt", "glow": 0.5, "scan": 0.28}),
    "mono": ("Mono", "000000 0d0d0d 262626 707070 e4e4e4 ffffff ffffff b0b0b0 ff3b3b d0d0d0 e4e4e4",
             {"font": "Share Tech Mono", "grey": True}),
    "matrix": ("Matrix", "000802 021006 0a3014 1f8a3a 9effb4 e6ffec 00ff41 00c832 ff3b30 c8ff00 00ff41",
               {"font": "Share Tech Mono", "glow": 0.35, "rain": True}),
    "redteam": ("Red Team", "0b0505 150909 3b1616 8f6464 f2dcdc fff3f3 ff3434 ff8a3d ffcf3f ff8a3d 8fd18a", {}),
    "blueteam": ("Blue Team", "040a12 0a1422 17304f 61809f d6e5f5 f3f8ff 3d8bff 3ddcff ff5f6d ffc14d 48d89a", {}),
    "netrunner": ("Netrunner", "08080d 11111a 262636 6f7385 e6f1f1 ffffff fcee0a 00f0ff ff2a55 ff9f1c 3dff9a",
                  {"font": "Share Tech Mono"}),
    "synthwave": ("Synthwave", "100a1c 1a1130 33215a 8c78b4 f1e6ff ffffff ff3ea5 36e2ff ff5a5a ffd166 7dffb2",
                  {"font": "Departure Mono", "rounding": 4}),
    "ice": ("Ice", "060a0d 0c1419 1b2d38 5f7f8f dff2fb ffffff 7fe7ff b4c8ff ff7a90 ffe08a 8fffd0", {}),
    "paper": ("Paper", "f3efe4 e9e3d3 cdc4ad 6d6858 1c1b17 000000 17703a 1f4fa8 b3261e 8a5a00 17703a", {}),
}

# цвета кода: ключевые слова, функции, строки, числа и константы, типы, поля и ключи, спецсимволы (escape, декораторы,
# макросы), параметры, self / this. Имя роли — цвет самой темы, hex — добавленный только для кода: своих цветов у профиля
# 3–5, на код не хватает. Раскладка как в Catppuccin / Rosé Pine: переменные — цвет текста, self — тревога, числа и
# константы — одним цветом, поля делят цвет с типами
SYN_ROLES = ["keyword", "function", "string", "number", "type", "property", "special", "param", "builtin"]
SYNTAX = {
    "pastel": "accent2 8fb8f0 accent warn 8dd4cc 8dd4cc f0a6ca e2bcc4 alert",
    "blackarch": "ff8f40 warn ok d2a6ff accent 95e6cb 95e6cb dcc0a0 alert",
    "minimal": "e8a27c warn ok c9b0e6 accent 9fd8c8 9fd8c8 d0bca4 alert",
    "blackarch-pastel": "e8a27c warn ok c9b0e6 accent 9fd8c8 9fd8c8 d0bca4 alert",
    "crt": "accent 62e6ff warn ffb347 5fe0c0 5fe0c0 ffb347 bright alert",
    "amber": "accent2 warn a9d66b e0a0c8 7fc8b8 7fc8b8 e0a0c8 bright alert",
    "mono": "ffffff f0f0f0 a8a8a8 d0d0d0 dcdcdc b8b8b8 c4c4c4 cccccc ffffff",
    "matrix": "accent 5fe8ff warn ffb84d 4fd6b0 4fd6b0 ffb84d bright alert",
    "redteam": "accent accent2 ok d8a6f0 7fc4d8 7fc4d8 d8a6f0 e0c0ac alert",
    "blueteam": "c792ea accent ok warn accent2 accent2 ff8fb3 b4c4e0 alert",
    "netrunner": "accent accent2 ok warn b48cff b48cff ff6ad5 c0cad8 alert",
    "synthwave": "accent accent2 ok warn b9a2ff b9a2ff ff9e64 dcc0e8 alert",
    "ice": "accent2 accent ok warn c9a8f5 c9a8f5 f5b0d8 bccbdc alert",
    "paper": "8a2f86 accent2 ok warn 0b6a78 0b6a78 b0307a 5e4c3a alert",
}

# вариант «только цвета темы» (omarchy-hex-colors try b): буква — роль, добавленных цветов нет
THEME_ROLES = dict(a="accent", b="accent2", r="alert", w="warn", g="ok", f="fg", t="bright")
SYNTAX_THEME = {
    "pastel": "bawrgfrfr", "blackarch": "rwgwafrfr", "blackarch-pastel": "rwgwafrfr", "minimal": "rwgwafrfr", "crt": "atwrbfrfr",
    "amber": "bwgrafrfr", "matrix": "atwrbfrfr", "redteam": "abgrrfrfr", "blueteam": "abgwwfrfr",
    "netrunner": "rbgwafwfr", "synthwave": "abgwwfrfr", "ice": "bagwwfrfr", "paper": "rbgwwfrfr",
}

mix = nb.mix


def theme_syntax(roles, letters):
    return {k: roles[THEME_ROLES[c]] for k, c in zip(SYN_ROLES, letters)}


def profile(v):
    title, colors, look = PALETTES[v]
    roles = dict(zip(ROLES, ("#" + c for c in colors.split())))
    return {"id": v, "title": title, "roles": roles,
            "syntax": {k: roles.get(c, "#" + c) for k, c in zip(SYN_ROLES, SYNTAX[v].split())}, "look": {**LOOK, **look}}


def ensure(c, bg, need):
    """Сдвинуть цвет от фона (к белому на тёмном, к чёрному на светлом), пока контраст не станет need."""
    to = "#000000" if luminance(bg) > 0.4 else "#ffffff"
    for _ in range(60):
        if contrast(c, bg) >= need:
            break
        c = mix(c, to, 0.05)
    return c


def derive(bg, accent, alert, accent2=None):
    """Одиннадцать ролей из фона, акцента и тревоги — своя палитра и тема из обоев."""
    light = luminance(bg) > 0.4
    ink = "#000000" if light else "#ffffff"
    accent, alert = ensure(accent, bg, 4.5), ensure(alert, bg, 4.5)
    fg = ensure(mix(mix(bg, ink, 0.88), accent, 0.10), bg, 7)
    return {"bg": bg, "panel": mix(bg, mix(accent, ink, 0.5), 0.06), "line": mix(bg, mix(accent, ink, 0.4), 0.18),
            "dim": ensure(mix(bg, fg, 0.48), bg, 3.6), "fg": fg, "bright": ink, "accent": accent,
            "accent2": ensure(accent2 or mix(accent, fg, 0.45), bg, 4.5), "alert": alert,
            "warn": ensure("#8a5a00" if light else "#ffc857", bg, 4.5),
            "ok": ensure("#17703a" if light else "#7fd88f", bg, 4.5)}


def derive_syntax(bg, accent):
    """Цвета кода для своей палитры и темы из обоев: набор под светлый или тёмный фон, чуть сдвинутый к акценту."""
    base = profile("paper" if luminance(bg) > 0.4 else "pastel")["syntax"]
    return {k: ensure(mix(c, accent, 0.12), bg, 4.5) for k, c in base.items()}


def check_syntax(prof):
    """Пять главных ролей кода должны различаться на глаз (ΔE Lab), все — читаться на фоне."""
    syn = prof["syntax"]
    main = SYN_ROLES[:5]
    bad = [f"{a}/{b} ΔE {d:.0f}" for i, a in enumerate(main) for b in main[i + 1:] if (d := delta_e(syn[a], syn[b])) < 18]
    return bad + [f"{k} контраст {c:.1f}" for k in syn if (c := contrast(syn[k], prof["roles"]["bg"])) < 4.5]


def by_hue(syn, hue, alt, skip=()):
    """Цвет кода, ближайший к оттенку hue (градусы Lab), для слотов терминала; нет близкого — alt, skip не берём."""
    def off(c):
        _, a, b = lab(c)
        return abs((math.degrees(math.atan2(b, a)) - hue + 180) % 360 - 180) if math.hypot(a, b) > 8 else 999
    c = min((x for x in syn.values() if x not in skip), key=off)
    return c if off(c) < 45 else alt


def palette(prof, out, name):
    """Роли профиля → формат общего генератора (nothing/build.py)."""
    r = prof["roles"]
    bg, fg, acc = r["bg"], r["fg"], r["accent"]
    light = luminance(bg) > 0.4
    code = prof["syntax"]
    syn = {k: code[k] for k in SYN_ROLES[:7]}
    syn["constant"] = code["number"]
    p = {"mode": "light" if light else "dark", "light_mode_file": light, "title": f"HEX {prof['title']}", "name": name,
         "out": out, "bg": bg, "panel": r["panel"], "raised": mix(r["panel"], r["line"], .6), "line": r["line"],
         "fg": fg, "dim": ensure(r["dim"], bg, 4.5), "comment": ensure(r["dim"], bg, 3.4), "accent": acc,
         "on_accent": max((bg, "#000000", "#ffffff"), key=lambda c: (contrast(c, acc) >= 4.5, c == bg, contrast(c, acc))),
         "selection": mix(bg, acc, .28), "diff_add": mix(bg, r["ok"], .16), "diff_del": mix(bg, r["alert"], .18),
         "diff_change": mix(bg, r["warn"], .13), "min_de": 0, "error": ensure(r["alert"], bg, 4.5),
         "warn": ensure(r["warn"], bg, 4.5), "info": acc, "ok": r["ok"], "ansi_yellow": r["warn"]}
    p["hint"] = p["dim"]
    p.update(builtin=code["builtin"], param=code["param"], operator=ensure(mix(code["property"], fg, .4), bg, 4.5),
             tonal=prof["look"]["grey"])
    p.update({k: ensure(c, bg, 4.5) for k, c in syn.items()})
    up = "#000000" if light else "#ffffff"
    ink = (fg, r["bright"])
    # слоты терминала: синий — акцент, пурпурный и бирюзовый — настоящие, из цветов кода
    six = [r["alert"], r["ok"], r["warn"], acc, by_hue(code, 325, r["accent2"], ink), by_hue(code, 200, mix(acc, r["bright"], .45), ink)]
    p["ansi16"] = [r["line"], *six, fg, p["dim"], *(mix(c, up, .22) for c in six), r["bright"]]
    p["wallpapers"] = lambda _p, d: walls(prof, d)
    return p


def walls(prof, out_dir):
    """Сцены в порядке показа: первая — обои профиля по умолчанию (у Matrix это дождь)."""
    os.makedirs(out_dir, exist_ok=True)
    order = ["netmap", "hexdump", "banner", "board", "rain"]
    if prof["look"]["rain"]:
        order.insert(0, order.pop())
    for i, n in enumerate(order, 1):
        hexart.paint(hexart.scene(n), prof["roles"]).save(os.path.join(out_dir, f"{i}-{n}.png"))


def hypr_lua(prof):
    r = {k: c.lstrip("#") for k, c in prof["roles"].items()}
    return f"""-- HEX {prof['title']}: рамка в один цвет, без теней (omarchy-themes/rices/hex/build.py).
-- Толщину, скругление и анимации задаёт стиль Customizer «HEX».
hl.config({{
	general = {{ col = {{ active_border = "rgba({r['accent']}ff)", inactive_border = "rgba({r['line']}ff)" }} }},
	group = {{ col = {{ border_active = "rgba({r['accent']}ff)", border_inactive = "rgba({r['line']}ff)" }} }},
	decoration = {{ shadow = {{ enabled = false }} }},
}})
"""


FASTFETCH = """{
  "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
  "logo": { "type": "file", "source": "~/.local/state/omarchy/current/theme/hex/logo.txt",
            "color": { "1": "blue", "2": "bright_black" }, "padding": { "top": 1, "left": 2, "right": 4 } },
  "display": { "separator": " ", "key": { "width": 10 }, "color": { "keys": "blue", "title": "blue" } },
  "modules": [
    "title", { "type": "separator", "string": "─" },
    { "type": "os", "key": "os" }, { "type": "kernel", "key": "kernel" }, { "type": "uptime", "key": "uptime" },
    { "type": "packages", "key": "pkgs" }, { "type": "shell", "key": "shell" }, { "type": "wm", "key": "wm" },
    { "type": "theme", "key": "theme" }, { "type": "cpu", "key": "cpu" }, { "type": "memory", "key": "mem" },
    { "type": "disk", "key": "disk", "folders": "/" }, "break", { "type": "colors", "symbol": "block" }
  ]
}
"""


def starship(prof):
    r = prof["roles"]
    return f'''# Приглашение HEX (omarchy-themes/rices/hex/build.py): ┌──(user㉿host)-[каталог] и └─$, при ошибке $ краснеет
palette = "hex"
add_newline = true
format = """
[┌──\\\\(](accent)$username[㉿](accent)$hostname[\\\\)-\\\\[](accent)$directory[\\\\]](accent)$git_branch$git_status$cmd_duration$status
[└─](accent)$character"""

[palettes.hex]
accent = "{r['accent']}"
bright = "{r['bright']}"
text = "{r['fg']}"
faint = "{r['dim']}"
alert = "{r['alert']}"
warn = "{r['warn']}"

[username]
show_always = true
format = "[$user]($style)"
style_user = "bold bright"
style_root = "bold alert"

[hostname]
ssh_only = false
format = "[$hostname]($style)"
style = "bold bright"

[directory]
format = "[$path]($style)[$read_only]($read_only_style)"
style = "bold text"
read_only = " ro"
read_only_style = "alert"
truncation_length = 4
truncation_symbol = "…/"

[git_branch]
format = "[-\\\\(](accent)[$branch]($style)[\\\\)](accent)"
style = "text"

[git_status]
format = "([ $all_status$ahead_behind]($style))"
style = "warn"

[cmd_duration]
format = "[ $duration]($style)"
style = "faint"

[status]
disabled = false
format = "[ exit $status]($style)"
style = "alert"

[character]
success_symbol = "[\\\\$](bold accent)"
error_symbol = "[\\\\$](bold alert)"
vimcmd_symbol = "[:](bold warn)"
'''


def code_details(p, out, name):
    """Точнее общего генератора: параметры, self, операторы — своим цветом; const-переменные — не константы."""
    par, own, op, fg, dim = p["param"], p["builtin"], p["operator"], p["fg"], p["dim"]
    groups = {
        "@variable.parameter": {"fg": par}, "@lsp.type.parameter": {"fg": par}, "@variable.parameter.builtin": {"fg": own},
        "@variable.builtin": {"fg": own, "italic": True}, "@lsp.type.selfParameter": {"fg": own, "italic": True},
        "@lsp.type.clsParameter": {"fg": own, "italic": True}, "@lsp.type.selfKeyword": {"fg": own, "italic": True},
        "Operator": {"fg": op}, "@operator": {"fg": op}, "@lsp.type.operator": {},
        # семантика LSP не перебивает разбор treesitter: ИМЯ заглавными — константа, обычная const-переменная — нет
        "@lsp.type.variable": {}, "@lsp.typemod.variable.readonly": {}, "@lsp.type.keyword": {}, "@lsp.type.string": {},
        "@lsp.type.comment": {}, "@lsp.type.number": {}, "@lsp.type.builtinType": {"fg": p["type"], "italic": True},
        "@string.documentation": {"fg": mix(p["string"], p["comment"], .45), "italic": True},
        "@keyword.directive": {"fg": p["special"]}, "@tag.builtin": {"fg": p["keyword"]},
        "@variable.member": {"fg": p["property"]}, "@punctuation.special": {"fg": p["special"]},
    }
    with open(os.path.join(out, "nvim", "colors", name + ".lua"), "a") as f:
        f.write("-- HEX: уточнения (hex/build.py, code_details)\n")
        for g, spec in groups.items():
            f.write(f'set(0, "{g}", {{ ' + ", ".join(
                f"{k} = {'true' if v is True else json.dumps(v)}" for k, v in spec.items()) + " })\n")

    path = os.path.join(out, "vscode-theme.json")
    t = json.load(open(path))
    for rule in t["tokenColors"]:
        if "variable.other.constant" in rule["scope"]:
            rule["scope"].remove("variable.other.constant")
        if "punctuation" in rule["scope"]:
            rule["scope"].remove("keyword.operator")

    def tok(scope, c, style=""):
        t["tokenColors"].append({"scope": scope, "settings": {"foreground": c, "fontStyle": style}})
    tok(["variable.other.constant"], fg)
    tok(["constant.other.caps", "variable.other.constant.property"], p["constant"])
    tok(["variable.parameter", "meta.parameter"], par)
    tok(["variable.language", "variable.language.this", "variable.language.self", "variable.language.special.self",
         "variable.parameter.function.language.special.self"], own, "italic")
    tok(["keyword.operator"], op)
    tok(["keyword.operator.new", "keyword.operator.expression", "keyword.operator.logical.python", "keyword.operator.wordlike"],
        p["keyword"])
    tok(["punctuation.definition.string"], p["string"])
    tok(["punctuation.section.embedded", "punctuation.definition.template-expression"], p["special"])
    sem = t["semanticTokenColors"]
    sem.pop("variable.readonly", None)
    sem.pop("variable", None)
    sem.update({"parameter": par, "operator": op, "selfParameter": {"foreground": own, "fontStyle": "italic"},
                "clsParameter": {"foreground": own, "fontStyle": "italic"}})
    nb.write(path, json.dumps(t, indent=2, ensure_ascii=False) + "\n")

    path = os.path.join(out, "helix.toml")
    h = open(path).read()
    for k, c in (("variable.parameter", par), ("operator", op)):
        old = next(ln for ln in h.split("\n") if ln.startswith(f'"{k}" = '))
        h = h.replace(old, f'"{k}" = "{c}"')
    nb.write(path, h)


def make(prof, out, name):
    key = "hex:" + name  # свой ключ: имена профилей (mono…) не должны попасть в таблицы общего генератора
    p = nb.PALETTES[key] = palette(prof, out, name)
    nb.build(key)
    code_details(p, out, name)
    r = prof["roles"]
    f = os.path.join(out, "colors.toml")
    lines = open(f).read().split("\n")
    lines[0] = f"# HEX {prof['title']} — omarchy-themes/rices/hex, свой райс (сборка: build.py поверх ../nothing/build.py)."
    nb.write(f, "\n".join(lines))
    nb.write(os.path.join(out, "hyprland.lua"), hypr_lua(prof))
    nb.write(os.path.join(out, "apps", "fastfetch.jsonc"), FASTFETCH)
    nb.write(os.path.join(out, "starship.toml"), starship(prof))
    logo = [("$2   " if i < 4 else "$20x ") + "$1" + row for i, row in enumerate(hexart.LOGO)]
    nb.write(os.path.join(out, "hex", "logo.txt"), "\n".join(logo) + "\n")
    nb.write(os.path.join(out, "hex.json"), json.dumps(
        {"profile": prof["id"], "title": prof["title"], "roles": r, "syntax": prof["syntax"], "look": prof["look"]}, indent=2, ensure_ascii=False) + "\n")
    with open(os.path.join(out, "apps", "tmux.conf"), "a") as t:
        t.write("\n# HEX: текущая вкладка яркая, соседние тусклые (tui/tmux/tmux.conf)\n"
                f'set -g @om_win_cur "{r["bright"]}"\nset -g @om_win_fg "{r["dim"]}"\n')


# ── omarchy-rice-dynamic: роли из обоев ──
DYNAMIC_BASE = "blackarch"


def base_modes():
    return {v: "light" if luminance(profile(v)["roles"]["bg"]) > 0.4 else "dark" for v in PALETTES}


def dynamic(s, out, name, base=DYNAMIC_BASE, scheme="wallpaper", flip=False):
    """accent — профиль base, с обоев только акцент; иначе все роли выводятся из фона, акцента и тревоги обоев."""
    prof = profile(base if base in PALETTES else DYNAMIC_BASE)
    if scheme == "accent":
        r = prof["roles"]
        if flip:
            r = derive("#0b0c0e" if luminance(r["bg"]) > 0.4 else "#f1f0ec", s["accent"], r["alert"])
        prof["roles"] = {**r, "accent": ensure(s["accent"], r["bg"], 4.5)}
    else:
        prof["roles"] = derive(s["bg"], s["accent"], s["alert"])
    if scheme != "accent" or flip:
        prof["syntax"] = derive_syntax(prof["roles"]["bg"], prof["roles"]["accent"])
        prof["look"] = {**prof["look"], "grey": False}
    prof.update(id="dynamic", title="Dynamic")
    make(prof, out, name)


def job(v):
    make(profile(v), os.path.join(HERE, v), f"hex-{v}")


if __name__ == "__main__":
    from multiprocessing import get_context
    names = sys.argv[1:] or list(PALETTES)
    if bad := [v for v in names if v not in PALETTES]:
        sys.exit(f"нет профиля {', '.join(bad)}; есть: {', '.join(PALETTES)}")
    if bad := {v: b for v in names if not PALETTES[v][2].get("grey") and (b := check_syntax(profile(v)))}:
        sys.exit("\n".join(f"{v}: {'; '.join(b)}" for v, b in bad.items()))
    for n in hexart.SCENES:  # маски рисуются один раз, процессы получают их готовыми (fork)
        hexart.scene(n)
    with get_context("fork").Pool(min(4, len(names))) as pool:
        pool.map(job, names, chunksize=1)
