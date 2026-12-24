import QtQuick
import QtQuick.Layouts
import "../../.."

// caelestia: выбор стиля плитками — в каждой живой образец (часы, батарея). plainFace — для стиля "plain", face — для
// остальных: его свойству look плитка сама даёт id стиля.
ConnectedRect {
  id: root
  property var settings
  property var row
  property string key
  property string current
  property string title
  property string subtitle
  property var options: []
  property Component plainFace
  property Component face
  implicitHeight: col.implicitHeight + Tk.padding.largeIncreased * 2

  ColumnLayout {
    id: col
    anchors.fill: parent
    anchors.margins: Tk.padding.largeIncreased
    spacing: Tk.spacing.large
    RowLabel { Layout.fillWidth: true; text: root.title; subtext: root.subtitle }
    // Места считаем сами: Grid с плитками шириной от него самого зацикливал раскладку
    Item {
      id: grid
      readonly property real gap: Tk.spacing.small
      readonly property real cellW: Math.floor((width - gap * 2) / 3)
      readonly property real cellH: Tk.px(52) + Tk.px(22)
      readonly property int rows: Math.ceil(root.options.length / 3)
      Layout.fillWidth: true
      implicitHeight: cellH * rows + gap * (rows - 1)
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
            StateLayer { onClicked: Config.set(root.key, tile.modelData.id) }
            Loader {
              anchors.centerIn: parent
              sourceComponent: tile.modelData.id === "plain" ? root.plainFace : root.face
              onLoaded: if (tile.modelData.id !== "plain") item.look = tile.modelData.id
            }
          }
          MText {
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
