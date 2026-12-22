#!/usr/bin/python3
"""omarchy-hex-colors — своя палитра райса HEX: фон, акцент и цвет тревоги, остальные роли выводятся из них.
Хранится в ~/.config/omarchy/hex-custom.json, тема — ~/.config/omarchy/themes/hex-custom (руками не править).

  omarchy-hex-colors                                       текущие свои цвета (JSON)
  omarchy-hex-colors list                                  все профили с ролями (JSON)
  omarchy-hex-colors set ФОН АКЦЕНТ ТРЕВОГА [АКЦЕНТ2] [--apply]   сохранить и собрать; --apply — включить тему
  omarchy-hex-colors preview ФОН АКЦЕНТ ТРЕВОГА [АКЦЕНТ2]  выведенные роли и цвета кода (JSON), ничего не сохраняя
  omarchy-hex-colors from <профиль> [--apply]              взять профиль за основу (роли как есть)
  omarchy-hex-colors apply                                 собрать из сохранённых и включить
"""
import importlib.util
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.realpath(__file__))
spec = importlib.util.spec_from_file_location("hex_build", os.path.join(HERE, "build.py"))
hb = importlib.util.module_from_spec(spec)
spec.loader.exec_module(hb)

CFG = os.path.expanduser("~/.config/omarchy/hex-custom.json")
NAME = "hex-custom"
OUT = os.path.expanduser(f"~/.config/omarchy/themes/{NAME}")


def norm(c):
    m = re.fullmatch(r"#?([0-9a-f]{3}|[0-9a-f]{6})", c.strip().lower())
    if not m:
        sys.exit(f"не цвет: {c} (нужно #rrggbb)")
    h = m[1]
    return "#" + (h if len(h) == 6 else "".join(x * 2 for x in h))


def from_profile(v):
    if v not in hb.PALETTES:
        sys.exit("профили: " + ", ".join(hb.PALETTES))
    p = hb.profile(v)
    return {"from": v, "roles": p["roles"], "syntax": p["syntax"], "look": p["look"]}


def load():
    try:
        d = json.load(open(CFG))
        if set(d["roles"]) == set(hb.ROLES) and set(d["syntax"]) == set(hb.SYN_ROLES):
            return d
    except (OSError, ValueError, KeyError, TypeError):
        pass
    return from_profile("blackarch")


def apply():
    subprocess.run(["omarchy", "theme", "set", NAME], check=False)
    # путь обоев прежний — плагин показывает перерисованные мимо кэша
    subprocess.run(["omarchy-shell", "background", "reload"], capture_output=True, check=False)


def main():
    a = [x for x in sys.argv[1:] if not x.startswith("--")]
    on = "--apply" in sys.argv
    if not a:
        print(json.dumps(load(), ensure_ascii=False))
        return
    if a[0] == "list":
        print(json.dumps({"custom": load(), "profiles": [hb.profile(v) for v in hb.PALETTES]}, ensure_ascii=False))
        return
    if a[0] == "preview" and len(a) in (4, 5):
        r = hb.derive(*map(norm, a[1:]))
        print(json.dumps({"roles": r, "syntax": hb.derive_syntax(r["bg"], r["accent"])}))
        return
    if a[0] == "set" and len(a) in (4, 5):
        r = hb.derive(*map(norm, a[1:]))
        d = {"from": "", "roles": r, "syntax": hb.derive_syntax(r["bg"], r["accent"]),
             "look": {**load()["look"], "grey": False}}
    elif a[0] == "from" and len(a) == 2:
        d = from_profile(a[1])
    elif a[0] == "apply":
        d, on = load(), True
    else:
        sys.exit(__doc__)
    if os.path.islink(OUT):
        sys.exit(f"{OUT} — ссылка, не трогаю")
    hb.nb.write(CFG, json.dumps(d, indent=1, ensure_ascii=False) + "\n")
    hb.make({"id": "custom", "title": "Custom", "roles": d["roles"], "syntax": d["syntax"], "look": d["look"]}, OUT, NAME)
    if on:
        apply()
    print(OUT)


if __name__ == "__main__":
    main()
