import QtQuick
import "../.."

// caelestia: подзаголовок группы в панели Super+M
MText {
  width: parent ? parent.width : implicitWidth
  leftPadding: Tk.padding.extraSmall
  topPadding: Tk.padding.small
  color: Colours.m3onSurfaceVariant
  font.pointSize: Tk.label.medium
  weight: Font.Medium
  elide: Text.ElideRight
}
