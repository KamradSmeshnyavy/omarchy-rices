#!/usr/bin/env python3
"""Переносит оболочку angelOS (MixaDoDs/AngelOS-Dotfiles, MIT) в shell/ почти дословно.

Его код живёт в Quickshell как корневая оболочка и импортирует модули `qs.config`, `qs.services`, `qs.widgets`…
Внутри плагина Omarchy `qs.` — корень самой Omarchy, поэтому скрипт:
  • копирует замыкание зависимостей от корней из vendor.json (типы ищутся по импортам файла, как в QML);
  • переписывает `import qs.a.b` в относительный `import "../a/b"`, `Quickshell.shellDir` / `shellPath()` —
    в `AngRoot.dir` / `AngRoot.path()` (config/AngRoot.qml — адаптер);
  • пишет qmldir в каждую папку (синглтоны — по `pragma Singleton`);
  • на границе (сервисы из "stop") ставит заглушку с теми же свойствами, сигналами и функциями, что у оригинала;
  • поверх кладёт адаптеры из adapters/ (тот же относительный путь) — они заменяют и оригинал, и заглушку;
  • копирует ассеты из "assets" и применяет "rewrite" (регулярки по всем файлам).

  python3 vendor.py                 собрать shell/ (по умолчанию из ~/src/rice-refs/angelos)
  python3 vendor.py --src DIR       другой клон
  python3 vendor.py --check         только отчёт: сколько файлов, какие заглушки, неразрешённые типы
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
SUB = os.path.join(".config", "quickshell", "angelos")

# QML и Quickshell — их типы не ищем у автора
BUILTIN = set("""Item Rectangle Text Image Row Column Grid Flow Repeater Loader Component Timer Connections
MouseArea Canvas ShaderEffect ShaderEffectSource ListView GridView Flickable PathView ListModel ListElement
Behavior NumberAnimation ColorAnimation SequentialAnimation ParallelAnimation PauseAnimation ScriptAction
PropertyAnimation SmoothedAnimation SpringAnimation State Transition PropertyChanges QtObject Instantiator
FontLoader TextInput TextEdit FocusScope Keys Qt Math JSON Date String Number Object Array Quickshell Process
StdioCollector SplitParser FileView PanelWindow FloatingWindow PopupWindow LazyLoader Variants Scope Singleton
WlrLayershell ScreencopyView IpcHandler SystemClock ShellRoot Hyprland PwObjectTracker Pipewire Mpris
SystemTray Notification NotificationServer UPower TapHandler HoverHandler DragHandler WheelHandler PointHandler
MultiEffect Shape ShapePath PathLine PathArc PathSvg PathQuad PathCubic PathMove Path Window Screen Translate
Rotation Scale Matrix4x4 Gradient GradientStop AnimatedImage AnimatedSprite SoundEffect MediaPlayer AudioOutput
Video FastBlur DropShadow ColorOverlay OpacityMask Glow LinearGradient RadialGradient RowLayout ColumnLayout
GridLayout Layout StackLayout ProxyWindowBase QsWindow WlSessionLock WlSessionLockSurface PamContext
DesktopEntries ToplevelManager Toplevel Region ItemGrabResult Binding Font Locale TextMetrics FontMetrics
NumberAnimation RotationAnimation RotationAnimator OpacityAnimator XAnimator YAnimator ScaleAnimator
UniformAnimator Animation AnchorAnimation ParentAnimation StateGroup Shortcut Clipboard DropArea Drag
""".split())

STR = re.compile(r'"(?:\\.|[^"\\\n])*"|\'(?:\\.|[^\'\\\n])*\'|`[^`]*`')
COMMENT = re.compile(r'//[^\n]*|/\*.*?\*/', re.S)
IMPORT_QS = re.compile(r'^(\s*)import\s+qs((?:\.[A-Za-z0-9_]+)*)[ \t]*(as\s+\w+)?[ \t]*;?[ \t]*(//[^\n]*)?$', re.M)
IMPORT_REL = re.compile(r'^\s*import\s+"([^"]+)"', re.M)


def strip_code(src):
    return COMMENT.sub("", STR.sub('""', src))


class Repo:
    def __init__(self, root):
        self.root = root
        self.dirs = {}  # rel dir -> set of type names
        for d, _, files in os.walk(root):
            rel = os.path.relpath(d, root)
            if rel.startswith((".", "plugins", "tests")) or "/." in rel:
                continue
            names = {f[:-4] for f in files if f.endswith(".qml") and f[0].isupper()}
            if names:
                self.dirs[rel] = names

    def read(self, rel):
        with open(os.path.join(self.root, rel), encoding="utf-8", errors="replace") as f:
            return f.read()

    def import_dirs(self, rel, src):
        here = os.path.dirname(rel) or "."
        out = [here]
        for m in IMPORT_QS.finditer(src):
            mod = m.group(2).lstrip(".")
            out.append(mod.replace(".", "/") if mod else ".")
        for m in IMPORT_REL.finditer(src):
            p = m.group(1)
            if not p.endswith(".js"):
                out.append(os.path.normpath(os.path.join(here, p)))
        return out

    def deps(self, rel):
        """(qml deps, js deps, unresolved names)"""
        src = self.read(rel)
        dirs = self.import_dirs(rel, src)
        code = strip_code(src)
        qml, js, missing = set(), set(), set()
        for m in re.finditer(r'(?<![.\w])([A-Z][A-Za-z0-9_]*)\b', code):
            n = m.group(1)
            if n in BUILTIN:
                continue
            for d in dirs:
                if n in self.dirs.get(d, ()):
                    p = os.path.normpath(os.path.join(d, n + ".qml"))
                    if p != rel:
                        qml.add(p)
                    break
        for m in re.finditer(r'^\s*import\s+"([^"]+\.(?:js|mjs))"', src, re.M):
            js.add(os.path.normpath(os.path.join(os.path.dirname(rel), m.group(1))))
        return qml, js, missing


# ---------- заглушки ----------

LITERAL = re.compile(r'^(-?\d+(\.\d+)?|true|false|null|""|\'\'|"[^"\\]*"|\'[^\'\\]*\'|\[\]|\(\{\}\)|\{\})$')


def top_level_members(src):
    """property/signal/function, объявленные на верхнем уровне корневого объекта."""
    code = STR.sub(lambda m: m.group(0) if len(m.group(0)) < 60 else '""', COMMENT.sub("", src))
    depth, start, members, pragma = 0, None, [], "pragma Singleton" in src
    i, n = 0, len(code)
    line_start = 0
    while i < n:
        c = code[i]
        if c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
        elif c == "\n":
            line_start = i + 1
            if depth == 1:
                rest = code[line_start:code.find("\n", line_start) if code.find("\n", line_start) != -1 else n]
                members.append(rest)
        i += 1
    props, signals, funcs, types = {}, {}, {}, {}
    for line in members:
        s = line.strip()
        m = re.match(r'(?:(?:readonly|required|default)\s+)*property\s+(?:<[^>]*>\s*)?([\w.<>]+)\s+(\w+)\s*(?::\s*(.*))?$', s)
        if m:
            typ, name, val = m.group(1), m.group(2), (m.group(3) or "").strip().rstrip(";")
            if LITERAL.match(val or "x"):
                props[name] = val
            else:
                props[name] = {"bool": "false", "int": "0", "real": "0", "double": "0", "string": '""',
                               "color": '"transparent"', "list<var>": "[]"}.get(typ)
            types[name] = typ
            continue
        m = re.match(r'signal\s+(\w+)\s*(\([^)]*\))?', s)
        if m:
            signals[m.group(1)] = m.group(2) or ""
            continue
        m = re.match(r'function\s+(\w+)\s*\(([^)]*)\)', s)
        if m:
            funcs[m.group(1)] = m.group(2)
    return pragma, props, signals, funcs, types


ARRAYISH = re.compile(r'^\s*(?:\([^)]*\))?\s*\.(?:find|filter|map|some|every|forEach|includes|indexOf|length|slice|concat|reduce|join)\b')


def stub(name, orig_src, used, values=None, returns=None):
    singleton, props, signals, funcs, types = top_level_members(orig_src)
    for u in used:  # то, к чему обращаются, но чего нет на верхнем уровне (вложенные объекты)
        if u not in props and u not in funcs and u not in signals and not u.startswith("on"):
            props[u] = None
    for u, tails in used.items():  # var без литерала: массив, если с ним обращаются как с массивом
        if u in props and props[u] is None and any(ARRAYISH.match(t) for t in tails):
            props[u] = "[]"
    lines = ["// omarchy: заглушка — у оригинала (%s) это часть angelOS вне порта; переопределить в adapters/" % name]
    if singleton:
        lines.append("pragma Singleton")
    lines += ["import QtQuick", "import Quickshell", ""]
    root_type = "Item"
    m = re.search(r'^([A-Z][A-Za-z0-9_]*)\s*\{', COMMENT.sub("", orig_src), re.M)
    if m and m.group(1) in BUILTIN:
        root_type = m.group(1)
    lines.append("Singleton {" if singleton else root_type + " {")
    for k, v in (values or {}).items():  # vendor.json "stub_values": "Тип.свойство" → выражение QML
        if k.startswith(name + "."):
            props[k[len(name) + 1:]] = v
    for p, v in sorted(props.items()):
        if p in ("id", "objectName") or re.match(r'on[A-Z]', p):  # on+Заглавная — обработчик, не свойство
            continue
        lines.append("    property var %s%s" % (p, (": " + v) if v else ""))
    for s, a in sorted(signals.items()):
        lines.append("    signal %s%s" % (s, a))
    for f, a in sorted(funcs.items()):
        ret = "[]" if any(ARRAYISH.match(t) for t in used.get(f, ())) else "false"
        ret = (returns or {}).get(name + "." + f, ret)  # vendor.json "stub_returns": "Тип.функция" → выражение
        lines.append("    function %s(%s) { return %s }" % (f, re.sub(r':\s*[\w.]+', '', a), ret))
    lines.append("}")
    return "\n".join(lines) + "\n"


# ---------- перенос ----------

def rel_import(from_rel, to_dir):
    here = os.path.dirname(from_rel) or "."
    r = os.path.relpath(to_dir, here)
    return "." if r == "." else r


def rewrite(rel, src, cfg, has_qml_in):
    def qs(m):
        mod = m.group(2).lstrip(".").replace(".", "/") or "."
        alias = (" " + m.group(3)) if m.group(3) else ""
        if not has_qml_in(mod):
            return m.group(1) + "// omarchy: import qs%s — модуль вне порта" % m.group(2)
        return '%simport "%s"%s' % (m.group(1), rel_import(rel, mod), alias)

    src = IMPORT_QS.sub(qs, src)
    if "Quickshell.shellDir" in src or "Quickshell.shellPath" in src:
        src = src.replace("Quickshell.shellDir", "AngRoot.dir").replace("Quickshell.shellPath(", "AngRoot.path(")
        cfg_import = 'import "%s"' % rel_import(rel, "config")
        if cfg_import not in src and not rel.startswith("config/"):
            src = re.sub(r'^(import QtQuick\s*)$', r'\1\n' + cfg_import, src, count=1, flags=re.M)
            if cfg_import not in src:
                src = cfg_import + "\n" + src
    for pat, rep in cfg.get("rewrite", []):
        src = re.sub(pat, rep, src)
    return src


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", default=os.path.expanduser("~/src/rice-refs/angelos"))
    ap.add_argument("--check", action="store_true")
    a = ap.parse_args()
    cfg = json.load(open(os.path.join(HERE, "vendor.json"), encoding="utf-8"))
    root = os.path.join(a.src, SUB)
    repo = Repo(root)
    stop = set(cfg["stop"])
    adapters = set()
    if os.path.isdir(ADAPTERS):
        for d, _, files in os.walk(ADAPTERS):
            for f in files:
                adapters.add(os.path.relpath(os.path.join(d, f), ADAPTERS))

    files, js, frontier, stack = set(), set(), {}, list(cfg["roots"])
    while stack:
        p = stack.pop()
        if p in files or p in frontier:
            continue
        name = os.path.basename(p)[:-4]
        if (name in stop and p not in cfg["roots"]) or p in adapters:
            frontier.setdefault(p, {})
            continue
        files.add(p)
        q, j, _ = repo.deps(p)
        js |= j
        stack += [d for d in q if d not in files]

    # чем пользуются у заглушек: Name.member и что идёт следом
    for f in frontier:
        frontier[f] = {}
    for p in files:
        code = strip_code(repo.read(p))
        for f in frontier:
            n = os.path.basename(f)[:-4]
            for m in re.finditer(r'(?<![.\w])%s\.(\w+)' % n, code):
                frontier[f].setdefault(m.group(1), []).append(code[m.end():m.end() + 40])

    out_files = set(files) | set(frontier) | {a_ for a_ in adapters if a_.endswith(".qml")}
    qml_dirs = {os.path.dirname(p) or "." for p in out_files}
    print("файлов автора: %d, js: %d, заглушек: %d, адаптеров: %d" % (
        len(files), len(js), len([f for f in frontier if f not in adapters]), len(adapters)))
    if a.check:
        print("заглушки:", " ".join(sorted(os.path.basename(f)[:-4] for f in frontier if f not in adapters)))
        return

    # Собираем всё в память (путь → байты), потом пишем только изменившееся (атомарно, через .tmp) и удаляем только
    # исчезнувшее из прошлого манифеста. Работающая оболочка (Omarchy грузит shell/ из ~/.local/share/omarchy-angelos)
    # не должна видеть пропавших файлов: полная перезапись роняла Quickshell посреди загрузки типов.
    manifest = os.path.join(OUT, ".vendor-files")
    has_qml_in = lambda d: d in qml_dirs
    outputs = {}

    def put(rel, data, binary=False):
        outputs[rel] = data if binary else data.encode("utf-8")

    for p in sorted(files | js):
        put(p, rewrite(p, repo.read(p), cfg, has_qml_in))
    for p in sorted(frontier):
        if p in adapters:
            continue
        put(p, stub(os.path.basename(p)[:-4], repo.read(p), frontier[p], cfg.get("stub_values"), cfg.get("stub_returns")))
    for p in sorted(adapters):
        with open(os.path.join(ADAPTERS, p), "rb") as f:
            put(p, f.read(), binary=True)
    n_assets = 0
    for pat in cfg.get("assets", []):
        src = os.path.join(root, pat)
        pairs = []
        if os.path.isdir(src):
            for d, _, fs in os.walk(src):
                pairs += [(os.path.join(d, f), os.path.relpath(os.path.join(d, f), root)) for f in fs]
        elif os.path.exists(src):
            pairs = [(src, pat)]
        else:
            print("нет ассета:", pat, file=sys.stderr)
        for s_, r in pairs:
            if r not in outputs:
                with open(s_, "rb") as f:
                    outputs[r] = f.read()
                n_assets += 1
    # qmldir в каждой папке с QML (по тому, что в outputs)
    for d in sorted(qml_dirs):
        entries = []
        for rel in sorted(outputs):
            if (os.path.dirname(rel) or ".") != d:
                continue
            f = os.path.basename(rel)
            if f.endswith(".qml") and f[0].isupper():
                single = re.search(rb'^\s*pragma\s+Singleton', outputs[rel], re.M)
                entries.append(("singleton " if single else "") + "%s 1.0 %s" % (f[:-4], f))
        outputs[os.path.join(d, "qmldir") if d != "." else "qmldir"] = ("\n".join(entries) + "\n").encode()
    with open(os.path.join(a.src, "LICENSE"), "rb") as f:
        outputs["LICENSE"] = f.read()

    changed = 0
    for rel, data in outputs.items():
        dst = os.path.join(OUT, rel)
        try:
            with open(dst, "rb") as f:
                if f.read() == data:
                    continue
        except OSError:
            pass
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        tmp = dst + ".vendor-tmp"
        with open(tmp, "wb") as f:
            f.write(data)
        os.replace(tmp, dst)
        changed += 1
    removed = 0
    if os.path.exists(manifest):
        for r in open(manifest, encoding="utf-8").read().split("\n"):
            f = os.path.normpath(os.path.join(OUT, r))
            if r and r not in outputs and f.startswith(OUT + os.sep) and os.path.isfile(f):
                os.remove(f)
                removed += 1
        for d, _, _ in sorted(os.walk(OUT), key=lambda t: -len(t[0])):
            if d != OUT and not os.listdir(d):
                os.rmdir(d)
    with open(manifest, "w", encoding="utf-8") as fh:
        fh.write("\n".join(sorted(outputs)) + "\n")
    print("изменено файлов: %d, удалено: %d" % (changed, removed))
    print("готово: %s (ассетов %d)" % (OUT, n_assets))


if __name__ == "__main__":
    main()
