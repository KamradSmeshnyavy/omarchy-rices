"""Цвета, которые видны на картинке: акценты — по заметности (насыщенность, светлота, площадь), а не по одной площади,
как у Material. look(картинка) → {"accents": [(тон, насыщенность, светлота, вес)], "dark": (тон, насыщенность),
"light": (…)} в HCT; accents пуст у серых картинок."""
import numpy as np
from PIL import Image

import hct

SIDE = 240          # картинка для разбора, px
GREY = 0.03         # насыщенность OKLab, ниже которой цвет читается серым
APART = 34          # ближе стольких градусов — один и тот же цвет
KEEP = 0.07         # второй и третий акцент — не слабее этой доли первого


def oklab(rgb):
    v = rgb / 255
    v = np.where(v <= 0.04045, v / 12.92, ((v + 0.055) / 1.055) ** 2.4)
    lms = np.cbrt(v @ np.array([[0.4122214708, 0.2119034982, 0.0883024619], [0.5363325363, 0.6806995451, 0.2817188376],
                                [0.0514459929, 0.1073969566, 0.6299787005]]))
    return lms @ np.array([[0.2104542553, 1.9779984951, 0.0259040371], [0.7936177850, -2.4285922050, 0.7827717662],
                           [-0.0040720468, 0.4505937099, -0.8086757660]])


def mean(rgb, w):
    """Средний цвет в HCT: усредняется свет, а не числа sRGB."""
    v = np.average((rgb / 255) ** 2.2, axis=0, weights=w) ** (1 / 2.2) * 255
    return hct.from_hex("#" + "".join(f"{int(round(x)):02x}" for x in v))


def look(picture):
    """Сначала — явные цвета; если их нет, то же с порогом пониже: тёмная листва — зелёная, а туман так и останется серым."""
    got = spots(picture, GREY)
    return got if got["accents"] else spots(picture, 0.012)


def spots(picture, grey):
    im = Image.open(picture).convert("RGB")
    im.thumbnail((SIDE, SIDE), Image.BOX)
    rgb = np.asarray(im, dtype=float).reshape(-1, 3)
    L, a, b = oklab(rgb).T
    C, H = np.hypot(a, b), np.degrees(np.arctan2(b, a)) % 360
    # почти чёрное и почти белое глаз цветным не считает
    seen = np.clip((L - 0.18) / 0.27, 0, 1) * np.clip((0.99 - L) / 0.06, 0, 1)
    w = np.clip(C - grey, 0, None) ** 1.5 * seen
    accents = []
    if w.sum() / len(w) > 2e-5:
        hist = np.bincount((H // 5).astype(int) % 72, weights=w, minlength=72)
        d = np.minimum(np.arange(72), 72 - np.arange(72)) * 5
        smooth = np.real(np.fft.ifft(np.fft.fft(hist) * np.fft.fft(np.exp(-(d / 11) ** 2 / 2))))
        peaks = [i for i in np.argsort(-smooth) if smooth[i] >= smooth[i - 1] and smooth[i] >= smooth[(i + 1) % 72]]
        taken = []
        for i in peaks:
            h = i * 5 + 2.5
            if all(abs((h - x + 180) % 360 - 180) >= APART for x in taken):
                taken.append(h)
        for h in taken[:8]:
            near = np.abs((H - h + 180) % 360 - 180)
            m = (near < 24) & (w > 0)
            if m.sum() < 6:
                continue
            # лицо цвета — самая насыщенная пятая часть пятна: в нём, а не в тенях, глаз видит цвет
            order = np.argsort(-C[m] * seen[m])
            top = order[:max(6, len(order) // 5)]
            hue, chroma, tone = mean(rgb[m][top], w[m][top])
            mass = w[m].sum() / len(w)
            accents.append((hue, chroma, tone, float(mass ** 0.6 * C[m][top].mean())))
        accents.sort(key=lambda x: -x[3])
        accents = [x for x in accents if x[3] >= accents[0][3] * KEEP][:4]
    dark, light = L <= np.quantile(L, 0.45), L >= np.quantile(L, 0.6)
    ground = lambda m: mean(rgb[m], np.ones(m.sum()))[:2]  # noqa: E731
    return {"accents": accents, "dark": ground(dark), "light": ground(light)}
