#!/usr/bin/env bash
# Меню загрузки Limine в стиле Wired: видно при каждой загрузке 3 с; на фоне (limine_wall.py) — притемнённая ASCII-
# комната оператора (свой арт) и окно с шапкой WIRED и подсказками, меню Limine — внутри окна; цвета — палитра Wired. Меняются только настройки вида в начале
# /boot/limine.conf (до первого пункта «/…»); пункты ядер и снимков (limine-entry-tool, limine-snapper-sync) не трогаются
# и сохраняют эти настройки при пересборке. Нужен sudo.
#
#   ./install-limine.sh          поставить (прежние настройки сохраняются в ~/.local/state/omarchy-wired/limine-head)
#   ./install-limine.sh --undo   вернуть прежние настройки вида
#   ./install-limine.sh --dry    показать новые настройки, ничего не менять
set -euo pipefail

here="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
state="${XDG_STATE_HOME:-$HOME/.local/state}/omarchy-wired"
conf=/boot/limine.conf
die() { echo "install-limine: $*" >&2; exit 1; }
[[ -r $conf ]] || die "нет $conf"

# начало конфига (настройки) и остальное (пункты) — разделитель: первая строка, начинающаяся с «/»
split() { # $1 = файл, $2 = head|tail
  /usr/bin/python3 -I - "$1" "$2" <<'PY'
import sys
lines = open(sys.argv[1]).read().split("\n")
i = next((k for k, l in enumerate(lines) if l.startswith("/")), len(lines))
sys.stdout.write("\n".join(lines[:i] if sys.argv[2] == "head" else lines[i:]))
PY
}

new_head() { # $1 = каталог с limine-wall.png и layout (margin, scale), $2 = разрешение WxH → новые настройки
  /usr/bin/python3 -I - "$1" "$2" "$conf" <<'PY'
import json, os, sys
out, res, conf = sys.argv[1], sys.argv[2], sys.argv[3]
lay = dict(kv.split("=") for kv in open(f"{out}/layout").read().split())
ORDER = ["base", "love", "pine", "gold", "foam", "iris", "rose", "text",
         "muted", "surface", "overlay", "highlight_med", "highlight_high", "iris_bright", "subtle", "text_bright"]
try:
    r = json.load(open(os.path.expanduser("~/.local/state/omarchy/current/theme/wired.json")))["roles"]
except (OSError, ValueError, KeyError):
    r = dict(zip(ORDER, "#191724 #eb6f92 #31748f #f6c177 #9ccfd8 #c4a7e7 #ebbcba #e0def4 #6e6a86 #1f1d2e "
                        "#26233a #403d52 #524f67 #c4a7e7 #908caa #e0def4".split()))
h = lambda k: r[k].lstrip("#")
keep = {}
for l in open(conf).read().split("\n"):
    if l.startswith("/"):
        break
    if ":" in l and not l.startswith("#"):
        k, v = l.split(":", 1)
        keep[k.strip()] = v.strip()
print("### Read more at config document: https://github.com/limine-bootloader/limine/blob/trunk/CONFIG.md")
print("# Wired: вид меню — omarchy-themes/rices/wired/install-limine.sh (вернуть: --undo). Окно, шапка и подсказки")
print("# нарисованы на фоне (limine_wall.py), меню Limine — терминал внутри окна (term_margin).")
print("timeout: 3")
print("quiet: no")
print(f"default_entry: {keep.get('default_entry', '2')}")
print(f"hash_mismatch_panic: {keep.get('hash_mismatch_panic', 'no')}")
print(f"interface_resolution: {res}")
print("interface_branding: layers")
print(f"interface_branding_color: {h('muted')}")
print("interface_help_hidden: yes")
print(f"interface_help_color: {h('muted')}")
print(f"interface_help_color_bright: {h('gold')}")
print("")
print("wallpaper: boot():/wired/limine-wall.png")
print("wallpaper_style: stretched")
print(f"term_margin: {lay['margin']}")
print("term_margin_gradient: 0")
print(f"term_font_scale: {lay['scale']}")
# фон терминала прозрачный (TT=ff): под текстом — окно, нарисованное на фоне
print(f"term_background: ff{h('base')}")
print(f"backdrop: {h('base')}")
print(f"term_palette: {';'.join(h(k) for k in ('base', 'love', 'pine', 'gold', 'foam', 'iris', 'rose', 'text'))}")
print(f"term_palette_bright: {';'.join(h(k) for k in ('muted', 'love', 'pine', 'gold', 'foam', 'iris', 'rose', 'text_bright'))}")
print(f"term_foreground: {h('text')}")
print(f"term_foreground_bright: {h('text_bright')}")
print(f"term_background_bright: 00{h('overlay')}")
print("")
PY
}

# разрешение экрана в физических пикселях (первый монитор Hyprland), иначе 2880x1800
screen() {
  hyprctl monitors -j 2>/dev/null | /usr/bin/python3 -I -c 'import json,sys
try:
    m = json.load(sys.stdin)[0]; print(f"{m[\"width\"]}x{m[\"height\"]}")
except Exception:
    print("2880x1800")' 2>/dev/null || echo 2880x1800
}

wall() { # $1 = каталог, $2 = WxH → limine-wall.png и layout
  /usr/bin/python3 -I "$here/limine_wall.py" "$1" "${2%x*}" "${2#*x}" > "$1/layout"
}

case "${1:-}" in
--dry)
  tmp=$(mktemp -d "${TMPDIR:-/tmp}/wired-limine.XXXXXX"); res=$(screen); wall "$tmp" "$res"; new_head "$tmp" "$res"
  echo "# фон: $tmp/limine-wall.png" ;;
--undo)
  [[ -s $state/limine-head ]] || die "нет сохранённых настроек ($state/limine-head)"
  tmp=$(mktemp -d "${TMPDIR:-/tmp}/wired-limine.XXXXXX")
  { cat "$state/limine-head"; split "$conf" tail; } > "$tmp/limine.conf"
  grep -q '^/' "$tmp/limine.conf" || die "в собранном конфиге нет пунктов загрузки — ничего не меняю"
  sudo install -m 755 "$tmp/limine.conf" "$conf"
  echo "Вид меню Limine — как был. Файл фона /boot/wired/limine-wall.png остался (не мешает)." ;;
"")
  tmp=$(mktemp -d "${TMPDIR:-/tmp}/wired-limine.XXXXXX")
  res=$(screen)
  wall "$tmp" "$res"
  mkdir -p "$state"
  # прежние настройки сохраняем один раз (повторная установка не затирает оригинал Omarchy)
  grep -q '^# Wired: вид меню' <(split "$conf" head) || split "$conf" head > "$state/limine-head"
  { new_head "$tmp" "$res"; split "$conf" tail; } > "$tmp/limine.conf"
  grep -q '^/' "$tmp/limine.conf" || die "в собранном конфиге нет пунктов загрузки — ничего не меняю"
  sudo install -d -m 755 /boot/wired
  sudo install -m 755 "$tmp/limine-wall.png" /boot/wired/limine-wall.png
  sudo install -m 755 "$tmp/limine.conf" "$conf"
  echo "Меню Limine в стиле Wired. Вернуть: $0 --undo" ;;
*)
  sed -n '2,10p' "$0"; exit 2 ;;
esac
