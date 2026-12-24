import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../.."

// caelestia: стиль часов бара — плитка с живыми часами на каждый (components/ClockFace.qml).
ConnectedRect {
  id: root
  property var settings
  property var row
  readonly property string current: Config.o.bar.clock.style || "plain"
  readonly property var options: [
    { id: "plain", label: Tr.t("Plain") }, { id: "contrast", label: Tr.t("Contrast") }, { id: "badge", label: Tr.t("Badge") }, { id: "flip", label: Tr.t("Flip board") },
    { id: "dots", label: Tr.t("Dots") }, { id: "dotmatrix", label: "DOT-MATRIX" }, { id: "analog", label: Tr.t("Hands") }, { id: "ring", label: Tr.t("Ring") }, { id: "binary", label: Tr.t("Binary") }]
  implicitHeight: col.implicitHeight + Tk.padding.largeIncreased * 2
  SystemClock { id: now; precision: SystemClock.Minutes }

  ColumnLayout {
    id: col
    anchors.fill: parent
    anchors.margins: Tk.padding.largeIncreased
    spacing: Tk.spacing.large
    RowLabel { Layout.fillWidth: true; text: Tr.t("Clock style"); subtext: Tr.t("In the bar and in the island") }
    // Места считаем сами: Grid с плитками шириной от него самого зацикливал раскладку
    Item {
      id: grid
      readonly property real gap: Tk.spacing.small
      readonly property real cellW: Math.floor((width - gap * 2) / 3)
      readonly property real cellH: Tk.px(52) + Tk.px(22)
      Layout.fillWidth: true
      implicitHeight: cellH * 3 + gap * 2
      Repeater {
        model: root.options
        Item {
          id: tile
          required property var modelData
          required property int index
          readonly property bool selected: root.current === modelData.id
          x: (index % 3) * (grid.cellW + grid.gap); y: Math.floor(index / 3) * (grid.cellH + grid.gap)
          width: grid.cellW; height: grid.cellH
          Rectangle {
            id: box
            width: parent.width; height: Tk.px(52)
            radius: Tk.rounding.medium
            color: tile.selected ? Colours.m3surfaceContainerHigh : Colours.m3surfaceContainerLow
            border.width: tile.selected ? 2 : 1
            border.color: tile.selected ? Colours.m3primary : Colours.m3outlineVariant
            Behavior on color { CAnim {} }
            StateLayer { onClicked: Config.set("bar.clock.style", tile.modelData.id) }
            MText { visible: tile.modelData.id === "plain"; anchors.centerIn: parent; text: Sys.time(now.date); color: Colours.m3tertiary; font.pointSize: Tk.body.small * 1.1 }
            Loader { active: tile.modelData.id !== "plain"; anchors.centerIn: parent; sourceComponent: ClockFace { look: tile.modelData.id; date: now.date } }
          }
          MText {
            id: name
            anchors.top: box.bottom; anchors.topMargin: Tk.px(4)
            width: parent.width; horizontalAlignment: Text.AlignHCenter
            text: tile.modelData.label
            elide: Text.ElideRight
            font.pointSize: Tk.label.small
            color: tile.selected ? Colours.m3primary : Colours.m3onSurfaceVariant
          }
        }
      }
    }
  }
}
