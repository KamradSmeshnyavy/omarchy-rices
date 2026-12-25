#!/usr/bin/python3 -I
"""omarchy-mono-crt — ЭЛТ-шейдер терминала (kitty и ghostty) райса Mono, как его cool-retro-term «Monochrome».

Варианты (kitty — конвейеры kitty/mono-crt-<вариант>.pipeline рядом со скриптом; ghostty — цепочка ghostty/*.glsl, у него
нет выгорания, а частоту кадров задаёт custom-shader-animation):
  max     — выгорание, зерно, мерцание, дрожание ~30 к/с, пока окно в фокусе и есть активность; в простое — только
            статичный слой (свечение, контраст), без лишних кадров (по умолчанию);
  medium  — без выгорания, анимация ~10 к/с только 2.5 с после ввода, затем статичный слой (для ноутбука);
  eco     — только статичный слой: кадры — лишь при изменении текста;
  always  — как max, но анимация идёт всё время, пока окно открыто;
  off     — без шейдера.

У ЭЛТ-профилей HEX (в hex.json темы look.shader = "crt": CRT, Amber, своя палитра на их основе) — тот же шейдер, по
умолчанию eco: строки развёртки там рисует экранный шейдер hex-crt, терминалу остаётся свечение.

Выбор хранится в ~/.config/omarchy/mono.json ("crt"), у HEX — в ~/.config/omarchy/hex-term.json. Шейдер подключается файлами ~/.config/kitty/shader.conf
(в kitty.conf — `globinclude shader.conf`) и ~/.config/ghostty/shader.conf (в config — `config-file = ?shader.conf`), и только
пока активна тема Mono (mono-*, dynamic-mono) или ЭЛТ-профиль HEX; у других тем файлы пустые. После записи терминалы перечитывают настройки
(kitty — SIGUSR1, ghostty — SIGUSR2).

  omarchy-mono-crt                 текущий вариант
  omarchy-mono-crt <вариант>       выбрать и применить
  omarchy-mono-crt sync            применить по текущей теме (хук theme-set)
  omarchy-mono-crt get             {"crt": "<вариант>", "active": true|false} — для панели настроек
"""
import json
import os
import subprocess
import sys
from pathlib import Path

HERE = Path(os.path.realpath(__file__)).parent
STATE = Path.home() / ".config/omarchy/mono.json"
OUT = Path.home() / ".config/kitty/shader.conf"
GHOSTTY_OUT = Path.home() / ".config/ghostty/shader.conf"
THEME_NAME = Path.home() / ".local/state/omarchy/current/theme.name"
HEX_STATE = Path.home() / ".config/omarchy/hex-term.json"
HEX_THEME = Path.home() / ".local/state/omarchy/current/theme/hex.json"
VARIANTS = ("max", "medium", "eco", "always", "off")
# ghostty: (шейдеры по порядку, custom-shader-animation). medium — анимация без своего цикла кадров: сбои и мерцание
# видны, только когда терминал перерисовывается (ввод, вывод), в простое — статичный слой
GHOSTTY = {
    "max": (("mono-crt-anim", "mono-crt-glow"), "true"),
    "medium": (("mono-crt-anim", "mono-crt-glow"), "false"),
    "eco": (("mono-crt-glow",), "false"),
    "always": (("mono-crt-anim", "mono-crt-glow"), "always"),
}


def rice():
    """Чья тема активна: mono, hex (только ЭЛТ-профили) или "" — шейдер не нужен."""
    try:
        name = THEME_NAME.read_text().strip()
    except OSError:
        return ""
    if name.startswith("mono-") or name == "dynamic-mono":
        return "mono"
    if name.startswith("hex-") or name == "dynamic-hex":
        try:
            return "hex" if json.loads(HEX_THEME.read_text())["look"]["shader"] == "crt" else ""
        except (OSError, ValueError, KeyError, TypeError):
            pass
    return ""


def state_file():
    return HEX_STATE if rice() == "hex" else STATE


def chosen():
    try:
        v = json.loads(state_file().read_text()).get("crt")
    except (OSError, ValueError, AttributeError):
        v = None
    return v if v in VARIANTS else "eco" if rice() == "hex" else "max"


def active():
    return rice() != ""


def write(path, body, signal, proc):
    """Записать файл, если он изменился, и попросить терминал перечитать настройки."""
    old = path.read_text() if path.is_file() else None
    if old != body and path.parent.is_dir():
        path.write_text(body)
        subprocess.run(["pkill", signal, "--require-handler", "-x", proc], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def sync():
    v = chosen()
    on = active() and v != "off"
    off = "# omarchy-mono-crt: без шейдера (" + ("выключен" if active() else "тема не ЭЛТ") + ")\n"
    if on:
        kitty = f"# omarchy-mono-crt: вариант {v}\ncustom_shaders {HERE / 'kitty' / f'mono-crt-{v}.pipeline'}\n"
        shaders, anim = GHOSTTY[v]
        ghostty = (f"# omarchy-mono-crt: вариант {v}\n"
                   + "".join(f"custom-shader = {HERE / 'ghostty' / f'{n}.glsl'}\n" for n in shaders)
                   + f"custom-shader-animation = {anim}\n")
    else:
        kitty = ghostty = off
    write(OUT, kitty, "-USR1", "kitty")
    write(GHOSTTY_OUT, ghostty, "-USR2", "ghostty")


def main(argv):
    cmd = argv[1] if len(argv) > 1 else ""
    if cmd == "":
        print(chosen())
    elif cmd == "get":
        print(json.dumps({"crt": chosen(), "active": active()}))
    elif cmd == "sync":
        sync()
    elif cmd in VARIANTS:
        try:
            d = json.loads(state_file().read_text())
        except (OSError, ValueError):
            d = {}
        d["crt"] = cmd
        state_file().write_text(json.dumps(d, indent=2) + "\n")
        sync()
    else:
        print(__doc__.strip(), file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
