pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// caelestia: полка — файлы, отложенные, чтобы перетащить их куда-нибудь потом. Хранит только пути: сами файлы не копируются
// и не удаляются. Список переживает перезапуск.
QtObject {
  id: root
  property var paths: []
  property var rows: []
  property bool over: false        // над полкой или краем экрана держат файл
  property bool dragging: false    // тащат с полки
  // Пока true, нижняя панель не закрывается: при перетаскивании обычных событий мыши нет, и она решила бы, что курсор ушёл
  readonly property bool hold: over || dragging || linger.running
  onOverChanged: if (!over) linger.restart()
  onDraggingChanged: if (!dragging) linger.restart()

  function add(list) {
    const next = paths.slice()
    for (const p of list) if (p && next.indexOf(p) < 0) next.push(p)
    const n = next.length - paths.length
    if (n) save(next)
    return n
  }
  function addUrls(urls) {
    const list = []
    for (const u of urls) {
      const s = String(u)
      if (s.startsWith("file://")) list.push(decodeURIComponent(s.replace(/^file:\/\/[^/]*/, "")).replace(/(.)\/$/, "$1"))
    }
    return add(list)
  }
  function remove(path) { save(paths.filter(p => p !== path)) }
  function clear() { save([]) }
  function uris(list) { return list.map(p => "file://" + p.split("/").map(encodeURIComponent).join("/")).join("\r\n") + "\r\n" }
  function copyAll() {
    Quickshell.execDetached(["wl-copy", "--type", "text/uri-list", "--", uris(paths)])
    Toaster.toast(Tr.t("Files copied"), Tr.t("Paste them in a file manager or a chat"), "content_copy", "success")
  }
  function save(next) { paths = next; file.setText(JSON.stringify(next) + "\n"); refresh() }
  // Удалённые и переименованные пропадают из показа, но не из списка: диск могли просто отключить
  function refresh() {
    if (paths.length === 0) { rows = []; return }
    stat.command = [FileService.script, "stat"].concat(paths)
    stat.running = false
    stat.running = true
  }

  property Timer linger: Timer { interval: 900 }
  property FileView file: FileView {
    path: Quickshell.env("HOME") + "/.local/state/omarchy/caelestia-shelf.json"
    printErrors: false
    atomicWrites: true
    onLoaded: { try { root.paths = JSON.parse(text()) } catch (e) { root.paths = [] } root.refresh() }
  }
  property Process stat: Process {
    stdout: StdioCollector {
      onStreamFinished: { if (text === "") return; try { root.rows = JSON.parse(text) } catch (e) { root.rows = [] } }
    }
  }
}
