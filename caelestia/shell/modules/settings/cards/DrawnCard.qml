import QtQuick
import QtQuick.Layouts
import "../../.."

// caelestia: кто рисует уведомления, шкалы и блокировку. У автора здесь были кнопки «передачи» (клоны плагинов Omarchy);
// у нас этим заняты свои плагины, поэтому карточка только рассказывает. Кнопки — содержимое (Pill).
ConnectedRect {
  id: root

  property string icon
  property string title
  property string about
  property string chip
  property bool active: true
  default property alias actions: pills.data

  first: true
  last: true
  implicitHeight: col.implicitHeight + Tk.padding.largeIncreased * 2

  ColumnLayout {
    id: col
    anchors.fill: parent
    anchors.margins: Tk.padding.largeIncreased
    spacing: Tk.spacing.large

    RowLayout {
      spacing: Tk.spacing.large
      MShape {
        implicitSize: Tk.px(56)
        shape: root.active ? "cookie9" : "circle"
        color: root.active ? Colours.m3primaryContainer : Colours.m3surfaceContainerHighest
        MIcon {
          anchors.centerIn: parent
          text: root.icon
          size: Tk.iconSize.large
          fill: 1
          color: root.active ? Colours.m3onPrimaryContainer : Colours.m3onSurfaceVariant
        }
      }
      ColumnLayout {
        Layout.fillWidth: true
        spacing: Tk.spacing.extraSmall / 2
        RowLayout {
          spacing: Tk.spacing.medium
          MText { text: root.title; font.pointSize: Tk.title.small; weight: Font.Medium }
          Rectangle {
            visible: root.chip !== ""
            implicitWidth: chipText.implicitWidth + Tk.padding.medium * 2
            implicitHeight: chipText.implicitHeight + Tk.padding.extraSmall * 2
            radius: Tk.pill(height)
            color: root.active ? Colours.m3tertiaryContainer : "transparent"
            border.width: root.active ? 0 : 1
            border.color: Colours.m3outlineVariant
            MText {
              id: chipText
              anchors.centerIn: parent
              text: root.chip
              font.pointSize: Tk.label.small
              weight: Font.Medium
              color: root.active ? Colours.m3onTertiaryContainer : Colours.m3onSurfaceVariant
            }
          }
        }
        MText { Layout.fillWidth: true; wrapMode: Text.WordWrap; color: Colours.m3onSurfaceVariant; text: root.about }
      }
    }
    Flow {
      id: pills
      Layout.fillWidth: true
      visible: children.length > 0
      spacing: Tk.spacing.small
    }
  }
}
