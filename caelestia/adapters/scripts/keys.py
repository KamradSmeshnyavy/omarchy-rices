#!/usr/bin/python3 -I
"""Шпаргалка клавиш для лаунчера (режим «>keys»): все сочетания Hyprland, собранные в понятные строки.

  keys.py ЯЗЫК   JSON: [{id, icon, title, rows: [{label, find, combos: [{mods, keys, mode}]}]}]

Описания привязок английские (Omarchy и apps/hyprland/bindings.lua); i18n/keys.json говорит, в какой раздел их положить и как
назвать. Одинаково названные сливаются: «Switch to workspace 1…10» — одна строка «1 … 0», стрелки — одна «← ↓ ↑ →».
Незнакомое описание остаётся как есть, в разделе «Прочее».
"""
import json
import os
import re
import subprocess
import sys

# клавиши, заданные кодом: ряд цифр и всё, что Omarchy так привязывает
CODES = {10: "1", 11: "2", 12: "3", 13: "4", 14: "5", 15: "6", 16: "7", 17: "8", 18: "9", 19: "0", 20: "−", 21: "=", 34: "[", 35: "]", 201: "Copilot"}
NAMES = {"left": "←", "right": "→", "up": "↑", "down": "↓", "space": "Space", "return": "Enter", "escape": "Esc", "backspace": "Backspace",
         "delete": "Delete", "tab": "Tab", "home": "Home", "print": "PrtSc", "comma": ",", "period": ".", "slash": "/", "semicolon": ";",
         "grave": "`", "pause": "Pause", "break": "Break", "scroll_lock": "Scroll Lock", "mouse_down": "Wheel ↓", "mouse_up": "Wheel ↑",
         "mouse:272": "LMB", "mouse:273": "RMB", "mouse:274": "MMB"}
XF86 = {"AudioRaiseVolume": "Vol +", "AudioLowerVolume": "Vol −", "AudioMute": "Mute", "AudioMicMute": "Mic", "MonBrightnessUp": "☀ +",
        "MonBrightnessDown": "☀ −", "KbdBrightnessUp": "⌨ +", "KbdBrightnessDown": "⌨ −", "KbdLightOnOff": "⌨ ☀", "AudioNext": "▶▶",
        "AudioPrev": "◀◀", "AudioPlay": "▶", "AudioPause": "❚❚", "Eject": "⏏", "Calculator": "Calc", "PowerOff": "Power",
        "TouchpadToggle": "Touchpad", "TouchpadOn": "Touchpad on", "TouchpadOff": "Touchpad off"}
ORDER = ["←", "↓", "↑", "→", "H", "J", "K", "L"] + list("1234567890") + ["−", "="]
RU = {"Wheel ↓": "Колесо ↓", "Wheel ↑": "Колесо ↑", "LMB": "ЛКМ", "RMB": "ПКМ", "MMB": "СКМ"}


def key(b, lang):
    code = b.get("keycode") or 0
    name = str(b["key"])
    if not code and name.startswith("code:"):
        code = int(name[5:])
    if code:
        return CODES.get(code, f"№{code}")
    k = NAMES.get(name.lower()) or (XF86.get(name[4:], name[4:]) if name.startswith("XF86") else name.upper() if len(name) == 1 else name)
    return RU.get(k, k) if lang == "ru" else k


def mods(mask):
    return [n for bit, n in ((64, "Super"), (4, "Ctrl"), (8, "Alt"), (1, "Shift")) if mask & bit]


def squeeze(keys):
    """1 2 3 … 0 → «1 … 0»: четыре и больше подряд."""
    keys = sorted(dict.fromkeys(keys), key=lambda k: ORDER.index(k) if k in ORDER else 99)
    digits = [k for k in keys if k.isdigit()]
    if len(digits) >= 4 and "".join(digits) in "1234567890":
        return [f"{digits[0]} … {digits[-1]}"] + [k for k in keys if not k.isdigit()]
    return keys


def main(lang):
    here = os.path.dirname(os.path.abspath(__file__))
    book = json.load(open(os.path.join(here, "../i18n/keys.json")))
    rules = [(re.compile(r["re"]), r) for r in book["rules"]]
    binds = json.loads(subprocess.run(["hyprctl", "binds", "-j"], capture_output=True, text=True, timeout=5).stdout)
    sections = {s["id"]: {"id": s["id"], "icon": s["icon"], "title": s.get(lang) or s["en"], "rows": {}} for s in book["sections"]}
    for b in binds:
        desc, action = b.get("description") or "", str(b.get("dispatcher", ""))
        if not desc:
            # без описания: режим размера (Super+R) узнаём по действию, крышку и Caps Lock не показываем
            kind = re.search(r"\((\w+)\)", action)
            desc = f"{b.get('submap') or ''}:{kind[1]}" if kind else ""
        rule = next((r for rx, r in rules if rx.fullmatch(desc)), None)
        if rule is None:
            if not b.get("description"):
                continue
            rule = {"in": "other", "en": desc}
        if rule.get("skip"):
            continue
        label = rule.get(lang) or rule.get("en") or desc
        row = sections[rule["in"]]["rows"].setdefault(label, {"label": label, "find": set(), "seen": [], "combos": {}})
        row["find"].add(desc)
        # «влево / вправо» — разные описания, клавиши рядом; два сочетания одного действия — каждое своей строкой, иначе
        # «Shift Enter B» читается как одно нажатие. Стрелки и HJKL тоже врозь
        k, where = key(b, lang), (tuple(mods(b["modmask"])), b.get("submap") or "")
        kind = "arrows" if k in "←↓↑→" else "letters" if k in "HJKL" else ""
        if b.get("submap") or re.match("Wheel|Колесо", k):
            kind = kind or "wheel"
            nth = 0
        else:
            nth = sum(1 for x in row["seen"] if x == (where, kind, desc))
        row["seen"].append((where, kind, desc))
        row["combos"].setdefault((*where, kind, nth), []).append(k)
    for x in book["extra"]:
        label = x.get(lang) or x["en"]
        row = sections[x["in"]]["rows"].setdefault(label, {"label": label, "find": {x["en"]}, "combos": {}})
        row["combos"][(tuple(x.get("mods", [])), "", "", 0)] = x.get("keys") or [x["type"]]
    out, place = [], {(r.get(lang) or r.get("en")): i for i, (_, r) in enumerate(rules)}
    for s in sections.values():
        rows = []
        for r in sorted(s["rows"].values(), key=lambda r: (place.get(r["label"], 999), r["label"])):
            combos = [{"mods": list(m), "keys": squeeze(k), "mode": sub} for (m, sub, _, _), k in r["combos"].items()]
            words = [r["label"], *r["find"], *(" ".join(c["mods"] + c["keys"]) for c in combos)]
            rows.append({"label": r["label"], "find": " ".join(words).lower(), "combos": combos})
        if rows:
            out.append({**s, "rows": rows})
    print(json.dumps(out, ensure_ascii=False))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "en")
