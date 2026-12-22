#!/usr/bin/python3
"""omarchy-hex-colors — своя палитра райса HEX: фон, акцент и цвет тревоги, остальные роли выводятся из них.
Хранится в ~/.config/omarchy/hex-custom.json, тема — ~/.config/omarchy/themes/hex-custom (руками не править).

  omarchy-hex-colors                                       текущие свои цвета (JSON)
  omarchy-hex-colors list                                  все профили с ролями (JSON)
  omarchy-hex-colors set ФОН АКЦЕНТ ТРЕВОГА [АКЦЕНТ2] [--apply]   сохранить и собрать; --apply — включить тему
  omarchy-hex-colors preview ФОН АКЦЕНТ ТРЕВОГА [АКЦЕНТ2]  выведенные роли и цвета кода (JSON), ничего не сохраняя
  omarchy-hex-colors from <профиль> [--apply]              взять профиль за основу (роли как есть)
  omarchy-hex-colors try b|c [профиль]                     примерить код только из цветов темы (b) или с добавленными (c)
  omarchy-hex-colors try off                               вернуть тему, что была до примерки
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
# примерка: одна тема hex-try, сами темы профилей не меняются; палитры-черновики — в hex-try.json
TRY = "hex-try"
TRY_OUT = os.path.expanduser(f"~/.config/omarchy/themes/{TRY}")
DRAFTS = os.path.expanduser("~/.config/omarchy/hex-try.json")
BEFORE = os.path.expanduser("~/.local/state/omarchy-hex/before-try")
CURRENT = os.path.expanduser("~/.local/state/omarchy/current")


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


def read(path):
    try:
        return open(path).read().strip()
    except OSError:
        return ""


def apply(name=NAME, keep_wall=False):
    env = {**os.environ, "OMARCHY_THEME_SKIP_BACKGROUND": "1"} if keep_wall else None
    subprocess.run(["omarchy", "theme", "set", name], check=False, env=env)
    # путь обоев прежний — плагин показывает перерисованные мимо кэша
    subprocess.run(["omarchy-shell", "background", "reload"], capture_output=True, check=False)


def drafts():
    return json.loads(read(DRAFTS) or "{}")


def try_profile(v, code):
    """Профиль или черновик: b — код только из ролей темы, c — с добавленными цветами."""
    d = drafts()
    if v in d:
        x = d[v]
        roles = dict(zip(hb.ROLES, ("#" + c for c in x["roles"].split())))
        syn = {k: roles.get(c, "#" + c) for k, c in zip(hb.SYN_ROLES, x["code"].split())}
        p, letters = {"id": v, "title": x["title"], "roles": roles, "syntax": syn, "look": hb.profile(x["base"])["look"]}, x["theme"]
    elif v in hb.PALETTES:
        p, letters = hb.profile(v), hb.SYNTAX_THEME.get(v)
    else:
        sys.exit("профили: " + ", ".join([*hb.PALETTES, *d]))
    if code == "b" and letters:  # Mono серый в обоих вариантах
        p["syntax"] = hb.theme_syntax(p["roles"], letters)
    return p


def try_theme(a):
    now = read(os.path.join(CURRENT, "theme.name"))
    if a == ["off"]:
        old = read(BEFORE)
        if now != TRY or not old:
            sys.exit("примерка не включена")
        apply(old, keep_wall=True)
        print(old)
        return
    if len(a) not in (1, 2) or a[0] not in ("b", "c"):
        sys.exit(__doc__)
    cur = json.loads(read(os.path.join(CURRENT, "theme", "hex.json")) or "{}").get("profile", "")
    v = a[1] if len(a) == 2 else cur
    if not v:
        sys.exit("сейчас не тема HEX — назовите профиль: omarchy-hex-colors try b crt")
    p = try_profile(v, a[0])
    if os.path.islink(TRY_OUT):
        sys.exit(f"{TRY_OUT} — ссылка, не трогаю")
    if now != TRY:
        hb.nb.write(BEFORE, now + "\n")
    hb.make(p, TRY_OUT, TRY)
    wall = os.path.basename(os.path.realpath(os.path.join(CURRENT, "background")))
    apply(TRY, keep_wall=os.path.exists(os.path.join(TRY_OUT, "backgrounds", wall)))
    print(f"{p['title']}, вариант {a[0].upper()}. Вернуть: omarchy-hex-colors try off")


def main():
    a = [x for x in sys.argv[1:] if not x.startswith("--")]
    on = "--apply" in sys.argv
    if not a:
        print(json.dumps(load(), ensure_ascii=False))
        return
    if a[0] == "list":
        print(json.dumps({"custom": load(), "profiles": [hb.profile(v) for v in hb.PALETTES]}, ensure_ascii=False))
        return
    if a[0] == "try":
        try_theme(a[1:])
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
