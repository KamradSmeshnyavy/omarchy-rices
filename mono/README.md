# Mono

[🇷🇺 Русский](README.ru.md)

A monochrome KDE Plasma desktop on Hyprland, after [agridyne/dotfiles-dt](https://github.com/agridyne/dotfiles-dt)
(CachyOS + KDE Plasma on [Monochrome KDE](https://github.com/pwyde/monochrome-kde)). That repository has no licence
and no code of its own — only KDE plugin settings and a screenshot — so everything here is written from scratch to
match the screenshot and his settings.

## What it looks like

- **Colours**: greyscale only — the palette of Monochrome KDE (background `30,30,32`, text `190,190,192`, selection
  `114,114,116`). Syntax, the terminal's 16 colours and statuses are steps of grey; the accent is white.
- **Wallpaper**: his desktophut videos, downloaded and desaturated at build time (not in git):
  `0-original.mp4` — the girl in a VR helmet (Synthwave Dreamwave Girl, blue in the original, grey on his screenshot),
  `0r-gaze.mp4` — Digital Gaze; `0r-still.jpg` — a still for the lock screen and the Still profile;
  `1-mono.png` — an own graphite screen without someone else's art.
- **Top bar** (his Panel Colorizer islands): every module its own dark island with steel-blue lines above and below —
  CPU graph, ring gauges CPU / RAM / disk / network, a long light fill with the workspaces and the window title,
  Omarchy menu, night light, the CatWalk cat (asleep below 15 % CPU, walking, running), a two-line clock and the
  control-station sliders.
- **Bottom panel**: grey islands — app menu, pinned apps with greyscale icons, tray, trash, settings.
- **Desktop**: the Kurve visualizer (cava blocks from the left edge), his binary BCD clock (HH MM SS × 8 4 2 1) and a
  YoRHa-style HUD on the right with real CPU / RAM / GPU / Wi-Fi data and CPU / GPU temperatures.
- **Super+M** — a HUD terminal «BUNKER_CONTROL // STATION 01»: sections are HUD rows, the chosen one unfolds below
  with a typed heading; sliders `[|||....]`, toggles `[ ON ]` / `[ OFF ]`, all from the keyboard.
- **Dashboard** — his HUD over the whole screen; **player** (Super+Alt+M), **OSD**, **notifications**, **launcher**,
  **lock screen** — in the same islands; JetBrains Mono everywhere (font profile `mono`), KWin-like Scale / Slide
  animations, desaturated blur.

## Profiles

Customizer → Rices → Mono; profiles in the settings sheet (Super+Alt+I): **Mono** (video wallpaper), **Mono Blur**
(see-through windows and bar, his «Main Blur»), **Mono Still** (the still instead of the video — the GPU stays idle).

## Build

```sh
python3 build.py          # theme mono-dark; downloads and converts the videos (ffmpeg)
MONO_NO_VIDEO=1 python3 build.py   # without the videos
```
