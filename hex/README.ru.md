# Темы hex-*

[🇬🇧 English](README.md)

**HEX** — свой хакерский райс: рабочее место оператора в духе tmux, msfconsole, nmap и hexdump.

| Тема | Вид |
|---|---|
| `hex-pastel` | мята на чернилах, по мотивам ручной темы `pastel-hacker` |
| `hex-blackarch`, `hex-blackarch-pastel` | чёрный с синим, по мотивам `black-arch-my-vision` и `black-arch-pastel` |
| `hex-crt`, `hex-amber` | зелёный и янтарный люминофор |
| `hex-mono` | белый на чёрном, красный только у тревог |
| `hex-matrix` | зелёный, первые обои — дождь цифр |
| `hex-redteam`, `hex-blueteam` | красный / синий |
| `hex-netrunner`, `hex-synthwave`, `hex-ice` | жёлтый с циан, розовый с голубым, холодный голубой |
| `hex-paper` | светлый, распечатка листинга |

Профиль — это одиннадцать ролей (`bg panel line dim fg bright accent accent2 alert warn ok`). У кода в каждом
профиле свои девять цветов (ключевые слова, функции, строки, числа и константы, типы, поля, escape и декораторы, параметры,
`self`): проверены контраст и различимость; только Mono различает их яркостью и начертанием. В каждой теме есть `hex.json` (роли и вид
профиля) для частей оболочки, своё приглашение `starship.toml` и логотип для fastfetch.

```sh
python3 build.py                  # все профили
python3 build.py crt mono         # только эти
omarchy-hex-colors set '#0b0c10' '#ff9d00' '#ff4d4d' --apply   # своя палитра: фон, акцент, тревога
omarchy-hex-colors from ice --apply                            # взять профиль за основу
```

Обои (карта сети, hexdump, логотип, плата, дождь цифр) рисует `hexart.py` при сборке, в git их нет. Узлы и адреса на них
вымышленные.
