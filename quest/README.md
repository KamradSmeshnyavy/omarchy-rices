# quest-* themes

[🇷🇺 Русский](README.ru.md)

**Quest** — an own pixel rice in the spirit of 16-bit role-playing games (not a port): windows are dialogue boxes with a
gradient and a double light frame, a pointing hand is the cursor, the battery is HP, memory is MP and uptime is
experience.

- `quest-classic` — blue windows, night.
- `quest-dusk` — violet windows, sunset.
- `quest-forest` — green windows, forest.
- `quest-dungeon` — black and crimson, bone, titles in the gothic pixel Jacquard 12 (font profile `quest-dungeon`).
- `quest-parchment` — light: parchment and ink.

Besides the app themes (on top of `../nothing/build.py`) `build.py` writes `quest.json` (window tokens for the shell),
sprites in `quest/`, the fastfetch «character sheet» with the hero in half blocks, and the wallpapers: `1-scene.png`
(a castle, or a dungeon, drawn by the generator in the variant's colours) and pictures from your `~/Wallpapers`
(castles, fields, the voyager-* series, tropic islands…; `0-original` / `0r-*`, not in git — missing ones are skipped).

```sh
python3 build.py              # all
python3 build.py classic      # only these
```

## The shell (omarchy-shell plugins)

| Part | Look |
|---|---|
| Bar | every module is a small dialogue window; the hand slides to the current workspace |
| Super+M | the command menu: party window (LV, HP, MP), commands with the hand, a details window |
| Dashboard | the status screen: HERO, STATS, EQUIPMENT, PARTY (windows), BARD (player), CHESTS, SAVE |
| Player (Super+Alt+M) | «the bard plays»: pixelated cover, cell bar, visualiser columns |
| Notifications · OSD | dialogue windows with a portrait · a cell scale in MP / HP colours |
| Lock | a title screen: QUEST, a blinking CONTINUE?, the password («spell») masked with hearts |
| Launcher · wallpaper picker | the ITEMS menu · dialogue-window frames |
| Settings (Super+Alt+I) | the CONFIG screen in dialogue windows |

Colours and sprites come from the theme's `quest.json` (`QuestPal.qml` / `QuestWin.qml`, the same file in every plugin).
Fonts: Press Start 2P, Pixelify Sans and Departure Mono (font profile `quest`).
