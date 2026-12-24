#!/usr/bin/python3
"""Значения общей панели настроек (kamradsmeshnyavy.widgets/sheet/sheet.py) для окна Caelestia — без её списков
(темы, пресеты, шрифты): они собираются пару секунд, а окну нужны только сами опции.

  sheet-state.py <sheet.py> KEY…   → JSON {values, missing, caps, own}; own — что поменяли поверх Customizer"""
import importlib.util
import json
import sys

sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("sheet", sys.argv[1])
sheet = importlib.util.module_from_spec(spec)
spec.loader.exec_module(sheet)
sheet.lists = dict
st = sheet.state(sys.argv[2:])
own = sheet.load(sheet.SHEET, {})
st["own"] = ["config." + k for k in own.get("config", {})] + ["animation." + k for k in own.get("animation", {})]
print(json.dumps({k: st[k] for k in ("values", "missing", "caps", "own")}, ensure_ascii=False))
