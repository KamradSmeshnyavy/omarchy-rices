import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../.."

// Settings › Plugins › <plugin>. Laid out like AppInfo (Caelestia's nexus
// apps/AppInfo.qml): header, the switch, actions, details. Version, author
// and licence are read from the plugin's own manifest.json, which the
// catalog lists but `omarchy plugin list` doesn't carry.
ColumnLayout {
  id: root
  property var row
  property var settings
  property bool first
  property bool last

  readonly property var plugin: settings ? PluginService.byId(settings.selectedPlugin) : null
  property var manifest: ({})
  property bool confirmRemove: false

  FileView {
    path: root.plugin && root.plugin.manifestPath ? root.plugin.manifestPath : ""
    blockLoading: true
    onLoaded: { try { root.manifest = JSON.parse(text()) } catch (e) { root.manifest = {} } }
  }

  function author(m) {
    const a = m.author
    if (!a) return ""
    return typeof a === "string" ? a : (a.name || "")
  }

  spacing: Tk.spacing.extraSmall / 2

  RowLayout {
    Layout.fillWidth: true
    Layout.bottomMargin: Tk.spacing.large
    spacing: Tk.spacing.large
    MIcon {
      text: "extension"
      size: Tk.iconSize.extraLarge
      fill: root.plugin && root.plugin.enabled ? 1 : 0
      color: root.plugin && root.plugin.enabled ? Colours.m3primary : Colours.m3subtext
    }
    ColumnLayout {
      Layout.fillWidth: true
      spacing: 0
      MText {
        Layout.fillWidth: true
        text: root.plugin ? root.plugin.name : ""
        font.pointSize: Tk.title.large
        weight: Font.Medium
        elide: Text.ElideRight
      }
      MText {
        Layout.fillWidth: true
        visible: text !== ""
        text: root.plugin ? root.plugin.description : ""
        color: Colours.m3subtext
        wrapMode: Text.WordWrap
      }
    }
  }

  RowToggle {
    Layout.fillWidth: true
    first: true
    last: true
    text: Tr.t("Enabled", "PluginInfo")
    subtext: !root.plugin ? ""
      : root.plugin.managed ? Tr.t("Managed by Caelestia's ") + (root.plugin.clonedFrom === "omarchy.lock" ? Tr.t("lock screen") : root.plugin.clonedFrom === "omarchy.osd" ? "OSD" : "notification") + Tr.t(" handover")
      : root.plugin.isBar ? (root.plugin.active ? Tr.t("This is the bar in use") : Tr.t("A bar is picked with omarchy bar, not enabled"))
      : !root.plugin.toggleable ? Tr.t("Omarchy needs this plugin")
      : root.plugin.kinds.indexOf("bar-widget") >= 0 ? Tr.t("Enabling places its widget in the bar")
      : Tr.t("Load it in the shell")
    checked: !!root.plugin && root.plugin.enabled
    disabled: !root.plugin || !root.plugin.toggleable || PluginService.busyId !== ""
    onToggled: c => PluginService.setEnabled(root.plugin.id, c)
  }

  // Bar widgets: in the bar or not (bar.plugins.hidden), then pinned or
  // behind the plugin pill's chevron.
  readonly property bool isWidget: !!root.plugin && root.plugin.enabled && root.plugin.kinds.indexOf("bar-widget") >= 0
  readonly property bool widgetHidden: !!root.plugin && Config.o.bar.plugins.hidden.indexOf(root.plugin.id) >= 0
  RowToggle {
    Layout.fillWidth: true
    Layout.topMargin: Tk.spacing.small
    first: true
    last: root.widgetHidden
    visible: root.isWidget
    text: Tr.t("Show in the bar")
    subtext: Tr.t("Off, its widget is left out of the bar. The plugin keeps running")
    checked: !root.widgetHidden
    onToggled: c => PluginService.setBarMode(root.plugin.id,
      !c ? "hidden" : Config.o.bar.plugins.unpinned.indexOf(root.plugin.id) >= 0 ? "overflow" : "pinned")
  }
  RowToggle {
    Layout.fillWidth: true
    first: false
    last: true
    visible: root.isWidget && !root.widgetHidden
    text: Tr.t("Pinned to the bar")
    subtext: Tr.t("Off, it waits behind the plugin pill's chevron")
    checked: !!root.plugin && Config.o.bar.plugins.unpinned.indexOf(root.plugin.id) < 0
    onToggled: c => PluginService.setBarMode(root.plugin.id, c ? "pinned" : "overflow")
  }

  // Third-party only: update from git / remove (confirmed inline).
  SectionHeader { visible: !!root.plugin && !root.plugin.firstParty; row: ({ text: Tr.t("Manage", "PluginInfo") }) }
  ConnectedRect {
    Layout.fillWidth: true
    visible: !!root.plugin && !root.plugin.firstParty
    first: true
    last: true
    implicitHeight: mr.implicitHeight + Tk.padding.medium * 2
    RowLayout {
      id: mr
      anchors.fill: parent
      anchors.margins: Tk.padding.medium
      anchors.leftMargin: Tk.padding.largeIncreased
      spacing: Tk.spacing.medium
      MText {
        Layout.fillWidth: true
        text: root.confirmRemove ? Tr.t("Remove ") + (root.plugin ? root.plugin.name : "") + Tr.t("? Its folder is deleted.")
          : Tr.t("The shell reloads its plugins, so Settings closes and comes back here.")
        color: root.confirmRemove ? Colours.m3error : Colours.m3subtext
        font.pointSize: Tk.label.medium
        wrapMode: Text.WordWrap
      }
      IconTextButton {
        isRound: true
        fontSize: Tk.body.medium
        visible: !root.confirmRemove
        icon: "update"
        text: Tr.t("Update", "PluginInfo")
        type: "tonal"
        horizontalPadding: Tk.padding.large
        verticalPadding: Tk.padding.small
        onClicked: PluginService.update(root.plugin.id)
      }
      IconTextButton {
        isRound: true
        fontSize: Tk.body.medium
        visible: root.confirmRemove
        icon: "close"
        text: Tr.t("Cancel")
        type: "tonal"
        horizontalPadding: Tk.padding.large
        verticalPadding: Tk.padding.small
        onClicked: root.confirmRemove = false
      }
      IconTextButton {
        isRound: true
        fontSize: Tk.body.medium
        icon: "delete"
        text: root.confirmRemove ? Tr.t("Remove") : Tr.t("Remove…")
        type: root.confirmRemove ? "filled" : "tonal"
        disabled: !root.plugin || !root.plugin.removable
        horizontalPadding: Tk.padding.large
        verticalPadding: Tk.padding.small
        onClicked: {
          if (!root.confirmRemove) { root.confirmRemove = true; return }
          PluginService.remove(root.plugin.id)
          root.confirmRemove = false
        }
      }
    }
  }

  SectionHeader { row: ({ text: Tr.t("Details") }) }
  Repeater {
    id: details
    model: root.plugin ? [
      ["ID", root.plugin.id],
      [Tr.t("Source"), root.plugin.firstParty ? Tr.t("Built-in (Omarchy)") : Tr.t("Third-party", "PluginInfo")],
      [Tr.t("Kinds"), root.plugin.kinds.join(", ")],
      [Tr.t("Category"), root.plugin.category],
      [Tr.t("Version"), root.manifest.version || ""],
      [Tr.t("Author"), root.author(root.manifest)],
      [Tr.t("Licence"), root.manifest.license || ""],
      [Tr.t("Cloned from"), root.plugin.clonedFrom],
      [Tr.t("Folder"), root.plugin.sourceDir]
    ].filter(d => d[1]) : []
    ConnectedRect {
      required property var modelData
      required property int index
      Layout.fillWidth: true
      first: index === 0
      last: index === details.count - 1
      implicitHeight: dr.implicitHeight + Tk.padding.medium * 2
      RowLayout {
        id: dr
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: Tk.padding.largeIncreased
        anchors.rightMargin: Tk.padding.largeIncreased
        spacing: Tk.spacing.large
        MText { text: modelData[0] }
        MText {
          Layout.fillWidth: true
          text: modelData[1]
          color: Colours.m3onSurfaceVariant
          horizontalAlignment: Text.AlignRight
          wrapMode: Text.WrapAnywhere
        }
      }
    }
  }
}
