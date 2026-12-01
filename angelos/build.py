#!/usr/bin/env python3
"""Темы angelos-* — порт angelOS (MixaDoDs/AngelOS-Dotfiles, MIT). Цвета не придуманы: берутся из его же кода,
перенесённого в shell/ (vendor.py) — config/Theme.qml (легаси-палитра ночи, «бумага» дня, акценты overdose) и
story/circles.json (девять кругов Ада); терминал в аду — по его services/ThemeExport.qml (цвета «в пепел»).

Темы:
  angel      — день: его zine-бумага и акценты overdose (светлая)
  overdose   — ночь: его тёмная палитра (тема по умолчанию, как у автора)
  hell-<круг> — limbo lust gluttony greed wrath heresy violence fraud treachery: палитра круга
Пары маскотов (kitsune, witch, android, mermaid) добавляет pairs.py — тот же make().

Поверх тем приложений (../nothing/build.py) пишет:
  angelos.json            — токены для оболочки: его палитра целиком, маскот, реалм, круг
  apps/fastfetch.jsonc     — его scripts/fastfetch_style.py (стиль «stream», эмблема-сердце; в аду — сигил круга)
  backgrounds/             — его обои релизов 01–04 (день/ночь), для кругов — картины Hell pack (его hell-wallpaper.py)

  python3 build.py              все
  python3 build.py overdose     выбранные
"""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
SHELL = os.path.join(HERE, "shell")
sys.path.insert(0, os.path.join(HERE, "..", "nothing"))
sys.path.insert(0, os.path.join(HERE, ".."))
import build as nb  # noqa: E402
import originals  # noqa: E402
from palettes import contrast, delta_e  # noqa: E402

REPO = "MixaDoDs/AngelOS-Dotfiles"
CLONE = os.path.expanduser("~/src/rice-refs/angelos")
CIRCLES = ["limbo", "lust", "gluttony", "greed", "wrath", "heresy", "violence", "fraud", "treachery"]


# ── его палитры из перенесённого кода ──────────────────────────────────────

def _theme_src():
    return open(os.path.join(SHELL, "config", "Theme.qml"), encoding="utf-8").read()


def _obj(text):
    """Плоский JS-объект {key: "#hex", …, ansi: [...]} → dict."""
    out = {k: v for k, v in re.findall(r'(\w+):\s*"(#[0-9a-fA-F]{6})"', text)}
    m = re.search(r'ansi:\s*\[([^\]]*)\]', text)
    if m:
        out["ansi"] = re.findall(r'"(#[0-9a-fA-F]{6})"', m.group(1))
    return out


def his_palettes():
    src = _theme_src()
    a = src.index("function legacyFor(isDark)")
    block = src[a:src.index("function paletteFor", a)]
    dark_txt, light_txt = block.split("Object.assign({}, zinePaper,", 1)
    dark = _obj(dark_txt)
    zp = src.index("readonly property var zinePaper:")
    paper = _obj(src[zp:src.index("})", zp)])
    light = dict(paper, **_obj(light_txt))
    od = src.index("overdose: {")
    od_txt = src[od:src.index("cyberangel:", od)]
    l_txt, d_txt = od_txt.split("dark:", 1)
    dark.update(_obj(d_txt))
    light.update(_obj(l_txt))
    return {"light": light, "dark": dark}


def circles():
    c = json.load(open(os.path.join(SHELL, "story", "circles.json"), encoding="utf-8"))
    base = c["base"]
    out = {}
    for k in CIRCLES:
        e = c[k]
        pal = dict(base["palette"], **e.get("palette", {}))
        out[k] = {"n": e["n"], "name": e["name"], "where": e.get("where", {}), "palette": pal,
                  "bar": dict(base.get("bar", {}), **e.get("bar", {})),
                  "labels": e.get("labels", base.get("labels")),
                  "pictures": (e.get("backdrop", {}) or {}).get("pictures") or [f"hell-{k}"]}
    return out


# ── варианты ────────────────────────────────────────────────────────────────

# обои его релизов: (имя, путь в репо). Первое — обои темы по умолчанию.
WALLS_NIGHT = [("uriel-free-night", "Pictures/AngelOS/04-uriel/uriel-free-night.png"),
               ("ofanim-night", "Pictures/AngelOS/01-angel/ofanim-night.png"),
               ("ozero-night", "Pictures/AngelOS/01-angel/ozero-night.png"),
               ("provoda-night", "Pictures/AngelOS/01-angel/provoda-night.png"),
               ("perya-night", "Pictures/AngelOS/01-angel/perya-night.png"),
               ("life-night", "Pictures/AngelOS/02-archangel/life-night.png"),
               ("numb-night", "Pictures/AngelOS/02-archangel/numb-night.png"),
               ("dead-night", "Pictures/AngelOS/02-archangel/dead-night.png"),
               ("principality-night", "Pictures/AngelOS/03-principality/wall-1-night.png"),
               ("uriel-forest-night", "Pictures/AngelOS/04-uriel/uriel-forest-night.png")]
WALLS_DAY = [("ofanim", "Pictures/AngelOS/01-angel/ofanim.png"),
             ("uriel-free", "Pictures/AngelOS/04-uriel/uriel-free.png"),
             ("ozero", "Pictures/AngelOS/01-angel/ozero.png"),
             ("provoda", "Pictures/AngelOS/01-angel/provoda.png"),
             ("life", "Pictures/AngelOS/02-archangel/life.png"),
             ("numb", "Pictures/AngelOS/02-archangel/numb.png"),
             ("dead", "Pictures/AngelOS/02-archangel/dead.png"),
             ("principality", "Pictures/AngelOS/03-principality/wall-1.png"),
             ("uriel-forest", "Pictures/AngelOS/04-uriel/uriel-forest.png"),
             ("uriel-space", "Pictures/AngelOS/04-uriel/uriel-space.png")]


def variants():
    his = his_palettes()
    v = {
        "angel": {"title": "AngelOS Angel", "mode": "light", "realm": "heaven", "mascot": "angel",
                  "pal": his["light"], "walls": WALLS_DAY},
        "overdose": {"title": "AngelOS Overdose", "mode": "dark", "realm": "heaven", "mascot": "angel",
                     "pal": his["dark"], "walls": WALLS_NIGHT},
    }
    for k, c in circles().items():
        p = c["palette"]
        v["hell-" + k] = {"title": "AngelOS Hell · " + c["name"]["en"], "mode": "dark", "realm": "hell",
                          "mascot": "angel", "circle": k, "circleInfo": c, "pal": hell_pal(p)}
    return v


def _mix(a, b, t):
    return nb.mix(a, b, t)


def hell_pal(p):
    """Круг → роли его общей палитры (как Theme.hell* у автора) + ANSI «в пепел» (ThemeExport.terminalPalette)."""
    ash = lambda c, k: _mix(c, p["textDim"], k)  # noqa: E731
    return {
        "desk": p["body"], "face": p["face"], "faceAlt": p["faceAlt"], "sunken": p["sunken"], "text": p["text"],
        "textDim": p["textDim"], "hi": p["hi"], "lo": p["lo"], "edge": p["edge"], "accent": p["accent"],
        "accent2": p["flame"], "accent3": p["gold"], "accent4": p["ember"], "danger": p["blood"], "ok": ash("#6f8f3a", 0.35),
        "title1": p["accent"], "title2": p["blood"], "shadow": "#000000", "rim": p["rim"], "plate": p["plate"],
        "blood": p["blood"], "ember": p["ember"], "flame": p["flame"], "gold": p["gold"],
        "ansi": [p["sunken"], ash("#c0392b", 0.3), ash("#6f8f3a", 0.35), ash("#c9963a", 0.3), ash("#4a6aa8", 0.35),
                 ash("#8e3a6e", 0.35), ash("#3f8f88", 0.35), p["textDim"], p["rim"], ash("#e0533f", 0.25),
                 ash("#93b552", 0.3), ash("#e2b45a", 0.25), ash("#7390d6", 0.3), ash("#b8568f", 0.3),
                 ash("#64b8ae", 0.3), p["text"]],
    }


# ── свои пары маскотов (pairs/pairs.py; спрайты — pairs/sprites.py) ─────────

sys.path.insert(0, os.path.join(HERE, "pairs"))
sys.path.insert(0, os.path.join(HERE, "..", "pixel"))
from pairs import PAIRS  # noqa: E402
from lines import LINES  # noqa: E402


def pair_pal(r, mode):
    """Роли его палитры (Theme.qml) из базовых цветов пары; ANSI — как его тёмная/светлая таблица по оттенкам ролей."""
    dark = mode == "dark"
    h = dict(r)
    h["sunken"] = _mix(r["desk"], "#000000", 0.25) if dark else _mix(r["face"], "#ffffff", 0.6)
    h["hi"] = _mix(r["faceAlt"], r["text"], 0.18) if dark else _mix(r["face"], "#ffffff", 0.7)
    h["lo"] = _mix(r["desk"], "#000000", 0.45) if dark else _mix(r["faceAlt"], r["text"], 0.18)
    h["edge"] = _mix(r["desk"], "#000000", 0.65) if dark else r["text"]
    h["shadow"] = "#000000" if dark else r["text"]
    h["title1"], h["title2"] = r["accent"], r["accent2"]
    h["selectText"] = r["desk"] if dark else "#ffffff"
    up = (lambda c: _mix(c, "#ffffff", 0.25)) if dark else (lambda c: _mix(c, "#000000", 0.15))
    base = [_mix(r["faceAlt"], r["text"], 0.08) if dark else r["text"], r["danger"], r["ok"], r["accent3"],
            r["accent4"], r["accent"], _mix(r["accent4"], r["ok"], 0.5), r["text"] if dark else r["textDim"]]
    h["ansi"] = base + [r["textDim"]] + [up(c) for c in base[1:7]] + ["#ffffff" if dark else r["textDim"]]
    return h


def pair_hell(r, circle):
    """Слой поверх его HellLook (формат story/circles.json): палитра ада, камень бара, подписи, имя."""
    pal = {"body": r["desk"], "plate": _mix(r["desk"], r["face"], 0.5), "face": r["face"], "faceAlt": r["faceAlt"],
           "sunken": _mix(r["desk"], "#000000", 0.3), "edge": _mix(r["desk"], "#000000", 0.6),
           "hi": _mix(r["faceAlt"], r["text"], 0.15), "lo": _mix(r["desk"], "#000000", 0.4),
           "rim": _mix(r["faceAlt"], r["accent"], 0.35), "text": r["text"], "textDim": r["textDim"],
           "accent": r["accent"], "blood": r["danger"], "ember": r["accent"], "flame": r["accent2"], "gold": r["accent3"]}
    return {"n": 1, "name": circle["name"], "where": circle["where"], "palette": pal, "bar": circle["bar"],
            "labels": circle["labels"]}


def dark_as_own(ln):
    """Реплики тёмной стороны пары в «ангельских» пулах его кода: у пар нет ада, персонаж темы — один."""
    d = ln.get("demon", {})
    one = lambda k: (d.get(k) or [None])[0] if isinstance(d.get(k), list) and d.get(k) and isinstance(d.get(k)[0], list) else d.get(k)  # noqa: E731
    angel = {k: v for k, v in {
        "who": one("who"), "hello": one("hello"), "grab": d.get("grab"), "phew": d.get("drop"),
        "summoned": d.get("hello"), "how": one("how"), "love": one("love"), "thanks": one("thanks"),
        "back": d.get("intro"), "backClean": d.get("intro"),
    }.items() if v}
    return {"angel": angel, "angelChatter": ln.get("demonChatter", [])}


def pair_variants():
    """Пары — без рая и ада (только у его ангела): у каждой две темы, день и ночь, персонаж своей темы; «Светлая /
    Тёмная тема» в его «Пуске» переключает их (omarchy-angelos daynight)."""
    v = {}
    for key, pr in PAIRS.items():
        lt, dk = pr["light"], pr["dark"]
        ln = LINES.get(key, {})
        both = {"lightTheme": "angelos-" + lt["id"], "darkTheme": "angelos-" + dk["id"], "noHell": True,
                "darkRig": "", "hellLook": None}
        v[lt["id"]] = {"title": lt["title"], "mode": lt["mode"], "realm": "heaven", "mascot": lt["id"], "pair": key,
                       "pairLook": dict(both, lightRig=lt["id"], lines={"angel": ln.get("angel", {}), "angelChatter": ln.get("angelChatter", [])}),
                       "pal": pair_pal(lt["role"], lt["mode"]), "localWalls": lt["walls"]}
        v[dk["id"]] = {"title": dk["title"], "mode": dk["mode"], "realm": "heaven", "mascot": dk["id"], "pair": key,
                       "pairLook": dict(both, lightRig=dk["id"], lines=dark_as_own(ln)),
                       "pal": pair_pal(dk["role"], dk["mode"]), "localWalls": dk["walls"]}
    return v


VARIANTS = variants()
VARIANTS.update(pair_variants())


# ── палитра для генератора тем приложений ──────────────────────────────────

def readable(c, bg, need, light):
    for _ in range(40):
        if contrast(c, bg) >= need:
            return c
        c = nb.mix(c, "#000000" if light else "#ffffff", 0.06)
    return c


def palette(v):
    t = VARIANTS[v]
    h, light = t["pal"], t["mode"] == "light"
    bg = h["face"] if light else h["desk"]
    r = lambda c, need=4.5: readable(c, bg, need, light)  # noqa: E731
    a = h["ansi"]
    p = {
        "mode": t["mode"], "title": t["title"], "name": f"angelos-{v}", "out": os.path.join(HERE, v),
        "bg": bg, "panel": h["faceAlt"] if light else h["face"], "raised": h["faceAlt"],
        "line": nb.mix(bg, h["textDim"], 0.35), "fg": h["text"], "dim": r(h["textDim"]),
        "comment": r(nb.mix(h["textDim"], bg, 0.3), 3), "accent": r(h["accent"], 3),
        "on_accent": h.get("selectText", "#ffffff") if light else h["desk"],
        "selection": nb.mix(bg, h["accent"], 0.28), "error": r(h["danger"]), "info": r(h["accent2"]),
        "warn": r(h["accent3"]), "hint": r(h["textDim"]), "ok": r(h["ok"]),
        "diff_add": nb.mix(bg, h["ok"], 0.22), "diff_del": nb.mix(bg, h["danger"], 0.22),
        "diff_change": nb.mix(bg, h["accent2"], 0.2),
        # синтаксис: розовый акцент — ключевые слова, сирень — функции, золото — константы (его ANSI)
        "keyword": r(h["accent"]), "string": r(a[2]), "number": r(a[6]),
        "type": r(h["accent2"]), "function": r(h["accent4"] if delta_e(h["accent4"], h["accent"]) >= 8 else nb.mix(h["accent2"], h["text"], 0.5)), "property": r(nb.mix(h["text"], h["textDim"], 0.5)),
        "special": r(a[9]), "constant": r(h["accent3"]), "ansi_yellow": r(a[3]),
        "ansi16": list(a), "min_de": 0 if t["realm"] == "hell" or (t.get("pair") and t["mode"] == "dark") else 3 if t.get("pair") else 6,
    }
    if light:
        p["light_mode_file"] = True
    if "localWalls" in t:
        p["wallpapers"] = lambda pp, d, v=v: local_walls(v, d)
    elif "walls" in t:
        p["wallpapers"] = lambda pp, d, v=v: walls(v, d)
    elif t.get("realm") == "hell":
        p["wallpapers"] = lambda pp, d, v=v: hell_walls(v, d)
    return p


def walls(v, out_dir):
    items = [("0-original" if i == 0 else "0r-" + stem, rel, None) for i, (stem, rel) in enumerate(VARIANTS[v]["walls"])]
    originals.place(out_dir, REPO, "main", items, clone=CLONE)
    # его подсказки живым обоям (<имя>.scene.json: кольца в небе и т.п.) — рядом с копией под тем же именем
    for name, rel, _ in items:
        sc = os.path.join(CLONE, os.path.splitext(rel)[0] + ".scene.json")
        if os.path.isfile(sc):
            shutil.copyfile(sc, os.path.join(out_dir, name + ".scene.json"))


def local_walls(v, out_dir):
    """Обои пары: картинки из ~/Wallpapers, пикселизация и дизер Байера в 16 цветов темы (kit.quantize) — в духе его
    пиксельных обоев. Нет картинки — пропускаем (у другого пользователя своих обоев нет)."""
    import kit
    os.makedirs(out_dir, exist_ok=True)
    t = VARIANTS[v]
    pal = list(dict.fromkeys(t["pal"]["ansi"] + [t["pal"][k] for k in ("desk", "face", "faceAlt", "accent", "text")]))
    for i, (stem, rel) in enumerate(t["localWalls"]):
        src = os.path.join(kit.WALLS, rel)
        dst = os.path.join(out_dir, ("0-original" if i == 0 else "0r-" + stem) + ".png")
        if not os.path.isfile(src) or os.path.exists(dst):
            continue
        kit.quantize(src, dst, pal, pixel=4, dither=0.22)


def hell_walls(v, out_dir):
    """Картина круга из его Hell pack (Доре/Мартин/Босх, общественное достояние) — его же скриптом."""
    os.makedirs(out_dir, exist_ok=True)
    c = VARIANTS[v]["circleInfo"]
    dst = os.path.join(out_dir, "0-original.png")
    if os.path.exists(dst):
        return
    tmp = tempfile.mkdtemp(prefix="angelos-hell-")
    cache = os.path.expanduser("~/.cache/omarchy-angelos/hell-pack")
    cmd = [sys.executable, os.path.join(SHELL, "scripts", "hell-wallpaper.py"), tmp, "2880x1800", "--cache", cache,
           "--repo", "MixaDoDs/PixelStreetArt_Wallpapers", "--prefer"] + [x for x in c["pictures"] if "portrait" not in x]
    try:
        res = json.loads(subprocess.run(cmd, capture_output=True, text=True, timeout=300).stdout.strip().splitlines()[-1])
        src = (res.get("files") or {}).get("2880x1800")
        if src and os.path.exists(src):
            shutil.copyfile(src, dst)
    except Exception as e:  # noqa: BLE001
        print(f"  {v}: обои ада не получены ({e})", file=sys.stderr)


# ── файлы райса ─────────────────────────────────────────────────────────────

def tokens(v):
    t = VARIANTS[v]
    d = {"rice": "angelos", "variant": v, "title": t["title"], "mode": t["mode"], "realm": t["realm"],
         "mascot": t["mascot"], "circle": t.get("circle", ""), "font": "Pixeloid Sans", "body": "CozetteVector",
         "mono": "Pixeloid Mono", "hellFont": "Jacquard 12 Hell", "hellText": "Departure Mono",
         "palette": {k: x for k, x in t["pal"].items() if k != "ansi"}}
    if "circleInfo" in t:
        c = t["circleInfo"]
        d["circleInfo"] = {"n": c["n"], "name": c["name"], "where": c["where"], "bar": c["bar"], "labels": c["labels"]}
    if "pairLook" in t:
        d["pair"] = t["pair"]
        d["pairLook"] = t["pairLook"]
    return d


def hypr_lua(v):
    t = VARIANTS[v]
    h = t["pal"]
    a = h["accent"].lstrip("#")
    i = (h["edge"] if t["mode"] == "light" else h.get("faceAlt")).lstrip("#")
    return f"""-- {t['title']}: рамка активного окна — акцент angelOS, неактивного — {'контур бумаги' if t['mode'] == 'light' else 'его faceAlt'}
-- (omarchy-themes/rices/angelos/build.py). Толщину и углы задаёт стиль Customizer «angelos».
hl.config({{
	general = {{ col = {{ active_border = "rgb({a})", inactive_border = "rgb({i})" }} }},
	group = {{ col = {{ border_active = "rgb({a})", border_inactive = "rgb({i})" }} }},
}})
"""


def emblem_rows(name="heart", demon=False):
    """Logos.emblem() из его widgets/Logos.js — исполняем сам файл node'ом."""
    js = open(os.path.join(SHELL, "widgets", "Logos.js"), encoding="utf-8").read().replace(".pragma library", "")
    prog = js + f"\nprocess.stdout.write(JSON.stringify(emblem({json.dumps(name)}, {str(demon).lower()})));"
    try:
        return json.loads(subprocess.run(["node", "-e", prog], capture_output=True, text=True, timeout=30).stdout)
    except Exception:  # noqa: BLE001
        return []


def fastfetch(v, out):
    """Его fastfetch_style.py apply во временный XDG_CONFIG_HOME → apps/fastfetch.jsonc + apps/angelos-logo.txt."""
    t = VARIANTS[v]
    h = t["pal"]
    demon = t["realm"] == "hell"
    hx = lambda c: c  # noqa: E731
    dark = t["mode"] == "dark"
    pal = {"#": nb.mix(h["accent"], h["edge"], 0.55) if dark else h["edge"], "o": h["accent"],
           "x": h["accent2"], "y": nb.mix(h["accent3"], "#ffd84a", 0.6), "w": "#ffffff",
           "f": nb.mix(h["accent2"], "#ffffff", 0.55), "r": "#e0203a", "p": nb.mix(h["accent"], "#ffffff", 0.45)}
    colors = {"accent": h["accent"], "accent2": h["accent2"], "accent3": nb.mix(h["accent3"], "#ffd84a", 0.6),
              "dim": h["textDim"], "pink": nb.mix(h["accent"], "#ffffff", 0.35),
              "lilac": nb.mix(h["accent2"], "#ffffff", 0.35), "windowTitle": "AngelOS.exe", "lang": "ru"}
    # эмблема: у его ангела — сердце; у пар — его же эмблемы (Logos.js): котик, звезда, диск, таблетка
    emblem = {"kitsune": "kitty", "witch": "star", "android": "cd", "mermaid": "pill"}.get(t.get("pair", ""), "heart")
    tmp = tempfile.mkdtemp(prefix="angelos-ff-")
    os.makedirs(os.path.join(tmp, "fastfetch"))  # его скрипт пишет только в уже настроенный fastfetch
    env = dict(os.environ, XDG_CONFIG_HOME=tmp)
    cmd = [sys.executable, os.path.join(SHELL, "scripts", "fastfetch_style.py"), "apply", "--style", "stream",
           "--emblem-rows", json.dumps(emblem_rows(emblem, demon)), "--emblem-palette", json.dumps(pal),
           "--colors", json.dumps(colors), "--emblem", "" if demon else emblem, "--anim", "0"]
    if demon:  # как fastfetchHell() в его services/ThemeExport.qml
        c = t["circleInfo"]
        lab = lambda k: ((c["labels"] or {}).get(k) or {}).get("ru", "") if isinstance((c["labels"] or {}).get(k), dict) else ((c["labels"] or {}).get(k) or "")  # noqa: E731
        roman = ["", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX"][c["n"]]
        ink = nb.mix(h["accent"], h["edge"], 0.55)
        cmd += ["--hell", json.dumps({
            "style": "stream", "windowTitle": "AngelOS.exe", "lang": "ru", "anim": 0, "circle": t["circle"],
            "number": c["n"], "roman": roman, "name": c["name"]["ru"], "where": c["where"].get("ru", ""),
            "circleWord": "Круг", "labels": {k: lab(k) for k in ("cpu", "gpu", "ram", "vram")},
            "keys": h["accent"], "title": h["text"], "dim": h["textDim"],
            "logo": {"rows": emblem_rows(emblem, True),
                     "palette": {"#": ink, "o": h["accent"], "x": h["blood"], "y": h["flame"], "w": h["text"],
                                 "f": h["textDim"], "r": h["accent"], "p": nb.mix(h["accent"], h["text"], 0.45)}}}, ensure_ascii=False)]
    # те же аргументы — в angelos.json темы: дашборд оболочки зовёт `fastfetch_style.py preview` с ними
    tj = os.path.join(out, "angelos.json")
    try:
        tok = json.load(open(tj, encoding="utf-8"))
        tok["fastfetchArgs"] = cmd[3:]
        with open(tj, "w") as fh:
            json.dump(tok, fh, indent=1, ensure_ascii=False)
            fh.write("\n")
    except Exception:  # noqa: BLE001
        pass
    r = subprocess.run(cmd, capture_output=True, text=True, env=env, timeout=120)
    conf = os.path.join(tmp, "fastfetch", "config.jsonc")
    logo = os.path.join(tmp, "fastfetch", "angelos-logo.txt")
    if r.returncode != 0 or not os.path.exists(conf):
        print(f"  {v}: fastfetch_style.py не сработал: {r.stderr.strip()[-300:]}", file=sys.stderr)
        return
    text = open(conf, encoding="utf-8").read().replace(logo, "~/.local/state/omarchy/current/theme/apps/angelos-logo.txt")
    open(os.path.join(out, "apps", "fastfetch.jsonc"), "w", encoding="utf-8").write(text)
    if os.path.exists(logo):
        shutil.copyfile(logo, os.path.join(out, "apps", "angelos-logo.txt"))


def bar_texture(v, out):
    """angelos-bar.png (+ -dark): плитка подложки бара. В аду — камень круга его шейдером hell_texture (отрисован
    offscreen его же HellTexture.qml, tools/bar-texture), в раю — прозрачная (у него бар без текстуры)."""
    from PIL import Image
    dst = os.path.join(out, "angelos-bar.png")
    t = VARIANTS[v]
    made = False
    if t.get("realm") == "hell":
        spec = t["circleInfo"]["bar"]
        env = dict(os.environ, QT_QPA_PLATFORM="offscreen", QT_QUICK_BACKEND="rhi", QSG_RHI_BACKEND="opengl",
                   QT_SCALE_FACTOR="1", ANG_SHELL=SHELL, ANG_SPEC=json.dumps(spec), ANG_OUT=dst, ANG_W="512", ANG_H="40")
        env.pop("WAYLAND_DISPLAY", None)
        try:
            r = subprocess.run(["quickshell", "-n", "-p", os.path.join(HERE, "tools", "bar-texture")],
                               capture_output=True, text=True, env=env, timeout=60)
            made = "ANG-TEX-OK" in (r.stdout + r.stderr) and os.path.exists(dst)
        except Exception as e:  # noqa: BLE001
            print(f"  {v}: текстура бара не отрисована ({e})", file=sys.stderr)
    if not made:
        Image.new("RGBA", (8, 8), (0, 0, 0, 0)).save(dst)
    shutil.copyfile(dst, os.path.join(out, "angelos-bar-dark.png"))


def make(v, out=None, name=None):
    p = palette(v)
    if out:
        p["out"], p["name"] = out, name
        p.pop("wallpapers", None)
    nb.PALETTES[v] = p
    nb.build(v)
    out = p["out"]
    f = os.path.join(out, "colors.toml")
    lines = open(f).read().split("\n")
    lines[0] = f"# {p['title']} — omarchy-rices/angelos (порт angelOS by MixaDoDs, MIT; сборка: build.py поверх ../nothing/build.py)."
    open(f, "w").write("\n".join(lines))
    open(os.path.join(out, "hyprland.lua"), "w").write(hypr_lua(v))
    with open(os.path.join(out, "angelos.json"), "w") as fh:
        json.dump(tokens(v), fh, indent=1, ensure_ascii=False)
        fh.write("\n")
    fastfetch(v, out)
    bar_texture(v, out)


# omarchy-rice-dynamic: акцент обоев вместо розового, остальное — как у overdose.
DYNAMIC_BASE = "overdose"
DYNAMIC_MODE = "dark"


def base_modes():
    return {v: VARIANTS[v]["mode"] for v in VARIANTS if v != "dynamic"}


def dynamic(s, out, name, base=DYNAMIC_BASE, scheme="wallpaper", flip=False):
    t = json.loads(json.dumps({k: x for k, x in VARIANTS[base].items() if k != "walls"}))
    t["pal"]["accent"] = s["accent"]
    t["pal"]["title1"] = s["accent"]
    t["title"] = "AngelOS Dynamic"
    VARIANTS["dynamic"] = t
    make("dynamic", out, name)


if __name__ == "__main__":
    for v in [a for a in sys.argv[1:] if not a.startswith("--")] or list(VARIANTS):
        print("•", v)
        make(v)
