import QtQuick
import "../../.."

// caelestia: набор шрифтов системы и терминала — профили Customizer (раздел «Шрифты»).
RowSelect {
  id: root
  row: ({ icon: "text_fields", label: Tr.t("Font set"), subtext: Tr.t("Apps, terminal and code; the panels keep their own"), options: SheetStore.fonts })
  value: SheetStore.font
  enabled: SheetStore.fonts.length > 0
  onPicked: v => SheetStore.setFont(v)
  Component.onCompleted: SheetStore.readFonts()
}
