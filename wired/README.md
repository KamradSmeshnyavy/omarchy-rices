# Wired

[🇷🇺 Русский](README.ru.md)

An ASCII desktop after [erdajt/hyprdots](https://github.com/erdajt/hyprdots) — look only: his repository has no
licence, so the code and the art here are my own (the **operator** character and her room, drawn as SVG and turned into
ASCII). Seven themes `wired-<palette>` (Rosé Pine, Catppuccin Mocha, Dracula, Everforest, Nord, Tokyo Night, Tokyo
Dracula) with 16 named colour roles in `wired.json`.

- `build.py` — the themes (and his landscape wallpapers, downloaded at build time, not in git);
- `cells.py` — pictures → ASCII cells (glyph + two colour roles per cell; the *shaded* method matches glyphs to shapes);
- `art/` — the character (`operator.svg`) and the room (`scene.py`);
- `globe.py` — the land mask for the dashboard globe (Natural Earth, public domain);
- `install-limine.sh`, `install-plymouth.sh`, `limine_wall.py` — boot menu and splash (sudo, `--undo`).

The shell parts, the ASCII tools for any wallpaper and the boot / login screens are described in
[the full documentation](https://github.com/KamradSmeshnyavy/dotfiles/blob/main/docs/apps/omarchy-shell-wired.md).
