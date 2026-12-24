import QtQuick
import Quickshell.Services.UPower
import "../../.."

// caelestia: стиль батареи бара (components/BatteryFace.qml). Образцы — с настоящим зарядом, без батареи — с 70 %.
FacePicker {
  id: root
  readonly property var dev: UPower.displayDevice
  readonly property bool laptop: !!dev && dev.isLaptopBattery
  readonly property real level: laptop ? dev.percentage : 0.7
  readonly property bool full: laptop && dev.state === UPowerDeviceState.FullyCharged
  readonly property bool charging: laptop && (full || dev.state === UPowerDeviceState.Charging || dev.state === UPowerDeviceState.PendingCharge)
  key: "bar.status.batteryStyle"
  current: Config.o.bar.status.batteryStyle || "plain"
  title: Tr.t("Battery style")
  subtitle: Tr.t("In a side bar the scales stand upright")
  options: [
    { id: "plain", label: Tr.t("Icon") }, { id: "percent", label: Tr.t("Icon and number") }, { id: "pill", label: Tr.t("Number inside") },
    { id: "dotmatrix", label: "DOT-MATRIX" }, { id: "segments", label: Tr.t("Segments") }, { id: "ring", label: Tr.t("Ring") },
    { id: "line", label: Tr.t("Line") }, { id: "terminal", label: Tr.t("Terminal") }, { id: "hearts", label: Tr.t("Hearts") }]
  plainFace: Component { MIcon { text: Sys.batteryIcon(root.level, root.charging); color: Colours.m3secondary; fill: 1 } }
  face: Component { BatteryFace { level: root.level; charging: root.charging; full: root.full; low: UPower.onBattery && root.laptop && root.level <= 0.2 } }
}
