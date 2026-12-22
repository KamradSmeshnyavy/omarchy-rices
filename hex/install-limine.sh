#!/usr/bin/env bash
# Меню загрузки Limine в стиле HEX: окно «BOOT LOADER» с логотипом и подсказками нарисовано на фоне (boot/boot.py),
# меню Limine — терминал внутри окна; цвета и шрифт надписей — текущий профиль HEX. Меняются только настройки вида в
# начале /boot/limine.conf (до первого пункта «/…»): пункты ядер и снимков, время ожидания и пункт по умолчанию не
# трогаются. Нужен sudo.
#
#   ./install-limine.sh          поставить (прежние настройки вида — в ~/.local/state/omarchy-hex/limine-head)
#   ./install-limine.sh --undo   вернуть прежние настройки вида
#   ./install-limine.sh --dry    собрать во временный каталог и показать, ничего не менять
set -euo pipefail

here="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
state="${XDG_STATE_HOME:-$HOME/.local/state}/omarchy-hex"
conf=/boot/limine.conf
mark='# HEX: вид меню'
die() { echo "install-limine: $*" >&2; exit 1; }
[[ -r $conf ]] || die "нет $conf"

part() { # head — настройки до первого пункта «/…», tail — пункты
  /usr/bin/python3 -I - "$conf" "$1" <<'PY'
import sys
lines = open(sys.argv[1]).read().split("\n")
i = next((k for k, l in enumerate(lines) if l.startswith("/")), len(lines))
sys.stdout.write("\n".join(lines[:i]) + "\n" if sys.argv[2] == "head" else "\n".join(lines[i:]))
PY
}

new_head() { # $1 = каталог с layout, $2 = WxH
  /usr/bin/python3 -I "$here/boot/boot.py" roles | /usr/bin/python3 -I -c '
import json, sys
r = {k: v.lstrip("#") for k, v in json.load(sys.stdin).items()}
out, res, conf, mark = sys.argv[1:5]
lay = dict(kv.split("=") for kv in open(out + "/layout").read().split())
keep = {}
for l in open(conf).read().split("\n"):
    if l.startswith("/"):
        break
    if ":" in l and not l.startswith("#"):
        k, v = l.split(":", 1)
        keep[k.strip()] = v.strip()
pal = lambda *k: ";".join(r[x] for x in k)
print("### Read more at config document: https://github.com/limine-bootloader/limine/blob/trunk/CONFIG.md")
print(mark + " — omarchy-themes/rices/hex/install-limine.sh (вернуть: --undo).")
rows = [("timeout", keep.get("timeout", "3")), ("quiet", "no"), ("default_entry", keep.get("default_entry", "2")),
        ("hash_mismatch_panic", keep.get("hash_mismatch_panic", "no")), ("interface_resolution", res),
        ("interface_branding", " "), ("interface_help_hidden", "yes"), ("interface_help_color", r["dim"]),
        ("interface_help_color_bright", r["accent"]), ("wallpaper", "boot():/hex/limine-wall.png"),
        ("wallpaper_style", "stretched"), ("term_margin", lay["margin"]), ("term_margin_gradient", "0"),
        ("term_font_scale", lay["scale"]), ("term_background", "ff" + r["bg"]), ("backdrop", r["bg"]),
        ("term_palette", pal("bg", "alert", "ok", "warn", "accent", "accent2", "accent", "fg")),
        ("term_palette_bright", pal("dim", "alert", "ok", "warn", "accent", "accent2", "accent", "bright")),
        ("term_foreground", r["fg"]), ("term_foreground_bright", r["bright"]), ("term_background_bright", "00" + r["line"])]
# прочие настройки, которых скрипт не знает, остаются
seen = {k for k, _ in rows} | {"interface_branding_color", "interface_branding_colour"}
rows += [(k, v) for k, v in keep.items() if k not in seen]
print("\n".join(f"{k}: {v}" for k, v in rows) + "\n")
' "$1" "$2" "$conf" "$mark"
}

screen() { # физические пиксели первого монитора, иначе 2880x1800
  hyprctl monitors -j 2>/dev/null | jq -er '.[0] | "\(.width)x\(.height)"' 2>/dev/null || echo 2880x1800
}

build() { # → каталог с limine-wall.png и новым limine.conf
  local tmp res; tmp=$(mktemp -d "${TMPDIR:-/tmp}/hex-limine.XXXXXX"); res=$(screen)
  /usr/bin/python3 -I "$here/boot/boot.py" limine "$tmp" "${res%x*}" "${res#*x}" >"$tmp/layout"
  { new_head "$tmp" "$res"; part tail; } >"$tmp/limine.conf"
  check "$tmp/limine.conf"
  printf '%s\n' "$tmp"
}

check() { # пункты загрузки в новом файле — слово в слово прежние
  grep -q '^/' "$1" && cmp -s <(sed -n '/^\//,$p' "$1") <(sed -n '/^\//,$p' "$conf") || die "пункты загрузки не совпали — ничего не меняю"
}

case "${1:-}" in
--dry)
  tmp=$(build); sed '/^\//,$d' "$tmp/limine.conf"; echo "# каталог: $tmp" ;;
--undo)
  [[ -s $state/limine-head ]] || die "нет сохранённых настроек ($state/limine-head)"
  tmp=$(mktemp -d "${TMPDIR:-/tmp}/hex-limine.XXXXXX")
  { cat "$state/limine-head"; part tail; } >"$tmp/limine.conf"; check "$tmp/limine.conf"
  sudo install -m 755 "$tmp/limine.conf" "$conf"
  echo "Вид меню Limine — как был. Картинка /boot/hex/limine-wall.png осталась (не мешает)." ;;
"")
  tmp=$(build); mkdir -p "$state"
  # повторная установка не затирает сохранённый вид
  part head | grep -qF "$mark" || part head >"$state/limine-head"
  sudo install -d -m 755 /boot/hex
  sudo install -m 755 "$tmp/limine-wall.png" /boot/hex/limine-wall.png
  sudo install -m 755 "$tmp/limine.conf" "$conf"
  echo "Меню Limine в стиле HEX. Вернуть: $0 --undo" ;;
*)
  sed -n '2,9p' "$0"; exit 2 ;;
esac
