import QtQuick
import QtQuick.Layouts
import "../../.."

// Caelestia NavRow: icon, label, status line, chevron; opens a sub-page.
ConnectedRect {
  id: root
  property var row
  property var settings
  readonly property string status: {
    if (row.subtext) return row.subtext
    // "fn:<id>": a live line from DisplayService (Settings › Display's rows).
    if (String(row.status || "").startsWith("fn:")) return DisplayService.navStatus(row.status.slice(3))
    if (row.status === "bar") return Config.o.bar.persistent ? Tr.t("Always visible") : Config.o.bar.showOnHover ? Tr.t("Reveal on hover") : Tr.t("Hidden until toggled")
    if (row.status === "motion") return Liquid.enabled ? Tr.t("Liquid", "RowNav") : Morph.enabled ? Tr.t("Morph", "RowNav") : "Caelestia"
    if (row.status) return Config.get(row.status) ? Tr.t("Enabled", "RowNav") : Tr.t("Disabled", "RowNav")
    return ""
  }

  implicitHeight: rl.implicitHeight + Tk.padding.medium * 2

  StateLayer {
    onClicked: root.settings.push(root.row.page)
  }
  RowLayout {
    id: rl
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    anchors.leftMargin: Tk.padding.largeIncreased
    anchors.rightMargin: Tk.padding.largeIncreased
    spacing: Tk.spacing.medium
    MIcon { text: root.row.icon; size: Tk.iconSize.medium; fill: 1; color: Colours.m3onSurfaceVariant }
    RowLabel { Layout.fillWidth: true; text: root.row.label; subtext: root.status }
    MIcon { text: "chevron_right"; size: Tk.iconSize.medium; color: Colours.m3onSurfaceVariant }
  }
}
