#!/usr/bin/env python3
"""Тема mono-dark — по мотивам рабочего стола agridyne/dotfiles-dt («My Desktop Rice», KDE Plasma на CachyOS).

У оригинала нет ни лицензии, ни своего кода — только список чужих KDE-плагинов и их настройки, поэтому отсюда ничего
не скопировано: цвета взяты из схемы Monochrome KDE (pwyde/monochrome-kde, GPL-3.0), на которой он основан, —
фон 30,30,32, текст 190,190,192 (яркий 220,220,222), выделение 114,114,116, рамки-декорации 80,80,82 / 110,110,112.
Цветов нет совсем: синтаксис, 16 цветов терминала, статусы — ступени серого; акцент — белый (его Kurve и HUD рисуют
цветом highlight, то есть белым). Окна — как Breeze у него: без скругления, тонкая серая рамка.

Обои — его видео с desktophut.com: Synthwave Dreamwave Girl (девушка в VR-шлеме — на его скриншоте она чёрно-белая,
хотя оригинал синий) и Digital Gaze (янтарный глаз). В git их нет (чужой арт): build.py скачивает их, обесцвечивает и
ужимает до 2880 px (h264 — легче для owe, чем 4K AV1) в backgrounds/0-original.mp4 и 0r-gaze.mp4, их играет owe;
плюс стоп-кадр 0r-still.jpg — для экрана блокировки и пикера. MONO_NO_VIDEO=1 — не качать.

  python3 build.py              тема
"""
import glob
import json
import os
import re
import subprocess
import sys
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "nothing"))
sys.path.insert(0, os.path.join(HERE, ".."))
import build as nb  # noqa: E402
from palettes import contrast  # noqa: E402

DARK = {
    "title": "Mono", "mode": "dark",
    "bg": "#1e1e20", "panel": "#262628", "raised": "#323234", "fg": "#bebec0", "dim": "#8a8a8c",
    "accent": "#dcdcde", "border_on": "#6e6e70", "border_off": "#323234", "select": "#727274",
    # ступени серого: обычные — от тёмного к светлому, яркие — на шаг светлее (как Color*Intense у Monochrome)
    "ansi16": ["#323234", "#9a9a9c", "#b4b4b6", "#dcdcde", "#7e7e80", "#a6a6a8", "#c8c8ca", "#bebec0",
               "#6e6e70", "#b0b0b2", "#cacacc", "#f0f0f2", "#949496", "#bcbcbe", "#dcdcde", "#ffffff"],
}
VARIANTS = {"dark": DARK}
T = DARK

# его видео-обои (README: WALLPAPERS); Referer — desktophut иначе может не отдать файл
VIDEOS = [
    ("0-original", "https://media.desktophut.com/files/JnTDdp1g89wIMRy_Synthwave%20Dreamwave%20Girl.mp4",
     "https://www.desktophut.com/synthwave-dreamwave-girl"),
    ("0r-gaze", "https://media.desktophut.com/files/bB8IrWshPO-Sequence04Htty2Prob4.mp4",
     "https://www.desktophut.com/digital-gaze-8642"),
]


def readable(c, bg, need):
    for _ in range(40):
        if contrast(c, bg) >= need:
            break
        c = nb.mix(c, "#ffffff", 0.06)
    return c


def palette(v):
    t = VARIANTS[v]
    bg, fg = t["bg"], t["fg"]
    g = lambda k: nb.mix(bg, "#ffffff", k)  # noqa: E731 — ступень серого над фоном
    p = {
        "mode": "dark", "title": t["title"], "name": f"mono-{v}", "out": os.path.join(HERE, v),
        "bg": bg, "panel": t["panel"], "raised": t["raised"], "line": nb.mix(bg, fg, 0.18),
        "fg": fg, "dim": readable(t["dim"], bg, 4.5), "comment": readable(nb.mix(t["dim"], bg, 0.35), bg, 3),
        "accent": t["accent"], "on_accent": bg, "selection": nb.mix(bg, t["select"], 0.55),
        "diff_add": g(0.10), "diff_del": g(0.05), "diff_change": g(0.07), "min_de": 0,
        "ansi16": list(t["ansi16"]),
    }
    # синтаксис — светлота вместо цвета: ключевые слова и спецсимволы — самые яркие, строки — средние
    syn = {"keyword": "#f0f0f2", "string": "#a6a6a8", "number": "#dcdcde", "type": "#c8c8ca", "function": "#ffffff",
           "property": "#9a9a9c", "special": "#f0f0f2", "constant": "#dcdcde"}
    for role, c in syn.items():
        p[role] = readable(c, bg, 4.5)
    p.update(ansi_yellow=p["number"], error="#ffffff", warn="#dcdcde", info="#b4b4b6", hint=p["dim"], ok="#c8c8ca")
    p["wallpapers"] = lambda pp, d: walls(d)
    return p


def fetch_video(url, dst):
    """Скачать видео кусками во временный .part и переименовать — оборванная загрузка не оставит битый файл."""
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0", "Referer": "https://www.desktophut.com/"})
    part = dst + ".part"
    try:
        with urllib.request.urlopen(req, timeout=60) as r, open(part, "wb") as f:
            while chunk := r.read(1 << 20):
                f.write(chunk)
        os.replace(part, dst)
        return True
    except Exception as e:  # noqa: BLE001
        if os.path.exists(part):
            os.unlink(part)
        print(f"  mono: {url} не скачан ({e})", file=sys.stderr)
        return False


def walls(out_dir):
    """Его видео в ч/б (0-original.mp4, 0r-gaze.mp4) + стоп-кадр VR-девушки; дальше своя заставка 1-mono.png."""
    os.makedirs(out_dir, exist_ok=True)
    if os.environ.get("MONO_NO_VIDEO") != "1":
        for stem, url, page in VIDEOS:
            dst = os.path.join(out_dir, stem + ".mp4")
            if os.path.isfile(dst) and not os.path.islink(dst):
                continue
            raw = os.path.join(out_dir, f".{stem}.download.mp4")
            if not (os.path.isfile(raw) or fetch_video(url, raw)):
                print(f"  положите видео со страницы {page} в {raw} и запустите build.py ещё раз", file=sys.stderr)
                continue
            # обесцветить (как на его скриншоте), 2880 px, h264 без звука; готовый файл — только после успеха
            tmp = os.path.join(out_dir, f".{stem}.grey.mp4")
            ok = subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", raw, "-an", "-vf",
                                 "hue=s=0,scale=2880:-2", "-c:v", "libx264", "-preset", "slow", "-crf", "20",
                                 "-pix_fmt", "yuv420p", "-movflags", "+faststart", tmp]).returncode == 0
            if ok:
                os.replace(tmp, dst)
                os.unlink(raw)
            else:
                print(f"  mono: ffmpeg не перекодировал {raw}", file=sys.stderr)
    src, still = os.path.join(out_dir, "0-original.mp4"), os.path.join(out_dir, "0r-still.jpg")
    if os.path.isfile(src) and not os.path.isfile(still):
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-ss", "4", "-i", src, "-frames:v", "1", "-q:v", "2",
                        still], check=False)
    gaze, gstill = os.path.join(out_dir, "0r-gaze.mp4"), os.path.join(out_dir, "0r-gaze-still.jpg")
    if os.path.isfile(gaze) and not os.path.isfile(gstill):  # глаз — фон его экрана блокировки
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-ss", "3", "-i", gaze, "-frames:v", "1", "-q:v", "2",
                        gstill], check=False)
    plain(os.path.join(out_dir, "1-mono.png"))


def plain(dst):
    """Своя заставка без чужого арта: графит с виньеткой и тонкими строками развёртки, как экран HUD."""
    from PIL import Image, ImageDraw, ImageFilter
    W, H = 2880, 1800
    bg = nb.hex2rgb(T["bg"])
    im = Image.new("RGB", (W, H), bg)
    glow = Image.new("L", (W, H), 0)
    ImageDraw.Draw(glow).ellipse([W * 0.15, H * 0.05, W * 0.85, H * 0.95], fill=36)
    glow = glow.filter(ImageFilter.GaussianBlur(320))
    im = Image.composite(Image.new("RGB", (W, H), (70, 70, 72)), im, glow)
    d = ImageDraw.Draw(im)
    for y in range(0, H, 6):
        d.line([(0, y), (W, y)], fill=tuple(max(0, c - 6) for c in bg), width=1)
    im.save(dst, optimize=True)


STYLUS_ROLES = {"crust": "#060607", "mantle": "#09090a", "base": "#0d0d0e",
                "surface0": "#161618", "surface1": "#1f1f21", "surface2": "#29292b"}


def hypr_lua():
    """Окна как Breeze у него: тонкая серая рамка, неактивные — почти фон."""
    on, off = T["border_on"].lstrip("#"), T["border_off"].lstrip("#")
    return f"""-- Mono: окна как KWin у него — без рамки (рамку убирает стиль Customizer, borderSize 0; цвета — на случай, если
-- её включат), а размытие под полупрозрачными окнами притемнено, чтобы светлые обои их не высветляли
-- (omarchy-themes/rices/mono/build.py).
hl.config({{
	general = {{ col = {{ active_border = "rgba({on}ff)", inactive_border = "rgba({off}aa)" }} }},
	group = {{ col = {{ border_active = "rgba({on}ff)", border_inactive = "rgba({off}aa)" }} }},
	decoration = {{ blur = {{ brightness = 0.55, contrast = 0.95 }} }},
}})

-- терминалы — как его cool-retro-term на видео: прозрачность только у фона (kitty background_opacity 0.8), окно целиком
-- не гасится (стоковые 0.985/0.96 Omarchy перемножались с прозрачностью Customizer), обои под ним не размыты
hl.window_rule({{
	match = {{ tag = "terminal" }},
	opacity = "1.0 override 1.0 override",
	no_blur = true,
}})
"""


FASTFETCH = """{
  "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
  "logo": { "type": "builtin", "source": "arch", "color": { "1": "white", "2": "white" },
            "padding": { "top": 1, "left": 2, "right": 6 } },
  "display": { "separator": ": ", "color": { "keys": "white", "title": "white" } },
  "modules": [
    "title", "separator", "os", "host", "kernel", "uptime", "packages", "shell", "display", "de", "wm", "wmtheme",
    "theme", "icons", "font", "cursor", "terminal", "cpu", "gpu", "memory", "swap", "disk", "localip", "locale",
    "break", { "type": "colors", "symbol": "block" }
  ]
}
"""


def make(v, out=None, name=None):
    """Собрать тему варианта v в out (по умолчанию — каталог варианта в репо)."""
    global T
    T = VARIANTS[v]
    p = palette(v)
    if out:
        p["out"], p["name"] = out, name
        p.pop("wallpapers", None)  # у dynamic-* фоны — пул обоев райса (omarchy-rice-dynamic)
    nb.PALETTES[v] = p
    nb.build(v)
    out = p["out"]
    f = os.path.join(out, "colors.toml")
    lines = open(f).read().split("\n")
    lines[0] = f"# {T['title']} — omarchy-themes/rices/mono (по мотивам agridyne/dotfiles-dt; палитра Monochrome KDE, GPL-3.0)."
    open(f, "w").write("\n".join(lines))
    open(os.path.join(out, "hyprland.lua"), "w").write(hypr_lua())
    open(os.path.join(out, "apps", "fastfetch.jsonc"), "w").write(FASTFETCH)
    # Stylus: фоны сайтов почти чёрные — как страницы его Zen (обои × 0.20), а не серые панели #1e1e20 (omarchy-stylus)
    with open(os.path.join(out, "stylus.json"), "w") as f:
        json.dump({"roles": STYLUS_ROLES}, f, indent=2)
        f.write("\n")
    # терминал как его cool-retro-term: прозрачный фон; CRT-шейдер подключает omarchy-mono-crt (~/.config/{kitty,ghostty}/shader.conf)
    with open(os.path.join(out, "kitty.conf"), "a") as f:
        # как его cool-retro-term на видео (замер по кадрам: терминал ≈ 0.19 × обои + 22): тёмный фон 0.8 поверх
        # НЕразмытых обоев (размытие у него только у Zen), отступ текста ~1.6% ширины экрана
        f.write("\n# Mono: как его cool-retro-term на видео; CRT-шейдер — omarchy-mono-crt (rices/mono/crt.py)\n"
                "background_opacity 0.8\nbackground_blur 0\nwindow_padding_width 16\n")
    transparent_nvim(out)
    # ghostty — то же; CRT-шейдер — ~/.config/ghostty/shader.conf
    with open(os.path.join(out, "ghostty.conf"), "a") as f:
        f.write("\n# Mono: как его cool-retro-term на видео; CRT-шейдер — omarchy-mono-crt (rices/mono/crt.py)\n"
                "background-opacity = 0.8\nwindow-padding-x = 16\nwindow-padding-y = 16\n")


# терминал nvim в сплите (snacks: Normal → SnacksNormal → NormalFloat с плотным фоном панели) — фоном редактора, то есть
# прозрачным; плавающие окна сохраняют подложку. Правило снимается, когда включают другую colorscheme
NVIM_TERM = """
local mono_term = vim.api.nvim_create_augroup("MonoTransparentTerm", { clear = true })
local function mono_term_win()
	local win = vim.api.nvim_get_current_win()
	if vim.bo.buftype ~= "terminal" or vim.api.nvim_win_get_config(win).relative ~= "" then return end
	local wh = vim.wo[win].winhighlight:gsub("Normal:SnacksNormal", "Normal:Normal"):gsub("NormalNC:SnacksNormalNC", "NormalNC:NormalNC")
	vim.wo[win].winhighlight = wh
end
vim.api.nvim_create_autocmd({ "TermOpen", "BufWinEnter", "WinEnter" }, {
	group = mono_term,
	callback = function() vim.schedule(mono_term_win) end,
})
vim.api.nvim_create_autocmd("ColorScheme", {
	group = mono_term,
	callback = function()
		if vim.g.colors_name ~= "mono-dark" then vim.api.nvim_del_augroup_by_name("MonoTransparentTerm") end
	end,
})
"""


def transparent_nvim(out):
    """nvim без своего фона: группы с фоном Normal рисуются фоном терминала по умолчанию. kitty гасит и ячейки, явно
    залитые цветом фона темы, а ghostty — только фон по умолчанию (background-opacity-cells гасит все заливки и
    накладывает их прозрачность на прозрачность окна — выходит темнее), поэтому без этого nvim в ghostty непрозрачный."""
    for f in glob.glob(os.path.join(out, "nvim", "colors", "*.lua")):
        src = open(f).read()
        m = re.search(r'set\(0, "Normal", \{[^}]*bg = "(#[0-9a-fA-F]{6})"', src)
        if not m:
            continue
        bg = re.escape(m.group(1))
        src = re.sub(rf', bg = "{bg}"', "", src)
        src = re.sub(rf'bg = "{bg}", ', "", src)
        src = re.sub(rf'\{{ bg = "{bg}" \}}', "{}", src)
        open(f, "w").write(src.rstrip("\n") + "\n" + NVIM_TERM)


# omarchy-rice-dynamic
DYNAMIC_BASE = "dark"
DYNAMIC_MODE = "dark"


def base_modes():
    return {v: t["mode"] for v, t in VARIANTS.items() if v != "dynamic"}


def _grey(c):
    """Цвет → серый той же светлоты (Rec. 709)."""
    r, g, b = nb.hex2rgb(c)
    y = round(0.2126 * r + 0.7152 * g + 0.0722 * b)
    return nb.rgb2hex(y, y, y)


def dynamic(s, out, name, base=DYNAMIC_BASE, scheme="tonal-spot", flip=False):
    """Тема из обоев: Mono цветов не держит — с обоев берётся только светлота фона, панелей и акцента (всё в серое);
    режим всегда тёмный, 16 цветов терминала — ступени серого основы."""
    t = dict(VARIANTS[base])
    if scheme != "accent":
        bg = _grey(s["bg"])
        if contrast(bg, "#000000") > 1.6:  # слишком светлый фон тёмной темы — к основе
            bg = t["bg"]
        t.update(bg=bg, panel=nb.mix(bg, "#ffffff", 0.04), raised=nb.mix(bg, "#ffffff", 0.09),
                 border_off=nb.mix(bg, "#ffffff", 0.09))
    acc = _grey(s["accent"])
    t["accent"] = acc if contrast(acc, t["bg"]) >= 7 else t["accent"]
    t["title"] = "Mono Dynamic"
    VARIANTS["dynamic"] = t
    make("dynamic", out, name)


if __name__ == "__main__":
    for v in [a for a in sys.argv[1:] if not a.startswith("--")] or list(VARIANTS):
        make(v)
