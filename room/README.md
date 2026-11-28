# room-* themes (Cozy Room)

[🇷🇺 Русский](README.ru.md)

**Cozy Room** — an own pixel rice: a warm lofi room. Its id is `room` (Cozytile already owns the `Cozy` prefix).

- `room-evening` — evening, warm wood.
- `room-rain` — a downpour: cold blue with a warm lamp.
- `room-sakura` — light and pink.

Besides the app themes (on top of `../nothing/build.py`) `build.py` writes `room.json` (wood, wall, lamp and paper
colours, fonts, where the dashboard items stand), item sprites in `room/`, `room/dash.png` (the empty room, 320×180),
`room/shelf.png` (the bar's shelf tile), a fastfetch cat with a «note», and the wallpapers: `1-scene.png` (the room
drawn by the generator) and pictures from your `~/Wallpapers` (reading, comfy-home, cat-vibin, rain…; not in git).

```sh
python3 build.py              # all
python3 build.py evening      # only these
```

## The shell (omarchy-shell plugins)

| Part | Look |
|---|---|
| Bar | a wooden shelf: workspaces are books, the battery is a candle |
| Super+M | an inventory of room items (4 × 3): each item shows its state itself; a note on the right |
| Dashboard | the room itself: the window shows the time of day and weather, the mug steams with CPU, the plant wilts on a full disk, the cat is memory, books are windows, the radio is the player, the door is power |
| Player (Super+Alt+M) | an old radio on the shelf with a dotted speaker grille |
| Notifications · OSD | notes on tape · a wooden plank with an item and a lamp-lit scale |
| Lock | the lights go out: a lamp and a paper note with the clock and the password («the key») |
| Launcher · wallpaper picker | a ruled note on a wooden board · wooden photo frames |
| Settings (Super+Alt+I) | a wooden sign, book tabs on a rack, a big note with the page |

Colours and sprites come from the theme's `room.json` (`RoomPal.qml`, `RoomWood.qml`, `RoomNote.qml`, the same files in
every plugin). Fonts: Pixelify Sans in the shell, Departure Mono in the terminal (font profile `room`).
