import QtQuick
import ".."

// caelestia: подписка на общий такт (services/Ticks.qml), пока running; dt — секунды с прошлого такта.
Item {
  id: root
  property bool running: false
  signal tick(real dt)
  property bool counted: false
  function count(on) { if (on === counted) return; counted = on; Ticks.users += on ? 1 : -1 }
  onRunningChanged: count(running)
  Component.onCompleted: count(running)
  Component.onDestruction: count(false)
  Connections { target: Ticks; enabled: root.running; function onTick(dt) { root.tick(dt) } }
}
