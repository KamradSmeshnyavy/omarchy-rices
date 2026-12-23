import QtQuick
import "../../.."

// caelestia: события шкал отдаёт kamradsmeshnyavy.osd, рисует райс (см. DrawnCard)
DrawnCard {
  property var settings
  property var row
  active: OsdHandover.active && Config.o.osd.enabled
  icon: active ? "volume_up" : "volume_off"
  title: Tr.t("Volume and brightness")
  chip: active ? Tr.t("Drawn by Caelestia") : Tr.t("Drawn by the usual plugin")
  about: Tr.t("The OSD plugin reports every change; the sliders and short messages are Caelestia's")
}
