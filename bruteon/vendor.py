#!/usr/bin/env python3
"""Переносит оболочку Bruteon (Darkkal44/Bruteon, GPL-3.0) в shell/ почти дословно.

Его оболочка — корневая для Quickshell (~/.config/quickshell): импорты в основном относительные, плюс `qs.services` /
`qs.components`. Внутри плагина Omarchy `qs.` — корень самой Omarchy, поэтому скрипт:
  • копирует всё дерево files/home/.config/quickshell (кроме того, что в vendor.json → skip);
  • переписывает `import qs.a.b` в относительный `import "../a/b"`, а в qmldir убирает строку `module` (каталог
    импортируется по пути, не модулем);
  • переносит пути: scripts/ и assets/ — в канонический ~/.local/share/omarchy-bruteon/shell, data/*.json — в
    ~/.config/omarchy/bruteon, data/colors.json — в текущую тему (bruteon.json, его собирает build.py),
    ~/.cache/quickshell* — в ~/.cache/omarchy-bruteon*;
  • поверх кладёт адаптеры из adapters/ (тот же относительный путь) — они заменяют оригинал;
  • пишет только изменившиеся файлы (полная перезапись роняла живой Quickshell у angelos) и удаляет лишние.

  python3 vendor.py                 собрать shell/ (по умолчанию из ~/src/rice-refs/bruteon, BRUTEON_SRC)
  python3 vendor.py --check         только отчёт
"""
import argparse
import json
import os
import re
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "shell")
ADAPTERS = os.path.join(HERE, "adapters")
SUB = os.path.join("files", "home", ".config", "quickshell")
TEXT = (".qml", ".js", ".py", ".sh", ".json", ".frag", ".vert", "qmldir")
IMPORT_QS = re.compile(r'^(\s*)import\s+qs((?:\.[A-Za-z0-9_]+)+)[ \t]*(as\s+\w+)?[ \t]*;?[ \t]*$', re.M)
SHELL = "/.local/share/omarchy-bruteon/shell"
EXEC = set()  # исполняемые (у автора или в adapters/) — такими и остаются в shell/

# порядок важен: частные пути раньше общих
PATHS = [
    ("/.config/quickshell/data/colors.json", "/.local/state/omarchy/current/theme/bruteon.json"),
    ("/.config/quickshell/data/", "/.config/omarchy/bruteon/"),
    ("/.config/quickshell/scripts/", SHELL + "/scripts/"),
    ("/.config/quickshell/assets", SHELL + "/assets"),
    ("/.config/quickshell/shell.qml", SHELL + "/shell.qml"),
    (".cache/quickshell", ".cache/omarchy-bruteon"),
]


def load_cfg():
    with open(os.path.join(HERE, "vendor.json")) as f:
        return json.load(f)


def rewrite(rel, text, cfg):
    if rel.endswith(".qml") or rel.endswith(".js"):
        depth = rel.count("/")

        def rel_import(m):
            target = m.group(2).lstrip(".").replace(".", "/")
            path = "../" * depth + target if depth else "./" + target
            alias = " " + m.group(3) if m.group(3) else ""
            return f'{m.group(1)}import "{path}"{alias}'
        text = IMPORT_QS.sub(rel_import, text)
    if os.path.basename(rel) == "qmldir":
        text = "".join(l for l in text.splitlines(True) if not l.startswith("module "))
    for a, b in PATHS:
        text = text.replace(a, b)
    for pat, rep, *only in cfg.get("rewrite", []):
        if only and not any(rel.endswith(o) for o in only[0]):
            continue
        text = re.sub(pat, rep, text, flags=re.M)
    return text


def collect(src, cfg):
    """{относительный путь: байты} — его дерево, переписанное, плюс адаптеры поверх."""
    out = {}
    skip = cfg.get("skip", [])
    for d, dirs, files in os.walk(src):
        dirs[:] = [x for x in dirs if not x.startswith(".")]
        for f in files:
            full = os.path.join(d, f)
            rel = os.path.relpath(full, src)
            if any(rel == s or rel.startswith(s.rstrip("/") + "/") for s in skip):
                continue
            data = open(full, "rb").read()
            if os.access(full, os.X_OK):
                EXEC.add(rel)
            if rel.endswith(TEXT):
                data = rewrite(rel, data.decode("utf-8"), cfg).encode("utf-8")
            out[rel] = data
    for d, _, files in os.walk(ADAPTERS):
        for f in files:
            full = os.path.join(d, f)
            rel = os.path.relpath(full, ADAPTERS)
            out[rel] = open(full, "rb").read()
            if os.access(full, os.X_OK):
                EXEC.add(rel)
            else:
                EXEC.discard(rel)
    return out


def sync(files, check=False):
    changed, removed = [], []
    for rel, data in sorted(files.items()):
        dst = os.path.join(OUT, rel)
        if not check and os.path.exists(dst):
            os.chmod(dst, 0o755 if rel in EXEC else 0o644)
        try:
            same = open(dst, "rb").read() == data
        except OSError:
            same = False
        if same:
            continue
        changed.append(rel)
        if not check:
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            tmp = dst + ".vendor-tmp"
            with open(tmp, "wb") as f:
                f.write(data)
            os.chmod(tmp, 0o755 if rel in EXEC else 0o644)
            os.replace(tmp, dst)
    if os.path.isdir(OUT):
        for d, _, fs in os.walk(OUT):
            for f in fs:
                rel = os.path.relpath(os.path.join(d, f), OUT)
                if rel not in files:
                    removed.append(rel)
                    if not check:
                        os.unlink(os.path.join(d, f))
    return changed, removed


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", default=os.environ.get("BRUTEON_SRC", os.path.expanduser("~/src/rice-refs/bruteon")))
    ap.add_argument("--check", action="store_true")
    a = ap.parse_args()
    src = os.path.join(a.src, SUB)
    if not os.path.isdir(src):
        sys.exit(f"vendor: нет {src} — клонируйте github.com/Darkkal44/Bruteon")
    cfg = load_cfg()
    files = collect(src, cfg)
    changed, removed = sync(files, a.check)
    left = [r for r, d in files.items() if r.endswith((".qml", ".js")) and re.search(rb"^\s*import\s+qs\.", d, re.M)]
    print(f"shell/: {len(files)} файлов, изменено {len(changed)}, удалено {len(removed)}" + (" (проверка)" if a.check else ""))
    for r in left:
        print("  остался import qs.*:", r)
    for r in changed[:40]:
        print("  ~", r)


if __name__ == "__main__":
    main()
