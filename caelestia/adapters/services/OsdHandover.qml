pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import ".."

// Замена его OsdHandover: события OSD отдаёт наш плагин kamradsmeshnyavy.osd (CaeTakes.qml) — клон не нужен.
Handover {
  title: "Volume and brightness OSD"
  readonly property bool own: probe.loaded
  readonly property bool installed: own
  readonly property bool refused: false
  readonly property string refusedReason: ""
  readonly property bool unverified: false
  readonly property bool needsRestart: false
  readonly property bool outdated: false
  readonly property bool active: own
  function restartShell() {}

  property FileView probe: FileView {
    path: Quickshell.env("HOME") + "/.config/omarchy/plugins/kamradsmeshnyavy.osd/CaeTakes.qml"
    printErrors: false
  }
}
