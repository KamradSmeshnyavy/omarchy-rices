pragma Singleton
import QtQuick
import Quickshell

// caelestia: общий такт для украшений, которые движутся, пока играет музыка (волна, обложка, фигуры). NumberAnimation
// перерисовывал бы всё окно на частоте экрана, 120 раз в секунду, а движутся они на пиксель-другой за кадр. Такт один на
// всех, чтобы их изменения попадали в один кадр. Подписка — components/Ticker.qml.
Singleton {
  id: root
  readonly property int rate: 30
  property int users: 0
  property real last: 0
  signal tick(real dt)
  Timer {
    interval: Math.round(1000 / root.rate)
    repeat: true
    running: root.users > 0
    onRunningChanged: root.last = 0
    onTriggered: {
      const now = Date.now(), dt = root.last ? Math.min(0.1, (now - root.last) / 1000) : interval / 1000
      root.last = now
      root.tick(dt)
    }
  }
}
