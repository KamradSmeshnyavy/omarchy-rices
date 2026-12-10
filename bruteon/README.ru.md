# Темы bruteon-*

[🇬🇧 English](README.md)

Темы Omarchy из [Bruteon](https://github.com/Darkkal44/Bruteon) автора Darkkal44 (GPL-3.0) — райса в духе необрутализма
«как альбом с наклейками». Цвета считает **его же движок** (`engine.py` — его скрипты почти дословно): matugen по обоям
(тёмная схема tonal-spot) → его `wall_accents.py` (пастели peach / mint / lavender / yellow из оттенков обоев) → светлый
или тёмный режим, как в его `Theme.qml`.

`bruteon-light` — на его `main.jpg`: кремовые карточки, тёмные чернила, контур и жёсткая тень `#161110`, персиковая
пастель, терминал — на «мягкой бумаге» (карточка, смешанная с белым).

`bruteon-dark` — его «уголь», на его обоях по умолчанию (луна в поле): оттенок primary с насыщенностью 0.22 — окна
(светлота 0.11), карточки (0.145), полосы заголовков (0.188), контур и кнопки `#04060a`, тень `#050403`, пастели ярче
(его `pop`).

По умолчанию темы **одноцветные** (синтаксис и 16 цветов терминала — оттенки акцента, ошибки — его розовый); `-color` —
его разноцветные терминал и синтаксис nvim как есть (`nvim/lua/brutal/theme.lua`: ключевые слова — розовый, функции —
персик, строки — mint, типы — lavender, числа — yellow).

- fastfetch — его (`wall_accents.py`): пилюли «ARCH LINUX» и «HYPRLAND», строки «значок ключ › значение», внизу шесть
  пастельных пилюль, без логотипа.
- Окна — как в его `hyprland.lua`: рамка 2 px цветом контура (неактивная — прозрачная), скругление 12, жёсткая тень
  5 × 5; заголовки hyprbars — полоса 38 px, жирное имя по центру, кнопка 󰅖 (`just hypr-plugins`; двойной клик
  разворачивает).
- Обои — его: главная варианта (`0-original`) и остальные из его `Pictures/Wallpapers` (`0r-*`). В git их нет — `build.py`
  берёт их из клона (`~/src/rice-refs/bruteon` или `BRUTEON_SRC`) или скачивает. Свой только `2-paper` — фон цветом
  карточки.

```sh
python3 build.py          # все
python3 build.py dark     # только выбранные
```

Нужны `matugen` и `magick` (палитры кэшируются в `.palette-cache.json`).

## Его оболочка (переносится)

`vendor.py` копирует его Quickshell-оболочку (`files/home/.config/quickshell`) в `shell/` почти дословно: импорты
`qs.*` → относительные, пути → `~/.local/share/omarchy-bruteon/shell` (скрипты), `~/.config/omarchy/bruteon` (его
настройки, задачи, события), цвета — `bruteon.json` текущей темы. Любая другая тема получает его из шаблона dotfiles
`omarchy-themes/themed/bruteon.json.tpl` (Omarchy рендерит его, только если тема не везёт свой) с `"exact": true`: тогда
его Theme.qml берёт цвета этой темы как есть (карточки, обводка, пастели), без своего «угля». Правки — только в `adapters/` (тот же путь) и
`vendor.json`, затем `python3 vendor.py`; `shell/` руками не править. `adapters/BruteHost.qml` — его апплеты в плагине
kamradsmeshnyavy.widgets (стиль райса `bruteon`), IPC `bruteon toggle|open|close <имя>`; клавиши Omarchy (Super+M,
Super+Alt+D, Super+Escape, Super+Alt+M, Super+Ctrl+V) открывают его настройки, дашборд, питание, плеер, буфер.
`scripts/omarchy-bruteon` — мост: его «Светлая / Тёмная» → `bruteon-light` ↔ `bruteon-dark`, его выбор обоев → обои
Omarchy. Проверка: `test/compile` (все QML), `test/host` (живой хост отдельным процессом, `env -u QT_SCALE_FACTOR`).

## Dynamic

`dynamic-<райс>` из обоев (`../scripts/omarchy-rice-dynamic`, движок rice, `build.py` → `dynamic()`) — как его
`apply_wallpaper.sh`: тот же движок по выбранной картинке, режим — из настроек динамической темы. Схема `accent` берёт
палитру варианта и меняет только primary / peach. Подробнее — `../README.ru.md`, Customizer → Dynamic.
