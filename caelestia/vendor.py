#!/usr/bin/env python3
"""Переносит omacale (AyushKr2003/omacale, GPL-3.0 — Caelestia внутри omarchy-shell) в shell/ почти дословно.

omacale — самостоятельный bar-плагин. У нас он работает внутри kamradsmeshnyavy.bar (при райсе caelestia), поэтому:
  • имена, пути и IPC переименованы omacale → caelestia (в коде и строках; комментарии автора не трогаем), настройки —
    ~/.config/omarchy/caelestia/settings.json;
  • его установщик и «передача» уведомлений / OSD / блокировки не переносятся: они клонируют плагины Omarchy под именем
    <пользователь>.notifications и затёрли бы наши. Вместо них — adapters/services/Handover.qml (пустышка);
  • поверх кладутся adapters/ (тот же относительный путь), затем правки из vendor.json → rewrite (каждая обязана
    сработать: молча отвалившаяся правка — это баг после обновления автора);
  • надписи переводятся: литералы QML, которые есть в adapters/i18n/ru.json, оборачиваются в Tr.t("…") (services/Tr.qml);
    --untranslated покажет похожие на надписи литералы без перевода;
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
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "shell")
ADAPTERS = os.path.join(HERE, "adapters")
TEXT = (".qml", ".js", ".py", ".sh", ".json", ".lua", "qmldir")
COMMENT = re.compile(r"^\s*(//|\*|/\*|#(?!!)|--)")
EXEC = set()
QSB = os.environ.get("QSB", "/usr/lib/qt6/bin/qsb")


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
        # @1, @2 в замене — группы find; обычные \\1 не берём: в коде QML полно обратных косых
        new, n = re.subn(r["find"], lambda m, r=r: re.sub(r"@(\d)", lambda g: m[int(g[1])], r["with"]), text, count=0, flags=re.M | re.S)
        if n != r.get("count", 1):
            bad.append(f"{rel}: правка №{i + 1} сработала {n} раз вместо {r.get('count', 1)} — {r.get('why', '')}")
        out[rel] = new.encode("utf-8")
    for r in cfg["everywhere"]:
        total = 0
        for rel in out:
            if rel.endswith(".qml") and rel.startswith(tuple(r["in"])):
                new, n = re.subn(r["find"], r["with"], out[rel].decode("utf-8"))
                out[rel], total = new.encode("utf-8"), total + n
        if total < r["min"]:
            bad.append(f"общая правка сработала {total} раз, ждали не меньше {r['min']} — {r['why']}")
    if bad:
        sys.exit("vendor: автор изменил код, поправьте vendor.json:\n  " + "\n  ".join(bad))
    return out


# --- перевод -------------------------------------------------------------------------------------------------------
I18N = [os.path.join(ADAPTERS, "i18n", f) for f in ("ru.json", "ru.settings.json")]
# Комментарии и regex-литералы — чтобы кавычки в них не сбивали разбор строк
TOKEN = re.compile(r"""//[^\n]*|/\*.*?\*/|`(?:\\.|[^`\\])*`|'(?:\\.|[^'\\\n])*'|"(?:\\.|[^"\\\n])*"
  |(?<=[(,=:\[!&|?{};])\s*/(?![/*])(?:\\.|\[(?:\\.|[^\]\\\n])*\]|[^/\\\n\[])+/[a-z]*""", re.S | re.X)
COMPARED = re.compile(r"(?:[=!]==?|\bcase|indexOf\(|includes\(|startsWith\(|import|console\.\w+\()\s*$")
KEY = re.compile(r"\s*(?:[=!]==?|\]?\s*\+?=[^=])")
PLURAL = re.compile(r'([\w.]+) \+ \((\1) === 1 \? " ([^"]+)" : " ([^"]+)"\)')
JS_LABEL = re.compile(r'\b(?:label|subtext|text|title|description|placeholder): ("(?:\\.|[^"\\])*")')
JS_STRING = re.compile(r'("(?:\\.|[^"\\\n])*")')
UI = re.compile(r'"(?:[A-Z][a-z]+(?: [^"]*)?|[^"]*[a-z] [a-z][^"]*)"')


def dictionary():
    """ru.json и ru.settings.json — один словарь; одинаковая строка с разным переводом — ошибка (нужен раздел files)."""
    d, bad = {"strings": {}, "files": {}, "plurals": {}}, []
    for path in I18N:
        part = json.load(open(path))
        for s, t in part["strings"].items():
            if d["strings"].setdefault(s, t) != t:
                bad.append(f"«{s}»: {d['strings'][s]} / {t}")
        d["plurals"].update(part["plurals"])
        for name, own in part["files"].items():
            d["files"].setdefault(name, {}).update(own)
    if bad:
        sys.exit("vendor: разные переводы одной строки — разведите через files:\n  " + "\n  ".join(bad))
    return d


def translate(out, cfg):
    """Надписи QML → Tr.t("…"). Сравнения, ключи объектов и импорты не трогаем: там строка — не надпись."""
    d = dictionary()
    out.pop("i18n/ru.settings.json")
    out["i18n/ru.json"] = json.dumps(d, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
    used, left = {("strings", x) for x in cfg["dynamic"]}, []
    for rel in sorted(out):
        if not rel.endswith(".qml") or rel == "services/Tr.qml" or any(rel.startswith(s) for s in cfg["skip"]):
            continue
        name = os.path.basename(rel)[:-4]
        own = d["files"].get(name, {})
        text = out[rel].decode("utf-8")

        def plural(m):
            if m[3] not in d["plurals"]:
                sys.exit(f"vendor: {rel}: нет форм числа для «{m[3]}» в i18n/ru.json")
            used.add(("plurals", m[3]))
            return f'Tr.n({m[1]}, "{m[3]}", "{m[4]}")'

        text = PLURAL.sub(plural, text)
        used.update(("plurals", x) for x in re.findall(r'Tr\.(?:noun|n)\([^,]+, "([^"]+)"', text))

        # вписанное правками vendor.json: Tr.t("…") уже на месте
        used.update(("strings", json.loads(x)) for x in re.findall(r'Tr\.t\(("(?:\\.|[^"\\])*")\)', text))

        def one(m):
            tok = m[0]
            if tok[0] != '"' or COMPARED.search(text, max(0, m.start() - 40), m.start()):
                return tok
            before = text[:m.start()].rstrip()
            after = text[m.end():m.end() + 12]
            if KEY.match(after) or (after.lstrip()[:1] == ":" and before[-1:] in "{,") or before.endswith(("Tr.t(", "Tr.n(")):
                return tok
            s = json.loads(tok) if "\\x" not in tok and "\\'" not in tok else tok[1:-1]
            if s in own:
                used.add((name, s))
                return f'Tr.t({tok}, "{name}")'
            if s in d["strings"] and rel not in cfg["raw"].get(s, []):
                used.add(("strings", s))
                return f"Tr.t({tok})"
            if UI.fullmatch(tok):
                left.append(f"{rel}: {tok}")
            return tok

        new = TOKEN.sub(one, text)
        new = new.replace("Qt.formatDate(", "Tr.date(").replace("Qt.formatDateTime(", "Tr.date(").replace("Qt.locale()", "Tr.locale")
        if new != out[rel].decode("utf-8") and "Tr." in new and not re.search(r'^import "(?:\.|(?:\.\./)*\.\.)"', new, re.M) and "/" in rel:
            sys.exit(f"vendor: {rel}: есть перевод, но файл не импортирует корень оболочки — Tr не найдётся")
        out[rel] = new.encode("utf-8")
    for rel, name in cfg["js"].items():
        # jsAll — модели, где надписи стоят аргументами функций, а не после «label:»
        for m in (JS_STRING if rel in cfg["jsAll"] else JS_LABEL).finditer(out[rel].decode("utf-8")):
            s = json.loads(m[1])
            if s in d["files"].get(name, {}):
                used.add((name, s))
            elif s in d["strings"]:
                used.add(("strings", s))
            elif UI.fullmatch(m[1]):
                left.append(f"{rel}: {m[1]}")
    idle = [f"{k}: {s}" for k, part in (("strings", d["strings"]), ("plurals", d["plurals"]), *d["files"].items()) for s in part if (k, s) not in used]
    return idle, left


def unregistered(out):
    """Живая оболочка (qs://) ищет типы только через qmldir, даже соседний файл; test/compile грузит file:// и не заметит."""
    known = set(re.findall(r"^(?:singleton )?(\w+) ", out["qmldir"].decode("utf-8"), re.M))
    names = {os.path.basename(r)[:-4] for r in out if r.endswith(".qml")} - known
    bad = []
    for rel in out:
        if rel.endswith(".qml"):
            code = TOKEN.sub(lambda m: "" if m[0].startswith("/") else m[0], out[rel].decode("utf-8"))
            for n in set(re.findall(r"(?:^|[\s:])([A-Z]\w*)\s*\{", code)) & names:
                # папку, импортированную явно (omakit), движок читает и без qmldir
                own = [os.path.normpath(os.path.join(os.path.dirname(rel), i)) for i in re.findall(r'^import "([^"]+)"', code, re.M)]
                if f"component {n}:" not in code and not any(os.path.normpath(f"{d}/{n}.qml") in out for d in own):
                    bad.append(f"{n} (в {rel})")
    return sorted(bad)


def shaders(out, cfg):
    """Шейдеры, чей исходник мы правим (vendor.json → qsb), собираем сами: .qsb автора — из его исходника."""
    for rel in cfg["qsb"]:
        built = os.path.join(OUT, rel + ".qsb")
        try:  # исходник тот же — собранное не трогаем: qsb не обещает побайтово одинаковый вывод
            if open(os.path.join(OUT, rel), "rb").read() == out[rel]:
                out[rel + ".qsb"] = open(built, "rb").read()
                continue
        except OSError:
            pass
        with tempfile.TemporaryDirectory() as tmp:
            src = os.path.join(tmp, os.path.basename(rel))
            with open(src, "wb") as f:
                f.write(out[rel])
            subprocess.run([QSB, "--glsl", "100es,120,150", "--hlsl", "50", "--msl", "12", "-o", src + ".qsb", src], check=True)
            out[rel + ".qsb"] = open(src + ".qsb", "rb").read()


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
    ap.add_argument("--untranslated", action="store_true", help="надписи без перевода")
    a = ap.parse_args()
    if not os.path.isfile(os.path.join(a.src, "Bar.qml")):
        sys.exit(f"vendor: нет {a.src} — клонируйте github.com/AyushKr2003/omacale")
    cfg = json.load(open(os.path.join(HERE, "vendor.json")))
    head = subprocess.run(["git", "-C", a.src, "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip()
    if head != cfg["commit"]:
        print(f"vendor: коммит {head[:7]}, а в vendor.json записан {cfg['commit'][:7]} — проверьте и обновите", file=sys.stderr)
    files = collect(a.src, cfg)
    idle, left = translate(files, cfg["i18n"])
    for x in idle:
        print("vendor: перевод ни разу не пригодился —", x, file=sys.stderr)
    if a.untranslated:
        print("\n".join(left))
        return
    bad = unregistered(files)
    if bad:
        sys.exit("vendor: типов нет в qmldir — в живой оболочке не загрузятся:\n  " + "\n  ".join(bad))
    shaders(files, cfg)
    changed, removed = sync(files, a.check)
    print(f"shell/: {len(files)} файлов, изменено {len(changed)}, удалено {len(removed)}" + (" (проверка)" if a.check else ""))
    for r in changed[:20]:
        print("  ~", r)


if __name__ == "__main__":
    main()
