#!/usr/bin/env bash
# Тема Plymouth райса Wired (заставка загрузки и ввод пароля диска LUKS): ASCII-комната оператора в цветах текущей
# темы Wired и окно «disk sealed — [ locked ]». Нужен sudo; пересобирает initramfs (limine-mkinitcpio, иначе mkinitcpio -P).
#
#   ./install-plymouth.sh           собрать под текущую палитру и поставить (прежняя тема запоминается)
#   ./install-plymouth.sh --undo    вернуть прежнюю тему (по умолчанию omarchy) и пересобрать initramfs
#   ./install-plymouth.sh --build   только собрать во временный каталог и показать путь (без sudo)
#
# Проверить до перезагрузки — только из текстовой консоли (Ctrl+Alt+F3; изнутри Hyprland заставку не видно), и с
# --tty: без него plymouthd уходит на tty1, где работает Hyprland, и экран замирает (назад — Ctrl+Alt+F1):
#   sudo plymouthd --tty=/dev/tty3; sudo plymouth --show-splash; sleep 6; sudo plymouth quit
# Пароль диска: то же, но вместо sleep — sudo plymouth ask-for-password --prompt=disk
set -euo pipefail

here="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
state="${XDG_STATE_HOME:-$HOME/.local/state}/omarchy-wired"
prev_file="$state/plymouth-prev"
dest=/usr/share/plymouth/themes/wired

die() { echo "install-plymouth: $*" >&2; exit 1; }

# Omarchy грузится через Limine и UKI: initramfs собирает limine-mkinitcpio (у plymouth-set-default-theme -R внутри
# mkinitcpio -P, который здесь пишет «No presets found»); без Limine — обычный mkinitcpio -P
rebuild() {
  if command -v limine-mkinitcpio >/dev/null; then sudo limine-mkinitcpio; else sudo mkinitcpio -P; fi
}
command -v plymouth-set-default-theme >/dev/null || die "нет plymouth-set-default-theme"

build() {
  local out
  out=$(mktemp -d "${TMPDIR:-/tmp}/wired-plymouth.XXXXXX")
  /usr/bin/python3 -I "$here/cells.py" plymouth "$out" >&2
  /usr/bin/python3 -I - "$out" "$here/plymouth/wired.script" <<'PY' >&2
import sys
from PIL import Image, ImageDraw
out, script = sys.argv[1], sys.argv[2]
base, text, rose, love, iris, muted = open(f"{out}/palette").read().split()
rgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
# окно: base 96 %, рамка iris, блочное WIRED, «operator // disk», строка «node 00 :: …», поле пароля и подсказка
# (подписи «disk sealed» / «[ locked ]» и точки пароля рисует wired.script)
from PIL import ImageFont
import subprocess
def font(size):
    rows = subprocess.run(["fc-list", "-f", "%{file}|%{family}|%{style}\n"], capture_output=True, text=True).stdout
    for want in ("SemiBold", "Regular"):
        for row in rows.splitlines():
            f, fam, st = (row.split("|") + ["", ""])[:3]
            if "CaskaydiaCove Nerd Font Mono" in fam.split(",") and want in st and "Italic" not in st:
                return ImageFont.truetype(f, size)
    return ImageFont.load_default(size)
W, H = 600, 168
gold = open(f"{out}/palette").read().split()
im = Image.new("RGBA", (W, H), rgb(base) + (245,))
d = ImageDraw.Draw(im)
d.rectangle([0, 0, W - 1, H - 1], outline=rgb(iris) + (255,), width=1)
BLOCK = {"W": ["10001", "10001", "10001", "10101", "10101", "10101", "01010"],
         "I": ["11111", "00100", "00100", "00100", "00100", "00100", "11111"],
         "R": ["11110", "10001", "10001", "11110", "10100", "10010", "10001"],
         "E": ["11111", "10000", "10000", "11110", "10000", "10000", "11111"],
         "D": ["11100", "10010", "10001", "10001", "10001", "10010", "11100"]}
cell, bx, by = 4, 20, 40
for ch in "WIRED":
    for yy, row in enumerate(BLOCK[ch]):
        for xx, bit in enumerate(row):
            if bit == "1":
                d.rectangle([bx + xx * cell, by + yy * cell, bx + (xx + 1) * cell - 1, by + (yy + 1) * cell - 1], fill=rgb(text))
    bx += 6 * cell
d.text((bx + 14, by - 2), "operator // disk", font=font(13), fill=rgb(text))
d.text((bx + 14, by + 16), "node 00 :: identify to unseal", font=font(13), fill=rgb(rose))
d.rectangle([18, 92, W - 19, 124], fill=rgb(base), outline=rgb(muted), width=1)
d.text((W - 150, H - 30), "enter unlock", font=font(11), fill=rgb(muted))
im.save(f"{out}/panel.png")
f = lambda h: ", ".join(f"{c / 255:.3f}" for c in rgb(h))
src = open(script).read()
src = (src.replace("0.098, 0.090, 0.141", f(base))
          .replace("0.878, 0.871, 0.957", f(text))
          .replace("0.922, 0.435, 0.573", f(love))
          .replace("0.565, 0.549, 0.667", f(muted))
          .replace("0.431, 0.416, 0.525", f(muted)))
open(f"{out}/wired.script", "w").write(src)
print("plymouth: окно и цвета под палитру")
PY
  cp "$here/plymouth/wired.plymouth" "$out/"
  printf '%s\n' "$out"
}

case "${1:-}" in
--build)
  build ;;
--undo)
  prev=$(head -n1 "$prev_file" 2>/dev/null || true)
  prev=${prev:-omarchy}
  [[ $prev =~ ^[A-Za-z0-9_.-]+$ ]] || die "странное имя прежней темы: $prev"
  echo "Возвращаю тему Plymouth $prev и пересобираю initramfs (sudo)…"
  sudo plymouth-set-default-theme "$prev"
  rebuild
  echo "Готово: $prev. Каталог $dest остался — удалить можно вручную." ;;
"")
  cur=$(plymouth-set-default-theme)
  out=$(build)
  mkdir -p "$state"
  [[ $cur != wired ]] && printf '%s\n' "$cur" > "$prev_file"
  echo "Ставлю тему Plymouth wired (было: $cur) и пересобираю initramfs (sudo)…"
  sudo install -d -m 755 "$dest"
  sudo cp --no-preserve=ownership "$out"/frame-*.png "$out/panel.png" "$out/wired.script" "$out/wired.plymouth" "$dest/"
  sudo chmod -R a+rX "$dest"
  sudo plymouth-set-default-theme wired
  rebuild
  echo "Готово. Вернуть: $0 --undo" ;;
*)
  sed -n '2,11p' "$0"; exit 2 ;;
esac
