#!/usr/bin/env python3
"""Кириллица для Caelestia: в Google Sans Flex её нет, и Qt брал чужой шрифт (Liberation Sans).

Берёт переменный Google Sans (OFL, google/fonts), оставляет кириллицу и знаки, которых нет у Flex, оси opsz и wght,
и пишет adapters/assets/fonts/GoogleSansCyrillic.ttf под своим именем — чтобы не спорить с полным Google Sans, если
он установлен. Пару «Flex → Cyrillic» задаёт fontconfig/61-caelestia-fonts.conf.

  uvx --with fonttools python scripts/cyrillic-font.py GoogleSans[GRAD,opsz,wght].ttf
"""
import os
import sys

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

NAME = "Google Sans Cyrillic"
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "adapters", "assets", "fonts", "GoogleSansCyrillic.ttf")

font = TTFont(sys.argv[1])
opt = subset.Options()
opt.layout_features = ["kern", "mark", "mkmk", "ccmp", "locl"]
opt.name_IDs = ["*"]
s = subset.Subsetter(opt)
s.populate(unicodes=[*range(0x400, 0x530), 0x2116, 0x20BD, 0x20])
s.subset(font)
font = instancer.instantiateVariableFont(font, {"GRAD": 0})   # после отбора: до него ломается ленивая загрузка
for rec in list(font["name"].names):
    if rec.nameID in (1, 16):
        rec.string = NAME
    elif rec.nameID == 4:
        rec.string = NAME
    elif rec.nameID in (6, 25):
        rec.string = NAME.replace(" ", "")
    elif rec.nameID == 3:
        rec.string = NAME + " subset"
font.save(OUT)
print(os.path.normpath(OUT), os.path.getsize(OUT) // 1024, "КБ", len(font.getBestCmap()), "знаков", [a.axisTag for a in font["fvar"].axes])
