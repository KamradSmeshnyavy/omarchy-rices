pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import ".."

// caelestia: диктовка — та, что выбрана в Omarchy (omarchy-dictation: Voxtype или Superwhisper). Своего распознавания нет.
// Состояние даёт `voxtype status --follow`; Superwhisper его не сообщает, там помним, что нажимали сами.
QtObject {
  id: root
  property string backend: ""
  property string state: "idle"     // idle | recording | transcribing
  readonly property bool active: state !== "idle"
  property real since: 0
  onStateChanged: if (state === "recording") since = Date.now()

  property bool wanted: false       // нажали, но ещё спрашиваем, что установлено
  function refresh() { probe.running = true }
  function toggle() { wanted = true; probe.running = true }
  Component.onCompleted: refresh()

  property Process probe: Process {
    command: ["omarchy-default-dictation"]
    stdout: StdioCollector { id: found }
    onExited: code => {
      root.backend = code === 0 ? found.text.trim() : ""
      if (!root.wanted) return
      root.wanted = false
      if (root.backend) {
        Quickshell.execDetached(["omarchy-dictation", "toggle"])
        if (root.backend !== "voxtype") root.state = root.active ? "idle" : "recording"
      } else {
        Toaster.toast(Tr.t("Dictation is not set up"), Tr.t("Omarchy will offer to install Voxtype: it recognises speech on this computer"), "speech_to_text", "info")
        Quickshell.execDetached(["omarchy-default-dictation", "voxtype"])
      }
    }
  }
  property Process follow: Process {
    running: root.backend === "voxtype"
    command: ["voxtype", "status", "--follow"]
    stdout: SplitParser {
      onRead: line => {
        const s = line.trim()
        root.state = s === "recording" ? "recording" : ["transcribing", "outputting", "streaming"].indexOf(s) >= 0 ? "transcribing" : "idle"
      }
    }
    onExited: { root.state = "idle"; if (root.backend === "voxtype") again.restart() }
  }
  property Timer again: Timer { interval: 15000; onTriggered: if (root.backend === "voxtype") root.follow.running = true }
}
