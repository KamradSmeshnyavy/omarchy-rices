import QtQuick
import "../.."

// caelestia: слитная группа кнопок M3 — выбранная закругляется в пилюлю. model: [{id, name, icon}].
// Подписи не помещаются в один ряд — кнопки ложатся в несколько рядов поровну.
Grid {
  id: root
  property var model: []
  property string current
  property bool disabled
  signal picked(string id)

  readonly property int count: model.length
  property real widest: 0   // самая длинная подпись с полями
  onModelChanged: widest = 0
  function cell(n) { return (width - spacing * (n - 1)) / Math.max(1, n) }
  columns: {
    let n = Math.max(1, count)
    while (n > 1 && cell(n) < widest) n--
    return Math.ceil(count / Math.ceil(count / n)) || 1
  }

  width: parent ? parent.width : implicitWidth
  spacing: Tk.spacing.extraSmall / 2

  Repeater {
    model: root.model
    Rectangle {
      id: seg
      required property var modelData
      required property int index
      readonly property bool on: modelData.id === root.current
      readonly property real inner: on ? height / 2 : Tk.rounding.small
      property string navKey: "seg-" + modelData.id
      width: root.cell(root.columns)
      height: Tk.px(44)
      color: on ? Colours.m3primary : Colours.m3surfaceContainerHighest
      opacity: root.disabled && !on ? 0.45 : 1
      topLeftRadius: index === 0 ? Tk.pill(height) : inner
      bottomLeftRadius: index === Math.floor((root.count - 1) / root.columns) * root.columns ? Tk.pill(height) : inner
      topRightRadius: index === root.columns - 1 ? Tk.pill(height) : inner
      bottomRightRadius: index === root.count - 1 ? Tk.pill(height) : inner
      Behavior on color { CAnim {} }
      Behavior on topLeftRadius { Anim { type: "fastSpatial" } }
      Behavior on topRightRadius { Anim { type: "fastSpatial" } }
      Behavior on bottomLeftRadius { Anim { type: "fastSpatial" } }
      Behavior on bottomRightRadius { Anim { type: "fastSpatial" } }
      StateLayer {
        disabled: root.disabled
        color: seg.on ? Colours.m3onPrimary : Colours.m3onSurface
        onClicked: root.picked(seg.modelData.id)
      }
      Row {
        anchors.centerIn: parent
        spacing: Tk.spacing.extraSmall
        readonly property real need: implicitWidth + Tk.padding.small * 2
        onNeedChanged: root.widest = Math.max(root.widest, need)
        Component.onCompleted: root.widest = Math.max(root.widest, need)
        MIcon {
          visible: !!seg.modelData.icon
          anchors.verticalCenter: parent.verticalCenter
          text: seg.modelData.icon || ""
          size: Tk.iconSize.small
          fill: seg.on ? 1 : 0
          color: seg.on ? Colours.m3onPrimary : Colours.m3onSurfaceVariant
        }
        MText {
          anchors.verticalCenter: parent.verticalCenter
          text: seg.modelData.name
          color: seg.on ? Colours.m3onPrimary : Colours.m3onSurfaceVariant
          font.pointSize: Tk.body.small
          weight: seg.on ? Font.Medium : Font.Normal
        }
      }
    }
  }
}
