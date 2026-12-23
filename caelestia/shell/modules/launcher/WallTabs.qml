import QtQuick
import "../.."

// caelestia: вкладки над каруселью обоев (services/WallLibrary.qml). Вверх / вниз — соседняя вкладка.
Row {
  id: root
  spacing: Tk.spacing.small

  Repeater {
    model: WallLibrary.tabs
    Rectangle {
      id: chip
      required property var modelData
      readonly property bool on: modelData.id === WallLibrary.tab
      width: inner.implicitWidth + Tk.padding.medium * 2
      height: Tk.px(32)
      radius: on ? height / 2 : Tk.rounding.small
      color: on ? Colours.m3secondaryContainer : "transparent"
      border.width: on ? 0 : 1
      border.color: Colours.m3outlineVariant
      Behavior on radius { Anim { type: "fastSpatial" } }
      Behavior on color { CAnim {} }
      StateLayer {
        color: chip.on ? Colours.m3onSecondaryContainer : Colours.m3onSurfaceVariant
        onClicked: WallLibrary.pick(chip.modelData.id)
      }
      Row {
        id: inner
        anchors.centerIn: parent
        spacing: Tk.spacing.extraSmall
        MIcon {
          anchors.verticalCenter: parent.verticalCenter
          text: chip.modelData.icon
          size: Tk.iconSize.small
          fill: chip.on ? 1 : 0
          color: chip.on ? Colours.m3onSecondaryContainer : Colours.m3onSurfaceVariant
        }
        MText {
          anchors.verticalCenter: parent.verticalCenter
          text: chip.modelData.name
          color: chip.on ? Colours.m3onSecondaryContainer : Colours.m3onSurfaceVariant
          font.pointSize: Tk.label.large
          weight: Font.Medium
        }
        MText {
          anchors.verticalCenter: parent.verticalCenter
          text: chip.modelData.count
          opacity: 0.7
          color: chip.on ? Colours.m3onSecondaryContainer : Colours.m3onSurfaceVariant
          font.pointSize: Tk.label.medium
        }
      }
    }
  }
}
