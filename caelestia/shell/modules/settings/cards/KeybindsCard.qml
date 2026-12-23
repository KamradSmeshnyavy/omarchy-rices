import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../.."

// caelestia: какие клавиши что открывают. Сочетания читаются из Hyprland (hyprctl binds) по описанию привязки из
// apps/hyprland/bindings.lua: перенесли на другую клавишу — здесь новая, убрали — строки нет.
ColumnLayout {
  id: root
  property var settings
  property var row
  property bool first
  property bool last
  spacing: 0

  property var bound: ({})     // описание привязки → [сочетание, …], сочетание — список клавиш

  // desc — описания в Hyprland через |, берём первое найденное. Палка нужна и у одиночных: с ней vendor.py не примет
  // описание за надпись и не переведёт
  readonly property var groups: [
    { title: Tr.t("Panels"), rows: [
      { desc: "Settings|", icon: "tune", label: Tr.t("Settings", "KeybindsCard") },
      { desc: "Notifications|", icon: "notifications", label: Tr.t("Notifications", "KeybindsCard") },
      { desc: "Dashboard|", icon: "dashboard", label: Tr.t("Dashboard", "KeybindsCard") },
      { desc: "Player|", icon: "music_note", label: Tr.t("Player") },
      { desc: "Workspace overview|", icon: "grid_view", label: Tr.t("Workspace overview") },
      { desc: "Power menu|", icon: "power_settings_new", label: Tr.t("Power menu") },
      { desc: "Settings sheet|", icon: "settings", label: Tr.t("All settings") },
      { desc: "Command line|", icon: "terminal", label: Tr.t("Command line") }
    ] },
    { title: Tr.t("Look"), rows: [
      { desc: "Omarchy Customizer|", icon: "brush", label: "Customizer" },
      { desc: "Theme menu|", icon: "palette", label: Tr.t("Themes") },
      { desc: "Background switcher|", icon: "wallpaper", label: Tr.t("Wallpapers") },
      { desc: "Next rice profile|", icon: "style", label: Tr.t("Next look profile") },
      { desc: "Edit desktop widgets|", icon: "widgets", label: Tr.t("Desktop widgets") },
      { desc: "Next transparency preset|", icon: "opacity", label: Tr.t("Transparency") },
      { desc: "Next blur preset|", icon: "blur_on", label: Tr.t("Window blur") },
      { desc: "Toggle screen shader|", icon: "tv", label: Tr.t("Screen shader") }
    ] },
    { title: Tr.t("Tools"), rows: [
      { desc: "Clipboard manager|Clipboard", icon: "content_paste", label: Tr.t("Clipboard", "KeybindsCard") },
      { desc: "Screenshot (Shot)|Screenshot", icon: "screenshot_monitor", label: Tr.t("Screenshot") },
      { desc: "Screenrecording|", icon: "screen_record", label: Tr.t("Screen recorder") },
      { desc: "Decode QR from screenshot|", icon: "qr_code_scanner", label: Tr.t("QR code from the screen") },
      { desc: "Toggle reading mode|", icon: "auto_stories", label: Tr.t("Reading mode") },
      { desc: "Stream curtain: hide windows from screen sharing|", icon: "visibility_off", label: Tr.t("Hide windows from screen sharing") }
    ] }
  ]
  readonly property var inside: [
    { keys: [["↑", "↓", "←", "→"], ["H", "J", "K", "L"]], icon: "open_with", label: Tr.t("Move") },
    { keys: [["Enter"]], icon: "keyboard_return", label: Tr.t("Choose or go inside") },
    { keys: [["Space"]], icon: "toggle_on", label: Tr.t("Toggle without going inside") },
    { keys: [["1 – 7"]], icon: "pin", label: Tr.t("Straight to a section") },
    { keys: [["/"]], icon: "search", label: Tr.t("Search in Settings") },
    { keys: [["Esc"]], icon: "undo", label: Tr.t("Back, then close") }
  ]
  readonly property var names: ({ grave: "`", semicolon: ";", comma: ",", period: ".", slash: "/", escape: "Esc", return: "Enter", space: "Space", print: "PrtSc", tab: "Tab" })

  function combo(b) {
    const out = []
    if (b.modmask & 64) out.push("Super")
    if (b.modmask & 4) out.push("Ctrl")
    if (b.modmask & 8) out.push("Alt")
    if (b.modmask & 1) out.push("Shift")
    const k = String(b.key)
    out.push(names[k.toLowerCase()] || (k.length === 1 ? k.toUpperCase() : k))
    return out
  }
  function keysFor(desc) {
    for (const d of desc.split("|")) if (bound[d]) return bound[d].slice(0, 2)
    return []
  }

  Process {
    running: true
    command: ["hyprctl", "binds", "-j"]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          const out = {}
          JSON.parse(text).forEach(b => {
            if (b.description && b.key && !/^XF86/.test(b.key)) (out[b.description] = out[b.description] || []).push(root.combo(b))
          })
          root.bound = out
        } catch (e) {
          console.warn("caelestia: hyprctl binds:", e)
        }
      }
    }
  }

  DrawnCard {
    Layout.fillWidth: true
    icon: "keyboard"
    title: Tr.t("Key bindings")
    about: Tr.t("Read from Hyprland right now, so your own changes show up here")
    Pill {
      icon: "search"
      label: Tr.t("Every binding")
      filled: true
      onClicked: { root.settings.closeRequested(); Quickshell.execDetached(["omarchy-menu-keybindings"]) }
    }
    Pill {
      icon: "edit"
      label: Tr.t("Open bindings.lua")
      onClicked: { root.settings.closeRequested(); Quickshell.execDetached(["omarchy-launch-editor", Quickshell.env("HOME") + "/.config/hypr/bindings.lua"]) }
    }
  }

  Repeater {
    model: root.groups
    KeyGroup {
      required property var modelData
      title: modelData.title
      rows: modelData.rows.map(r => ({ icon: r.icon, label: r.label, keys: root.keysFor(r.desc) })).filter(r => r.keys.length)
    }
  }
  KeyGroup { title: Tr.t("Inside a panel"); rows: root.inside }

  component KeyGroup: ColumnLayout {
    id: group
    property string title
    property var rows
    Layout.fillWidth: true
    visible: rows.length > 0
    spacing: Tk.spacing.extraSmall / 2
    SectionHeader { Layout.fillWidth: true; row: ({ text: group.title }) }
    Repeater {
      model: group.rows
      ConnectedRect {
        id: kr
        required property var modelData
        required property int index
        Layout.fillWidth: true
        first: index === 0
        last: index === group.rows.length - 1
        implicitHeight: Math.max(kl.implicitHeight, Tk.px(28)) + Tk.padding.medium * 2
        RowLayout {
          id: kl
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          anchors.leftMargin: Tk.padding.largeIncreased
          anchors.rightMargin: Tk.padding.largeIncreased
          spacing: Tk.spacing.medium
          MIcon { text: kr.modelData.icon; size: Tk.iconSize.medium; fill: 1; color: Colours.m3onSurfaceVariant }
          RowLabel { Layout.fillWidth: true; text: kr.modelData.label }
          Repeater {
            model: kr.modelData.keys
            Row {
              id: combo
              required property var modelData
              required property int index
              Layout.leftMargin: index > 0 ? Tk.spacing.medium : 0
              spacing: Tk.spacing.extraSmall
              Repeater {
                model: combo.modelData
                Rectangle {
                  required property string modelData
                  width: Math.max(Tk.px(28), kt.implicitWidth + Tk.padding.small * 2)
                  height: Tk.px(28)
                  radius: Tk.rounding.small
                  color: Colours.m3surfaceContainerHighest
                  MText { id: kt; anchors.centerIn: parent; text: parent.modelData; font.pointSize: Tk.label.medium; weight: Font.Medium }
                }
              }
            }
          }
        }
      }
    }
  }
}
