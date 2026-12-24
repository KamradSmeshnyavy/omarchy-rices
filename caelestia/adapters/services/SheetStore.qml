pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// caelestia: опции, общие для всех райсов, — окна, эффекты, анимации, мышь, чтение, простой. Хранит и применяет их
// движок панели настроек виджетов (sheet/sheet.py), окно только показывает: ключи «sheet:…» приходят сюда из
// Config.get / Config.set (vendor.json). Опции читаются, когда открыли страницу, где они есть.
QtObject {
  id: root
  readonly property string py: Quickshell.env("HOME") + "/.config/omarchy/plugins/kamradsmeshnyavy.widgets/sheet/sheet.py"
  readonly property string customizer: Quickshell.env("HOME") + "/.config/omarchy/plugins/kamradsmeshnyavy.customizer/backend/run.py"
  readonly property string reader: String(Qt.resolvedUrl("../scripts/sheet-state.py")).replace("file://", "")
  property var values: ({})
  property var missing: []     // нет в этом Hyprland
  property var caps: ({})
  property var own: []         // изменено здесь поверх Customizer: это и умеет вернуть reset()
  property var pending: ({})
  property bool loaded: false
  property bool failed: false
  property bool stale: false

  // Наборы анимаций — те же, что в общей панели (sheet/MotionShared.js)
  readonly property var motions: ({
    calm: { curve: [0.16, 1, 0.3, 1], speed: 0.6, window: "popin 90%", workspace: "slide" },
    balanced: { curve: [0.15, 0.85, 0.25, 1], speed: 1, window: "popin 90%", workspace: "slide" },
    snappy: { curve: [0.3, 1, 0.4, 1], speed: 1.7, window: "popin 60%", workspace: "slide" },
    bouncy: { curve: [0.34, 1.56, 0.64, 1], speed: 1, window: "popin 60%", workspace: "slidefade" }
  })

  function get(key) {
    const v = values[key]
    if (v === undefined && key === "animation.preset") return "theme"
    if (v === undefined && key === "animation.speed") return 1
    return v
  }
  function shown(key, cap) { return missing.indexOf(key) < 0 && (!cap || !loaded || !!caps[cap]) }
  function set(key, value) {
    const e = {}
    if (key === "animation.preset") {
      if (value === "theme") { drop(["animation.preset", "animation.curve", "animation.speed", "animation.window", "animation.workspace"], { animation: null }); return }
      const p = motions[value]
      e["animation.preset"] = value
      if (p) for (const k in p) e["animation." + k] = p[k]
      else if (!values["animation.curve"]) for (const k in motions.balanced) e["animation." + k] = motions.balanced[k]
    } else e[key] = value
    merge(e, e)
  }
  function reset(keys) {
    const e = {}
    for (const k of keys) if (own.indexOf(k) >= 0) e[k] = null
    if (Object.keys(e).some(k => k.indexOf("animation.") === 0)) {
      for (const k in e) if (k.indexOf("animation.") === 0) delete e[k]
      e.animation = null
    }
    own = own.filter(k => keys.indexOf(k) < 0)
    merge({}, e)
  }
  function drop(keys, write) {
    const next = Object.assign({}, values)
    for (const k of keys) delete next[k]
    values = next
    merge({}, write)
  }
  function merge(show, write) {
    values = Object.assign({}, values, show)
    pending = Object.assign({}, pending, write)
    if (stateProc.running) stale = true
    flushTimer.restart()
  }

  property var keys: []
  function need(list) {
    const more = list.filter(k => keys.indexOf(k) < 0)
    if (more.length) keys = keys.concat(more)
    if (list.length) refresh()
  }
  function refresh() {
    if (!keys.length) return
    if (stateProc.running) { stale = true; return }
    stale = false
    stateProc.command = ["/usr/bin/python3", "-I", reader, py].concat(keys)
    stateProc.running = true
  }
  property Process stateProc: Process {
    stdout: StdioCollector { id: out }
    onExited: {
      // пока читали, что-то поменяли или открыли другую страницу: прочитанное устарело
      if (root.stale) { root.later.restart(); return }
      try {
        const d = JSON.parse(out.text)
        root.missing = d.missing
        root.caps = d.caps
        root.own = d.own
        root.values = Object.assign({}, d.values)
        root.loaded = true
        root.failed = false
      } catch (e) {
        root.failed = true
      }
    }
  }
  property Timer flushTimer: Timer {
    interval: 140
    onTriggered: {
      const list = Object.keys(root.pending)
      if (!list.length) return
      if (setProc.running) { restart(); return }
      setProc.command = ["/usr/bin/python3", "-I", root.py, "set"].concat(list.map(k => k + "=" + JSON.stringify(root.pending[k])))
      root.pending = ({})
      setProc.running = true
    }
  }
  property Process setProc: Process { onExited: root.later.restart() }
  property Timer later: Timer { interval: 400; onTriggered: root.refresh() }

  // ------------------------------------------------------------- шрифты
  property var fonts: []       // [{value, label}]
  property string font: ""
  function readFonts() { if (!fontProc.running) fontProc.running = true }
  function setFont(id) {
    if (id === font) return
    font = id
    Quickshell.execDetached(["/usr/bin/python3", "-I", py, "do", "font", id])
  }
  property Process fontProc: Process {
    command: ["/usr/bin/python3", "-I", root.customizer, "list", "fonts"]
    stdout: StdioCollector {
      onStreamFinished: {
        const list = []
        let now = ""
        // подпись \t значение \t … \t текущий \t пояснение \t header
        for (const line of text.split("\n")) {
          const f = line.split("\t")
          if (f.length < 2 || f[5] === "header") continue
          list.push({ value: f[1], label: f[0].replace(/^★ /, "") })
          if (f[3] === "1") now = f[1]
        }
        root.fonts = list
        root.font = now
      }
    }
  }
}
