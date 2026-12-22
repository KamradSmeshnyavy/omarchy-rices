#!/usr/bin/python3
"""Картинки загрузки райса HEX: заставка Plymouth и фон меню Limine в цветах и шрифте профиля.

  boot.py plymouth КАТАЛОГ [профиль]            картинки заставки (два размера: 1- и 2-) и цвета для hex.script
  boot.py limine КАТАЛОГ ШИРИНА ВЫСОТА [профиль]   limine-wall.png; печатает «margin=… scale=…» (вид терминала меню)
  boot.py roles [профиль]                       роли профиля (JSON)

Профиль — имя темы без «hex-»; без него — текущая тема, а если она не HEX — blackarch.
"""
import functools
import json
import os
import random
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.realpath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
import hexart  # noqa: E402

LOGO = [r.ljust(17) for r in hexart.LOGO]
STEPS = 18          # кадров расшифровки логотипа: 0 — помехи, STEPS-1 — готов
SIZES = {"VT323 HEX": 19, "Departure Mono": 11 * 1.5}


def theme(name=None):
    home = os.path.expanduser("~")
    paths = [f"{home}/.config/omarchy/themes/hex-{name}/hex.json"] if name else \
        [f"{home}/.local/state/omarchy/current/theme/hex.json", f"{home}/.config/omarchy/themes/hex-blackarch/hex.json"]
    for p in paths:
        try:
            return json.load(open(p))
        except (OSError, ValueError):
            continue
    sys.exit("нет темы HEX: " + ", ".join(paths))


def rgb(c, a=None):
    v = tuple(int(c[i:i + 2], 16) for i in (1, 3, 5))
    return v if a is None else v + (a,)


@functools.lru_cache(None)
def fontfile(family, bold=False):
    out = subprocess.run(["fc-match", "-f", "%{family}|%{file}", f"{family}:bold" if bold else family],
                         capture_output=True, text=True).stdout
    fam, _, path = out.partition("|")
    return path if family in fam.split(",") else None


@functools.lru_cache(None)
def font(family, size, bold=False):
    path = fontfile(family, bold) or fontfile(family) or fontfile("DotMatrix Term", bold)
    return ImageFont.truetype(path, size) if path else hexart.font(size, bold)


class Kit:
    """Шрифт профиля в одном из размеров: клетка cw × rh, как в терминале."""

    def __init__(self, t, unit):
        self.r, self.u = t["roles"], unit
        self.family = (t.get("look") or {}).get("font") or "DotMatrix Term"
        self.size = round(SIZES.get(self.family, 16) * unit)
        self.cw = font(self.family, self.size).getlength("0" * 20) / 20
        self.rh = self.size + 6 * unit

    def draw(self, d, x, y, s, role, bold=False, size=None, alpha=255):
        size = size or self.size
        d.text((x, y + (self.rh - 6 * self.u) / 2), s, font=font(self.family, size, bold), fill=rgb(self.r[role], alpha), anchor="lm")
        return x + font(self.family, size, bold).getlength(s)

    def text(self, parts, pad=0):
        """Строка из кусков (текст, роль, жирный) — прозрачная картинка."""
        w = sum(font(self.family, self.size, b).getlength(s) for s, _, b in parts)
        im = Image.new("RGBA", (int(w + 2 * pad) + 2, int(self.rh)), (0, 0, 0, 0))
        d, x = ImageDraw.Draw(im), pad
        for s, role, b in parts:
            x = self.draw(d, x, 0, s, role, b)
        return im

    def frame(self, d, box, title, tag, role="accent", ink="bright"):
        """Окно терминала с надписями в верхней кромке."""
        x0, y0, x1, y1 = box
        d.rectangle(box, fill=rgb(self.r["bg"], 246), outline=rgb(self.r[role]), width=self.u)
        for s, c, right in ((title, ink, False), (tag, "dim", True)):
            w = font(self.family, self.size).getlength(s)
            x = x1 - w - 3 * self.cw if right else x0 + 3 * self.cw
            d.rectangle([x - self.cw, y0 - self.u, x + w + self.cw, y0 + 2 * self.u], fill=rgb(self.r["bg"]))
            self.draw(d, x, y0 - (self.rh - 6 * self.u) / 2, s, c)


def logo(kit, k, seed, cell):
    """HEX из пар цифр (как часы на экране блокировки): столбцы левее k готовы, правее — помехи."""
    rnd, size = random.Random(seed), round(kit.size * cell)
    f = font(kit.family, size, True)
    w, h = f.getlength("00"), size * 1.3
    im = Image.new("RGBA", (int(w * 17) + 2, int(h * 5) + 2), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    lead = k / (STEPS - 1) * 17
    for y, row in enumerate(LOGO):
        for x, ch in enumerate(row):
            ready = x < lead
            on = ch != " " if ready else rnd.random() < .34
            if not on:
                continue
            role = "accent" if ready else "dim"
            if ready:
                d.rectangle([x * w, y * h, (x + 1) * w - 1, (y + 1) * h - 1], fill=rgb(kit.r["accent"], 66))
            # готовые цифры — 48 45 58, то есть «HEX» в ASCII
            s = ("48", "45", "58")[min(2, x // 6)] if ready else f"{rnd.randrange(256):02x}"
            d.text((x * w + w / 2, y * h + h / 2), s, font=f, fill=rgb(kit.r[role], 255 if ready else 150), anchor="mm")
    return im


def backdrop(t, W, H, box, power):
    """Дамп памяти (обои hexdump), гаснущий к середине — под текст."""
    sc = hexart.scene("hexdump")
    im = hexart.paint(sc, {**t["roles"], "accent": t["roles"]["dim"], "fg": t["roles"]["dim"]}).resize((W, H), Image.LANCZOS)
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    d = np.hypot((xx / W - .5) / box[0], (yy / H - .5) / box[1])
    a = np.clip((d - .8) / 1.0, 0, 1)[..., None] * power
    bg = np.array(rgb(t["roles"]["bg"]), np.float32)
    return Image.fromarray(np.uint8(np.clip(bg + (np.asarray(im, np.float32) - bg) * a + .5, 0, 255)))


def slim(im, path, n=32):
    im.quantize(n, dither=Image.Dither.NONE).save(path, optimize=True)


def plymouth(out, name=None):
    t = theme(name)
    r = t["roles"]
    os.makedirs(out, exist_ok=True)
    slim(backdrop(t, 2880, 1800, (.30, .36), .9), f"{out}/bg.png")
    for u in (1, 2):
        kit, p = Kit(t, u), f"{out}/{u}-"
        for k in range(STEPS):
            for v in (0, 1):
                logo(kit, k, k * 10 + v, 1.5).save(f"{p}logo-{k}-{v}.png", optimize=True)
                if k == STEPS - 1:
                    break
        lines = {"on": [("#", "accent", True)], "off": [("-", "line", False)], "open": [("[", "dim", False)], "close": [("]", "dim", False)],
                 "star": [("*", "bright", False)], "caps": [("CAPS LOCK", "warn", True)],
                 "denied": [("No key available with this passphrase.", "alert", False)],
                 "wait": [("enter ", "fg", False), ("unlock", "dim", False)], "check": [("verifying...", "warn", False)],
                 "down": [("Power down.", "fg", False)], "again": [("Restarting system.", "fg", False)]}
        for n, parts in lines.items():
            kit.text(parts).save(f"{p}{n}.png", optimize=True)
        cur = Image.new("RGBA", (round(kit.cw), kit.size + 2 * u), rgb(r["accent"], 255))
        cur.save(f"{p}cursor.png")
        for n, role in (("gate", "accent"), ("gate-denied", "alert")):
            w, h = round(kit.cw * 64), round(kit.rh * 7)
            im = Image.new("RGBA", (w, h + kit.rh), (0, 0, 0, 0))
            d = ImageDraw.Draw(im)
            kit.frame(d, (0, kit.rh // 2, w - 1, h + kit.rh // 2 - 1), "DISK LOCKED" if role == "accent" else "ACCESS DENIED", "tty1", role, "bright" if role == "accent" else "alert")
            y = kit.rh * 1.7
            kit.draw(d, 3 * kit.cw, y, "The root filesystem is encrypted.", "dim")
            kit.draw(d, 3 * kit.cw, y + kit.rh * 1.5, "Passphrase:", "fg")
            im.save(f"{p}{n}.png", optimize=True)
    # геометрия и цвета для hex.script
    k1, k2 = Kit(t, 1), Kit(t, 2)
    f = lambda c: ", ".join(f"{v / 255:.3f}" for v in rgb(r[c]))
    src = open(os.path.join(HERE, "hex.script")).read()
    for a, b in {"@BG@": f("bg"), "@DIM@": f("dim"), "@FG@": f("fg"), "@STEPS@": str(STEPS),
                 "@CW1@": f"{k1.cw:.2f}", "@CW2@": f"{k2.cw:.2f}", "@RH1@": str(round(k1.rh)), "@RH2@": str(round(k2.rh))}.items():
        assert a in src, a
        src = src.replace(a, b)
    open(f"{out}/hex.script", "w").write(src)
    conf = open(os.path.join(HERE, "hex.plymouth")).read().replace("@BGHEX@", r["bg"][1:])
    open(f"{out}/hex.plymouth", "w").write(conf)


def limine(out, W, H, name=None):
    t = theme(name)
    r = t["roles"]
    os.makedirs(out, exist_ok=True)
    u = 2 if W >= 2560 else 1
    # терминал Limine — прямоугольник с одинаковым отступом со всех сторон; окно вокруг него рисуется здесь
    margin = round(min(W * .20, (H - 21 * 16 * u) / 2))
    kit = Kit(t, u)
    im = backdrop(t, W, H, (.40, .40), .95).convert("RGB")
    d = ImageDraw.Draw(im, "RGBA")
    mark = logo(kit, STEPS - 1, 0, .95)
    pad, foot = 18 * u, round(kit.rh * 1.6)
    head = mark.height + round(kit.rh * 1.8)
    x0, y0, x1, y1 = margin - pad, margin - pad - head, W - margin + pad, H - margin + pad + foot
    kit.frame(d, (x0, y0, x1, y1), "BOOT LOADER", "limine")
    lx, ly = x0 + round(3 * kit.cw), y0 + round(kit.rh * .95)
    im.paste(mark, (lx, ly), mark)
    tx, mid = lx + mark.width + 3 * kit.cw, ly + mark.height / 2 - kit.rh * 1.5
    kit.draw(d, tx, mid, "hex:/boot$ ", "ok", True)
    kit.draw(d, tx + 11 * kit.cw, mid, "ls EFI/Linux", "bright")
    kit.draw(d, tx, mid + kit.rh, "choose what to start", "fg")
    kit.draw(d, tx, mid + kit.rh * 2, "snapshots are inside the system entry", "dim")
    ly = margin - pad // 2
    d.line([x0 + 2 * kit.cw, ly, x1 - 2 * kit.cw, ly], fill=rgb(r["line"]), width=u)
    x, y = x0 + 3 * kit.cw, y1 - kit.rh * 1.35
    for key, what in (("enter", "boot"), ("up/down", "choose"), ("e", "edit"), ("c", "console")):
        x = kit.draw(d, x, y, key + " ", "fg")
        x = kit.draw(d, x, y, what, "dim") + 3 * kit.cw
    slim(im, f"{out}/limine-wall.png", 64)
    print(f"margin={margin} scale={u}x{u}")


def main():
    a = sys.argv[1:]
    if a[:1] == ["plymouth"] and len(a) in (2, 3):
        plymouth(a[1], *a[2:])
    elif a[:1] == ["limine"] and len(a) in (4, 5):
        limine(a[1], int(a[2]), int(a[3]), *a[4:])
    elif a[:1] == ["roles"]:
        print(json.dumps(theme(*a[1:2])["roles"]))
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main()
