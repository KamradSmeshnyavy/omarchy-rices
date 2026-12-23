import QtQuick
import Quickshell
import Quickshell.Io
import "../../.."

// caelestia: какой вид блокировки выбран в kamradsmeshnyavy.lock (lock-design.json). Ставит его Customizer — тем же
// путём, что и из своего списка.
DrawnCard {
  id: root
  property var settings
  property var row
  property string design: ""

  icon: "lock"
  title: "Lock screen"
  active: design === "caelestia"
  chip: active ? "Drawn by Caelestia" : "Drawn by another design"
  about: active ? "Password and session lock stay with Omarchy; Caelestia only draws the screen"
    : "The switches below belong to Caelestia's lock screen: turn it on to see them work"

  FileView {
    path: Quickshell.env("HOME") + "/.config/omarchy/lock-design.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: {
      try { root.design = String(JSON.parse(text()).design || "") } catch (e) { root.design = "" }
    }
    onLoadFailed: root.design = ""
  }

  Pill {
    visible: !root.active
    icon: "check"
    label: "Use Caelestia's"
    filled: true
    onClicked: Quickshell.execDetached(["/usr/bin/python3", "-I", Quickshell.env("HOME") + "/.config/omarchy/plugins/kamradsmeshnyavy.customizer/backend/run.py", "apply", "lock", "caelestia"])
  }
  Pill {
    icon: "visibility"
    label: "Preview"
    filled: root.active
    onClicked: {
      root.settings.closeRequested()
      Quickshell.execDetached(["omarchy-shell", "lock", "preview"])
    }
  }
  Pill {
    icon: "style"
    label: "Other designs"
    onClicked: {
      root.settings.closeRequested()
      Quickshell.execDetached(["omarchy-shell", "shell", "summon", "kamradsmeshnyavy.customizer", '{"category": "lock"}'])
    }
  }
}
