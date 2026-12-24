import QtQuick
import QtQuick.Layouts
import "../.."

// caelestia: считать с экрана — текст (OCR), QR-код или цвет. Делают это команды Omarchy; панель сначала уезжает, чтобы не
// попасть в снимок.
GlassCard {
  id: root
  property var scope
  implicitHeight: layout.implicitHeight + Tk.padding.extraLargeIncreased
  radius: Tk.rounding.large
  fill: Colours.m3surfaceContainer

  function scan(command) {
    if (scope) { scope.utilities = false; scope.sidebar = false }
    Sys.run("sleep 0.7; " + command)
  }

  RowLayout {
    id: layout
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    anchors.margins: Tk.padding.large
    spacing: Tk.spacing.medium
    Rectangle {
      implicitWidth: implicitHeight
      implicitHeight: icon.implicitHeight + Tk.padding.large
      radius: Tk.rounding.full
      color: Colours.m3secondaryContainer
      MIcon { id: icon; anchors.centerIn: parent; text: "document_scanner"; size: Tk.iconSize.large; color: Colours.m3onSecondaryContainer }
    }
    ColumnLayout {
      Layout.fillWidth: true
      spacing: 0
      MText { Layout.fillWidth: true; text: Tr.t("From the screen"); font.pointSize: Tk.body.medium; elide: Text.ElideRight }
      MText { Layout.fillWidth: true; text: Tr.t("Text, QR, colour"); color: Colours.m3onSurfaceVariant; font.pointSize: Tk.body.small; elide: Text.ElideRight }
    }
    Repeater {
      model: [{ icon: "match_case", cmd: "omarchy capture text" }, { icon: "qr_code_scanner", cmd: "omarchy capture qr" }, { icon: "colorize", cmd: "hyprpicker -a" }]
      IconButton {
        required property var modelData
        type: "tonal"
        icon: modelData.icon
        onClicked: root.scan(modelData.cmd)
      }
    }
  }
}
