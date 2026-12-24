import QtQuick
import "../.."

// caelestia: громкость и яркость варианта Skew — полоса делений внизу экрана (наклон даёт ScreenScope).
Item {
  id: root
  readonly property bool light: OsdService.lastKind === "brightness"
  readonly property real value: Math.max(0, Math.min(1, light ? OsdService.brightness : OsdService.volume))
  readonly property bool off: !light && OsdService.muted
  readonly property int count: 20
  readonly property int lit: Math.round(value * count)
  implicitWidth: Tk.px(480)
  implicitHeight: Tk.px(64)

  MIcon {
    id: icon
    x: Tk.padding.extraLarge
    anchors.verticalCenter: parent.verticalCenter
    text: root.light ? "brightness_" + (Math.round(root.value * 6) + 1) : AudioService.volumeIcon(root.value, OsdService.muted)
    size: Tk.iconSize.large
    color: Colours.m3onSurface
  }
  MouseArea {
    id: bars
    anchors.left: icon.right
    anchors.leftMargin: Tk.spacing.large
    anchors.right: number.left
    anchors.rightMargin: Tk.spacing.medium
    height: Tk.px(34)
    anchors.verticalCenter: parent.verticalCenter
    cursorShape: Qt.PointingHandCursor
    function put(x) {
      const v = Math.max(0, Math.min(1, x / width))
      if (root.light) OsdService.setBrightness(v); else OsdService.setVolume(v)
    }
    onPressed: e => put(e.x)
    onPositionChanged: e => { if (pressed) put(e.x) }
    onWheel: e => { const d = e.angleDelta.y > 0 ? 1 : -1; if (root.light) OsdService.stepBrightness(d); else OsdService.stepVolume(d) }
    Row {
      anchors.fill: parent
      spacing: Tk.px(4)
      Repeater {
        model: root.count
        Rectangle {
          required property int index
          width: (bars.width - Tk.px(4) * (root.count - 1)) / root.count
          height: bars.height
          color: index >= root.lit ? Colours.m3surfaceContainerHighest : root.off ? Colours.m3subtext : index >= root.lit - 2 ? Colours.m3primary : Colours.m3secondary
          Behavior on color { CAnim {} }
        }
      }
    }
  }
  MText {
    id: number
    anchors.right: parent.right
    anchors.rightMargin: Tk.padding.extraLarge
    anchors.verticalCenter: parent.verticalCenter
    width: Tk.px(40)
    horizontalAlignment: Text.AlignRight
    text: Math.round(root.value * 100)
    font.family: Tk.clock
    axes: ({})
    font.pointSize: Tk.title.small
    weight: Font.Bold
  }
}
