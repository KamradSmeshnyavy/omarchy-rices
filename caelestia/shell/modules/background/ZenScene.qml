import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import "../.."

// caelestia: стол варианта Zen — огромные часы, которые заходят за объект обоев, и строка песни над визуализатором.
// Окна на слое bottom, каждое размером в своё содержимое; часы перерисовываются раз в минуту. Маску объекта и место для
// часов считает scripts/zen-place.py один раз на обои; пока вырезка в очереди (первый показ обоев), часы стоят поверх.
Scope {
  id: root
  required property var screen
  readonly property var monitor: Hyprland.monitorFor(screen)
  readonly property var opts: Config.o.look.zen   // clock, depth, scale, lyrics
  readonly property real size: Math.max(0.3, Math.min(1.6, opts.scale))
  onSizeChanged: resized.restart()
  Timer { id: resized; interval: 500; onTriggered: if (root.wall) placeProc.go() }
  // Стол виден: на нём нет ни одного окна в плитке (как у визуализатора Caelestia).
  readonly property bool deskShown: {
    const ws = monitor ? monitor.activeWorkspace : null
    const tl = ws && ws.toplevels ? ws.toplevels.values : []
    return tl.every(t => t.lastIpcObject && t.lastIpcObject.floating)
  }

  // floating лежит в lastIpcObject: Quickshell обновляет его только по просьбе.
  Component.onCompleted: Hyprland.refreshToplevels()
  Connections {
    target: Hyprland
    function onRawEvent(e) {
      if (["changefloatingmode", "openwindow", "closewindow", "movewindow"].indexOf(e.name) >= 0) Hyprland.refreshToplevels()
    }
  }

  // ------------------------------------------------------------- обои
  property string wall: ""
  property string mask: ""
  property point spot: Qt.point(0.5, 0.24)
  property real lum: 0.3
  property int tries: 0
  onWallChanged: { tries = 0; if (wall) placeProc.go() }
  Process {
    id: link
    command: ["readlink", "-f", Quickshell.env("HOME") + "/.local/state/omarchy/current/background"]
    stdout: StdioCollector { onStreamFinished: { const p = String(text).trim(); if (p) root.wall = p } }
  }
  Timer { interval: 4000; running: true; repeat: true; triggeredOnStart: true; onTriggered: link.running = true }
  Connections { target: Wallpapers; function onCurrentWallChanged() { link.running = true } }
  Process {
    id: placeProc
    function go() {
      if (Wallpapers.isVideo(root.wall)) { root.mask = ""; root.spot = Qt.point(0.5, 0.24); return }
      running = false
      command = ["/usr/bin/python3", Qt.resolvedUrl("../../scripts/zen-place.py").toString().replace("file://", ""), root.wall,
        String(root.screen.width), String(root.screen.height),
        (card.implicitWidth / root.screen.width).toFixed(4), (card.implicitHeight / root.screen.height).toFixed(4)]
      running = true
    }
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          const d = JSON.parse(text)
          root.mask = d.mask
          root.spot = Qt.point(d.x, d.y)
          root.lum = d.lum
          // Вырезка объекта новых обоев идёт в фоне (секунды на видеокарте, десятки — на процессоре).
          if (d.wait && root.tries++ < 20) again.restart()
        } catch (e) {}
      }
    }
  }
  Timer { id: again; interval: 6000; onTriggered: placeProc.go() }

  // ------------------------------------------------------------- цвета
  // Тон — по обоям под часами, а не по теме: светлые обои в тёмной теме бывают.
  readonly property bool lightInk: lum < 0.55
  readonly property color ink: lightInk === !Colours.light ? Colours.m3primary : Colours.m3inversePrimary
  readonly property color inkSoft: lightInk ? Qt.tint(ink, "#a0ffffff") : Qt.darker(ink, 1.8)

  // -------------------------------------------------------------- часы
  PanelWindow {
    id: clockWin
    screen: root.screen
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "caelestia-zen-clock"
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {}
    anchors { top: true; left: true }
    margins {
      left: Math.round(Math.max(0, Math.min(root.screen.width - width, root.spot.x * root.screen.width - width / 2)))
      top: Math.round(Math.max(0, root.spot.y * root.screen.height - height / 2))
    }
    implicitWidth: Math.ceil(card.implicitWidth)
    implicitHeight: Math.ceil(card.implicitHeight)

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Item {
      id: card
      implicitWidth: Math.ceil(col.implicitWidth) + Tk.padding.large * 2
      implicitHeight: Math.ceil(col.implicitHeight)
      width: implicitWidth
      height: implicitHeight
      // За окнами в плитке часы гаснут: в щелях между ними они только рябят.
      opacity: root.deskShown && root.opts.clock ? 1 : 0
      visible: opacity > 0
      Behavior on opacity { Anim { type: "slowEffects" } }
      layer.enabled: true
      layer.smooth: true
      layer.samplerName: "source"
      layer.effect: ShaderEffect {
        property variant field: fieldImg
        property real behind: fieldImg.status === Image.Ready && root.opts.depth ? 1 : 0
        Behavior on behind { Anim { type: "effects" } }
        // Обои заполняют экран с обрезкой по центру; карта — та же картинка целиком.
        readonly property real k: fieldImg.implicitWidth > 0 ? Math.max(root.screen.width / fieldImg.implicitWidth, root.screen.height / fieldImg.implicitHeight) : 1
        readonly property real iw: Math.max(1, fieldImg.implicitWidth * k)
        readonly property real ih: Math.max(1, fieldImg.implicitHeight * k)
        property vector4d area: Qt.vector4d(
          (clockWin.margins.left + (iw - root.screen.width) / 2) / iw, (clockWin.margins.top + (ih - root.screen.height) / 2) / ih,
          card.width / iw, card.height / ih)
        fragmentShader: Qt.resolvedUrl("../../shaders/zenclock.frag.qsb")
      }

      ColumnLayout {
        id: col
        anchors.centerIn: parent
        spacing: -Math.round(big.font.pointSize * 0.12)
        MText {
          Layout.alignment: Qt.AlignHCenter
          text: Tr.date(clock.date, "dddd, d MMMM")
          font.pointSize: Math.max(12, root.screen.height * 0.022 * Math.sqrt(root.size))
          font.letterSpacing: 2
          weight: Font.DemiBold
          color: root.inkSoft
        }
        MText {
          id: big
          Layout.alignment: Qt.AlignHCenter
          text: Sys.hour(clock.date) + ":" + Qt.formatTime(clock.date, "mm")
          font.family: Tk.clock
          axes: ({})
          weight: Font.Black
          font.pointSize: Math.max(48, root.screen.height * 0.2 * root.size)
          font.letterSpacing: -4
          renderType: Text.QtRendering
          color: root.ink
        }
      }
    }
    Image { id: fieldImg; visible: false; asynchronous: true; mipmap: false; source: root.mask ? "file://" + root.mask : "" }
  }

  // ------------------------------------------------------ строка песни
  readonly property var player: Sys.player
  readonly property bool singing: opts.lyrics && deskShown && !!player && player.isPlaying
  property int line: -1
  Timer {
    running: root.singing && Sys.lyricsState === "ready"
    interval: 400; repeat: true; triggeredOnStart: true
    onTriggered: { root.player.positionChanged(); root.line = Sys.lyricIndexAt(root.player.position) }
  }
  readonly property string now: Sys.lyricsState === "ready" ? (line >= 0 && Sys.lyrics[line] ? Sys.lyrics[line].text || "♪" : "♪")
    : player ? String(player.trackTitle || "") : ""
  readonly property string next: Sys.lyricsState === "ready" ? (Sys.lyrics[line + 1] ? Sys.lyrics[line + 1].text : "")
    : player ? String(player.trackArtist || "") : ""

  LazyLoader {
    active: root.singing || lyricLinger.running
    PanelWindow {
      screen: root.screen
      color: "transparent"
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.namespace: "caelestia-zen-lyrics"
      WlrLayershell.layer: WlrLayer.Bottom
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
      mask: Region {}
      anchors { bottom: true }
      margins.bottom: Math.round(root.screen.height * 0.2)
      implicitWidth: Math.round(root.screen.width * 0.7)
      implicitHeight: Math.ceil(words.implicitHeight) + 8
      ColumnLayout {
        id: words
        anchors.centerIn: parent
        width: parent.width
        spacing: Tk.spacing.extraSmall
        opacity: root.singing ? 1 : 0
        Behavior on opacity { Anim { type: "effects" } }
        Component.onCompleted: opacity = Qt.binding(() => root.singing ? 1 : 0)
        MText {
          Layout.fillWidth: true
          horizontalAlignment: Text.AlignHCenter
          text: root.now
          animate: true
          elide: Text.ElideRight
          weight: Font.Bold
          font.pointSize: Math.max(14, root.screen.height * 0.026)
          font.letterSpacing: 0.6
          color: Colours.m3onSurface
          style: Text.Outline
          styleColor: Qt.alpha(Colours.m3surface, 0.55)
        }
        MText {
          Layout.fillWidth: true
          horizontalAlignment: Text.AlignHCenter
          text: root.next
          elide: Text.ElideRight
          font.pointSize: Math.max(10, root.screen.height * 0.017)
          font.letterSpacing: 0.5
          weight: Font.Medium
          color: Qt.alpha(Colours.m3onSurface, 0.85)
          style: Text.Outline
          styleColor: Qt.alpha(Colours.m3surface, 0.55)
        }
      }
    }
  }
  onSingingChanged: if (!singing) lyricLinger.restart()
  Timer { id: lyricLinger; interval: Tk.durations.large }
}
