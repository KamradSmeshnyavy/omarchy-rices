# hex-* themes

[🇷🇺 Русский](README.ru.md)

**HEX** is an original hacker rice: an operator's workstation in the spirit of tmux, msfconsole, nmap and hexdump.

| Theme | Look |
|---|---|
| `hex-pastel` | mint on ink, after the hand-made `pastel-hacker` |
| `hex-blackarch`, `hex-blackarch-pastel` | black with blue, after `black-arch-my-vision` and `black-arch-pastel` |
| `hex-crt`, `hex-amber` | green and amber phosphor |
| `hex-mono` | white on black, red only for alerts |
| `hex-matrix` | green, digit rain as the first wallpaper |
| `hex-redteam`, `hex-blueteam` | red / blue |
| `hex-netrunner`, `hex-synthwave`, `hex-ice` | yellow + cyan, pink + cyan, cold blue |
| `hex-paper` | light, a printed listing |
| `hex-minimal` | the calm HEX: JetBrains Mono everywhere, a bar of a few icons, colours of BlackArch Pastel |

A profile is eleven roles (`bg panel line dim fg bright accent accent2 alert warn ok`). Code is built on
the profile's own colours plus a few added ones, laid out as in Catppuccin and Rosé Pine: variables in the text colour,
`self` in the alert colour, numbers and constants alike, fields close to types. Keywords, functions, strings, numbers and
types are checked for being distinct; only Mono tells them apart by brightness and style. Every theme carries `hex.json` (roles and
the look of the profile) for the shell parts, its own `starship.toml` prompt and a fastfetch logo.

In the [Customizer](https://github.com/KamradSmeshnyavy/omarchy-customizer) (Rices → HEX) a profile also brings its font
(DotMatrix Term, Share Tech Mono, Departure Mono or VT323 HEX), corner rounding and, for CRT and Amber, scanlines on the screen
and a glow in the terminal (`omarchy-mono-crt eco|medium|max|always|off`). The bar is a tmux status line
(`hex` skin and layout of kamradsmeshnyavy.bar). A map of the parts, keys and files:
[docs](https://github.com/KamradSmeshnyavy/dotfiles/blob/main/docs/apps/omarchy-shell-hex.md).

```sh
python3 build.py                  # all profiles
python3 build.py crt mono         # only these
omarchy-hex-colors set '#0b0c10' '#ff9d00' '#ff4d4d' --apply   # your own palette: background, accent, alert
omarchy-hex-colors from ice --apply                            # start from a profile
omarchy-hex-colors try b    # code in the theme's own colours only, on the current profile; try c, try off (back)
```

The wallpapers (network map, hexdump, logo, circuit board, digit rain) are drawn by `hexart.py` at build time and are not
kept in git. Hosts and addresses on them are made up.

**Live wallpapers** (the `kamradsmeshnyavy.background` plugin). `N-netmap.png` is covered by a map of the real network: this
computer, the gateway and neighbours (workspaces 1–3), the VPN tunnel and remote addresses (4–6), the programs talking to
them (7–9). The pulses are actual traffic: no bytes, no pulses. The data comes from `omarchy-hex-recon`, which only reads what the system
already knows (`ip neigh`, `ss`, `tailscale status`) and scans nothing. `N-rain.png` becomes falling digits. Both move
only on an empty workspace; under windows they stand still and cost nothing. Options in `~/.config/omarchy/hex.json`:
`"wall"`: `empty` (default), `always`, `ac`, `empty-ac`, `off`; `"mask"`: `false` shows remote addresses in full
(`142.250.x.x` by default); `"view"`: `1`–`3` pins one view of the map.

**X-ray** (`HxXray.qml` in the `kamradsmeshnyavy.widgets` plugin): while Super+Alt+X is held, every visible window shows its
PID, CPU, memory, processes and threads, open ports and connections; for a terminal — the program in the foreground and its
folder, also through tmux. The layer takes neither mouse nor keyboard. Works with any rice; the command is
`omarchy-shell widgets xray toggle 0`.

The `pwr` line is power in watts. On battery it shows the draw of the whole laptop. For a figure per window run
`./install-watts.sh` (sudo, Intel only, `--undo` reverts it): it lets the `power` group read the CPU energy counters. No
hardware measures a single program, so the window's figure is an estimate, marked `~`: the energy of the cores split by
CPU time plus the energy of the graphics split by GPU cycles. The screen, Wi-Fi and disk are not in it. The kernel closed
these counters because precise energy readings can leak what other programs compute (PLATYPUS), hence the opt-in.

**Command line** (`HxCmd.qml`, same plugin): Super+Shift+; opens a `:` line at the bottom of the screen, as in vim.

| | |
|---|---|
| Windows | `:ws 3` `:ws +1` `:move 4` `:go firefox` `:close` `:kill firefox` `:float` `:full` |
| System | `:vol 40` `:vol +5` `:vol mute` `:mic` `:bright 60` `:wifi off` `:wifi <saved network>` `:bt <device>` `:dnd on` `:night` `:awake` |
| Look | `:decode all` `:sound net` `:profile crt` `:theme <name>` `:wall` `:wall <file>` |
| Panels | `:dash` `:menu` `:set` `:set wifi` `:player` `:overview` `:xray` `:shot` `:clip` `:log` `:power` `:lock` |
| Other | `:run <app>` `:timer 25` `:alarm 7:30` `:reload` `:=0xff*2` (calculator, Enter copies) `:!htop` (shell, in a terminal) |

Tab completes, Down walks the list, Up brings back history (`~/.local/state/omarchy/hex-history`), Esc closes. Names can be
shortened while they stay unambiguous, and a forgotten Russian layout is understood. Input never reaches a shell, except
after `!`. Own commands go to `~/.config/omarchy/hexcmd.json`; `{}` becomes the argument, `args` are its suggestions:

```json
[{ "name": "notes", "help": "open a note", "args": ["todo", "ideas"], "run": ["kitty", "-e", "nvim", "/home/me/notes/{}.md"] }]
```

**Console** (`menus/MenuHx.qml`, same plugin): Super+M, after msfconsole. On the left a tree of modules with their live state,
on the right the options of the selected one, at the bottom a log and a prompt.

| | |
|---|---|
| `auxiliary/network/…` | `wifi`, `bluetooth` (lists, passwords, DNS), `vpn` (exit point, Tailscale) |
| `encoder/…` | `audio/mixer`, `video/display` (brightness, night light, reading mode) |
| `payload/hex/profile` | profile, decode, activity sounds, live wallpaper, address mask |
| `post/session/…` | `alerts`, `clock` (timer, alarm), `tray`, `power` (battery, never sleep, lock, power menu) |

Arrows or h j k l move, Enter opens a module or changes an option, ← → adjust it, Esc goes back. Any other letter starts a
command: `use wifi`, `set volume 40`, `set dnd on`, `run`, `back`, `search sound`, `help`, `exit`. `set` works from anywhere, names can be
shortened, Tab completes, Up brings back history. With TLP the power module shows its mode and charge limit instead of a
profile switch, which would do nothing.

**Dashboard** (`DashHex.qml`, same plugin), the «recon board»: a tmux window with six panes of live data and a hexdump about
the system below them.

| | |
|---|---|
| `0:clock` | time made of hex digits, weather, calendar |
| `1:hosts` | this computer, gateway, VPN exit, neighbours on the network, Tailscale nodes |
| `2:traffic` | received and sent over the last minutes, each half with its own scale |
| `3:sockets` | which program talks to which address |
| `4:top` | cores, memory, disk, the busiest programs |
| `5:auth` | sudo, ssh logins, UFW blocks and errors; repeats fold into one line with a counter |

`0`…`5`, Tab or ← → choose a pane, ↑ ↓ a row (a month in `clock`), `z` zooms the pane. Enter copies the address or goes to the
program's window, `y` copies, `s` sorts `top` by CPU or memory, `x` ends a program after a y/n question. Esc closes. The data comes
from `omarchy-hex-recon board` and `log`, which run only while the board is open. Nothing is scanned, outside addresses are
masked, and of a sudo command only the program name is shown.

**Player** (`players/PlayerHx.qml`, same plugin): Super+Alt+M, after ncmpcpp. The cover is drawn with hex digits in its own colours
(hover shows the picture), next to it the track and what played before it since the shell started; below, a dotted spectrum
and a `[=====>----]` bar: click or drag to seek. Buttons: previous, pause, next, lyrics, full screen.

**Workspace overview** (`OverviewHx.qml`, same plugin): Super+` , after `choose-tree` of tmux. Above is a tree: workspaces, their
windows, and inside a terminal the windows of its tmux session; detached sessions are at the end. Below is a live preview of the
selected workspace or window, or the text of the tmux window.

| | |
|---|---|
| ↑ ↓, ← → | choose a row, fold or unfold |
| Enter, `1`…`9` | go there (a detached session opens in a terminal), go to a workspace |
| `/` | search by program, title, folder |
| `t`, `m` + digit | tag, move the tagged windows (or the selected one) to a workspace |
| `x` | close a window, tmux window or session after a y/n question |
| `v` | preview: half, large, none |

With the mouse: a double click goes to the row, a window can be dragged onto another workspace, the middle button closes.

**Boot** (`BootHx.qml`, same plugin): once per login the log of this very boot runs over the screen — kernel lines and
`[  OK  ] Started …` of systemd with their real times — then HEX made of hex digits with the boot time, and it all scatters into
digits over the desktop. About 3.5 s; it takes neither clicks nor the keyboard. Replay: `omarchy-shell widgets bootIntro`; off:
`"bootIntro": false` in `~/.config/omarchy/widgets.json` (Customizer → Widgets).

**OSD** (`HxOsd.qml` in `kamradsmeshnyavy.osd`, `osdStyle: "hex"`): a terminal message line flush with the bottom edge —
`vol [##########------] 50%`, `muted` in the alert colour, anything else as `[*] message`.

**Notifications** (`HxCard.qml` in `kamradsmeshnyavy.notifications`, `notifyCards: "hex"`): log entries stacked without gaps, newest on
top — `[+] 23:41 telegram: …`, `[!]` for urgent, `[*]` for quiet ones. Click opens, `[x]` under the pointer dismisses.

**Lock** (`designs/Hex.qml` in `kamradsmeshnyavy.lock`, design `hex`): ACCESS TERMINAL — a rain of hex digits, a status line with the
keyboard layout, Caps Lock and battery, and a terminal with a clock of hex digits that decrypts every minute and a getty prompt. A
wrong password breaks the clock into DENIED and prints `Login incorrect` with the count. The rain stops after a minute without input.
Look at it without locking: `omarchy-shell lock previewDesign hex`, close: `omarchy-shell lock hidePreview`.

**Launcher** (`HxView.qml` in `kamradsmeshnyavy.menu`, skin `hex`): fzf — `$ exec fire█`, the matched letters lit, and on the right a
preview of the selected `.desktop` with the workspaces its windows are already on; menu entries show what they run. Tab — shell commands.

**Wallpaper and theme picker** (`HexFiles.qml` in `kamradsmeshnyavy.image-picker`, style `hex`): `ls -la` with permissions, size and
date, and a preview that turns from a two-colour dither into the real picture; under it — `file` for a wallpaper or the colours of a
theme. j/k or arrows move, `/` filters (`| grep …`; themes filter as you type), Enter applies.

**Settings sheet** (Super+Alt+I, `sheet/SheetHx.qml` in `kamradsmeshnyavy.widgets`, `settingsSkin: hex`): the `menuconfig` of the Linux
kernel. Arrows or j/k choose a line, left/right change its value, Enter opens a menu or a dialog, `/` searches all options, `?` explains
the line, `r` resets it, `s` saves a profile. "HEX options" edits `hex.json`; "Palette editor" builds `hex-custom` from three colors with
a live sample (`omarchy-hex-colors preview` prints the derived roles without saving).

**Boot and login**, in the colours and font of the current profile (run them again after changing it):

| Part | Install | Undo |
|---|---|---|
| Limine menu: a "BOOT LOADER" window around the real menu | `./install-limine.sh` | `./install-limine.sh --undo` |
| Plymouth: the logo is decoded as the boot goes on, the unit log, the disk passphrase | `./install-plymouth.sh` | `./install-plymouth.sh --undo` |
| SDDM: the lock screen's terminal with a session choice (`sddm-themes/hex` in dotfiles) | `omarchy-lock-themes sddm hex` | `omarchy-lock-themes sddm reset` |

All three need sudo. `install-limine.sh --dry` and `install-plymouth.sh --build` only build, `omarchy-lock-themes sddm-test hex` shows the
login screen in a window. The Limine script changes only the look, the boot entries stay word for word. Plymouth rebuilds the initramfs.
The pictures are drawn by `boot/boot.py`.

**Decode** (`HxDecode.qml`, `HxBreach.qml`): labels come through hex digits from left to right — the window title, the
current workspace, the panels under the bar, the x-ray — and a new window opens out of a grid of digits. Small changes (a
spinner in the title, a counter) are shown at once. `:decode off | text | windows | windows++ | all` picks the mode, stored as
`"decode"` in `~/.config/omarchy/hex.json`: `text` — labels only, `windows` — also new windows (the default), `windows++` —
also closed windows, whose digits scatter, `all` — also the windows of the workspace you switch to. The place of a closed
window comes from the `window.close` hook in `hypr/windows.lua`.

**Activity sounds** (`HxSound.qml`, `omarchy-hex-sound`), off by default: `:sound events` — windows, workspaces and
commands, `net` — relay clicks that follow the traffic like a Geiger counter, `keys` — a click per key press, `all` —
everything, `off` — silence; `:sound 40` sets the volume. The sounds are synthesized, there are no files, and the audio
stream is open only while something sounds. `keys` needs the `input` group; it reacts to the fact of a press, the key code
only filters out mouse buttons and is neither stored nor sent anywhere. The locked screen is silent. The same settings are in
the Customizer (Sounds → Activity) and in `hex.json` as `activity` and `activityVolume`.

**Sound pack** `hex` (Customizer → Sounds): relay clicks, dial tones and a modem carrier for notifications, volume, lock and
power. While its window sounds are on, the activity sounds leave windows and workspaces to it.
