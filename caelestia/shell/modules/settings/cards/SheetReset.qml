import QtQuick
import QtQuick.Layouts
import "../../.."
import "../SheetPages.js" as Sheet

// caelestia: вернуть опции страницы к тому, что задают вариант райса и Customizer. Отступы, рамка и скругление живут в
// самом Customizer — их возвращает он.
ColumnLayout {
  id: root
  property var settings
  property var row
  property bool first
  property bool last
  readonly property var mine: Sheet.keys(settings.view.rows).filter(k => SheetStore.own.indexOf(k) >= 0 || k.indexOf("animation.") === 0 && SheetStore.own.some(o => o.indexOf("animation.") === 0))
  spacing: 0

  MText {
    visible: SheetStore.failed
    Layout.fillWidth: true
    Layout.topMargin: Tk.spacing.medium
    text: Tr.t("Couldn't read these settings: is the widgets plugin installed?")
    color: Colours.m3error
    wrapMode: Text.Wrap
  }
  IconTextButton {
    visible: root.mine.length > 0
    Layout.topMargin: Tk.spacing.large
    Layout.bottomMargin: Tk.spacing.small
    Layout.alignment: Qt.AlignRight
    type: "tonal"
    icon: "restart_alt"
    text: Tr.t("Undo changes on this page")
    onClicked: SheetStore.reset(root.mine)
  }
}
