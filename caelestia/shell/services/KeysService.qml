pragma Singleton
import QtQuick
import Quickshell.Io

// caelestia: сочетания клавиш для шпаргалки («>keys»). Перечитываются при каждом открытии: правка bindings.lua видна сразу.
QtObject {
  id: root
  property var sections: []
  readonly property string script: String(Qt.resolvedUrl("../scripts/keys.py")).replace("file://", "").replace("qs://", "")
  function reload() { proc.running = true }
  property Process proc: Process {
    command: [root.script, Tr.lang]
    stdout: StdioCollector {
      onStreamFinished: { try { root.sections = JSON.parse(text) } catch (e) { console.warn("caelestia: клавиши не прочитаны:", e) } }
    }
  }
}
