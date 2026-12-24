import QtQuick
import QtQuick.Shapes
import "../.."

// caelestia: кольцо отсчёта на кнопке меню питания — убывает по часовой стрелке, внутри секунды.
Item {
  id: root
  property bool shown: false
  property real value: 1
  property int text: 0
  readonly property real line: Math.max(2, width * 0.09)
  height: width
  opacity: shown ? 1 : 0
  scale: shown ? 1 : 0.6
  visible: opacity > 0
  Behavior on opacity { Anim { type: "effects" } }
  Behavior on scale { Anim {} }

  component Arc: ShapePath {
    property real sweep: 360
    fillColor: "transparent"
    strokeWidth: root.line
    capStyle: ShapePath.RoundCap
    PathAngleArc {
      centerX: root.width / 2
      centerY: root.height / 2
      radiusX: (root.width - root.line) / 2
      radiusY: radiusX
      startAngle: -90
      sweepAngle: sweep
    }
  }
  Shape {
    anchors.fill: parent
    preferredRendererType: Shape.CurveRenderer
    Arc { strokeColor: Qt.alpha(Colours.m3onErrorContainer, 0.2) }
    Arc { strokeColor: Colours.m3onErrorContainer; sweep: 360 * root.value }
  }
  MText {
    anchors.centerIn: parent
    text: root.text
    color: Colours.m3onErrorContainer
    font.pointSize: Tk.body.large * 1.2
    weight: Font.DemiBold
  }
}
