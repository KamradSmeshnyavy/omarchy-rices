pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// caelestia: файлы для лаунчера («>files»): поиск, недавние, предпросмотр. Работу делает scripts/files.py.
QtObject {
  id: root
  property var rows: []
  property bool busy: false
  property string asked: ""       // запрос, который ищется или уже найден
  property string wanted: ""
  // Строка для панели предпросмотра лаунчера — в виде записи буфера обмена, её рисует ClipboardPreview
  property var preview: null
  property string peekPath: ""

  readonly property string script: String(Qt.resolvedUrl("../scripts/files.py")).replace("file://", "").replace("qs://", "")

  function find(query) { wanted = query.trim(); busy = true; debounce.restart() }
  function peek(path) {
    peekPath = path
    if (path === "") preview = null
    else peekWait.restart()
  }
  function open(row) { Quickshell.execDetached(["gio", "open", row.path]) }
  function reveal(row) { Quickshell.execDetached([script, "reveal", row.path]) }
  function copyPath(row) {
    Quickshell.execDetached(["wl-copy", "--", row.path])
    Toaster.toast(Tr.t("Path copied"), row.path, "content_copy", "success")
  }
  function size(bytes) {
    const u = [Tr.t("B"), Tr.t("KB"), Tr.t("MB"), Tr.t("GB")]
    let i = 0, n = bytes
    while (n >= 1000 && i < 3) { n /= 1000; i++ }
    return Number(n).toLocaleString(Tr.locale, "f", i > 0 && n < 10 ? 1 : 0) + " " + u[i]
  }
  function when(sec) {
    const d = new Date(sec * 1000), now = new Date()
    if (d.toDateString() === now.toDateString()) return Sys.time(d)
    return Tr.date(d, d.getFullYear() === now.getFullYear() ? "d MMM" : "d MMM yyyy")
  }

  property Timer debounce: Timer {
    interval: 90
    onTriggered: {
      // прежний поиск ещё идёт: остановим, новый начнётся в onExited
      if (finder.running) { finder.running = false; return }
      root.asked = root.wanted
      finder.command = [root.script, "find", root.asked]
      finder.running = true
    }
  }
  property Process finder: Process {
    stdout: StdioCollector {
      onStreamFinished: {
        if (root.asked !== root.wanted || text === "") return
        try { root.rows = JSON.parse(text) } catch (e) { root.rows = [] }
        root.busy = false
      }
    }
    onExited: if (root.asked !== root.wanted) root.debounce.restart()
  }
  property Timer peekWait: Timer {
    interval: 70
    onTriggered: {
      if (peeker.running || root.peekPath === "") return
      peeker.command = [root.script, "peek", root.peekPath]
      peeker.running = true
    }
  }
  property Process peeker: Process {
    stdout: StdioCollector {
      onStreamFinished: {
        let r = null
        try { r = JSON.parse(text) } catch (e) { return }
        if (r.path !== root.peekPath) { if (root.peekPath !== "") root.peekWait.restart(); return }
        root.preview = r.text || r.image ? { entryType: "file", path: r.path, previewImage: r.image, fullText: r.text, previewText: "" } : null
      }
    }
  }
}
