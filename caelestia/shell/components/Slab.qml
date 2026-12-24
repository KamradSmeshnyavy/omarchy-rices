import QtQuick
import ".."

// caelestia: кусок бара у вариантов без рамки: Islands — пилюля, Skew — параллелограмм (наклон Tk.shear).
Item {
  id: root
  property color fill: Colours.m3surface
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
  Matrix4x4 { id: slant; matrix: Tk.sheared(root.height / 2) }
}
