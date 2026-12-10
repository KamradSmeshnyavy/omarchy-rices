# bruteon-* themes

[🇷🇺 Русский](README.ru.md)

Omarchy themes from [Bruteon](https://github.com/Darkkal44/Bruteon) by Darkkal44 (GPL-3.0), a neo-brutalism rice that
"looks like a sticker book". Colours come from **his own engine** (`engine.py` holds his scripts nearly verbatim):
matugen on the wallpaper (dark tonal-spot scheme) → his `wall_accents.py` (peach / mint / lavender / yellow pastels from
the wallpaper's hues) → light or dark mode, as in his `Theme.qml`.

`bruteon-light` uses his `main.jpg`: cream cards, dark ink, a `#161110` outline and hard shadow, peach pastels, and the
terminal on "soft paper" (the card colour mixed with white).

`bruteon-dark` is his "charcoal" on his default wallpaper (the moon in a field): the primary hue at 0.22 saturation for
windows (lightness 0.11), cards (0.145) and title bars (0.188), a `#04060a` outline and buttons, a `#050403` shadow, and
brighter pastels (his `pop`).

The themes are **one-colour** by default (syntax and the 16 terminal colours in shades of the accent, errors in his
rose); `-color` keeps his colourful terminal and nvim syntax as they are (`nvim/lua/brutal/theme.lua`: rose keywords,
peach functions, mint strings, lavender types, yellow numbers).

- fastfetch is his (`wall_accents.py`): «ARCH LINUX» and «HYPRLAND» pills, «icon key › value» rows, six pastel pills at
  the bottom, no logo.
- Windows follow his `hyprland.lua`: a 2 px border in the outline colour (transparent when inactive), rounding 12, a hard
  5 × 5 shadow; hyprbars title bars are 38 px with a bold centred title and a 󰅖 button (`just hypr-plugins`; double
  click maximizes).
- Wallpapers are his: the variant's main one (`0-original`) and the rest of his `Pictures/Wallpapers` (`0r-*`). They are
  not in git: `build.py` takes them from a clone (`~/src/rice-refs/bruteon` or `BRUTEON_SRC`) or downloads them. Only
  `2-paper` (plain card colour) is ours.

```sh
python3 build.py          # all
python3 build.py dark     # only these
```

Needs `matugen` and `magick` (palettes are cached in `.palette-cache.json`).

## Dynamic

`dynamic-<rice>` from the wallpaper (`../scripts/omarchy-rice-dynamic`, rice engine, `build.py` → `dynamic()`) works
like his `apply_wallpaper.sh`: the same engine on the chosen picture, with the mode from the dynamic theme settings. The
`accent` scheme keeps the variant's palette and swaps only primary / peach. Details: `../README.md`, Customizer → Dynamic.
