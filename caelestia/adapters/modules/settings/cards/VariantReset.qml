import QtQuick
import QtQuick.Layouts
import "../../.."

// caelestia: вернуть вариант к исходному виду — забыть всё, что в нём поменяли
ColumnLayout {
  property var settings
  property var row
  property bool first
  property bool last
  spacing: Tk.spacing.small
  MText {
    Layout.fillWidth: true
    Layout.topMargin: Tk.spacing.large
    text: Tr.t("What you change here is kept for this variant only: switch to another and back, and it is as you left it.")
    color: Colours.m3subtext
    font.pointSize: Tk.label.medium
    wrapMode: Text.Wrap
  }
  IconTextButton {
    Layout.bottomMargin: Tk.spacing.small
    Layout.alignment: Qt.AlignRight
    type: "tonal"
    icon: "restart_alt"
    text: Tr.t("Original look of the variant")
    onClicked: ControlService.resetVariant()
  }
}
