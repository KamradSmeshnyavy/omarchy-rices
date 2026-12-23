"""preview.jpg темы — для выбора тем: у всех схем Caelestia обои одни, и по картинке обоев их не различить.

Рисует её рабочий стол цветами схемы: рамка с баром слева, дашборд из верхнего края, терминал. Обои — 0-original.*
этой темы, поэтому preview.jpg в git не входит (.gitignore), его собирает build.py.
"""
import glob
import os

from PIL import Image, ImageDraw, ImageFont

W, H, S = 960, 600, 2   # размер картинки и запас на сглаживание
FONTS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "shell/assets/fonts")


def font(name, size, **axes):
    f = ImageFont.truetype(os.path.join(FONTS, name), int(size * S))
    if axes:
        f.set_variation_by_axes([axes.get(a["name"].decode() if isinstance(a["name"], bytes) else a["name"], a["default"])
                                 for a in f.get_variation_axes()])
    return f


def draw(c, out_dir, picture=None):
    wall = [picture] if picture else glob.glob(os.path.join(out_dir, "backgrounds", "0-original.*"))
    img = Image.new("RGB", (W * S, H * S), c["surfaceContainerHighest"])
    if wall:
        pic = Image.open(wall[0]).convert("RGB")
        k = max(W * S / pic.width, H * S / pic.height)
        pic = pic.resize((round(pic.width * k), round(pic.height * k)), Image.LANCZOS)
        x, y = (pic.width - W * S) // 2, (pic.height - H * S) // 2
        img.paste(pic.crop((x, y, x + W * S, y + H * S)))
    d = ImageDraw.Draw(img)

    def box(x, y, w, h, r, fill, **k):
        d.rounded_rectangle((x * S, y * S, (x + w) * S - 1, (y + h) * S - 1), r * S, fill=fill, **k)

    def dot(x, y, r, fill):
        d.ellipse(((x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S), fill=fill)

    def text(x, y, s, f, fill, anchor="mm"):
        d.text((x * S, y * S), s, font=f, fill=fill, anchor=anchor)

    # рамка: всё, кроме скруглённого окна
    bar, edge = 62, 14
    mask = Image.new("L", img.size, 255)
    ImageDraw.Draw(mask).rounded_rectangle((bar * S, edge * S, (W - edge) * S, (H - edge) * S), 30 * S, fill=0)
    img.paste(Image.new("RGB", img.size, c["surface"]), (0, 0), mask)

    # дашборд, вытекающий из верхнего края
    dx, dw, dh = 262, 500, 236
    box(dx, -30, dw, dh + 30, 30, c["surface"])
    for side in (-1, 1):     # вогнутые плечи у края рамки
        x0 = dx if side < 0 else dx + dw
        r = 22
        shoulder = Image.new("L", (r * S, r * S), 255)
        cx = 0 if side < 0 else r
        ImageDraw.Draw(shoulder).ellipse(((cx - r) * S, 0, (cx + r) * S, 2 * r * S), fill=0)
        img.paste(Image.new("RGB", shoulder.size, c["surface"]), ((x0 - (r if side < 0 else 0)) * S, edge * S), shoulder)
    card = c["surfaceContainer"]
    big = font("Rubik.ttf", 64)
    box(dx + 18, 26, 118, 192, 26, card)
    text(dx + 77, 88, "12", big, c["primary"])
    text(dx + 77, 156, "45", big, c["secondary"])
    box(dx + 148, 26, 206, 90, 26, card)
    for i, (role, k) in enumerate((("primary", .78), ("secondary", .52), ("tertiary", .64))):
        y = 46 + i * 20
        box(dx + 166, y, 170, 10, 5, c["surfaceContainerHighest"])
        box(dx + 166, y, int(170 * k), 10, 5, c[role])
    box(dx + 148, 128, 206, 90, 26, card)
    for i, role in enumerate(("primaryContainer", "secondaryContainer", "tertiaryContainer")):
        box(dx + 164 + i * 60, 145, 54, 56, 18 if i else 27, c[role])
    box(dx + 366, 26, 116, 192, 26, card)
    dot(dx + 424, 92, 40, c["primary"])
    dot(dx + 424, 92, 31, c["surfaceContainerHigh"])
    box(dx + 388, 152, 72, 9, 4, c["onSurface"])
    box(dx + 398, 170, 52, 7, 3, c["outline"])
    box(dx + 398, 188, 52, 16, 8, c["primary"])

    # терминал с цветами term1…6
    tx, ty, tw, th = 110, 300, 400, 238
    box(tx, ty, tw, th, 22, c["surface"], outline=c["primary"], width=2 * S)
    lines = ((("term4", 40), ("onSurface", 96)), (("term5", 62), ("term2", 120), ("onSurface", 50)),
             (("term3", 88), ("term6", 70)), (("term1", 54), ("onSurface", 130), ("term2", 44)), (("outline", 210),),
             (("term4", 76), ("term3", 60), ("term5", 84)))
    for i, row in enumerate(lines):
        x = tx + 24
        for role, w in row:
            box(x, ty + 28 + i * 26, w, 11, 5, c[role])
            x += w + 12
    for i in range(1, 7):
        dot(tx + 34 + (i - 1) * 30, ty + th - 28, 10, c[f"term{i}"])

    # всплывающее уведомление справа снизу
    box(600, 424, 300, 114, 26, c["surface"])
    dot(642, 466, 22, c["secondaryContainer"])
    dot(642, 466, 9, c["onSecondaryContainer"])
    box(676, 452, 130, 10, 5, c["onSurface"])
    box(676, 474, 196, 8, 4, c["outline"])
    box(676, 500, 88, 22, 11, c["primary"])
    box(774, 500, 88, 22, 11, c["secondaryContainer"])

    # бар
    dot(31, 38, 13, c["tertiary"])
    box(13, 66, 36, 150, 18, c["surfaceContainer"])
    for i in range(5):
        dot(31, 88 + i * 27, 11 if i == 1 else 4, c["primary"] if i == 1 else c["outline"])
    small = font("Rubik.ttf", 17)
    text(31, 330, "12", small, c["tertiary"])
    text(31, 350, "45", small, c["tertiary"])
    box(13, 396, 36, 128, 18, c["surfaceContainer"])
    for i in range(4):
        dot(31, 418 + i * 28, 6, c["secondary"])
    dot(31, 558, 9, c["error"])

    img.resize((W, H), Image.LANCZOS).save(os.path.join(out_dir, "preview.jpg"), quality=90)
