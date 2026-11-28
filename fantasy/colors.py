#!/usr/bin/python3
"""omarchy-fantasy-colors — свои 16 цветов райса Fantasy. Цвета сохраняются в ~/.config/omarchy/fantasy-custom.json,
тема собирается в ~/.config/omarchy/themes/fantasy-custom (настоящий каталог, руками не править): все приложения,
спрайты оболочки и ваши обои, сведённые к этим 16 цветам. Роли (фон — самый тёмный, текст — самый светлый, красный,
синий…) выбираются из цветов сами.

  omarchy-fantasy-colors                         текущие свои цвета (JSON)
  omarchy-fantasy-colors list                    все палитры райса для панели настроек (JSON)
  omarchy-fantasy-colors set C0 … C15 [--apply]  сохранить, собрать; --apply — сразу включить тему
  omarchy-fantasy-colors put N COLOR [--apply]   заменить один цвет (N — 0…15)
  omarchy-fantasy-colors from <вариант> [--apply]  взять цвета готовой палитры за основу
  omarchy-fantasy-colors apply                   собрать из сохранённых и включить
  omarchy-fantasy-colors walls [--pixel N] [--dither K] [--grid K] [--reset]
                                                 как сводить обои (~/.config/omarchy/fantasy-walls.json); пересобрать
                                                 обои текущей темы fantasy-* и показать их; --reset — по умолчанию
  omarchy-fantasy-colors walls-get               текущие настройки обоев (JSON)
"""
import importlib.util
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.realpath(__file__))
spec = importlib.util.spec_from_file_location("fx_build", os.path.join(HERE, "build.py"))
hb = importlib.util.module_from_spec(spec)
spec.loader.exec_module(hb)

CFG = hb.CUSTOM_CFG
OUT = os.path.expanduser("~/.config/omarchy/themes/fantasy-custom")
NAME = "fantasy-custom"


def die(msg):
    print(msg, file=sys.stderr)
    sys.exit(1)


def norm(c):
    c = c.strip().lower()
    if not c.startswith("#"):
        c = "#" + c
    if re.fullmatch(r"#[0-9a-f]{3}", c):
        c = "#" + "".join(ch * 2 for ch in c[1:])
    if not re.fullmatch(r"#[0-9a-f]{6}", c):
        die(f"не цвет: {c} (нужно #rrggbb)")
    return c


def load():
    try:
        d = json.load(open(CFG))
        if len(d.get("colors", [])) == 16:
            return d
    except (OSError, ValueError):
        pass
    return {"colors": hb.variant("sweetie16")["c"], "from": "sweetie16"}


def save(d):
    os.makedirs(os.path.dirname(CFG), exist_ok=True)
    with open(CFG, "w") as f:
        json.dump(d, f, indent=1)
        f.write("\n")


def custom_t(d):
    return {"name": "Свои цвета", "author": "", "c": list(d["colors"])}


def build(d):
    t = custom_t(d)
    if os.path.islink(OUT):
        die(f"{OUT} — ссылка, не трогаю")
    os.makedirs(OUT, exist_ok=True)
    hb.make("custom", OUT, NAME, t)


def reload_wallpaper():
    """Те же обои перерисованы (путь прежний) — плагин обоев показывает их заново мимо кэша; без плагина — bg set."""
    r = subprocess.run(["omarchy-shell", "background", "reload"], capture_output=True, text=True, check=False)
    if r.returncode != 0:
        cur = os.path.realpath(os.path.expanduser("~/.local/state/omarchy/current/background"))
        if os.path.isfile(cur):
            subprocess.run(["omarchy", "theme", "bg", "set", cur], check=False)


def apply():
    subprocess.run(["omarchy", "theme", "set", NAME], check=False)
    # тема та же (fantasy-custom) — путь обоев тот же, новые цвета иначе не видны до перезапуска оболочки
    reload_wallpaper()


def current_theme():
    try:
        return open(os.path.expanduser("~/.local/state/omarchy/current/theme.name")).read().strip()
    except OSError:
        return ""


def walls(args):
    """Сохранить настройки обоев и пересобрать обои текущей темы fantasy-*."""
    d = dict(hb.WALLS_DEFAULT) if "--reset" in args else hb.walls_cfg()
    args = [a for a in args if a != "--reset"]
    it = iter(args)
    for x in it:
        key = x.lstrip("-")
        if key in d:
            v = next(it, None)
            if v is None:
                die(f"{x}: нет значения")
            d[key] = int(v) if key == "pixel" else float(v)
    d["pixel"] = max(1, min(16, int(d["pixel"])))
    d["grid"] = max(0.0, min(0.6, float(d["grid"])))
    d["dither"] = max(0.0, min(0.8, float(d["dither"])))
    os.makedirs(os.path.dirname(hb.WALLS_CFG), exist_ok=True)
    with open(hb.WALLS_CFG, "w") as f:
        json.dump(d, f, indent=1)
        f.write("\n")
    name = current_theme()
    if not name.startswith("fantasy-"):
        print("настройки сохранены; текущая тема не Fantasy — обои пересоберутся при её сборке")
        return
    v = name[len("fantasy-"):]
    out = os.path.realpath(os.path.expanduser(f"~/.config/omarchy/themes/{name}"))
    if v == "custom":
        t = custom_t(load())
    elif v in hb.PALETTES:
        t = hb.variant(v)
    else:
        die(f"не знаю вариант {v}")
    src_bg = os.path.join(out, "backgrounds")
    hb.walls(v, t, src_bg)
    # Omarchy держит копию текущей темы (~/.local/state/omarchy/current/theme) — обои берутся оттуда: перенести туда
    # пересобранные файлы, иначе на столе останутся прежние
    state_bg = os.path.expanduser("~/.local/state/omarchy/current/theme/backgrounds")
    if os.path.isdir(state_bg) and os.path.realpath(state_bg) != os.path.realpath(src_bg):
        import shutil
        for fn in os.listdir(src_bg):
            p = os.path.join(src_bg, fn)
            if os.path.isfile(p):
                shutil.copyfile(p, os.path.join(state_bg, fn))
    # текущие обои из этой темы — показать перерисованные (путь тот же)
    cur = os.path.realpath(os.path.expanduser("~/.local/state/omarchy/current/background"))
    if cur.startswith(src_bg) or cur.startswith(os.path.realpath(state_bg)):
        reload_wallpaper()
    print(out)


def main():
    a = sys.argv[1:]
    flags = [x for x in a if x.startswith("--")]
    a = [x for x in a if not x.startswith("--")]
    if not a:
        print(json.dumps(load(), ensure_ascii=False))
        return
    cmd = a[0]
    if cmd == "walls-get":
        print(json.dumps(hb.walls_cfg()))
        return
    if cmd == "walls":
        walls(sys.argv[2:])
        return
    if cmd == "list":
        cur = load()
        out = [{"id": k, "name": n, "author": au, "colors": hb.variant(k)["c"]} for k, (n, au, c) in hb.PALETTES.items()]
        print(json.dumps({"custom": cur, "palettes": out}, ensure_ascii=False))
        return
    if cmd == "set":
        if len(a) != 17:
            die("нужно 16 цветов: set C0 … C15")
        d = {"colors": [norm(c) for c in a[1:17]], "from": ""}
    elif cmd == "put":
        if len(a) != 3 or not a[1].isdigit() or not 0 <= int(a[1]) < 16:
            die("put N COLOR (N — 0…15)")
        d = load()
        d["colors"][int(a[1])] = norm(a[2])
        d["from"] = ""
    elif cmd == "from":
        if len(a) != 2 or a[1] not in hb.PALETTES:
            die("варианты: " + ", ".join(hb.PALETTES))
        d = {"colors": hb.variant(a[1])["c"], "from": a[1]}
    elif cmd == "apply":
        d = load()
        flags.append("--apply")
    else:
        die(__doc__)
    save(d)
    build(d)
    if "--apply" in flags:
        apply()
    print(OUT)


if __name__ == "__main__":
    main()
