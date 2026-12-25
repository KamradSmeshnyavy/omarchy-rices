import QtQuick
import Quickshell
import "../.."

// caelestia: карточки инструментов. Отдельной панелью — все сразу; под уведомлениями (compact) — ряд плиток, а карточка
// раскрывается одна, по нажатию: иначе уведомлениям оставалась бы одна строка. Правая кнопка — действие без карточки.
Item {
  id: root
  property var host
  property var scope
  property bool compact: false
  property string open: ""
  readonly property real gap: Tk.spacing.medium
  readonly property var cards: Config.o.utilities.cards
  readonly property var tools: [
    { id: "awake", icon: "coffee", label: Tr.t("Awake"), on: IdleService.enabled, has: true, quick: () => IdleService.toggle() },
    { id: "displays", icon: "brightness_6", label: Tr.t("Displays"), on: false, has: Quickshell.screens.length > 1 },
    { id: "record", icon: RecordService.running ? "stop_circle" : "screen_record", label: RecordService.running ? root.time(RecordService.elapsed) : Tr.t("Capture"), on: RecordService.running, alarm: true, has: true,
      quick: () => { if (RecordService.running) RecordService.stop() } },
    { id: "scan", icon: "document_scanner", label: Tr.t("Scan"), on: false, has: cards.scan },
    { id: "mirror", icon: "videocam", label: Tr.t("Webcam mirror"), on: MirrorService.on, has: cards.mirror && MirrorService.present },
    { id: "shelf", icon: "inventory_2", label: Tr.t("Shelf"), on: ShelfService.rows.length > 0, count: ShelfService.rows.length, has: cards.shelf }]
  // Через строку: tools пересчитывается каждую секунду записи, а плитки от этого пересобираться не должны
  readonly property string shownKey: tools.filter(t => t.has).map(t => t.id).join(",")
  readonly property var shown: shownKey.split(",")

  function time(s) { return Math.floor(s / 60) + ":" + String(Math.floor(s % 60)).padStart(2, "0") }
  function tool(id) { return tools.find(t => t.id === id) }
  function wants(id) { return shown.indexOf(id) >= 0 && (!compact || open === id) }
  function toggle(id) {
    open = open === id ? "" : id
    MirrorService.on = open === "mirror"   // плитка зеркала — сама себе выключатель
  }
  // Идущую запись надо чем-то остановить, а несомый файл — куда-то положить
  Component.onCompleted: {
    open = RecordService.running ? "record" : MirrorService.on ? "mirror" : ShelfService.over ? "shelf" : ""
    MirrorService.refresh()
  }
  Connections { target: ShelfService; function onOverChanged() { if (ShelfService.over && !ShelfService.dragging && root.compact) root.open = "shelf" } }
  Connections { target: MirrorService; function onOnChanged() { if (MirrorService.on) root.open = "mirror"; else if (root.open === "mirror") root.open = "" } }
  // Панель уходит — камера гаснет сразу, не дожидаясь конца анимации
  readonly property bool up: !!scope && (scope.utilities || scope.sidebar)
  onUpChanged: if (!up) MirrorService.on = false; else MirrorService.refresh()

  implicitHeight: col.height - gap   // последний блок тоже несёт отступ под собой

  component Slot: Item {
    id: slot
    property string tool
    property Component card
    property bool want: root.wants(tool)
    property real part: want ? 1 : 0
    property bool settled: false
    Component.onCompleted: Qt.callLater(() => slot.settled = true)
    Behavior on part { enabled: slot.settled; Anim {} }
    readonly property real full: body.item && body.item.implicitHeight > 0 ? body.item.implicitHeight + root.gap : 0
    width: col.width
    height: full * Math.max(0, part)
    visible: part > 0
    opacity: Math.max(0, Math.min(1, part * 1.5 - 0.5))
    enabled: want
    clip: part < 1
    Loader {
      id: body
      width: parent.width
      active: slot.want || slot.part > 0
      sourceComponent: slot.card
    }
  }

  Column {
    id: col
    width: parent.width

    Item {
      id: row
      readonly property real side: Math.max(0, part) * (Tk.px(62) + root.gap)
      property real part: root.compact ? 1 : 0
      property bool settled: false
      Component.onCompleted: Qt.callLater(() => row.settled = true)
      Behavior on part { enabled: row.settled; Anim {} }
      width: parent.width
      height: side
      visible: part > 0
      opacity: Math.max(0, Math.min(1, part))
      Row {
        id: tiles
        spacing: Tk.spacing.small
        Repeater {
          model: root.shown
          Rectangle {
            id: tile
            required property string modelData
            readonly property var tool: root.tool(modelData)
            readonly property bool opened: root.open === modelData
            readonly property color ink: tool.on ? (tool.alarm ? Colours.m3onError : Colours.cOnText) : opened ? Colours.m3onSecondaryContainer : Colours.m3onSurfaceVariant
            width: (row.width - tiles.spacing * (root.shown.length - 1)) / Math.max(1, root.shown.length)
            height: Tk.px(62)
            radius: Tk.rounding.large
            color: tool.on ? (tool.alarm ? Colours.m3error : Colours.cOn) : opened ? Colours.m3secondaryContainer : Colours.m3surfaceContainer
            border.width: opened ? 2 : 0
            border.color: tool.on ? Colours.m3outline : Colours.m3primary
            Behavior on color { CAnim {} }
            StateLayer {
              acceptedButtons: Qt.LeftButton | Qt.RightButton
              color: tile.ink
              onClicked: e => {
                if (e && e.button === Qt.RightButton && tile.tool.quick) tile.tool.quick()
                else root.toggle(tile.modelData)
              }
            }
            Column {
              anchors.centerIn: parent
              spacing: Tk.px(2)
              MIcon { anchors.horizontalCenter: parent.horizontalCenter; text: tile.tool.icon; fill: tile.tool.on || tile.opened ? 1 : 0; size: Tk.iconSize.medium; color: tile.ink }
              MText {
                width: tile.width - Tk.padding.small
                horizontalAlignment: Text.AlignHCenter
                text: tile.tool.count ? tile.tool.label + " " + tile.tool.count : tile.tool.label
                elide: Text.ElideRight
                font.pointSize: Tk.label.small * 0.85
                color: tile.ink
              }
            }
          }
        }
      }
    }

    Slot { tool: "awake"; card: Component { IdleInhibitCard {} } }
    Slot { tool: "displays"; card: Component { DisplaysCard {} } }
    Slot {
      tool: "record"
      z: 1   // меню кнопки «Записать» ложится поверх соседей
      // с зеркалом панель не влезала бы по высоте; идущую запись не прячем
      want: root.wants(tool) && (root.compact || !MirrorService.on || RecordService.running)
      card: Component { RecordCard { host: root.host; scope: root.scope } }
    }
    Slot { tool: "scan"; card: Component { ScanCard { scope: root.scope } } }
    Slot { tool: "mirror"; card: Component { WebcamCard { scope: root.scope } } }
    Slot { tool: "shelf"; card: Component { ShelfCard {} } }
  }
}
