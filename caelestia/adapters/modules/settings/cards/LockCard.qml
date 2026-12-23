import QtQuick
import Quickshell
import "../../.."

// caelestia: блокировку рисует kamradsmeshnyavy.lock (см. DrawnCard)
DrawnCard {
  id: root
  property var settings
  property var row
  icon: "lock"
  title: "Lock screen"
  chip: "Drawn by the lock plugin"
  about: "The design, its colours and the clock are chosen in Customizer"
  Pill {
    icon: "style"
    label: "Choose a design"
    filled: true
    onClicked: {
      root.settings.closeRequested()
      Quickshell.execDetached(["omarchy-shell", "shell", "summon", "kamradsmeshnyavy.customizer", '{"category": "lock"}'])
    }
  }
  Pill {
    icon: "visibility"
    label: "Preview"
    onClicked: {
      root.settings.closeRequested()
      Quickshell.execDetached(["omarchy-shell", "lock", "preview"])
    }
  }
}
