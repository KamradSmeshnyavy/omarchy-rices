# angelos-* themes

[🇷🇺 Русский](README.ru.md)

**AngelOS** — a port of [angelOS by MixaDoDs](https://github.com/MixaDoDs/AngelOS-Dotfiles) (MIT), a pixel pink shell
after NEEDY GIRL OVERDOSE, **on his own code**: `vendor.py` copies his Quickshell shell into `shell/` almost verbatim and
the Omarchy shell plugins load it from one path (`~/.local/share/omarchy-angelos/shell`). Only the glue is new
(`adapters/`).

- `angelos-overdose` — his night: plum surfaces, hot pink (the default).
- `angelos-angel` — his day: kraft paper with ink outlines.
- `angelos-hell-<circle>` — the nine circles of his Hell (limbo, lust, gluttony, greed, wrath, heresy, violence,
  fraud, treachery): each its own palette, bar stone, labels and painting.

## How his code is carried over

```sh
python3 vendor.py           # ~/src/rice-refs/angelos (a clone of his repo) → shell/
python3 vendor.py --check   # how many files, which stubs
```

`vendor.json` lists the roots (what is ported with all it needs), the `stop` types (parts of angelOS left out: the
game, Golden Gate, his settings window, plugins, streaming — they become stubs with the same properties, signals and
functions), `stub_values` / `stub_returns`, `assets` and `rewrite` rules. `vendor.py` rewrites `import qs.*` into
relative imports, `Quickshell.shellDir` into `AngRoot`, his `~/.config/angelos` into `~/.config/omarchy/angelos`, and
writes a `qmldir` into every folder. `adapters/` (same relative paths) replace his files:

| Adapter | What for |
|---|---|
| `config/AngRoot`, `config/AngOverride` | his shell's folder; the Omarchy theme's accent over his flavour |
| `services/Niri` | his niri service on Hyprland (same API: workspaces, windows, focus, pointer; `hl.dsp.*`) |
| `services/Notifs` | his notification helpers without his notification server |
| `modules/AngHost` | creates his angel, Hell effects, Start, desktop and boot screen; IPC `angelos`; bridges his Start to Omarchy |
| `modules/desktop/AngDesk`, `AngDash`, `AngPlayer` | his .exe desktop windows, his «stream» dashboard, his music.exe |
| `modules/osd/AngOsdCard`, `modules/launcher/AngLaunchList` | his OSD card, his Start look for the Omarchy launcher |

`build.py` takes the colours from his code (`config/Theme.qml`, `story/circles.json`), fastfetch from his
`fastfetch_style.py` (the «stream» style), the bar stone of each circle from his `hell_texture` shader
(`tools/bar-texture`), the wallpapers from his releases 01–04 and his Hell pack (downloaded, not in git).

`scripts/omarchy-angelos`: `realm hell|heaven`, `daynight light|dark`, `helper "<his IPC command>"`, `status`, `init`
(his settings for Omarchy: Russian, the first-run wizard skipped, clock / sysmon / music on the desktop).

## Own mascot pairs (not his)

Four pairs drawn here, light ↔ dark like his angel ↔ demon, each with its own themes, sprites, lines and wallpapers:
`angelos-kitsune` ↔ `angelos-onryo`, `angelos-witch` ↔ `angelos-curse`, `angelos-android` ↔ `angelos-virus`,
`angelos-mermaid` ↔ `angelos-siren`. His shell and his Hell engine stay; what differs comes from the theme
(`angelos.json` → `pairLook`) through `config/AngOverride`:

- `pairs/sprites.py` — the sprites in his SpriteRig format (body, blink and talk overlays, a swinging part: fox tails,
  a ghost wisp, a cape, jet wings, a fish tail) → `adapters/modules/y2k/sprites/<name>/`;
- `pairs/pairs.py` — both sides' palettes, wallpapers from your `~/Wallpapers` (pixelated and dithered into the
  theme's 16 colours, not in git) (the dark side's «circle» data is kept in `pairs.py` but not used: no Hell for pairs);
- `pairs/lines.py` — their lines over his `angel` / `demon` / chatter pools (`services/AngLines`).

Heaven and Hell are his angel's only: a pair has no game — its two themes are day and night (his Start → «Light /
Dark theme» switches them, `omarchy-angelos daynight`), the mascot is the one of the current theme and can't be thrown
down. Customizer → Rices → AngelOS: profiles Kitsune, Witch, Android, Mermaid.

## The shell

| Part | Look |
|---|---|
| Bar | his Win98 taskbar: Start, heart workspaces, window buttons, the song line, tray, clock; in Hell the circle's stone |
| Desktop | his clock.exe, sysmon.exe, music.exe; the angel in the corner — drag her down and she falls into Hell |
| Super+M | his Start |
| Dashboard | his «stream»: LIVE with his fastfetch, clock / sysmon / music windows |
| Player (Super+Alt+M) | his music.exe with the spectrum |
| Notifications · OSD | his .exe card with a draining bar · his card with ten hearts |
| Lock | his «ngo» lock: pixelated wallpaper, hearts, the password as falling hearts (PAM stays stock) |
| Launcher · wallpaper picker · wallpaper transition | his Start look · Win98 frames · his mosaic with Bayer dither |
| Login | his CD-ROM boot screen, once per login |

Fonts: Pixeloid Sans / Mono and CozetteVector (font profile `angelos`). Not ported: his game, novel, achievements and
chests, Golden Gate, the setup wizard, his plugins, streaming, angel-niri features, cobwebs and circle cursors.
