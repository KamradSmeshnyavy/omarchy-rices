#!/usr/bin/python3 -I
"""Поиск файлов для лаунчера (режим «>files»).

  files.py find ЗАПРОС   JSON-список строк; пустой запрос — недавние файлы
  files.py peek ФАЙЛ     JSON {path, text, image}: что показать в панели предпросмотра
  files.py reveal ФАЙЛ   открыть папку файла (yazi — сразу с курсором на нём)
  files.py stat ФАЙЛ…    те же строки для готового списка путей (полка)

Ищет fd в домашней папке: скрытое и перечисленное в .gitignore не показывается. Слова запроса нужны все, в любом порядке;
сначала — в имени, и только если там пусто — во всём пути.
"""
import json
import mimetypes
import os
import re
import subprocess
import sys
import time
import urllib.parse

HOME = os.path.expanduser("~")
LIMIT = 40
SKIP = ("node_modules", "__pycache__", "target", ".git", "pkg", "vendor")
KIND = {"image": "image", "video": "movie", "audio": "music_note", "text": "description", "font": "text_fields"}
EXT = {"pdf": "picture_as_pdf", "zip": "folder_zip", "7z": "folder_zip", "rar": "folder_zip", "gz": "folder_zip", "xz": "folder_zip",
       "zst": "folder_zip", "tar": "folder_zip", "iso": "album", "torrent": "download", "docx": "article", "doc": "article",
       "odt": "article", "rtf": "article", "xlsx": "table", "xls": "table", "ods": "table", "csv": "table", "pptx": "slideshow",
       "ppt": "slideshow", "odp": "slideshow", "epub": "menu_book", "fb2": "menu_book", "djvu": "menu_book",
       "desktop": "apps", "apk": "android", "db": "database", "sqlite": "database"}
CODE = set("py js ts tsx jsx qml lua rs go c h cpp hpp java kt sh nu zsh fish json yaml yml toml css scss html xml sql nix vim conf ini frag glsl".split())
THUMB = {"png", "jpg", "jpeg", "webp", "gif", "bmp", "svg"}


def row(path, st=None):
    try:
        st = st or os.stat(path)
    except OSError:
        return None
    path = path.rstrip("/") or "/"
    is_dir = os.path.isdir(path)
    ext = "" if is_dir else os.path.splitext(path)[1].lower().lstrip(".")
    mime = mimetypes.guess_type(path)[0] or ""
    icon = "folder" if is_dir else EXT.get(ext) or ("code" if ext in CODE else KIND.get(mime.split("/")[0], "draft"))
    folder = os.path.dirname(path)
    if folder == HOME or folder.startswith(HOME + "/"):
        folder = "~" + folder[len(HOME):]
    return {"file": True, "path": path, "name": os.path.basename(path) or path, "folder": folder, "icon": icon, "dir": is_dir,
            "thumb": path if ext in THUMB and st.st_size < 30_000_000 else "", "size": 0 if is_dir else st.st_size, "mtime": int(st.st_mtime)}


def pattern(word):
    """Слово как есть, но «е» и «ё» — одна буква."""
    return re.sub("[её]", "[её]", re.escape(word))


def plain(text):
    return text.lower().replace("ё", "е")


def fd(words, *extra):
    cmd = ["fd", "--absolute-path", "--color", "never", "--type", "f", "--type", "d", "--ignore-case"]
    for s in SKIP:
        cmd += ["--exclude", s]
    cmd += extra
    for w in words[1:]:
        cmd += ["--and", pattern(w)]
    # «--» — слово с дефиса не должно стать флагом
    cmd += ["--", pattern(words[0]) if words else "", HOME]
    try:
        return subprocess.run(cmd, capture_output=True, text=True, errors="replace", timeout=8).stdout.splitlines()
    except (OSError, subprocess.TimeoutExpired):
        return []


def score(path, words, now):
    """Меньше — выше: точное имя, начало имени, начало слова, просто вхождение; дальше — глубина и свежесть."""
    name = plain(os.path.basename(path.rstrip("/")))
    stem = os.path.splitext(name)[0]
    s = 0
    for w in words:
        s += 0 if w in (name, stem) else 1 if name.startswith(w) else 2 if re.search(r"[\W_]" + re.escape(w), name) else 3 if w in name else 4
    try:
        st = os.stat(path)
    except OSError:
        return None
    days = max(0, now - st.st_mtime) / 86400
    fresh = 0 if days < 2 else 0.4 if days < 14 else 0.8 if days < 90 else 1.2
    return s * 2 + path[len(HOME):].count("/") * 0.25 + fresh, st


def find(query):
    words = plain(query).split()
    if not words:
        return recent()
    hits = fd(words) if not any("/" in w for w in words) else []
    if not hits:
        hits = fd(words, "--full-path")
        # сам путь к домашней папке — не совпадение
        hits = [h for h in hits if all(w in plain(h[len(HOME):]) for w in words)]
    now, scored = time.time(), []
    # на «a» совпадёт полдиска: stat — только у лучших по имени и глубине
    if len(hits) > 3000:
        hits.sort(key=lambda p: (not os.path.basename(p.rstrip("/")).lower().startswith(words[0]), p.count("/"), len(p)))
        hits = hits[:3000]
    for p in hits:
        s = score(p, words, now)
        if s:
            scored.append((s[0], p, s[1]))
    scored.sort(key=lambda x: (x[0], x[1]))
    return [r for r in (row(p, st) for _, p, st in scored[:LIMIT]) if r]


def recent():
    """Недавно открытые программами (recently-used.xbel) и недавно изменённые в домашней папке."""
    seen = {}
    try:
        text = open(os.path.join(HOME, ".local/share/recently-used.xbel"), errors="replace").read()
    except OSError:
        text = ""
    for m in re.finditer(r'<bookmark href="file://([^"]+)"[^>]*?visited="([^"]+)"', text):
        path = urllib.parse.unquote(m[1].replace("&amp;", "&").replace("&apos;", "'"))
        try:
            when = time.mktime(time.strptime(m[2][:19], "%Y-%m-%dT%H:%M:%S")) - time.timezone
        except ValueError:
            continue
        if path.startswith(HOME + "/") and "/." not in path[len(HOME):] and os.path.isfile(path):
            seen[path] = max(when, seen.get(path, 0))
    for path in fd([], "--changed-within", "3d")[:4000]:
        if not path.endswith("/"):
            try:
                seen[path] = max(os.stat(path).st_mtime, seen.get(path, 0))
            except OSError:
                pass
    top = sorted(seen, key=lambda p: -seen[p])[:LIMIT]
    return [r for r in map(row, top) if r]


def peek(path):
    r = row(path)
    if not r:
        return {"path": path, "text": "", "image": ""}
    if r["thumb"]:
        return {"path": path, "text": "", "image": path}
    if r["dir"]:
        try:
            names = sorted((e for e in os.scandir(path) if not e.name.startswith(".")), key=lambda e: (not e.is_dir(), e.name.lower()))
        except OSError:
            names = []
        more = f"\n… +{len(names) - 60}" if len(names) > 60 else ""
        return {"path": path, "text": "\n".join(e.name + ("/" if e.is_dir() else "") for e in names[:60]) + more, "image": ""}
    try:
        with open(path, "rb") as f:
            raw = f.read(8192)
    except OSError:
        raw = b""
    text = "" if b"\0" in raw else raw.decode("utf-8", "replace")
    # двоичный файл: лучше ничего, чем мусор
    if text.count("\ufffd") > len(text) / 50 + 1:
        text = ""
    return {"path": path, "text": text, "image": ""}


def reveal(path):
    folder = path if os.path.isdir(path) else os.path.dirname(path)
    app = subprocess.run(["xdg-mime", "query", "default", "inode/directory"], capture_output=True, text=True).stdout.strip()
    cmd = ["gtk-launch", app, path] if "yazi" in app else ["gio", "open", folder]
    subprocess.Popen(cmd, start_new_session=True)


if __name__ == "__main__":
    what, args = sys.argv[1], sys.argv[2:]
    if what == "reveal":
        reveal(args[0])
    else:
        out = find(args[0] if args else "") if what == "find" else peek(args[0]) if what == "peek" else [r for r in map(row, args) if r]
        print(json.dumps(out, ensure_ascii=False))
