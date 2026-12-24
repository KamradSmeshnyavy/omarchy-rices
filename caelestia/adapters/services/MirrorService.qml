pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import ".."

// caelestia: зеркало — камера в нижней панели. Включается только нажатием и гаснет вместе с панелью: камера не должна
// работать, когда её не видно. Самой камеры здесь нет, она живёт в modules/utilities/MirrorView.qml, пока on.
QtObject {
  id: root
  property bool on: false
  property bool present: false   // есть ли камера; узнаём у udev, камеру не открывая
  property bool flipped: true
  property int device: 0
  readonly property string dir: Quickshell.env("XDG_PICTURES_DIR") || Quickshell.env("HOME") + "/Pictures"
  function photoPath() { return dir + "/webcam-" + Qt.formatDateTime(new Date(), "yyyy-MM-dd_HH-mm-ss") + ".jpg" }
  function refresh() { probe.running = true }
  Component.onCompleted: refresh()
  property Process probe: Process { command: ["omarchy-hw-webcam"]; onExited: code => root.present = code === 0 }
}
