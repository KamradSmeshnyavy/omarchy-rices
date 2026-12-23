import QtQuick
import QtQuick.Layouts
import "../.."

// caelestia: ползунок панели Super+M — подпись, значение и толстый ползунок M3; значок слева может быть кнопкой.
Rectangle {
  id: root
  property string icon
  property string title
  property string valueText: Math.round(slider.pos * 100) + "%"
  property alias value: slider.value
  property alias keyStep: slider.keyStep
  property alias live: slider.interactionOnMove
  readonly property alias pos: slider.pos
  readonly property alias dragging: slider.dragging
  property bool button
  property bool off
  signal moved(real value)
  signal pressedIcon()

  width: parent ? parent.width : implicitWidth
  implicitHeight: layout.implicitHeight + Tk.padding.medium * 2
  radius: Tk.rounding.largeIncreased
  color: Colours.m3surfaceContainer

  ColumnLayout {
    id: layout
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    anchors.leftMargin: Tk.padding.medium
    anchors.rightMargin: Tk.padding.medium
    spacing: Tk.spacing.small

    RowLayout {
      spacing: Tk.spacing.small
      IconButton {
        visible: root.button
        icon: root.icon
        type: "text"
        iconSize: Tk.iconSize.small
        onClicked: root.pressedIcon()
      }
      MIcon {
        visible: !root.button
        text: root.icon
        size: Tk.iconSize.small
        color: Colours.m3onSurfaceVariant
      }
      MText {
        Layout.fillWidth: true
        text: root.title
        font.pointSize: Tk.body.medium
        elide: Text.ElideRight
      }
      MText {
        text: root.valueText
        color: Colours.m3onSurfaceVariant
        font.pointSize: Tk.body.medium
        font.features: ({ "tnum": 1 })
      }
    }
    MSlider {
      id: slider
      Layout.fillWidth: true
      implicitHeight: Tk.px(28)
      opacity: root.off ? 0.45 : 1
      Behavior on opacity { Anim { type: "effects" } }
      onMoved: v => root.moved(v)
      WheelHandler {
        acceptedDevices: PointerDevice.Mouse
        onWheel: e => root.moved(Math.max(0, Math.min(1, slider.value + (e.angleDelta.y > 0 ? 1 : -1) * slider.keyStep)))
      }
    }
  }
}
