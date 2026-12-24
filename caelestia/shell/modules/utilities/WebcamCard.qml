import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "../.."

// caelestia: зеркало — посмотреть на себя перед звонком. Панель закрылась — камера выключилась.
GlassCard {
  id: root
  property var scope
  readonly property bool open: MirrorService.on && !!scope && scope.utilities
  implicitHeight: layout.implicitHeight + Tk.padding.extraLargeIncreased
  radius: Tk.rounding.large
  fill: Colours.m3surfaceContainer
  Behavior on implicitHeight { Anim {} }
  clip: true

  Connections {
    target: root.scope
    function onUtilitiesChanged() { if (!root.scope.utilities) MirrorService.on = false; else MirrorService.refresh() }
  }

  ColumnLayout {
    id: layout
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: parent.top
    anchors.margins: Tk.padding.large
    spacing: Tk.spacing.medium
    RowLayout {
      Layout.fillWidth: true
      spacing: Tk.spacing.medium
      Rectangle {
        implicitWidth: implicitHeight
        implicitHeight: icon.implicitHeight + Tk.padding.large
        radius: Tk.rounding.full
        color: root.open ? Colours.cOn : Colours.m3secondaryContainer
        Behavior on color { CAnim {} }
        MIcon { id: icon; anchors.centerIn: parent; text: "videocam"; fill: root.open ? 1 : 0; size: Tk.iconSize.large; color: root.open ? Colours.cOnText : Colours.m3onSecondaryContainer }
      }
      ColumnLayout {
        Layout.fillWidth: true
        spacing: 0
        MText { Layout.fillWidth: true; text: Tr.t("Webcam mirror"); font.pointSize: Tk.body.medium; elide: Text.ElideRight }
        MText { Layout.fillWidth: true; text: root.open ? Tr.t("The camera is on until the panel closes") : Tr.t("Look at yourself before a call"); color: Colours.m3onSurfaceVariant; font.pointSize: Tk.body.small; elide: Text.ElideRight }
      }
      MSwitch { checked: root.open; onToggled: MirrorService.on = !MirrorService.on }
    }
    ClippingRectangle {
      visible: root.open
      Layout.fillWidth: true
      implicitHeight: Math.round(width * 9 / 16)
      radius: Tk.rounding.medium
      color: Colours.m3surfaceContainerHighest
      Loader { id: view; anchors.fill: parent; active: root.open; source: "MirrorView.qml" }
      MText {
        anchors.centerIn: parent
        visible: text !== ""
        text: view.item ? view.item.problem : ""
        color: Colours.m3onSurfaceVariant
      }
      Row {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: Tk.padding.medium
        spacing: Tk.spacing.small
        visible: !!view.item && view.item.problem === ""
        IconButton { type: "tonal"; icon: "flip"; onClicked: MirrorService.flipped = !MirrorService.flipped }
        IconButton { type: "filled"; icon: "photo_camera"; onClicked: view.item.photo() }
        IconButton { type: "tonal"; icon: "cameraswitch"; visible: !!view.item && view.item.cameras > 1; onClicked: MirrorService.device++ }
      }
    }
  }
}
