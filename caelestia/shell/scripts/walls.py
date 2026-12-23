#!/usr/bin/python3 -I
"""Обои для карусели лаунчера, кроме обоев темы: своя библиотека и живые обои (видео, GIF).

  walls.py list ПАПКА…    TSV: library|live <TAB> путь <TAB> миниатюра или пусто <TAB> 1 — у видео есть звук
  walls.py thumbs ПАПКА…  досоздать недостающие миниатюры (потом list покажет их)
  walls.py clip ФАЙЛ      короткий ролик-превью для карточки (анимированный webp без звука); печатает путь

library — картинки и живые обои из ПАПОК (со вложенными); live — живые обои отовсюду: из ПАПОК, из всех тем и из
~/.config/omarchy/backgrounds. Одинаковые файлы (копии одного райса в разных темах) показываются один раз.
Кэш — ~/.cache/omarchy-caelestia/walls, ключ — путь, размер и время файла.
"""
import concurrent.futures
import glob
import hashlib
import os
import subprocess
import sys

HOME = os.path.expanduser("~")
CACHE = os.path.join(os.environ.get("XDG_CACHE_HOME") or os.path.join(HOME, ".cache"), "omarchy-caelestia/walls")
LIVE = (".mp4", ".m4v", ".mov", ".webm", ".mkv", ".avi", ".gif")
STILL = (".jpg", ".jpeg", ".png", ".webp", ".bmp")
W, H = 640, 360
CLIPS = 60  # сколько роликов-превью хранить


def key(path):
    st = os.stat(path)
    return hashlib.sha1(f"{path}\0{st.st_size}\0{int(st.st_mtime)}".encode()).hexdigest()[:20]


def walk(folder, exts):
    for d, dirs, files in os.walk(os.path.expanduser(folder), followlinks=True):
        # не глубже четырёх уровней: ссылка на самого себя не должна закрутить обход
        if d[len(os.path.expanduser(folder)):].count("/") >= 4:
            dirs[:] = []
        dirs[:] = sorted(x for x in dirs if not x.startswith("."))
        for f in sorted(files):
            if f.lower().endswith(exts) and not f.startswith("."):
                yield os.path.join(d, f)


def unique(paths):
    seen, out = set(), []
    for p in paths:
        real = os.path.realpath(p)
        try:
            ident = (os.path.getsize(real), os.path.splitext(real)[1].lower())
        except OSError:
            continue
        if real in seen or (ident[0] > 100_000 and ident in seen):
            continue
        seen.update((real, ident))
        out.append(real)
    return out


def collect(folders):
    library = unique(p for d in folders for p in walk(d, STILL + LIVE))
    themes = os.path.join(HOME, ".config/omarchy")
    live = [p for p in library if p.lower().endswith(LIVE)]
    for pat in (themes + "/themes/*/backgrounds/*", themes + "/backgrounds/*/*"):
        live += [p for p in sorted(glob.glob(pat)) if p.lower().endswith(LIVE)]
    return library, unique(live)


def thumb(path):
    """Готовая миниатюра: <ключ>.jpg или <ключ>-s.jpg у видео со звуком; нет — ""."""
    base = os.path.join(CACHE, key(path))
    return next((base + end for end in (".jpg", "-s.jpg") if os.path.isfile(base + end)), "")


def ff(*args):
    return subprocess.run(["nice", "-n", "10", "ffmpeg", "-nostdin", "-v", "error", "-y", *args], capture_output=True).returncode == 0


def has_sound(path):
    r = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "a", "-show_entries", "stream=index", "-of", "csv=p=0", path],
                       capture_output=True, text=True)
    return bool(r.stdout.strip())


def make_thumb(path):
    if thumb(path):
        return
    base = os.path.join(CACHE, key(path))
    video = path.lower().endswith(LIVE)
    out = base + ("-s.jpg" if video and not path.lower().endswith(".gif") and has_sound(path) else ".jpg")
    tmp = f"{base}.{os.getpid()}.tmp.jpg"
    fit = f"scale={W}:{H}:force_original_aspect_ratio=increase,crop={W}:{H}"
    # у видео — характерный кадр из первых двух секунд, а не чёрный первый
    if ff("-threads", "1", "-i", path, "-vf", ("thumbnail=48," if video else "") + fit, "-frames:v", "1", "-q:v", "3", tmp):
        os.replace(tmp, out)


def clip(path):
    out = os.path.join(CACHE, key(path) + ".webp")
    if not os.path.isfile(out):
        os.makedirs(CACHE, exist_ok=True)
        tmp = f"{out}.{os.getpid()}.tmp.webp"
        if not ff("-t", "4", "-i", path, "-an", "-vf", f"fps=15,scale={W}:{H}:force_original_aspect_ratio=increase,crop={W}:{H}",
                  "-c:v", "libwebp_anim", "-quality", "60", "-compression_level", "2", "-loop", "0", tmp):
            sys.exit(1)
        os.replace(tmp, out)
        old = sorted(glob.glob(os.path.join(CACHE, "*.webp")), key=os.path.getmtime, reverse=True)
        for f in old[CLIPS:]:
            os.unlink(f)
    print(out)


def main():
    cmd, args = (sys.argv[1] if len(sys.argv) > 1 else ""), sys.argv[2:]
    if cmd == "list":
        for kind, paths in zip(("library", "live"), collect(args)):
            for p in paths:
                if "\t" not in p and "\n" not in p:
                    t = thumb(p)
                    print(kind, p, t, int(t.endswith("-s.jpg")), sep="\t")
    elif cmd == "thumbs":
        os.makedirs(CACHE, exist_ok=True)
        library, live = collect(args)
        with concurrent.futures.ThreadPoolExecutor(4) as ex:
            list(ex.map(make_thumb, dict.fromkeys(live + library)))
    elif cmd == "clip" and args:
        clip(args[0])
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main()
