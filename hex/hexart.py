"""Обои райса HEX: свои процедурные сцены. Каждая рисуется один раз как стопка масок «роль палитры → где она видна»,
а paint() раскрашивает стопку под палитру — форма у всех профилей одна, сборка быстрая.

Сцены: netmap (схема сети — неподвижный кадр живой карты), hexdump, banner (логотип), board (печатная плата), rain.
Адреса и имена узлов вымышленные.
"""
import functools
import math
import os
import random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

W, H = 2880, 1800
FONTS = [("/usr/share/fonts/TTF/TerminessNerdFontMono-Regular.ttf", "/usr/share/fonts/TTF/TerminessNerdFontMono-Bold.ttf"),
         ("/usr/share/fonts/TTF/JetBrainsMonoNerdFontMono-Regular.ttf", "/usr/share/fonts/TTF/JetBrainsMonoNerdFontMono-Bold.ttf"),
         ("/usr/share/fonts/TTF/DejaVuSansMono.ttf", "/usr/share/fonts/TTF/DejaVuSansMono-Bold.ttf")]

LOGO = ["█   █ █████ █   █", "█   █ █      █ █ ", "█████ ████    █  ", "█   █ █      █ █ ", "█   █ █████ █   █"]


@functools.lru_cache(None)
def font(size, bold=False):
    for pair in FONTS:
        if os.path.isfile(pair[bold]):
            return ImageFont.truetype(pair[bold], size)
    return ImageFont.load_default(size)


class Scene:
    """Маски по порядку наложения. on(роль) — холст «L»: рисуем непрозрачностью 0–255."""

    def __init__(self):
        self.layers = []

    def on(self, role):
        im = Image.new("L", (W, H), 0)
        self.layers.append((role, im))
        return ImageDraw.Draw(im)

    def glow(self, role, radius, gain=1.0):
        """Размыть последний слой и положить под него свечением роли."""
        src = self.layers[-1][1]
        small = src.resize((W // 4, H // 4), Image.BILINEAR).filter(ImageFilter.GaussianBlur(radius / 4))
        im = small.resize((W, H), Image.BICUBIC).point(lambda v: min(255, int(v * gain)))
        self.layers.insert(len(self.layers) - 1, (role, im))


def paint(scene, colors):
    """Сцена → картинка: слои по очереди поверх фона bg; colors — роль → #rrggbb."""
    def rgb(c):
        return np.array([int(c[i:i + 2], 16) for i in (1, 3, 5)], np.float32)
    out = np.empty((H, W, 3), np.float32)
    out[:] = rgb(colors["bg"])
    for role, mask in scene.layers:
        a = np.asarray(mask, np.float32)[..., None] / 255
        out += (rgb(colors[role]) - out) * a
    return Image.fromarray(np.clip(out + 0.5, 0, 255).astype(np.uint8))


# id, подпись, адрес, вид, x, y
NODES = [("self", "hex", "10.0.0.42", "self", .50, .52), ("gw", "gateway", "10.0.0.1", "lan", .36, .40),
         ("nas", "nas.lan", "10.0.0.7", "lan", .30, .62), ("phone", "phone", "10.0.0.23", "lan", .43, .76),
         ("tv", "tv", "10.0.0.31", "lan", .22, .49), ("ts1", "vps-ams", "100.64.0.3", "peer", .66, .30),
         ("ts2", "pi-home", "100.64.0.9", "peer", .72, .64), ("git", "git", ":443", "net", .18, .22),
         ("dns", "dns", ":853", "net", .40, .17), ("chat", "chat", ":443", "net", .10, .37),
         ("cdn", "video cdn", ":443", "net", .15, .77)]
EDGES = [("self", "gw", .9), ("self", "nas", .3), ("self", "phone", .15), ("gw", "tv", .05), ("self", "ts1", .5),
         ("self", "ts2", .2), ("gw", "git", .6), ("gw", "dns", .25), ("gw", "chat", .4), ("gw", "cdn", .8),
         ("ts1", "ts2", .1)]


def netmap():
    s, rnd = Scene(), random.Random(3)
    d = s.on("line")
    for y in range(72, H, 58):
        for x in range(43, W, 58):
            d.rectangle([x, y, x + 1, y + 1], fill=230)
    for i, y in enumerate(range(130, H - 80, 172)):
        d.text((20, y), f"{0x7f40 + i * 0x60:08x}", font=font(24), fill=230)
    for y in range(110, H - 110, 33):
        d.text((W - 420, y), " ".join(f"{rnd.randrange(256):02x}" for _ in range(8)), font=font(24), fill=190)
    pos = {n[0]: (n[4] * W, n[5] * H) for n in NODES}
    kind = {n[0]: n[3] for n in NODES}
    lan, peer, dots = s.on("accent"), s.on("accent2"), []
    for a, b, t in EDGES:
        (x0, y0), (x1, y1) = pos[a], pos[b]
        if kind[b] == "peer":
            n = int(math.dist(pos[a], pos[b]) // 18)
            for i in range(0, n, 2):
                peer.line([(x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n),
                           (x0 + (x1 - x0) * (i + 1) / n, y0 + (y1 - y0) * (i + 1) / n)], fill=150, width=2)
        else:
            lan.line([(x0, y0), (x1, y1)], fill=int(70 + 110 * t), width=2 + int(t * 3))
        k = 1 + int(t * 5)
        dots += [(x0 + (x1 - x0) * f, y0 + (y1 - y0) * f, kind[b])
                 for f in ((i + .25 + rnd.random() * .4) / k for i in range(k))]
    for role, kinds in (("accent", ("lan", "net")), ("accent2", ("peer",))):
        d = s.on(role)
        for x, y, k in dots:
            if k in kinds:
                d.ellipse([x - 8, y - 8, x + 8, y + 8], fill=200)
        s.glow(role, 26, 1.6)
    d = s.on("bright")
    for x, y, _ in dots:
        d.ellipse([x - 4, y - 4, x + 4, y + 4], fill=255)
    hole = s.on("bg")  # линия не проходит сквозь значок узла
    for x, y in pos.values():
        hole.ellipse([x - 16, y - 16, x + 16, y + 16], fill=255)
    for role, k in (("dim", "net"), ("accent", "lan"), ("accent2", "peer"), ("bright", "self")):
        d = s.on(role)
        for nid, *_, kk, _, _ in NODES:
            if kk != k:
                continue
            x, y = pos[nid]
            if k == "net":
                d.rectangle([x - 11, y - 11, x + 11, y + 11], outline=255, width=2)
            elif k == "peer":
                d.polygon([(x, y - 15), (x + 15, y), (x, y + 15), (x - 15, y)], outline=255, width=2)
            else:
                d.ellipse([x - 14, y - 14, x + 14, y + 14], outline=255, width=3)
        s.glow(role, 30, 1.8)
    d = s.on("accent")
    x, y = pos["self"]
    for r in (52, 96, 150):
        d.ellipse([x - r, y - r, x + r, y + r], outline=80, width=2)
    names, addrs, me = s.on("fg"), s.on("dim"), s.on("bright")
    me.ellipse([x - 5, y - 5, x + 5, y + 5], fill=255)
    for nid, name, addr, _, _, _ in NODES:
        x, y = pos[nid]
        names.text((x + 28, y - 30), name, font=font(28, True), fill=255)
        addrs.text((x + 28, y + 2), addr, font=font(26), fill=255)
    return s


def hexdump():
    """Дамп своего же текста: слева адрес, байты, справа символы. Строка с сигнатурой подсвечена."""
    s, rnd = Scene(), random.Random(16)
    text = ("\x7fELF hex operator workstation :: recon board :: x-ray :: netmap :: every pixel here is live data. "
            "nothing to see, move along. ").encode()
    size, step = 32, 44
    cw = font(size).getlength("0")
    ox, rows = int(W - 111 * cw) // 2, (H - 160) // step
    adr, dim, fg, acc = s.on("line"), s.on("dim"), s.on("fg"), s.on("accent")
    hot = {rows // 2: (0, 24)}
    for r in range(rows):
        y = 80 + r * step
        fade = 0.25 + 0.75 * math.exp(-((r - rows / 2) / (rows * .28)) ** 2)
        adr.text((ox, y), f"{0x400000 + r * 24:08x}", font=font(size), fill=255)
        for c in range(24):
            b = text[(r - rows // 2) * 24 + c] if 0 <= (r - rows // 2) * 24 + c < len(text) else \
                (0 if rnd.random() < .38 else rnd.randrange(256))
            x = ox + (11 + c * 3 + c // 8) * cw
            lo, hi = hot.get(r, (1, 0))
            layer = acc if lo <= c < hi else (dim if b == 0 or rnd.random() < .7 else fg)
            a = 255 if layer is acc else int((90 if b == 0 else 190) * fade)
            layer.text((x, y), f"{b:02x}", font=font(size), fill=a)
            ch = chr(b) if 33 <= b < 127 else "."
            layer.text((ox + (87 + c) * cw, y), ch, font=font(size), fill=a)
    s.glow("accent", 24, .9)
    return s


def banner():
    """Логотип 0xHEX крупными блоками и строка приглашения."""
    s = Scene()
    d = s.on("line")
    for y in range(0, H, 60):
        d.line([(0, y), (W, y)], fill=60)
    for x in range(0, W, 60):
        d.line([(x, 0), (x, H)], fill=60)
    cell = 60
    x0 = (W // 2 - len(LOGO[0]) * cell // 2) // 60 * 60
    y0 = 11 * 60
    d = s.on("accent")
    for r, row in enumerate(LOGO):
        for c, ch in enumerate(row):
            if ch != " ":
                d.rectangle([x0 + c * cell, y0 + r * cell, x0 + (c + 1) * cell - 5, y0 + (r + 1) * cell - 5], fill=255)
    s.glow("accent", 70, .55)
    s.on("dim").text((x0 - 150, y0 + 4 * cell - 26), "0x", font=font(96, True), fill=255)
    t = s.on("fg")
    t.text((x0, y0 + 6 * cell), "op@hex:~$ whoami", font=font(40), fill=255)
    t.text((x0, y0 + 7 * cell), "operator", font=font(40), fill=170)
    cw = font(40).getlength("0")
    s.on("accent").rectangle([x0 + 9 * cw, y0 + 7 * cell, x0 + 10 * cw, y0 + 7 * cell + 42], fill=255)
    return s


def board():
    """Печатная плата: дорожки под 45° от кристалла в центре к площадкам, часть — «под током»."""
    s, rnd, g = Scene(), random.Random(7), 36
    cx, cy, half = W // 2, H // 2, 7 * g
    cold, hot, pads = s.on("line"), s.on("accent"), s.on("dim")
    ends = []
    for side in range(4):
        for i in range(-6, 7):
            dx, dy = ((1, 0), (0, 1), (-1, 0), (0, -1))[side]
            px, py = cx + dx * half + (i * g if dy else 0), cy + dy * half + (i * g if dx else 0)
            pts = [(px, py)]
            run = (2 + abs(i)) * g
            px, py = px + dx * run, py + dy * run
            pts.append((px, py))
            bend = (3 + abs(i) * 2) * g * (1 if i >= 0 else -1)
            px, py = px + (dx * abs(bend) if dx else bend), py + (dy * abs(bend) if dy else bend)
            pts.append((px, py))
            tail = rnd.randrange(3, 26) * g
            px, py = px + dx * tail, py + dy * tail
            pts.append((px, py))
            live = rnd.random() < .24
            (hot if live else cold).line(pts, fill=220 if live else 255, width=6 if live else 5, joint="curve")
            ends.append((px, py, live))
    for x, y, live in ends:
        (hot if live else pads).ellipse([x - 12, y - 12, x + 12, y + 12], outline=255, width=5)
    s.glow("dim", 20, .5)
    body = s.on("panel")
    body.rectangle([cx - half, cy - half, cx + half, cy + half], fill=255)
    d = s.on("accent")
    d.rectangle([cx - half, cy - half, cx + half, cy + half], outline=255, width=4)
    d.ellipse([cx - half + 24, cy - half + 24, cx - half + 48, cy - half + 48], fill=255)
    c = 22
    lx, ly = cx - len(LOGO[0]) * c // 2, cy - 5 * c // 2 - 20
    for r, row in enumerate(LOGO):
        for k, ch in enumerate(row):
            if ch != " ":
                d.rectangle([lx + k * c, ly + r * c, lx + (k + 1) * c - 2, ly + (r + 1) * c - 2], fill=255)
    s.glow("accent", 50, .5)
    s.on("dim").text((cx, cy + 80), "0x486558  rev A", font=font(28), fill=255, anchor="mm")
    return s


def rain():
    """Дождь шестнадцатеричных цифр: голова столбца яркая, хвост гаснет."""
    s, rnd = Scene(), random.Random(11)
    cw, ch = 32, 40
    dim, acc, head = s.on("accent"), s.on("accent"), s.on("bright")
    f, fb = font(34), font(34, True)
    for x in range(8, W, cw):
        y = rnd.randrange(-20, 30)
        while y < H // ch + 30:
            n = rnd.randrange(10, 34)
            for k in range(n):
                row = y - k
                if 0 <= row <= H // ch:
                    a = int(200 * (1 - k / n) ** 1.6) + 10
                    layer = head if k == 0 else (acc if k < n * .3 else dim)
                    layer.text((x, row * ch), rnd.choice("0123456789abcdef"), font=fb if k == 0 else f,
                               fill=235 if k == 0 else a)
            y += n + rnd.randrange(8, 34)
    s.glow("accent", 22, .9)
    return s


SCENES = {"netmap": netmap, "hexdump": hexdump, "banner": banner, "board": board, "rain": rain}


@functools.lru_cache(None)
def scene(name):
    return SCENES[name]()
