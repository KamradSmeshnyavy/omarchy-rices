import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import "../.."

// caelestia: живой остров у середины верхнего края. Notch — выступ, Islands и Skew — средний кусок бара, Solo — вся
// оболочка. Форму рисует общая фигура рамки (ScreenScope, dRect): остров и панели, что из него растут, — одна капля.
// Здесь только содержимое и размер.
// Что показать, решает `kind`: громкость/яркость → уведомление → таймер → музыка → часы. Наведение раскрывает музыку и
// часы. Опрашивает только то, что видно; без музыки и таймера остров перерисовывается раз в минуту.
Item {
  id: root

  required property var scope
  // Дашборд раскрыт — остров под ним погашен.
  property bool covered: false
  property bool hovered: false
  // Solo под курсором раскрывается в бар (BarContent), остров остаётся под ним строкой плеера
  readonly property bool under: Tk.solo && scope.barHover && playing && on.media && !(scope.osd && scope.cfg.osd.enabled) && !note
  // Islands и Skew: наведение на часы сразу открывает дашборд (если это не выключено), сам остров не раскрывается
  readonly property bool opensDash: Tk.segs && kind !== "note" && kind !== "voice" && scope.cfg.dashboard.enabled && scope.cfg.dashboard.showOnHover
  readonly property bool wide: (Tk.solo ? under || kind === "note" && hovered : hovered && !opensDash) && !covered

  // стиль часов общий с баром
  readonly property string clockLook: Config.o.bar.clock.style
  readonly property bool styled: clockLook !== "plain"

  readonly property var on: Config.o.look.island   // что показывать: media, timer, notes
  readonly property var player: Sys.player
  readonly property bool playing: !!player && player.isPlaying
  readonly property var note: on.notes && NotifService.popupsEnabled && scope.toastsHere && !scope.sidebar ? NotifService.popups[0] || null : null

  // ---------------------------------------------------------- таймер
  // Общий таймер райсов (плагин widgets, TimerState.qml) и фокус-таймер бара: оба пишут файл состояния.
  property real timerEnd: 0
  property real timerLen: 0
  property real focusEnd: 0
  property bool focusBreak: false
  property real now: Date.now()
  readonly property bool timing: timerEnd > now || focusEnd > now
  readonly property real remains: Math.max(0, (timerEnd > now ? timerEnd : focusEnd) - now)
  function clockText(ms) {
    const s = Math.ceil(ms / 1000), h = Math.floor(s / 3600), m = Math.floor(s % 3600 / 60), x = s % 60
    return (h ? h + ":" + String(m).padStart(2, "0") : String(m)) + ":" + String(x).padStart(2, "0")
  }
  function read(view, fn) { try { fn(JSON.parse(view.text())) } catch (e) {} root.now = Date.now() }
  readonly property string state_: Quickshell.env("HOME") + "/.local/state/omarchy/"
  FileView {
    id: timerFile
    path: root.state_ + "timer.json"
    watchChanges: true; printErrors: false
    onFileChanged: reload()
    onLoaded: root.read(timerFile, d => { root.timerEnd = Number(d.timerEnd) || 0; root.timerLen = Number(d.timerLen) || 0 })
  }
  FileView {
    id: focusFile
    path: root.state_ + "focus-timer.json"
    watchChanges: true; printErrors: false
    onFileChanged: reload()
    onLoaded: root.read(focusFile, d => { root.focusEnd = d.running ? Number(d.endsAt) || 0 : 0; root.focusBreak = d.phase === "break" })
  }
  Timer { interval: 1000; repeat: true; running: root.timing; onTriggered: root.now = Date.now() }

  // ------------------------------------------------- громкость и яркость
  property string osdKind: "volume"
  Connections {
    target: OsdService
    function onVolumeChanged() { root.osdKind = "volume" }
    function onMutedChanged() { root.osdKind = "volume" }
    function onBrightnessChanged() { root.osdKind = "brightness" }
  }
  readonly property real osdValue: osdKind === "brightness" ? OsdService.brightness : OsdService.volume

  // Solo: бара не видно — после смены стола остров недолго показывает, на каком вы
  readonly property var monitor: Hyprland.monitorFor(scope.screen)
  readonly property int desk: monitor && monitor.activeWorkspace ? monitor.activeWorkspace.id : 1
  property bool deskShown: false
  onDeskChanged: if (Tk.solo) { deskShown = true; deskHide.restart() }
  Timer { id: deskHide; interval: 1100; onTriggered: root.deskShown = false }

  // Строка песни вместо названия, пока её поют; в проигрыше и без текста — название. Место в песне спрашиваем
  // дважды в секунду и только пока строка видна.
  readonly property bool singing: kind === "media" && on.lyrics && !wide && !covered && Sys.lyricsState === "ready"
  property int line: -1
  readonly property string sung: singing && line >= 0 && Sys.lyrics[line] ? String(Sys.lyrics[line].text || "").trim() : ""
  function follow() { if (player) { player.positionChanged(); line = Sys.lyricIndexAt(player.position) } }
  onSingingChanged: { line = -1; if (singing) follow() }
  Timer { interval: 500; repeat: true; running: root.singing; onTriggered: root.follow() }

  // Islands и Skew: громкость — своей панелью сбоку
  readonly property string kind: scope.osd && scope.cfg.osd.enabled && !Tk.segs ? "osd" : DictationService.active ? "voice" : note ? "note" : deskShown && !scope.barHover ? "desk" : timing && on.timer ? "timer" : playing && on.media ? "media" : "clock"

  // ------------------------------------------------------------ размер
  readonly property real pad: Tk.padding.large
  readonly property real restHeight: Tk.segs ? Tk.barWidth : Tk.px(38)
  readonly property Item face: ({ osd: osdFace, voice: voiceFace, note: noteFace, timer: timerFace, media: mediaFace, desk: deskFace, clock: clockFace })[kind]
  implicitWidth: Math.round(face.implicitWidth + pad * 2)
  implicitHeight: Math.round(face.implicitHeight > restHeight - Tk.padding.small ? face.implicitHeight + Tk.padding.medium * 2 : restHeight)

  component Face: RowLayout {
    property string name
    readonly property bool on: root.kind === name
    anchors.centerIn: parent
    spacing: Tk.spacing.medium
    opacity: on ? 1 : 0
    scale: on ? 1 : 0.9
    visible: opacity > 0
    Behavior on opacity { Anim { type: on ? "effects" : "fastEffects" } }
    Behavior on scale { Anim { type: "fastSpatial" } }
  }

  StateLayer {
    id: layer
    showHoverBackground: false
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    onClicked: e => {
      if (root.kind === "voice") DictationService.toggle()
      else if (root.kind === "note") { if (e && e.button !== Qt.LeftButton) NotifService.dismissPopup(root.note); else NotifService.invokePopup(root.note) }
      else if (e && e.button === Qt.RightButton) root.scope.host.toggle("sidebar")
      else if (e && e.button === Qt.MiddleButton && root.player) root.player.togglePlaying()
      else root.scope.host.toggle("dashboard", root.kind === "media" ? "media" : "")
    }
    onWheel: w => OsdService.stepVolume(w.angleDelta.y > 0 ? 1 : -1)
  }

  // -------------------------------------------------------------- часы
  Face {
    id: clockFace
    name: "clock"
    SystemClock { id: clock; precision: SystemClock.Minutes }
    MText {
      text: Tr.date(clock.date, "ddd d MMM")
      visible: root.wide || Tk.segs
      font.pointSize: Tk.label.medium
      color: Colours.m3onSurfaceVariant
    }
    Loader { active: root.styled && !root.wide; visible: active; sourceComponent: ClockFace { look: root.clockLook; date: clock.date; colour: Colours.m3primary; onColour: Colours.m3onPrimary } }
    MText {
      visible: !root.styled || root.wide
      text: Sys.time(clock.date)
      font.family: Tk.clock
      axes: ({})
      font.pointSize: root.wide ? Tk.title.large : Tk.label.large
      weight: Font.Bold
      color: Colours.m3primary
      Behavior on font.pointSize { Anim { type: "fastSpatial" } }
    }
    MIcon { visible: root.wide; text: Sys.weatherIcon; size: Tk.iconSize.small; color: Colours.m3secondary }
    MText { visible: root.wide; Layout.leftMargin: -Tk.spacing.small; text: Sys.temp; font.pointSize: Tk.label.medium }
  }

  // -------------------------------------------------------------- стол
  Face {
    id: deskFace
    name: "desk"
    spacing: Tk.spacing.small
    Repeater {
      model: Math.max(Config.o.bar.workspaces.shown, root.desk)
      Rectangle {
        required property int index
        readonly property bool here: index + 1 === root.desk
        readonly property bool busy: Hyprland.workspaces.values.some(w => w.id === index + 1)
        implicitWidth: here ? Tk.px(26) : Tk.px(8); implicitHeight: Tk.px(8)
        radius: Tk.pill(height)
        color: here ? Colours.m3primary : busy ? Colours.m3onSurfaceVariant : Colours.m3surfaceContainerHighest
        Behavior on implicitWidth { Anim { type: "fastSpatial" } }
        Behavior on color { CAnim {} }
      }
    }
  }

  // ------------------------------------------------------------ музыка
  Face {
    id: mediaFace
    name: "media"
    CoverArt {
      Layout.preferredWidth: root.wide ? Tk.px(56) : Tk.px(26)
      Layout.preferredHeight: Layout.preferredWidth
      Behavior on Layout.preferredWidth { Anim { type: "fastSpatial" } }
      source: root.player ? String(root.player.trackArtUrl || "") : ""
      shapeName: "circle"
      playing: false
    }
    ColumnLayout {
      spacing: 0
      MText {
        id: titleText
        // Остров под песню только растёт: иначе он дёргался бы на каждой строке
        property real room: 0
        readonly property real most: root.wide ? Tk.px(240) : root.sung ? Tk.px(320) : Math.max(Tk.px(180), room)
        onImplicitWidthChanged: if (root.sung) room = Math.max(room, Math.min(Tk.px(320), implicitWidth))
        Connections { target: Sys; function onLyricsKeyChanged() { titleText.room = 0 } }
        Layout.maximumWidth: most
        Layout.preferredWidth: root.singing && room > 0 ? room : -1
        text: root.sung || (root.player ? String(root.player.trackTitle || "") || Tr.t("Unknown title") : "")
        elide: Text.ElideRight
        animate: true
        weight: Font.Medium
        font.pointSize: Tk.label.medium
      }
      MText {
        visible: root.wide
        Layout.maximumWidth: Tk.px(240)
        text: root.player ? String(root.player.trackArtist || "") || Tr.t("Unknown artist") : ""
        elide: Text.ElideRight
        font.pointSize: Tk.label.small
        color: Colours.m3onSurfaceVariant
      }
    }
    // В баре часов нет — они и при музыке здесь
    Loader { active: Tk.segs && root.styled && !root.wide; visible: active; Layout.leftMargin: Tk.spacing.extraSmall; sourceComponent: ClockFace { look: root.clockLook; date: clock.date; colour: Colours.m3primary; onColour: Colours.m3onPrimary } }
    MText {
      visible: Tk.segs && !root.styled && !root.wide
      Layout.leftMargin: Tk.spacing.extraSmall
      text: Sys.time(clock.date)
      font.family: Tk.clock
      axes: ({})
      font.pointSize: Tk.label.large
      weight: Font.Bold
      color: Colours.m3primary
    }
    // Пять полосок — анимация, а не cava: спектр ради значка держал бы ядро и видеокарту всю песню.
    Row {
      visible: !root.wide
      spacing: 2
      Repeater {
        model: 4
        Rectangle {
          id: tick
          required property int index
          readonly property var heights: [[6, 14, 9], [12, 6, 16], [8, 16, 7], [14, 8, 12]][index]
          anchors.verticalCenter: parent.verticalCenter
          width: 3
          height: Tk.px(root.playing ? heights[(beat.n + index) % 3] : 4)
          radius: Tk.pill(3)
          color: Colours.m3primary
        }
      }
    }
    Timer { id: beat; property int n: 0; interval: 500; repeat: true; running: mediaFace.on && !root.wide && !root.covered; onTriggered: n++ }
    IconButton { visible: root.wide; type: "text"; icon: "skip_previous"; disabled: !root.player || !root.player.canGoPrevious; onClicked: root.player.previous() }
    IconButton { visible: root.wide; icon: root.playing ? "pause" : "play_arrow"; checked: root.playing; onClicked: root.player.togglePlaying() }
    IconButton { visible: root.wide; type: "text"; icon: "skip_next"; disabled: !root.player || !root.player.canGoNext; onClicked: root.player.next() }
  }

  // ------------------------------------------------------------ таймер
  Face {
    id: timerFace
    name: "timer"
    readonly property bool own: root.timerEnd > root.now
    MIcon { text: timerFace.own ? "timer" : root.focusBreak ? "coffee" : "target"; color: Colours.m3tertiary }
    MText {
      text: root.clockText(root.remains)
      font.family: Tk.clock
      axes: ({})
      weight: Font.Bold
      font.pointSize: Tk.label.large
      color: Colours.m3tertiary
      // Цифры не дёргают ширину острова.
      Layout.preferredWidth: timerMetrics.width
      horizontalAlignment: Text.AlignHCenter
      TextMetrics { id: timerMetrics; font.family: Tk.clock; font.bold: true; font.pointSize: Tk.label.large; text: root.clockText(root.remains).replace(/\d/g, "0") }
    }
    MText { visible: root.playing; Layout.maximumWidth: Tk.px(140); elide: Text.ElideRight; text: root.playing ? String(root.player.trackTitle || "") : ""; font.pointSize: Tk.label.small; color: Colours.m3onSurfaceVariant }
    MText { visible: !root.playing; text: Sys.time(clock.date); font.pointSize: Tk.label.medium; color: Colours.m3onSurfaceVariant }
  }

  // ------------------------------------------------- громкость и яркость
  Face {
    id: osdFace
    name: "osd"
    MIcon {
      text: root.osdKind === "brightness" ? "brightness_" + (Math.round(root.osdValue * 6) + 1) : AudioService.volumeIcon(root.osdValue, OsdService.muted)
      color: Colours.m3secondary
    }
    Rectangle {
      implicitWidth: Tk.px(180); implicitHeight: Tk.px(8)
      radius: Tk.pill(height)
      color: Colours.m3surfaceContainerHighest
      Rectangle {
        width: parent.width * Math.max(0, Math.min(1, root.osdValue)); height: parent.height
        radius: parent.radius
        color: root.osdKind === "volume" && OsdService.muted ? Colours.m3outline : Colours.m3secondary
        Behavior on width { Anim { type: "fastSpatial" } }
      }
    }
    MText { text: Math.round(root.osdValue * 100) + "%"; Layout.preferredWidth: Tk.px(38); horizontalAlignment: Text.AlignRight; font.pointSize: Tk.label.medium }
  }

  // ---------------------------------------------------------- диктовка
  Face {
    id: voiceFace
    name: "voice"
    readonly property bool rec: DictationService.state === "recording"
    property real now: Date.now()
    Timer { interval: 500; repeat: true; triggeredOnStart: true; running: voiceFace.on && voiceFace.rec; onTriggered: { voiceFace.now = Date.now(); voiceDot.lit = !voiceDot.lit } }
    MIcon { id: voiceDot; property bool lit: true; text: voiceFace.rec ? "mic" : "graphic_eq"; fill: 1; color: Colours.m3error; opacity: lit || !voiceFace.rec ? 1 : 0.35; Behavior on opacity { Anim { type: "effects" } } }
    MText { text: voiceFace.rec ? Tr.t("Listening") : Tr.t("Recognising"); weight: Font.Medium; font.pointSize: Tk.label.medium }
    MText {
      visible: voiceFace.rec
      text: root.clockText(Math.max(0, voiceFace.now - DictationService.since))
      font.family: Tk.clock; axes: ({}); weight: Font.Bold
      font.pointSize: Tk.label.large
      color: Colours.m3error
    }
  }

  // -------------------------------------------------------- уведомление
  Face {
    id: noteFace
    name: "note"
    // Последнее показанное: гаснет уже пустое.
    property var last: null
    readonly property var n: root.note || last
    Connections { target: root; function onNoteChanged() { if (root.note) noteFace.last = root.note } }
    readonly property bool critical: NotifService.urgencyOf(n) === 2
    Rectangle {
      implicitWidth: Tk.px(38); implicitHeight: implicitWidth
      radius: Tk.pill(height)
      color: noteFace.critical ? Colours.m3error : Colours.m3secondaryContainer
      MIcon {
        anchors.centerIn: parent
        text: NotifService.notifIcon(noteFace.n ? noteFace.n.summary : "", NotifService.urgencyOf(noteFace.n))
        color: noteFace.critical ? Colours.m3onError : Colours.m3onSecondaryContainer
      }
    }
    ColumnLayout {
      spacing: 0
      MText {
        Layout.maximumWidth: Tk.px(320)
        text: noteFace.n ? String(noteFace.n.summary || "") : ""
        elide: Text.ElideRight
        weight: Font.Medium
      }
      MText {
        Layout.maximumWidth: Tk.px(320)
        visible: text !== ""
        text: noteFace.n ? NotifService.bodyLine(noteFace.n) : ""
        textFormat: NotifService.bodyFormat
        elide: Text.ElideRight
        maximumLineCount: root.wide ? 3 : 1
        wrapMode: root.wide ? Text.Wrap : Text.NoWrap
        font.pointSize: Tk.label.medium
        color: Colours.m3onSurfaceVariant
      }
    }
    MText {
      visible: NotifService.popups.length > 1
      text: "+" + (NotifService.popups.length - 1)
      color: Colours.m3primary
      weight: Font.Medium
    }
    IconButton { type: "text"; icon: "close"; onClicked: NotifService.dismissPopup(root.note) }
  }
  // Под курсором уведомление не уходит (та же пауза, что у тостов).
  readonly property bool holding: kind === "note" && hovered
  onHoldingChanged: NotifService.pausePopups(holding)
}
