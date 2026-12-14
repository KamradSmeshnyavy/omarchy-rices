"""«WIRED» — обои в стиле текстового хакерского зина / BBS (своё: заголовок, рубрики, тексты и эмблема — свои; никаких
чужих логотипов и слоганов). Собирается прямо в ячейках cells.py: символ ASCII (32…126) + роль символа + роль подложки,
поэтому перекрашивается под любую палитру Wired и играет в AsciiLayer: мигает курсор, бежит лог, меняется hex-дамп.

  frames(cols, lines, n, emblem) → список массивов (lines, cols, 3) uint8
"""
import random

ROLES = ["base", "love", "pine", "gold", "foam", "iris", "rose", "text",
         "muted", "surface", "overlay", "highlight_med", "highlight_high", "iris_bright", "subtle", "text_bright"]
R = {r: i for i, r in enumerate(ROLES)}

BLOCK = {
    "W": ["10001", "10001", "10001", "10101", "10101", "10101", "01010"],
    "I": ["11111", "00100", "00100", "00100", "00100", "00100", "11111"],
    "R": ["11110", "10001", "10001", "11110", "10100", "10010", "10001"],
    "E": ["11111", "10000", "10000", "11110", "10000", "10000", "11111"],
    "D": ["11100", "10010", "10001", "10001", "10001", "10010", "11100"],
}

INDEX = [
    ("0x01", "introduction", "staff"),
    ("0x02", "linenoise", "various"),
    ("0x03", "loopback", "readers"),
    ("0x04", "a field guide to cell shaders", "operator"),
    ("0x05", "listening to a dead modem", "n0de"),
    ("0x06", "the slow art of reading logs", "kestrel"),
    ("0x07", "tracing the uplink by hand", "operator"),
    ("0x08", "notes on keeping a machine quiet", "lowtide"),
    ("0x09", "what the fan remembers", "staff"),
    ("0x0A", "on leaving the line open", "operator"),
]
STATUS = [
    ("node", "00 / wired"), ("operator", "on shift"), ("uplink", "open"), ("cipher", "chacha20"),
    ("uptime", "41d 06h 13m"), ("users", "007 on line"), ("mail", "3 unread"), ("door", "closed"),
]
LOG = [
    "carrier detected  2400 -> 57600", "handshake ok, session 0x2f1c", "fetching index ... done",
    "phile 0x04 opened by guest", "loopback: 2 new letters", "fan curve adjusted: quiet",
    "uplink rerouted through node 03", "rack b: temperature nominal", "operator note saved",
    "door closed. the line stays open.", "packet storm passed, 0 dropped", "cron: rotating logs",
]


class Grid:
    def __init__(self, cols, lines):
        self.c, self.l = cols, lines
        self.ch = [[32] * cols for _ in range(lines)]
        self.fg = [[R["subtle"]] * cols for _ in range(lines)]
        self.bg = [[R["base"]] * cols for _ in range(lines)]

    def put(self, x, y, text, fg="subtle", bg=None):
        for i, c in enumerate(text):
            xx = x + i
            if 0 <= xx < self.c and 0 <= y < self.l:
                o = ord(c)
                self.ch[y][xx] = o if 32 <= o <= 126 else 63
                self.fg[y][xx] = R[fg]
                if bg:
                    self.bg[y][xx] = R[bg]

    def fill(self, x, y, w, h, bg, ch=" ", fg="subtle"):
        for yy in range(y, y + h):
            self.put(x, yy, ch * w, fg, bg)

    def box(self, x, y, w, h, title="", tag="", line="highlight_high", tcol="text", tagcol="love"):
        self.put(x, y, "+" + "-" * (w - 2) + "+", line)
        for yy in range(y + 1, y + h - 1):
            self.put(x, yy, "|", line)
            self.put(x + w - 1, yy, "|", line)
        self.put(x, y + h - 1, "+" + "-" * (w - 2) + "+", line)
        if title:
            self.put(x + 2, y, "[ " + title + " ]", tcol)
        if tag:
            self.put(x + w - 3 - len(tag), y, tag, tagcol)

    def array(self):
        import numpy as np
        a = np.zeros((self.l, self.c, 3), dtype=np.uint8)
        a[..., 0] = np.array(self.ch)
        a[..., 1] = np.array(self.fg)
        a[..., 2] = np.array(self.bg)
        return a


def title(g, x, y, scale=2):
    """Блочное WIRED: каждая точка буквы — scale×scale ячеек; верх букв rose, низ love, тень overlay."""
    cx = x
    for ch in "WIRED":
        for yy, row in enumerate(BLOCK[ch]):
            for xx, bit in enumerate(row):
                if bit == "1":
                    col = "rose" if yy < 3 else "love" if yy < 6 else "iris"
                    g.fill(cx + xx * scale * 2 + 1, y + yy * scale + 1, scale * 2, scale, "overlay")   # тень
                    g.fill(cx + xx * scale * 2, y + yy * scale, scale * 2, scale, col)
        cx += 6 * scale * 2


def frames(cols=320, lines=100, n=24, emblem=None, seed=5):
    """emblem — массив ячеек портрета оператора (h, w, 3) или None."""
    rng = random.Random(seed)
    hexrows = [[rng.randrange(256) for _ in range(16)] for _ in range(64)]
    out = []
    for f in range(n):
        g = Grid(cols, lines)
        # шапка
        g.fill(0, 0, cols, 1, "surface")
        g.put(2, 0, "WIRED.SYS", "rose", "surface")
        g.put(14, 0, ":: the zine of the wired :: node 00 :: est. in the dark", "subtle", "surface")
        stamp = "uplink: open   2026.12.14   [ online ]"
        g.put(cols - len(stamp) - 2, 0, stamp, "foam", "surface")
        # заголовок
        title(g, 4, 3, scale=2)
        g.put(6, 19, "a quarterly for operators, night shifts and people who leave the line open", "subtle")
        g.put(6, 20, "volume 0x0A  ::  issue 0x2F  ::  phile 0x01 of 0x0A", "gold")
        g.put(6, 21, "=" * 120, "highlight_high")
        # оглавление
        g.box(4, 24, 74, len(INDEX) + 6, "index", "[ philes ]")
        for i, (num, name, author) in enumerate(INDEX):
            sel = i == (f // 6) % len(INDEX)
            dots = "." * max(2, 50 - len(name))
            line = f"{num}  {name} {dots} {author}"
            g.put(7, 26 + i, (">" if sel else " ") + " " + line, "text" if sel else "subtle", "overlay" if sel else None)
            g.put(7, 26 + i, (">" if sel else " "), "love")
        g.put(7, 27 + len(INDEX), "[1] read  [2] index  [3] loopback  [4] linenoise  [q] logoff", "iris")
        # система
        sx = cols - 66
        g.box(sx, 3, 62, len(STATUS) + 10, "system", "[ ok ]", tagcol="foam")
        for i, (k, v) in enumerate(STATUS):
            g.put(sx + 3, 5 + i, f"{k:<10}", "muted")
            g.put(sx + 14, 5 + i, v, "foam" if k in ("uplink", "operator") else "text")
        for i, (k, val) in enumerate((("cpu", 0.3 + 0.2 * ((f * 7) % 10) / 10), ("mem", 0.48), ("net", 0.2 + 0.6 * ((f * 3) % 8) / 8))):
            fill = int(val * 30)
            g.put(sx + 3, 6 + len(STATUS) + i, f"{k:<10}[" + "#" * fill + "." * (30 - fill) + f"] {int(val * 100):>3}%",
                  "subtle")
            g.put(sx + 14, 6 + len(STATUS) + i, "#" * fill, "rose")
        # эмблема: портрет оператора в рамке
        if emblem is not None:
            eh, ew = emblem.shape[:2]
            ex, ey = sx - ew - 10, 3
            g.box(ex - 2, ey, ew + 4, eh + 3, "operator", "[ 00 ]")
            for yy in range(eh):
                for xx in range(ew):
                    c = emblem[yy, xx]
                    g.ch[ey + 1 + yy][ex + xx] = int(c[0])
                    g.fg[ey + 1 + yy][ex + xx] = int(c[1])
                    g.bg[ey + 1 + yy][ex + xx] = int(c[2])
            g.put(ex, ey + eh + 1, "  she keeps the line open. ", "muted")
        # hex-дамп
        hy = 24 + len(INDEX) + 8
        hh = lines - hy - 4
        g.box(4, hy, 92, hh, "dump", "[ 0x7f00 ]", tagcol="gold")
        for i in range(hh - 2):
            row = hexrows[(i + f) % len(hexrows)]
            addr = f"{0x7f00 + ((i + f) % 64) * 16:08x}"
            hexs = " ".join(f"{b:02x}" for b in row)
            asc = "".join(chr(b) if 33 <= b <= 126 else "." for b in row)
            g.put(7, hy + 1 + i, addr, "iris")
            g.put(17, hy + 1 + i, hexs, "muted")
            g.put(67, hy + 1 + i, "|" + asc + "|", "subtle")
        # лог
        lx = 100
        g.box(lx, hy, cols - lx - 4, hh, "log", "[ tail -f ]", tagcol="foam")
        shown = hh - 3
        for i in range(shown):
            msg = LOG[(i + f // 2) % len(LOG)]
            t = f"{(f // 2 + i) % 24:02d}:{(i * 7 + f) % 60:02d}"
            g.put(lx + 3, hy + 1 + i, f"[{t}]", "muted")
            g.put(lx + 12, hy + 1 + i, msg, "text" if i == shown - 1 else "subtle")
        cur = hy + 1 + shown
        g.put(lx + 3, cur, "operator@wired:~$ ", "rose")
        if f % 2 == 0:
            g.fill(lx + 21, cur, 1, 1, "text")
        # подвал
        g.fill(0, lines - 1, cols, 1, "surface")
        g.put(2, lines - 1, "the line is open. the line is always open.", "subtle", "surface")
        right = "[F1] help  [F2] mail  [F10] logoff"
        g.put(cols - len(right) - 2, lines - 1, right, "iris", "surface")
        out.append(g.array())
    return out
