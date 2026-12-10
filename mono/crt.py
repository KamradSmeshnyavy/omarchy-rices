#!/usr/bin/python3 -I
"""omarchy-mono-crt — ЭЛТ-шейдер терминала (kitty) райса Mono, как его cool-retro-term «Monochrome».

Варианты (конвейеры kitty/mono-crt-<вариант>.pipeline рядом со скриптом):
  max     — выгорание, зерно, мерцание, дрожание ~30 к/с, пока окно в фокусе и есть активность; в простое — только
            статичный слой (свечение, контраст), без лишних кадров (по умолчанию);
  medium  — без выгорания, анимация ~10 к/с только 2.5 с после ввода, затем статичный слой (для ноутбука);
  eco     — только статичный слой: кадры — лишь при изменении текста;
  always  — как max, но анимация идёт всё время, пока окно открыто;
  off     — без шейдера.

Выбор хранится в ~/.config/omarchy/mono.json ("crt"). Шейдер подключается файлом ~/.config/kitty/shader.conf
(в kitty.conf — `globinclude shader.conf`), и только пока активна тема Mono (mono-*, dynamic-mono); у других тем файл
пустой. После записи kitty перечитывает настройки (SIGUSR1).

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
THEME_NAME = Path.home() / ".local/state/omarchy/current/theme.name"
VARIANTS = ("max", "medium", "eco", "always", "off")


def chosen():
    try:
        v = json.loads(STATE.read_text()).get("crt")
    except (OSError, ValueError):
        v = None
    return v if v in VARIANTS else "max"


def active():
    try:
        name = THEME_NAME.read_text().strip()
    except OSError:
        return False
    return name.startswith("mono-") or name == "dynamic-mono"


def sync():
    v = chosen()
    if active() and v != "off":
        body = f"# omarchy-mono-crt: вариант {v}\ncustom_shaders {HERE / 'kitty' / f'mono-crt-{v}.pipeline'}\n"
    else:
        body = "# omarchy-mono-crt: без шейдера (" + ("выключен" if active() else "тема не Mono") + ")\n"
    old = OUT.read_text() if OUT.is_file() else None
    if old != body:
        OUT.parent.mkdir(parents=True, exist_ok=True)
        OUT.write_text(body)
        subprocess.run(["pkill", "-USR1", "-x", "kitty"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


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
            d = json.loads(STATE.read_text())
        except (OSError, ValueError):
            d = {}
        d["crt"] = cmd
        STATE.write_text(json.dumps(d, indent=2) + "\n")
        sync()
    else:
        print(__doc__.strip(), file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
