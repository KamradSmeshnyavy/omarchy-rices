# Темы handheld-*

[🇬🇧 English](README.md)

**Handheld** — свой пиксельный райс: весь стол — экран карманной консоли в четыре тона с сеткой LCD, без
полупрозрачности и сглаживания.

27 вариантов: четыре своих (`dmg` зелёный, `pocket` серый, `virtual` красный, `amber` янтарь) и 23 открытые палитры
в четыре тона с [Lospec](https://lospec.com/palette-list) — автор каждой указан в `PALETTES` (`build.py`), в `colors.toml`
темы и в [NOTICE](../NOTICE). Тоны идут от тёмного к светлому: экран — самый светлый тон, текст — самый тёмный;
«перевёрнутые» палитры (`virtual`, `amber`, `moonlight`, `velvet`) светятся светлым на тёмном.

Кроме тем приложений (поверх `../nothing/build.py`) `build.py` пишет `handheld.json` (тоны экрана для оболочки),
спрайты в `hh/`, консоль fastfetch полублоками и обои: `1-scene.png` (холмы, солнце и герой) и картинки из вашего
`~/Wallpapers`, сведённые в четыре тона (`0-original` / `0r-*`). Ни то, ни другое не в git: в сцене — ваша сетка LCD.

```sh
python3 build.py              # все
python3 build.py dmg hollow   # только эти
```

## Свои цвета и обои — `omarchy-handheld-colors`

`colors.py` (ссылку кладёт `install.sh`). То же самое — в панели настроек (Super+Alt+I → правая колонка).

```sh
omarchy-handheld-colors set '#0f380f' '#306230' '#8bac0f' '#9bbc0f' --apply   # [--invert]: светлое на тёмном
omarchy-handheld-colors from hollow --apply      # взять за основу палитру райса
omarchy-handheld-colors walls --pixel 4 --grid 0.12 --dither 0.19 --map tones   # или --reset
```

Свои цвета хранятся в `~/.config/omarchy/handheld-custom.json`, тема `handheld-custom` собирается в
`~/.config/omarchy/themes/handheld-custom`. Настройки обоев (`~/.config/omarchy/handheld-walls.json`) пересобирают обои
текущей темы Handheld и сразу их показывают (`omarchy-shell background reload`).

## Оболочка (плагины omarchy-shell)

| Часть | Облик |
|---|---|
| Бар | строка статуса консоли: перевёрнутая (`handheld`) или как экран (`handheld-screen`) — переключается в панели настроек |
| Super+M | сама консоль: экран с меню НАСТРОЙКИ, крестовина, A / B, SELECT (Customizer) / START (питание) |
| Дашборд | экран СОХРАНЕНИЯ / СТАТУС: крупные часы, слоты CPU / память / диск, батарея ячейками, змейка (WASD), картриджи-окна |
| Плеер (Super+Alt+M) | картридж с обложкой в четыре тона |
| Уведомления · OSD | перевёрнутая плашка с мигающим «!» · экран со шкалой из 16 клеток |
| Блокировка | экран загрузки: логотип съезжает сверху, PRESS START, окно «ВВЕДИТЕ КОД» |
| Лаунчер · выбор обоев | экран «ИГРЫ» · рамки экрана |

Цвета — из `handheld.json` темы (`HhPal.qml`, `HhBox.qml`, `HhGrid.qml`, одинаковые во всех плагинах). Шрифты:
заголовки Press Start 2P, Departure Mono (профиль шрифтов `handheld`).
