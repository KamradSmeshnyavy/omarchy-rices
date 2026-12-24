import QtQuick
import "../../.."

// caelestia: набор шрифтов системы и терминала — профили Customizer (раздел «Шрифты»).
Item {
  id: root
  property var settings
  property var row
  property bool first
  property bool last
  implicitHeight: pick.implicitHeight
  RowSelect {
    id: pick
    anchors.fill: parent
    settings: root.settings
    first: root.first
    last: root.last
    enabled: SheetStore.fonts.length > 0
    row: ({ icon: "text_fields", label: Tr.t("Font set"), subtext: Tr.t("Apps, terminal and code; the panels keep their own"), options: SheetStore.fonts })
    value: SheetStore.font
    onPicked: v => SheetStore.setFont(v)
  }
  Component.onCompleted: SheetStore.readFonts()
}
