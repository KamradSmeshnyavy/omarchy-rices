"""HCT (Material 3): тон и насыщенность — CAM16, светлота — L* (material-color-utilities, Apache-2.0; своя запись формул).

Нужен динамической теме: оригинал тонирует и сдвигает по HCT цвета терминала (caelestia-lib, src/scheme/generator.cpp).
Обратный ход — поиском: для тона и светлоты подбирается наибольшая насыщенность, которая есть в sRGB.
"""
import math

M = ((0.401288, 0.650173, -0.051461), (-0.250268, 1.204414, 0.045854), (-0.002079, 0.048952, 0.953127))
XYZ = ((0.41233895, 0.35762064, 0.18051042), (0.2126, 0.7152, 0.0722), (0.01932141, 0.11916382, 0.95034478))
RGB = ((3.2413774792388685, -1.5376652402851851, -0.49885366846268053),
       (-0.9691452513005321, 1.8758853451067872, 0.04156585616912061),
       (0.05562093689691305, -0.20395524564742123, 1.0571799111220335))
WHITE = (95.047, 100.0, 108.883)


def _mul(m, v):
    return [sum(a * b for a, b in zip(row, v)) for row in m]


def _lin(c):
    c /= 255
    return 100 * (c / 12.92 if c <= 0.040449936 else ((c + 0.055) / 1.055) ** 2.4)


def _gam(v):
    v /= 100
    return 255 * (v * 12.92 if v <= 0.0031308 else 1.055 * v ** (1 / 2.4) - 0.055)


def y_of(t):
    return 100 * (((t + 16) / 116) ** 3 if t > 8 else t / (24389 / 27))


def tone_of(y):
    y /= 100
    return 116 * y ** (1 / 3) - 16 if y > 216 / 24389 else y * 24389 / 27


# условия просмотра по умолчанию: фон L* 50, средняя обстановка
_LA = 200 / math.pi * y_of(50) / 100
_K = 1 / (5 * _LA + 1)
FL = _K ** 4 * 5 * _LA * 0.2 + (1 - _K ** 4) ** 2 * 0.1 * (5 * _LA) ** (1 / 3)
N = y_of(50) / WHITE[1]
Z = 1.48 + math.sqrt(N)
NBB = 0.725 / N ** 0.2
C, NC = 0.69, 1.0
_D = min(1, max(0, 1 - 1 / 3.6 * math.exp((-_LA - 42) / 92)))
RGB_D = [_D * 100 / w + 1 - _D for w in _mul(M, WHITE)]


def _adapt(v):
    f = (FL * abs(v) / 100) ** 0.42
    return math.copysign(400 * f / (f + 27.13), v)


def _ach(ra, ga, ba):
    return (40 * ra + 20 * ga + ba) / 20 * NBB


AW = _ach(*[_adapt(d * w) for d, w in zip(RGB_D, _mul(M, WHITE))])
_MI = None


def _inv(m):
    (a, b, c), (d, e, f), (g, h, i) = m
    det = a * (e * i - f * h) - b * (d * i - f * g) + c * (d * h - e * g)
    return [[(e * i - f * h) / det, (c * h - b * i) / det, (b * f - c * e) / det],
            [(f * g - d * i) / det, (a * i - c * g) / det, (c * d - a * f) / det],
            [(d * h - e * g) / det, (b * g - a * h) / det, (a * e - b * d) / det]]


_MI = _inv(M)


def from_hex(h):
    """#rrggbb → (тон°, насыщенность, светлота)."""
    rgb = [_lin(int(h.lstrip("#")[i:i + 2], 16)) for i in (0, 2, 4)]
    xyz = _mul(XYZ, rgb)
    r, g, b = [_adapt(d * v) for d, v in zip(RGB_D, _mul(M, xyz))]
    a, bb = (11 * r - 12 * g + b) / 11, (r + g - 2 * b) / 9
    hue = math.degrees(math.atan2(bb, a)) % 360
    j = 100 * (_ach(r, g, b) / AW) ** (C * Z)
    e = 0.25 * (math.cos(math.radians(hue if hue >= 20.14 else hue + 360) + 2) + 3.8)
    t = 50000 / 13 * e * NC * NBB * math.hypot(a, bb) / ((20 * r + 20 * g + 21 * b) / 20 + 0.305)
    return hue, t ** 0.9 * (1.64 - 0.29 ** N) ** 0.73 * math.sqrt(max(j, 0) / 100), tone_of(xyz[1])


def _xyz(hue, chroma, j):
    if j <= 0:
        return [0, 0, 0]
    alpha = chroma / math.sqrt(j / 100)
    t = (alpha / (1.64 - 0.29 ** N) ** 0.73) ** (1 / 0.9)
    h = math.radians(hue)
    e = 0.25 * (math.cos(h + 2) + 3.8)
    p1, p2 = e * 50000 / 13 * NC * NBB, AW * (j / 100) ** (1 / C / Z) / NBB
    s, c = math.sin(h), math.cos(h)
    gam = 23 * (p2 + 0.305) * t / (23 * p1 + 11 * t * c + 108 * t * s)
    a, b = gam * c, gam * s
    out = []
    for v in ((460 * p2 + 451 * a + 288 * b) / 1403, (460 * p2 - 891 * a - 261 * b) / 1403, (460 * p2 - 220 * a - 6300 * b) / 1403):
        base = max(0, 27.13 * abs(v) / (400 - abs(v)))
        out.append(math.copysign(100 / FL * base ** (1 / 0.42), v))
    return _mul(_MI, [v / d for v, d in zip(out, RGB_D)])


def _at(hue, chroma, tone):
    """Линейный sRGB с этой светлотой (J подбирается делением пополам) или None, если такого цвета нет."""
    y, lo, hi = y_of(tone), 0.0, 100.0
    for _ in range(40):
        mid = (lo + hi) / 2
        if _xyz(hue, chroma, mid)[1] < y:
            lo = mid
        else:
            hi = mid
    rgb = _mul(RGB, _xyz(hue, chroma, (lo + hi) / 2))
    return rgb if all(-0.05 <= v <= 100.05 for v in rgb) else None


def to_hex(hue, chroma, tone):
    tone = max(0.0, min(100.0, tone))
    grey = [y_of(tone)] * 3
    best, lo, hi = grey, 0.0, max(0.0, chroma)
    if 0.01 < tone < 99.99 and hi > 0.5:
        full = _at(hue, hi, tone)
        if full:
            best = full
        else:
            for _ in range(20):
                mid = (lo + hi) / 2
                got = _at(hue, mid, tone)
                if got:
                    best, lo = got, mid
                else:
                    hi = mid
    return "#" + "".join(f"{max(0, min(255, round(_gam(max(0, v))))):02x}" for v in best)


def harmonise(colour, towards, limit):
    """Сдвинуть тон к towards: на половину расстояния, но не больше limit градусов (blend::harmonise оригинала)."""
    h, c, t = from_hex(colour)
    diff = (from_hex(towards)[0] - h + 180) % 360 - 180
    turn = math.copysign(min(abs(diff) * 0.5, limit), diff)
    return (h + turn) % 360, c, t
