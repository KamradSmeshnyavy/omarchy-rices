"""Комната оператора — своя сцена райса Wired, подробная (для точного ASCII-метода, cells.py shaded): тёмная комната,
с потолка свисают переплетённые провода, слева стопка CRT-мониторов, в центре стол с большим монитором, клавиатурой
и кружкой, справа две стойки с огоньками, по полу — кабели; оператор сидит спиной вполоборота (низкий хвост,
наушники, худи). Объём — градиентами, только серое: роли палитры раздаёт cells.py.

  svg(frame, frames) — SVG одного кадра: огоньки стоек мигают, строки на экранах бегут, свет экранов дышит.
"""
import math
import random

W, H = 1920, 1080


def _cable(rng, x0, y0, x1, y1, sag, width, shade):
    mx = (x0 + x1) / 2 + rng.uniform(-80, 80)
    my = max(y0, y1) + sag
    g = f"#{shade:02x}{shade:02x}{shade:02x}"
    hi = min(255, shade + 26)
    gh = f"#{hi:02x}{hi:02x}{hi:02x}"
    path = f"M{x0:.0f} {y0:.0f} Q{mx:.0f} {my:.0f} {x1:.0f} {y1:.0f}"
    # тёмная жила и блик сверху — объём для точного метода
    return (f'<path d="{path}" fill="none" stroke="{g}" stroke-width="{width}" stroke-linecap="round"/>'
            f'<path d="{path}" fill="none" stroke="{gh}" stroke-width="{max(1, width // 4)}" stroke-linecap="round" '
            f'transform="translate(0,-{max(1, width // 4)})"/>')


def _crt(x, y, w, h, frame, seed, glow):
    """Монитор-кубик: корпус с градиентом, выпуклый экран, строки на экране бегут по кадрам."""
    rng = random.Random(seed)
    sid = f"s{seed}"
    rows = []
    n = max(3, int(h * 0.6 / 14))
    for r in range(n):
        ww = rng.randint(int(w * 0.2), int(w * 0.75)) if (r + frame // 2 + seed) % 5 else 0
        if ww:
            rows.append(f'<rect x="{x + w * 0.14:.0f}" y="{y + h * 0.16 + r * 14:.0f}" width="{ww}" height="6" fill="#5a5a5a"/>')
    a = 0.55 + 0.25 * glow
    return (f'<defs><linearGradient id="b{sid}" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#3a3a3a"/>'
            f'<stop offset="1" stop-color="#161616"/></linearGradient>'
            f'<radialGradient id="g{sid}" cx="50%" cy="45%" r="65%"><stop offset="0" stop-color="#e8e8e8" stop-opacity="{a:.2f}"/>'
            f'<stop offset="1" stop-color="#8a8a8a" stop-opacity="{a * 0.7:.2f}"/></radialGradient></defs>'
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="10" fill="url(#b{sid})" stroke="#0c0c0c" stroke-width="3"/>'
            f'<rect x="{x + w * 0.08:.0f}" y="{y + h * 0.1:.0f}" width="{w * 0.84:.0f}" height="{h * 0.72:.0f}" rx="16" fill="url(#g{sid})"/>'
            + "".join(rows)
            + f'<rect x="{x + w * 0.7:.0f}" y="{y + h * 0.87:.0f}" width="{w * 0.12:.0f}" height="6" fill="#707070"/>')


def _rack(x, y, w, h, frame, seed):
    rng = random.Random(seed)
    out = [f'<defs><linearGradient id="r{seed}" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#1e1e1e"/>'
           f'<stop offset="0.5" stop-color="#2c2c2c"/><stop offset="1" stop-color="#141414"/></linearGradient></defs>',
           f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="url(#r{seed})" stroke="#0a0a0a" stroke-width="4"/>']
    units = int((h - 20) / 46)
    for u in range(units):
        uy = y + 10 + u * 46
        out.append(f'<rect x="{x + 10}" y="{uy}" width="{w - 20}" height="38" fill="#262626" stroke="#333" stroke-width="2"/>')
        for k in range(0, int((w - 60) / 10)):
            out.append(f'<rect x="{x + 18 + k * 10}" y="{uy + 8}" width="5" height="22" fill="#1a1a1a"/>')
        for k in range(3):
            period, phase = rng.randint(3, 11), rng.randint(0, 11)
            on = (frame + phase) % period < period // 2 + 1
            out.append(f'<rect x="{x + w - 40 + k * 9}" y="{uy + 14}" width="6" height="6" fill="{"#f0f0f0" if on else "#3a3a3a"}"/>')
    return "".join(out)


def svg(frame=0, frames=48):
    rng = random.Random(11)
    glow = 0.5 + 0.5 * math.sin(frame / frames * 2 * math.pi * 2)
    p = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">',
         '<defs><radialGradient id="room" cx="45%" cy="52%" r="70%"><stop offset="0" stop-color="#1c1c1c"/>'
         '<stop offset="1" stop-color="#050505"/></radialGradient>'
         '<linearGradient id="floor" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#141414"/>'
         '<stop offset="1" stop-color="#202020"/></linearGradient>'
         '<linearGradient id="desk" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4a4a4a"/>'
         '<stop offset="1" stop-color="#262626"/></linearGradient>'
         '<linearGradient id="hood" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#3c3c3c"/>'
         '<stop offset="1" stop-color="#1a1a1a"/></linearGradient>'
         '<linearGradient id="hair" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4c4c4c"/>'
         '<stop offset="1" stop-color="#262626"/></linearGradient>'
         f'<radialGradient id="glow" cx="47%" cy="44%" r="38%"><stop offset="0" stop-color="#ffffff" stop-opacity="{0.10 + 0.05 * glow:.3f}"/>'
         '<stop offset="1" stop-color="#ffffff" stop-opacity="0"/></radialGradient></defs>',
         f'<rect width="{W}" height="{H}" fill="url(#room)"/>',
         f'<rect y="780" width="{W}" height="{H - 780}" fill="url(#floor)"/>']
    # провода с потолка — три слоя толщины
    for layer, (n, wid, shade) in enumerate(((14, 16, 0x2a), (18, 10, 0x36), (12, 6, 0x44))):
        for _ in range(n):
            x0 = rng.uniform(-100, W + 100)
            x1 = x0 + rng.uniform(-500, 500)
            p.append(_cable(rng, x0, -20, x1, rng.choice([-20, rng.uniform(80, 520)]), rng.uniform(80, 360), wid, shade))
    # стойки справа
    p.append(_rack(1500, 170, 190, 640, frame, 3))
    p.append(_rack(1705, 120, 190, 690, frame, 4))
    # стопка CRT слева
    for i, (x, y, w, h) in enumerate(((60, 520, 300, 240), (40, 300, 270, 220), (300, 560, 240, 200),
                                      (80, 110, 230, 190), (330, 360, 210, 180))):
        p.append(_crt(x, y, w, h, frame, 20 + i, glow))
    # стол, главный монитор, клавиатура, кружка
    p.append('<rect x="520" y="640" width="900" height="40" fill="url(#desk)"/>'
             '<rect x="560" y="680" width="36" height="300" fill="#1c1c1c"/><rect x="1340" y="680" width="36" height="300" fill="#1c1c1c"/>')
    p.append(_crt(700, 300, 420, 330, frame, 7, glow))
    p.append('<rect x="760" y="620" width="300" height="22" rx="4" fill="#4a4a4a"/>'
             + "".join(f'<rect x="{770 + k * 18}" y="625" width="13" height="5" fill="#2c2c2c"/>' for k in range(16))
             + '<rect x="1180" y="582" width="58" height="58" rx="6" fill="#383838"/>'
               '<path d="M1238 596 C 1262 596, 1262 626, 1238 626" fill="none" stroke="#383838" stroke-width="8"/>')
    # кабели по полу к стойкам
    for _ in range(9):
        p.append(_cable(rng, rng.uniform(500, 1400), 680, rng.uniform(1480, 1880), 800, rng.uniform(120, 260), 9, 0x30))
    # оператор спиной: стул, худи, голова, хвост, наушники
    p.append('<path d="M1180 1080 L 1180 760 C 1180 720, 1440 720, 1440 760 L 1440 1080 Z" fill="#141414"/>'
             '<path d="M1150 1080 C 1150 880, 1200 770, 1310 750 C 1420 770, 1470 880, 1470 1080 Z" fill="url(#hood)"/>'
             '<path d="M1230 780 C 1260 740, 1360 740, 1390 780 C 1370 810, 1250 810, 1230 780 Z" fill="#262626"/>'
             '<ellipse cx="1310" cy="650" rx="90" ry="106" fill="url(#hair)"/>'
             '<path d="M1300 730 C 1280 810, 1290 890, 1320 970 L 1350 965 C 1325 890, 1320 810, 1330 732 Z" fill="url(#hair)"/>'
             '<rect x="1296" y="736" width="40" height="16" rx="6" fill="#6a6a6a"/>'
             '<path d="M1226 650 C 1220 550, 1270 528, 1310 528 C 1350 528, 1400 550, 1394 650" fill="none" stroke="#5a5a5a" '
             'stroke-width="16" stroke-linecap="round"/>'
             '<rect x="1202" y="620" width="40" height="82" rx="18" fill="#4a4a4a"/>'
             '<rect x="1378" y="620" width="40" height="82" rx="18" fill="#4a4a4a"/>'
             '<path d="M1232 606 C 1236 566, 1262 546, 1288 542" fill="none" stroke="#a0a0a0" stroke-width="6" stroke-linecap="round"/>')
    p.append(f'<rect width="{W}" height="{H}" fill="url(#glow)"/></svg>')
    return "".join(p)
