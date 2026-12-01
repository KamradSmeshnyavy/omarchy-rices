"""Свои пары маскотов AngelOS (не автора angelOS): свет ↔ тьма, как его ангел ↔ демоница.

Для каждой стороны — роли палитры в его формате (Theme.qml: desk, face, faceAlt, text, textDim, accent…), обои
(картинки из ~/Wallpapers, пикселизация и дизер в цвета темы — kit.quantize) и у тёмной — «круг» в формате его
story/circles.json (палитра ада, камень бара, подписи показаний, название и строка), который AngOverride кладёт
поверх его HellLook.
"""

PAIRS = {
    "kitsune": {
        "light": {
            "id": "kitsune", "title": "AngelOS Kitsune", "mode": "light",
            "role": dict(desk="#f6ead8", face="#fff7ec", faceAlt="#f2e1c6", text="#3a2418", textDim="#8a6a52",
                         accent="#e0481f", accent2="#c43a5a", accent3="#b07a12", accent4="#f08a3a",
                         danger="#c8263b", ok="#4f8a3a"),
            "walls": [("temple", "temple.jpg"), ("sakura-gate", "sakura-gate.jpg"), ("sakura-aura", "sakura-aura.jpg"),
                      ("japan-alley", "japan-alley.png")],
        },
        "dark": {
            "id": "onryo", "title": "AngelOS Onryō", "mode": "dark",
            "role": dict(desk="#07090e", face="#10141c", faceAlt="#182030", text="#d8e4ec", textDim="#7f93a3",
                         accent="#5ad0ff", accent2="#3a6fbf", accent3="#a6b8c6", accent4="#8fe3ff",
                         danger="#6a2a3a", ok="#4a8a7a"),
            "circle": {"name": {"ru": "Онрё", "en": "Onryō"},
                       "where": {"ru": "Сто свечей догорают. Кто-то стоит за спиной.",
                                 "en": "A hundred candles burn down. Someone stands behind you."},
                       "bar": {"texture": "ash", "colors": ["#06080c", "#0b1018", "#121a26", "#1f3048"], "scale": 9,
                               "crack": 0.2, "glow": 0.15, "seed": 41},
                       "labels": {"cpu": {"ru": "холод", "en": "cold"}, "gpu": {"ru": "шёпот", "en": "whisper"},
                                  "ram": {"ru": "души", "en": "souls"}, "vram": {"ru": "свечи", "en": "candles"}}},
            "walls": [("night-forest", "night-forest-path.png"), ("dark-forest", "dark-forest.jpg")],
        },
    },
    "witch": {
        "light": {
            "id": "witch", "title": "AngelOS Witch", "mode": "dark",
            "role": dict(desk="#1d1430", face="#2a1d44", faceAlt="#36265a", text="#f1e6ff", textDim="#a991c9",
                         accent="#b06cff", accent2="#5ac8e0", accent3="#ffd84a", accent4="#ff8fd0",
                         danger="#ff5a6e", ok="#3fae6a"),
            "walls": [("castle", "castle.png"), ("flowering-rain", "flowering-rain.png"),
                      ("purpled-night", "purpled-night.jpg")],
        },
        "dark": {
            "id": "curse", "title": "AngelOS Curse", "mode": "dark",
            "role": dict(desk="#070b08", face="#0e1610", faceAlt="#16231a", text="#d6e8c8", textDim="#7f9a72",
                         accent="#b6ff3a", accent2="#5a8a2a", accent3="#c9c35a", accent4="#7fff8a",
                         danger="#5a1a2a", ok="#b6ff3a"),
            "circle": {"name": {"ru": "Проклятие", "en": "Curse"},
                       "where": {"ru": "Котёл кипит. Вороны считают твои ошибки.",
                                 "en": "The cauldron boils. Ravens count your mistakes."},
                       "bar": {"texture": "water", "colors": ["#050805", "#0a120b", "#122016", "#2f5a2e"], "scale": 11,
                               "crack": 0.3, "glow": 0.25, "seed": 13},
                       "labels": {"cpu": {"ru": "варево", "en": "brew"}, "gpu": {"ru": "туман", "en": "fog"},
                                  "ram": {"ru": "кости", "en": "bones"}, "vram": {"ru": "котёл", "en": "cauldron"}}},
            "walls": [("dark-forest", "dark-forest.jpg"), ("pixel-castle", "pixel-castle.png")],
        },
    },
    "android": {
        "light": {
            "id": "android", "title": "AngelOS Android", "mode": "light",
            "role": dict(desk="#e8edf6", face="#f7f9fd", faceAlt="#dfe6f2", text="#1b2233", textDim="#5f6b85",
                         accent="#1fa8e0", accent2="#d0308a", accent3="#a07a00", accent4="#5a6be0",
                         danger="#e0305a", ok="#1f9468"),
            "walls": [("city", "city.png"), ("voxel-city", "voxel-city.jpg"), ("city-on-water", "city-on-water.jpg")],
        },
        "dark": {
            "id": "virus", "title": "AngelOS Virus", "mode": "dark",
            "role": dict(desk="#08070a", face="#120f16", faceAlt="#1c1722", text="#e6dce6", textDim="#8f7f8f",
                         accent="#ff2a3a", accent2="#3fff8a", accent3="#ffcc33", accent4="#ff6ec2",
                         danger="#ff2a3a", ok="#3fff8a"),
            "circle": {"name": {"ru": "Вирус", "en": "Virus"},
                       "where": {"ru": "Синий экран моргает. Курсор больше не твой.",
                                 "en": "The blue screen blinks. The cursor isn't yours any more."},
                       "bar": {"texture": "iron", "colors": ["#08060a", "#120c14", "#1e1420", "#ff2a3a"], "scale": 8,
                               "crack": 0.1, "glow": 0.35, "seed": 7},
                       "labels": {"cpu": {"ru": "заражение", "en": "infection"}, "gpu": {"ru": "артефакты", "en": "artifacts"},
                                  "ram": {"ru": "битые сектора", "en": "bad sectors"}, "vram": {"ru": "мусор", "en": "garbage"}}},
            "walls": [("haven-city", "haven-city.jpg"), ("subway", "subway.jpg")],
        },
    },
    "mermaid": {
        "light": {
            "id": "mermaid", "title": "AngelOS Mermaid", "mode": "light",
            "role": dict(desk="#dff3f2", face="#f2fbfa", faceAlt="#cfeceb", text="#123238", textDim="#4f7a80",
                         accent="#e0466e", accent2="#2a5fc6", accent3="#b07a12", accent4="#2fa6c8",
                         danger="#d23b5a", ok="#1f8a6a"),
            "walls": [("tropic-day", "tropic_island_day.jpg"), ("corals", "corals-fish-underwater.jpg"),
                      ("tropic-evening", "tropic_island_evening.jpg")],
        },
        "dark": {
            "id": "siren", "title": "AngelOS Siren", "mode": "dark",
            "role": dict(desk="#040814", face="#0a1226", faceAlt="#111c38", text="#cfe6ff", textDim="#6f8aa8",
                         accent="#7fffe0", accent2="#3a6fa0", accent3="#9ad0ff", accent4="#39c0a8",
                         danger="#2a4f8a", ok="#39c0a8"),
            "circle": {"name": {"ru": "Сирена", "en": "Siren"},
                       "where": {"ru": "Глубина. Свет фонаря зовёт тебя ближе.",
                                 "en": "The deep. A lantern's light calls you closer."},
                       "bar": {"texture": "water", "colors": ["#03060f", "#071022", "#0c1a36", "#1f4f7a"], "scale": 12,
                               "crack": 0.15, "glow": 0.3, "seed": 23},
                       "labels": {"cpu": {"ru": "давление", "en": "pressure"}, "gpu": {"ru": "мерцание", "en": "glimmer"},
                                  "ram": {"ru": "утопленники", "en": "the drowned"}, "vram": {"ru": "глубина", "en": "depth"}}},
            "walls": [("dark-waves", "dark-waves.jpg"), ("moon-beach", "moon-beach.png")],
        },
    },
}
