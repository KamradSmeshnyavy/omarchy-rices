import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../.."

// caelestia: окна Hyprland. У автора — свой caelestia.lua с отступами и анимациями; у нас окнами всех райсов
// управляет Customizer, поэтому здесь ссылки на его разделы; отдельные опции — на страницах SheetPages.js.
ColumnLayout {
  id: root
  property var settings
  property var row
  property bool first
  property bool last
  spacing: Tk.spacing.extraSmall / 2

  readonly property var links: [
    { key: "anims", icon: "animation", label: Tr.t("Window animations"), sub: Tr.t("How windows open, close and move") },
    { key: "windows", icon: "select_window", label: Tr.t("Gaps, rounding, borders"), sub: Tr.t("The space around windows and their corners") },
    { key: "blur", icon: "blur_on", label: Tr.t("Blur"), sub: Tr.t("What is behind transparent windows") },
    { key: "opacity", icon: "opacity", label: Tr.t("Window transparency"), sub: Tr.t("Active and inactive windows") },
    { key: "shaders", icon: "tv", label: Tr.t("Screen shaders"), sub: Tr.t("Film grain, old tube, warm tones") }
  ]

  DrawnCard {
    Layout.fillWidth: true
    Layout.bottomMargin: Tk.spacing.medium
    icon: "select_window"
    title: Tr.t("Ready styles live in Customizer")
    about: Tr.t("Whole sets for windows, shared by every rice. What you change on these pages stays on top")
  }
  Repeater {
    model: root.links
    ConnectedRect {
      id: link
      required property var modelData
      required property int index
      Layout.fillWidth: true
      first: index === 0
      last: index === root.links.length - 1
      implicitHeight: lr.implicitHeight + Tk.padding.medium * 2
      StateLayer {
        onClicked: {
          root.settings.closeRequested()
          Quickshell.execDetached(["omarchy-shell", "shell", "summon", "kamradsmeshnyavy.customizer", JSON.stringify({ category: link.modelData.key })])
        }
      }
      RowLayout {
        id: lr
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: Tk.padding.largeIncreased
        anchors.rightMargin: Tk.padding.largeIncreased
        spacing: Tk.spacing.medium
        MIcon { text: link.modelData.icon; size: Tk.iconSize.medium; fill: 1; color: Colours.m3onSurfaceVariant }
        RowLabel { Layout.fillWidth: true; text: link.modelData.label; subtext: link.modelData.sub }
        MIcon { text: "open_in_new"; size: Tk.iconSize.medium; color: Colours.m3onSurfaceVariant }
      }
    }
  }
}
