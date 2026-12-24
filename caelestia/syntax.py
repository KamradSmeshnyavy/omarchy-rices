"""Каким цветом с обоев что красить в коде: nvim, Helix, VS Code, lazygit и всё, что берёт роли у nothing/build.py.

classic — раскладка автора (nvim/colors/caelestia.lua): роли сидят на ячейках терминала. С палитрой из обоев ячейка
          «синий» — уже не синий, поэтому главный цвет достаётся то строкам, то ошибкам.
accent  — по важности: главный цвет — функциям, второй — ключевым словам, третий — типам, строкам — самый спокойный.
calm    — два цвета: функции и значения, остальное нейтральное.
У accent и calm ошибка — всегда настоящий красный, даже если на обоях его нет. Терминал (ansi16) во всех один и тот же."""
import eye
import hct
import numpy as np
from palettes import contrast

MODES = ("classic", "accent", "calm")


def rgb(h):
    return [int(h[i:i + 2], 16) for i in (1, 3, 5)]


def mix(a, b, t):
    return "#" + "".join(f"{round(x + (y - x) * t):02x}" for x, y in zip(rgb(a), rgb(b)))


def roles(c, mode, code):
    """Роли поверх палитры build.py palette(); у classic — ничего не меняется."""
    if code == "classic":
        return {}
    dark = mode == "dark"
    bg, fg, main = c["surface"], c["onSurface"], c["primary"]
    known = {}

    def far(a, b):
        for x in (a, b):
            if x not in known:
                known[x] = eye.oklab(np.array([rgb(x)], float))[0]
        return float(np.linalg.norm(known[a] - known[b])) * 100

    def legible(x):
        h, ch, t = hct.from_hex(x)
        while contrast(x, bg) < 4.5 and 2 < t < 98:
            t += 2 if dark else -2
            x = hct.to_hex(h, ch, t)
        return x
    hue, chroma, _ = hct.from_hex(main)

    def kin(x):  # родня главного цвета; без этого на обоях с одним ярким цветом им стало бы всё
        h, ch, _ = hct.from_hex(x)
        return ch > 16 and chroma > 16 and abs((h - hue + 180) % 360 - 180) < 30

    pool = list(dict.fromkeys(legible(x) for x in (c["secondary"], c["tertiary"], *(c[f"term{i}"] for i in (2, 3, 4, 5, 6)))))
    # не хватило разных цветов — ступени светлоты и насыщенности тех же
    tones = range(60, 95, 5) if dark else range(18, 48, 4)
    steps = [y for x in pool for h, ch, _ in [hct.from_hex(x)] for k in (1, 0.55, 0.25) for t in tones
             for y in [hct.to_hex(h, ch * k, t)] if contrast(y, bg) >= 4.5]

    out = {"function": legible(main)}
    reds = [x for t in ((58, 63, 70) if dark else (42, 36, 46, 30, 24)) for ch in (95, 80) for h in (25, 20, 30, 14, 36)
            for x in [hct.to_hex(h, ch, t)] if contrast(x, bg) >= 4.5]
    own = legible(c["error"])
    if hct.from_hex(own)[1] >= 75 and min(hct.from_hex(own)[0], 360 - hct.from_hex(own)[0]) < 34:
        reds.insert(0, own)
    out["error"] = next((x for x in reds if far(x, out["function"]) >= 9), max(reds, key=lambda x: far(x, out["function"])))

    def room(x, but=None):  # спецсимволов в коде мало — им родня главного цвета не страшна
        return min(far(x, y) for k, y in (*out.items(), ("fg", fg)) if k != but) * (0.45 if kin(x) and but != "special" else 1)

    for role, first, need in (("keyword", c["secondary"], 9), ("type", c["tertiary"], 9), ("string", None, 9), ("special", None, 7)):
        first = first and legible(first)
        good = [x for x in pool if room(x) >= need]
        if first and room(first) >= need:
            out[role] = first
        elif good:
            out[role] = min(good, key=lambda x: hct.from_hex(x)[1]) if role == "string" else max(good, key=room)
        else:
            out[role] = max(steps + pool, key=room)
    # близнецы: развести тесные пары, двигая менее важную роль (ошибку и функции не трогаем)
    order = ["function", "error", "keyword", "type", "string", "special"]
    for _ in range(3):
        for role in reversed(order[2:]):
            if room(out[role], role) >= 8:
                continue
            best = max(steps, key=lambda x: room(x, role))
            if room(best, role) > room(out[role], role) + 0.5:
                out[role] = best

    out["number"] = out["constant"] = out["type"]
    out["property"] = mix(fg, out["keyword"], 0.35)
    if code == "calm":
        # приглушённый: главный цвет бывает и серым — тогда темнее или светлее его
        greys = [legible(mix(fg, bg, t)) for t in (0.32, 0.42, 0.52, 0.22)]
        greys = [x for x in greys if far(x, fg) >= 7] or greys
        dim = next((x for x in greys if far(x, out["function"]) >= 8), max(greys, key=lambda x: far(x, out["function"])))
        near = (out["function"], out["error"], dim, fg)
        gap = lambda x: min(far(x, y) for y in near)  # noqa: E731
        value = next((x for x in (out["keyword"], *pool) if gap(x) >= 8), None) or max(pool + steps, key=gap)
        out.update(keyword=dim, special=dim, string=value, number=value, constant=value, type=fg, property=fg)
        hint = info = value
    else:
        hint, info = out["special"], out["keyword"]
    out.update(hint=hint, info=info, warn=legible(c["term3"]), ok=legible(c["term2"]))
    # полоски git: «добавлено», «изменено» и «удалено» не должны совпасть
    for k in ("ok", "warn"):
        if min(far(out[k], out["error"]), far(out[k], out["info"])) < 8:
            out[k] = max(pool + steps, key=lambda x: min(far(x, out["error"]), far(x, out["info"]), far(x, bg)))
    out["diff_add"], out["diff_del"] = mix(bg, out["ok"], 0.25), mix(bg, out["error"], 0.25)
    return out
