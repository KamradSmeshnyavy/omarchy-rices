#!/usr/bin/python3
"""Окна облика Vitreus Glass — как его бар: на стекле обои, сверху доля цвета панели, ободок цвета рамки бара.

Терминалам (kitty, ghostty, alacritty, foot) прозрачен только фон — текст чёткий; прочие окна гасит пресет прозрачности
vitreus-glass Customizer, размытие — его же пресет vitreus-glass. Уровень читаемости — от «как бар» до плотного стекла:
плотнее фон терминала и сильнее приглушены яркие места обоев под окном. Выбор — ~/.config/omarchy/vitreus-glass.json,
его пишет панель настроек (Super+Alt+I → Screen → Terminal → Glass windows).

  omarchy-vitreus-glass get           JSON: {active, level, levels}
  omarchy-vitreus-glass set УРОВЕНЬ   запомнить и, если на столе Glass, переписать блоки темы и применить

build.py (dynamic с glass_windows) дописывает блоки при сборке темы dynamic-vitreus и кладёт рядом glass.json — цвета,
из которых их можно пересобрать без генератора.
"""
import json
import os
import re
import subprocess
import sys
from pathlib import Path

HOME = Path.home()
STATE = HOME / ".config/omarchy/vitreus-glass.json"
THEMES = HOME / ".config/omarchy/themes"
CURRENT = HOME / ".local/state/omarchy/current/theme"
SIDE = "glass.json"  # цвета для блоков (в каталоге темы)

# уровень: фон терминала (как у бара — 0.28) и яркость / контраст размытых обоев под окнами (Hyprland по умолчанию —
# 0.82 / 0.89). Фон панелей TUI (nvim cursorline, полосы zellij) — чуть плотнее фона.
LEVELS = {
    "bar":    {"bg": 0.28, "bright": 1.0,  "contrast": 1.0},   # точь-в-точь бар
    "soft":   {"bg": 0.28, "bright": 0.85, "contrast": 0.85},  # яркие места чуть приглушены
    "dim":    {"bg": 0.28, "bright": 0.75, "contrast": 0.8},   # сильнее (по умолчанию)
    "tinted": {"bg": 0.42, "bright": 0.75, "contrast": 0.8},   # фон плотнее
    "dense":  {"bg": 0.58, "bright": 0.7,  "contrast": 0.8},   # стекло заметно плотнее
    "frost":  {"bg": 0.75, "bright": 0.65, "contrast": 0.8},   # почти сплошное, обои только угадываются
}
DEFAULT = "dim"
RIM, RIM_OFF = 105, 55  # ободок бара: тон темы + белый блик (liquidglass.frag rim) — прибавка к каналам тона

BEGIN, END = ">>> vitreus-glass", "<<< vitreus-glass"


def level():
    try:
        v = json.loads(STATE.read_text()).get("level")
    except (OSError, ValueError, AttributeError):
        v = None
    return v if v in LEVELS else DEFAULT


def rim(c, add):
    return "rgb(" + "".join(f"{min(255, int(c[i:i + 2], 16) + add):02x}" for i in (1, 3, 5)) + ")"


def blocks(colors, name=None):
    """{файл: (комментарий, текст)} — блоки стекла для файлов темы; colors — bg, panel, raised."""
    L = LEVELS[name or level()]
    bg = L["bg"]
    panel, raised = min(1.0, round(bg + 0.17, 2)), min(1.0, round(bg + 0.27, 2))
    c = colors
    lua = f"""-- окна как бар: ободок цвета рамки бара, размытие только обоев (xray), яркие места приглушены; терминал целиком
-- не гасится (прозрачен его фон), прочие окна — пресет прозрачности vitreus-glass Customizer
local glass_active = "{rim(c['bg'], RIM)}"
local glass_inactive = "{rim(c['bg'], RIM_OFF)}"
hl.config({{
	general = {{ col = {{ active_border = glass_active, inactive_border = glass_inactive }} }},
	group = {{ col = {{ border_active = glass_active, border_inactive = glass_inactive }} }},
	decoration = {{ blur = {{ xray = true, brightness = {L['bright']}, contrast = {L['contrast']}, vibrancy = 0.0, noise = 0.0 }} }},
}})
hl.window_rule({{
	match = {{ tag = "terminal" }},
	opacity = "1.0 override 1.0 override",
}})
"""
    return {
        # kitty: фон по умолчанию и те же цвета, когда их явно красит TUI (nvim, zellij, btop), — стеклом
        "kitty.conf": ("#", f"background_opacity {bg}\nbackground_blur 0\n"
                       f"transparent_background_colors {c['bg']}@{bg} {c['panel']}@{panel} {c['raised']}@{raised}\n"),
        "ghostty.conf": ("#", f"background-opacity = {bg}\nbackground-opacity-cells = true\n"),
        "alacritty.toml": ("#", f"[window]\nopacity = {bg}\n"),
        "foot.ini": ("#", f"[colors]\nalpha={bg}\n"),
        "hyprland.lua": ("--", lua),
    }


def write(theme_dir, colors, name=None):
    """Вписать (или заменить) блоки стекла в файлы темы."""
    theme_dir = Path(theme_dir)
    for f, (cm, text) in blocks(colors, name).items():
        path = theme_dir / f
        if not path.is_file():
            continue
        s = path.read_text()
        s = re.sub(rf"\n?{re.escape(cm)} {BEGIN}.*?{re.escape(cm)} {END}\n", "", s, flags=re.S)
        path.write_text(s.rstrip("\n") + f"\n\n{cm} {BEGIN}\n{text}{cm} {END}\n")
    (theme_dir / SIDE).write_text(json.dumps(colors) + "\n")


def active():
    """Тема на столе — со стеклом окон (собрана в облике Glass)."""
    return (CURRENT / SIDE).is_file()


def apply(name):
    STATE.parent.mkdir(parents=True, exist_ok=True)
    STATE.write_text(json.dumps({"level": name}) + "\n")
    if not active():
        return
    colors = json.loads((CURRENT / SIDE).read_text())
    write(CURRENT, colors, name)
    try:
        theme = (HOME / ".local/state/omarchy/current/theme.name").read_text().strip()
    except OSError:
        theme = ""
    if theme and (THEMES / theme / SIDE).is_file():
        write(THEMES / theme, colors, name)  # пересборка темы возьмёт уровень из STATE, но и каталог держим в лад
    subprocess.run(["hyprctl", "reload"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    subprocess.run(["omarchy-restart-terminal"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def main(argv):
    cmd = argv[1] if len(argv) > 1 else "get"
    if cmd == "get":
        print(json.dumps({"active": active(), "level": level(), "levels": list(LEVELS)}))
    elif cmd == "set" and len(argv) > 2 and argv[2] in LEVELS:
        apply(argv[2])
    else:
        sys.exit(f"usage: {os.path.basename(argv[0])} get | set {{{'|'.join(LEVELS)}}}")


if __name__ == "__main__":
    main(sys.argv)
