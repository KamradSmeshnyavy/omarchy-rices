#!/usr/bin/env bash
# omarchy-rices: Omarchy themes of the rices (Vitreus, Glyph, yami, Bruteon, Cozytile, Rumda, surface, Unit-3,
# Space, Retro CRT, Modern, Quest, Cozy Room, Handheld, Fantasy, AngelOS, Mono, Wired, HEX, Caelestia, DOT-MATRIX) and the
# dynamic theme from the wallpaper (omarchy-rice-dynamic).
#
#   bash install.sh             build the themes (downloads the rices' original wallpapers), link them, link the script
#   bash install.sh --only caelestia,hex   build and link only these rices
#   bash install.sh --no-build  only the links (themes as they are in the repo)
#   bash install.sh --list      print "theme-name<TAB>path" of every theme and exit
#
# Links: ~/.config/omarchy/themes/<rice>-<variant> → <repo>/<rice>/<variant> (DOT-MATRIX: dot-matrix),
#        ~/.local/bin/omarchy-rice-dynamic, ~/.local/bin/omarchy-rice-accent (the accent of any rice, settings sheet → COLORS),
#        ~/.local/bin/omarchy-space-world (wild worlds of the Space star map),
#        ~/.local/bin/omarchy-mono-crt (Mono: the terminal's CRT shader variant),
#        ~/.local/bin/omarchy-crt-filter and omarchy-crt-shader (Retro CRT: wallpaper filter, screen shader),
#        ~/.local/bin/omarchy-handheld-colors (Handheld: your own four colours),
#        ~/.local/bin/omarchy-fantasy-colors (Fantasy: your own sixteen colours),
#        ~/.local/bin/omarchy-angelos and ~/.local/share/omarchy-angelos/shell (AngelOS: the realm bridge and
#        angelOS's own shell code, loaded by the shell plugins from this one path),
#        ~/.local/bin/omarchy-bruteon and ~/.local/share/omarchy-bruteon/shell (Bruteon: the mode / wallpaper bridge
#        and Bruteon's own shell code, same idea),
#        ~/.local/share/omarchy-caelestia/shell, ~/.local/share/fonts/caelestia and a fontconfig rule (Caelestia: its
#        shell code and fonts, same idea).
#        A path that exists and is not a link is never touched.
# The Customizer (github.com/KamradSmeshnyavy/omarchy-customizer) shows the rices and the Dynamic tab;
# the wallpaper plugin (omarchy-wallpaper-fx) recolours the dynamic theme on every wallpaper change.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
themes="$HOME/.config/omarchy/themes"
bin="$HOME/.local/bin"
rices=(vitreus unit3 space crt modern quest room handheld fantasy angelos mono wired hex caelestia yami bruteon cozytile rumda surface nothing)

list() {
  [[ -z ${only:-} && -f $here/dot-matrix/colors.toml ]] && printf 'dot-matrix\t%s\n' "$here/dot-matrix"
  local r v
  for r in "${rices[@]}"; do
    for v in "$here/$r"/*/; do
      v=${v%/}
      [[ -f $v/colors.toml ]] && printf '%s-%s\t%s\n' "$r" "$(basename "$v")" "$v"
    done
  done
}

build=1
only=""
while (($#)); do
  case $1 in
  --list) list; exit 0 ;;
  --no-build) build=0 ;;
  --only) only=${2:?--only needs a list, e.g. caelestia,hex}; shift ;;
  --only=*) only=${1#--only=} ;;
  -h | --help) sed -n '2,9p' "$0"; exit 0 ;;
  *) echo "unknown option: $1" >&2; exit 1 ;;
  esac
  shift
done
all=("${rices[@]}")
if [[ -n $only ]]; then
  IFS=, read -r -a rices <<<"$only"
  for r in "${rices[@]}"; do
    [[ " ${all[*]} " == *" $r "* ]] || { echo "no such rice: $r (there are: ${all[*]})" >&2; exit 1; }
  done
fi

# The generators and Iris need Pillow and NumPy of the system Python (mise / pyenv ones usually lack them),
# live wallpapers — ffmpeg.
if ! /usr/bin/python3 -c 'import PIL, numpy' 2>/dev/null; then
  echo "Needs Pillow and NumPy for /usr/bin/python3:  sudo pacman -S --needed python-pillow python-numpy ffmpeg" >&2
  exit 1
fi
command -v ffmpeg >/dev/null || echo "• ffmpeg not found: live (video / GIF) wallpapers will not give colours" >&2

if ((build)); then
  for r in "${rices[@]}"; do
    echo "• building $r …"
    (cd "$here/$r" && /usr/bin/python3 build.py >/dev/null) || echo "  $r: build failed — the themes in the repo stay" >&2
  done
fi

link() { # target link
  if [[ -L $2 ]]; then
    ln -sfn "$1" "$2"
  elif [[ -e $2 ]]; then
    echo "• $2 exists and is not a link — skipping" >&2
  else
    ln -s "$1" "$2"
  fi
}

mkdir -p "$themes" "$bin"
n=0
while IFS=$'\t' read -r name path; do
  link "$path" "$themes/$name"
  n=$((n + 1))
done < <(list)
link "$here/scripts/omarchy-rice-dynamic" "$bin/omarchy-rice-dynamic"
link "$here/scripts/omarchy-rice-accent" "$bin/omarchy-rice-accent"
link "$here/vitreus/glass.py" "$bin/omarchy-vitreus-glass"
link "$here/space/world.py" "$bin/omarchy-space-world"
link "$here/mono/crt.py" "$bin/omarchy-mono-crt"
link "$here/crt/filter.py" "$bin/omarchy-crt-filter"
link "$here/crt/shader.py" "$bin/omarchy-crt-shader"
link "$here/crt/library.py" "$bin/omarchy-crt-library"
link "$here/crt/colors.py" "$bin/omarchy-crt-colors"
link "$here/modern/colors.py" "$bin/omarchy-modern-colors"
link "$here/handheld/colors.py" "$bin/omarchy-handheld-colors"
link "$here/fantasy/colors.py" "$bin/omarchy-fantasy-colors"
link "$here/hex/colors.py" "$bin/omarchy-hex-colors"
link "$here/angelos/scripts/omarchy-angelos" "$bin/omarchy-angelos"
mkdir -p "$HOME/.local/share/omarchy-angelos"
link "$here/angelos/shell" "$HOME/.local/share/omarchy-angelos/shell"
link "$here/bruteon/scripts/omarchy-bruteon" "$bin/omarchy-bruteon"
mkdir -p "$HOME/.local/share/omarchy-bruteon"
link "$here/bruteon/shell" "$HOME/.local/share/omarchy-bruteon/shell"
mkdir -p "$HOME/.local/share/omarchy-caelestia" "$HOME/.local/share/fonts" "$HOME/.config/fontconfig/conf.d"
link "$here/caelestia/shell" "$HOME/.local/share/omarchy-caelestia/shell"
link "$here/caelestia/shell/assets/fonts" "$HOME/.local/share/fonts/caelestia"
link "$here/caelestia/fontconfig/61-caelestia-fonts.conf" "$HOME/.config/fontconfig/conf.d/61-caelestia-fonts.conf"
command -v fc-cache >/dev/null && fc-cache -f "$HOME/.local/share/fonts/caelestia" >/dev/null 2>&1 || true
echo "Done: $n themes in $themes, omarchy-rice-dynamic, omarchy-rice-accent, omarchy-space-world, omarchy-crt-filter and omarchy-crt-shader in $bin."
case ":$PATH:" in *":$bin:"*) ;; *) echo "• add $bin to PATH" >&2 ;; esac
