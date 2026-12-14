#!/usr/bin/env python3
"""Темы wired-<палитра> — райс Wired, по мотивам erdajt/hyprdots (рабочий стол «из ASCII», семь палитр).

У оригинала нет лицензии, поэтому его код и его арт сюда не входят: всё своё. Из него взята только идея — шестнадцать
цветов в именованных ролях (base love pine gold foam iris rose text muted surface overlay highlight_med highlight_high
iris_bright subtle text_bright), по которым красится вся оболочка, и выбор семи открытых палитр (Rosé Pine, Catppuccin
Mocha, Dracula, Everforest, Nord, Tokyo Night и смесь Tokyo Night с Dracula). Значения ролей — из самих палитр
(лицензии MIT); 16 цветов терминала — их же официальные терминальные порты.

Каждая тема несёт wired.json (роли по именам) — его читают части оболочки (бар, дашборд, ASCII-обои, замок).
Обои — ASCII-сцены своего персонажа (art/, cells.py) и простой фон палитры.

  python3 build.py                 все семь
  python3 build.py nord dracula    выбранные
"""
import json
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "nothing"))
sys.path.insert(0, os.path.join(HERE, ".."))
import build as nb  # noqa: E402
from palettes import contrast  # noqa: E402

ROLES = ["base", "love", "pine", "gold", "foam", "iris", "rose", "text",
         "muted", "surface", "overlay", "highlight_med", "highlight_high", "iris_bright", "subtle", "text_bright"]

# роли каждой палитры (порядок ROLES), фон терминала и 16 цветов терминала
PALETTES = {
    "rose-pine": {
        "title": "Rosé Pine",
        "roles": "191724 eb6f92 31748f f6c177 9ccfd8 c4a7e7 ebbcba e0def4 6e6a86 1f1d2e 26233a 403d52 524f67 c4a7e7 908caa e0def4",
        "term": "1f1d2e",
        "ansi": "26233a eb6f92 31748f f6c177 9ccfd8 c4a7e7 ebbcba e0def4 6e6a86 eb6f92 31748f f6c177 9ccfd8 c4a7e7 ebbcba e0def4",
        "border2": "c4a7e7",
    },
    "catppuccin-mocha": {
        "title": "Catppuccin Mocha",
        "roles": "1e1e2e f38ba8 74c7ec f9e2af 94e2d5 cba6f7 89b4fa cdd6f4 6c7086 232334 313244 45475a 585b70 cba6f7 9399b2 cdd6f4",
        "term": "1e1e2e",
        "ansi": "45475a f38ba8 a6e3a1 f9e2af 89b4fa cba6f7 94e2d5 bac2de 585b70 f28fad b5e8b0 fae3b0 b4befe d0a9ff a6e9d5 f2f2f2",
        "border2": "cba6f7",
    },
    "dracula": {
        "title": "Dracula",
        "roles": "282a36 ff5555 50fa7b f1fa8c 8be9fd bd93f9 ff79c6 f8f8f2 6272a4 2d2f3d 343746 44475a 545772 bd93f9 9da5c9 f8f8f2",
        "term": "282a36",
        "ansi": "21222c ff5555 50fa7b f1fa8c bd93f9 ff79c6 8be9fd f8f8f2 6272a4 ff6e6e 69ff94 ffffa5 d6acff ff92df a4ffff ffffff",
        "border2": "bd93f9",
    },
    "everforest": {
        "title": "Everforest",
        "roles": "2d353b e67e80 7fbbb3 dbbc7f 83c092 d699b6 a7c080 d3c6aa 7a8478 343f44 3d484d 475258 56635f d699b6 9da9a0 d3c6aa",
        "term": "2b3339",
        "ansi": "2b3339 e67e80 a7c080 dbbc7f 7fbbb3 d699b6 83c092 d3c6aa 4b565c f85552 8da101 dfa000 3a94c5 df69ba 35a77c e8e5d5",
        "border2": "83c092",
    },
    "nord": {
        "title": "Nord",
        "roles": "2e3440 bf616a 5e81ac ebcb8b 8fbcbb b48ead 88c0d0 e5e9f0 7b88a1 3b4252 434c5e 4c566a 616e88 b48ead a5afc0 eceff4",
        "term": "2e3440",
        "ansi": "3b4252 bf616a a3be8c ebcb8b 81a1c1 b48ead 88c0d0 e5e9f0 4c566a bf616a a3be8c ebcb8b 81a1c1 b48ead 8fbcbb eceff4",
        "border2": "81a1c1",
    },
    "tokyo-night": {
        "title": "Tokyo Night",
        "roles": "1a1b26 f7768e 9ece6a e0af68 7dcfff bb9af7 7aa2f7 c0caf5 565f89 1f2335 24283b 292e42 3b4261 bb9af7 737aa2 c0caf5",
        "term": "1a1b26",
        "ansi": "15161e f7768e 9ece6a e0af68 7aa2f7 bb9af7 7dcfff a9b1d6 414868 f7768e 9ece6a e0af68 7aa2f7 bb9af7 7dcfff c0caf5",
        "border2": "bb9af7",
    },
    "tokyo-dracula": {
        "title": "Tokyo Dracula",
        "roles": "1a1b26 ff7a93 9ece6a e0af68 7dcfff c099ff 7aa2f7 c8d3f5 565f89 1f2335 24283b 292e42 3b4261 c099ff 737aa2 eaeaf5",
        "term": "1a1b26",
        "ansi": "1a1b26 ff7a93 9ece6a e0af68 7aa2f7 c099ff 7dcfff c8d3f5 24283b ff92b5 b5e07a f1fa8c 8db2ff cba6f7 8be9fd eaeaf5",
        "border2": "c099ff",
    },
    # монохром (своё): только ступени серого, «акцент» — светлый серый; терминал — ступени серого
    "mono": {
        "title": "Mono",
        "roles": "141414 c8c8c8 7c7c7c dadada a8a8a8 9a9a9a e6e6e6 d8d8d8 5c5c5c 1b1b1b 242424 353535 474747 b4b4b4 8a8a8a f2f2f2",
        "term": "141414",
        "ansi": "242424 a0a0a0 8c8c8c c8c8c8 b4b4b4 989898 d2d2d2 d8d8d8 5c5c5c bcbcbc a8a8a8 e0e0e0 c8c8c8 b0b0b0 e6e6e6 f2f2f2",
        "border2": "8a8a8a",
    },
}


# подсветка синтаксиса в своей схеме wired-<палитра> — как её раскладывают официальные схемы палитр (цвета — их же):
# ключевые слова, функции, строки, числа, типы, свойства, спецсимволы / операторы, константы
SYNTAX = {
    "rose-pine": dict(keyword="#31748f", function="#ebbcba", string="#f6c177", number="#f6c177", type="#9ccfd8",
                      property="#c4a7e7", special="#908caa", constant="#f6c177"),
    "catppuccin-mocha": dict(keyword="#cba6f7", function="#89b4fa", string="#a6e3a1", number="#fab387",
                             type="#f9e2af", property="#b4befe", special="#89dceb", constant="#fab387"),
    "dracula": dict(keyword="#ff79c6", function="#50fa7b", string="#f1fa8c", number="#bd93f9", type="#8be9fd",
                    property="#f8f8f2", special="#ff79c6", constant="#bd93f9"),
    "everforest": dict(keyword="#e67e80", function="#a7c080", string="#83c092", number="#d699b6", type="#dbbc7f",
                       property="#7fbbb3", special="#e69875", constant="#d699b6"),
    "nord": dict(keyword="#81a1c1", function="#88c0d0", string="#a3be8c", number="#b48ead", type="#8fbcbb",
                 property="#d8dee9", special="#81a1c1", constant="#b48ead"),
    "tokyo-night": dict(keyword="#bb9af7", function="#7aa2f7", string="#9ece6a", number="#ff9e64", type="#2ac3de",
                        property="#73daca", special="#89ddff", constant="#ff9e64"),
    # монохром: роль — светлотой, как у Mono
    "mono": dict(keyword="#f2f2f2", function="#ffffff", string="#a8a8a8", number="#dadada", type="#c8c8c8",
                 property="#9a9a9a", special="#e6e6e6", constant="#dadada"),
    "tokyo-dracula": dict(keyword="#c099ff", function="#82aaff", string="#c3e88d", number="#ff966c", type="#65bcff",
                          property="#4fd6be", special="#86e1fc", constant="#ff966c"),
}


def roles(v):
    return dict(zip(ROLES, ("#" + c for c in PALETTES[v]["roles"].split())))


def readable(c, bg, need):
    for _ in range(40):
        if contrast(c, bg) >= need:
            break
        c = nb.mix(c, "#ffffff", 0.06)
    return c


def palette(v):
    r = roles(v)
    bg = r["base"]
    p = {
        "mode": "dark", "title": f"Wired {PALETTES[v]['title']}", "name": f"wired-{v}", "out": os.path.join(HERE, v),
        "bg": bg, "panel": r["surface"], "raised": r["overlay"], "line": r["highlight_med"],
        "fg": r["text"], "dim": readable(r["subtle"], bg, 4.5), "comment": readable(r["muted"], bg, 3),
        "accent": r["rose"], "on_accent": bg, "selection": r["highlight_med"],
        "diff_add": nb.mix(bg, r["foam"], 0.14), "diff_del": nb.mix(bg, r["love"], 0.14),
        "diff_change": nb.mix(bg, r["gold"], 0.12), "min_de": 0,
        "ansi16": ["#" + c for c in PALETTES[v]["ansi"].split()],
    }
    syn = SYNTAX[v]
    for role, c in syn.items():
        p[role] = readable(c, bg, 4.5)
    st = {"error": r["love"], "warn": r["gold"], "info": r["foam"], "ok": r["pine"]}
    p.update({k: readable(c, bg, 4.5) for k, c in st.items()}, ansi_yellow=r["gold"], hint=p["dim"])
    p["wallpapers"] = lambda pp, d: walls(v, d)
    return p


# его обои (erdajt/hyprdots, Wallpapers/) по палитрам, как у него по папкам. Без лицензии — в git их нет: качаются
# при сборке в ~/.cache/omarchy-wired/walls и кладутся в тему как 0r-*.jpg (≤ 2880 px, в .gitignore). Картинки с
# персонажами чужих франшиз (Lain, Рик и Морти, Годзё, The Last of Us) не берём — только пейзажи и абстракцию.
HD_RAW = "https://raw.githubusercontent.com/erdajt/hyprdots/main/Wallpapers/"
HD_WALLS = {
    "rose-pine": ["catppuccin/tokyo.png", "flowers.png"],
    "catppuccin-mocha": ["catppuccin/cat.jpg", "catppuccin/katana.png", "catppuccin/squiggly.png",
                         "catppuccin/space_stars.png", "catppuccin/tokyo.png"],
    "dracula": ["arch.png", "catppuccin/tokyo.png"],
    "everforest": ["arch-everforest.jpg", "everforest/cludy-forest.jpg", "everforest/tree-everforest.png"],
    "nord": ["arch.png", "flowers.png"],
    "tokyo-night": ["arch.png", "catppuccin/tokyo.png"],
    "tokyo-dracula": ["arch.png", "catppuccin/tokyo.png", "catppuccin/space_stars.png"],
}


def hd_fetch(rel):
    """Файл его обоев: из ref-клона (~/src/rice-refs/hyprdots), иначе скачать в кэш. None — не вышло."""
    import urllib.request
    local = os.path.expanduser("~/src/rice-refs/hyprdots/Wallpapers/" + rel)
    if os.path.isfile(local) and not os.path.islink(local):
        return local
    cache = os.path.expanduser("~/.cache/omarchy-wired/walls/" + rel.replace("/", "_"))
    if os.path.isfile(cache):
        return cache
    if os.environ.get("WIRED_NO_FETCH") == "1":
        return None
    os.makedirs(os.path.dirname(cache), exist_ok=True)
    try:
        with urllib.request.urlopen(HD_RAW + rel, timeout=60) as r, open(cache + ".part", "wb") as f:
            while chunk := r.read(1 << 20):
                f.write(chunk)
        os.replace(cache + ".part", cache)
        return cache
    except OSError as e:
        print(f"  wired: {rel} не скачан ({e})", file=sys.stderr)
        return None


def hd_walls(v, out_dir):
    from PIL import Image
    Image.MAX_IMAGE_PIXELS = None
    for rel in HD_WALLS.get(v, []):
        stem = os.path.splitext(os.path.basename(rel))[0].replace("_", "-")
        dst = os.path.join(out_dir, f"0r-{stem}.jpg")
        if os.path.isfile(dst):
            continue
        src = hd_fetch(rel)
        if not src:
            continue
        im = Image.open(src).convert("RGB")
        im.thumbnail((2880, 2880), Image.LANCZOS)
        im.save(dst, quality=92, optimize=True)


def walls(v, out_dir):
    """Простой фон палитры: base с мягким пятном surface. ASCII-сцены персонажа кладёт cells.py (1-*.png)."""
    from PIL import Image, ImageDraw, ImageFilter
    os.makedirs(out_dir, exist_ok=True)
    r = roles(v)
    W, H = 2880, 1800
    im = Image.new("RGB", (W, H), nb.hex2rgb(r["base"]))
    glow = Image.new("L", (W, H), 0)
    ImageDraw.Draw(glow).ellipse([W * 0.1, H * 0.1, W * 0.9, H * 0.9], fill=90)
    glow = glow.filter(ImageFilter.GaussianBlur(360))
    im = Image.composite(Image.new("RGB", (W, H), nb.hex2rgb(r["overlay"])), im, glow)
    im.save(os.path.join(out_dir, "9-plain.png"), optimize=True)
    hd_walls(v, out_dir)
    scenes = os.path.join(HERE, "art", "out", v)  # ASCII-кадры персонажа (cells.py), если собраны
    if os.path.isdir(scenes):
        art = os.path.dirname(scenes)
        for stem in ("operator", "room", "room-classic", "zine", "machines", "machines-dark"):
            still = os.path.join(scenes, stem + ".png")
            meta = os.path.join(art, stem + ".cells.json")
            if not os.path.isfile(still):
                continue
            # копия, не ссылка: Omarchy раскрывает ссылку обоев до настоящего файла, и .cells.json рядом бы не нашёлся
            dst = os.path.join(out_dir, f"1-{stem}.png")
            if os.path.lexists(dst):
                os.unlink(dst)
            shutil.copyfile(still, dst)
            # рядом — описание ASCII-анимации для оболочки (kamradsmeshnyavy.background, AsciiLayer.qml)
            if os.path.isfile(meta):
                m = json.load(open(meta))
                m.update(cells=os.path.join(art, m["cells"]), glyphs=os.path.join(art, m["glyphs"]),
                         roles=[roles(v)[k] for k in ROLES])
                with open(os.path.join(out_dir, f"1-{stem}.cells.json"), "w") as f:
                    json.dump(m, f, indent=1)
                    f.write("\n")


def hypr_lua(v):
    """Рамка — градиент rose → второй цвет под 45°, неактивная — overlay; размытие с лёгкой насыщенностью."""
    r = roles(v)
    a, b = r["rose"].lstrip("#"), PALETTES[v]["border2"]
    off = r["overlay"].lstrip("#")
    return f"""-- Wired {PALETTES[v]['title']}: рамка — градиент акцента под 45°, неактивная — overlay
-- (omarchy-themes/rices/wired/build.py). Толщину, скругление и анимации задаёт стиль Customizer «Wired».
hl.config({{
	general = {{ col = {{ active_border = {{ colors = {{ "rgba({a}ff)", "rgba({b}ff)" }}, angle = 45 }},
		inactive_border = "rgba({off}cc)" }} }},
	group = {{ col = {{ border_active = "rgba({a}ff)", border_inactive = "rgba({off}cc)" }} }},
	decoration = {{ blur = {{ vibrancy = 0.16 }}, shadow = {{ color = "rgba({r['base'].lstrip('#')}99)" }} }},
}})
"""


FASTFETCH = """{
  "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
  "logo": { "type": "kitty-direct", "source": "~/.local/state/omarchy/current/theme/wired/face.png",
            "width": 24, "height": 9, "padding": { "top": 1, "left": 1, "right": 3 } },
  "display": { "separator": "  ", "color": { "keys": "magenta", "title": "red" } },
  "modules": [
    { "type": "os", "key": "os" }, { "type": "kernel", "key": "kernel" }, { "type": "wm", "key": "wm" },
    { "type": "shell", "key": "shell" }, { "type": "theme", "key": "theme" }, { "type": "cpu", "key": "cpu" },
    { "type": "gpu", "key": "gpu" }, { "type": "memory", "key": "memory" }, { "type": "disk", "key": "disk",
    "folders": "/" }, { "type": "uptime", "key": "uptime" }, { "type": "packages", "key": "packages" }
  ]
}
"""


# nvim — официальная схема каждой палитры (как стоковые темы Omarchy): подсветку задумали её авторы, а не роли Wired
NVIM = {
    "rose-pine": ('{ "rose-pine/neovim", name = "rose-pine", priority = 1000, opts = { variant = "main" } }', "rose-pine-main"),
    "catppuccin-mocha": ('{ "catppuccin/nvim", name = "catppuccin", priority = 1000 }', "catppuccin-mocha"),
    "dracula": ('{ "Mofiqul/dracula.nvim", priority = 1000 }', "dracula"),
    "everforest": ('{ "neanias/everforest-nvim", main = "everforest", priority = 1000, opts = { background = "medium" } }',
                   "everforest"),
    "nord": ('{ "gbprod/nord.nvim", priority = 1000 }', "nord"),
    "tokyo-night": ('{ "folke/tokyonight.nvim", priority = 1000 }', "tokyonight-night"),
    # смесь Tokyo Night и Dracula: у tokyonight-moon тот же фиолетовый #c099ff и розовый, что в палитре
    "tokyo-dracula": ('{ "folke/tokyonight.nvim", priority = 1000 }', "tokyonight-moon"),
}


def neovim_lua(v):
    if v not in NVIM:   # своя палитра без официальной схемы (mono) — только сгенерированная
        return (f"-- Wired {PALETTES[v]['title']}: своя схема wired-{v} (omarchy-themes/rices/wired/build.py)\n"
                f"return {{\n\t{{\n\t\tdir = vim.fn.expand(\"~/.local/state/omarchy/current/theme/nvim\"),\n"
                f"\t\tname = \"wired-{v}\",\n\t\tlazy = false,\n\t\tpriority = 1000,\n\t}},\n"
                f"\t{{\n\t\t\"LazyVim/LazyVim\",\n\t\topts = {{ colorscheme = \"wired-{v}\" }},\n\t}},\n}}\n")
    """Обе схемы ставятся всегда (сравнивать через :colorscheme); по умолчанию грузится та, что в
    ~/.config/omarchy/wired-nvim: «gen» — своя wired-<палитра> из каталога темы, иначе официальная."""
    plugin, scheme = NVIM[v]
    return f"""-- Wired {PALETTES[v]['title']}: официальная схема ({scheme}) и своя wired-{v} (omarchy-themes/rices/wired/build.py).
-- Какая грузится — ~/.config/omarchy/wired-nvim: gen | official (omarchy-wired-nvim); сравнить — :colorscheme <имя>.
local f = io.open(vim.fn.expand("~/.config/omarchy/wired-nvim"), "r")
local mode = f and f:read("*l") or "official"
if f then f:close() end
return {{
	{plugin},
	{{
		dir = vim.fn.expand("~/.local/state/omarchy/current/theme/nvim"),
		name = "wired-{v}",
		lazy = false,
		priority = 1000,
	}},
	{{
		"LazyVim/LazyVim",
		opts = {{ colorscheme = mode == "gen" and "wired-{v}" or "{scheme}" }},
	}},
}}
"""


def make(v):
    p = palette(v)
    nb.PALETTES[v] = p
    nb.build(v)
    out = p["out"]
    f = os.path.join(out, "colors.toml")
    lines = open(f).read().split("\n")
    lines[0] = (f"# Wired {PALETTES[v]['title']} — omarchy-themes/rices/wired (по мотивам erdajt/hyprdots, "
                f"код и арт свои; палитра {PALETTES[v]['title']}, MIT).")
    open(f, "w").write("\n".join(lines))
    open(os.path.join(out, "hyprland.lua"), "w").write(hypr_lua(v))
    open(os.path.join(out, "neovim.lua"), "w").write(neovim_lua(v))
    r = roles(v)
    with open(os.path.join(out, "apps", "tmux.conf"), "a") as f:
        f.write("\n# Wired: вкладки — текущая светлая и жирная, соседние серые (tui/tmux/tmux.conf: @om_win_cur / @om_win_fg)\n"
                f'set -g @om_win_cur "{r["text_bright"]}"\nset -g @om_win_fg "{r["muted"]}"\n')
    open(os.path.join(out, "apps", "fastfetch.jsonc"), "w").write(FASTFETCH)
    face = os.path.join(HERE, "art", "out", v, "face.png")  # лицо для fastfetch (cells.py); копия — current/theme копируется
    if os.path.isfile(face):
        os.makedirs(os.path.join(out, "wired"), exist_ok=True)
        shutil.copyfile(face, os.path.join(out, "wired", "face.png"))
    with open(os.path.join(out, "wired.json"), "w") as f:
        json.dump({"palette": v, "roles": roles(v), "order": ROLES, "terminal": "#" + PALETTES[v]["term"]}, f, indent=2)
        f.write("\n")
    # терминал — фон его порта палитры (у Rosé Pine это surface), шрифт CaskaydiaCove полужирный курсив
    term = "#" + PALETTES[v]["term"]
    with open(os.path.join(out, "ghostty.conf"), "a") as f:
        f.write(f"\n# Wired: фон терминала — порт палитры; курсор-блок без мигания\nbackground = {term}\n"
                "cursor-style = block\ncursor-style-blink = false\n")
    with open(os.path.join(out, "kitty.conf"), "a") as f:
        f.write(f"\n# Wired: фон терминала — порт палитры; курсор-блок без мигания\nbackground {term}\n"
                "cursor_shape block\ncursor_blink_interval 0\n")


if __name__ == "__main__":
    for v in [a for a in sys.argv[1:] if not a.startswith("--")] or list(PALETTES):
        make(v)
