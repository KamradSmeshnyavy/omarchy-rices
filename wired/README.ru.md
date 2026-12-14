# Wired

[🇬🇧 English](README.md)

Рабочий стол из ASCII по мотивам [erdajt/hyprdots](https://github.com/erdajt/hyprdots) — только облик: у его
репозитория нет лицензии, поэтому код и арт здесь свои (персонаж **оператор** и её комната, нарисованные в SVG и
переведённые в ASCII). Семь тем `wired-<палитра>` (Rosé Pine, Catppuccin Mocha, Dracula, Everforest, Nord, Tokyo Night,
Tokyo Dracula) с 16 именованными ролями цвета в `wired.json`.

- `build.py` — темы (и его пейзажные обои, скачиваются при сборке, не в git);
- `cells.py` — картинки → ASCII-ячейки (символ и две роли цвета на клетку; способ *shaded* подбирает символ по форме);
- `art/` — персонаж (`operator.svg`) и комната (`scene.py`);
- `globe.py` — маска суши для глобуса на дашборде (Natural Earth, общественное достояние);
- `install-limine.sh`, `install-plymouth.sh`, `limine_wall.py` — меню загрузки и заставка (sudo, `--undo`).

Части оболочки, ASCII-инструменты для любых обоев, экраны загрузки и входа — в
[полной документации](https://github.com/KamradSmeshnyavy/dotfiles/blob/main/docs/apps/omarchy-shell-wired.ru.md).
