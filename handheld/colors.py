#!/usr/bin/python3
"""omarchy-handheld-colors — свои четыре цвета райса Handheld. Цвета сохраняются в ~/.config/omarchy/handheld-custom.json,
тема собирается в ~/.config/omarchy/themes/handheld-custom (настоящий каталог, руками не править): все приложения,
спрайты оболочки и ваши обои, сведённые в эти четыре тона с сеткой LCD. Порядок цветов любой — сортируются от тёмного
к светлому; --invert — светлый текст на тёмном экране.

  omarchy-handheld-colors                         текущие свои цвета (JSON)
  omarchy-handheld-colors list                    все палитры райса для панели настроек (JSON)
  omarchy-handheld-colors set C0 C1 C2 C3 [--invert] [--apply]   сохранить, собрать; --apply — сразу включить тему
  omarchy-handheld-colors from <вариант> [--apply]                взять тоны готового варианта за основу
  omarchy-handheld-colors apply                    собрать из сохранённых и включить
"""
import importlib.util
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.realpath(__file__))
spec = importlib.util.spec_from_file_location("hh_build", os.path.join(HERE, "build.py"))
hb = importlib.util.module_from_spec(spec)
spec.loader.exec_module(hb)

CFG = hb.CUSTOM_CFG
OUT = os.path.expanduser("~/.config/omarchy/themes/handheld-custom")
NAME = "handheld-custom"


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
        if len(d.get("colors", [])) == 4:
            return d
    except (OSError, ValueError):
        pass
    name, author, tones, inv = hb.PALETTES["dmg"]
    return {"colors": tones, "invert": inv, "from": "dmg"}


def save(d):
    os.makedirs(os.path.dirname(CFG), exist_ok=True)
    with open(CFG, "w") as f:
        json.dump(d, f, indent=1)
        f.write("\n")


def build(d):
    t = {"name": "Свои цвета", "author": "", "c": sorted(d["colors"], key=hb.kit_lum), "invert": bool(d.get("invert"))}
    if os.path.islink(OUT):
        die(f"{OUT} — ссылка, не трогаю")
    os.makedirs(OUT, exist_ok=True)
    hb.make("custom", OUT, NAME, t)


def apply():
    subprocess.run(["omarchy", "theme", "set", NAME], check=False)


def main():
    a = sys.argv[1:]
    flags = [x for x in a if x.startswith("--")]
    a = [x for x in a if not x.startswith("--")]
    if not a:
        print(json.dumps(load(), ensure_ascii=False))
        return
    cmd = a[0]
    if cmd == "list":
        cur = load()
        out = [{"id": k, "name": n, "author": au, "colors": c, "invert": inv} for k, (n, au, c, inv) in hb.PALETTES.items()]
        print(json.dumps({"custom": cur, "palettes": out}, ensure_ascii=False))
        return
    if cmd == "set":
        if len(a) != 5:
            die("нужно четыре цвета: set C0 C1 C2 C3")
        d = {"colors": [norm(c) for c in a[1:5]], "invert": "--invert" in flags, "from": ""}
    elif cmd == "from":
        if len(a) != 2 or a[1] not in hb.PALETTES:
            die("варианты: " + ", ".join(hb.PALETTES))
        n, au, c, inv = hb.PALETTES[a[1]]
        d = {"colors": list(c), "invert": inv, "from": a[1]}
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
