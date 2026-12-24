import QtQuick
import Quickshell.Widgets
import "../.."

// caelestia: док варианта Duo — закреплённые и запущенные приложения (TaskbarApps, тот же список, что у бара) внизу
// экрана. Под курсором значок растёт, соседи — слабее; ряд раздвигается от середины, поэтому значок не убегает.
// Форму дока рисует рамка (ScreenScope, dockBody): из неё же вырастает лаунчер.
Item {
  id: root
  required property var scope
  required property var host
  readonly property real cell: Tk.px(44)
  readonly property real gap: Tk.px(10)
  readonly property real grow: Math.max(1, Math.min(1.5, Config.o.look.duo.magnify))
  readonly property real rest: slots.count * (cell + gap) - gap + (split >= 0 ? gap : 0)
  readonly property int split: {
    const n = TaskbarApps.items.filter(i => TaskbarApps.isSaved(i)).length
    return n > 0 && n < slots.count ? n : -1
  }
  // место курсора в покоящемся ряду; вне дока — далеко
  property real at: -1e4
  property real lift: hover.hovered ? 1 : 0
  Behavior on lift { Anim { type: "fastSpatial" } }
  function size(i) {
    const c = i * (cell + gap) + cell / 2 + (split >= 0 && i >= split ? gap : 0)
    const d = Math.min(1, Math.abs(at - c) / (cell * 2.6))
    return cell * (1 + (grow - 1) * lift * Math.pow(Math.cos(d * Math.PI / 2), 2))
  }

  width: Math.max(cell, row.width) + Tk.padding.extraLarge * 2
  height: Tk.dockSize

  // Значки остаются на месте, когда меняется порядок или окно: список правится, а не пересоздаётся
  ListModel { id: slots }
  function sync() {
    const ids = TaskbarApps.items.map(i => i.id)
    for (let i = 0; i < ids.length; i++) {
      if (i < slots.count && slots.get(i).key === ids[i]) continue
      let from = -1
      for (let j = i + 1; j < slots.count; j++) if (slots.get(j).key === ids[i]) { from = j; break }
      if (from >= 0) slots.move(from, i, 1)
      else slots.insert(i, { key: ids[i] })
    }
    if (slots.count > ids.length) slots.remove(ids.length, slots.count - ids.length)
  }
  Component.onCompleted: sync()
  Connections { target: TaskbarApps; function onItemsChanged() { root.sync() } }

  function open(item, target, fresh) {
    if (!item) return
    if (item.type !== "group") { scope.popout = ""; TaskbarApps.activate(item, host, fresh); return }
    if (scope.popout === "appgroup" && scope.appGroup === item.id) { scope.popout = ""; return }
    scope.appGroup = item.id
    show("appgroup", target)
  }
  function menu(item, target) {
    if (!item) return
    scope.appMenuItem = item
    show("appmenu", target)
  }
  function show(name, target) {
    scope.openPopoutKeys(name)
    scope.popoutCenter = target.mapToItem(null, target.width / 2, 0).x
  }

  HoverHandler {
    id: hover
    // Обратно в покоящийся ряд: он стоит по середине дока и уже раздвинутого
    onPointChanged: if (hovered) root.at = (point.position.x - root.width / 2) * root.rest / Math.max(1, row.width) + root.rest / 2
  }

  Row {
    id: row
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    anchors.bottomMargin: Math.round((root.height - root.cell) / 2) + Tk.px(3)
    spacing: root.gap
    Repeater {
      model: slots
      Item {
        id: slot
        required property string key
        required property int index
        readonly property var item: TaskbarApps.items.find(i => i.id === key) || null
        readonly property bool active: TaskbarApps.active(item)
        readonly property int windows: TaskbarApps.windowsFor(item).length
        readonly property real side: root.size(index)
        readonly property real lead: index === root.split ? root.gap : 0
        anchors.bottom: parent.bottom
        width: side + lead
        height: side
        Rectangle {
          visible: slot.lead > 0
          x: 0; anchors.verticalCenter: icon.verticalCenter
          width: 1; height: root.cell * 0.6
          color: Colours.m3outlineVariant
        }
        Item {
          id: icon
          x: slot.lead
          width: slot.side; height: slot.side
          scale: tap.pressed ? 0.9 : 1
          Behavior on scale { Anim { type: "fastSpatial" } }
          IconImage {
            anchors.fill: parent
            visible: !!slot.item && slot.item.type === "app"
            source: TaskbarApps.icon(slot.item)
            // Рисуем сразу в большом размере: иначе под курсором картинка пересоздаётся на каждом кадре
            implicitSize: Math.ceil(root.cell * 1.5)
          }
          MIcon {
            anchors.centerIn: parent
            visible: !!slot.item && slot.item.type !== "app"
            text: slot.item && slot.item.type === "group" ? "apps" : "folder"
            fill: 1
            size: Tk.iconSize.large * slot.side / root.cell
            color: Colours.m3primary
          }
        }
        // Точка на окно, у активного — чёрточка
        Row {
          anchors.top: icon.bottom
          anchors.topMargin: Tk.px(3)
          x: slot.lead + (slot.side - width) / 2
          spacing: Tk.px(3)
          Repeater {
            model: Math.min(3, slot.windows)
            Rectangle {
              required property int index
              width: slot.active && index === 0 ? Tk.px(12) : Tk.px(4)
              height: Tk.px(4); radius: Tk.pill(height)
              color: slot.active ? Colours.m3primary : Colours.m3onSurfaceVariant
              Behavior on width { Anim { type: "fastSpatial" } }
            }
          }
        }
        MouseArea {
          id: tap
          anchors.fill: icon
          acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
          cursorShape: Qt.PointingHandCursor
          onClicked: e => e.button === Qt.RightButton ? root.menu(slot.item, icon) : root.open(slot.item, icon, e.button === Qt.MiddleButton)
        }
        Accessible.role: Accessible.Button
        Accessible.name: TaskbarApps.label(item)
      }
    }
  }
}
