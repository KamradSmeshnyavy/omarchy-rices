import QtQuick
import Quickshell
import "../../.."

// caelestia: стиль часов бара — плитка с живыми часами на каждый (components/ClockFace.qml).
FacePicker {
  key: "bar.clock.style"
  current: Config.o.bar.clock.style || "plain"
  title: Tr.t("Clock style")
  subtitle: Tr.t("In the bar and in the island")
  options: [
    { id: "plain", label: Tr.t("Plain") }, { id: "contrast", label: Tr.t("Contrast") }, { id: "badge", label: Tr.t("Badge") }, { id: "flip", label: Tr.t("Flip board") },
    { id: "dots", label: Tr.t("Dots") }, { id: "dotmatrix", label: "DOT-MATRIX" }, { id: "analog", label: Tr.t("Hands") }, { id: "ring", label: Tr.t("Ring") }, { id: "binary", label: Tr.t("Binary") }]
  SystemClock { id: now; precision: SystemClock.Minutes }
  plainFace: Component { MText { text: Sys.time(now.date); color: Colours.m3tertiary; font.pointSize: Tk.body.small * 1.1 } }
  face: Component { ClockFace { date: now.date } }
}
