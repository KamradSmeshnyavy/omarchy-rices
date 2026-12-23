#!/usr/bin/env python3
"""Переносит omacale (AyushKr2003/omacale, GPL-3.0 — Caelestia внутри omarchy-shell) в shell/ почти дословно.

omacale — самостоятельный bar-плагин. У нас он работает внутри kamradsmeshnyavy.bar (при райсе caelestia), поэтому:
  • имена, пути и IPC переименованы omacale → caelestia (в коде и строках; комментарии автора не трогаем), настройки —
    ~/.config/omarchy/caelestia/settings.json;
  • его установщик и «передача» уведомлений / OSD / блокировки не переносятся: они клонируют плагины Omarchy под именем
    <пользователь>.notifications и затёрли бы наши. Вместо них — adapters/services/Handover.qml (пустышка);
  • поверх кладутся adapters/ (тот же относительный путь), затем правки из vendor.json → rewrite (каждая обязана
    сработать: молча отвалившаяся правка — это баг после обновления автора);
  • пишутся только изменившиеся файлы (полная перезапись роняла живой Quickshell), лишние удаляются.

  python3 vendor.py                 собрать shell/ (из ~/src/rice-refs/omacale, OMACALE_SRC)
  python3 vendor.py --check         только отчёт
"""
import argparse
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "shell")
ADAPTERS = os.path.join(HERE, "adapters")
TEXT = (".qml", ".js", ".py", ".sh", ".json", ".lua", "qmldir")
COMMENT = re.compile(r"^\s*(//|\*|/\*|#(?!!)|--)")
EXEC = set()


def rename(line):
    """omacale → caelestia в строке кода; ссылку на репозиторий автора оставляем."""
    if COMMENT.match(line) or "github.com/" in line:
        return line
    line = line.replace("/.config/omacale", "/.config/omarchy/caelestia")
    return line.replace("omacale.bar", "caelestia").replace("omacale", "caelestia").replace("Omacale", "Caelestia")


def collect(src, cfg):
    out, used = {}, set()
    skip = cfg["skip"]
    for d, dirs, files in os.walk(src):
        dirs[:] = [x for x in dirs if not x.startswith(".")]
        for f in files:
            full = os.path.join(d, f)
            rel = os.path.relpath(full, src)
            if f.startswith(".") or any(rel == s or rel.startswith(s.rstrip("/") + "/") for s in skip):
                continue
            data = open(full, "rb").read()
            dst = cfg["move"].get(rel, rel)
            if os.access(full, os.X_OK):
                EXEC.add(dst)
            if rel.endswith(TEXT):
                data = "".join(rename(l) for l in data.decode("utf-8").splitlines(True)).encode("utf-8")
            out[dst] = data
    for d, _, files in os.walk(ADAPTERS):
        for f in files:
            full = os.path.join(d, f)
            rel = os.path.relpath(full, ADAPTERS)
            out[rel] = open(full, "rb").read()
            (EXEC.add if os.access(full, os.X_OK) else EXEC.discard)(rel)
    bad = []
    for i, r in enumerate(cfg["rewrite"]):
        rel = r["file"]
        text = out.get(rel, b"").decode("utf-8")
        new, n = re.subn(r["find"], lambda m, r=r: r["with"], text, count=0, flags=re.M | re.S)
        if n != r.get("count", 1):
            bad.append(f"{rel}: правка №{i + 1} сработала {n} раз вместо {r.get('count', 1)} — {r.get('why', '')}")
        out[rel] = new.encode("utf-8")
    if bad:
        sys.exit("vendor: автор изменил код, поправьте vendor.json:\n  " + "\n  ".join(bad))
    return out


def sync(files, check):
    changed, removed = [], []
    for rel, data in sorted(files.items()):
        dst = os.path.join(OUT, rel)
        mode = 0o755 if rel in EXEC else 0o644
        try:
            same = open(dst, "rb").read() == data and (os.stat(dst).st_mode & 0o777) == mode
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
            os.chmod(tmp, mode)
            os.replace(tmp, dst)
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
    ap.add_argument("--src", default=os.environ.get("OMACALE_SRC", os.path.expanduser("~/src/rice-refs/omacale")))
    ap.add_argument("--check", action="store_true")
    a = ap.parse_args()
    if not os.path.isfile(os.path.join(a.src, "Bar.qml")):
        sys.exit(f"vendor: нет {a.src} — клонируйте github.com/AyushKr2003/omacale")
    cfg = json.load(open(os.path.join(HERE, "vendor.json")))
    head = subprocess.run(["git", "-C", a.src, "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip()
    if head != cfg["commit"]:
        print(f"vendor: коммит {head[:7]}, а в vendor.json записан {cfg['commit'][:7]} — проверьте и обновите", file=sys.stderr)
    changed, removed = sync(files := collect(a.src, cfg), a.check)
    print(f"shell/: {len(files)} файлов, изменено {len(changed)}, удалено {len(removed)}" + (" (проверка)" if a.check else ""))
    for r in changed[:20]:
        print("  ~", r)


if __name__ == "__main__":
    main()
