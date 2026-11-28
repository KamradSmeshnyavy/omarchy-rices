# handheld-* themes

[🇷🇺 Русский](README.ru.md)

**Handheld** — an own pixel rice: the whole desktop is the screen of a handheld console in four tones with an LCD grid,
no transparency or smoothing.

27 variants: four own (`dmg` green, `pocket` grey, `virtual` red, `amber`) and 23 open four-tone palettes from
[Lospec](https://lospec.com/palette-list) — the author of each is in `PALETTES` (`build.py`), in the theme's `colors.toml`
and in [NOTICE](../NOTICE). The tones go from dark to light; the screen is the lightest tone with the darkest as text,
and «inverted» palettes (`virtual`, `amber`, `moonlight`, `velvet`) glow light on dark.

Besides the app themes (on top of `../nothing/build.py`) `build.py` writes `handheld.json` (screen tones for the shell),
sprites in `hh/`, a fastfetch console in half blocks, and the wallpapers: `1-scene.png` (hills, sun and a hero) and your
`~/Wallpapers` pictures reduced to the four tones (`0-original` / `0r-*`). Neither is in git: the scene carries your LCD
grid setting.

```sh
python3 build.py              # all
python3 build.py dmg hollow   # only these
```

## Your own colours and the wallpaper — `omarchy-handheld-colors`

`colors.py` (linked by `install.sh`). The same is in the settings sheet (Super+Alt+I → right column).

```sh
omarchy-handheld-colors set '#0f380f' '#306230' '#8bac0f' '#9bbc0f' --apply   # [--invert]: light on dark
omarchy-handheld-colors from hollow --apply      # start from a palette of the rice
omarchy-handheld-colors walls --pixel 4 --grid 0.12 --dither 0.19 --map tones   # or --reset
```

Your colours are kept in `~/.config/omarchy/handheld-custom.json`, and the theme `handheld-custom` is built in
`~/.config/omarchy/themes/handheld-custom`. The wallpaper settings (`~/.config/omarchy/handheld-walls.json`) rebuild the
wallpapers of the current Handheld theme and show them at once (`omarchy-shell background reload`).

## The shell (omarchy-shell plugins)

| Part | Look |
|---|---|
| Bar | the console's status line, inverted (`handheld`) or like the screen (`handheld-screen`) — the settings sheet switches it |
| Super+M | the console itself: a screen with a SETTINGS menu, a D-pad, A / B, SELECT (Customizer) / START (power) |
| Dashboard | the SAVES / STATUS screen: a big clock, save slots for CPU / memory / disk, battery cells, a snake game (WASD), cartridges for windows |
| Player (Super+Alt+M) | a cartridge with the cover in four tones |
| Notifications · OSD | an inverted plate with a blinking «!» · a screen with a 16-cell scale |
| Lock | a boot screen: the logo slides down, PRESS START, an ENTER CODE box |
| Launcher · wallpaper picker | a GAMES screen · screen frames |

Colours come from the theme's `handheld.json` (`HhPal.qml`, `HhBox.qml`, `HhGrid.qml`, the same files in every plugin).
Fonts: Press Start 2P titles, Departure Mono (font profile `handheld`).
