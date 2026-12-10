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
- **Top bar** — transparent, with dark pills as on his video (the steel-blue islands of his GitHub screenshot were
  only Panel Colorizer's edit mode): a CPU graph and four rings (CPU / disk / RAM / network) on the left; the
  battery with its percentage, the night-light moon, the sleeping CatWalk cat (it runs under load) and a two-line clock,
  then the control-station sliders on the right. Stats are read from `/proc` without spawning processes.
- **Bottom panel** — transparent with pills: workspace numbers on the left (wheel — next / previous), the workspace's
  windows in the middle; on the right the Omarchy indicators (do not disturb, stay awake, screen recording — followed
  through their state files), the greyscale tray with sound / Bluetooth / Wi-Fi, trash and settings.
- **Desktop**: the Kurve visualizer (square cava blocks along the whole left edge), his binary BCD clock
  (HH MM SS × 8 4 2 1) and the YoRHa-style HUD on the right (spinning `[ | ]`, changing pod programme and status
  such as «CRITICAL CHECK REQUIRED», real CPU / RAM / GPU / Wi-Fi data, CPU / GPU temperatures).
- **Super+M** — his KDE Control Station under the sliders: user card and power, Wi-Fi / Bluetooth tiles, display
  brightness, Do Not Disturb / Stay Awake / Night Light / Dark Theme, volume, the player; Wi-Fi, Bluetooth and the
  volume arrow open their lists in place.
- **Lock screen** — his Plasma lock: a frame of the Digital Gaze video, a big translucent clock and date, a round
  avatar, the password field with an eye and an arrow, what is playing, Sleep / Switch User.
- **Dashboard**, **player** (Super+Alt+M), **OSD**, **notifications**, **launcher** — in the same greys;
  JetBrains Mono everywhere, standard fastfetch, see-through windows over a desaturated blur.

## Profiles

Customizer → Rices → Mono; profiles in the settings sheet (Super+Alt+I): **Mono** (video wallpaper), **Mono Blur**
(see-through windows and bar, his «Main Blur»), **Mono Still** (the still instead of the video — the GPU stays idle).

## Build

```sh
python3 build.py          # theme mono-dark; downloads and converts the videos (ffmpeg)
MONO_NO_VIDEO=1 python3 build.py   # without the videos
```
