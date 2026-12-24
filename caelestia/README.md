# caelestia-* themes

[🇷🇺 Русский](README.ru.md)

[Caelestia](https://github.com/caelestia-dots) for Omarchy: 29 of its own colour schemes, a theme from the wallpaper, and the
shell itself — frame, bar, dashboard, launcher, sidebar, settings, lock screen — in ten shapes: Classic, Glass, Notch, Zen,
Slate, Matrix, Islands, Solo, Skew and Duo.

The shell is [omacale](https://github.com/AyushKr2003/omacale) (GPL-3.0), Caelestia's port to omarchy-shell, with changes of
its own on top. It runs inside the bar plugin and takes over only while a Caelestia preset is on; any other rice gives the
usual bar back.

What every variant and panel does:
[docs/apps/omarchy-shell-caelestia.md](https://github.com/KamradSmeshnyavy/dotfiles/blob/main/docs/apps/omarchy-shell-caelestia.md).

## Install

```sh
omarchy plugin add https://github.com/KamradSmeshnyavy/omarchy-customizer --enable
bash ~/.config/omarchy/plugins/kamradsmeshnyavy.customizer/install.sh --with caelestia
```

This adds the plugins the shell needs (bar, lock, wallpaper, pickers, widgets, OSD, notifications), this repository, and builds
the 29 themes. Then open the Customizer (`Super+Shift+T`) → **Rices** → Caelestia and pick a variant.

Only the themes and the shell code, without the plugins: `bash install.sh --only caelestia` here.

Needs Omarchy 4 and `python-pillow python-numpy` for `/usr/bin/python3`. Optional, each feature is off without its program:

| Package | For |
| --- | --- |
| `cava` | the visualiser |
| `fd` | file search in the launcher |
| `libqalculate` | “Open in calculator” in the launcher (it counts without it) |
| `qt6-multimedia` | the webcam mirror |
| `ffmpeg` | live wallpapers: previews and colours |
| `python-pywal16` | the `pywal` colour mode (without it — an approximation) |

## Keys

The installer binds only `Super+Shift+T`. The rest goes into `~/.config/hypr/bindings.lua`:

```lua
o.rebind("SUPER + M", "Quick panel", "omarchy-shell widgets toggleSettings")
o.bind("SUPER + N", "Sidebar", "omarchy-shell widgets toggleNotifications")
o.bind("SUPER + ALT + D", "Dashboard", "omarchy-shell widgets toggleDashboard")
o.bind("SUPER + ALT + I", "Settings", "omarchy-shell widgets togglePrefs")
o.bind("SUPER + ESCAPE", "Power menu", "omarchy-shell widgets togglePower")
o.bind("SUPER + CTRL + semicolon", "Keys", "omarchy-shell caelestia keys >/dev/null || omarchy-menu-keybindings")
```

They work in every rice: each opens its own panel.

## Files

| | |
| --- | --- |
| `build.py` | themes: `python3 build.py` — all, `python3 build.py caelestia-nord` — one; `eye.py`, `hct.py`, `syntax.py` — colours from the wallpaper and of the code |
| `shell/` | the shell. Not edited by hand: `vendor.py` builds it from omacale (`~/src/rice-refs/omacale` or `OMACALE_SRC`), `vendor.json` (changes to its files) and `adapters/` (new files, translations) |
| `test/compile/run.sh`, `test/host/run.sh` | every QML file compiles; the shell in a separate process |

Settings are in `~/.config/omarchy/caelestia/settings.json`; the installer never touches them.

## Uninstall

Pick another rice in the Customizer, then delete the links: `~/.config/omarchy/themes/caelestia-*`,
`~/.local/share/omarchy-caelestia`, `~/.local/share/fonts/caelestia`,
`~/.config/fontconfig/conf.d/61-caelestia-fonts.conf`.

## Licences

GPL-3.0; a few files are under others (AGPL-3.0-or-later, MIT, BSD-3-Clause, fonts — OFL 1.1). The full list is in
[NOTICE](../NOTICE) and [shell/THIRD_PARTY.md](shell/THIRD_PARTY.md).
