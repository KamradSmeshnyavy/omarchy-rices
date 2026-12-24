import QtQuick
import ".."

// caelestia: шкала из точек (вариант Matrix), shaders/dots.frag. mode: "row" | "column" | "ring".
ShaderEffect {
  id: root
  property string kind: "row"
  property real value: 0
  property real pitch: Tk.px(7)
  property color fg: Colours.cOn
  property color bg: Colours.m3surfaceContainerHighest
  property real startAngle: -90
  property real sweepAngle: 360

  readonly property real along: kind === "ring" ? (Math.min(width, height) / 2 - dotR) * sweep : kind === "column" ? height : width
  readonly property real across: kind === "ring" ? pitch : kind === "column" ? width : height
  property size res: Qt.size(width, height)
  property size count: Qt.size(Math.max(1, Math.round(along / pitch)), Math.max(1, Math.round(across / pitch)))
  property real mode: kind === "ring" ? 2 : kind === "column" ? 1 : 0
  property real dotR: pitch * 0.36
  property real start: startAngle * Math.PI / 180
  property real sweep: sweepAngle * Math.PI / 180
  fragmentShader: Qt.resolvedUrl("../shaders/dots.frag.qsb")
}
