import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "../.."

// caelestia: строка файла в лаунчере («>files»): значок или миниатюра, имя, папка; у выбранной — кнопки того же, что делают
// Shift+Enter (путь), Alt+Enter (папка) и Ctrl+Enter (на полку).
Item {
  id: root
  property var row: null
  property bool current: false
  signal copyPath()
  signal reveal()
  signal shelve()

  RowLayout {
    anchors.fill: parent
    spacing: Tk.spacing.medium
    Item {
      Layout.preferredWidth: root.height
      Layout.fillHeight: true
      MIcon {
        visible: thumb.status !== Image.Ready
        anchors.centerIn: parent
        text: root.row ? root.row.icon : ""
        size: Tk.iconSize.large
        fill: root.row && root.row.dir ? 1 : 0
        color: root.row && root.row.dir ? Colours.m3primary : Colours.m3onSurfaceVariant
      }
      ClippingRectangle {
        visible: thumb.status === Image.Ready
        anchors.fill: parent
        radius: Tk.rounding.small
        color: Colours.layer(Colours.palette.m3surfaceContainerHigh, 2)
        Image {
          id: thumb
          anchors.fill: parent
          source: root.row && root.row.thumb ? "file://" + root.row.thumb.split("/").map(encodeURIComponent).join("/") : ""
          sourceSize.width: 96
          sourceSize.height: 96
          fillMode: Image.PreserveAspectCrop
          asynchronous: true
        }
      }
    }
    ColumnLayout {
      Layout.fillWidth: true
      spacing: 0
      MText {
        Layout.fillWidth: true
        text: root.row ? root.row.name : ""
        textFormat: Text.PlainText
        maximumLineCount: 1
        elide: Text.ElideMiddle
        font.pointSize: Tk.body.medium
      }
      MText {
        Layout.fillWidth: true
        text: !root.row ? "" : root.row.folder + " · " + (root.row.dir ? "" : FileService.size(root.row.size) + " · ") + FileService.when(root.row.mtime)
        textFormat: Text.PlainText
        elide: Text.ElideMiddle
        font.pointSize: Tk.label.medium
        color: Colours.m3onSurfaceVariant
      }
    }
    Repeater {
      model: root.current ? [
        { icon: "content_copy", run: () => root.copyPath() },
        { icon: "folder_open", run: () => root.reveal() },
        { icon: "inventory_2", run: () => root.shelve() }
      ] : []
      IconButton {
        required property var modelData
        Layout.alignment: Qt.AlignVCenter
        type: "text"
        icon: modelData.icon
        padding: Tk.padding.small
        onClicked: modelData.run()
      }
    }
  }
}
