#!/usr/bin/env bash
# Заставка загрузки и пароль диска (Plymouth) в стиле HEX, в цветах и шрифте текущего профиля: логотип расшифровывается
# по ходу загрузки, под ним журнал systemd, для LUKS — окно «DISK LOCKED». Нужен sudo; пересобирает initramfs
# (limine-mkinitcpio, без Limine — mkinitcpio -P).
#
#   ./install-plymouth.sh           собрать и поставить (прежняя тема запоминается)
#   ./install-plymouth.sh --undo    вернуть прежнюю тему и пересобрать initramfs
#   ./install-plymouth.sh --build   только собрать во временный каталог и показать путь (без sudo)
set -euo pipefail

here="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
prev_file="${XDG_STATE_HOME:-$HOME/.local/state}/omarchy-hex/plymouth-prev"
dest=/usr/share/plymouth/themes/hex
die() { echo "install-plymouth: $*" >&2; exit 1; }
command -v plymouth-set-default-theme >/dev/null || die "нет plymouth-set-default-theme"

rebuild() { if command -v limine-mkinitcpio >/dev/null; then sudo limine-mkinitcpio; else sudo mkinitcpio -P; fi; }

build() {
  local out; out=$(mktemp -d "${TMPDIR:-/tmp}/hex-plymouth.XXXXXX")
  /usr/bin/python3 -I "$here/boot/boot.py" plymouth "$out" >&2
  [[ -s $out/hex.script && -s $out/hex.plymouth && -s $out/2-gate.png && -s $out/1-gate.png && -s $out/bg.png ]] || die "тема собралась не полностью"
  printf '%s\n' "$out"
}

case "${1:-}" in
--build) build ;;
--undo)
  prev=$(head -n1 "$prev_file" 2>/dev/null || true); prev=${prev:-omarchy}
  [[ -f /usr/share/plymouth/themes/$prev/$prev.plymouth ]] || die "нет темы $prev"
  sudo plymouth-set-default-theme "$prev"
  rebuild
  echo "Заставка снова $prev. Каталог $dest остался — удалить можно вручную." ;;
"")
  cur=$(plymouth-set-default-theme); out=$(build)
  mkdir -p "$(dirname "$prev_file")"
  [[ $cur == hex ]] || printf '%s\n' "$cur" >"$prev_file"
  sudo install -d -m 755 "$dest"
  sudo install -m 644 "$out"/* "$dest/"
  sudo plymouth-set-default-theme hex
  rebuild
  echo "Заставка HEX стоит (было: $cur). Вернуть: $0 --undo" ;;
*) sed -n '2,8p' "$0"; exit 2 ;;
esac
