# Темы angelos-*

[🇬🇧 English](README.md)

**AngelOS** — порт [angelOS (MixaDoDs)](https://github.com/MixaDoDs/AngelOS-Dotfiles) (MIT), розовой пиксельной
оболочки в духе NEEDY GIRL OVERDOSE, **на его же коде**: `vendor.py` почти дословно копирует его оболочку Quickshell в
`shell/`, а плагины оболочки Omarchy грузят её из одного пути (`~/.local/share/omarchy-angelos/shell`). Новое — только
связка (`adapters/`).

- `angelos-overdose` — его ночь: сливовые поверхности, горячий розовый (по умолчанию).
- `angelos-angel` — его день: крафтовая бумага с чернильным контуром.
- `angelos-hell-<круг>` — девять кругов его Ада (limbo, lust, gluttony, greed, wrath, heresy, violence, fraud,
  treachery): у каждого своя палитра, камень бара, подписи и картина.

## Как переносится его код

```sh
python3 vendor.py           # ~/src/rice-refs/angelos (клон его репозитория) → shell/
python3 vendor.py --check   # сколько файлов, какие заглушки
```

В `vendor.json` — корни (что переносится со всеми зависимостями), типы `stop` (части angelOS вне порта: игра,
Golden Gate, его окно настроек, плагины, стрим — вместо них заглушки с теми же свойствами, сигналами и функциями),
`stub_values` / `stub_returns`, `assets` и правила `rewrite`. `vendor.py` переписывает `import qs.*` в относительные
импорты, `Quickshell.shellDir` — в `AngRoot`, его `~/.config/angelos` — в `~/.config/omarchy/angelos`, и пишет `qmldir`
в каждую папку. Файлы из `adapters/` (те же относительные пути) заменяют его:

| Адаптер | Зачем |
|---|---|
| `config/AngRoot`, `config/AngOverride` | папка его оболочки; акцент темы Omarchy поверх его «вкуса» |
| `services/Niri` | его сервис niri на Hyprland (тот же API: столы, окна, фокус, указатель; `hl.dsp.*`) |
| `services/Notifs` | его функции уведомлений без его сервера уведомлений |
| `modules/AngHost` | создаёт его ангела, эффекты Ада, «Пуск», стол и загрузку; IPC `angelos`; «Пуск» → Omarchy |
| `modules/desktop/AngDesk`, `AngDash`, `AngPlayer` | его .exe-окна на столе, его дашборд-«стрим», его music.exe |
| `modules/osd/AngOsdCard`, `modules/launcher/AngLaunchList` | его карточка OSD, вид его «Пуска» для лаунчера Omarchy |

`build.py` берёт цвета из его кода (`config/Theme.qml`, `story/circles.json`), fastfetch — из его
`fastfetch_style.py` (стиль «stream»), камень бара каждого круга — его шейдером `hell_texture` (`tools/bar-texture`),
обои — его релизы 01–04 и его Hell pack (скачиваются, не в git).

`scripts/omarchy-angelos`: `realm hell|heaven`, `daynight light|dark`, `helper "<его команда IPC>"`, `status`, `init`
(его настройки для Omarchy: русский, без мастера первого запуска, часы / sysmon / музыка на столе).

## Свои пары маскотов (не его)

Четыре пары, нарисованные здесь, свет ↔ тьма, как его ангел ↔ демоница, у каждой свои темы, спрайты, реплики и обои:
`angelos-kitsune` ↔ `angelos-onryo`, `angelos-witch` ↔ `angelos-curse`, `angelos-android` ↔ `angelos-virus`,
`angelos-mermaid` ↔ `angelos-siren`. Его оболочка и его движок Ада остаются; отличия приходят из темы
(`angelos.json` → `pairLook`) через `config/AngOverride`:

- `pairs/sprites.py` — спрайты в формате его SpriteRig (тело, наложения моргания и речи, качающаяся часть: лисьи
  хвосты, призрачный огонёк, плащ, реактивные крылышки, рыбий хвост) → `adapters/modules/y2k/sprites/<имя>/`;
- `pairs/pairs.py` — палитры обеих сторон, обои из твоих `~/Wallpapers` (пикселизация и дизер в 16 цветов темы, не в
  git) (данные «круга» тёмной стороны в `pairs.py` остались, но не используются: у пар нет ада);
- `pairs/lines.py` — их реплики поверх его пулов `angel` / `demon` / болтовни (`services/AngLines`).

Рай и Ад — только у его ангела: у пар игры нет — их две темы это день и ночь (его «Пуск» → «Светлая / Тёмная тема»
переключает их, `omarchy-angelos daynight`), маскот — персонаж текущей темы, сбросить его вниз нельзя.
Customizer → Райсы → AngelOS: профили Кицунэ, Ведьмочка, Андроид, Русалка.

## Оболочка

| Часть | Вид |
|---|---|
| Бар | его таскбар Win98: «Пуск», сердечки-столы, кнопки окон, строка песни, трей, часы; в аду — камень круга |
| Стол | его clock.exe, sysmon.exe, music.exe; ангел в углу — стащи её вниз, и она упадёт в Ад |
| Super+M | его «Пуск» |
| Дашборд | его «стрим»: LIVE с его fastfetch, окна часов / sysmon / музыки |
| Плеер (Super+Alt+M) | его music.exe со спектром |
| Уведомления · OSD | его карточка .exe с тающей полоской · его карточка с десятью сердечками |
| Блокировка | его экран «ngo»: пиксельные обои, сердечки, пароль падающими сердцами (PAM стоковый) |
| Лаунчер · пикер обоев · переход обоев | вид его «Пуска» · рамки Win98 · его мозаика с дизером Байера |
| Вход | его загрузка с CD, раз за вход |

Шрифты: Pixeloid Sans / Mono и CozetteVector (профиль шрифтов `angelos`). Не перенесено: его игра, новелла, ачивки и
сундуки, Golden Gate, мастер первого запуска, его плагины, стрим, функции angel-niri, паутина и курсоры кругов.
