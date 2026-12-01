#!/usr/bin/env python3
"""Спрайты своих пар маскотов AngelOS (не автора angelOS — рисуются здесь кодом) в формате его SpriteRig:
sprites/<имя>/body.png, eyes.png (закрытые глаза поверх тела), mouth.png (открытый рот), части с кадрами
(полоса кадров, движок качает их по angles вокруг pivot) и rig.json.

Пары (свет ↔ тьма): kitsune ↔ onryo, witch ↔ curse, android ↔ virus, mermaid ↔ siren.
Фигура — чиби как у его ангела: голова почти в половину роста, большие глаза. Рисуется в 40×60 «пикселях арта»
и увеличивается вдвое без сглаживания (80×120 — как его тело 79×120), затем обводка контуром.

  python3 pairs/sprites.py OUT_DIR            все восемь
  python3 pairs/sprites.py OUT_DIR --sheet P  ещё и лист для просмотра (рядом с его ангелом и демоницей)
"""
import json
import os
import sys

from PIL import Image, ImageDraw

W, H = 40, 60          # холст фигуры в пикселях арта
SCALE = 2              # → 80 × 120


def hexc(h, a=255):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def shade(c, k):
    """k < 0 — темнее, k > 0 — светлее."""
    r, g, b, a = c
    if k < 0:
        return (int(r * (1 + k)), int(g * (1 + k)), int(b * (1 + k)), a)
    return (int(r + (255 - r) * k), int(g + (255 - g) * k), int(b + (255 - b) * k), a)


class Art:
    def __init__(self, w=W, h=H):
        self.img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.img)

    def rect(self, x0, y0, x1, y1, c):
        self.d.rectangle([x0, y0, x1, y1], fill=c)

    def ell(self, x0, y0, x1, y1, c):
        self.d.ellipse([x0, y0, x1, y1], fill=c)

    def poly(self, pts, c):
        self.d.polygon(pts, fill=c)

    def px(self, x, y, c):
        if 0 <= x < self.img.width and 0 <= y < self.img.height:
            self.img.putpixel((x, y), c)

    def line(self, pts, c, w=1):
        self.d.line(pts, fill=c, width=w)


def outline(img, ink=None):
    """Контур 1 px снаружи — как у его спрайтов: цвет обводки — сильно затемнённый соседний пиксель (не один чёрный),
    так волосы обведены тёмным цветом волос, кожа — тёплым коричневым."""
    src = img.copy()
    px = src.load()
    out = img.load()
    w, h = img.size
    for y in range(h):
        for x in range(w):
            if px[x, y][3] > 0:
                continue
            for dx, dy in ((0, 1), (1, 0), (-1, 0), (0, -1)):
                xx, yy = x + dx, y + dy
                if 0 <= xx < w and 0 <= yy < h and px[xx, yy][3] > 0:
                    r, g, b, _ = px[xx, yy]
                    out[x, y] = (int(r * 0.32), int(g * 0.28), int(b * 0.34), 255) if ink is None else ink
                    break
    return img


def up(img, k=SCALE):
    return img.resize((img.width * k, img.height * k), Image.NEAREST)


# ── фигура ─────────────────────────────────────────────────────────────────

def figure(p, extra_back=None, extra_front=None, legs=True):
    """Чиби-фигура: p — палитра {skin, hair, hair2, eye, dress, dress2, trim, shoe, blush, sash, long}.
    Голова — почти половина роста, глаза — крупные с бликами, волосы — прядями с бликом, платье — А-силуэт со
    складками и рукавами-фонариками. Возвращает (тело, закрытые глаза, открытый рот) — 40×60 каждое."""
    a = Art()
    skin = hexc(p["skin"])
    sk2, sk3 = shade(skin, -0.1), shade(skin, -0.22)
    hair, hair2 = hexc(p["hair"]), hexc(p.get("hair2", p["hair"]))
    hairHi = shade(hair, 0.35)
    dress, dress2 = hexc(p["dress"]), hexc(p.get("dress2", p["dress"]))
    dressSh = shade(dress, -0.16)
    trim = hexc(p.get("trim", "#ffffff"))
    shoe = hexc(p.get("shoe", p.get("dress2", p["dress"])))
    if extra_back:
        extra_back(a)
    # волосы сзади: мягкий силуэт, к концам — пряди
    long = p.get("long", True)
    a.ell(6, 4, 33, 31, hair2)
    if long:
        a.poly([(7, 18), (32, 18), (33, 36), (30, 40), (27, 37), (24, 41), (20, 38), (16, 41), (12, 37), (9, 40), (6, 36)], hair2)
    # ноги в чулках и туфли
    if legs:
        a.rect(15, 47, 18, 55, sk2)
        a.rect(21, 47, 24, 55, sk2)
        a.rect(15, 47, 15, 55, sk3)
        a.rect(21, 47, 21, 55, sk3)
        a.ell(13, 54, 19, 58, shoe)
        a.ell(20, 54, 26, 58, shoe)
        a.px(15, 55, shade(shoe, 0.45))
        a.px(22, 55, shade(shoe, 0.45))
    # платье: А-силуэт, складки, подол с отделкой
    a.poly([(15, 31), (24, 31), (31, 48), (8, 48)], dress)
    for x0, x1 in ((12, 14), (18, 19), (25, 27)):
        a.line([(19, 35), (x0 if x0 < 19 else x1, 47)], dressSh)
    a.poly([(8, 45), (31, 45), (32, 48), (7, 48)], dress2)
    a.line([(8, 45), (31, 45)], shade(dress2, 0.25))
    a.rect(15, 31, 24, 34, dress)
    a.rect(15, 33, 24, 34, dressSh)
    # рукава-фонарики и руки
    for x0 in (10, 25):
        a.ell(x0, 30, x0 + 5, 36, dress)
        a.ell(x0 + 1, 34, x0 + 4, 36, dressSh)
        a.rect(x0 + 1, 36, x0 + 3, 41, skin)
        a.rect(x0 + 1, 40, x0 + 3, 41, sk2)
    # воротник и бант
    a.poly([(16, 30), (19, 33), (20, 33), (23, 30), (23, 31), (20, 34), (19, 34), (16, 31)], trim)
    if p.get("sash"):
        sash = hexc(p["sash"])
        a.rect(13, 38, 26, 39, sash)
        a.poly([(17, 37), (19, 39), (17, 41)], sash)
        a.poly([(22, 37), (20, 39), (22, 41)], sash)
        a.rect(19, 38, 20, 40, shade(sash, -0.25))
    # шея и голова: тень от подбородка, щёки
    a.rect(18, 27, 21, 30, sk2)
    a.ell(9, 7, 30, 29, skin)
    a.ell(9, 7, 13, 26, sk2)
    # чёлка: пряди с бликом
    a.poly([(8, 16), (10, 8), (15, 4), (20, 3), (25, 4), (30, 8), (31, 16), (29, 13), (27, 17), (25, 12), (22, 16),
            (20, 11), (18, 16), (15, 12), (13, 17), (11, 13)], hair)
    a.line([(13, 7), (17, 5), (22, 5)], hairHi)
    a.px(26, 7, hairHi)
    # боковые пряди, сужаются книзу
    a.poly([(8, 13), (12, 13), (12, 24), (10, 29), (8, 26)], hair)
    a.poly([(27, 13), (31, 13), (31, 26), (29, 29), (27, 24)], hair)
    a.line([(9, 16), (9, 24)], hair2)
    a.line([(30, 16), (30, 24)], hair2)
    # глаза: ресница, радужка с градиентом, два блика
    eye = hexc(p["eye"])
    for ex in (13, 22):
        a.rect(ex, 16, ex + 4, 16, shade(hair2, -0.55))
        a.px(ex - 1 if ex < 20 else ex + 5, 17, shade(hair2, -0.55))
        a.rect(ex, 17, ex + 4, 22, (255, 255, 255, 255))
        a.rect(ex + 1, 17, ex + 4, 22, shade(eye, -0.35))
        a.rect(ex + 1, 19, ex + 4, 22, eye)
        a.rect(ex + 1, 21, ex + 4, 22, shade(eye, 0.3))
        a.rect(ex + 2, 18, ex + 3, 20, shade(eye, -0.6))
        a.px(ex + 1, 18, (255, 255, 255, 255))
        a.px(ex + 3, 21, (255, 255, 255, 255))
    # брови-чёрточки, румянец, рот
    blush = hexc(p.get("blush", "#ff8fb0"))
    a.rect(11, 23, 13, 23, blush)
    a.rect(26, 23, 28, 23, blush)
    a.px(12, 24, shade(blush, -0.1))
    a.px(27, 24, shade(blush, -0.1))
    a.px(19, 25, shade(skin, -0.45))
    a.px(20, 25, shade(skin, -0.45))
    if extra_front:
        extra_front(a)
    body = a.img
    # закрытые глаза: кожа и дуга ресниц
    e = Art()
    for ex in (13, 22):
        e.rect(ex, 16, ex + 4, 22, skin)
        e.line([(ex, 20), (ex + 1, 21), (ex + 3, 21), (ex + 4, 20)], shade(hair2, -0.55))
    # открытый рот
    m = Art()
    m.ell(18, 24, 21, 27, shade(skin, -0.6))
    m.rect(19, 26, 20, 26, hexc("#ff6f8f"))
    return body, e.img, m.img


def strip(frames):
    """Полоса кадров слева направо."""
    w, h = frames[0].size
    s = Image.new("RGBA", (w * len(frames), h), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        s.paste(f, (i * w, 0))
    return s


# ── персонажи ──────────────────────────────────────────────────────────────

def kitsune(dark=False):
    """Кицунэ — лисица-мико: рыжие волосы, лисьи уши, красно-белое кимоно, хвосты-веер (часть tail).
    Онрё — её тёмная сторона: чёрные волосы до пола, белое кимоно мертвеца, бледная кожа, синий огонь."""
    if not dark:
        p = {"skin": "#ffe3cf", "hair": "#f08a3a", "hair2": "#d96a22", "eye": "#c2492c", "dress": "#fbf4ec",
             "dress2": "#d8263c", "trim": "#d8263c", "shoe": "#3a2a2a", "sash": "#d8263c", "blush": "#ff8a7a"}
        ear, ear2 = hexc("#f08a3a"), hexc("#fff1e4")
    else:
        p = {"skin": "#e6ecef", "hair": "#14141c", "hair2": "#0b0b12", "eye": "#5ad0ff", "dress": "#eef2f4",
             "dress2": "#c9d3d9", "trim": "#9fb0bb", "shoe": "#c9d3d9", "blush": "#c7d4dc"}
        ear, ear2 = None, None

    def front(a):
        if ear:
            for x0 in (10, 24):
                a.poly([(x0, 10), (x0 + 3, 1), (x0 + 6, 9)], ear)
                a.poly([(x0 + 2, 8), (x0 + 3, 4), (x0 + 4, 8)], ear2)
        else:
            # онрё: волосы закрывают пол-лица и висят до пола
            a.poly([(9, 8), (20, 5), (19, 26), (13, 30), (9, 27)], hexc(p["hair"]))
            a.rect(8, 26, 11, 56, hexc(p["hair2"]))
            a.rect(28, 26, 31, 54, hexc(p["hair2"]))
            # повязка-треугольник мертвеца
            a.poly([(17, 7), (22, 7), (19, 10)], hexc("#ffffff"))
    body, eyes, mouth = figure(p, extra_front=front)
    # часть: хвосты (кицунэ) / блуждающий огонь (онрё)
    t = Art(30, 26)
    if not dark:
        fox, tip = hexc("#f08a3a"), hexc("#fff1e4")
        for (y0, y1, x1) in ((2, 9, 27), (8, 15, 29), (14, 21, 26)):
            t.ell(2, y0, x1, y1, fox)
            t.ell(x1 - 7, y0, x1, y1, tip)
            t.line([(4, (y0 + y1) // 2), (x1 - 9, (y0 + y1) // 2 - 1)], shade(fox, 0.25))
        part = {"name": "tail", "img": t.img, "x": 25, "y": 27, "pivot": [2.0, 12.0], "angles": [14, 18, 22, 18, 14], "every": 2, "under": True}
    else:
        t.ell(6, 6, 18, 20, hexc("#3a8dff", 200))
        t.ell(9, 2, 15, 12, hexc("#7fd0ff", 230))
        t.ell(10, 10, 14, 16, hexc("#e8f8ff"))
        part = {"name": "wisp", "img": t.img, "x": 28, "y": 22, "pivot": [12.0, 20.0], "angles": [-8, -3, 2, -3, -8], "every": 3, "under": False}
    return body, eyes, mouth, part, p


def witch(dark=False):
    """Ведьмочка — фиолетовая шляпа, мантия, зелёные глаза; часть — плащ. Проклятие — ядовитая: тёмно-зелёный,
    череп на шляпе, светящиеся глаза; плащ рваный."""
    if not dark:
        p = {"skin": "#ffe6d6", "hair": "#7b4fc9", "hair2": "#5e36a6", "eye": "#3fae6a", "dress": "#3a2a5c",
             "dress2": "#7b4fc9", "trim": "#ffd84a", "shoe": "#2a1e3a", "sash": "#ffd84a"}
        hat, band = hexc("#3a2a5c"), hexc("#ffd84a")
        cape = hexc("#5e36a6")
    else:
        p = {"skin": "#d9e6c8", "hair": "#1b3a24", "hair2": "#10241a", "eye": "#b6ff3a", "dress": "#14201a",
             "dress2": "#2f5a2e", "trim": "#b6ff3a", "shoe": "#0c140f", "sash": "#b6ff3a", "blush": "#9ad07a"}
        hat, band = hexc("#14201a"), hexc("#b6ff3a")
        cape = hexc("#1f3a22")

    def front(a):
        a.poly([(4, 11), (35, 11), (27, 7), (22, 0), (17, 6), (12, 7)], hat)
        a.rect(12, 8, 27, 10, band)
        if dark:
            a.ell(18, 3, 21, 6, hexc("#e8f0d8"))
            a.px(19, 4, hat)
            a.px(20, 4, hat)
    body, eyes, mouth = figure(p, extra_front=front)
    c = Art(14, 22)
    c.poly([(0, 0), (6, 0), (13, 18), (10, 21), (7, 18), (4, 21), (0, 17)], cape)
    c.line([(2, 2), (8, 17)], shade(cape, 0.22))
    if dark:
        for x in (1, 6, 10):
            c.poly([(x, 21), (x + 2, 16), (x + 3, 21)], (0, 0, 0, 0))
    part = {"name": "cape", "img": c.img, "x": 27, "y": 29, "pivot": [1.0, 1.0], "angles": [0, 4, 8, 4, 0], "every": 2, "under": True}
    return body, eyes, mouth, part, p


def android(dark=False):
    """Андроид — серебряные волосы, визор, комбинезон с голубыми линиями; часть — реактивные крылышки.
    Вирус — сбой: чёрно-красный, разорванный визор, глитч-полосы; крылья с битыми пикселями."""
    if not dark:
        p = {"skin": "#f3f0f7", "hair": "#c8d2e6", "hair2": "#9aa8c4", "eye": "#3fd0ff", "dress": "#e9edf6",
             "dress2": "#3fd0ff", "trim": "#3fd0ff", "shoe": "#6b7894", "sash": "#ff6ec2", "blush": "#ffb3d9"}
        wing = hexc("#9aa8c4")
        glow = hexc("#3fd0ff")
    else:
        p = {"skin": "#d8d2dc", "hair": "#2a2630", "hair2": "#17141c", "eye": "#ff2a3a", "dress": "#1f1b26",
             "dress2": "#ff2a3a", "trim": "#ff2a3a", "shoe": "#17141c", "sash": "#3fff8a", "blush": "#a06a7a"}
        wing = hexc("#2a2630")
        glow = hexc("#ff2a3a")

    def front(a):
        # антенны-наушники
        a.rect(8, 15, 10, 21, hexc(p["dress2"]))
        a.rect(29, 15, 31, 21, hexc(p["dress2"]))
        a.rect(9, 7, 9, 14, hexc(p["hair2"]))
        a.px(9, 6, glow)
        a.rect(30, 7, 30, 14, hexc(p["hair2"]))
        a.px(30, 6, glow)
        if dark:
            for y in (13, 26, 40):  # глитч-полосы
                a.rect(7, y, 33, y, (255, 42, 58, 160))
            a.rect(13, 16, 26, 16, hexc("#ff2a3a"))
    body, eyes, mouth = figure(p, extra_front=front)

    def wing_img(flip):
        w = Art(22, 20)
        w.poly([(21, 10), (2, 2), (6, 9), (0, 12), (8, 14), (21, 14)], wing)
        w.rect(4, 11, 19, 11, glow)
        if dark:
            for (x, y) in ((5, 4), (9, 6), (13, 12), (3, 12)):
                w.rect(x, y, x + 1, y + 1, (0, 0, 0, 0))
        img = w.img
        return img.transpose(Image.FLIP_LEFT_RIGHT) if flip else img
    parts = [
        {"name": "wing_left", "img": wing_img(False), "x": 0, "y": 30, "pivot": [21.0, 12.0], "angles": [8, 4, 0, -4, -8], "every": 1, "under": True},
        {"name": "wing_right", "img": wing_img(True), "x": 31, "y": 30, "pivot": [1.0, 12.0], "angles": [-8, -4, 0, 4, 8], "every": 1, "under": True},
    ]
    return body, eyes, mouth, parts, p


def mermaid(dark=False):
    """Русалка — бирюзовые волосы, ракушки, жемчуг; вместо ног — хвост (часть, машет). Сирена — глубина:
    тёмно-синяя, светящиеся глаза и фонарь удильщика над головой, хвост с плавником-шипами."""
    if not dark:
        p = {"skin": "#ffe6dc", "hair": "#2fc4c0", "hair2": "#1f9a9c", "eye": "#2a6fd6", "dress": "#ff8fa8",
             "dress2": "#ff6f8f", "trim": "#fff0f4", "blush": "#ff9fb0"}
        tail, fin = hexc("#2fa6c8"), hexc("#7fe0e6")
    else:
        p = {"skin": "#b9c8dc", "hair": "#13234a", "hair2": "#0a142e", "eye": "#7fffe0", "dress": "#1a2e5a",
             "dress2": "#0f1c3a", "trim": "#7fffe0", "blush": "#7a8fb0"}
        tail, fin = hexc("#14284f"), hexc("#3a6fa0")

    def front(a):
        # ракушки / чешуйки на лифе
        a.ell(14, 31, 18, 35, hexc(p["trim"]))
        a.ell(21, 31, 25, 35, hexc(p["trim"]))
        if dark:
            # фонарь удильщика
            a.line([(19, 6), (23, 1), (28, 0)], hexc("#3a6fa0"))
            a.ell(27, -1, 31, 3, hexc("#7fffe0"))
        else:
            a.ell(18, 2, 21, 5, hexc("#fff0f4"))
    body, eyes, mouth = figure(p, extra_front=front, legs=False)
    t = Art(26, 17)
    t.poly([(3, 0), (22, 0), (20, 6), (16, 11), (13, 12), (10, 11), (6, 6)], tail)
    for y, x0, x1 in ((2, 6, 19), (5, 8, 17), (8, 10, 15)):
        for x in range(x0, x1, 3):
            t.px(x, y, shade(tail, 0.3))
            t.px(x + 1, y + 1, shade(tail, -0.2))
    t.poly([(13, 11), (3, 16), (8, 16), (13, 13), (18, 16), (23, 16)], fin)
    t.line([(13, 12), (6, 16)], shade(fin, -0.2))
    t.line([(13, 12), (20, 16)], shade(fin, -0.2))
    part = {"name": "tail", "img": t.img, "x": 7, "y": 43, "pivot": [13.0, 1.0], "angles": [-6, -3, 0, 3, 6], "every": 2, "under": False}
    return body, eyes, mouth, part, p


PAIRS = {
    "kitsune": (kitsune, False), "onryo": (kitsune, True),
    "witch": (witch, False), "curse": (witch, True),
    "android": (android, False), "virus": (android, True),
    "mermaid": (mermaid, False), "siren": (mermaid, True),
}


def build(name, out):
    fn, dark = PAIRS[name]
    body, eyes, mouth, parts, p = fn(dark)
    parts = parts if isinstance(parts, list) else [parts]
    ink = None  # обводка — от соседнего цвета (outline)
    # общий холст: фигура + части (под ней), обводка всего вместе — потом режем обратно
    d = os.path.join(out, name)
    os.makedirs(d, exist_ok=True)
    pad = 12  # место для частей по бокам
    cw, ch = W + pad * 2, H
    body_o = outline(Image.alpha_composite(Image.new("RGBA", (W, H)), body), ink)
    up(body_o).save(os.path.join(d, "body.png"))
    up(eyes).save(os.path.join(d, "eyes.png"))
    up(mouth).save(os.path.join(d, "mouth.png"))
    rig = {"size": [cw * SCALE, ch * SCALE], "body": {"x": pad * SCALE, "y": 0, "w": W * SCALE, "h": H * SCALE},
           "parts": {}, "cheeks": {"k": 1, "at": [[12 * SCALE, 22 * SCALE], [26 * SCALE, 22 * SCALE]]}}
    for prt in parts:
        img = outline(prt["img"].copy(), ink)
        frames = [up(img)] * 5
        strip(frames).save(os.path.join(d, prt["name"] + ".png"))
        rig["parts"][prt["name"]] = {
            "x": (prt["x"] + (pad if prt["name"] != "wing_left" else 0)) * SCALE - (0 if prt["name"] != "wing_left" else 0),
            "y": prt["y"] * SCALE, "w": img.width * SCALE, "h": img.height * SCALE, "frames": 5, "every": prt["every"],
            "angles": prt["angles"], "pivot": [prt["pivot"][0] * SCALE, prt["pivot"][1] * SCALE], "under": prt["under"]}
    with open(os.path.join(d, "rig.json"), "w") as f:
        json.dump(rig, f, indent=1)
    return d


def composite(d):
    """Рисунок по rig.json (как SpriteRig: части под телом / над ним, средний кадр) — для листа."""
    rig = json.load(open(os.path.join(d, "rig.json")))
    c = Image.new("RGBA", tuple(rig["size"]), (0, 0, 0, 0))
    body = Image.open(os.path.join(d, "body.png"))
    for under in (True, False):
        if not under:
            c.alpha_composite(body, (rig["body"]["x"], rig["body"]["y"]))
        for name, pr in rig["parts"].items():
            if pr.get("under", False) != under:
                continue
            s = Image.open(os.path.join(d, name + ".png"))
            f = s.crop((2 * pr["w"], 0, 3 * pr["w"], pr["h"]))
            c.alpha_composite(f, (pr["x"], pr["y"]))
    return c


def sheet(out, path, his=None):
    tiles = []
    if his:
        for who in ("angel", "demon"):
            b = Image.open(os.path.join(his, who, "body.png"))
            tiles.append((who + " (его)", b))
    for name in PAIRS:
        tiles.append((name, composite(os.path.join(out, name))))
    cell = 200
    sh = Image.new("RGB", (cell * 5, (cell + 20) * ((len(tiles) + 4) // 5)), (36, 26, 48))
    dr = ImageDraw.Draw(sh)
    for i, (label, im) in enumerate(tiles):
        x, y = (i % 5) * cell, (i // 5) * (cell + 20)
        im2 = im.copy()
        im2.thumbnail((cell - 10, cell - 10), Image.NEAREST)
        sh.paste(im2, (x + (cell - im2.width) // 2, y + (cell - im2.height) // 2), im2)
        dr.text((x + 6, y + cell + 2), label, fill=(240, 220, 240))
    sh = sh.resize((sh.width * 2, sh.height * 2), Image.NEAREST)
    sh.save(path)


if __name__ == "__main__":
    out = sys.argv[1]
    for n in PAIRS:
        build(n, out)
    if "--sheet" in sys.argv:
        here = os.path.dirname(os.path.abspath(__file__))
        sheet(out, sys.argv[sys.argv.index("--sheet") + 1],
              os.path.join(here, "..", "shell", "modules", "y2k", "sprites"))
