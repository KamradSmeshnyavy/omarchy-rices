# Темы caelestia-*

[🇬🇧 English](README.md)

[Caelestia](https://github.com/caelestia-dots) для Omarchy: 29 её собственных схем, тема из обоев и сама оболочка — рамка, бар,
дашборд, лаунчер, боковая панель, настройки, экран блокировки — в десяти формах: Classic, Glass, Notch, Zen, Slate, Matrix,
Islands, Solo, Skew и Duo.

Оболочка — [omacale](https://github.com/AyushKr2003/omacale) (GPL-3.0), порт Caelestia на omarchy-shell, с нашими изменениями
поверх. Она работает внутри плагина бара и включается только с пресетом Caelestia; с любым другим райсом возвращается обычный
бар.

Что умеет каждый вариант и каждая панель:
[docs/apps/omarchy-shell-caelestia.ru.md](https://github.com/KamradSmeshnyavy/dotfiles/blob/main/docs/apps/omarchy-shell-caelestia.ru.md).

## Установка

```sh
omarchy plugin add https://github.com/KamradSmeshnyavy/omarchy-customizer --enable
bash ~/.config/omarchy/plugins/kamradsmeshnyavy.customizer/install.sh --with caelestia
```

Ставит плагины, которые нужны оболочке (бар, блокировка, обои, выбор обоев и тем, виджеты, индикаторы, уведомления), этот
репозиторий и собирает 29 тем. Затем откройте Customizer (`Super+Shift+T`) → **Райсы** → Caelestia и выберите вариант.

Только темы и код оболочки, без плагинов: `bash install.sh --only caelestia` в этом репозитории.

Нужны Omarchy 4 и `python-pillow python-numpy` для `/usr/bin/python3`. По желанию — без программы не работает только её часть:

| Пакет | Для чего |
| --- | --- |
| `cava` | визуализатор |
| `fd` | поиск файлов в лаунчере |
| `libqalculate` | «Открыть в калькуляторе» в лаунчере (считает он и без неё) |
| `qt6-multimedia` | зеркало с камеры |
| `ffmpeg` | живые обои: превью и цвета |
| `python-pywal16` | режим цветов `pywal` (без него — приблизительно) |

## Клавиши

Установщик назначает только `Super+Shift+T`. Остальное — в `~/.config/hypr/bindings.lua`:

```lua
o.rebind("SUPER + M", "Quick panel", "omarchy-shell widgets toggleSettings")
o.bind("SUPER + N", "Sidebar", "omarchy-shell widgets toggleNotifications")
o.bind("SUPER + ALT + D", "Dashboard", "omarchy-shell widgets toggleDashboard")
o.bind("SUPER + ALT + I", "Settings", "omarchy-shell widgets togglePrefs")
o.bind("SUPER + ESCAPE", "Power menu", "omarchy-shell widgets togglePower")
o.bind("SUPER + CTRL + semicolon", "Keys", "omarchy-shell caelestia keys >/dev/null || omarchy-menu-keybindings")
```

Они работают в любом райсе: каждый открывает свою панель.

## Файлы

| | |
| --- | --- |
| `build.py` | темы: `python3 build.py` — все, `python3 build.py caelestia-nord` — одна; `eye.py`, `hct.py`, `syntax.py` — цвета из обоев и цвета кода |
| `shell/` | оболочка. Руками не править: её собирает `vendor.py` из omacale (`~/src/rice-refs/omacale` или `OMACALE_SRC`), `vendor.json` (правки его файлов) и `adapters/` (новые файлы, переводы) |
| `test/compile/run.sh`, `test/host/run.sh` | каждый файл QML компилируется; оболочка отдельным процессом |

Настройки — в `~/.config/omarchy/caelestia/settings.json`, установщик их не трогает.

## Удаление

Выберите в Customizer другой райс и удалите ссылки: `~/.config/omarchy/themes/caelestia-*`,
`~/.local/share/omarchy-caelestia`, `~/.local/share/fonts/caelestia`,
`~/.config/fontconfig/conf.d/61-caelestia-fonts.conf`.

## Лицензии

GPL-3.0; несколько файлов — под другими (AGPL-3.0-or-later, MIT, BSD-3-Clause, шрифты — OFL 1.1). Полный список — в
[NOTICE](../NOTICE) и [shell/THIRD_PARTY.md](shell/THIRD_PARTY.md).
