# fantasy-* themes

[🇷🇺 Русский](README.ru.md)

**Fantasy** — an own pixel rice: the desktop is a made-up 16-colour fantasy console with its built-in editor — a red
editor strip, tabs, sprites and a tile map.

12 variants, open sixteen-colour palettes from [Lospec](https://lospec.com/palette-list): `sweetie16`, `pico8`,
`endesga16`, `db16`, `arne16`, `na16`, `steamlords`, `aap16`, `bubblegum16`, `islandjoy16`, `c64`, `cga`. The author of
each is in `PALETTES` (`build.py`), in the theme's `colors.toml` and in [NOTICE](../NOTICE).

The roles are picked from the 16 colours: the background is the darkest, the text the lightest, the accent (the editor
strip) the nearest to red, and blue, green, yellow, orange and the rest the nearest to their samples. The terminal's 16
colours are the palette's own colours (shifted only where a colour is too dark to read).

Besides the app themes (on top of `../nothing/build.py`) `build.py` writes `fantasy.json` (the 16 colours and the roles
for the shell), sprites in `fx/`, a fastfetch hero with two strips of the palette, and the wallpapers: `1-scene.png` (a
tile map — a meadow, a river with a bridge, a road, houses, a forest and the hero) and your `~/Wallpapers` city pictures
(city, pitstop, pixel-alley, main-street, japan-alley, coffee-shop, city-harbor, haven-city) reduced to the 16 colours
with Bayer dithering. Neither is in git.

```sh
python3 build.py              # all
python3 build.py pico8 db16   # only these
```

## Your own colours and the wallpaper — `omarchy-fantasy-colors`

`colors.py` (linked by `install.sh`). The same is in the settings sheet (Super+Alt+I → right column: a 4×4 grid of cells,
a `#rrggbb` field for the picked cell, the rice's palettes as a base, Apply).

```sh
omarchy-fantasy-colors from pico8                # start from a palette of the rice
omarchy-fantasy-colors put 8 '#ff3366' --apply   # change one colour (0…15) and switch to the theme
omarchy-fantasy-colors set C0 … C15 --apply      # all sixteen
omarchy-fantasy-colors walls --pixel 4 --dither 0.22 --grid 0   # or --reset
```

Your colours are kept in `~/.config/omarchy/fantasy-custom.json`, and the theme `fantasy-custom` is built in
`~/.config/omarchy/themes/fantasy-custom`. The wallpaper settings (`~/.config/omarchy/fantasy-walls.json`) rebuild the
wallpapers of the current Fantasy theme and show them at once.

## The shell (omarchy-shell plugins)

| Part | Look |
|---|---|
| Bar | the red editor strip: workspaces as tabs (an occupied one has a line in its own palette colour), a strip of the 16 colours (click — your colours) |
| Super+M | SETTINGS.P8, a sprite editor: a 4×4 grid of tiles (on — filled, off — outline), FLAGS for the level of sound / brightness (− / + or the wheel), the tile's properties; Wi-Fi, Bluetooth and sound open in the CODE tab |
| Dashboard | the editor with tabs 1–5: SPRITE (the hero, the palette, the clock), MAP (a tile per CPU core, cold to hot), SFX (CPU, memory and network as columns), MUSIC (the track as a four-channel tracker), CARTS (windows as cartridges) |
| Player (Super+Alt+M) | a step sequencer: 16 steps in the palette's colours |
| Notifications · OSD | speech bubbles with a stepped tail and the hero · an editor window with a scale of the 16 colours |
| Lock | a cartridge loads: a label of all 16 colours, a loading bar, then the clock and the password as a code line `> unlock("•••")` |
| Launcher · wallpaper picker | a cartridge browser with `find("…")` · frames in the accent |
| Settings (Super+Alt+I) | an OPTIONS.P8 editor window |

Colours come from the theme's `fantasy.json` (`FxPal.qml`, `FxWin.qml`, the same files in every plugin). Fonts: Press
Start 2P titles, Departure Mono (font profile `fantasy`).
