import QtQuick
import "../.."

// caelestia: плитка столбца Super+M. Выключено — круг, включено — залитый «сквиркл»; кольцо — курсор клавиатуры.
Item {
  id: root
  property string icon
  property bool on
  property bool current
  property bool cursor
  signal clicked()

  Rectangle {
    id: body
    anchors.fill: parent
    radius: state.pressed ? Tk.rounding.small : root.on ? Tk.rounding.large : Tk.pill(height)
    color: root.on ? Colours.m3primary : root.current ? Colours.m3surfaceContainerHighest : Colours.m3surfaceContainer
    Behavior on radius { Anim { type: "fastSpatial" } }
    Behavior on color { CAnim {} }
    StateLayer {
      id: state
      showFocus: false
      color: root.on ? Colours.m3onPrimary : Colours.m3onSurface
      onClicked: root.clicked()
    }
    MIcon {
      anchors.centerIn: parent
      animate: true
      text: root.icon
      size: Tk.iconSize.medium
      fill: root.on || root.current ? 1 : 0
      color: root.on ? Colours.m3onPrimary : root.current ? Colours.m3onSurface : Colours.m3onSurfaceVariant
      Behavior on fill { Anim { type: "effects" } }
    }
  }
  Rectangle {
    anchors.fill: parent
    anchors.margins: root.current ? -4 : 0
    radius: body.radius + 4
    color: "transparent"
    border.width: 2
    border.color: Colours.m3tertiary
    opacity: !root.current ? 0 : root.cursor ? 1 : 0.35
    Behavior on opacity { Anim { type: "effects" } }
    Behavior on anchors.margins { Anim { type: "fastSpatial" } }
  }
}
