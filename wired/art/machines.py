"""Машинная комната — своя сцена райса Wired в духе «стола, заросшего железом»: толстые изогнутые трубы и кабели с бликом,
большие округлые машины и баки, катушка-спираль, стопка мониторов, маленький оператор за пультом в центре. Всё со
светотенью (градиенты), чтобы точный ASCII-метод (cells.py shaded) дал плотную фактуру. Только серое.

  svg(frame, frames) — кадр: огоньки на машинах мигают, экраны мерцают строками, по трубам бегут светлые «импульсы».
"""
import math
import random

W, H = 1920, 1080


def tube(d, width, frame, frames, idx, base=0x3a):
    """Труба: тёмный край, тело, блик сверху; по ней бежит светлый импульс (смещение штриха по кадрам)."""
    b = f"#{base:02x}{base:02x}{base:02x}"
    body = min(255, base + 0x28)
    hi = min(255, base + 0x70)
    off = -(frame * 37 + idx * 113) % 1600
    return (f'<path d="{d}" fill="none" stroke="#0c0c0c" stroke-width="{width + 8}" stroke-linecap="round"/>'
            f'<path d="{d}" fill="none" stroke="{b}" stroke-width="{width}" stroke-linecap="round"/>'
            f'<path d="{d}" fill="none" stroke="#{body:02x}{body:02x}{body:02x}" stroke-width="{width * 0.55:.0f}" stroke-linecap="round"/>'
            f'<path d="{d}" fill="none" stroke="#{hi:02x}{hi:02x}{hi:02x}" stroke-width="{max(2, width * 0.14):.0f}" '
            f'stroke-linecap="round" transform="translate(0,-{width * 0.22:.0f})"/>'
            f'<path d="{d}" fill="none" stroke="#f4f4f4" stroke-opacity="0.55" stroke-width="{max(2, width * 0.2):.0f}" '
            f'stroke-dasharray="60 1540" stroke-dashoffset="{off}" stroke-linecap="round"/>')


def tank(x, y, w, h, gid):
    """Округлая машина/бак: вертикальный градиент тела, светлый край, обручи."""
    out = [f'<defs><linearGradient id="t{gid}" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#1e1e1e"/>'
           f'<stop offset="0.35" stop-color="#8a8a8a"/><stop offset="0.6" stop-color="#4a4a4a"/>'
           f'<stop offset="1" stop-color="#141414"/></linearGradient></defs>',
           f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{w * 0.45:.0f}" fill="url(#t{gid})" stroke="#0a0a0a" stroke-width="5"/>']
    for k in range(1, 4):
        yy = y + h * k / 4
        out.append(f'<rect x="{x - 4}" y="{yy:.0f}" width="{w + 8}" height="{max(8, h * 0.03):.0f}" rx="4" fill="#2a2a2a" '
                   f'stroke="#6a6a6a" stroke-width="2"/>')
    return "".join(out)


def coil(cx, cy, r, turns):
    """Катушка-спираль (вид сбоку на торец): концентрические кольца с бликом."""
    out = [f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="#1a1a1a" stroke="#0a0a0a" stroke-width="6"/>']
    for k in range(turns, 0, -1):
        rr = r * k / (turns + 1)
        g = 0x40 + (k % 2) * 0x30
        out.append(f'<circle cx="{cx}" cy="{cy}" r="{rr:.0f}" fill="none" stroke="#{g:02x}{g:02x}{g:02x}" stroke-width="{r / turns * 0.6:.0f}"/>')
    out.append(f'<circle cx="{cx - r * 0.25:.0f}" cy="{cy - r * 0.3:.0f}" r="{r * 0.18:.0f}" fill="#cfcfcf" fill-opacity="0.25"/>')
    return "".join(out)


def screen(x, y, w, h, frame, seed):
    rng = random.Random(seed)
    rows = "".join(f'<rect x="{x + 12}" y="{y + 12 + r * 12}" width="{rng.randint(20, int(w - 30))}" height="5" fill="#d8d8d8"/>'
                   for r in range(int((h - 20) / 12)) if (r + frame + seed) % 4)
    return (f'<rect x="{x - 10}" y="{y - 10}" width="{w + 20}" height="{h + 20}" rx="10" fill="#2a2a2a" stroke="#0a0a0a" stroke-width="4"/>'
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="8" fill="#6a6a6a"/>' + rows)


def svg(frame=0, frames=48):
    rng = random.Random(23)
    p = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">',
         '<defs><radialGradient id="bgm" cx="55%" cy="45%" r="75%"><stop offset="0" stop-color="#242424"/>'
         '<stop offset="1" stop-color="#060606"/></radialGradient></defs>',
         f'<rect width="{W}" height="{H}" fill="url(#bgm)"/>']
    # дальний слой труб (тоньше и темнее)
    for i in range(10):
        x0 = rng.uniform(-100, W)
        d = (f"M{x0:.0f} -40 C {x0 + rng.uniform(-300, 300):.0f} {rng.uniform(200, 500):.0f}, "
             f"{rng.uniform(0, W):.0f} {rng.uniform(300, 800):.0f}, {rng.uniform(0, W):.0f} {H + 60}")
        p.append(tube(d, rng.randint(18, 30), frame, frames, i, base=0x24))
    # большие машины
    p.append(tank(40, 120, 300, 560, 1))
    p.append(tank(1560, 260, 260, 520, 2))
    p.append(tank(1250, 560, 200, 380, 3))
    p.append(coil(180, 860, 170, 9))
    # стопка мониторов и пульт в центре
    p.append(screen(760, 220, 380, 250, frame, 1))
    p.append(screen(470, 300, 230, 170, frame, 2))
    p.append(screen(1180, 300, 230, 170, frame, 3))
    p.append('<rect x="560" y="560" width="800" height="70" rx="12" fill="#3a3a3a" stroke="#0a0a0a" stroke-width="5"/>'
             '<rect x="600" y="575" width="720" height="18" rx="5" fill="#5e5e5e"/>')
    # ближний слой труб — толстые, огибают пульт
    for i, d in enumerate((
        "M-40 520 C 260 480, 360 700, 620 720 S 1100 640, 1320 760 S 1700 980, 1980 900",
        "M300 -40 C 340 180, 520 260, 560 420 S 700 520, 760 600",
        "M1980 160 C 1700 220, 1560 120, 1420 300 S 1300 520, 1160 600",
        "M-40 980 C 300 900, 700 1000, 980 940 S 1500 860, 1980 1040",
        "M1000 -40 C 1040 120, 920 160, 960 220",
    )):
        p.append(tube(d, (64, 40, 52, 72, 34)[i], frame, frames, 20 + i, base=0x34))
    # огоньки на машинах
    for k in range(18):
        x, y = rng.choice([(120, 200), (1620, 330), (1290, 620)])
        x += rng.randint(0, 120)
        y += rng.randint(0, 360)
        on = (frame + k * 5) % rng.randint(3, 9) < 2
        p.append(f'<rect x="{x}" y="{y}" width="10" height="10" fill="{"#f0f0f0" if on else "#3a3a3a"}"/>')
    # оператор за пультом — маленькая фигура со спины (хвост, наушники)
    p.append('<path d="M900 640 C 900 600, 1020 600, 1020 640 L 1030 760 L 890 760 Z" fill="#2c2c2c"/>'
             '<ellipse cx="960" cy="580" rx="40" ry="46" fill="#3e3e3e"/>'
             '<path d="M956 616 C 948 650, 952 690, 966 720 L 980 716 C 968 688, 966 650, 972 618 Z" fill="#3e3e3e"/>'
             '<path d="M922 580 C 920 540, 940 528, 960 528 C 980 528, 1000 540, 998 580" fill="none" stroke="#6a6a6a" stroke-width="8"/>'
             '<rect x="912" y="566" width="18" height="34" rx="8" fill="#5a5a5a"/><rect x="990" y="566" width="18" height="34" rx="8" fill="#5a5a5a"/>')
    glow = 0.08 + 0.04 * math.sin(frame / frames * 2 * math.pi)
    p.append(f'<radialGradient id="g" cx="50%" cy="38%" r="40%"><stop offset="0" stop-color="#ffffff" stop-opacity="{glow:.3f}"/>'
             '<stop offset="1" stop-color="#ffffff" stop-opacity="0"/></radialGradient>'
             f'<rect width="{W}" height="{H}" fill="url(#g)"/></svg>')
    return "".join(p)
