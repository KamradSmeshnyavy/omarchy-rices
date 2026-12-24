pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import ".."

// caelestia: вкладки карусели обоев — «Тема», «Библиотека», «Живые» (по мотивам caelestia-aw) — и управление живыми
// обоями. Списки, миниатюры и ролики-превью делает scripts/walls.py; само видео играет owe (движок обоев Omarchy).
QtObject {
  id: root

  readonly property string script: Qt.resolvedUrl("../scripts/walls.py").toString().replace("file://", "")
  readonly property var folders: Array.from(Config.o.launcher.wallpaperFolders)
  readonly property var tabs: [
    { id: "theme", name: Tr.t("Theme", "WallLibrary"), icon: "palette", count: Wallpapers.walls.length },
    { id: "library", name: Tr.t("Library", "WallLibrary"), icon: "photo_library", count: library.length },
    { id: "live", name: Tr.t("Live", "WallLibrary"), icon: "animated_images", count: live.length }
  ]
  property string tab: "theme"
  property var library: []        // [{ key, thumb, label, live, sound }]
  property var live: []
  readonly property var values: tab === "library" ? library : tab === "live" ? live : Wallpapers.walls

  function origin(path) {
    const p = path.split("/")
    return (p[p.length - 2] === "backgrounds" ? p[p.length - 3] : p[p.length - 2]) || ""
  }
  function isLive(path) { return /\.(mp4|m4v|mov|webm|mkv|avi|gif)$/i.test(path) }
  function hasSound(path) { const w = live.find(x => x.key === path); return !!w && w.sound }
  function step(delta) {
    const i = tabs.findIndex(t => t.id === tab)
    pick(tabs[(i + delta + tabs.length) % tabs.length].id)
  }
  // Карусель открывается на вкладке, где стоят текущие обои. auto — вкладку ещё не выбирали: списки могли не дочитаться
  property bool auto: false
  function pick(id) { auto = false; tab = id }
  function openTab(want) {
    auto = !want
    const cur = Wallpapers.currentWall
    tab = want || (!cur || Wallpapers.walls.some(w => w.key === cur) ? "theme" : live.some(w => w.key === cur) ? "live"
      : library.some(w => w.key === cur) ? "library" : "theme")
  }

  property Connections wallWatch: Connections { target: Wallpapers; function onCurrentWallChanged() { if (root.auto) root.openTab("") } }

  function reload() { if (!listProc.running) listProc.running = true }
  property bool made: false       // миниатюры в этом сеансе уже досоздавали
  property Process listProc: Process {
    command: [root.script, "list"].concat(root.folders)
    stdout: StdioCollector {
      onStreamFinished: {
        const got = { library: [], live: [] }
        let missing = false
        for (const line of text.split("\n")) {
          const [kind, path, thumb, sound] = line.split("\t")
          if (!got[kind] || !path) continue
          if (!thumb) missing = true
          got[kind].push({ key: path, thumb: thumb || (root.isLive(path) ? "" : path), label: Wallpapers.label(path).replace(/[. ]\d{3,5}x\d{3,5}$/, ""), sound: sound === "1" })
        }
        // одноимённые (один ролик, перекрашенный под разные темы) — с именем темы или папки
        for (const k of ["library", "live"]) {
          const times = {}
          for (const w of got[k]) times[w.label] = (times[w.label] || 0) + 1
          for (const w of got[k]) if (times[w.label] > 1) w.label += " · " + root.origin(w.key)
        }
        for (const k of ["library", "live"]) if (JSON.stringify(got[k]) !== JSON.stringify(root[k])) root[k] = got[k]
        if (root.auto) root.openTab("")
        if (missing && !root.made) { root.made = true; thumbProc.running = true }
      }
    }
  }
  property Process thumbProc: Process {
    command: [root.script, "thumbs"].concat(root.folders)
    onExited: root.reload()
  }
  onFoldersChanged: { made = false; reload() }

  // Ролик для карточки: готовится, когда на живых обоях задержались
  property string clipFor: ""
  property string clip: ""
  function wantClip(path) {
    if (path === clipFor) return
    clip = ""
    clipFor = path && isLive(path) && Config.o.launcher.livePreview ? path : ""
    clipProc.running = false
    if (clipFor) clipTimer.restart()
    else clipTimer.stop()
  }
  property Timer clipTimer: Timer { interval: 250; onTriggered: { clipProc.path = root.clipFor; clipProc.running = true } }
  property Process clipProc: Process {
    property string path
    command: [root.script, "clip", path]
    stdout: StdioCollector { onStreamFinished: { const f = text.trim(); if (f && clipProc.path === root.clipFor) root.clip = f } }
  }

  // Палитры карточек: что поставят обои при нынешних настройках «Цвета из обоев». Считаются от выбранной карточки к
  // дальним; разбор картинок omarchy-rice-dynamic хранит, так что долго — только в первый раз.
  property var palettes: ({})
  property string palettesFor: ""
  function wantPalettes(wall) {
    if (ControlService.dynSettings !== palettesFor) { palettes = {}; palettesFor = ControlService.dynSettings }
    const all = values.map(w => w.key), at = Math.max(0, all.indexOf(wall))
    const near = i => Math.min(Math.abs(i - at), all.length - Math.abs(i - at))
    const todo = all.map((k, i) => [near(i), k]).sort((a, b) => a[0] - b[0]).map(x => x[1]).filter(k => !palettes[k])
    // прошлый счёт ещё идёт — остановить и начать заново, когда он выйдет
    paletteProc.todo = todo
    paletteProc.again = todo.length > 0
    if (paletteProc.running) paletteProc.running = false
    else paletteProc.start()
  }
  function stopPalettes() { paletteProc.again = false; paletteProc.running = false }
  property Process paletteProc: Process {
    property var todo: []
    property bool again: false
    function start() { if (again) { again = false; running = true } }
    onExited: start()
    command: ["omarchy-rice-dynamic", "palette", "caelestia"].concat(todo)
    stdout: SplitParser {
      onRead: line => {
        const [path, colours] = line.split("\t")
        if (!colours) return
        const next = Object.assign({}, root.palettes)
        next[path] = colours.split(" ")
        root.palettes = next
      }
    }
  }

  // ------------------------------------------------------ живые обои на столе
  readonly property bool playing: isLive(Wallpapers.currentWall)
  // owe.json — общие настройки живых обоев (Customizer → Wallpaper FX); звук ведёт плагин обоев (LiveSound.qml)
  property var owe: ({})
  readonly property bool sound: owe.oweSound === true || owe.oweSound === "true"
  readonly property real volume: owe.oweVolume === undefined ? 0.4 : Math.max(0, Math.min(1, Number(owe.oweVolume) / 100))
  property FileView oweFile: FileView {
    path: Quickshell.env("HOME") + "/.config/omarchy/customizer/owe.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: { try { root.owe = JSON.parse(text()) || {} } catch (e) {} }
  }
  function setOwe(key, value) {
    const next = Object.assign({}, owe)
    next[key] = value
    owe = next
    Quickshell.execDetached(["/usr/bin/python3", "-I", ControlService.customizer, "tweak", key, "set", String(value)])
  }
  function setSound(on) { setOwe("oweSound", on) }
  function setVolume(v) { setOwe("oweVolume", Math.round(v * 100)) }

  property bool paused: false
  function refresh() { statusProc.running = true }
  function setPaused(on) { paused = on; Quickshell.execDetached(["owe", on ? "pause" : "resume"]) }
  property Process statusProc: Process {
    command: ["owe", "status"]
    stdout: StdioCollector { onStreamFinished: { try { root.paused = JSON.parse(text).manual_pause === true } catch (e) {} } }
  }
}
