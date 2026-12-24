import QtQuick
import ".."

// caelestia: кусок бара у вариантов без рамки: Islands — пилюля, Skew — параллелограмм (наклон Tk.shear).
Item {
  id: root
  property color fill: Colours.m3surface
  property bool upright: false
  readonly property real round: Math.min(Tk.rounding.extraLarge, Math.min(width, height) / 2)
  Elevation { anchors.fill: body; radius: body.radius; level: Config.o.appearance.shadow ? 2 : 0; transform: slant }
  Rectangle {
    id: body
    anchors.fill: parent
    radius: root.round
    color: root.fill
    transform: slant
    Behavior on color { CAnim {} }
  }
  // Бар сбоку: у длинного куска косыми делаем торцы, а не бока — иначе он уедет из-под своих значков
  readonly property real end: Tk.shear * 2
  Matrix4x4 {
    id: slant
    matrix: root.upright ? Qt.matrix4x4(1, 0, 0, 0, -root.end, 1, 0, root.end * root.width / 2, 0, 0, 1, 0, 0, 0, 0, 1) : Tk.sheared(root.height / 2)
  }
}
